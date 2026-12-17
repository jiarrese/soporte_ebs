-- =====================================================================
-- paso0_extraer_fuentes_cta_unif.sql
-- Reporte XXAPARSR - Saldo Cuenta Unificada por CUIT (concurso)
-- Extrae fuentes y estructuras. Solo lectura. Ejecutar con F5 en TOAD.
-- Salidas en: D:\soporte_ebs\VICENTIN\AP\XX AP AR Reporte Saldo Cuenta Unificada por CUIT\salidas\
--   paso0_pkg_cta_unif.txt   -> spec+body XX_AP_AR_IMP_CTA_UNIF_PK
--   paso0_pkg_site.txt       -> spec+body XX_AP_AR_SITE_PK
--   paso0_estructuras.txt    -> tablas, dependencias, sites concurso
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET PAGESIZE 0
SET LINESIZE 4000
SET HEADING OFF
SET LONG 2000000
SET LONGCHUNKSIZE 4000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP AR Reporte Saldo Cuenta Unificada por CUIT\salidas\paso0_pkg_cta_unif.txt"
SELECT RTRIM(text, CHR(10)) FROM all_source
 WHERE owner = 'BOLINF' AND name = 'XX_AP_AR_IMP_CTA_UNIF_PK'
 ORDER BY DECODE(type,'PACKAGE',1,2), line;
SPOOL OFF

SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP AR Reporte Saldo Cuenta Unificada por CUIT\salidas\paso0_pkg_site.txt"
SELECT RTRIM(text, CHR(10)) FROM all_source
 WHERE owner = 'BOLINF' AND name = 'XX_AP_AR_SITE_PK'
 ORDER BY DECODE(type,'PACKAGE',1,2), line;
SPOOL OFF

SET HEADING ON
SET PAGESIZE 50000
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP AR Reporte Saldo Cuenta Unificada por CUIT\salidas\paso0_estructuras.txt"

PROMPT >>> 1. Estado de los packages
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD-MM-YYYY HH24:MI') last_ddl
  FROM all_objects
 WHERE owner = 'BOLINF' AND object_name IN ('XX_AP_AR_IMP_CTA_UNIF_PK','XX_AP_AR_SITE_PK');

PROMPT >>> 2. Tablas/vistas que referencia XX_AP_AR_IMP_CTA_UNIF_PK
SELECT DISTINCT referenced_owner, referenced_name, referenced_type
  FROM all_dependencies
 WHERE owner = 'BOLINF' AND name = 'XX_AP_AR_IMP_CTA_UNIF_PK'
   AND referenced_type IN ('TABLE','VIEW','SYNONYM','PACKAGE','FUNCTION')
 ORDER BY 3,1,2;

PROMPT >>> 3. Columnas de las tablas BOLINF XX_AP_AR% (destino y auxiliares)
SELECT table_name, column_id, column_name, data_type, data_length, data_precision, data_scale, nullable
  FROM all_tab_columns
 WHERE owner = 'BOLINF'
   AND table_name IN (SELECT referenced_name FROM all_dependencies
                       WHERE owner = 'BOLINF' AND name = 'XX_AP_AR_IMP_CTA_UNIF_PK'
                         AND referenced_type = 'TABLE' AND referenced_owner = 'BOLINF')
 ORDER BY table_name, column_id;

PROMPT >>> 4. Tipo de tabla (GTT o normal)
SELECT table_name, temporary, duration
  FROM all_tables
 WHERE owner = 'BOLINF'
   AND table_name IN (SELECT referenced_name FROM all_dependencies
                       WHERE owner = 'BOLINF' AND name = 'XX_AP_AR_IMP_CTA_UNIF_PK'
                         AND referenced_type = 'TABLE' AND referenced_owner = 'BOLINF');

PROMPT >>> 5. Otros objetos que usan XX_AP_AR_CTACTE_CUIT / XX_AP_AR_FID_CTACTE_CUIT / el package
SELECT owner, name, type, referenced_name
  FROM all_dependencies
 WHERE referenced_owner = 'BOLINF'
   AND referenced_name IN ('XX_AP_AR_CTACTE_CUIT','XX_AP_AR_FID_CTACTE_CUIT','XX_AP_AR_IMP_CTA_UNIF_PK')
 ORDER BY 4,1,2;

PROMPT >>> 6. Sites de concurso cargados (ATTRIBUTE6 = CONCURSO) por org
SELECT org_id, pay_group_lookup_code, COUNT(*) cant
  FROM ap_supplier_sites_all
 WHERE attribute6 = 'CONCURSO'
 GROUP BY org_id, pay_group_lookup_code
 ORDER BY 1,2;

PROMPT >>> 7. Facturas en sites de concurso por org / moneda
SELECT ai.org_id, ai.invoice_currency_code, COUNT(*) cant, SUM(ai.invoice_amount) importe
  FROM ap_invoices_all ai, ap_supplier_sites_all ss
 WHERE ss.vendor_site_id = ai.vendor_site_id
   AND ss.attribute6 = 'CONCURSO'
 GROUP BY ai.org_id, ai.invoice_currency_code
 ORDER BY 1,2;

PROMPT >>> 8. Concurrente del reporte
SELECT fcp.concurrent_program_name, fcpt.user_concurrent_program_name, fe.executable_name, fe.execution_file_name
  FROM fnd_concurrent_programs fcp, fnd_concurrent_programs_tl fcpt, fnd_executables fe
 WHERE fcpt.concurrent_program_id = fcp.concurrent_program_id
   AND fcpt.application_id = fcp.application_id
   AND fcpt.language = 'ESA'
   AND fe.executable_id = fcp.executable_id
   AND fe.application_id = fcp.executable_application_id
   AND fe.execution_file_name IN ('XXAPARSR','XXAPARST');

PROMPT ===== FIN =====
SPOOL OFF
