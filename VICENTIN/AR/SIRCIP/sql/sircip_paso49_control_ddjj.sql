/* =====================================================================
   SIRCIP - Vicentin - PASO 49 (TEST): Paquete APPS.XX_SIRCIP_PKG + DDJJ_CONTROL (control Excel de la DDJJ)
   Requiere paso49a (tabla XX_SIRCIP_DDJJ_DET). Correr como APPS
   Requiere paso1. Correr con F5 en TOAD. Salida:
   D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso49_control_ddjj.txt

   Rutinas:
   - proceso_padron : concurrente "XX AR SIRCIP Proceso de Padron"
       1) (opcional) lee el archivo COMARB del directorio XX_SIRCIP_IN
          y lo graba en XX_SIRCIP_PADRON (historico por periodo)
       2) recorre los sitios SHIP_TO de clientes con CUIT (lookup JLZZ_STATE_PROVINCE:
          TAG = jurisdiccion CM, ATTRIBUTE2 = fecha inicio SIRCIP de la jurisdiccion adherida)
          y deja una excepcion por sitio en JL_ZZ_AR_TX_EXC_CUS_ALL para TOPSI
          (arbol de decision de la Guia Operativa COMARB):
            - en padron (Regla 1, SIN IMPORTAR la jurisdiccion de entrega, 30/11/2026):
                entrega en adherida y campo 7 = 2 -> 'SIRCIP ST n.nn' (letra + 1%) reg 5
                letra A                            -> 'SIRCIP 0.00'                reg 2
                resto                              -> 'SIRCIP n.nn'                reg 1
              (en jurisdiccion no adherida convive con la percepcion local, ej. TOPSF)
            - fuera de padron y entrega en adherida -> 'SIRCIP NI 2.00'            reg 4
            - fuera de padron y entrega en no adherida -> fuera del alcance SIRCIP
   - ddjj           : concurrente "XX AR SIRCIP DDJJ Percepciones"
       genera en la salida del concurrente el TXT de 17 campos (COMARB)
       NC (03/12/2026, Guia "Tratamiento de Notas de Credito"): busca la factura original
       (cbte original AR / DFF cbte asociado ATTRIBUTE5-7 / devolucion OM / aplicacion),
       campo 15 = tipo+letra+PV+nro, CRC y jurisdiccion de la factura, montos negativos.
       Excluye NC de facturas sin percepcion SIRCIP (anteriores: aplicativo provincial)
       o de mas de 3 meses.
   - ddjj_control   : concurrente "XX AR SIRCIP Control DDJJ (Excel)" (03/12/2026): mismo recorrido
       que la DDJJ; graba el detalle en XX_SIRCIP_DDJJ_DET (incluidos, excluidos y con error,
       cuenta contable y linea exacta de la DDJJ) y lo saca en XML para el template Excel
       (XX_REPORTES_PKG.CursorToOutput, igual que XX_ARSA_OM_REP_PEDIDOS_PK).
   Modelo: XX_JL_AR_PADRON_IBSF_PKG (padron Santa Fe).
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso49_control_ddjj.txt

PROMPT >>> 1. Spec APPS.XX_SIRCIP_PKG
CREATE OR REPLACE PACKAGE apps.xx_sircip_pkg AUTHID DEFINER AS

  c_directorio   CONSTANT VARCHAR2(30) := 'XX_SIRCIP_IN';
  c_lookup_prov  CONSTANT VARCHAR2(30) := 'JLZZ_STATE_PROVINCE';
  c_vset_tipo    CONSTANT VARCHAR2(60) := 'XX_AP_TIPO_DOC_VENTAS_RG3685';
  c_tasa_ni      CONSTANT NUMBER       := 2;      -- Regla 3 no inscripto
  c_sobretasa    CONSTANT NUMBER       := 1;      -- Regla 2 falta de alta

  -- Estado del contribuyente en una jurisdiccion (campo 7, derecha a izquierda)
  FUNCTION estado_jur (p_campo7 IN VARCHAR2, p_jurisdiccion IN VARCHAR2) RETURN VARCHAR2;

  -- Jurisdiccion CM (901..924) de una provincia de HZ_LOCATIONS
  FUNCTION jurisdiccion_provincia (p_province IN VARCHAR2) RETURN VARCHAR2;

  -- Fecha de inicio SIRCIP de una jurisdiccion (ATTRIBUTE2 del lookup)
  FUNCTION fecha_inicio_jur (p_jurisdiccion IN VARCHAR2) RETURN DATE;

  -- Nombre del codigo de impuesto a usar
  FUNCTION nombre_tax_code (p_tipo IN VARCHAR2, p_porcentaje IN NUMBER) RETURN VARCHAR2;

  -- Tipo de registro DDJJ (1,2,4,5) segun el codigo de impuesto
  FUNCTION tipo_registro (p_tax_code IN VARCHAR2, p_tax_rate IN NUMBER) RETURN NUMBER;

  -- Tipo de comprobante SIRCIP (campo 8) segun clase AR y letra
  FUNCTION tipo_cbte (p_clase IN VARCHAR2, p_letra IN VARCHAR2) RETURN NUMBER;

  -- Nombre de la jurisdiccion CM (901..924) para leyendas
  FUNCTION nombre_jurisdiccion (p_jurisdiccion IN VARCHAR2) RETURN VARCHAR2;

  -- Jurisdiccion de entrega de un comprobante AR (envio; si no tiene, el del comprobante
  -- original para NC; si no, facturacion)
  FUNCTION jurisdiccion_trx (p_customer_trx_id IN NUMBER) RETURN VARCHAR2;

  -- Leyenda de la percepcion SIRCIP para la impresion del comprobante (Guia COMARB):
  --   Regla 1 general      : Percepcion SIRCIP <tasa>%
  --   Regla 2 sobretasa    : Percepcion SIRCIP por falta de alta en <jurisdiccion> <tasa>%
  --   Regla 3 no inscripto : Percepcion SIRCIP por no inscripto en <jurisdiccion> <tasa>%
  FUNCTION leyenda (p_tax_code IN VARCHAR2, p_tax_rate IN NUMBER, p_customer_trx_id IN NUMBER) RETURN VARCHAR2;

  PROCEDURE proceso_padron (errbuf          OUT VARCHAR2,
                            retcode         OUT VARCHAR2,
                            p_archivo       IN  VARCHAR2,
                            p_periodo       IN  VARCHAR2,
                            p_categoria     IN  VARCHAR2 DEFAULT 'TOPSI',
                            p_cuit          IN  VARCHAR2 DEFAULT NULL,
                            p_modo_borrador IN  VARCHAR2 DEFAULT 'Y');

  PROCEDURE ddjj (errbuf      OUT VARCHAR2,
                  retcode     OUT VARCHAR2,
                  p_periodo   IN  VARCHAR2,
                  p_categoria IN  VARCHAR2 DEFAULT 'TOPSI');

  -- Control de la DDJJ en Excel (XML Publisher, template Excel) con el detalle de cada registro,
  -- incluidos los excluidos / con error. Concurrente "XX AR SIRCIP Control DDJJ (Excel)"
  -- Detalle en BOLINF.XX_SIRCIP_DDJJ_DET por request_id (sin sinonimo en APPS)
  PROCEDURE ddjj_control (errbuf      OUT VARCHAR2,
                          retcode     OUT VARCHAR2,
                          p_periodo   IN  VARCHAR2,
                          p_categoria IN  VARCHAR2 DEFAULT 'TOPSI');

END xx_sircip_pkg;
/
SHOW ERRORS PACKAGE apps.xx_sircip_pkg

PROMPT >>> 2. Body APPS.XX_SIRCIP_PKG
CREATE OR REPLACE PACKAGE BODY apps.xx_sircip_pkg AS

  TYPE t_cache IS TABLE OF VARCHAR2(30) INDEX BY VARCHAR2(240);
  g_cache_jur    t_cache;
  g_cache_fecha  t_cache;
  g_request_id   NUMBER;
  g_proceso      VARCHAR2(10);
  g_periodo      VARCHAR2(6);

  /* ---------------------------------------------------------------- */
  PROCEDURE wout (p_texto IN VARCHAR2) IS
  BEGIN
    IF g_request_id > 0 THEN
      fnd_file.put_line(fnd_file.output, p_texto);
    ELSE
      dbms_output.put_line(SUBSTR(p_texto, 1, 32000));
    END IF;
  END wout;

  PROCEDURE logf (p_texto IN VARCHAR2) IS
  BEGIN
    IF g_request_id > 0 THEN
      fnd_file.put_line(fnd_file.log, p_texto);
    ELSE
      dbms_output.put_line(SUBSTR(p_texto, 1, 32000));
    END IF;
  END logf;

  PROCEDURE log_tab (p_nivel     IN VARCHAR2,
                     p_accion    IN VARCHAR2,
                     p_mensaje   IN VARCHAR2,
                     p_cuit      IN VARCHAR2 DEFAULT NULL,
                     p_cust_acc  IN NUMBER   DEFAULT NULL,
                     p_address   IN NUMBER   DEFAULT NULL,
                     p_jur       IN VARCHAR2 DEFAULT NULL,
                     p_tax_code  IN VARCHAR2 DEFAULT NULL,
                     p_trx_id    IN NUMBER   DEFAULT NULL) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO xx_sircip_log (log_id, request_id, proceso, nivel, accion, periodo, cuit,
                               cust_account_id, address_id, jurisdiccion, tax_code,
                               customer_trx_id, mensaje, creation_date)
    VALUES (xx_sircip_log_s.NEXTVAL, g_request_id, g_proceso, p_nivel, p_accion, g_periodo, p_cuit,
            p_cust_acc, p_address, p_jur, p_tax_code, p_trx_id, SUBSTR(p_mensaje, 1, 4000), SYSDATE);
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END log_tab;

  FUNCTION norm (p_texto IN VARCHAR2) RETURN VARCHAR2 IS
  BEGIN
    RETURN UPPER(TRIM(CONVERT(p_texto, 'US7ASCII')));
  END norm;

  FUNCTION fmt_num (p_valor IN NUMBER) RETURN VARCHAR2 IS
  BEGIN
    RETURN TO_CHAR(ROUND(p_valor, 2), 'FM99999999999990.00');
  END fmt_num;

  /* ---------------------------------------------------------------- */
  FUNCTION estado_jur (p_campo7 IN VARCHAR2, p_jurisdiccion IN VARCHAR2) RETURN VARCHAR2 IS
    v_n NUMBER;
  BEGIN
    v_n := TO_NUMBER(p_jurisdiccion) - 900;
    IF v_n NOT BETWEEN 1 AND 24 OR NVL(LENGTH(p_campo7), 0) <> 25 THEN
      RETURN NULL;
    END IF;
    -- posicion 25 = 0 fijo; 901 = posicion 24 ... 924 = posicion 1
    RETURN SUBSTR(p_campo7, 25 - v_n, 1);
  EXCEPTION
    WHEN OTHERS THEN
      RETURN NULL;
  END estado_jur;

  FUNCTION jurisdiccion_provincia (p_province IN VARCHAR2) RETURN VARCHAR2 IS
    v_key VARCHAR2(240) := NVL(norm(p_province), '#');
    v_jur VARCHAR2(30);
  BEGIN
    IF g_cache_jur.EXISTS(v_key) THEN
      RETURN g_cache_jur(v_key);
    END IF;
    SELECT MAX(tag)
      INTO v_jur
      FROM fnd_lookup_values
     WHERE lookup_type = c_lookup_prov
       AND tag LIKE '9__'
       AND enabled_flag = 'Y'
       AND (UPPER(TRIM(CONVERT(meaning, 'US7ASCII'))) = v_key
            OR UPPER(TRIM(CONVERT(description, 'US7ASCII'))) = v_key
            OR lookup_code = TRIM(p_province));
    g_cache_jur(v_key) := v_jur;
    RETURN v_jur;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN NULL;
  END jurisdiccion_provincia;

  FUNCTION fecha_inicio_jur (p_jurisdiccion IN VARCHAR2) RETURN DATE IS
    v_key   VARCHAR2(240) := NVL(p_jurisdiccion, '#');
    v_fecha DATE;
  BEGIN
    IF g_cache_fecha.EXISTS(v_key) THEN
      RETURN TO_DATE(g_cache_fecha(v_key), 'YYYYMMDD');
    END IF;
    FOR r IN (SELECT attribute2
                FROM fnd_lookup_values
               WHERE lookup_type = c_lookup_prov
                 AND tag = p_jurisdiccion
                 AND attribute2 IS NOT NULL) LOOP
      BEGIN
        v_fecha := LEAST(NVL(v_fecha, fnd_date.canonical_to_date(r.attribute2)),
                         fnd_date.canonical_to_date(r.attribute2));
      EXCEPTION
        WHEN OTHERS THEN
          NULL;
      END;
    END LOOP;
    g_cache_fecha(v_key) := TO_CHAR(v_fecha, 'YYYYMMDD');
    RETURN v_fecha;
  END fecha_inicio_jur;

  FUNCTION nombre_tax_code (p_tipo IN VARCHAR2, p_porcentaje IN NUMBER) RETURN VARCHAR2 IS
  BEGIN
    IF p_tipo = 'ST' THEN
      RETURN 'SIRCIP ST ' || TO_CHAR(p_porcentaje, 'FM990.00');
    ELSIF p_tipo = 'NI' THEN
      RETURN 'SIRCIP NI ' || TO_CHAR(p_porcentaje, 'FM990.00');
    ELSE
      RETURN 'SIRCIP ' || TO_CHAR(p_porcentaje, 'FM990.00');
    END IF;
  END nombre_tax_code;

  FUNCTION tipo_registro (p_tax_code IN VARCHAR2, p_tax_rate IN NUMBER) RETURN NUMBER IS
  BEGIN
    IF p_tax_code LIKE 'SIRCIP ST %' THEN
      RETURN 5;
    ELSIF p_tax_code LIKE 'SIRCIP NI %' THEN
      RETURN 4;
    ELSIF NVL(p_tax_rate, 0) = 0 THEN
      RETURN 2;
    ELSE
      RETURN 1;
    END IF;
  END tipo_registro;

  FUNCTION nombre_jurisdiccion (p_jurisdiccion IN VARCHAR2) RETURN VARCHAR2 IS
  BEGIN
    RETURN CASE p_jurisdiccion
             WHEN '901' THEN 'Ciudad Autonoma de Buenos Aires'
             WHEN '902' THEN 'Buenos Aires'
             WHEN '903' THEN 'Catamarca'
             WHEN '904' THEN 'Cordoba'
             WHEN '905' THEN 'Corrientes'
             WHEN '906' THEN 'Chaco'
             WHEN '907' THEN 'Chubut'
             WHEN '908' THEN 'Entre Rios'
             WHEN '909' THEN 'Formosa'
             WHEN '910' THEN 'Jujuy'
             WHEN '911' THEN 'La Pampa'
             WHEN '912' THEN 'La Rioja'
             WHEN '913' THEN 'Mendoza'
             WHEN '914' THEN 'Misiones'
             WHEN '915' THEN 'Neuquen'
             WHEN '916' THEN 'Rio Negro'
             WHEN '917' THEN 'Salta'
             WHEN '918' THEN 'San Juan'
             WHEN '919' THEN 'San Luis'
             WHEN '920' THEN 'Santa Cruz'
             WHEN '921' THEN 'Santa Fe'
             WHEN '922' THEN 'Santiago del Estero'
             WHEN '923' THEN 'Tierra del Fuego'
             WHEN '924' THEN 'Tucuman'
           END;
  END nombre_jurisdiccion;

  FUNCTION jurisdiccion_trx (p_customer_trx_id IN NUMBER) RETURN VARCHAR2 IS
    v_prov VARCHAR2(240);
  BEGIN
    SELECT MAX(hl.province) KEEP (DENSE_RANK FIRST ORDER BY x.orden)
      INTO v_prov
      FROM (SELECT 1 orden, t.ship_to_site_use_id site_use_id
              FROM ra_customer_trx_all t WHERE t.customer_trx_id = p_customer_trx_id
            UNION ALL
            SELECT 2, o.ship_to_site_use_id
              FROM ra_customer_trx_all t, ra_customer_trx_all o
             WHERE t.customer_trx_id = p_customer_trx_id AND o.customer_trx_id = t.previous_customer_trx_id
            UNION ALL
            SELECT 3, t.bill_to_site_use_id
              FROM ra_customer_trx_all t WHERE t.customer_trx_id = p_customer_trx_id) x,
           hz_cust_site_uses_all su, hz_cust_acct_sites_all cas, hz_party_sites ps, hz_locations hl
     WHERE x.site_use_id IS NOT NULL
       AND su.site_use_id = x.site_use_id
       AND cas.cust_acct_site_id = su.cust_acct_site_id
       AND ps.party_site_id = cas.party_site_id
       AND hl.location_id = ps.location_id;
    RETURN jurisdiccion_provincia(v_prov);
  EXCEPTION
    WHEN OTHERS THEN
      RETURN NULL;
  END jurisdiccion_trx;

  FUNCTION leyenda (p_tax_code IN VARCHAR2, p_tax_rate IN NUMBER, p_customer_trx_id IN NUMBER) RETURN VARCHAR2 IS
    v_jur  VARCHAR2(30);
    v_nom  VARCHAR2(80);
    v_tasa VARCHAR2(30) := ' ' || TO_CHAR(p_tax_rate) || '%';
  BEGIN
    IF p_tax_code LIKE 'SIRCIP ST %' OR p_tax_code LIKE 'SIRCIP NI %' THEN
      v_jur := jurisdiccion_trx(p_customer_trx_id);
      v_nom := NVL(nombre_jurisdiccion(v_jur), v_jur);
      IF p_tax_code LIKE 'SIRCIP ST %' THEN
        RETURN 'Percepcion SIRCIP por falta de alta en ' || v_nom || v_tasa;
      ELSE
        RETURN 'Percepcion SIRCIP por no inscripto en ' || v_nom || v_tasa;
      END IF;
    END IF;
    RETURN 'Percepcion SIRCIP' || v_tasa;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 'Percepcion SIRCIP' || v_tasa;
  END leyenda;

  FUNCTION tipo_cbte (p_clase IN VARCHAR2, p_letra IN VARCHAR2) RETURN NUMBER IS
    v_afip  VARCHAR2(3);
    v_sirc  VARCHAR2(150);
  BEGIN
    -- 1) codigo AFIP del comprobante segun clase y letra
    v_afip := CASE
                WHEN p_clase = 'INV' AND p_letra = 'A' THEN '001'
                WHEN p_clase = 'DM'  AND p_letra = 'A' THEN '002'
                WHEN p_clase = 'CM'  AND p_letra = 'A' THEN '003'
                WHEN p_clase = 'INV' AND p_letra = 'B' THEN '006'
                WHEN p_clase = 'DM'  AND p_letra = 'B' THEN '007'
                WHEN p_clase = 'CM'  AND p_letra = 'B' THEN '008'
                WHEN p_clase = 'INV' AND p_letra = 'E' THEN '019'
                WHEN p_clase = 'DM'  AND p_letra = 'E' THEN '020'
                WHEN p_clase = 'CM'  AND p_letra = 'E' THEN '021'
              END;
    -- 2) mapeo configurado en el DFF del value set RG3685 (ATTRIBUTE1 = tipo SIRCIP)
    IF v_afip IS NOT NULL THEN
      BEGIN
        SELECT fv.attribute1
          INTO v_sirc
          FROM fnd_flex_value_sets fvs, fnd_flex_values fv
         WHERE fvs.flex_value_set_name = c_vset_tipo
           AND fv.flex_value_set_id = fvs.flex_value_set_id
           AND fv.flex_value = v_afip
           AND fv.enabled_flag = 'Y';
      EXCEPTION
        WHEN OTHERS THEN
          v_sirc := NULL;
      END;
      IF REGEXP_LIKE(TRIM(v_sirc), '^[0-9]{1,3}$') THEN
        RETURN TO_NUMBER(TRIM(v_sirc));
      END IF;
    END IF;
    -- 3) default por clase
    RETURN CASE
             WHEN p_clase = 'INV' AND p_letra = 'E' THEN 5
             WHEN p_clase = 'INV'                   THEN 1
             WHEN p_clase = 'DM'  AND p_letra = 'E' THEN 6
             WHEN p_clase = 'DM'                    THEN 2
             WHEN p_clase = 'CM'  AND p_letra = 'E' THEN 106
             WHEN p_clase = 'CM'                    THEN 102
             ELSE 20
           END;
  END tipo_cbte;

  /* ---------------------------------------------------------------- */
  /* Carga del archivo COMARB al padron historico                      */
  /* Parseo desde ambos extremos: la razon social puede tener comas    */
  /* ---------------------------------------------------------------- */
  PROCEDURE cargar_archivo (p_archivo IN  VARCHAR2,      -- nombre de archivo (UTL_FILE) o NULL = staging
                            p_periodo OUT VARCHAR2,
                            p_ok      OUT BOOLEAN) IS
    TYPE t_v IS TABLE OF VARCHAR2(240) INDEX BY PLS_INTEGER;
    TYPE t_n IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
    a_per t_v; a_cuit t_v; a_rs t_v; a_jur t_v; a_crc t_n; a_let t_v; a_c7 t_v;
    v_f       utl_file.file_type;
    v_linea   VARCHAR2(32767);
    v_nro     NUMBER := 0;
    v_cant    NUMBER := 0;
    v_err     NUMBER := 0;
    v_idx     PLS_INTEGER := 0;
    p1 NUMBER; p2 NUMBER; q1 NUMBER; q2 NUMBER; q3 NUMBER; q4 NUMBER;
    f1 VARCHAR2(240); f2 VARCHAR2(240); f3 VARCHAR2(4000); f4 VARCHAR2(240);
    f5 VARCHAR2(240); f6 VARCHAR2(240); f7 VARCHAR2(240);
    v_borrado BOOLEAN := FALSE;
    v_origen  VARCHAR2(240) := NVL(p_archivo, 'XX_SIRCIP_PADRON_STG (SQL*Loader)');

    CURSOR c_stg IS
      SELECT nro, linea FROM xx_sircip_padron_stg ORDER BY nro;

    FUNCTION limpio (p IN VARCHAR2) RETURN VARCHAR2 IS
    BEGIN
      RETURN TRIM(BOTH '"' FROM TRIM(p));
    END limpio;

    PROCEDURE grabar IS
    BEGIN
      IF v_idx = 0 THEN
        RETURN;
      END IF;
      IF NOT v_borrado THEN
        DELETE FROM xx_sircip_padron WHERE periodo = p_periodo;
        logf('Padron periodo ' || p_periodo || ': registros previos borrados = ' || SQL%ROWCOUNT);
        v_borrado := TRUE;
      END IF;
      FORALL i IN 1 .. v_idx
        INSERT INTO xx_sircip_padron (periodo, cuit, razon_social, jurisdiccion_sede, crc, letra,
                                      campo7, archivo, request_id, creation_date, created_by)
        VALUES (a_per(i), a_cuit(i), a_rs(i), a_jur(i), a_crc(i), a_let(i),
                a_c7(i), v_origen, g_request_id, SYSDATE, fnd_global.user_id);
      v_cant := v_cant + v_idx;
      v_idx := 0;
      a_per.DELETE; a_cuit.DELETE; a_rs.DELETE; a_jur.DELETE; a_crc.DELETE; a_let.DELETE; a_c7.DELETE;
    END grabar;

  BEGIN
    p_ok := FALSE;
    g_proceso := 'CARGA';
    IF p_archivo IS NOT NULL THEN
      v_f := utl_file.fopen(c_directorio, p_archivo, 'r', 32767);
    ELSE
      OPEN c_stg;
    END IF;
    LOOP
      IF p_archivo IS NOT NULL THEN
        BEGIN
          utl_file.get_line(v_f, v_linea);
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            EXIT;
        END;
        v_nro := v_nro + 1;
      ELSE
        FETCH c_stg INTO v_nro, v_linea;
        EXIT WHEN c_stg%NOTFOUND;
      END IF;
      v_linea := TRIM(REPLACE(v_linea, CHR(13)));
      IF v_linea IS NULL THEN
        CONTINUE;
      END IF;
      p1 := INSTR(v_linea, ',', 1, 1);
      p2 := INSTR(v_linea, ',', 1, 2);
      q1 := INSTR(v_linea, ',', -1, 1);
      q2 := INSTR(v_linea, ',', -1, 2);
      q3 := INSTR(v_linea, ',', -1, 3);
      q4 := INSTR(v_linea, ',', -1, 4);
      IF p1 = 0 OR q4 = 0 OR p2 > q4 THEN
        v_err := v_err + 1;
        log_tab('ERROR', 'FORMATO', 'Linea ' || v_nro || ' con menos de 7 campos: ' || SUBSTR(v_linea, 1, 200));
        CONTINUE;
      END IF;
      f1 := limpio(SUBSTR(v_linea, 1, p1 - 1));
      f2 := limpio(SUBSTR(v_linea, p1 + 1, p2 - p1 - 1));
      f3 := limpio(SUBSTR(v_linea, p2 + 1, q4 - p2 - 1));
      f4 := limpio(SUBSTR(v_linea, q4 + 1, q3 - q4 - 1));
      f5 := limpio(SUBSTR(v_linea, q3 + 1, q2 - q3 - 1));
      f6 := UPPER(limpio(SUBSTR(v_linea, q2 + 1, q1 - q2 - 1)));
      f7 := limpio(SUBSTR(v_linea, q1 + 1));
      -- cabecera
      IF NOT REGEXP_LIKE(f1, '^[0-9]{6}$') AND v_nro = 1 THEN
        logf('Linea 1 tomada como cabecera: ' || SUBSTR(v_linea, 1, 200));
        CONTINUE;
      END IF;
      IF NOT REGEXP_LIKE(f1, '^[0-9]{6}$')
         OR NOT REGEXP_LIKE(f2, '^[0-9]{11}$')
         OR NOT REGEXP_LIKE(NVL(f4, '0'), '^[0-9]{1,3}$')
         OR NOT REGEXP_LIKE(f5, '^[0-9]{2}$')
         OR NOT REGEXP_LIKE(f6, '^[A-X]$')
         OR NOT REGEXP_LIKE(f7, '^[1-5]{24}0$') THEN
        v_err := v_err + 1;
        log_tab('ERROR', 'FORMATO', 'Linea ' || v_nro || ' con datos invalidos: ' || SUBSTR(v_linea, 1, 300), f2);
        CONTINUE;
      END IF;
      IF p_periodo IS NULL THEN
        p_periodo := f1;
        g_periodo := f1;
      ELSIF p_periodo <> f1 THEN
        v_err := v_err + 1;
        log_tab('ERROR', 'FORMATO', 'Linea ' || v_nro || ' con periodo ' || f1 || ' distinto de ' || p_periodo, f2);
        CONTINUE;
      END IF;
      v_idx := v_idx + 1;
      a_per(v_idx) := f1; a_cuit(v_idx) := f2; a_rs(v_idx) := SUBSTR(f3, 1, 200);
      a_jur(v_idx) := f4; a_crc(v_idx) := TO_NUMBER(f5); a_let(v_idx) := f6; a_c7(v_idx) := f7;
      IF v_idx >= 5000 THEN
        grabar;
      END IF;
    END LOOP;
    IF p_archivo IS NOT NULL THEN
      utl_file.fclose(v_f);
    ELSE
      CLOSE c_stg;
    END IF;
    grabar;

    logf('Origen ' || v_origen || ': lineas leidas = ' || v_nro || ', cargadas = ' || v_cant || ', con error = ' || v_err);
    IF v_err > 0 OR v_cant = 0 THEN
      ROLLBACK;
      logf('*** Carga cancelada: el archivo tiene errores o no tiene registros. Ver XX_SIRCIP_LOG request ' || g_request_id);
      RETURN;
    END IF;
    IF p_archivo IS NULL THEN
      DELETE FROM xx_sircip_padron_stg;   -- staging consumido
    END IF;
    COMMIT;
    log_tab('INFO', 'CARGA', 'Origen ' || v_origen || ' cargado: ' || v_cant || ' registros');
    p_ok := TRUE;
  EXCEPTION
    WHEN OTHERS THEN
      IF utl_file.is_open(v_f) THEN
        utl_file.fclose(v_f);
      END IF;
      IF c_stg%ISOPEN THEN
        CLOSE c_stg;
      END IF;
      ROLLBACK;
      logf('*** Error leyendo ' || v_origen || ': ' || SQLERRM);
      log_tab('ERROR', 'CARGA', 'Error leyendo ' || v_origen || ': ' || SQLERRM);
      p_ok := FALSE;
  END cargar_archivo;

  /* ---------------------------------------------------------------- */
  PROCEDURE proceso_padron (errbuf          OUT VARCHAR2,
                            retcode         OUT VARCHAR2,
                            p_archivo       IN  VARCHAR2,
                            p_periodo       IN  VARCHAR2,
                            p_categoria     IN  VARCHAR2 DEFAULT 'TOPSI',
                            p_cuit          IN  VARCHAR2 DEFAULT NULL,
                            p_modo_borrador IN  VARCHAR2 DEFAULT 'Y') IS

    v_org          NUMBER;
    v_periodo      VARCHAR2(6);
    v_ok           BOOLEAN;
    v_inicio       DATE;
    v_fin          DATE;
    v_cat_id       NUMBER;
    v_cus_attr     VARCHAR2(30);
    v_cant_padron  NUMBER;
    v_borrador     VARCHAR2(1) := NVL(UPPER(SUBSTR(p_modo_borrador, 1, 1)), 'Y');
    v_cant_stg     NUMBER;

    v_jur          VARCHAR2(3);
    v_fini         DATE;
    v_crc          NUMBER;
    v_letra        VARCHAR2(1);
    v_campo7       VARCHAR2(25);
    v_pct          NUMBER;
    v_estado       VARCHAR2(1);
    v_tipo         VARCHAR2(2);
    v_tasa         NUMBER;
    v_tax_name     VARCHAR2(50);
    v_vat_tax_id   NUMBER;
    v_excl         NUMBER;
    v_rowid        ROWID;
    v_row_id       VARCHAR2(250);
    v_tax_act      VARCHAR2(50);
    v_jur_sede     VARCHAR2(3);
    v_attr3        VARCHAR2(150);     -- DFF excepcion: jurisdiccion sede (padron campo 4)
    v_attr4        VARCHAR2(150);     -- DFF excepcion: CRC (padron campo 5)
    v_act3         VARCHAR2(150);
    v_act4         VARCHAR2(150);
    v_accion       VARCHAR2(30);
    v_en_padron    BOOLEAN;
    v_adh          BOOLEAN;           -- jurisdiccion de entrega adherida y vigente en el periodo
    v_ini_sircip   DATE;              -- inicio SIRCIP del agente (menor fecha del lookup)
    n_fuera_adh    NUMBER := 0;       -- en padron con entrega en jurisdiccion no adherida / sin jurisdiccion

    -- contadores
    n_sitios   NUMBER := 0; n_sin_jur NUMBER := 0; n_no_adh NUMBER := 0; n_c7_noadh NUMBER := 0;
    n_excl_cl  NUMBER := 0; n_excl_y  NUMBER := 0; n_ins    NUMBER := 0; n_ext     NUMBER := 0;
    n_upd      NUMBER := 0; n_igual   NUMBER := 0; n_conf   NUMBER := 0; n_err     NUMBER := 0;
    n_perfil   NUMBER := 0; n_t1      NUMBER := 0; n_t2     NUMBER := 0; n_t4      NUMBER := 0;
    n_t5       NUMBER := 0;

    CURSOR c_sitios IS
      SELECT DISTINCT
             hp.party_name,
             hp.jgzz_fiscal_code || hca.global_attribute12 cuit,
             hca.cust_account_id,
             hcas.cust_acct_site_id address_id,
             hcas.global_attribute8 contrib_class,
             hl.province
        FROM hz_cust_accounts_all   hca,
             hz_parties             hp,
             hz_cust_acct_sites_all hcas,
             hz_cust_site_uses_all  hcsu,
             hz_party_sites         hps,
             hz_locations           hl
       WHERE hca.party_id                   = hp.party_id
         AND hca.status                     = 'A'
         AND hca.global_attribute_category  = 'JL.AR.ARXCUDCI.CUSTOMERS'
         AND hca.global_attribute9          = 'DOMESTIC_ORIGIN'
         AND hca.global_attribute10         = '80'
         AND hp.jgzz_fiscal_code           IS NOT NULL
         AND hca.global_attribute12        IS NOT NULL
         AND hcas.cust_account_id           = hca.cust_account_id
         AND hcas.org_id                    = v_org
         AND hcas.status                    = 'A'
         AND hcas.global_attribute_category = 'JL.AR.ARXCUDCI.Additional'
         AND hcas.global_attribute8        IS NOT NULL
         AND hcsu.cust_acct_site_id         = hcas.cust_acct_site_id
         AND hcsu.site_use_code             = 'SHIP_TO'
         AND hcsu.status                    = 'A'
         AND hps.party_site_id              = hcas.party_site_id
         AND hl.location_id                 = hps.location_id
         AND (p_cuit IS NULL OR hp.jgzz_fiscal_code || hca.global_attribute12 = p_cuit)
       ORDER BY 2, 4;

  BEGIN
    retcode      := '0';
    g_request_id := NVL(fnd_global.conc_request_id, -1);
    g_proceso    := 'PADRON';
    g_cache_jur.DELETE;
    g_cache_fecha.DELETE;

    v_org := NVL(mo_global.get_current_org_id, TO_NUMBER(fnd_profile.value('ORG_ID')));
    IF v_org IS NULL THEN
      errbuf := 'No se pudo determinar la unidad operativa';
      retcode := '2';
      RETURN;
    END IF;
    mo_global.set_policy_context('S', v_org);

    logf('SIRCIP - Proceso de padron. Org: ' || v_org || ' Archivo: ' || p_archivo || ' Periodo: ' || p_periodo ||
         ' Categoria: ' || p_categoria || ' CUIT: ' || p_cuit || ' Borrador: ' || v_borrador);

    -- 1) Carga del padron: archivo (UTL_FILE) o staging del SQL*Loader (XXARSIRCIPLDR)
    SELECT COUNT(*) INTO v_cant_stg FROM xx_sircip_padron_stg;
    IF p_archivo IS NOT NULL OR v_cant_stg > 0 THEN
      g_periodo := p_periodo;
      logf(CASE WHEN p_archivo IS NOT NULL THEN 'Origen: archivo ' || p_archivo
                ELSE 'Origen: staging SQL*Loader (' || v_cant_stg || ' lineas)' END);
      cargar_archivo(p_archivo, v_periodo, v_ok);
      IF NOT v_ok THEN
        errbuf := 'Error en la carga del padron. Ver log.';
        retcode := '2';
        RETURN;
      END IF;
      IF p_periodo IS NOT NULL AND p_periodo <> v_periodo THEN
        errbuf := 'El archivo es del periodo ' || v_periodo || ' y se pidio ' || p_periodo;
        retcode := '2';
        RETURN;
      END IF;
    ELSE
      v_periodo := p_periodo;
    END IF;
    g_periodo := v_periodo;
    g_proceso := 'PADRON';

    IF NOT REGEXP_LIKE(NVL(v_periodo, 'x'), '^[0-9]{6}$') THEN
      errbuf := 'Periodo invalido (AAAAMM): ' || v_periodo;
      retcode := '2';
      RETURN;
    END IF;

    SELECT COUNT(*) INTO v_cant_padron FROM xx_sircip_padron WHERE periodo = v_periodo;
    IF v_cant_padron = 0 THEN
      errbuf := 'No hay padron cargado para el periodo ' || v_periodo || ' (sin padron todos quedarian como No Inscriptos)';
      retcode := '2';
      RETURN;
    END IF;

    v_inicio := TO_DATE(v_periodo || '01', 'YYYYMMDD');
    v_fin    := LAST_DAY(v_inicio);

    -- 2) Categoria Latin Tax Engine
    BEGIN
      SELECT tax_category_id, cus_tax_attribute
        INTO v_cat_id, v_cus_attr
        FROM jl_zz_ar_tx_categ_all
       WHERE tax_category = p_categoria
         AND org_id = v_org;
    EXCEPTION
      WHEN OTHERS THEN
        errbuf := 'No existe la categoria ' || p_categoria || ' en la org ' || v_org;
        retcode := '2';
        RETURN;
    END;
    logf('Padron ' || v_periodo || ': ' || v_cant_padron || ' CUITs. Vigencia ' || TO_CHAR(v_inicio, 'DD/MM/YYYY') ||
         ' - ' || TO_CHAR(v_fin, 'DD/MM/YYYY') || '. Categoria id ' || v_cat_id || ' (' || v_cus_attr || ')');

    -- inicio SIRCIP del agente: menor fecha de inicio cargada en el lookup (la Regla 1 aplica
    -- en cualquier jurisdiccion de entrega desde ese momento)
    FOR t IN (SELECT DISTINCT tag FROM fnd_lookup_values
               WHERE lookup_type = c_lookup_prov AND tag LIKE '9__' AND attribute2 IS NOT NULL) LOOP
      v_fini := fecha_inicio_jur(t.tag);
      IF v_fini IS NOT NULL AND (v_ini_sircip IS NULL OR v_fini < v_ini_sircip) THEN
        v_ini_sircip := v_fini;
      END IF;
    END LOOP;
    IF v_ini_sircip IS NULL OR v_ini_sircip > v_fin THEN
      errbuf := 'Ninguna jurisdiccion tiene Fecha Inicio SIRCIP vigente para el periodo ' || v_periodo;
      retcode := '2';
      RETURN;
    END IF;
    logf('Inicio SIRCIP del agente: ' || TO_CHAR(v_ini_sircip, 'DD/MM/YYYY'));

    -- 3) Sitios de entrega
    FOR r IN c_sitios LOOP
      n_sitios := n_sitios + 1;
      v_jur  := jurisdiccion_provincia(r.province);
      v_fini := CASE WHEN v_jur IS NOT NULL THEN fecha_inicio_jur(v_jur) END;
      v_adh  := (v_fini IS NOT NULL AND v_fini <= v_fin);

      -- la clase de contribuyente del sitio debe tener condicion para la categoria
      -- (si no, Latin Tax Engine no percibe: C-CF, C-EX, C-NO APLICABLE, C-EXPO, etc.)
      SELECT COUNT(*)
        INTO v_excl
        FROM jl_zz_ar_tx_att_cls_all
       WHERE tax_attr_class_type = 'CONTRIBUTOR_CLASS'
         AND tax_attr_class_code = r.contrib_class
         AND tax_category_id = v_cat_id
         AND org_id = v_org
         AND enabled_flag = 'Y';
      IF v_excl = 0 THEN
        n_excl_cl := n_excl_cl + 1;
        CONTINUE;
      END IF;

      -- padron
      v_en_padron := TRUE;
      v_crc       := NULL;
      v_jur_sede  := NULL;
      BEGIN
        SELECT crc, letra, campo7, porcentaje, jurisdiccion_sede
          INTO v_crc, v_letra, v_campo7, v_pct, v_jur_sede
          FROM xx_sircip_padron_v
         WHERE periodo = v_periodo
           AND cuit = r.cuit;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_en_padron := FALSE;
          v_crc       := NULL;
          v_jur_sede  := NULL;
      END;

      IF v_en_padron THEN
        IF v_pct IS NULL THEN
          n_err := n_err + 1;
          log_tab('ERROR', 'SIN_ALICUOTA', 'Letra ' || v_letra || ' sin alicuota vigente', r.cuit, r.cust_account_id, r.address_id, v_jur);
          CONTINUE;
        END IF;
        -- Regla 1: percepcion general sin importar la jurisdiccion de entrega.
        -- Regla 2 (sobretasa): solo si la entrega es en jurisdiccion adherida y el campo 7 dice '2'.
        v_tipo := 'GE';
        v_tasa := v_pct;
        IF v_adh THEN
          v_estado := estado_jur(v_campo7, v_jur);
          IF v_estado = '2' THEN
            v_tipo := 'ST';
            v_tasa := v_pct + c_sobretasa;
          ELSIF v_estado IN ('4', '5') THEN
            n_c7_noadh := n_c7_noadh + 1;
            log_tab('WARN', 'C7_NO_ADHERIDA', 'Campo 7 indica jurisdiccion no adherida (' || v_estado ||
                    ') pero el lookup tiene fecha de inicio. Se aplica Regla 1.', r.cuit, r.cust_account_id, r.address_id, v_jur);
          ELSIF NVL(v_estado, 'x') NOT IN ('1', '3') THEN
            n_err := n_err + 1;
            log_tab('ERROR', 'CAMPO7', 'Estado invalido en campo 7: ' || v_campo7, r.cuit, r.cust_account_id, r.address_id, v_jur);
            CONTINUE;
          END IF;
        ELSE
          n_fuera_adh := n_fuera_adh + 1;
          IF v_jur IS NULL THEN
            n_sin_jur := n_sin_jur + 1;
            log_tab('WARN', 'SIN_JURISDICCION', 'Provincia sin jurisdiccion CM en lookup: ' || r.province ||
                    '. En padron: se aplica Regla 1.', r.cuit, r.cust_account_id, r.address_id);
          END IF;
        END IF;
      ELSIF v_adh THEN
        -- Regla 3: fuera de padron con entrega en jurisdiccion adherida
        v_tipo := 'NI';
        v_tasa := c_tasa_ni;
      ELSE
        -- fuera de padron y entrega en jurisdiccion no adherida (o desconocida): fuera del alcance
        IF v_jur IS NULL THEN
          n_sin_jur := n_sin_jur + 1;
          log_tab('WARN', 'SIN_JURISDICCION', 'Provincia sin jurisdiccion CM en lookup: ' || r.province ||
                  '. Fuera de padron: no se puede determinar si corresponde Regla 3.', r.cuit, r.cust_account_id, r.address_id);
        ELSE
          n_no_adh := n_no_adh + 1;
        END IF;
        CONTINUE;
      END IF;

      v_tax_name := nombre_tax_code(v_tipo, v_tasa);
      v_attr3    := v_jur_sede;          -- NULL para no inscriptos
      v_attr4    := TO_CHAR(v_crc);      -- NULL para no inscriptos

      -- codigo de impuesto
      BEGIN
        SELECT vat_tax_id
          INTO v_vat_tax_id
          FROM ar_vat_tax_all_b
         WHERE org_id = v_org
           AND tax_code = v_tax_name
           AND global_attribute1 = TO_CHAR(v_cat_id)
           AND enabled_flag = 'Y'
           AND NVL(start_date, v_inicio) <= v_fin
           AND NVL(end_date, v_fin) >= v_inicio
           AND ROWNUM = 1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          n_err := n_err + 1;
          log_tab('ERROR', 'SIN_TAX_CODE', 'No existe el codigo de impuesto ' || v_tax_name || ' en la categoria ' || p_categoria,
                  r.cuit, r.cust_account_id, r.address_id, v_jur, v_tax_name);
          CONTINUE;
      END;

      -- exclusion manual (attribute2 = Y), mismo criterio que padron Santa Fe
      SELECT COUNT(*)
        INTO v_excl
        FROM jl_zz_ar_tx_exc_cus_all
       WHERE address_id = r.address_id
         AND tax_category_id = v_cat_id
         AND NVL(attribute2, 'N') = 'Y'
         AND start_date_active <= v_fin
         AND NVL(end_date_active, v_fin) >= v_inicio;
      IF v_excl > 0 THEN
        n_excl_y := n_excl_y + 1;
        log_tab('INFO', 'EXCLUIDO_MANUAL', 'Excepcion con ATTRIBUTE2=Y vigente, no se modifica', r.cuit, r.cust_account_id, r.address_id, v_jur, v_tax_name);
        CONTINUE;
      END IF;

      CASE tipo_registro(v_tax_name, v_tasa)
        WHEN 1 THEN n_t1 := n_t1 + 1;
        WHEN 2 THEN n_t2 := n_t2 + 1;
        WHEN 4 THEN n_t4 := n_t4 + 1;
        WHEN 5 THEN n_t5 := n_t5 + 1;
        ELSE NULL;
      END CASE;

      -- determinar accion sobre la excepcion
      v_accion := NULL;
      v_rowid  := NULL;
      v_tax_act := NULL;
      BEGIN       -- a) ya existe excepcion dentro del periodo (re-ejecucion)
        SELECT ROWID, tax_code, attribute3, attribute4
          INTO v_rowid, v_tax_act, v_act3, v_act4
          FROM jl_zz_ar_tx_exc_cus_all
         WHERE address_id = r.address_id
           AND tax_category_id = v_cat_id
           AND org_id = v_org
           AND start_date_active >= v_inicio
           AND end_date_active <= v_fin
           AND ROWNUM = 1;
        v_accion := CASE WHEN v_tax_act = v_tax_name
                           AND NVL(v_act3, '#') = NVL(v_attr3, '#')
                           AND NVL(v_act4, '#') = NVL(v_attr4, '#')
                         THEN 'SIN_CAMBIO' ELSE 'ACTUALIZA' END;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          NULL;
      END;
      IF v_accion IS NULL THEN
        BEGIN     -- b) excepcion del mes anterior con mismo codigo, jurisdiccion sede y CRC: se extiende
                  --    (el CRC cambia mes a mes, en la practica solo se extienden los No Inscriptos)
          SELECT ROWID
            INTO v_rowid
            FROM jl_zz_ar_tx_exc_cus_all
           WHERE address_id = r.address_id
             AND tax_category_id = v_cat_id
             AND org_id = v_org
             AND tax_code = v_tax_name
             AND NVL(attribute3, '#') = NVL(v_attr3, '#')
             AND NVL(attribute4, '#') = NVL(v_attr4, '#')
             AND TRUNC(end_date_active) = v_inicio - 1
             AND ROWNUM = 1;
          v_accion := 'EXTIENDE';
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            NULL;
        END;
      END IF;
      IF v_accion IS NULL THEN
        SELECT COUNT(*)  -- c) otra excepcion que se superpone: no se toca
          INTO v_excl
          FROM jl_zz_ar_tx_exc_cus_all
         WHERE address_id = r.address_id
           AND tax_category_id = v_cat_id
           AND org_id = v_org
           AND start_date_active <= v_fin
           AND NVL(end_date_active, v_fin) >= v_inicio;
        v_accion := CASE WHEN v_excl > 0 THEN 'CONFLICTO' ELSE 'INSERTA' END;
      END IF;

      IF v_accion = 'CONFLICTO' THEN
        n_conf := n_conf + 1;
        log_tab('WARN', 'CONFLICTO', 'Existe otra excepcion superpuesta con el periodo. Revisar manualmente.',
                r.cuit, r.cust_account_id, r.address_id, v_jur, v_tax_name);
        CONTINUE;
      END IF;
      IF v_accion = 'SIN_CAMBIO' THEN
        n_igual := n_igual + 1;
        log_tab('INFO', CASE WHEN v_borrador = 'Y' THEN 'BORRADOR_' END || 'SIN_CAMBIO', 'Excepcion del periodo ya vigente con el mismo codigo',
                r.cuit, r.cust_account_id, r.address_id, v_jur, v_tax_name);
        CONTINUE;
      END IF;

      IF v_borrador = 'Y' THEN
        log_tab('INFO', 'BORRADOR_' || v_accion, r.party_name || ' - ' || r.province, r.cuit, r.cust_account_id, r.address_id, v_jur, v_tax_name);
        CASE v_accion WHEN 'INSERTA' THEN n_ins := n_ins + 1; WHEN 'EXTIENDE' THEN n_ext := n_ext + 1; ELSE n_upd := n_upd + 1; END CASE;
        CONTINUE;
      END IF;

      BEGIN
        -- perfil del cliente para la categoria (igual que padron Santa Fe)
        SELECT COUNT(*)
          INTO v_excl
          FROM jl_zz_ar_tx_cus_cls_all
         WHERE address_id = r.address_id
           AND tax_category_id = v_cat_id
           AND org_id = v_org;
        IF v_excl = 0 THEN
          jl_zz_ar_tx_cus_cls_pkg.insert_row(x_rowid               => v_row_id,
                                             x_cus_class_id        => jl_zz_ar_tx_cus_cls_s.NEXTVAL,
                                             x_address_id          => r.address_id,
                                             x_tax_attr_class_code => r.contrib_class,
                                             x_tax_category_id     => v_cat_id,
                                             x_tax_attribute_name  => v_cus_attr,
                                             x_tax_attribute_value => 'DEFAULT',
                                             x_enabled_flag        => 'Y',
                                             x_org_id              => v_org,
                                             x_last_updated_by     => fnd_global.user_id,
                                             x_last_update_date    => SYSDATE,
                                             x_last_update_login   => fnd_global.login_id,
                                             x_creation_date       => SYSDATE,
                                             x_created_by          => fnd_global.user_id,
                                             x_calling_sequence    => 'XX_SIRCIP_PKG.PROCESO_PADRON');
          n_perfil := n_perfil + 1;
        END IF;

        IF v_accion = 'INSERTA' THEN
          jl_zz_ar_tx_exc_cus_pkg.insert_row(x_rowid              => v_row_id,
                                             x_exc_cus_id         => jl_zz_ar_tx_exc_cus_s.NEXTVAL,
                                             x_address_id         => r.address_id,
                                             x_tax_category_id    => v_cat_id,
                                             x_end_date_active    => v_fin,
                                             x_last_update_date   => SYSDATE,
                                             x_last_updated_by    => fnd_global.user_id,
                                             x_tax_code           => v_tax_name,
                                             x_base_rate          => NULL,
                                             x_start_date_active  => v_inicio,
                                             x_org_id             => v_org,
                                             x_last_update_login  => fnd_global.login_id,
                                             x_creation_date      => SYSDATE,
                                             x_created_by         => fnd_global.user_id,
                                             x_attribute_category => NULL,
                                             x_attribute1         => NULL,
                                             x_attribute2         => NULL,
                                             x_attribute3         => v_attr3,
                                             x_attribute4         => v_attr4,
                                             x_attribute5         => NULL,
                                             x_attribute6         => NULL,
                                             x_attribute7         => NULL,
                                             x_attribute8         => NULL,
                                             x_attribute9         => NULL,
                                             x_attribute10        => NULL,
                                             x_attribute11        => NULL,
                                             x_attribute12        => NULL,
                                             x_attribute13        => NULL,
                                             x_attribute14        => NULL,
                                             x_attribute15        => NULL,
                                             x_calling_sequence   => 'XX_SIRCIP_PKG.PROCESO_PADRON');
          n_ins := n_ins + 1;
        ELSIF v_accion = 'EXTIENDE' THEN
          UPDATE jl_zz_ar_tx_exc_cus_all
             SET end_date_active   = v_fin,
                 last_update_date  = SYSDATE,
                 last_updated_by   = fnd_global.user_id,
                 last_update_login = fnd_global.login_id
           WHERE ROWID = v_rowid;
          n_ext := n_ext + 1;
        ELSE  -- ACTUALIZA
          UPDATE jl_zz_ar_tx_exc_cus_all
             SET tax_code          = v_tax_name,
                 attribute3        = v_attr3,
                 attribute4        = v_attr4,
                 last_update_date  = SYSDATE,
                 last_updated_by   = fnd_global.user_id,
                 last_update_login = fnd_global.login_id
           WHERE ROWID = v_rowid;
          n_upd := n_upd + 1;
        END IF;
        log_tab('INFO', v_accion, r.party_name || ' - ' || r.province ||
                CASE WHEN v_accion = 'ACTUALIZA' THEN ' (antes ' || v_tax_act || ' / ' || v_act3 || ' / ' || v_act4 || ')' END ||
                CASE WHEN v_attr4 IS NOT NULL THEN ' - sede ' || v_attr3 || ' CRC ' || v_attr4 END,
                r.cuit, r.cust_account_id, r.address_id, v_jur, v_tax_name);
      EXCEPTION
        WHEN OTHERS THEN
          n_err := n_err + 1;
          log_tab('ERROR', v_accion, SQLERRM, r.cuit, r.cust_account_id, r.address_id, v_jur, v_tax_name);
      END;

      IF MOD(n_sitios, 500) = 0 AND v_borrador = 'N' THEN
        COMMIT;
      END IF;
    END LOOP;

    IF v_borrador = 'N' THEN
      COMMIT;
    ELSE
      ROLLBACK;
    END IF;

    -- 4) Resumen
    wout('SIRCIP - PROCESO DE PADRON ' || v_periodo || CASE WHEN v_borrador = 'Y' THEN '  *** MODO BORRADOR (sin cambios) ***' END);
    wout('Org ' || v_org || ' - Categoria ' || p_categoria || ' - Request ' || g_request_id);
    wout(RPAD('-', 70, '-'));
    wout(RPAD('Sitios de entrega evaluados', 50) || LPAD(n_sitios, 10));
    wout(RPAD('  Provincia sin jurisdiccion en lookup (WARN)', 50) || LPAD(n_sin_jur, 10));
    wout(RPAD('  Fuera de padron y entrega no adherida (fuera)', 50) || LPAD(n_no_adh, 10));
    wout(RPAD('  En padron con entrega no adherida (Regla 1)', 50) || LPAD(n_fuera_adh, 10));
    wout(RPAD('  Campo 7 = no adherida (WARN)', 50) || LPAD(n_c7_noadh, 10));
    wout(RPAD('  Clase de contribuyente sin condicion (excluidos)', 50) || LPAD(n_excl_cl, 10));
    wout(RPAD('  Excluidos manual (ATTRIBUTE2=Y)', 50) || LPAD(n_excl_y, 10));
    wout(RPAD('Asignaciones por tipo de registro', 50));
    wout(RPAD('  1 - Percepcion general', 50) || LPAD(n_t1, 10));
    wout(RPAD('  2 - Informativo (alicuota A)', 50) || LPAD(n_t2, 10));
    wout(RPAD('  4 - No inscripto', 50) || LPAD(n_t4, 10));
    wout(RPAD('  5 - Sobretasa', 50) || LPAD(n_t5, 10));
    wout(RPAD('Excepciones insertadas', 50) || LPAD(n_ins, 10));
    wout(RPAD('Excepciones extendidas (mismo codigo mes anterior)', 50) || LPAD(n_ext, 10));
    wout(RPAD('Excepciones actualizadas (re-ejecucion)', 50) || LPAD(n_upd, 10));
    wout(RPAD('Excepciones sin cambio', 50) || LPAD(n_igual, 10));
    wout(RPAD('Conflictos (WARN)', 50) || LPAD(n_conf, 10));
    wout(RPAD('Perfiles de cliente creados', 50) || LPAD(n_perfil, 10));
    wout(RPAD('Errores', 50) || LPAD(n_err, 10));
    wout(RPAD('-', 70, '-'));
    wout('Detalle: SELECT * FROM bolinf.xx_sircip_log WHERE request_id = ' || g_request_id);

    -- 25/11/2026: los sitios sin jurisdiccion CM (provincia mal cargada o no reconocida) quedan en el log
    -- y en la salida, pero no generan advertencia en el concurrente.
    IF n_err > 0 OR n_conf > 0 OR n_c7_noadh > 0 THEN
      retcode := '1';
      errbuf  := 'Proceso con advertencias/errores. Ver salida y XX_SIRCIP_LOG.';
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      errbuf  := 'Error general: ' || SQLERRM || ' ' || dbms_utility.format_error_backtrace;
      retcode := '2';
      logf(errbuf);
      log_tab('ERROR', 'GENERAL', errbuf);
  END proceso_padron;

  /* ---------------------------------------------------------------- */
  /* DDJJ mensual: TXT de 17 campos separado por comas                 */
  /* ---------------------------------------------------------------- */
  PROCEDURE ddjj_gen (errbuf      OUT VARCHAR2,
                      retcode     OUT VARCHAR2,
                      p_periodo   IN  VARCHAR2,
                      p_categoria IN  VARCHAR2,
                      p_formato   IN  VARCHAR2) IS   -- TXT = archivo COMARB / CTL = control Excel (XX_SIRCIP_DDJJ_DET)

    v_org      NUMBER;
    v_cat_id   NUMBER;
    v_inicio   DATE;
    v_fin      DATE;
    v_linea    VARCHAR2(2000);
    v_jur      VARCHAR2(3);
    v_province VARCHAR2(240);
    v_tipo_reg NUMBER;
    v_crc      VARCHAR2(2);
    v_letra    VARCHAR2(10);
    v_pv       VARCHAR2(30);
    v_nro      VARCHAR2(30);
    v_tipo_cb  NUMBER;
    v_orig     VARCHAR2(30);
    v_orig_per VARCHAR2(6);
    v_base     NUMBER;
    v_imp      NUMBER;
    v_cant     NUMBER := 0;
    v_total    NUMBER := 0;
    v_warn     NUMBER := 0;
    v_err      NUMBER := 0;
    o_trx_number ra_customer_trx_all.trx_number%TYPE;
    o_trx_date   DATE;
    o_clase      VARCHAR2(20);
    o_id         NUMBER;
    o_metodo     VARCHAR2(30);
    o_site       NUMBER;
    o_usa_bill   VARCHAR2(1);
    o_tax_code   VARCHAR2(50);
    o_tax_rate   NUMBER;
    v_site       NUMBER;
    v_usa_bill   VARCHAR2(1);
    v_incluir    BOOLEAN;
    v_excl       NUMBER := 0;
    v_csv        BOOLEAN := FALSE;
    v_estado     VARCHAR2(30);
    v_motivo     VARCHAR2(2000);
    v_cuenta     VARCHAR2(500);
    v_linea_id   NUMBER := 0;

    CURSOR c_perc IS
      SELECT t.customer_trx_id,
             t.trx_number,
             t.trx_date,
             t.previous_customer_trx_id,
             tt.type clase,
             tt.name tipo_trx,
             t.invoice_currency_code moneda,
             hp.party_name,
             hca.account_number,
             v.vat_tax_id,
             NVL(t.exchange_rate, 1) tc,
             hp.jgzz_fiscal_code || hca.global_attribute12 cuit,
             NVL(t.ship_to_site_use_id, t.bill_to_site_use_id) site_use_id,
             DECODE(t.ship_to_site_use_id, NULL, 'Y', 'N') usa_bill_to,
             v.tax_code,
             v.tax_rate,
             SUM(NVL(l.taxable_amount, 0)) base,
             SUM(NVL(l.extended_amount, 0)) importe
        FROM ra_customer_trx_all       t,
             ra_cust_trx_types_all     tt,
             ra_customer_trx_lines_all l,
             ar_vat_tax_all_b          v,
             hz_cust_accounts_all      hca,
             hz_parties                hp
       WHERE t.org_id             = v_org
         AND t.complete_flag      = 'Y'
         AND t.trx_date     BETWEEN v_inicio AND v_fin
         AND tt.cust_trx_type_id  = t.cust_trx_type_id
         AND tt.org_id            = t.org_id
         AND l.customer_trx_id    = t.customer_trx_id
         AND l.line_type          = 'TAX'
         AND v.vat_tax_id         = l.vat_tax_id
         AND v.global_attribute1  = TO_CHAR(v_cat_id)
         AND v.tax_code      NOT LIKE 'SIRCIP NA%'   -- codigo 'no aplica' de los grupos de impuesto
         AND hca.cust_account_id  = t.bill_to_customer_id
         AND hp.party_id          = hca.party_id
       GROUP BY t.customer_trx_id, t.trx_number, t.trx_date, t.previous_customer_trx_id, tt.type,
                t.exchange_rate, hp.jgzz_fiscal_code, hca.global_attribute12,
                t.ship_to_site_use_id, t.bill_to_site_use_id, v.tax_code, v.tax_rate,
                tt.name, t.invoice_currency_code, hp.party_name, hca.account_number, v.vat_tax_id
      HAVING SUM(NVL(l.extended_amount, 0)) <> 0 OR SUM(NVL(l.taxable_amount, 0)) <> 0
       ORDER BY t.trx_date, t.trx_number;

    PROCEDURE partes (p_trx IN VARCHAR2, p_l OUT VARCHAR2, p_p OUT VARCHAR2, p_n OUT VARCHAR2) IS
    BEGIN
      -- formato esperado L-PPPP-NNNNNNNN
      p_l := UPPER(REGEXP_SUBSTR(p_trx, '[^-]+', 1, 1));
      p_p := REGEXP_SUBSTR(p_trx, '[^-]+', 1, 2);
      p_n := REGEXP_SUBSTR(p_trx, '[^-]+', 1, 3);
    END partes;

    FUNCTION crc_de (p_cuit IN VARCHAR2, p_per IN VARCHAR2) RETURN VARCHAR2 IS
      v NUMBER;
    BEGIN
      SELECT crc INTO v FROM xx_sircip_padron WHERE periodo = p_per AND cuit = p_cuit;
      RETURN TO_CHAR(v);
    EXCEPTION
      WHEN OTHERS THEN
        RETURN NULL;
    END crc_de;

    /* NC: comprobante original. Mismo criterio que el pedido de CAE (registro 20 NC ND):
       1) comprobante original de AR (previous_customer_trx_id: acreditar factura / AutoInvoice)
       2) DFF XXRG4540 de la NC: ATTRIBUTE5 tipo cbte ARCA, ATTRIBUTE6 punto de venta, ATTRIBUTE7 numero
       3) devolucion de OM (interface_header_attribute6 = linea de devolucion)
       4) aplicacion de la NC contra una factura                                      */
    FUNCTION buscar_original (p_id IN NUMBER, p_metodo OUT VARCHAR2) RETURN NUMBER IS
      v  NUMBER;
      vc NUMBER;
    BEGIN
      p_metodo := NULL;
      SELECT previous_customer_trx_id INTO v FROM ra_customer_trx_all WHERE customer_trx_id = p_id;
      IF v IS NOT NULL THEN
        p_metodo := 'CBTE_ORIGINAL_AR';
        RETURN v;
      END IF;

      -- el numero de comprobante se repite entre origenes/anios: mismo cliente (party),
      -- fecha <= NC y la mas reciente
      SELECT MAX(o.customer_trx_id) KEEP (DENSE_RANK FIRST ORDER BY o.trx_date DESC, o.customer_trx_id DESC), COUNT(*)
        INTO v, vc
        FROM ra_customer_trx_all t, ra_customer_trx_all o, hz_cust_accounts_all ct, hz_cust_accounts_all co
       WHERE t.customer_trx_id = p_id
         AND ct.cust_account_id = t.bill_to_customer_id
         AND co.cust_account_id = o.bill_to_customer_id
         AND co.party_id = ct.party_id
         AND o.trx_date <= t.trx_date
         AND t.attribute_category = 'XXRG4540'   -- DFF comprobante asociado RG4540
         AND REGEXP_LIKE(t.attribute6, '^[0-9]+$')
         AND REGEXP_LIKE(t.attribute7, '^[0-9]+$')
         AND o.org_id = t.org_id
         AND o.complete_flag = 'Y'
         AND o.trx_number = DECODE(t.attribute5, '01', 'A', '02', 'A', '06', 'B', '07', 'B',
                                                  '11', 'C', '12', 'C', '19', 'E', '20', 'E', '51', 'M', '52', 'M')
                            || '-' || LPAD(CASE WHEN REGEXP_LIKE(t.attribute6, '^[0-9]+$') THEN TO_CHAR(TO_NUMBER(t.attribute6)) END, 4, '0')
                            || '-' || LPAD(CASE WHEN REGEXP_LIKE(t.attribute7, '^[0-9]+$') THEN TO_CHAR(TO_NUMBER(t.attribute7)) END, 8, '0');
      IF vc >= 1 THEN
        p_metodo := 'DFF_CBTE_ASOCIADO';
        RETURN v;
      END IF;

      SELECT MAX(ractl.customer_trx_id)
        INTO v
        FROM ra_customer_trx_all t, oe_order_lines_all oel, ra_customer_trx_lines_all ractl
       WHERE t.customer_trx_id = p_id
         AND oel.line_id = CASE WHEN REGEXP_LIKE(t.interface_header_attribute6, '^[0-9]+$')
                                THEN TO_NUMBER(t.interface_header_attribute6) END
         AND ractl.customer_trx_line_id = oel.reference_customer_trx_line_id;
      IF v IS NOT NULL THEN
        p_metodo := 'DEVOLUCION_OM';
        RETURN v;
      END IF;

      SELECT MAX(a.applied_customer_trx_id), COUNT(DISTINCT a.applied_customer_trx_id)
        INTO v, vc
        FROM ar_receivable_applications_all a
       WHERE a.customer_trx_id = p_id
         AND a.application_type = 'CM'
         AND a.status = 'APP'
         AND a.display = 'Y';
      IF vc = 1 THEN
        p_metodo := 'APLICACION';
        RETURN v;
      END IF;

      -- 5) NC sin vinculo (ej. NC FCE de anticipos): factura del mismo cliente (party), de los
      --    ultimos 3 meses, con percepcion SIRCIP igual a la que devuelve la NC. Solo si hay una.
      SELECT MAX(o.customer_trx_id), COUNT(*)
        INTO v, vc
        FROM ra_customer_trx_all t, ra_customer_trx_all o, ra_cust_trx_types_all ot,
             hz_cust_accounts_all ct, hz_cust_accounts_all co
       WHERE t.customer_trx_id = p_id
         AND ct.cust_account_id = t.bill_to_customer_id
         AND co.cust_account_id = o.bill_to_customer_id
         AND co.party_id = ct.party_id
         AND o.org_id = t.org_id
         AND o.complete_flag = 'Y'
         AND ot.cust_trx_type_id = o.cust_trx_type_id AND ot.org_id = o.org_id
         AND ot.type IN ('INV', 'DM')
         AND o.trx_date <= t.trx_date
         AND o.trx_date >= ADD_MONTHS(TRUNC(t.trx_date, 'MM'), -3)
         AND (SELECT SUM(l.extended_amount)
                FROM ra_customer_trx_lines_all l, ar_vat_tax_all_b vt
               WHERE l.customer_trx_id = o.customer_trx_id AND l.line_type = 'TAX'
                 AND vt.vat_tax_id = l.vat_tax_id AND vt.global_attribute1 = TO_CHAR(v_cat_id)
                 AND vt.tax_code NOT LIKE 'SIRCIP NA%')
             = -(SELECT SUM(l.extended_amount)
                   FROM ra_customer_trx_lines_all l, ar_vat_tax_all_b vt
                  WHERE l.customer_trx_id = t.customer_trx_id AND l.line_type = 'TAX'
                    AND vt.vat_tax_id = l.vat_tax_id AND vt.global_attribute1 = TO_CHAR(v_cat_id)
                    AND vt.tax_code NOT LIKE 'SIRCIP NA%'
                 HAVING SUM(l.extended_amount) <> 0);
      IF vc = 1 THEN
        p_metodo := 'IMPORTE_PERCEPCION';
        RETURN v;
      END IF;
      RETURN NULL;
    EXCEPTION
      WHEN OTHERS THEN
        RETURN NULL;
    END buscar_original;

    /* control Excel */
    PROCEDURE motivo (p IN VARCHAR2) IS
    BEGIN
      v_motivo := SUBSTR(v_motivo || CASE WHEN v_motivo IS NOT NULL THEN ' | ' END || p, 1, 2000);
    END motivo;



  BEGIN
    retcode      := '0';
    g_request_id := NVL(fnd_global.conc_request_id, -1);
    v_csv        := (UPPER(p_formato) = 'CTL');
    g_proceso    := CASE WHEN v_csv THEN 'DDJJ_CTL' ELSE 'DDJJ' END;
    IF v_csv THEN
      DELETE FROM bolinf.xx_sircip_ddjj_det WHERE request_id = g_request_id;   -- re-ejecucion desde TOAD (-1)
    END IF;
    g_periodo    := p_periodo;
    g_cache_jur.DELETE;

    v_org := NVL(mo_global.get_current_org_id, TO_NUMBER(fnd_profile.value('ORG_ID')));
    mo_global.set_policy_context('S', v_org);

    IF NOT REGEXP_LIKE(NVL(p_periodo, 'x'), '^[0-9]{6}$') THEN
      errbuf := 'Periodo invalido (AAAAMM): ' || p_periodo;
      retcode := '2';
      RETURN;
    END IF;
    v_inicio := TO_DATE(p_periodo || '01', 'YYYYMMDD');
    v_fin    := LAST_DAY(v_inicio) + 1 - 1 / 86400;

    BEGIN
      SELECT tax_category_id INTO v_cat_id
        FROM jl_zz_ar_tx_categ_all
       WHERE tax_category = p_categoria AND org_id = v_org;
    EXCEPTION
      WHEN OTHERS THEN
        errbuf := 'No existe la categoria ' || p_categoria || ' en la org ' || v_org;
        retcode := '2';
        RETURN;
    END;

    logf('SIRCIP - DDJJ ' || CASE WHEN v_csv THEN '(control Excel) ' END || 'periodo ' || p_periodo ||
         ' org ' || v_org || ' categoria ' || p_categoria);


    FOR r IN c_perc LOOP
      v_incluir    := TRUE;
      v_estado     := 'INCLUIDO';
      v_motivo     := NULL;
      v_site       := r.site_use_id;
      v_usa_bill   := r.usa_bill_to;
      v_orig       := NULL;
      v_orig_per   := TO_CHAR(r.trx_date, 'YYYYMM');
      v_tipo_reg   := tipo_registro(r.tax_code, r.tax_rate);
      v_jur        := NULL;
      v_province   := NULL;
      v_crc        := NULL;
      v_linea      := NULL;
      o_id         := NULL;
      o_metodo     := NULL;
      o_trx_number := NULL;
      o_trx_date   := NULL;

      /* ---- Nota de credito: devolucion de percepcion (Guia COMARB) ---- */
      IF r.clase = 'CM' THEN
        o_id := buscar_original(r.customer_trx_id, o_metodo);
        IF o_id IS NULL THEN
          v_incluir := FALSE;
          v_estado  := 'ERROR - NO INCLUIDO';
          v_err := v_err + 1;
          motivo('NC sin comprobante original (cargar el DFF XXRG4540 o acreditar la factura)');
          log_tab('ERROR', 'NC_SIN_ORIGINAL', r.trx_number || ': NC sin comprobante original (cargar el comprobante asociado en el DFF de la NC). No se incluye',
                  r.cuit, NULL, NULL, NULL, r.tax_code, r.customer_trx_id);
        ELSE
          SELECT o.trx_number, o.trx_date, ot.type,
                 NVL(o.ship_to_site_use_id, o.bill_to_site_use_id), DECODE(o.ship_to_site_use_id, NULL, 'Y', 'N')
            INTO o_trx_number, o_trx_date, o_clase, o_site, o_usa_bill
            FROM ra_customer_trx_all o, ra_cust_trx_types_all ot
           WHERE o.customer_trx_id = o_id
             AND ot.cust_trx_type_id = o.cust_trx_type_id
             AND ot.org_id = o.org_id;
          v_site     := o_site;                          -- jurisdiccion de la factura original
          v_usa_bill := o_usa_bill;

          -- percepcion SIRCIP de la factura original (la de mayor importe)
          SELECT MAX(v2.tax_code) KEEP (DENSE_RANK FIRST ORDER BY ABS(l2.extended_amount) DESC),
                 MAX(v2.tax_rate) KEEP (DENSE_RANK FIRST ORDER BY ABS(l2.extended_amount) DESC)
            INTO o_tax_code, o_tax_rate
            FROM ra_customer_trx_lines_all l2, ar_vat_tax_all_b v2
           WHERE l2.customer_trx_id = o_id
             AND l2.line_type = 'TAX'
             AND NVL(l2.extended_amount, 0) <> 0
             AND v2.vat_tax_id = l2.vat_tax_id
             AND v2.global_attribute1 = TO_CHAR(v_cat_id)
             AND v2.tax_code NOT LIKE 'SIRCIP NA%';

          IF o_tax_code IS NULL THEN
            -- factura sin percepcion SIRCIP (ej. anterior al 01/12/2026): se devuelve por el aplicativo provincial
            v_incluir := FALSE;
            v_estado  := 'EXCLUIDO';
            v_excl := v_excl + 1;
            motivo('Factura original sin percepcion SIRCIP: devolver por aplicativo provincial');
            log_tab('WARN', 'NC_ORIGINAL_SIN_SIRCIP', r.trx_number || ': la factura ' || o_trx_number || ' (' ||
                    TO_CHAR(o_trx_date, 'DD/MM/YYYY') || ') no tiene percepcion SIRCIP. No va en la DDJJ SIRCIP, devolver por aplicativo provincial',
                    r.cuit, NULL, NULL, NULL, r.tax_code, r.customer_trx_id);
          ELSIF MONTHS_BETWEEN(TRUNC(r.trx_date, 'MM'), TRUNC(o_trx_date, 'MM')) > 3 THEN
            v_incluir := FALSE;
            v_estado  := 'EXCLUIDO';
            v_excl := v_excl + 1;
            motivo('Factura original con mas de 3 meses: COMARB la rechaza');
            log_tab('WARN', 'NC_FUERA_PLAZO', r.trx_number || ': la factura ' || o_trx_number || ' (' ||
                    TO_CHAR(o_trx_date, 'DD/MM/YYYY') || ') tiene mas de 3 meses. COMARB la rechaza, no se incluye',
                    r.cuit, NULL, NULL, NULL, r.tax_code, r.customer_trx_id);
          ELSE
            IF tipo_registro(o_tax_code, o_tax_rate) <> v_tipo_reg OR o_tax_rate <> r.tax_rate THEN
              v_warn := v_warn + 1;
              motivo('Codigo de la NC distinto al de la factura (' || o_tax_code || ')');
              log_tab('WARN', 'NC_DISTINTO_CODIGO', r.trx_number || ': codigo de la NC ' || r.tax_code ||
                      ' distinto al de la factura ' || o_trx_number || ' (' || o_tax_code || ')',
                      r.cuit, NULL, NULL, NULL, r.tax_code, r.customer_trx_id);
            END IF;
            DECLARE
              ol VARCHAR2(10); op VARCHAR2(30); onr VARCHAR2(30);
            BEGIN
              partes(o_trx_number, ol, op, onr);
              v_orig := LPAD(tipo_cbte(o_clase, ol), 3, '0') || ol ||
                        LPAD(NVL(op, '0'), 5, '0') || LPAD(NVL(onr, '0'), 8, '0');
            END;
            v_orig_per := TO_CHAR(o_trx_date, 'YYYYMM');   -- CRC del padron con que se percibio
            log_tab('INFO', 'NC_ORIGINAL', r.trx_number || ' -> ' || o_trx_number || ' (' || o_metodo || ')',
                    r.cuit, NULL, NULL, NULL, r.tax_code, r.customer_trx_id);
          END IF;
        END IF;
      END IF;

      -- jurisdiccion de entrega (NC: la de la factura original)
      BEGIN
        SELECT hl.province
          INTO v_province
          FROM hz_cust_site_uses_all su, hz_cust_acct_sites_all hs, hz_party_sites ps, hz_locations hl
         WHERE su.site_use_id = v_site
           AND hs.cust_acct_site_id = su.cust_acct_site_id
           AND ps.party_site_id = hs.party_site_id
           AND hl.location_id = ps.location_id;
      EXCEPTION
        WHEN OTHERS THEN
          v_province := NULL;
      END;
      v_jur := jurisdiccion_provincia(v_province);
      partes(r.trx_number, v_letra, v_pv, v_nro);
      v_tipo_cb := tipo_cbte(r.clase, v_letra);
      v_base := ROUND(r.base * r.tc, 2);
      v_imp  := ROUND(r.importe * r.tc, 2);

      IF v_incluir THEN
        IF v_jur IS NULL THEN
          v_err := v_err + 1;
          v_estado := 'INCLUIDO CON ERROR';
          motivo('Provincia de entrega sin jurisdiccion (' || v_province || ')');
          log_tab('ERROR', 'SIN_JURISDICCION', r.trx_number || ': provincia de entrega sin jurisdiccion (' || v_province || ')',
                  r.cuit, NULL, NULL, NULL, r.tax_code, r.customer_trx_id);
        END IF;
        IF v_usa_bill = 'Y' THEN
          v_warn := v_warn + 1;
          motivo('Sin sitio de entrega, se usa la provincia de facturacion');
          log_tab('WARN', 'SIN_SHIP_TO', r.trx_number || ': sin sitio de entrega, se usa la provincia de facturacion',
                  r.cuit, NULL, NULL, v_jur, r.tax_code, r.customer_trx_id);
        END IF;
        IF NOT REGEXP_LIKE(NVL(v_letra, 'x'), '^[ABCEM]$') OR NOT REGEXP_LIKE(NVL(v_pv, 'x'), '^[0-9]{1,5}$')
           OR NOT REGEXP_LIKE(NVL(v_nro, 'x'), '^[0-9]{1,8}$') THEN
          v_err := v_err + 1;
          v_estado := 'INCLUIDO CON ERROR';
          motivo('Numero de comprobante sin formato L-PPPPP-NNNNNNNN');
          log_tab('ERROR', 'NUMERO_CBTE', r.trx_number || ': no respeta el formato L-PPPPP-NNNNNNNN',
                  r.cuit, NULL, NULL, v_jur, r.tax_code, r.customer_trx_id);
        END IF;

        IF v_tipo_reg = 4 THEN
          v_crc := NULL;
        ELSE
          v_crc := crc_de(r.cuit, v_orig_per);
          IF v_crc IS NULL THEN
            v_err := v_err + 1;
            v_estado := 'INCLUIDO CON ERROR';
            motivo('CUIT sin CRC en padron ' || v_orig_per);
            log_tab('ERROR', 'SIN_CRC', r.trx_number || ': CUIT sin CRC en padron ' || v_orig_per,
                    r.cuit, NULL, NULL, v_jur, r.tax_code, r.customer_trx_id);
          END IF;
        END IF;

        IF ABS(ROUND(v_base * r.tax_rate / 100, 2) - v_imp) > 0.01 THEN
          v_warn := v_warn + 1;
          motivo('Percibido distinto de base x alicuota (' || fmt_num(ROUND(v_base * r.tax_rate / 100, 2)) || ')');
          log_tab('WARN', 'IMPORTE', r.trx_number || ': percibido ' || fmt_num(v_imp) || ' <> base x alicuota ' ||
                  fmt_num(ROUND(v_base * r.tax_rate / 100, 2)), r.cuit, NULL, NULL, v_jur, r.tax_code, r.customer_trx_id);
        END IF;

        v_linea := r.cuit                                   || ',' ||  -- 1  CUIT
                   v_crc                                    || ',' ||  -- 2  CRC (NC: el del padron de la factura)
                   TO_CHAR(r.trx_date, 'DD/MM/YYYY')        || ',' ||  -- 3  fecha percepcion / devolucion
                   '1'                                      || ',' ||  -- 4  regimen general
                   v_tipo_reg                               || ',' ||  -- 5  tipo registro (NC: 1, 4 o 5)
                   '0'                                      || ',' ||  -- 6  operacion exceptuada
                   v_jur                                    || ',' ||  -- 7  jurisdiccion entrega (NC: la de la factura)
                   v_tipo_cb                                || ',' ||  -- 8  tipo comprobante (NC 102 / 106)
                   v_letra                                  || ',' ||  -- 9  letra
                   CASE WHEN REGEXP_LIKE(v_pv, '^[0-9]+$') THEN TO_CHAR(TO_NUMBER(v_pv)) END || ',' ||  -- 10 punto de venta
                   CASE WHEN REGEXP_LIKE(v_nro, '^[0-9]+$') THEN TO_CHAR(TO_NUMBER(v_nro)) END || ',' || -- 11 numero
                   fmt_num(v_base)                          || ',' ||  -- 12 monto sujeto (NC negativo)
                   fmt_num(r.tax_rate)                      || ',' ||  -- 13 alicuota
                   fmt_num(v_imp)                           || ',' ||  -- 14 monto percibido (NC negativo)
                   v_orig                                   || ',' ||  -- 15 cbte original (NC)
                   ''                                       || ',' ||  -- 16 CRC devoluciones (vacio)
                   'A';                                                -- 17 ABM
        IF NOT v_csv THEN
          wout(v_linea);
        END IF;
        log_tab('INFO', 'LINEA', v_linea, r.cuit, NULL, NULL, v_jur, r.tax_code, r.customer_trx_id);
        v_cant  := v_cant + 1;
        v_total := v_total + v_imp;
      END IF;

      /* ---- fila del control Excel (todas: incluidas, excluidas y con error) ---- */
      IF v_csv THEN
        BEGIN
          SELECT CASE WHEN COUNT(DISTINCT gcc.concatenated_segments) > 1 THEN 'VARIAS: ' END
                 || MAX(gcc.concatenated_segments)
            INTO v_cuenta
            FROM ra_customer_trx_lines_all l, ra_cust_trx_line_gl_dist_all d, gl_code_combinations_kfv gcc
           WHERE l.customer_trx_id = r.customer_trx_id
             AND l.line_type = 'TAX'
             AND l.vat_tax_id = r.vat_tax_id
             AND d.customer_trx_line_id = l.customer_trx_line_id
             AND d.account_class = 'TAX'
             AND gcc.code_combination_id = d.code_combination_id;
        EXCEPTION
          WHEN OTHERS THEN
            v_cuenta := NULL;
        END;
        v_linea_id := v_linea_id + 1;
        INSERT INTO bolinf.xx_sircip_ddjj_det
          (request_id, linea_id, periodo, estado, motivo, fecha, tipo_trx, clase, comprobante, letra, pv, numero,
           cuit, razon_social, nro_cliente, provincia_entrega, jurisdiccion, nombre_jurisdiccion, codigo_impuesto,
           tipo_registro, desc_tipo_registro, tipo_cbte_sircip, alicuota, moneda, tipo_cambio, base_moneda_cbte,
           percibido_moneda_cbte, base_ars, percibido_ars, crc, periodo_padron, factura_original,
           fecha_factura_original, busqueda_original, campo_15, cuenta_contable, linea_ddjj, customer_trx_id,
           creation_date)
        VALUES
          (g_request_id, v_linea_id, p_periodo, v_estado, v_motivo, r.trx_date, r.tipo_trx, r.clase, r.trx_number,
           v_letra, v_pv, v_nro, r.cuit, r.party_name, r.account_number, v_province, v_jur,
           nombre_jurisdiccion(v_jur), r.tax_code, v_tipo_reg,
           CASE v_tipo_reg WHEN 1 THEN 'Percepcion general' WHEN 2 THEN 'Informativo (alicuota 0)'
                           WHEN 4 THEN 'No inscripto' WHEN 5 THEN 'Sobretasa (falta de alta)' END,
           v_tipo_cb, r.tax_rate, r.moneda, r.tc, r.base, r.importe, v_base, v_imp, v_crc, v_orig_per,
           o_trx_number, o_trx_date, o_metodo, v_orig, v_cuenta, v_linea, r.customer_trx_id, SYSDATE);
      END IF;
    END LOOP;

    logf('Registros: ' || v_cant || '  Monto percibido total: ' || fmt_num(v_total));
    logf('Advertencias: ' || v_warn || '  Errores: ' || v_err || '  NC excluidas (no SIRCIP / fuera de plazo): ' || v_excl);
    logf('Detalle: SELECT * FROM bolinf.xx_sircip_log WHERE request_id = ' || g_request_id || ' AND nivel <> ''INFO''');
    log_tab('INFO', 'TOTAL', 'Registros ' || v_cant || ' Monto ' || fmt_num(v_total));

    IF v_err > 0 THEN
      retcode := '1';
      errbuf  := v_err || ' registros con error. Ver log y XX_SIRCIP_LOG antes de presentar.';
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      errbuf  := 'Error general: ' || SQLERRM || ' ' || dbms_utility.format_error_backtrace;
      retcode := '2';
      logf(errbuf);
      log_tab('ERROR', 'GENERAL', errbuf);
  END ddjj_gen;

  PROCEDURE ddjj (errbuf      OUT VARCHAR2,
                  retcode     OUT VARCHAR2,
                  p_periodo   IN  VARCHAR2,
                  p_categoria IN  VARCHAR2 DEFAULT 'TOPSI') IS
  BEGIN
    ddjj_gen(errbuf, retcode, p_periodo, p_categoria, 'TXT');
    -- termina Normal: los comprobantes con error quedan en el log (XX_SIRCIP_LOG) y en el
    -- control Excel (ESTADO / MOTIVO); solo un error del proceso (retcode 2) lo hace fallar
    IF retcode = '1' THEN
      logf('ATENCION: ' || errbuf || ' Revisar el control Excel (XX AR SIRCIP Control DDJJ) antes de presentar.');
      retcode := '0';
      errbuf  := NULL;
    END IF;
  END ddjj;

  PROCEDURE ddjj_control (errbuf      OUT VARCHAR2,
                          retcode     OUT VARCHAR2,
                          p_periodo   IN  VARCHAR2,
                          p_categoria IN  VARCHAR2 DEFAULT 'TOPSI') IS
    -- Excel serial (dias desde 30/12/1899) para las fechas del template Excel de XML Publisher
    c_base DATE := TO_DATE('1900/01/01', 'YYYY/MM/DD') - 2;

    FUNCTION f_cursor RETURN SYS_REFCURSOR IS
      c SYS_REFCURSOR;
    BEGIN
      OPEN c FOR
        SELECT p_periodo periodo,
               p_categoria categoria,
               DBMS_XMLGEN.CONVERT((SELECT name FROM hr_operating_units WHERE organization_id = mo_global.get_current_org_id)) unidad_operativa,
               TRUNC(SYSDATE) - c_base fecha_emision,
               g_request_id solicitud,
               (SELECT COUNT(*) FROM bolinf.xx_sircip_ddjj_det d WHERE d.request_id = g_request_id AND d.estado LIKE 'INCLUIDO%') reg_incluidos,
               (SELECT COUNT(*) FROM bolinf.xx_sircip_ddjj_det d WHERE d.request_id = g_request_id AND d.estado NOT LIKE 'INCLUIDO%') reg_no_incluidos,
               (SELECT SUM(d.percibido_ars) FROM bolinf.xx_sircip_ddjj_det d WHERE d.request_id = g_request_id AND d.estado LIKE 'INCLUIDO%') total_percibido,
               CURSOR (SELECT d.estado,
                              DBMS_XMLGEN.CONVERT(d.motivo) motivo,
                              d.fecha - c_base fecha,
                              DBMS_XMLGEN.CONVERT(d.tipo_trx) tipo_trx,
                              d.clase,
                              d.comprobante,
                              d.letra,
                              d.pv,
                              d.numero,
                              d.cuit,
                              DBMS_XMLGEN.CONVERT(d.razon_social) razon_social,
                              d.nro_cliente,
                              DBMS_XMLGEN.CONVERT(d.provincia_entrega) provincia_entrega,
                              d.jurisdiccion,
                              DBMS_XMLGEN.CONVERT(d.nombre_jurisdiccion) nombre_jurisdiccion,
                              d.codigo_impuesto,
                              d.tipo_registro,
                              d.desc_tipo_registro,
                              d.tipo_cbte_sircip,
                              d.alicuota,
                              d.moneda,
                              d.tipo_cambio,
                              d.base_moneda_cbte,
                              d.percibido_moneda_cbte,
                              d.base_ars,
                              d.percibido_ars,
                              d.crc,
                              d.periodo_padron,
                              d.factura_original,
                              d.fecha_factura_original - c_base fecha_factura_original,
                              d.busqueda_original,
                              d.campo_15,
                              d.cuenta_contable,
                              d.linea_ddjj
                         FROM bolinf.xx_sircip_ddjj_det d
                        WHERE d.request_id = g_request_id
                        ORDER BY d.linea_id) AS g_lineas
          FROM dual;
      RETURN c;
    END f_cursor;
  BEGIN
    ddjj_gen(errbuf, retcode, p_periodo, p_categoria, 'CTL');
    COMMIT;
    IF NVL(retcode, '0') <> '2' THEN
      xx_reportes_pkg.cursortooutput(p_cursor   => f_cursor,
                                     p_encoding => xx_reportes_pkg.xml_encoding_win1252);
      -- el control termina Normal: los errores se ven en el Excel (ESTADO / MOTIVO)
      IF retcode = '1' THEN
        logf('Hay registros con error: ver columnas ESTADO y MOTIVO del Excel. ' || errbuf);
      END IF;
      retcode := '0';
      errbuf  := NULL;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      errbuf  := 'Error control DDJJ: ' || SQLERRM || ' ' || dbms_utility.format_error_backtrace;
      retcode := '2';
      logf(errbuf);
  END ddjj_control;

END xx_sircip_pkg;
/
SHOW ERRORS PACKAGE BODY apps.xx_sircip_pkg

PROMPT >>> 2b. Permiso para los paquetes de impresion (BOLINF)
GRANT EXECUTE ON apps.xx_sircip_pkg TO bolinf;

PROMPT >>> 3. Estado de compilacion
SELECT owner, object_name, object_type, status, last_ddl_time
  FROM dba_objects
 WHERE owner = 'APPS' AND object_name = 'XX_SIRCIP_PKG';

PROMPT >>> 4. Errores de compilacion (esperado 0 filas)
SELECT type, line, position, text FROM dba_errors
 WHERE owner = 'APPS' AND name = 'XX_SIRCIP_PKG' ORDER BY type, sequence;

PROMPT >>> 5. Prueba funciones: campo 7 del ejemplo de la guia (5214252222222225522522550)
PROMPT     Esperado: 901=5, 902=5, 903=2, 904=2, 905=5, 921=4, 922=1, 923=2, 924=5
SELECT 900 + LEVEL jur,
       apps.xx_sircip_pkg.estado_jur('5214252222222225522522550', TO_CHAR(900 + LEVEL)) estado
  FROM dual CONNECT BY LEVEL <= 24;

PROMPT >>> 6. Prueba funciones: nombres de codigo y tipo de registro
SELECT apps.xx_sircip_pkg.nombre_tax_code('GE', 2.5) general,
       apps.xx_sircip_pkg.nombre_tax_code('ST', 3.5) sobretasa,
       apps.xx_sircip_pkg.nombre_tax_code('NI', 2)   no_inscripto,
       apps.xx_sircip_pkg.tipo_registro('SIRCIP 0.00', 0)    t2,
       apps.xx_sircip_pkg.tipo_registro('SIRCIP 2.50', 2.5)  t1,
       apps.xx_sircip_pkg.tipo_registro('SIRCIP NI 2.00', 2) t4,
       apps.xx_sircip_pkg.tipo_registro('SIRCIP ST 3.50', 3.5) t5,
       apps.xx_sircip_pkg.tipo_cbte('INV','A') fa, apps.xx_sircip_pkg.tipo_cbte('CM','A') nca,
       apps.xx_sircip_pkg.tipo_cbte('INV','E') fe
  FROM dual;

PROMPT >>> 6b. Prueba leyenda con la factura A-0058-00035214 (esperado NI: por no inscripto en Chaco 2%)
SELECT t.trx_number, apps.xx_sircip_pkg.jurisdiccion_trx(t.customer_trx_id) jur,
       apps.xx_sircip_pkg.leyenda('SIRCIP NI 2.00', 2, t.customer_trx_id) ley_ni,
       apps.xx_sircip_pkg.leyenda('SIRCIP ST 2.40', 2.4, t.customer_trx_id) ley_st,
       apps.xx_sircip_pkg.leyenda('SIRCIP 1.40', 1.4, t.customer_trx_id) ley_ge
  FROM ra_customer_trx_all t
 WHERE t.org_id = 83 AND t.trx_number = 'A-0058-00035214';

PROMPT >>> 7. Prueba funciones: provincias de sitios de entrega (todas las UO) -> jurisdiccion
SELECT hl.province, apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province) jurisdiccion, COUNT(*) sitios
  FROM hz_cust_acct_sites_all s, hz_cust_site_uses_all su, hz_party_sites ps, hz_locations hl
 WHERE s.status = 'A'
   AND su.cust_acct_site_id = s.cust_acct_site_id AND su.site_use_code = 'SHIP_TO' AND su.status = 'A'
   AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
 GROUP BY hl.province
 ORDER BY 3 DESC;

PROMPT ===== FIN =====
SPOOL OFF
