-- =====================================================================
-- TPR UO (ORG_ID 896) - Pre-chequeo FC A-0012-00138531 vs A-0012-00138530
-- Solo SELECTs. Ejecutar con F5 en TOAD (PAAA1I).
-- Salida: D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\precheck_fc_138531.txt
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
SPOOL "D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\precheck_fc_138531.txt"

PROMPT >>> 1. Cabecera de las transacciones (cualquier origen, org 896)
SELECT t.customer_trx_id, t.trx_number, TO_CHAR(t.trx_date,'DD/MM/YYYY') trx_date,
       bs.name origen, bs.batch_source_id, tt.name tipo, tt.type clase,
       p.party_name cliente, ca.account_number nro_cliente,
       t.invoice_currency_code mon, t.exchange_rate tc, t.complete_flag, t.status_trx,
       t.previous_customer_trx_id, t.interface_header_context, t.interface_header_attribute1,
       t.ct_reference, t.doc_sequence_value, TO_CHAR(t.creation_date,'DD/MM/YYYY HH24:MI') creado
  FROM ra_customer_trx_all t, ra_batch_sources_all bs, ra_cust_trx_types_all tt,
       hz_cust_accounts ca, hz_parties p
 WHERE t.org_id = 896
   AND t.trx_number LIKE '%0012-0013853%'
   AND bs.batch_source_id = t.batch_source_id AND bs.org_id = t.org_id
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id
   AND ca.cust_account_id = t.bill_to_customer_id
   AND p.party_id = ca.party_id
 ORDER BY t.trx_number;

PROMPT >>> 2. Atributos globales / DFF de la cabecera (CAE, vto CAE, etc.)
SELECT t.trx_number,
       'GA1-10: '||t.global_attribute1||'|'||t.global_attribute2||'|'||t.global_attribute3||'|'||t.global_attribute4||'|'||t.global_attribute5||'|'||
       t.global_attribute6||'|'||t.global_attribute7||'|'||t.global_attribute8||'|'||t.global_attribute9||'|'||t.global_attribute10 ga_1_10,
       'GA11-20: '||t.global_attribute11||'|'||t.global_attribute12||'|'||t.global_attribute13||'|'||t.global_attribute14||'|'||t.global_attribute15||'|'||
       t.global_attribute16||'|'||t.global_attribute17||'|'||t.global_attribute18||'|'||t.global_attribute19||'|'||t.global_attribute20 ga_11_20,
       'ATT('||t.attribute_category||'): '||t.attribute1||'|'||t.attribute2||'|'||t.attribute3||'|'||t.attribute4||'|'||t.attribute5||'|'||
       t.attribute6||'|'||t.attribute7||'|'||t.attribute8||'|'||t.attribute9||'|'||t.attribute10||'|'||t.attribute11||'|'||t.attribute12||'|'||
       t.attribute13||'|'||t.attribute14||'|'||t.attribute15 dff
  FROM ra_customer_trx_all t
 WHERE t.org_id = 896
   AND t.trx_number LIKE '%0012-0013853%'
 ORDER BY t.trx_number;

PROMPT >>> 3. Lineas
SELECT t.trx_number, l.line_number, l.line_type, l.description, l.quantity_invoiced qty,
       l.unit_selling_price precio, l.extended_amount importe, l.vat_tax_id, l.tax_rate
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all l
 WHERE t.org_id = 896 AND t.trx_number LIKE '%0012-0013853%'
   AND l.customer_trx_id = t.customer_trx_id
 ORDER BY t.trx_number, l.line_type, l.line_number;

PROMPT >>> 4. Payment schedule (saldo, aplicado, acreditado)
SELECT t.trx_number, ps.payment_schedule_id, ps.status, ps.amount_due_original, ps.amount_due_remaining,
       ps.amount_applied, ps.amount_credited, ps.amount_adjusted, ps.acctd_amount_due_remaining,
       TO_CHAR(ps.due_date,'DD/MM/YYYY') vto, TO_CHAR(ps.gl_date,'DD/MM/YYYY') gl_date
  FROM ra_customer_trx_all t, ar_payment_schedules_all ps
 WHERE t.org_id = 896 AND t.trx_number LIKE '%0012-0013853%'
   AND ps.customer_trx_id = t.customer_trx_id
 ORDER BY t.trx_number;

PROMPT >>> 5. Aplicaciones (recibos / NC) contra las facturas
SELECT t.trx_number fc, ra.application_type, ra.status, ra.amount_applied,
       TO_CHAR(ra.gl_date,'DD/MM/YYYY') gl_date, ra.posting_control_id, ra.cash_receipt_id, ra.customer_trx_id nc_trx_id
  FROM ra_customer_trx_all t, ar_receivable_applications_all ra
 WHERE t.org_id = 896 AND t.trx_number LIKE '%0012-0013853%'
   AND ra.applied_customer_trx_id = t.customer_trx_id
 ORDER BY t.trx_number, ra.gl_date;

PROMPT >>> 6. Ajustes
SELECT t.trx_number, a.adjustment_number, a.type, a.amount, a.status, TO_CHAR(a.gl_date,'DD/MM/YYYY') gl_date
  FROM ra_customer_trx_all t, ar_adjustments_all a
 WHERE t.org_id = 896 AND t.trx_number LIKE '%0012-0013853%'
   AND a.customer_trx_id = t.customer_trx_id;

PROMPT >>> 7. Distribuciones (posteo en GL)
SELECT t.trx_number, d.account_class, d.amount, d.acctd_amount, gcc.concatenated_segments cuenta,
       TO_CHAR(d.gl_date,'DD/MM/YYYY') gl_date, d.posting_control_id, TO_CHAR(d.gl_posted_date,'DD/MM/YYYY') gl_posted
  FROM ra_customer_trx_all t, ra_cust_trx_line_gl_dist_all d, gl_code_combinations_kfv gcc
 WHERE t.org_id = 896 AND t.trx_number LIKE '%0012-0013853%'
   AND d.customer_trx_id = t.customer_trx_id
   AND d.account_set_flag = 'N'
   AND gcc.code_combination_id = d.code_combination_id
 ORDER BY t.trx_number, d.account_class;

PROMPT >>> 8. SLA: entidad, eventos y cabeceras contables
SELECT te.transaction_number, te.entity_id, e.event_id, e.event_type_code, e.event_status_code, e.process_status_code,
       h.ae_header_id, h.period_name, TO_CHAR(h.accounting_date,'DD/MM/YYYY') acc_date,
       h.accounting_entry_status_code, h.gl_transfer_status_code, h.ledger_id
  FROM ra_customer_trx_all t, xla.xla_transaction_entities te, xla_events e, xla_ae_headers h
 WHERE t.org_id = 896 AND t.trx_number LIKE '%0012-0013853%'
   AND te.application_id = 222 AND te.entity_code = 'TRANSACTIONS'
   AND te.source_id_int_1 = t.customer_trx_id
   AND e.application_id = 222 AND e.entity_id = te.entity_id
   AND h.application_id (+) = 222 AND h.event_id (+) = e.event_id
 ORDER BY te.transaction_number, e.event_id;

PROMPT >>> 9. Estado de periodos AR (222) y GL (101) - octubre y noviembre 2026
SELECT DECODE(ps.application_id,222,'AR',101,'GL') modulo, ps.ledger_id, ps.period_name,
       ps.closing_status, TO_CHAR(ps.start_date,'DD/MM/YYYY') desde, TO_CHAR(ps.end_date,'DD/MM/YYYY') hasta
  FROM gl_period_statuses ps, hr_operating_units ou
 WHERE ou.organization_id = 896
   AND ps.ledger_id = ou.set_of_books_id
   AND ps.application_id IN (222,101)
   AND ps.start_date BETWEEN TO_DATE('01/10/2026','DD/MM/YYYY') AND TO_DATE('30/11/2026','DD/MM/YYYY')
   AND NVL(ps.adjustment_period_flag,'N') = 'N'
 ORDER BY ps.application_id, ps.start_date;

PROMPT >>> 10. Origenes de TPR relacionados (0012 / 9912 / 8812) y su numeracion
SELECT bs.batch_source_id, bs.name, bs.description, bs.batch_source_type, bs.status,
       bs.auto_trx_numbering_flag auto_num, bs.copy_doc_number_flag, bs.last_batch_num,
       bs.default_inv_trx_type, bs.credit_memo_batch_source_id,
       bs.global_attribute_category, bs.global_attribute1 ga1, bs.global_attribute2 ga2, bs.global_attribute3 ga3,
       bs.global_attribute4 ga4, bs.global_attribute5 ga5, bs.global_attribute6 ga6, bs.global_attribute7 ga7,
       TO_CHAR(bs.end_date,'DD/MM/YYYY') fin
  FROM ra_batch_sources_all bs
 WHERE bs.org_id = 896
   AND (bs.name LIKE '%0012%' OR bs.name LIKE '%9912%' OR bs.name LIKE '%8812%'
        OR bs.batch_source_id IN (SELECT t.batch_source_id FROM ra_customer_trx_all t
                                   WHERE t.org_id = 896 AND t.trx_number LIKE '%0012-0013853%'))
 ORDER BY bs.name;

PROMPT >>> 11. Otros comprobantes del origen de la FC en oct/nov (para ver numeracion y si hubo NC posteriores)
SELECT t.trx_number, TO_CHAR(t.trx_date,'DD/MM/YYYY') fecha, tt.type clase, t.bill_to_customer_id
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt
 WHERE t.org_id = 896
   AND t.batch_source_id IN (SELECT batch_source_id FROM ra_customer_trx_all
                              WHERE org_id = 896 AND trx_number = 'A-0012-00138531')
   AND t.trx_date >= TO_DATE('25/10/2026','DD/MM/YYYY')
   AND t.trx_number BETWEEN 'A-0012-00138520' AND 'A-0012-00138545'
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id
 ORDER BY t.trx_number;

PROMPT ===== FIN =====
SPOOL OFF
