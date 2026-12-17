-- =====================================================================
-- diag_parches_archivos_po_TAAA1I.sql
-- Vicentin TAAA1I - Que archivos de PO/QP/ICX/FND forms trajeron los parches
-- (formularios .fmb/.fmx, librerias .pll, paquetes .pls/.plb, java)
-- y que bugs de PO corrigieron. Objetivo: ver si cambio el formulario de OC
-- (POXPOEPO) o la logica de sourcing/precio al cambiar la Fecha de Necesidad.
-- Solo SELECTs. Ejecutar con F5 en TOAD.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 500
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\diag_parches_archivos_po_TAAA1I.txt"

PROMPT >>> 0. Base conectada (verificar que sea TAAA1I)
SELECT SYS_CONTEXT('USERTAAA1I','DB_NAME') db_name, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') fecha FROM dual;

PROMPT >>> 1. Archivos de PO / QP / ICX / CUSTOM que los parches (ultimos 60 dias) copiaron, generaron o ejecutaron
SELECT f.app_short_name, f.subdir, f.filename, fv.version,
       pca.action_code,
       TO_CHAR(MIN(pr.start_date),'DD/MM/YYYY HH24:MI') corrida
  FROM ad_patch_runs pr, ad_patch_run_bugs prb, ad_patch_run_bug_actions prba,
       ad_patch_common_actions pca, ad_files f, ad_file_versions fv
 WHERE pr.start_date >= SYSDATE - 60
   AND prb.patch_run_id = pr.patch_run_id
   AND prba.patch_run_bug_id = prb.patch_run_bug_id
   AND pca.common_action_id = prba.common_action_id
   AND f.file_id = prba.file_id
   AND fv.file_version_id (+) = prba.patch_file_version_id
   AND prba.executed_flag = 'Y'
   AND (f.app_short_name IN ('PO','QP','ICX')
        OR UPPER(f.filename) LIKE 'CUSTOM%'
        OR UPPER(f.filename) LIKE 'POX%')
 GROUP BY f.app_short_name, f.subdir, f.filename, fv.version, pca.action_code
 ORDER BY f.app_short_name, f.filename, pca.action_code;

PROMPT >>> 2. Bugs de PO / QP / ICX incluidos en los parches de los ultimos 60 dias
SELECT prb.application_short_name app, b.bug_number,
       TO_CHAR(MIN(pr.start_date),'DD/MM/YYYY HH24:MI') corrida,
       MAX(prb.applied_flag) aplicado
  FROM ad_patch_runs pr, ad_patch_run_bugs prb, ad_bugs b
 WHERE pr.start_date >= SYSDATE - 60
   AND prb.patch_run_id = pr.patch_run_id
   AND b.bug_id = prb.bug_id
   AND prb.application_short_name IN ('PO','QP','ICX')
 GROUP BY prb.application_short_name, b.bug_number
 ORDER BY prb.application_short_name, b.bug_number;

PROMPT >>> 3. Version actual registrada del formulario de OC y librerias de PO
SELECT f.app_short_name, f.subdir, f.filename, fv.version,
       TO_CHAR(fv.creation_date,'DD/MM/YYYY HH24:MI') registrada
  FROM ad_files f, ad_file_versions fv
 WHERE fv.file_id = f.file_id
   AND f.app_short_name = 'PO'
   AND UPPER(f.filename) IN ('POXPOEPO.FMB','POXPOEPO.FMX','POXCOPRI.PLL','POXPOPOL.PLL','POXPOPRI.PLL',
                             'POXPOSHI.PLL','POXCOSRC.PLL','POXDOSRC.PLL','POXPOLIN.PLL','POXPOVPO.PLL')
 ORDER BY f.filename, fv.creation_date;

PROMPT ===== FIN =====
SPOOL OFF
