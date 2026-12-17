-- paso0b_simulacion.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Orden: paso0 -> paso1 -> (generar ND/NC desde la custom) -> paso2. Rollback: paso9.
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
SET LONG 200000
SET LONGCHUNKSIZE 200000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\paso0b_simulacion.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/


PROMPT >>> 2. Distribuciones actuales de las ND/NC del Excel (por id: 4658962 lote 204139 / 4659328 lote 204299)
SELECT t.customer_trx_id, t.trx_number, g.account_class, k.concatenated_segments cuenta, SUM(g.amount) importe
FROM   ra_cust_trx_line_gl_dist_all g, ra_customer_trx_all t, gl_code_combinations_kfv k
WHERE  t.customer_trx_id IN (4658962, 4659328)
AND    g.customer_trx_id = t.customer_trx_id
AND    g.account_set_flag = 'N'
AND    k.code_combination_id = g.code_combination_id
GROUP  BY t.customer_trx_id, t.trx_number, g.account_class, k.concatenated_segments
ORDER  BY t.customer_trx_id, g.account_class, k.concatenated_segments;

PROMPT >>> 3. Aplicaciones de los lotes 1461325 (204139) y 1461493 (204299) con la dif. de cambio calculada como la vista XX_AR_TRX_TO_APPLY_V
SELECT crh.batch_id, ab.name lote, ab_dfv.xx_ar_tipo_cambio_aplic tc_dff, ab.attribute10 tc_orig_attr10, NVL(TO_NUMBER(ab.attribute10), ab_dfv.xx_ar_tipo_cambio_aplic) tc_aplic, cr.receipt_number, cr.currency_code mon_rec,
       aps.trx_number, aps.invoice_currency_code mon_fc, aps.exchange_rate tc_fc,
       ra.amount_applied,
       ROUND(ra.amount_applied * (NVL(TO_NUMBER(ab.attribute10), ab_dfv.xx_ar_tipo_cambio_aplic) - aps.exchange_rate), 2) dif_cbio
FROM   ar_cash_receipt_history_all crh, ar_cash_receipts_all cr, ar_receivable_applications_all ra,
       ar_payment_schedules_all aps, ar_batches_all ab, ar_batches_all_dfv ab_dfv
WHERE  crh.batch_id IN (1461325, 1461493)
AND    crh.first_posted_record_flag = 'Y'
AND    cr.cash_receipt_id = crh.cash_receipt_id
AND    ra.cash_receipt_id = cr.cash_receipt_id
AND    ra.application_type = 'CASH'
AND    ra.status = 'APP'
AND    ra.display = 'Y'
AND    aps.payment_schedule_id = ra.applied_payment_schedule_id
AND    ab.batch_id = crh.batch_id
AND    ab.rowid = ab_dfv.row_id
ORDER  BY crh.batch_id, cr.receipt_number, aps.trx_number;

PROMPT >>> 4. Distribuciones REV de las facturas aplicadas en otra moneda (base del prorrateo)
SELECT t.trx_number, t.invoice_currency_code mon, k.concatenated_segments cuenta, SUM(g.amount) importe_rev
FROM   ra_cust_trx_line_gl_dist_all g, ra_customer_trx_all t, gl_code_combinations_kfv k
WHERE  t.customer_trx_id IN (SELECT aps.customer_trx_id
                             FROM   ar_cash_receipt_history_all crh, ar_cash_receipts_all cr,
                                    ar_receivable_applications_all ra, ar_payment_schedules_all aps
                             WHERE  crh.batch_id IN (1461325, 1461493)
                             AND    crh.first_posted_record_flag = 'Y'
                             AND    cr.cash_receipt_id = crh.cash_receipt_id
                             AND    ra.cash_receipt_id = cr.cash_receipt_id
                             AND    ra.application_type = 'CASH'
                             AND    ra.status = 'APP'
                             AND    ra.display = 'Y'
                             AND    aps.payment_schedule_id = ra.applied_payment_schedule_id
                             AND    aps.invoice_currency_code <> cr.currency_code)
AND    g.customer_trx_id = t.customer_trx_id
AND    g.account_class = 'REV'
AND    g.account_set_flag = 'N'
AND    k.code_combination_id = g.code_combination_id
GROUP  BY t.trx_number, t.invoice_currency_code, k.concatenated_segments
ORDER  BY t.trx_number, k.concatenated_segments;

PROMPT >>> 5. SIMULACION logica nueva: dif. de cambio por factura prorrateada por cuenta REV y agrupada por alicuota + cuenta
WITH apl AS (
  SELECT crh.batch_id, aps.customer_trx_id,
         ROUND(SUM(ra.amount_applied * (NVL(TO_NUMBER(ab.attribute10), ab_dfv.xx_ar_tipo_cambio_aplic) - aps.exchange_rate)), 2) exchange_gain_loss
  FROM   ar_cash_receipt_history_all crh, ar_cash_receipts_all cr, ar_receivable_applications_all ra,
         ar_payment_schedules_all aps, ar_batches_all ab, ar_batches_all_dfv ab_dfv
  WHERE  crh.batch_id IN (1461325, 1461493)
  AND    crh.first_posted_record_flag = 'Y'
  AND    cr.cash_receipt_id = crh.cash_receipt_id
  AND    ra.cash_receipt_id = cr.cash_receipt_id
  AND    ra.application_type = 'CASH'
  AND    ra.status = 'APP'
  AND    ra.display = 'Y'
  AND    aps.payment_schedule_id = ra.applied_payment_schedule_id
  AND    aps.invoice_currency_code <> cr.currency_code
  AND    ab.batch_id = crh.batch_id
  AND    ab.rowid = ab_dfv.row_id
  GROUP  BY crh.batch_id, aps.customer_trx_id
  HAVING ROUND(SUM(ra.amount_applied * (NVL(TO_NUMBER(ab.attribute10), ab_dfv.xx_ar_tipo_cambio_aplic) - aps.exchange_rate)), 2) <> 0
), iva AS (
  SELECT l.customer_trx_id, MIN(l.tax_rate) tax_rate
  FROM   ra_customer_trx_lines_all l, ar_vat_tax t, jl_zz_ar_tx_categry_v cat
  WHERE  l.customer_trx_id IN (SELECT customer_trx_id FROM apl)
  AND    l.line_type = 'TAX'
  AND    l.vat_tax_id = t.vat_tax_id
  AND    NVL(l.extended_amount,0) <> 0
  AND    t.tax_type = 'VAT'
  AND    NVL(t.global_attribute1,-1) = cat.tax_category_id
  AND    cat.tax_category = 'VAT'
  GROUP  BY l.customer_trx_id
), d AS (
  SELECT g.customer_trx_id, g.code_combination_id, SUM(g.amount) amt,
         SUM(SUM(g.amount)) OVER (PARTITION BY g.customer_trx_id) tot
  FROM   ra_cust_trx_line_gl_dist_all g
  WHERE  g.account_class = 'REV'
  AND    g.account_set_flag = 'N'
  AND    g.customer_trx_id IN (SELECT customer_trx_id FROM apl)
  GROUP  BY g.customer_trx_id, g.code_combination_id
  HAVING SUM(g.amount) <> 0
), x AS (
  SELECT a.batch_id, SIGN(a.exchange_gain_loss) signo, NVL(i.tax_rate,0) tax_rate,
         d.code_combination_id ccid,
         a.exchange_gain_loss * NVL(d.amt / NULLIF(d.tot,0), 1) bruto
  FROM   apl a, iva i, d
  WHERE  i.customer_trx_id(+) = a.customer_trx_id
  AND    d.customer_trx_id(+) = a.customer_trx_id
)
SELECT x.batch_id, DECODE(x.signo,1,'ND','NC') tipo, x.tax_rate,
       NVL(k.concatenated_segments,'(memo DIFCAM)') cuenta_ingreso,
       ROUND(SUM(x.bruto),2) bruto,
       ROUND(SUM(x.bruto)*100/(100+x.tax_rate),2) neto_linea,
       ROUND(SUM(x.bruto)*x.tax_rate/(100+x.tax_rate),2) iva_linea
FROM   x, gl_code_combinations_kfv k
WHERE  k.code_combination_id(+) = x.ccid
GROUP  BY x.batch_id, x.signo, x.tax_rate, k.concatenated_segments
ORDER  BY x.batch_id, x.signo DESC, x.tax_rate, k.concatenated_segments;

PROMPT ===== FIN =====
SPOOL OFF
