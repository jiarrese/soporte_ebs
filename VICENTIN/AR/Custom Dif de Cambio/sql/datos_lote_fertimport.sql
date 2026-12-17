-- datos_lote_fertimport.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Datos para armar el lote/recibo de prueba de FERTIMPORT copiando los lotes USD usados en las pruebas. Solo SELECT.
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
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\datos_lote_fertimport.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Lotes de las pruebas: origen, metodo de recibo, cuenta bancaria y DFF
SELECT ab.batch_id, ab.name lote, bs.name origen_lote, rm.name metodo_recibo, cba.bank_account_name cuenta_banco,
       ab.currency_code, ab.attribute_category contexto_dff,
       ab_dfv.xx_ar_moneda_aplic, ab_dfv.xx_ar_tipo_cambio_aplic, ab_dfv.xx_ar_direccion,
       ab.attribute1, ab.attribute2, ab.attribute3, ab.attribute5, ab.attribute6, ab.attribute7, ab.attribute8, ab.attribute11, ab.attribute12
FROM   ar_batches_all ab, ar_batches_all_dfv ab_dfv, ar_batch_sources_all bs, ar_receipt_methods rm, ce_bank_acct_uses_all bau, ce_bank_accounts cba
WHERE  ab.batch_id IN (1464684, 1464970, 1466009)
AND    ab.rowid = ab_dfv.row_id
AND    bs.batch_source_id(+) = ab.batch_source_id AND bs.org_id(+) = ab.org_id
AND    rm.receipt_method_id(+) = ab.receipt_method_id
AND    bau.bank_acct_use_id(+) = ab.remit_bank_acct_use_id
AND    cba.bank_account_id(+) = bau.bank_account_id;

PROMPT >>> 2. Recibos de esos lotes: metodo de recibo y tipo
SELECT crh.batch_id, cr.receipt_number, rm.name metodo_recibo, cr.type, cr.currency_code, cr.amount
FROM   ar_cash_receipt_history_all crh, ar_cash_receipts_all cr, ar_receipt_methods rm
WHERE  crh.batch_id IN (1464684, 1464970, 1466009) AND crh.first_posted_record_flag = 'Y'
AND    cr.cash_receipt_id = crh.cash_receipt_id
AND    rm.receipt_method_id = cr.receipt_method_id;

PROMPT >>> 3. FERTIMPORT: direccion de facturacion de la factura A-0056-00137454 y su cuenta de ingreso
SELECT t.trx_number, t.bill_to_site_use_id, su.location direccion, su.site_use_code, hps.party_site_number,
       loc.address1, loc.city
FROM   ra_customer_trx_all t, hz_cust_site_uses_all su, hz_cust_acct_sites_all cas, hz_party_sites hps, hz_locations loc
WHERE  t.org_id = 83 AND t.trx_number = 'A-0056-00137454'
AND    su.site_use_id = t.bill_to_site_use_id
AND    cas.cust_acct_site_id = su.cust_acct_site_id
AND    hps.party_site_id = cas.party_site_id
AND    loc.location_id = hps.location_id;

SELECT t.trx_number, g.account_class, k.concatenated_segments cuenta, SUM(g.amount) importe
FROM   ra_customer_trx_all t, ra_cust_trx_line_gl_dist_all g, gl_code_combinations_kfv k
WHERE  t.org_id = 83 AND t.trx_number = 'A-0056-00137454'
AND    g.customer_trx_id = t.customer_trx_id AND g.account_set_flag = 'N'
AND    k.code_combination_id = g.code_combination_id
GROUP  BY t.trx_number, g.account_class, k.concatenated_segments;

PROMPT ===== FIN =====
SPOOL OFF
