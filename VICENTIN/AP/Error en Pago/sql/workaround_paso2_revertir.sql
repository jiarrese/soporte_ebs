-- =====================================================================
-- WORKAROUND PASO 2: REVERTIR (deja AP_CUSTOM_WITHHOLDING_PKG body como estaba)
-- Recompila el body desde BOLINF.BKP_AP_CUSTOM_WH_PKG_20261209 y verifica 0 diferencias.
-- Hace DDL.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\workaround_paso2_revertir.txt"

PROMPT >>> 0. Base
SELECT name, created, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') ahora FROM v$database;

PROMPT >>> 1. Recompilo el body original desde el respaldo
VARIABLE v_out VARCHAR2(4000)
DECLARE
  v_sql CLOB;
  v_txt VARCHAR2(4000);
BEGIN
  FOR r IN (SELECT line, text FROM bolinf.bkp_ap_custom_wh_pkg_20261209 ORDER BY line) LOOP
    v_txt := r.text;
    IF r.line = 1 THEN
      v_txt := REGEXP_REPLACE(v_txt, 'AP_CUSTOM_WITHHOLDING_PKG', 'APPS.AP_CUSTOM_WITHHOLDING_PKG', 1, 1, 'i');
    END IF;
    v_sql := v_sql || v_txt;
  END LOOP;
  EXECUTE IMMEDIATE 'CREATE OR REPLACE ' || v_sql;
  :v_out := 'Body original recompilado.';
EXCEPTION
  WHEN OTHERS THEN :v_out := 'ERROR al revertir: ' || SQLERRM;
END;
/

SELECT :v_out resultado FROM dual;

PROMPT >>> 2. Estado y errores
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI:SS') ddl
  FROM dba_objects WHERE owner = 'APPS' AND object_name = 'AP_CUSTOM_WITHHOLDING_PKG';
SELECT line, position, text FROM dba_errors WHERE owner = 'APPS' AND name = 'AP_CUSTOM_WITHHOLDING_PKG';

PROMPT >>> 3. Diferencias contra el respaldo (tiene que dar 0 filas)
SELECT 'ACTUAL' origen, line, text FROM (
  SELECT line, text FROM dba_source
   WHERE owner = 'APPS' AND name = 'AP_CUSTOM_WITHHOLDING_PKG' AND type = 'PACKAGE BODY'
  MINUS
  SELECT line, text FROM bolinf.bkp_ap_custom_wh_pkg_20261209)
UNION ALL
SELECT 'BKP', line, text FROM (
  SELECT line, text FROM bolinf.bkp_ap_custom_wh_pkg_20261209
  MINUS
  SELECT line, text FROM dba_source
   WHERE owner = 'APPS' AND name = 'AP_CUSTOM_WITHHOLDING_PKG' AND type = 'PACKAGE BODY');

PROMPT ===== FIN =====
SPOOL OFF
