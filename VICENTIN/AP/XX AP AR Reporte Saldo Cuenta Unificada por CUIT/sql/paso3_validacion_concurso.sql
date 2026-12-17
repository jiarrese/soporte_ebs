-- =====================================================================
-- paso3_validacion_concurso.sql  (no modifica datos; usa las GTT)
-- Simula el Before Report de XXAPARSR para org 83 al dia de hoy y muestra resultados.
-- IMPORTANTE: TOAD con AutoCommit OFF (las GTT se vacian en COMMIT).
-- Salida: salidas\paso3_validacion_concurso.txt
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP AR Reporte Saldo Cuenta Unificada por CUIT\salidas\paso3_validacion_concurso.txt"

PROMPT >>> 0. Carga (cargar_t_ap_ar_aux + uni_cuit + fid_uni_cuit) org 83, fecha hoy
BEGIN
  DELETE bolinf.xx_ap_ar_aux;
  DELETE bolinf.xx_ap_ar_ctacte_cuit;
  DELETE bolinf.xx_ap_ar_fid_ctacte_cuit;
  bolinf.xx_ap_ar_imp_cta_unif_pk.cargar_t_ap_ar_aux            (TO_CHAR(TRUNC(SYSDATE)), '83');
  bolinf.xx_ap_ar_imp_cta_unif_pk.cargar_t_ctacte_cuit_uni_cuit (TO_CHAR(TRUNC(SYSDATE)), '83');
  bolinf.xx_ap_ar_imp_cta_unif_pk.cargar_t_fid_cta_cuit_uni_cuit(TO_CHAR(TRUNC(SYSDATE)), '83');
END;
/

PROMPT >>> 1. XX_AP_AR_AUX por flag concurso / moneda
SELECT NVL(concurso,'(null)') concurso, currency_code, COUNT(*) cant, SUM(amount) amount
  FROM bolinf.xx_ap_ar_aux GROUP BY concurso, currency_code ORDER BY 1,2;

PROMPT >>> 2. Control cruzado AP directo (facturas*-1 y pagos en sites CONCURSO, org 83)
SELECT 'FACTURAS' origen, ai.invoice_currency_code moneda, COUNT(*) cant, SUM(ai.invoice_amount * -1) amount
  FROM ap_invoices_all ai, ap_supplier_sites_all ss, ap_suppliers pv, po_lookup_codes plc, fnd_lookup_values_vl fnd
 WHERE ss.vendor_site_id = ai.vendor_site_id AND ss.attribute6 = 'CONCURSO'
   AND pv.vendor_id = ai.vendor_id AND plc.lookup_code = pv.vendor_type_lookup_code AND plc.lookup_type = 'VENDOR TYPE'
   AND fnd.lookup_type = 'JLAR_LEGAL_TRX_CATEGORY' AND fnd.lookup_code = ai.global_attribute11
   AND ai.org_id = 83 AND ai.invoice_date <= TRUNC(SYSDATE)
 GROUP BY ai.invoice_currency_code
UNION ALL
SELECT 'PAGOS', ac.currency_code, COUNT(*), SUM(ac.amount)
  FROM ap_checks_all ac, ap_supplier_sites_all ss
 WHERE ss.vendor_site_id = ac.vendor_site_id AND ss.attribute6 = 'CONCURSO'
   AND ac.status_lookup_code <> 'VOIDED' AND ac.org_id = 83 AND ac.check_date <= TRUNC(SYSDATE)
 GROUP BY ac.currency_code;

PROMPT >>> 3. Totales XX_AP_AR_CTACTE_CUIT
SELECT COUNT(*) cuits, SUM(imp_pesos) imp_pesos_sin_conc, SUM(imp_conc_dolares) conc_usd, SUM(imp_conc_pesos) conc_conv,
       SUM(CASE WHEN NVL(imp_conc_pesos,0) <> 0 THEN 1 ELSE 0 END) cuits_con_concurso,
       SUM(CASE WHEN imp_pesos = 0 AND NVL(imp_conc_pesos,0) <> 0 THEN 1 ELSE 0 END) cuits_solo_concurso
  FROM bolinf.xx_ap_ar_ctacte_cuit;

PROMPT >>> 4. Totales XX_AP_AR_FID_CTACTE_CUIT
SELECT COUNT(*) cuits, SUM(imp_pesos) imp_pesos_sin_conc, SUM(imp_conc_dolares) conc_usd, SUM(imp_conc_pesos) conc_conv
  FROM bolinf.xx_ap_ar_fid_ctacte_cuit;

PROMPT >>> 5. Top 30 CUIT con concurso (TOTAL_COMO_ANTES = lo que mostraba SALDO CLI-PROV antes del cambio)
SELECT * FROM (
  SELECT cuit, SUBSTR(cuit_name,1,40) razon, imp_orig_pesos, imp_orig_dolares, TRUNC(imp_pesos,2) saldo_cli_prov,
         imp_conc_dolares, TRUNC(imp_conc_pesos,2) conc_conv, TRUNC(imp_pesos + imp_conc_pesos,2) total_como_antes
    FROM bolinf.xx_ap_ar_ctacte_cuit
   WHERE NVL(imp_conc_pesos,0) <> 0
   ORDER BY ABS(imp_conc_pesos) DESC)
 WHERE ROWNUM <= 30;

PROMPT >>> 6. Query nueva del reporte (primeras 40 filas con concurso)
SELECT * FROM (
SELECT
    cuit                                                                                CUIT
   ,cuit_name                                                                           RAZON
   ,ltrim(rtrim(TO_CHAR((imp_orig_pesos),'999999999990D00')))                          SALDO_PESOS
   ,ltrim(rtrim(TO_CHAR((imp_orig_dolares),'999999999990D00')))                        SALDO_DOLARES
   ,ltrim(rtrim(TO_CHAR((imp_orig_eur),'999999999990D00')))                            SALDO_EURO
   ,ltrim(rtrim(TO_CHAR((imp_orig_otro),'999999999990D00')))                           SALDO_OTRO
   ,ltrim(rtrim(TO_CHAR((TRUNC(imp_pesos,2)),'999999999990D00')))                      SALDO_CLI_PROV
   ,ltrim(rtrim(TO_CHAR((NVL(imp_conc_dolares,0)),'999999999990D00')))                 SALDO_CONC_USD
   ,ltrim(rtrim(TO_CHAR((TRUNC(NVL(imp_conc_pesos,0),2)),'999999999990D00')))          SALDO_CONC_CONV
FROM    BOLINF.XX_AP_AR_CTACTE_CUIT
WHERE  (imp_pesos<>0 OR NVL(imp_conc_pesos,0)<>0)
  AND  NVL(imp_conc_pesos,0)<>0)
WHERE ROWNUM <= 40;

ROLLBACK;
PROMPT ===== FIN =====
SPOOL OFF
