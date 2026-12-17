-- paso2b_busca_sin_iva_multicuenta.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Busca facturas USD abiertas sin IVA, con varias cuentas de ingreso o con varias alicuotas, de clientes con recibos PES sin aplicar en lotes USD sin ND/NC. Solo SELECT.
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
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\paso2b_busca_sin_iva_multicuenta.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Facturas USD abiertas (org 83) con varias cuentas REV, sin IVA o con varias alicuotas, y si el cliente tiene lote USD con recibos PES pendientes
WITH fc AS (
  SELECT aps.customer_id, aps.customer_trx_id, aps.trx_number, aps.trx_date, aps.exchange_rate, aps.amount_due_remaining
  FROM   ar_payment_schedules_all aps
  WHERE  aps.org_id = 83 AND aps.class IN ('INV','DM') AND aps.status = 'OP'
  AND    aps.invoice_currency_code = 'USD' AND aps.amount_due_remaining > 0
  AND    aps.trx_date >= ADD_MONTHS(TRUNC(SYSDATE), -24)
), rev AS (
  SELECT g.customer_trx_id, COUNT(DISTINCT g.code_combination_id) ctas_rev
  FROM   ra_cust_trx_line_gl_dist_all g
  WHERE  g.customer_trx_id IN (SELECT customer_trx_id FROM fc)
  AND    g.account_class = 'REV' AND g.account_set_flag = 'N'
  GROUP  BY g.customer_trx_id
), iva AS (
  SELECT l.customer_trx_id, COUNT(DISTINCT l.tax_rate) tasas, MIN(l.tax_rate) tasa_min, MAX(l.tax_rate) tasa_max
  FROM   ra_customer_trx_lines_all l, ar_vat_tax t, jl_zz_ar_tx_categry_v cat
  WHERE  l.customer_trx_id IN (SELECT customer_trx_id FROM fc)
  AND    l.line_type = 'TAX' AND l.vat_tax_id = t.vat_tax_id AND NVL(l.extended_amount,0) <> 0
  AND    t.tax_type = 'VAT' AND NVL(t.global_attribute1,-1) = cat.tax_category_id AND cat.tax_category = 'VAT'
  GROUP  BY l.customer_trx_id
), lotes AS (
  SELECT cr.pay_from_customer customer_id, COUNT(DISTINCT ab.batch_id) lotes_pend,
         SUM(-p.amount_due_remaining) pes_pend
  FROM   ar_batches_all ab, ar_batches_all_dfv ab_dfv, ar_cash_receipt_history_all crh,
         ar_cash_receipts_all cr, ar_payment_schedules_all p
  WHERE  ab.org_id = 83 AND ab.rowid = ab_dfv.row_id AND ab.attribute4 IS NULL
  AND    NVL(ab_dfv.xx_ar_moneda_aplic,'PES') = 'USD'
  AND    crh.batch_id = ab.batch_id AND crh.first_posted_record_flag = 'Y'
  AND    cr.cash_receipt_id = crh.cash_receipt_id AND cr.currency_code = 'PES'
  AND    p.cash_receipt_id = cr.cash_receipt_id AND p.class = 'PMT' AND p.amount_due_remaining < -1
  GROUP  BY cr.pay_from_customer
)
SELECT * FROM (
SELECT hca.account_number cliente_nro, SUBSTR(hp.party_name,1,30) cliente, fc.trx_number, TO_CHAR(fc.trx_date,'DD/MM/YYYY') fecha,
       fc.exchange_rate tc, fc.amount_due_remaining saldo_usd, NVL(rev.ctas_rev,0) ctas_rev,
       NVL(iva.tasas,0) tasas_iva, iva.tasa_min, iva.tasa_max,
       CASE WHEN iva.customer_trx_id IS NULL THEN 'SIN IVA' WHEN rev.ctas_rev > 1 THEN 'VARIAS CTAS' ELSE 'VARIAS TASAS' END motivo,
       NVL(lotes.lotes_pend,0) lotes_pend, lotes.pes_pend
FROM   fc, rev, iva, lotes, hz_cust_accounts hca, hz_parties hp
WHERE  rev.customer_trx_id(+) = fc.customer_trx_id
AND    iva.customer_trx_id(+) = fc.customer_trx_id
AND    lotes.customer_id(+) = fc.customer_id
AND    hca.cust_account_id = fc.customer_id AND hp.party_id = hca.party_id
AND   (iva.customer_trx_id IS NULL OR rev.ctas_rev > 1 OR iva.tasas > 1)
ORDER  BY NVL(lotes.lotes_pend,0) DESC, motivo, fc.trx_date DESC)
WHERE ROWNUM <= 60;

PROMPT ===== FIN =====
SPOOL OFF
