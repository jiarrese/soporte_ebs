-- ============================================================================
-- Diagnostico 6: AP_IMPORT_VALIDATION_PKG (body INVALID) - PLS-00306 en CHECK_GDF_VALID
-- Solo lectura. Ejecutar como script (F5) en TEST. Compatible con Toad y SQL Developer.
-- Salida: salidas\diag_ap_import_validation_pkg.txt
-- ============================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
SET HEADING ON
SET COLSEP ";"
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\salidas\diag_ap_import_validation_pkg.txt"

PROMPT >>> 1) Estado, fecha y version (Header) de spec y body de AP_IMPORT_VALIDATION_PKG
SELECT o.object_type, o.status, TO_CHAR(o.last_ddl_time,'YYYY-MM-DD HH24:MI:SS') last_ddl,
       TO_CHAR(o.created,'YYYY-MM-DD HH24:MI:SS') created
  FROM all_objects o
 WHERE o.owner = 'APPS' AND o.object_name = 'AP_IMPORT_VALIDATION_PKG'
 ORDER BY o.object_type;

SELECT s.type, s.line, SUBSTR(s.text,1,200) texto
  FROM all_source s
 WHERE s.owner = 'APPS' AND s.name = 'AP_IMPORT_VALIDATION_PKG'
   AND s.text LIKE '%$Header%'
 ORDER BY s.type, s.line;

PROMPT >>> 2) Codigo alrededor de la linea 25054 del body (llamada a CHECK_GDF_VALID)
SELECT s.line, SUBSTR(s.text,1,220) texto
  FROM all_source s
 WHERE s.owner = 'APPS' AND s.name = 'AP_IMPORT_VALIDATION_PKG' AND s.type = 'PACKAGE BODY'
   AND s.line BETWEEN 25040 AND 25062
 ORDER BY s.line;

PROMPT >>> 3) Donde esta declarado CHECK_GDF_VALID (spec) en APPS
SELECT s.name, s.type, s.line, SUBSTR(s.text,1,200) texto
  FROM all_source s
 WHERE s.owner = 'APPS' AND s.type = 'PACKAGE'
   AND UPPER(s.text) LIKE '%CHECK_GDF_VALID%'
 ORDER BY s.name, s.line;

PROMPT >>> 4) Parametros de CHECK_GDF_VALID segun el diccionario
SELECT a.object_name, a.package_name, a.overload, a.position, a.argument_name, a.in_out, a.data_type
  FROM all_arguments a
 WHERE a.owner = 'APPS' AND a.object_name = 'CHECK_GDF_VALID'
 ORDER BY a.package_name, a.overload, a.position;

PROMPT >>> 5) Parches aplicados en los ultimos 10 dias
SELECT p.patch_name, TO_CHAR(r.start_date,'YYYY-MM-DD HH24:MI') inicio,
       TO_CHAR(r.end_date,'YYYY-MM-DD HH24:MI') fin, r.success_flag, d.driver_file_name
  FROM ad_patch_runs r, ad_patch_drivers d, ad_applied_patches p
 WHERE d.patch_driver_id = r.patch_driver_id
   AND p.applied_patch_id = d.applied_patch_id
   AND r.start_date > SYSDATE - 10
 ORDER BY r.start_date DESC;

PROMPT ===== FIN =====
SPOOL OFF
