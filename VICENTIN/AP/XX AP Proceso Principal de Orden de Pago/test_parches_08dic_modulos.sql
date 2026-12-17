-- =====================================================================
-- Consulta Nora 15/12: que modulos de EBS tocan los 5 parches aplicados
-- en TEST el 08/12/2026 (40146152, 40005443, 36590846, 32412411, 39467444).
-- Solo lectura. F5 en TOAD, conectado a TEST (TAAA1I).
-- Filtra primero las corridas del 08/12 y agrupa, para no colgarse.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\test_parches_08dic_modulos.txt"

PROMPT >>> 0. Base
SELECT SYS_CONTEXT('USERENV','DB_NAME') db, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fecha FROM dual;

PROMPT >>> 1. Archivos efectivamente copiados/ejecutados por parche y modulo (08/12)
COLUMN patch_name FORMAT A12
COLUMN modulo     FORMAT A10
COLUMN nombre     FORMAT A50
WITH runs AS (
  SELECT /*+ MATERIALIZE */ pr.patch_run_id, ap.patch_name
    FROM ad_patch_runs pr, ad_patch_drivers pd, ad_applied_patches ap
   WHERE pd.patch_driver_id  = pr.patch_driver_id
     AND ap.applied_patch_id = pd.applied_patch_id
     AND pr.start_date >= TO_DATE('08/12/2026','DD/MM/YYYY')
     AND pr.start_date <  TO_DATE('09/12/2026','DD/MM/YYYY')
)
SELECT r.patch_name, f.app_short_name modulo, a.application_name nombre,
       COUNT(DISTINCT f.file_id) archivos
  FROM runs r, ad_patch_run_bugs prb, ad_patch_run_bug_actions pra,
       ad_files f, fnd_application_vl a
 WHERE prb.patch_run_id     = r.patch_run_id
   AND pra.patch_run_bug_id = prb.patch_run_bug_id
   AND pra.executed_flag    = 'Y'
   AND f.file_id            = pra.file_id
   AND a.application_short_name(+) = f.app_short_name
 GROUP BY r.patch_name, f.app_short_name, a.application_name
 ORDER BY r.patch_name, 4 DESC;

PROMPT >>> 2. Detalle de archivos de AP / JL / JG / IBY / XLA / CE / ZX (08/12)
COLUMN archivo FORMAT A40
COLUMN version FORMAT A30
WITH runs AS (
  SELECT /*+ MATERIALIZE */ pr.patch_run_id, ap.patch_name
    FROM ad_patch_runs pr, ad_patch_drivers pd, ad_applied_patches ap
   WHERE pd.patch_driver_id  = pr.patch_driver_id
     AND ap.applied_patch_id = pd.applied_patch_id
     AND pr.start_date >= TO_DATE('08/12/2026','DD/MM/YYYY')
     AND pr.start_date <  TO_DATE('09/12/2026','DD/MM/YYYY')
)
SELECT DISTINCT r.patch_name, f.app_short_name modulo, f.filename archivo, v.version
  FROM runs r, ad_patch_run_bugs prb, ad_patch_run_bug_actions pra,
       ad_files f, ad_file_versions v
 WHERE prb.patch_run_id     = r.patch_run_id
   AND pra.patch_run_bug_id = prb.patch_run_bug_id
   AND pra.executed_flag    = 'Y'
   AND f.file_id            = pra.file_id
   AND v.file_version_id(+) = pra.patch_file_version_id
   AND f.app_short_name IN ('SQLAP','AP','JL','JG','IBY','XLA','CE','ZX')
 ORDER BY r.patch_name, f.app_short_name, f.filename;

PROMPT ===== FIN =====
SPOOL OFF
