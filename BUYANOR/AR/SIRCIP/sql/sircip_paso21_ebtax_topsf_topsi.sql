/* =====================================================================
   SIRCIP - BUYANOR - PASO 21: E-Business Tax TOPSF vs TOPSI (regimen ARGENTINA-VAT)
   Impuesto, estados, tasas (IIBB SF 2.50 vs SIRCIP 1.40), cuentas y reglas ZX. Solo SELECT.
   Salida: D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso21_ebtax_topsf_topsi.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso21_ebtax_topsf_topsi.txt

PROMPT >>> 1. ZX_TAXES_B (todas las columnas) TOPSF / TOPSI
SELECT * FROM zx_taxes_b WHERE tax_regime_code = 'ARGENTINA-VAT' AND tax IN ('TOPSF', 'TOPSI') ORDER BY tax;

PROMPT >>> 2. ZX_TAXES_TL
SELECT tax_id, language, tax_full_name FROM zx_taxes_tl
 WHERE tax_id IN (SELECT tax_id FROM zx_taxes_b WHERE tax_regime_code = 'ARGENTINA-VAT' AND tax IN ('TOPSF', 'TOPSI'))
 ORDER BY 1, 2;

PROMPT >>> 3. ZX_STATUS_B
SELECT * FROM zx_status_b WHERE tax_regime_code = 'ARGENTINA-VAT' AND tax IN ('TOPSF', 'TOPSI') ORDER BY tax;

PROMPT >>> 4. ZX_RATES_B: IIBB SF 2.50 / SIRCIP 1.40 / SIRCIP NA 0.00 / IIBB SF 0
SELECT * FROM zx_rates_b
 WHERE tax_regime_code = 'ARGENTINA-VAT' AND tax_rate_code IN ('IIBB SF 2.50', 'IIBB SF 0', 'SIRCIP 1.40', 'SIRCIP NA 0.00')
 ORDER BY tax, tax_rate_code;

PROMPT >>> 5. Resumen tasas por impuesto (activas, por defecto, vigencia)
SELECT tax, COUNT(*) tasas, SUM(DECODE(active_flag, 'Y', 1, 0)) activas, SUM(DECODE(default_flg_effective_from, NULL, 0, 1)) con_default,
       MIN(effective_from) desde, MAX(NVL(effective_to, TO_DATE('31/12/4712','DD/MM/YYYY'))) hasta,
       COUNT(DISTINCT content_owner_id) owners, COUNT(DISTINCT tax_status_code) estados
  FROM zx_rates_b WHERE tax_regime_code = 'ARGENTINA-VAT' AND tax IN ('TOPSF', 'TOPSI')
 GROUP BY tax ORDER BY tax;

PROMPT >>> 6. Cuentas ZX a nivel impuesto (TAXES) y tasas por org
SELECT za.tax_account_entity_code nivel, tx.tax, za.internal_organization_id org, za.ledger_id, za.tax_account_ccid,
       za.interim_tax_ccid, za.non_rec_account_ccid
  FROM zx_accounts za, zx_taxes_b tx
 WHERE za.tax_account_entity_code = 'TAXES' AND za.tax_account_entity_id = tx.tax_id
   AND tx.tax_regime_code = 'ARGENTINA-VAT' AND tx.tax IN ('TOPSF', 'TOPSI')
 ORDER BY 2, 3;
SELECT r.tax, za.internal_organization_id org, za.ledger_id, COUNT(*) tasas_con_cuenta
  FROM zx_accounts za, zx_rates_b r
 WHERE za.tax_account_entity_code = 'RATES' AND za.tax_account_entity_id = r.tax_rate_id
   AND r.tax_regime_code = 'ARGENTINA-VAT' AND r.tax IN ('TOPSF', 'TOPSI')
 GROUP BY r.tax, za.internal_organization_id, za.ledger_id ORDER BY 1, 2;

PROMPT >>> 7. Reglas ZX (deberian estar vacias para impuestos LTE)
SELECT tax, service_type_code, COUNT(*) reglas FROM zx_rules_b
 WHERE tax_regime_code = 'ARGENTINA-VAT' AND tax IN ('TOPSF', 'TOPSI') GROUP BY tax, service_type_code ORDER BY 1, 2;

PROMPT >>> 8. Jurisdicciones ZX
SELECT tax, tax_jurisdiction_code, effective_from, effective_to FROM zx_jurisdictions_b
 WHERE tax_regime_code = 'ARGENTINA-VAT' AND tax IN ('TOPSF', 'TOPSI') ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
