-- =====================================================================
-- Diagnóstico error pago Vicentin - PASO 9
-- Parcheo del 05/12/2026: qué archivos/objetos de AP, JL, IBY, CE, ZX tocó.
-- Solo SELECTs. Correr con F5 en TOAD (PROD).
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\diag_error_pago_awt_paso9.txt"

PROMPT >>> 1. Parches del 05/12: driver, hora de inicio/fin y lo que dice el README (descripcion)
SELECT ap.patch_name, ap.patch_type, pd.driver_file_name, pr.start_date, pr.end_date, pr.success_flag
  FROM ad_applied_patches ap
  JOIN ad_patch_drivers pd ON pd.applied_patch_id = ap.applied_patch_id
  JOIN ad_patch_runs pr ON pr.patch_driver_id = pd.patch_driver_id
 WHERE ap.creation_date >= TO_DATE('05/12/2026','DD/MM/YYYY')
   AND ap.creation_date <  TO_DATE('06/12/2026','DD/MM/YYYY')
 ORDER BY pr.start_date;

PROMPT >>> 2. Archivos copiados/ejecutados el 05/12 de AP / JL / IBY / CE / ZX / FND number (version nueva)
SELECT DISTINCT f.app_short_name, f.subdir, f.filename, fv.version, pca.action_code, pr.start_date
  FROM ad_patch_runs pr
  JOIN ad_patch_run_bugs prb ON prb.patch_run_id = pr.patch_run_id
  JOIN ad_patch_run_bug_actions pca ON pca.patch_run_bug_id = prb.patch_run_bug_id
  JOIN ad_files f ON f.file_id = pca.file_id
  LEFT JOIN ad_file_versions fv ON fv.file_version_id = pca.patch_file_version_id
 WHERE pr.start_date >= TO_DATE('05/12/2026','DD/MM/YYYY')
   AND pr.start_date <  TO_DATE('06/12/2026','DD/MM/YYYY')
   AND pca.executed_flag = 'Y'
   AND (UPPER(f.app_short_name) IN ('SQLAP','AP','JL','JG','IBY','CE','ZX')
        OR LOWER(f.filename) LIKE 'ap%awt%' OR LOWER(f.filename) LIKE 'jl%'
        OR LOWER(f.filename) LIKE 'apxpa%' OR LOWER(f.filename) LIKE 'fndnum%'
        OR LOWER(f.filename) LIKE 'afnumb%' OR LOWER(f.filename) LIKE 'appaycp%'
        OR LOWER(f.filename) LIKE 'apqc%' OR LOWER(f.filename) LIKE 'apch%')
 ORDER BY f.app_short_name, f.filename;

PROMPT >>> 3. Objetos de AP / JL / IBY / CE / ZX (tablas, vistas, indices, triggers) con DDL el 05/12 - no paquetes
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI:SS') ddl
  FROM dba_objects
 WHERE last_ddl_time >= TO_DATE('05/12/2026','DD/MM/YYYY')
   AND last_ddl_time <  TO_DATE('06/12/2026','DD/MM/YYYY')
   AND object_type NOT IN ('PACKAGE BODY','SYNONYM','JAVA CLASS')
   AND (owner IN ('AP','JL','IBY','CE','ZX')
        OR object_name LIKE 'AP\_%' ESCAPE '\' OR object_name LIKE 'JL\_%' ESCAPE '\'
        OR object_name LIKE 'IBY\_%' ESCAPE '\' OR object_name LIKE 'ZX\_%' ESCAPE '\')
 ORDER BY last_ddl_time;

PROMPT >>> 4. Paquetes (spec) de AP / JL / IBY / FND con DDL el 05/12 (spec nueva = cambio real)
SELECT owner, object_name, object_type, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI:SS') ddl
  FROM dba_objects
 WHERE last_ddl_time >= TO_DATE('05/12/2026','DD/MM/YYYY')
   AND last_ddl_time <  TO_DATE('06/12/2026','DD/MM/YYYY')
   AND object_type = 'PACKAGE'
   AND (object_name LIKE 'AP\_%' ESCAPE '\' OR object_name LIKE 'JL\_%' ESCAPE '\'
        OR object_name LIKE 'IBY\_%' ESCAPE '\' OR object_name LIKE 'FND\_NUMBER%' ESCAPE '\'
        OR object_name LIKE 'GL\_CURRENCY%' ESCAPE '\' OR object_name LIKE 'FND\_PROFILE%' ESCAPE '\')
 ORDER BY last_ddl_time;

PROMPT >>> 5. Columnas de tablas AP de retenciones/pagos (para detectar columnas nuevas o cambios)
SELECT table_name, column_name, data_type, data_length, nullable, column_id
  FROM dba_tab_columns
 WHERE owner = 'AP'
   AND table_name IN ('AP_AWT_TEMP_DISTRIBUTIONS_ALL','AP_INVOICE_PAYMENTS_ALL','AP_CHECKS_ALL',
                      'AP_AWT_TAX_RATES_ALL','AP_TAX_CODES_ALL','AP_AWT_BUCKETS_ALL')
 ORDER BY table_name, column_id;

PROMPT >>> 6. Paquetes de AP/JL/FND con fuente cuyo $Header es de 2016 en adelante (versiones nuevas)
SELECT name, type, TRIM(SUBSTR(text, INSTR(text, '$Header'), 110)) header
  FROM dba_source
 WHERE owner = 'APPS'
   AND text LIKE '%$Header%'
   AND (name LIKE 'AP\_%' ESCAPE '\' OR name LIKE 'JL\_%' ESCAPE '\' OR name LIKE 'FND\_NUMBER%' ESCAPE '\'
        OR name LIKE 'IBY\_%' ESCAPE '\')
   AND REGEXP_LIKE(text, '\$Header: \S+ \S+ (201[6-9]|202[0-9])/')
 ORDER BY name, type;

PROMPT ===== FIN =====
SPOOL OFF
