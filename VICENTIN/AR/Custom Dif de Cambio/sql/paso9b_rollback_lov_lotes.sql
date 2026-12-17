-- paso9b_rollback_lov_lotes.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Vuelve la vista BOLINF.XX_AR_REC_A_APLIC_V al DDL guardado en BOLINF.BKP_XX_REC_A_APLIC_V_20261215.
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
SET LONG 200000
SET LONGCHUNKSIZE 200000
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\paso9b_rollback_lov_lotes.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Recreo la vista desde el backup
DECLARE
  v_ddl CLOB;
BEGIN
  SELECT ddl INTO v_ddl FROM BOLINF.BKP_XX_REC_A_APLIC_V_20261215 WHERE ROWNUM = 1;
  v_ddl := RTRIM(RTRIM(v_ddl, CHR(10)||CHR(13)||' '), ';');
  EXECUTE IMMEDIATE v_ddl;
  DBMS_OUTPUT.PUT_LINE('Vista restaurada desde el backup.');
END;
/

PROMPT >>> Estado de la vista
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
FROM   dba_objects WHERE object_name = 'XX_AR_REC_A_APLIC_V' ORDER BY owner;

PROMPT >>> Errores de compilacion (no debe devolver filas)
SELECT line, position, text FROM dba_errors WHERE owner = 'BOLINF' AND name = 'XX_AR_REC_A_APLIC_V' ORDER BY sequence;

PROMPT >>> Excluye remesas? (S = cambio aplicado / N = version original)
SELECT CASE WHEN INSTR(UPPER(DBMS_METADATA.GET_DDL('VIEW','XX_AR_REC_A_APLIC_V','BOLINF')),'REMITTANCE') > 0 THEN 'S' ELSE 'N' END excluye_remesas
FROM   dual;

PROMPT ===== FIN =====
SPOOL OFF
