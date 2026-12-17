-- =====================================================================
-- diag_version_poxpoepo_registrada_PAAA1I.sql
-- Version de POXPOEPO y librerias de PO registradas por AD en PAAA1I
-- (para comparar con lo que hay fisicamente en el servidor: si el archivo
--  tiene otra version o fecha que la registrada -> copia/compilacion manual)
-- Solo SELECTs. Ejecutar con F5 en TOAD.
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

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\diag_version_poxpoepo_registrada_PAAA1I.txt"

PROMPT >>> 0. Base conectada
SELECT SYS_CONTEXT('USERPAAA1I','DB_NAME') db_name, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') fecha FROM dual;

PROMPT >>> 1. Ultima version registrada por archivo (formulario de OC y librerias de lineas/entregas)
SELECT f.app_short_name, f.subdir, f.filename, fv.version,
       TO_CHAR(fv.creation_date,'DD/MM/YYYY HH24:MI') registrada
  FROM ad_files f, ad_file_versions fv
 WHERE fv.file_id = f.file_id
   AND f.app_short_name = 'PO'
   AND UPPER(f.filename) IN ('POXPOEPO.FMB','POXPOEPO.PLL','POXPOPOL.PLL','POXPOPOS.PLL',
                             'POXPOVPO.FMB','POXCOSEU.PLL','POXDOCON.PLL')
   AND fv.creation_date = (SELECT MAX(fv2.creation_date) FROM ad_file_versions fv2
                            WHERE fv2.file_id = f.file_id)
 ORDER BY f.filename;

PROMPT >>> 2. Ultimas ejecuciones de AD sobre POXPOEPO (copy / genform)
SELECT f.filename, pca.action_code, fv.version,
       TO_CHAR(pr.start_date,'DD/MM/YYYY HH24:MI') corrida, ap.patch_name
  FROM ad_patch_runs pr, ad_applied_patches ap, ad_patch_run_bugs prb, ad_patch_run_bug_actions prba,
       ad_patch_common_actions pca, ad_files f, ad_file_versions fv
 WHERE prb.patch_run_id = pr.patch_run_id
   AND ap.applied_patch_id (+) = pr.applied_patch_id
   AND prba.patch_run_bug_id = prb.patch_run_bug_id
   AND pca.common_action_id = prba.common_action_id
   AND f.file_id = prba.file_id
   AND fv.file_version_id (+) = prba.patch_file_version_id
   AND prba.executed_flag = 'Y'
   AND f.app_short_name = 'PO'
   AND UPPER(f.filename) IN ('POXPOEPO.FMB','POXPOEPO.PLL','POXPOPOL.PLL','POXPOPOS.PLL')
   AND pr.start_date >= ADD_MONTHS(SYSDATE, -24)
 ORDER BY pr.start_date, f.filename;

PROMPT ===== FIN =====
SPOOL OFF
