-- paso2a_busca_casos_prueba.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Busca lotes y facturas USD abiertas para probar la generacion de ND/NC por dif. de cambio (solo SELECT).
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
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\paso2a_busca_casos_prueba.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Lotes candidatos: org 83, ultimos 365 dias, sin ND/NC generada (ATTRIBUTE4 nulo), con recibos PES pendientes de aplicar
WITH rec AS (
  SELECT crh.batch_id, cr.cash_receipt_id, cr.receipt_number, cr.currency_code, cr.pay_from_customer,
         -aps.amount_due_remaining pend_aplicar
  FROM   ar_cash_receipt_history_all crh, ar_cash_receipts_all cr, ar_payment_schedules_all aps
  WHERE  crh.first_posted_record_flag = 'Y'
  AND    crh.org_id = 83
  AND    cr.cash_receipt_id = crh.cash_receipt_id
  AND    aps.cash_receipt_id = cr.cash_receipt_id
  AND    aps.class = 'PMT'
  AND    aps.amount_due_remaining < 0
  AND    cr.currency_code = 'PES'
)
SELECT ab.batch_id, ab.name lote, TO_CHAR(ab.batch_date,'DD/MM/YYYY') fecha_lote,
       lov.tipo_batch,
       ab_dfv.xx_ar_moneda_aplic mon_aplic, ab_dfv.xx_ar_tipo_cambio_aplic tc_aplic,
       xx_ar_dif_cbio_pk.aplica_factura_primero(ab.batch_id) aplica_fc_primero,
       hca.account_number cliente_nro, SUBSTR(hp.party_name,1,40) cliente,
       COUNT(*) cant_recibos, SUM(rec.pend_aplicar) pend_aplicar_pes,
       ROUND(SUM(rec.pend_aplicar) / NULLIF(ab_dfv.xx_ar_tipo_cambio_aplic,0), 2) equiv_usd
FROM   ar_batches_all ab, ar_batches_all_dfv ab_dfv, rec,
       hz_cust_accounts hca, hz_parties hp, xx_ar_batches_to_apply_lov_v lov
WHERE  ab.org_id = 83
AND    ab.batch_date >= TRUNC(SYSDATE) - 365
AND    ab.rowid = ab_dfv.row_id
AND    ab.attribute4 IS NULL
AND    NVL(ab_dfv.xx_ar_moneda_aplic,'PES') <> 'PES'
AND    rec.batch_id = ab.batch_id
AND    hca.cust_account_id = rec.pay_from_customer
AND    hp.party_id = hca.party_id
AND    lov.batch_id(+) = ab.batch_id
GROUP  BY ab.batch_id, ab.name, ab.batch_date, lov.tipo_batch, ab_dfv.xx_ar_moneda_aplic, ab_dfv.xx_ar_tipo_cambio_aplic,
          hca.account_number, hp.party_name
ORDER  BY ab.batch_date DESC, ab.batch_id;

PROMPT >>> 2. Facturas USD abiertas de los clientes de esos lotes, con sus cuentas de ingreso (CANT_CTAS_REV > 1 = factura con varias cuentas)
WITH cli AS (
  SELECT DISTINCT cr.pay_from_customer customer_id
  FROM   ar_batches_all ab, ar_batches_all_dfv ab_dfv, ar_cash_receipt_history_all crh,
         ar_cash_receipts_all cr, ar_payment_schedules_all aps
  WHERE  ab.org_id = 83
  AND    ab.batch_date >= TRUNC(SYSDATE) - 365
  AND    ab.rowid = ab_dfv.row_id
  AND    ab.attribute4 IS NULL
  AND    NVL(ab_dfv.xx_ar_moneda_aplic,'PES') <> 'PES'
  AND    crh.batch_id = ab.batch_id
  AND    crh.first_posted_record_flag = 'Y'
  AND    cr.cash_receipt_id = crh.cash_receipt_id
  AND    cr.currency_code = 'PES'
  AND    aps.cash_receipt_id = cr.cash_receipt_id
  AND    aps.class = 'PMT'
  AND    aps.amount_due_remaining < 0
), rev AS (
  SELECT g.customer_trx_id, k.concatenated_segments cuenta, SUM(g.amount) amt
  FROM   ra_cust_trx_line_gl_dist_all g, gl_code_combinations_kfv k
  WHERE  g.account_class = 'REV'
  AND    g.account_set_flag = 'N'
  AND    k.code_combination_id = g.code_combination_id
  AND    g.customer_trx_id IN (SELECT aps.customer_trx_id
                               FROM   ar_payment_schedules_all aps
                               WHERE  aps.customer_id IN (SELECT customer_id FROM cli)
                               AND    aps.org_id = 83
                               AND    aps.class IN ('INV','DM')
                               AND    aps.status = 'OP'
                               AND    aps.invoice_currency_code = 'USD')
  GROUP  BY g.customer_trx_id, k.concatenated_segments
  HAVING SUM(g.amount) <> 0
)
SELECT hca.account_number cliente_nro, aps.trx_number, aps.class, TO_CHAR(aps.trx_date,'DD/MM/YYYY') fecha,
       aps.exchange_rate tc_fc, aps.amount_due_original orig_usd, aps.amount_due_remaining saldo_usd,
       (SELECT MIN(l.tax_rate) FROM ra_customer_trx_lines_all l
        WHERE  l.customer_trx_id = aps.customer_trx_id AND l.line_type = 'TAX' AND NVL(l.extended_amount,0) <> 0) tasa_iva,
       (SELECT COUNT(*) FROM rev r WHERE r.customer_trx_id = aps.customer_trx_id) cant_ctas_rev,
       (SELECT LISTAGG(r.cuenta || ' (' || r.amt || ')', ' | ') WITHIN GROUP (ORDER BY r.cuenta)
        FROM rev r WHERE r.customer_trx_id = aps.customer_trx_id) cuentas_rev
FROM   ar_payment_schedules_all aps, hz_cust_accounts hca
WHERE  aps.customer_id IN (SELECT customer_id FROM cli)
AND    aps.org_id = 83
AND    aps.class IN ('INV','DM')
AND    aps.status = 'OP'
AND    aps.invoice_currency_code = 'USD'
AND    aps.amount_due_remaining > 0
AND    hca.cust_account_id = aps.customer_id
ORDER  BY hca.account_number, aps.trx_date DESC;

PROMPT >>> 3. Resumen por cliente: facturas USD abiertas, cuentas REV distintas y tasas de IVA distintas
WITH fc AS (
  SELECT aps.customer_id, aps.customer_trx_id, aps.amount_due_remaining
  FROM   ar_payment_schedules_all aps
  WHERE  aps.org_id = 83
  AND    aps.class IN ('INV','DM')
  AND    aps.status = 'OP'
  AND    aps.invoice_currency_code = 'USD'
  AND    aps.amount_due_remaining > 0
  AND    aps.customer_id IN (SELECT DISTINCT cr.pay_from_customer
                             FROM   ar_batches_all ab, ar_batches_all_dfv ab_dfv, ar_cash_receipt_history_all crh,
                                    ar_cash_receipts_all cr, ar_payment_schedules_all p
                             WHERE  ab.org_id = 83
                             AND    ab.batch_date >= TRUNC(SYSDATE) - 365
                             AND    ab.rowid = ab_dfv.row_id
                             AND    ab.attribute4 IS NULL
                             AND    NVL(ab_dfv.xx_ar_moneda_aplic,'PES') <> 'PES'
                             AND    crh.batch_id = ab.batch_id
                             AND    crh.first_posted_record_flag = 'Y'
                             AND    cr.cash_receipt_id = crh.cash_receipt_id
                             AND    cr.currency_code = 'PES'
                             AND    p.cash_receipt_id = cr.cash_receipt_id
                             AND    p.class = 'PMT'
                             AND    p.amount_due_remaining < 0)
)
SELECT hca.account_number cliente_nro, SUBSTR(hp.party_name,1,40) cliente,
       COUNT(DISTINCT fc.customer_trx_id) cant_fc_usd, SUM(fc.amount_due_remaining) saldo_usd,
       (SELECT COUNT(DISTINCT g.code_combination_id) FROM ra_cust_trx_line_gl_dist_all g
        WHERE  g.customer_trx_id IN (SELECT f2.customer_trx_id FROM fc f2 WHERE f2.customer_id = fc.customer_id)
        AND    g.account_class = 'REV' AND g.account_set_flag = 'N') ctas_rev_distintas,
       (SELECT COUNT(DISTINCT l.tax_rate) FROM ra_customer_trx_lines_all l
        WHERE  l.customer_trx_id IN (SELECT f2.customer_trx_id FROM fc f2 WHERE f2.customer_id = fc.customer_id)
        AND    l.line_type = 'TAX' AND NVL(l.extended_amount,0) <> 0) tasas_iva_distintas
FROM   fc, hz_cust_accounts hca, hz_parties hp
WHERE  hca.cust_account_id = fc.customer_id
AND    hp.party_id = hca.party_id
GROUP  BY fc.customer_id, hca.account_number, hp.party_name
ORDER  BY ctas_rev_distintas DESC, cant_fc_usd DESC;

PROMPT ===== FIN =====
SPOOL OFF
