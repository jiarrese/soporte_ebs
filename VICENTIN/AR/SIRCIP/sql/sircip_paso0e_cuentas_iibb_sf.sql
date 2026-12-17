/* =====================================================================
   SIRCIP - Vicentin (org 83) - PASO 0e: Cuentas contables de los codigos IIBB SF
   (referencia para dar de alta la cuenta de los codigos SIRCIP). Solo SELECT.
   Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso0e_cuentas_iibb_sf.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso0e_cuentas_iibb_sf.txt

PROMPT >>> 1. Cuenta en AR_VAT_TAX_ALL_B (codigos IIBB SF / SIRCIP vigentes)
SELECT v.vat_tax_id, v.tax_code, v.tax_rate, v.tax_account_id, gcc.concatenated_segments cuenta,
       v.interim_tax_ccid, gci.concatenated_segments cuenta_interina,
       v.adj_ccid, gca.concatenated_segments cuenta_ajuste,
       v.edisc_ccid, v.unedisc_ccid, v.finchrg_ccid
  FROM ar_vat_tax_all_b v, gl_code_combinations_kfv gcc, gl_code_combinations_kfv gci, gl_code_combinations_kfv gca
 WHERE v.org_id = 83
   AND (v.tax_code LIKE 'IIBB SF%' OR v.tax_code LIKE 'SIRCIP%')
   AND NVL(v.end_date, SYSDATE) >= SYSDATE
   AND gcc.code_combination_id (+) = v.tax_account_id
   AND gci.code_combination_id (+) = v.interim_tax_ccid
   AND gca.code_combination_id (+) = v.adj_ccid
 ORDER BY v.tax_code;

PROMPT >>> 2. Cuentas en E-Business Tax (ZX_ACCOUNTS) de las tasas IIBB SF / SIRCIP
SELECT r.tax_regime_code, r.tax, r.tax_rate_code, za.internal_organization_id org,
       za.tax_account_ccid, g1.concatenated_segments cuenta,
       za.interim_tax_ccid, g2.concatenated_segments cuenta_interina,
       za.non_rec_account_ccid, za.adj_ccid
  FROM zx_rates_b r, zx_accounts za, gl_code_combinations_kfv g1, gl_code_combinations_kfv g2
 WHERE (r.tax_rate_code LIKE 'IIBB SF%' OR r.tax_rate_code LIKE 'SIRCIP%')
   AND za.tax_account_entity_code = 'RATES'
   AND za.tax_account_entity_id = r.tax_rate_id
   AND g1.code_combination_id (+) = za.tax_account_ccid
   AND g2.code_combination_id (+) = za.interim_tax_ccid
 ORDER BY r.tax_rate_code;

PROMPT >>> 3. Cuenta usada realmente en la contabilidad AR (ultimos 90 dias, lineas TAX IIBB SF)
SELECT v.tax_code, gcc.concatenated_segments cuenta, COUNT(*) distribuciones
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all l, ra_cust_trx_line_gl_dist_all d,
       ar_vat_tax_all_b v, gl_code_combinations_kfv gcc
 WHERE t.org_id = 83
   AND t.trx_date >= TRUNC(SYSDATE) - 90
   AND l.customer_trx_id = t.customer_trx_id
   AND l.line_type = 'TAX'
   AND v.vat_tax_id = l.vat_tax_id
   AND v.tax_code LIKE 'IIBB SF%'
   AND d.customer_trx_line_id = l.customer_trx_line_id
   AND d.account_class = 'TAX'
   AND gcc.code_combination_id = d.code_combination_id
 GROUP BY v.tax_code, gcc.concatenated_segments
 ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
