-- =====================================================================
-- 03_lookups.sql   (APPS, TAAA1I / PAAA1I)  -- Ejecutar como script (F5) en Toad
-- Integración Sourced -> EBS: lookups FND de configuración.
-- Se mantienen desde la aplicación: Desarrollador de Aplicaciones > Aplicación > Lookups
-- (Application Object Library). Nivel de personalización "Usuario": se pueden
-- agregar, modificar o desactivar valores sin tocar la base.
--
--   XX_SRC_PARAMETROS       código = parámetro                  tag = valor
--   XX_SRC_TERMINOS_PAGO    código = payment_terms_code Sourced tag = nombre AP_TERMS
--   XX_SRC_SITIOS_PROVEEDOR código = nº proveedor EBS           tag = VENDOR_SITE_CODE (OU 83)
--   XX_SRC_COMPRADORES      código = nº empleado del comprador  tag = email en Sourced
--   XX_SRC_MONEDAS          código = moneda Sourced (ISO)       tag = moneda EBS (ARS -> PES)
-- El valor va en TAG porque no es traducible: se edita desde la pantalla en cualquier
-- idioma y vale para todos. Significado y descripción son solo informativos.
--
-- Re-ejecutable: no duplica tipos ni valores existentes.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\03_lookups.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 50000
SET SERVEROUTPUT ON SIZE UNLIMITED
COLUMN lookup_type FORMAT A25
COLUMN lookup_code FORMAT A20
COLUMN meaning     FORMAT A45
COLUMN tag         FORMAT A40
COLUMN control     FORMAT A30
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\03_lookups.txt"

-- Idioma de sesión = idioma base de EBS (las APIs de lookups lo usan como idioma origen)
ALTER SESSION SET NLS_LANGUAGE = 'AMERICAN';

PROMPT >>> 1. Creación de tipos y valores
DECLARE
  l_user  NUMBER;
  l_appl  NUMBER;

  PROCEDURE tipo (p_type IN VARCHAR2, p_meaning IN VARCHAR2, p_desc IN VARCHAR2) IS
    l_rowid VARCHAR2(64);
    l_cnt   NUMBER;
  BEGIN
    SELECT COUNT(*) INTO l_cnt
      FROM fnd_lookup_types
     WHERE lookup_type = p_type AND security_group_id = 0 AND view_application_id = 3;
    IF l_cnt > 0 THEN
      DBMS_OUTPUT.put_line('Tipo ya existe : ' || p_type);
      RETURN;
    END IF;
    fnd_lookup_types_pkg.insert_row(
        x_rowid               => l_rowid,
        x_lookup_type         => p_type,
        x_security_group_id   => 0,
        x_view_application_id => 3,
        x_application_id      => l_appl,
        x_customization_level => 'U',
        x_meaning             => p_meaning,
        x_description         => p_desc,
        x_creation_date       => SYSDATE,
        x_created_by          => l_user,
        x_last_update_date    => SYSDATE,
        x_last_updated_by     => l_user,
        x_last_update_login   => 0);
    DBMS_OUTPUT.put_line('Tipo creado    : ' || p_type);
  END tipo;

  PROCEDURE valor (p_type IN VARCHAR2, p_code IN VARCHAR2, p_meaning IN VARCHAR2, p_tag IN VARCHAR2) IS
    l_rowid VARCHAR2(64);
    l_cnt   NUMBER;
  BEGIN
    SELECT COUNT(*) INTO l_cnt
      FROM fnd_lookup_values
     WHERE lookup_type = p_type AND lookup_code = p_code
       AND security_group_id = 0 AND view_application_id = 3;
    IF l_cnt > 0 THEN
      DBMS_OUTPUT.put_line('  ya existe    : ' || p_type || '.' || p_code);
      RETURN;
    END IF;
    fnd_lookup_values_pkg.insert_row(
        x_rowid               => l_rowid,
        x_lookup_type         => p_type,
        x_security_group_id   => 0,
        x_view_application_id => 3,
        x_lookup_code         => p_code,
        x_tag                 => p_tag,
        x_attribute_category  => NULL,
        x_attribute1  => NULL, x_attribute2  => NULL, x_attribute3  => NULL,
        x_attribute4  => NULL, x_attribute5  => NULL, x_attribute6  => NULL,
        x_attribute7  => NULL, x_attribute8  => NULL, x_attribute9  => NULL,
        x_attribute10 => NULL, x_attribute11 => NULL, x_attribute12 => NULL,
        x_attribute13 => NULL, x_attribute14 => NULL, x_attribute15 => NULL,
        x_enabled_flag        => 'Y',
        x_start_date_active   => TO_DATE('01/01/2000', 'DD/MM/YYYY'),
        x_end_date_active     => NULL,
        x_territory_code      => NULL,
        x_meaning             => p_meaning,
        x_description         => NULL,
        x_creation_date       => SYSDATE,
        x_created_by          => l_user,
        x_last_update_date    => SYSDATE,
        x_last_updated_by     => l_user,
        x_last_update_login   => 0);
    DBMS_OUTPUT.put_line('  valor creado : ' || p_type || '.' || p_code);
  END valor;

BEGIN
  SELECT NVL(MAX(user_id), 0) INTO l_user FROM fnd_user WHERE user_name = 'JARRESE';
  SELECT application_id INTO l_appl FROM fnd_application WHERE application_short_name = 'XBOL';

  -- ---------- Parámetros ----------
  tipo('XX_SRC_PARAMETROS', 'XX Sourced - Parámetros',
       'Integración Sourced -> OC EBS. Código = parámetro, Tag = valor');
  valor('XX_SRC_PARAMETROS', 'ORG_ID',           'Unidad operativa',                         '83');
  valor('XX_SRC_PARAMETROS', 'MATCH_REQ_LINE',   'Identificación de la línea de SC (LINE_NUM / LINE_ID)', 'LINE_NUM');
  valor('XX_SRC_PARAMETROS', 'APROBAR',          'Enviar la OC a aprobación al crearla (Y/N)', 'N');
  valor('XX_SRC_PARAMETROS', 'RATE_TYPE',        'Tipo de cambio OC en moneda extranjera (User = el de Sourced)', 'User');
  valor('XX_SRC_PARAMETROS', 'DEFAULT_AGENT_ID', 'Comprador por defecto (PO_AGENTS.AGENT_ID)', NULL);
  valor('XX_SRC_PARAMETROS', 'QTY_TOLERANCIA',   'Tolerancia de cantidad adjudicada vs SC',   '0');
  valor('XX_SRC_PARAMETROS', 'GENERAR_PDF',      'Generar el PDF de la OC aprobada con XXPOCSTD (Y/N)', 'Y');
  valor('XX_SRC_PARAMETROS', 'PDF_DIR',          'Directorio de la base con las salidas de concurrentes', 'DIR_OUT');
  valor('XX_SRC_PARAMETROS', 'PDF_LOGO',         'Logo para XXPOCSTD (vacío = el de la última impresión de la OU)', NULL);
  valor('XX_SRC_PARAMETROS', 'FECHA_DESDE',      'Importar solo OC adjudicadas desde (YYYY-MM-DD, vacío = todas)', NULL);

  -- ---------- Condiciones de pago (equivalencias confirmadas) ----------
  tipo('XX_SRC_TERMINOS_PAGO', 'XX Sourced - Condiciones de pago',
       'Código = payment_terms_code de Sourced, Tag = nombre de la condición de pago en EBS');
  valor('XX_SRC_TERMINOS_PAGO', 'IMM',    'Immediate Payment', 'Contado');
  valor('XX_SRC_TERMINOS_PAGO', 'ADV100', 'Advance Payment',   'Anticipo');
  valor('XX_SRC_TERMINOS_PAGO', 'NET7',   'Net 7 Days',        '7 Dias');
  valor('XX_SRC_TERMINOS_PAGO', 'NET10',  'Net 10 Days',       '10 Dias');
  valor('XX_SRC_TERMINOS_PAGO', 'NET15',  'Net 15 Days',       '15 Dias');
  valor('XX_SRC_TERMINOS_PAGO', 'NET20',  'Net 20 Days',       '20 Dias');
  valor('XX_SRC_TERMINOS_PAGO', 'NET21',  'Net 21 Days',       '21 Dias');
  valor('XX_SRC_TERMINOS_PAGO', 'NET30',  'Net 30 Days',       '30 Dias');
  valor('XX_SRC_TERMINOS_PAGO', 'NET45',  'Net 45 Days',       '45 Dias');
  valor('XX_SRC_TERMINOS_PAGO', 'NET60',  'Net 60 Days',       '60 Dias');
  valor('XX_SRC_TERMINOS_PAGO', 'NET75',  'Net 75 Days',       '75 Dias');
  valor('XX_SRC_TERMINOS_PAGO', 'NET90',  'Net 90 Days',       '90 Dias');
  -- Pendientes de definir con Compras (se agregan desde la pantalla de Lookups):
  --   COD (Cash On Delivery), ADV50 (Advance 50%), EOM30, NET35, NET40

  -- ---------- Sitios de proveedor (solo proveedores con más de un sitio de compra) ----------
  tipo('XX_SRC_SITIOS_PROVEEDOR', 'XX Sourced - Sitio de proveedor',
       'Código = número de proveedor EBS, Tag = código del sitio de compra en VICENTIN UO');

  -- ---------- Compradores (solo si el email de Sourced no coincide con el de EBS) ----------
  tipo('XX_SRC_COMPRADORES', 'XX Sourced - Compradores',
       'Código = número de empleado del comprador, Tag = email del usuario en Sourced');

  -- ---------- Monedas (Sourced usa ISO; en EBS el peso es PES) ----------
  tipo('XX_SRC_MONEDAS', 'XX Sourced - Monedas',
       'Código = moneda en Sourced (ISO), Tag = código de moneda en EBS. Sin valor = mismo código');
  valor('XX_SRC_MONEDAS', 'ARS', 'Peso argentino', 'PES');

  COMMIT;
  DBMS_OUTPUT.put_line('OK');
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.put_line('ERROR: ' || SQLERRM);
END;
/

PROMPT >>> 2. Tipos creados
SELECT t.lookup_type, t.customization_level, a.application_short_name, t.view_application_id
  FROM fnd_lookup_types t, fnd_application a
 WHERE t.lookup_type LIKE 'XX_SRC%'
   AND a.application_id = t.application_id
 ORDER BY 1;

PROMPT >>> 3. Valores (idioma base)
SELECT v.lookup_type, v.lookup_code, v.meaning, v.tag, v.enabled_flag
  FROM fnd_lookup_values v
 WHERE v.lookup_type LIKE 'XX_SRC%'
   AND v.language = (SELECT language_code FROM fnd_languages WHERE installed_flag = 'B')
 ORDER BY 1, 2;

PROMPT >>> 4. Control: condiciones de pago de la lookup que NO existen activas en EBS (debe volver vacío)
SELECT v.lookup_code, v.tag, 'NO EXISTE EN AP_TERMS' control
  FROM fnd_lookup_values v
 WHERE v.lookup_type = 'XX_SRC_TERMINOS_PAGO'
   AND v.language = (SELECT language_code FROM fnd_languages WHERE installed_flag = 'B')
   AND NOT EXISTS (SELECT 1 FROM ap_terms_tl t
                    WHERE t.name = v.tag
                      AND t.language = v.language
                      AND NVL(t.enabled_flag, 'Y') = 'Y'
                      AND NVL(t.end_date_active, SYSDATE + 1) > SYSDATE);

PROMPT ===== FIN =====
SPOOL OFF
