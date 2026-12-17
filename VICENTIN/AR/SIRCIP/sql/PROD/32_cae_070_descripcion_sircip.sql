/* =====================================================================
   SIRCIP - VICENTIN - PROD 32: Pedido de CAE - registro 070 con la descripcion SIRCIP (pedido Nora)
   Formato pedido:
     FC normal: 070;26;000000000002009;SIRCIP Regla 1;;;00010;000000002009000;;
     FC credito electronica (CAE FCE): 070;26;000000000002009;SIRCIP Regla 1;;SIRCIP Regla 1;00010;000000002009000;;
   Campos del 070: 4 = COLUMN10 (Jurisdiccion Imp. Municipales), 6 = COLUMN12 (Descripcion IIBB).
   Cambio en XX_INTOUT_RECORDS (interface 1, record 518 PLANEXWARE-070), DATA_FRM_STATEMENT1
   (la sentencia esta partida: SEL1 = columnas de afuera, FRM1 = subconsulta con los calculos):
     - select interno: agrega SIRCIP = 'SIRCIP Regla 1/2/3' para TOPSI (GA5 26/27/28) y FCE = Y si xitt.column8 = 'CAE FCE'
     - COLUMN10: si es SIRCIP -> 'SIRCIP Regla n', si no queda como estaba (a.mun_tax_code)
     - COLUMN12: si es SIRCIP -> 'SIRCIP Regla n' solo en FCE (vacio en FC normal); si no, como estaba (a.prov_tax_name)
   Las demas percepciones (TOPSF, etc.) no cambian.
   Valida con DBMS_SQL.PARSE la sentencia vieja y la nueva antes de grabar; si algo no cierra, no actualiza.
   Los mensajes quedan en la GTT APPS.XX_SIRCIP_MSG_GTT y se listan en el bloque 3b (TOAD no spoolea DBMS_OUTPUT).
   v2 03/12/2026: la v1 buscaba en DATA_SEL_STATEMENT1 y no modifico nada.
   Backup: BKP_SIRCIP_INTOUT_REC518
   Rollback:
     UPDATE xx_intout_records r SET data_frm_statement1 = (SELECT b.data_frm_statement1 FROM bkp_sircip_intout_rec518 b
      WHERE b.interface_id = r.interface_id AND b.record_id = r.record_id) WHERE r.interface_id = 1 AND r.record_id = 518;
     COMMIT;
   Correr con F5 en TOAD (en PROD) como APPS.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\32_cae_070_descripcion_sircip.txt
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
SET LONG 100000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\32_cae_070_descripcion_sircip.txt

PROMPT >>> 1. Registro 070 actual - largo de cada parte de la sentencia
SELECT record_id, record_code, LENGTH(data_sel_statement1) sel1, LENGTH(data_frm_statement1) frm1,
       LENGTH(data_whr_statement1) whr1, LENGTH(data_sel_statement2) sel2, last_update_date
  FROM xx_intout_records
 WHERE interface_id = 1 AND record_id = 518;

PROMPT >>> 2. Backup BKP_SIRCIP_INTOUT_REC518 (si ya existe de la v1 queda el de la v1, que es igual: la v1 no cambio nada)
CREATE TABLE bkp_sircip_intout_rec518 AS
SELECT * FROM xx_intout_records WHERE interface_id = 1 AND record_id = 518;
SELECT COUNT(*) filas_backup,
       SUM(CASE WHEN b.data_frm_statement1 = r.data_frm_statement1 THEN 1 ELSE 0 END) backup_igual_al_actual
  FROM bkp_sircip_intout_rec518 b, xx_intout_records r
 WHERE r.interface_id = b.interface_id AND r.record_id = b.record_id;

PROMPT >>> 2b. Tabla temporal de mensajes
CREATE GLOBAL TEMPORARY TABLE apps.xx_sircip_msg_gtt (linea NUMBER, texto VARCHAR2(4000)) ON COMMIT PRESERVE ROWS;
DELETE FROM apps.xx_sircip_msg_gtt;

PROMPT >>> 3. Cambio con validacion (parse de la sentencia vieja y nueva)
DECLARE
  v_sel  VARCHAR2(32767);
  v_whr  VARCHAR2(32767);
  v_old  VARCHAR2(32767);
  v_new  VARCHAR2(32767);
  v_n    NUMBER := 0;
  v_cur  INTEGER;
  v_ok   BOOLEAN := TRUE;
  c_p1   CONSTANT VARCHAR2(100) := ',\s*''070''\s+column7';
  c_p2   CONSTANT VARCHAR2(100) := ',\s*a\.mun_tax_code\s+column10';
  c_p3   CONSTANT VARCHAR2(100) := ',\s*a\.prov_tax_name\s+column12';
  c_r1   CONSTANT VARCHAR2(400) := ',''070'' column7' || CHR(10) ||
                                   ' ,DECODE(jzatc.tax_category,''TOPSI'',''SIRCIP Regla ''||DECODE(avt.global_attribute5,''27'',''2'',''28'',''3'',''1'')) sircip' || CHR(10) ||
                                   ' ,DECODE(xitt.column8,''CAE FCE'',''Y'') fce';
  c_r2   CONSTANT VARCHAR2(200) := ',NVL(MAX(a.sircip),a.mun_tax_code) column10';
  c_r3   CONSTANT VARCHAR2(200) := ',NVL2(MAX(a.sircip),DECODE(MAX(a.fce),''Y'',MAX(a.sircip)),a.prov_tax_name) column12';

  PROCEDURE msg (p IN VARCHAR2) IS
  BEGIN
    v_n := v_n + 1;
    INSERT INTO apps.xx_sircip_msg_gtt (linea, texto) VALUES (v_n, SUBSTR(p, 1, 4000));
  END msg;

  FUNCTION parse_ok (p_sql IN VARCHAR2, p_txt IN VARCHAR2) RETURN BOOLEAN IS
    c INTEGER;
  BEGIN
    c := dbms_sql.open_cursor;
    dbms_sql.parse(c, 'SELECT NULL x' || v_sel || ' ' || p_sql || ' ' || v_whr, dbms_sql.native);
    dbms_sql.close_cursor(c);
    msg('Parse ' || p_txt || ': OK');
    RETURN TRUE;
  EXCEPTION
    WHEN OTHERS THEN
      IF dbms_sql.is_open(c) THEN dbms_sql.close_cursor(c); END IF;
      msg('Parse ' || p_txt || ': ERROR ' || SQLERRM);
      RETURN FALSE;
  END parse_ok;
BEGIN
  SELECT data_sel_statement1, data_frm_statement1, data_whr_statement1 INTO v_sel, v_old, v_whr
    FROM xx_intout_records WHERE interface_id = 1 AND record_id = 518;

  IF INSTR(UPPER(v_old), 'SIRCIP REGLA') > 0 THEN
    msg('El registro 070 ya tiene el cambio SIRCIP. No se modifica.');
    COMMIT;
    RETURN;
  END IF;

  msg('Ocurrencias: column7=' || REGEXP_COUNT(v_old, c_p1, 1, 'i') ||
                       ' column10=' || REGEXP_COUNT(v_old, c_p2, 1, 'i') ||
                       ' column12=' || REGEXP_COUNT(v_old, c_p3, 1, 'i') || ' (esperado 1 cada una)');
  IF REGEXP_COUNT(v_old, c_p1, 1, 'i') <> 1 OR REGEXP_COUNT(v_old, c_p2, 1, 'i') <> 1
     OR REGEXP_COUNT(v_old, c_p3, 1, 'i') <> 1 THEN
    msg('ERROR: la sentencia no tiene la forma esperada. No se modifica.');
    COMMIT;
    RETURN;
  END IF;

  v_new := REGEXP_REPLACE(v_old, c_p1, c_r1, 1, 1, 'i');
  v_new := REGEXP_REPLACE(v_new, c_p2, c_r2, 1, 1, 'i');
  v_new := REGEXP_REPLACE(v_new, c_p3, c_r3, 1, 1, 'i');
  msg('Largo actual ' || LENGTH(v_old) || ' -> nuevo ' || LENGTH(v_new) || ' (maximo 4000)');
  IF LENGTH(v_new) > 4000 THEN
    msg('ERROR: supera 4000 caracteres. No se modifica.');
    COMMIT;
    RETURN;
  END IF;

  v_ok := parse_ok(v_old, 'sentencia actual');
  IF NOT parse_ok(v_new, 'sentencia nueva') THEN
    msg('ERROR: la sentencia nueva no compila. No se modifica.');
    COMMIT;
    RETURN;
  END IF;

  UPDATE xx_intout_records
     SET data_frm_statement1 = v_new,
         last_update_date    = SYSDATE
   WHERE interface_id = 1 AND record_id = 518;
  msg('Actualizado: ' || SQL%ROWCOUNT || ' fila');
  COMMIT;
END;
/

PROMPT >>> 3b. Resultado del cambio
SELECT texto FROM apps.xx_sircip_msg_gtt ORDER BY linea;

PROMPT >>> 4. Control: el registro tiene el cambio SIRCIP (esperado S)
SELECT CASE WHEN INSTR(UPPER(data_frm_statement1), 'SIRCIP REGLA') > 0 THEN 'S' ELSE 'N' END con_cambio,
       LENGTH(data_frm_statement1) largo_frm1, last_update_date
  FROM xx_intout_records WHERE interface_id = 1 AND record_id = 518;

PROMPT ===== FIN =====
SPOOL OFF
