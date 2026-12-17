-- =====================================================================
-- Diagnóstico error pago Vicentin - PASO 10 (PROD)
-- Comparar entre TEST y PROD: hook de retenciones custom, AP_UTILITIES_PKG,
-- AP_PAYMENT_SCHEDULES_ALL y archivos que aplicó el parcheo del 05/12.
-- Correr en PROD con F5 en TOAD. Solo SELECTs.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\diag_error_pago_awt_paso10_PROD.txt"

PROMPT >>> 1. Base y fecha
SELECT name, created, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') ahora FROM v$database;

PROMPT >>> 2. Fechas de los objetos sospechosos
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI:SS') ultimo_ddl
  FROM dba_objects
 WHERE object_name IN ('AP_CUSTOM_WITHHOLDING_HOOK_PKG','AP_CUSTOM_WITHHOLDING_PKG','AP_UTILITIES_PKG',
                       'AP_PAYMENT_SCHEDULES_ALL','AP_CHECKS_PKG','AP_WITHHOLDING_PKG','AP_CALC_WITHHOLDING_PKG')
   AND owner IN ('APPS','AP')
 ORDER BY object_name, object_type;

PROMPT >>> 3. Huella del fuente (lineas, largo, hash) de los sospechosos
SELECT name, type, COUNT(*) lineas, SUM(LENGTH(text)) largo,
       SUM(ORA_HASH(line || '|' || RTRIM(RTRIM(text, CHR(10)), CHR(13)))) hash_fuente
  FROM dba_source
 WHERE owner = 'APPS'
   AND name IN ('AP_CUSTOM_WITHHOLDING_HOOK_PKG','AP_CUSTOM_WITHHOLDING_PKG','AP_UTILITIES_PKG','AP_CHECKS_PKG')
 GROUP BY name, type
 ORDER BY name, type;

PROMPT >>> 4. Version ($Header) de los sospechosos
SELECT name, type, TRIM(SUBSTR(text, INSTR(text, '$Header'), 110)) header
  FROM dba_source
 WHERE owner = 'APPS'
   AND name IN ('AP_CUSTOM_WITHHOLDING_HOOK_PKG','AP_CUSTOM_WITHHOLDING_PKG','AP_UTILITIES_PKG','AP_CHECKS_PKG')
   AND text LIKE '%$Header%'
 ORDER BY name, type;

PROMPT >>> 5. Quien usa el hook (dependencias)
SELECT owner, name, type, referenced_name
  FROM dba_dependencies
 WHERE referenced_name IN ('AP_CUSTOM_WITHHOLDING_HOOK_PKG','AP_CUSTOM_WITHHOLDING_PKG')
 ORDER BY name;

PROMPT >>> 6. Fuente completo del hook (spec y body)
SELECT name || '|' || type || '|' || line || '|' || RTRIM(RTRIM(text, CHR(10)), CHR(13)) txt
  FROM dba_source
 WHERE owner = 'APPS'
   AND name IN ('AP_CUSTOM_WITHHOLDING_HOOK_PKG','AP_CUSTOM_WITHHOLDING_PKG')
 ORDER BY name, type, line;

PROMPT >>> 7. Fuente de AP_UTILITIES_PKG.Ap_Round_Currency (body)
SELECT line || '|' || RTRIM(RTRIM(text, CHR(10)), CHR(13)) txt
  FROM dba_source s
 WHERE owner = 'APPS'
   AND name = 'AP_UTILITIES_PKG'
   AND type = 'PACKAGE BODY'
   AND line BETWEEN (SELECT MIN(line) FROM dba_source
                      WHERE owner = 'APPS' AND name = 'AP_UTILITIES_PKG' AND type = 'PACKAGE BODY'
                        AND UPPER(text) LIKE '%FUNCTION AP_ROUND_CURRENCY%')
                AND (SELECT MIN(line) FROM dba_source
                      WHERE owner = 'APPS' AND name = 'AP_UTILITIES_PKG' AND type = 'PACKAGE BODY'
                        AND UPPER(text) LIKE '%FUNCTION AP_ROUND_CURRENCY%') + 90
 ORDER BY line;

PROMPT >>> 8. Columnas de AP_PAYMENT_SCHEDULES_ALL
SELECT column_id, column_name, data_type, data_length, nullable, data_default
  FROM dba_tab_columns
 WHERE owner = 'AP'
   AND table_name = 'AP_PAYMENT_SCHEDULES_ALL'
 ORDER BY column_id;

PROMPT >>> 9. Triggers sobre AP_PAYMENT_SCHEDULES_ALL / AP_CHECKS_ALL / AP_INVOICE_PAYMENTS_ALL
SELECT owner, trigger_name, table_name, status, TO_CHAR(o.last_ddl_time,'DD/MM/YYYY HH24:MI') ddl
  FROM dba_triggers t
  JOIN dba_objects o ON o.owner = t.owner AND o.object_name = t.trigger_name AND o.object_type = 'TRIGGER'
 WHERE t.table_name IN ('AP_PAYMENT_SCHEDULES_ALL','AP_CHECKS_ALL','AP_INVOICE_PAYMENTS_ALL')
 ORDER BY t.table_name, t.trigger_name;

PROMPT >>> 10. Archivos de AP / JL / JG aplicados por parches desde 01/11 (formas, librerias, pls, odf)
SELECT DISTINCT TO_CHAR(pr.start_date,'DD/MM/YYYY') fecha, ap.patch_name, f.app_short_name, f.subdir, f.filename, fv.version
  FROM ad_applied_patches ap
  JOIN ad_patch_drivers pd ON pd.applied_patch_id = ap.applied_patch_id
  JOIN ad_patch_runs pr ON pr.patch_driver_id = pd.patch_driver_id
  JOIN ad_patch_run_bugs prb ON prb.patch_run_id = pr.patch_run_id
  JOIN ad_patch_run_bug_actions ba ON ba.patch_run_bug_id = prb.patch_run_bug_id
  JOIN ad_files f ON f.file_id = ba.file_id
  LEFT JOIN ad_file_versions fv ON fv.file_version_id = ba.patch_file_version_id
 WHERE pr.start_date >= TO_DATE('01/11/2026','DD/MM/YYYY')
   AND ba.executed_flag = 'Y'
   AND UPPER(f.app_short_name) IN ('SQLAP','AP','JL','JG','IBY','CE')
 ORDER BY 1, 3, 5;

PROMPT ===== FIN =====
SPOOL OFF
