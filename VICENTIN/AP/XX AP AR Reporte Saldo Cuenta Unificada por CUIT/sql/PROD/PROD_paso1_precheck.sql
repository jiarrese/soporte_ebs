-- =====================================================================
-- PROD_paso1_precheck.sql  (SOLO LECTURA) - correr en PRODUCCION
-- Concurso: XXAPARSR / XXAPARST. Orden: PROD_paso1 -> (OK de Claude) -> PROD_paso2
-- Salidas:
--   salidas\PROD_paso1_pkg_body.txt   -> body actual de BOLINF.XX_AP_AR_IMP_CTA_UNIF_PK (se compara con TEST)
--   salidas\PROD_paso1_precheck.txt   -> estado, columnas, sinonimos, sites concurso
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET PAGESIZE 50000
SET LINESIZE 400
WHENEVER SQLERROR CONTINUE
SET PAGESIZE 0
SET HEADING OFF
SET LINESIZE 4000
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP AR Reporte Saldo Cuenta Unificada por CUIT\salidas\PROD_paso1_pkg_body.txt"
SELECT RTRIM(text, CHR(10)) FROM dba_source
 WHERE owner = 'BOLINF' AND name = 'XX_AP_AR_IMP_CTA_UNIF_PK'
 ORDER BY DECODE(type,'PACKAGE',1,2), line;
SPOOL OFF

SET HEADING ON
SET PAGESIZE 50000
SET LINESIZE 400
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP AR Reporte Saldo Cuenta Unificada por CUIT\salidas\PROD_paso1_precheck.txt"

PROMPT >>> 1. Base / instancia
SELECT name db_name, SYSDATE fecha FROM v$database;

PROMPT >>> 2. Estado de objetos
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD-MM-YYYY HH24:MI') last_ddl
  FROM dba_objects
 WHERE object_name IN ('XX_AP_AR_IMP_CTA_UNIF_PK','XX_AP_AR_CIRCULARIZA_PK','XX_AP_AR_AUX','XX_AP_AR_CTACTE_CUIT','XX_AP_AR_FID_CTACTE_CUIT')
 ORDER BY 1,2,3;
SELECT type, COUNT(*) lineas FROM dba_source
 WHERE owner = 'BOLINF' AND name = 'XX_AP_AR_IMP_CTA_UNIF_PK' GROUP BY type;

PROMPT >>> 3. Columnas actuales de las GTT (no deben existir CONCURSO / IMP_CONC_*)
SELECT table_name, column_id, column_name, data_type FROM dba_tab_columns
 WHERE owner = 'BOLINF' AND table_name IN ('XX_AP_AR_AUX','XX_AP_AR_CTACTE_CUIT','XX_AP_AR_FID_CTACTE_CUIT')
 ORDER BY 1,2;

PROMPT >>> 4. AP_SUPPLIER_SITES_ALL visible para BOLINF
SELECT owner, synonym_name, table_owner, table_name FROM dba_synonyms
 WHERE synonym_name = 'AP_SUPPLIER_SITES_ALL' AND owner IN ('BOLINF','PUBLIC');
SELECT grantee, owner, privilege FROM dba_tab_privs
 WHERE grantee = 'BOLINF' AND table_name = 'AP_SUPPLIER_SITES_ALL';

PROMPT >>> 5. Backups con el mismo nombre (no deben existir)
SELECT owner, table_name FROM dba_tables
 WHERE owner = 'BOLINF' AND table_name LIKE 'BKP_XX_AP_AR_CTA_UNIF_PROD%';

PROMPT >>> 6. Sites / facturas de concurso cargados en PROD
SELECT ss.org_id, COUNT(*) sites_conc FROM ap_supplier_sites_all ss WHERE ss.attribute6 = 'CONCURSO' GROUP BY ss.org_id;
SELECT ai.org_id, ai.invoice_currency_code, COUNT(*) cant, SUM(ai.invoice_amount) importe
  FROM ap_invoices_all ai, ap_supplier_sites_all ss
 WHERE ss.vendor_site_id = ai.vendor_site_id AND ss.attribute6 = 'CONCURSO'
 GROUP BY ai.org_id, ai.invoice_currency_code;

PROMPT >>> 7. Concurrentes XXAPARSR / XXAPARST corriendo ahora (para el ALTER de las GTT)
SELECT fcr.request_id, fcp.concurrent_program_name, fcr.phase_code, fcr.status_code, TO_CHAR(fcr.actual_start_date,'DD-MM-YYYY HH24:MI') inicio
  FROM fnd_concurrent_requests fcr, fnd_concurrent_programs fcp
 WHERE fcr.concurrent_program_id = fcp.concurrent_program_id AND fcr.program_application_id = fcp.application_id
   AND fcp.concurrent_program_name IN ('XXAPARSR','XXAPARST') AND fcr.phase_code = 'R';

PROMPT ===== FIN =====
SPOOL OFF
