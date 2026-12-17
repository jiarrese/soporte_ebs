/* =====================================================================
   SIRCIP - VICENTIN - PROD 32a: Simulacion del registro 070 del pedido de CAE (NO graba nada)
   Ejecuta la sentencia del registro 070 (record 518) para facturas con SIRCIP, reemplazando la
   tabla temporal del CAE (xx_intout_trxs_temp) por una fila armada con la factura, y formatea
   las columnas 7 a 16 con el TARGET_STATEMENT de XX_INTOUT_COLUMNS, separadas por ;
   Muestra para cada factura:
     ACTUAL  = como sale hoy
     NUEVO   = como saldria con el cambio del 32
   y en dos escenarios: con el tipo de CAE real del origen y simulando 'CAE FCE'.
   Si el 32 ya se corrio, ACTUAL sale del backup BKP_SIRCIP_INTOUT_REC518.
   Solo lectura. Correr con F5 en TOAD (en PROD) como APPS.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\32a_preview_070.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\32a_preview_070.txt

PROMPT >>> 0. Tabla temporal de mensajes (TOAD no spoolea DBMS_OUTPUT)
CREATE GLOBAL TEMPORARY TABLE apps.xx_sircip_msg_gtt (linea NUMBER, texto VARCHAR2(4000)) ON COMMIT PRESERVE ROWS;
DELETE FROM apps.xx_sircip_msg_gtt;

PROMPT >>> 0b. Idioma de la sesion = ESA (las vistas _VL filtran por USERENV('LANG'), como en el concurrente)
ALTER SESSION SET NLS_LANGUAGE = 'LATIN AMERICAN SPANISH';
SELECT USERENV('LANG') idioma FROM dual;

PROMPT >>> 1. Simulacion del registro 070 (ACTUAL vs NUEVO)
DECLARE
  v_cur     VARCHAR2(32767);
  v_sel     VARCHAR2(32767);
  v_whr     VARCHAR2(32767);
  v_n       NUMBER := 0;
  v_old     VARCHAR2(32767);
  v_new     VARCHAR2(32767);
  c_p1      CONSTANT VARCHAR2(100) := ',\s*''070''\s+column7';
  c_p2      CONSTANT VARCHAR2(100) := ',\s*a\.mun_tax_code\s+column10';
  c_p3      CONSTANT VARCHAR2(100) := ',\s*a\.prov_tax_name\s+column12';
  c_r1      CONSTANT VARCHAR2(400) := ',''070'' column7' || CHR(10) ||
                                      ' ,DECODE(jzatc.tax_category,''TOPSI'',''SIRCIP Regla ''||DECODE(avt.global_attribute5,''27'',''2'',''28'',''3'',''1'')) sircip' || CHR(10) ||
                                      ' ,DECODE(xitt.column8,''CAE FCE'',''Y'') fce';
  c_r2      CONSTANT VARCHAR2(200) := ',NVL(MAX(a.sircip),a.mun_tax_code) column10';
  c_r3      CONSTANT VARCHAR2(200) := ',NVL2(MAX(a.sircip),DECODE(MAX(a.fce),''Y'',MAX(a.sircip)),a.prov_tax_name) column12';
  c_inline  CONSTANT VARCHAR2(2000) :=
    '(SELECT :p_interface_id interface_id, ''MAIN'' record_code, ''S'' record_type, fnd_global.conc_request_id request_id,' ||
    ' CAST(NULL AS VARCHAR2(30)) row_id, ''K'' key_value, ''O'' order_by_value, TO_CHAR(t.customer_trx_id) column1,' ||
    ' ''CLI'' column2, tt.type column3, t.trx_number column4, ''DIR'' column13, ''ARCH'' column14, :x_cae column8' ||
    ' FROM ra_customer_trx_all t, ra_cust_trx_types_all tt' ||
    ' WHERE t.customer_trx_id = :x_trx AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id) xitt';

  TYPE t_fmt IS TABLE OF VARCHAR2(2000) INDEX BY PLS_INTEGER;
  TYPE t_len IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
  g_fmt t_fmt;
  g_len t_len;

  PROCEDURE msg (p IN VARCHAR2) IS
  BEGIN
    v_n := v_n + 1;
    INSERT INTO apps.xx_sircip_msg_gtt (linea, texto) VALUES (v_n, SUBSTR(p, 1, 4000));
  END msg;

  FUNCTION fmt (p_col IN PLS_INTEGER, p_data IN VARCHAR2) RETURN VARCHAR2 IS
    c INTEGER; n INTEGER; v VARCHAR2(4000); s VARCHAR2(4000);
  BEGIN
    IF NOT g_fmt.EXISTS(p_col) OR g_fmt(p_col) IS NULL THEN
      RETURN p_data;
    END IF;
    s := 'SELECT ' || g_fmt(p_col) || ' FROM dual';
    c := dbms_sql.open_cursor;
    dbms_sql.parse(c, s, dbms_sql.native);
    IF INSTR(UPPER(s), ':P_DATA') > 0 THEN dbms_sql.bind_variable(c, ':p_data', p_data); END IF;
    IF INSTR(UPPER(s), ':P_LONG') > 0 THEN dbms_sql.bind_variable(c, ':p_long', g_len(p_col)); END IF;
    dbms_sql.define_column(c, 1, v, 4000);
    n := dbms_sql.execute(c);
    IF dbms_sql.fetch_rows(c) > 0 THEN dbms_sql.column_value(c, 1, v); END IF;
    dbms_sql.close_cursor(c);
    RETURN v;
  EXCEPTION
    WHEN OTHERS THEN
      IF dbms_sql.is_open(c) THEN dbms_sql.close_cursor(c); END IF;
      RETURN '#ERR(' || SQLERRM || ')';
  END fmt;

  PROCEDURE correr (p_sql IN VARCHAR2, p_trx IN NUMBER, p_cae IN VARCHAR2, p_txt IN VARCHAR2) IS
    c INTEGER; n INTEGER; v VARCHAR2(4000); l VARCHAR2(4000); s VARCHAR2(32767); k INTEGER := 0;
  BEGIN
    s := 'SELECT NULL x' || v_sel || ' ' || REGEXP_REPLACE(p_sql, 'xx_intout_trxs_temp\s+xitt', c_inline, 1, 0, 'i') || ' ' || v_whr;
    -- en TOAD no hay contexto MOAC: solo para la simulacion se usan las tablas _ALL en vez de las vistas por org
    s := REGEXP_REPLACE(s, 'ra_customer_trx\s+rct', 'ra_customer_trx_all rct', 1, 0, 'i');
    s := REGEXP_REPLACE(s, 'ra_customer_trx_lines\s+(rctl[a-z]*)', 'ra_customer_trx_lines_all \1', 1, 0, 'i');
    s := REGEXP_REPLACE(s, 'ar_vat_tax_vl\s+avt', 'ar_vat_tax_all_vl avt', 1, 0, 'i');
    s := REGEXP_REPLACE(s, 'jl_zz_ar_tx_categry\s+jzatc', 'jl_zz_ar_tx_categ_all jzatc', 1, 0, 'i');
    c := dbms_sql.open_cursor;
    dbms_sql.parse(c, s, dbms_sql.native);
    dbms_sql.bind_variable(c, ':p_interface_id', 1);
    dbms_sql.bind_variable(c, ':x_trx', p_trx);
    dbms_sql.bind_variable(c, ':x_cae', p_cae);
    FOR i IN 1 .. 20 LOOP dbms_sql.define_column(c, i, v, 4000); END LOOP;
    n := dbms_sql.execute(c);
    WHILE dbms_sql.fetch_rows(c) > 0 LOOP
      k := k + 1;
      l := NULL;
      -- columnas: 1 x, 2 row_id, 3 key_value, 4 order_by, 5..20 = column1..column16
      FOR col IN 7 .. 16 LOOP
        dbms_sql.column_value(c, col + 4, v);
        l := l || CASE WHEN col > 7 THEN ';' END || fmt(col, v);
      END LOOP;
      msg('   ' || RPAD(p_txt, 7) || ' ' || l);
    END LOOP;
    dbms_sql.close_cursor(c);
    IF k = 0 THEN msg('   ' || RPAD(p_txt, 7) || ' (sin registro 070)'); END IF;
  EXCEPTION
    WHEN OTHERS THEN
      IF dbms_sql.is_open(c) THEN dbms_sql.close_cursor(c); END IF;
      msg('   ' || RPAD(p_txt, 7) || ' ERROR: ' || SQLERRM);
  END correr;
BEGIN
  mo_global.set_policy_context('S', 83);
  dbms_application_info.set_client_info('83');   -- vistas con org por CLIENT_INFO (jl_zz_ar_tx_categry, etc.)

  FOR r IN (SELECT TO_NUMBER(REGEXP_SUBSTR(source_column_name, '[0-9]+')) col, target_statement, column_length
              FROM xx_intout_columns
             WHERE interface_id = 1 AND record_id = 518 AND REGEXP_LIKE(source_column_name, '^COLUMN[0-9]+$')) LOOP
    g_fmt(r.col) := r.target_statement;
    g_len(r.col) := r.column_length;
  END LOOP;

  SELECT data_sel_statement1, data_frm_statement1, data_whr_statement1 INTO v_sel, v_cur, v_whr
    FROM xx_intout_records WHERE interface_id = 1 AND record_id = 518;
  IF INSTR(UPPER(v_cur), 'SIRCIP REGLA') > 0 THEN
    v_new := v_cur;
    BEGIN
      EXECUTE IMMEDIATE 'SELECT data_frm_statement1 FROM bkp_sircip_intout_rec518 WHERE record_id = 518' INTO v_old;
    EXCEPTION WHEN OTHERS THEN v_old := NULL;
    END;
    msg('El cambio del 32 YA esta aplicado (ACTUAL = backup).');
  ELSE
    v_old := v_cur;
    v_new := REGEXP_REPLACE(v_old, c_p1, c_r1, 1, 1, 'i');
    v_new := REGEXP_REPLACE(v_new, c_p2, c_r2, 1, 1, 'i');
    v_new := REGEXP_REPLACE(v_new, c_p3, c_r3, 1, 1, 'i');
    msg('El cambio del 32 NO esta aplicado (NUEVO = simulado).');
  END IF;
  msg('Formato: 070;jurisdiccion;importe;[4] jur. municipal;[5] importe munic.;[6] descripcion IIBB;porcentaje;base;% munic.;base munic.');

  FOR t IN (SELECT *
              FROM (SELECT DISTINCT rct.customer_trx_id, rct.trx_number, rct.trx_date, rbs.name origen,
                           rbs.global_attribute20 tipo_cae
                      FROM ra_customer_trx_all rct, ra_batch_sources_all rbs, ra_customer_trx_lines_all l,
                           ar_vat_tax_all_b v
                     WHERE rct.org_id = 83
                       AND rct.trx_date >= TO_DATE('01/12/2026', 'DD/MM/YYYY')
                       AND rbs.batch_source_id = rct.batch_source_id AND rbs.org_id = rct.org_id
                       AND l.customer_trx_id = rct.customer_trx_id AND l.line_type = 'TAX'
                       AND NVL(l.extended_amount, 0) <> 0
                       AND v.vat_tax_id = l.vat_tax_id AND v.tax_code LIKE 'SIRCIP%'
                     ORDER BY rct.trx_date, rct.trx_number)
             WHERE ROWNUM <= 10) LOOP
    msg(' ');
    msg(t.trx_number || ' (' || TO_CHAR(t.trx_date, 'DD/MM/YYYY') || ') origen ' || t.origen ||
                         ' - tipo CAE real: ' || NVL(t.tipo_cae, '(vacio)'));
    DECLARE
      n1 NUMBER; n2 NUMBER; n3 NUMBER; n4 NUMBER;
    BEGIN
      SELECT COUNT(*) INTO n1 FROM ra_customer_trx_all rct WHERE rct.customer_trx_id = t.customer_trx_id;
      SELECT COUNT(*) INTO n2 FROM ra_customer_trx_lines_all rl WHERE rl.customer_trx_id = t.customer_trx_id AND rl.line_type = 'TAX';
      SELECT COUNT(*) INTO n1 FROM ra_customer_trx_lines_all rl, ar_vat_tax_all_b avt
       WHERE rl.customer_trx_id = t.customer_trx_id AND rl.line_type = 'TAX' AND avt.vat_tax_id = rl.vat_tax_id;
      msg(' Control: lineas TAX con ar_vat_tax_all_b=' || n1 || ' (idioma ' || USERENV('LANG') || ')');
      SELECT COUNT(*) INTO n1 FROM ra_customer_trx_all rct WHERE rct.customer_trx_id = t.customer_trx_id;
      SELECT COUNT(*) INTO n3 FROM ra_customer_trx_lines_all rl, ar_vat_tax_all_vl avt
       WHERE rl.customer_trx_id = t.customer_trx_id AND rl.line_type = 'TAX' AND avt.vat_tax_id = rl.vat_tax_id;
      SELECT COUNT(*) INTO n4 FROM ra_customer_trx_lines_all rl, ar_vat_tax_all_vl avt, jl_zz_ar_tx_categ_all jzatc
       WHERE rl.customer_trx_id = t.customer_trx_id AND rl.line_type = 'TAX' AND avt.vat_tax_id = rl.vat_tax_id
         AND avt.global_attribute1 = jzatc.tax_category_id AND jzatc.tax_regime IN ('PROVINCIAL', 'MUNICIPAL');
      msg(' Control tablas: ra_customer_trx_all=' || n1 || ' lineas TAX=' || n2 || ' con ar_vat_tax_vl=' || n3 ||
          ' con categoria provincial/municipal=' || n4);
    EXCEPTION
      WHEN OTHERS THEN msg(' Control vistas ERROR: ' || SQLERRM);
    END;
    msg(' Con el tipo de CAE real (' || NVL(t.tipo_cae, '-') || '):');
    IF v_old IS NOT NULL THEN correr(v_old, t.customer_trx_id, t.tipo_cae, 'ACTUAL'); END IF;
    correr(v_new, t.customer_trx_id, t.tipo_cae, 'NUEVO');
    msg(' Simulando FC de credito electronica (CAE FCE):');
    IF v_old IS NOT NULL THEN correr(v_old, t.customer_trx_id, 'CAE FCE', 'ACTUAL'); END IF;
    correr(v_new, t.customer_trx_id, 'CAE FCE', 'NUEVO');
  END LOOP;
  COMMIT;
END;
/

SELECT texto FROM apps.xx_sircip_msg_gtt ORDER BY linea;

PROMPT ===== FIN =====
SPOOL OFF
