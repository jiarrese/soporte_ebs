-- =====================================================================
-- Consulta Nora 15/12: parches aplicados en TEST desde el 19/11/2026
-- (el 19/11 se aplico en TEST el 22384200, el que rompio los pagos
-- con retencion). Solo lectura. F5 en TOAD, conectado a TEST (TAAA1I).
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\test_parches_desde_19nov.txt"

PROMPT >>> 0. Base (tiene que ser TAAA1I)
SELECT SYS_CONTEXT('USERENV','DB_NAME') db, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fecha FROM dual;

PROMPT >>> 1. Corridas de parches desde el 18/11/2026 (adpatch / AD_PATCH_RUNS)
COLUMN patch_name   FORMAT A15
COLUMN driver       FORMAT A20
COLUMN patch_type   FORMAT A15
SELECT ap.patch_name,
       ap.patch_type,
       pd.driver_file_name driver,
       TO_CHAR(pr.start_date,'DD/MM/YYYY HH24:MI') inicio,
       TO_CHAR(pr.end_date,'DD/MM/YYYY HH24:MI')   fin,
       pr.success_flag
  FROM ad_patch_runs pr, ad_patch_drivers pd, ad_applied_patches ap
 WHERE pd.patch_driver_id   = pr.patch_driver_id
   AND ap.applied_patch_id  = pd.applied_patch_id
   AND pr.start_date       >= TO_DATE('18/11/2026','DD/MM/YYYY')
 ORDER BY pr.start_date;

PROMPT >>> 2. Parches registrados en AD_APPLIED_PATCHES desde el 18/11/2026
SELECT patch_name, patch_type,
       TO_CHAR(creation_date,'DD/MM/YYYY HH24:MI') creado,
       TO_CHAR(last_update_date,'DD/MM/YYYY HH24:MI') actualizado
  FROM ad_applied_patches
 WHERE creation_date >= TO_DATE('18/11/2026','DD/MM/YYYY')
    OR last_update_date >= TO_DATE('18/11/2026','DD/MM/YYYY')
 ORDER BY creation_date;

PROMPT >>> 3. Bugs incluidos en esos parches (AD_PATCH_RUN_BUGS)
COLUMN bug_number FORMAT A15
COLUMN aplicacion FORMAT A12
SELECT ap.patch_name, b.bug_number, b.application_short_name aplicacion,
       prb.applied_flag, TO_CHAR(pr.start_date,'DD/MM/YYYY HH24:MI') fecha
  FROM ad_patch_runs pr, ad_patch_drivers pd, ad_applied_patches ap,
       ad_patch_run_bugs prb, ad_bugs b
 WHERE pd.patch_driver_id   = pr.patch_driver_id
   AND ap.applied_patch_id  = pd.applied_patch_id
   AND prb.patch_run_id     = pr.patch_run_id
   AND b.bug_id             = prb.bug_id
   AND pr.start_date       >= TO_DATE('18/11/2026','DD/MM/YYYY')
 ORDER BY pr.start_date, b.bug_number;

PROMPT >>> 4. Archivos de AP / JL / IBY tocados por esos parches
COLUMN archivo FORMAT A35
COLUMN version FORMAT A30
SELECT ap.patch_name, f.app_short_name app, f.filename archivo, v.version,
       TO_CHAR(pr.start_date,'DD/MM/YYYY HH24:MI') fecha
  FROM ad_patch_runs pr, ad_patch_drivers pd, ad_applied_patches ap,
       ad_patch_run_bugs prb, ad_patch_run_bug_actions pra,
       ad_patch_common_actions pca, ad_files f, ad_file_versions v
 WHERE pd.patch_driver_id      = pr.patch_driver_id
   AND ap.applied_patch_id     = pd.applied_patch_id
   AND prb.patch_run_id        = pr.patch_run_id
   AND pra.patch_run_bug_id    = prb.patch_run_bug_id
   AND pca.common_action_id    = pra.common_action_id
   AND f.file_id               = pca.file_id
   AND v.file_version_id(+)    = pra.patch_file_version_id
   AND pra.executed_flag       = 'Y'
   AND f.app_short_name IN ('SQLAP','AP','JL','JG','IBY','XLA')
   AND pr.start_date          >= TO_DATE('18/11/2026','DD/MM/YYYY')
 ORDER BY pr.start_date, f.app_short_name, f.filename;

PROMPT ===== FIN =====
SPOOL OFF
