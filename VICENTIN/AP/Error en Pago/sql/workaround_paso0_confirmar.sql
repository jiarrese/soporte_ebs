-- =====================================================================
-- PASO 0: CONFIRMAR la causa (TEST y PROD). Solo consultas + llamada directa
-- a AP_CUSTOM_WITHHOLDING_PKG.Ap_Special_Withheld_Amt (no modifica datos).
-- Causa: apcmawtb.pls 120.3.12010000.8 (bug 20363391) pisa el retenido con
-- P_Unrounded_WT_Amount, que JL_ZZ_AP_WITHHOLDING_PKG no informa -> NULL.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\workaround_paso0_confirmar.txt"

PROMPT >>> 0. Base
SELECT name, created, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') ahora FROM v$database;

PROMPT >>> 1. Historial de versiones aplicadas de apcmawtb.pls / apcmawts.pls / jlzzpwhb.pls
SELECT DISTINCT TO_CHAR(pr.start_date,'DD/MM/YYYY HH24:MI') fecha, ap.patch_name, f.filename, fv.version
  FROM ad_files f
  JOIN ad_patch_run_bug_actions ba ON ba.file_id = f.file_id
  JOIN ad_patch_run_bugs prb ON prb.patch_run_bug_id = ba.patch_run_bug_id
  JOIN ad_patch_runs pr ON pr.patch_run_id = prb.patch_run_id
  JOIN ad_patch_drivers pd ON pd.patch_driver_id = pr.patch_driver_id
  JOIN ad_applied_patches ap ON ap.applied_patch_id = pd.applied_patch_id
  LEFT JOIN ad_file_versions fv ON fv.file_version_id = ba.patch_file_version_id
 WHERE f.filename IN ('apcmawtb.pls','apcmawts.pls','apcawthb.pls','jlzzpwhb.pls','jlarpwhb.pls')
   AND ba.executed_flag = 'Y'
 ORDER BY 1, 3;

PROMPT >>> 2. Producto de globalizacion activo para org 83 (si no es NULL entra al codigo del bug)
VARIABLE v_out VARCHAR2(4000)
DECLARE
  v_wh   NUMBER;
  v_base NUMBER;
  v_txt  VARCHAR2(4000);
BEGIN
  AP_CALC_WITHHOLDING_PKG.g_org_id := 83;
  v_txt := 'get_product(83)=' || NVL(jg_zz_shared_pkg.get_product(83, NULL), 'NULL');

  -- Caso como lo llama JL hoy: sin importe sin redondear
  v_wh := 100; v_base := 100;
  AP_CUSTOM_WITHHOLDING_PKG.Ap_Special_Withheld_Amt(v_wh, v_base, 'PES', 'PES', NULL, 'RG 0', 'PRUEBA');
  v_txt := v_txt || ' || Sin unrounded: entra 100/100 -> sale wh=' || NVL(TO_CHAR(v_wh),'NULL') ||
           ' base=' || NVL(TO_CHAR(v_base),'NULL');

  -- Caso con importe sin redondear informado
  v_wh := 100; v_base := 100;
  AP_CUSTOM_WITHHOLDING_PKG.Ap_Special_Withheld_Amt(v_wh, v_base, 'PES', 'PES', NULL, 'RG 0', 'PRUEBA', 100);
  v_txt := v_txt || ' || Con unrounded=100: sale wh=' || NVL(TO_CHAR(v_wh),'NULL') ||
           ' base=' || NVL(TO_CHAR(v_base),'NULL');
  ROLLBACK;
  :v_out := v_txt;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    :v_out := v_txt || ' || ERROR: ' || SQLERRM;
END;
/

SELECT REPLACE(:v_out, ' || ', CHR(10)) resultado FROM dual;

PROMPT ===== FIN =====
SPOOL OFF
