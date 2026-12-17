-- =====================================================================
-- TPR UO (ORG_ID 896) - PASO 2: validacion final (solo SELECTs)
-- Valida: nueva A-0012-00138531 (Calzados Blanco) = A-0012-00138530,
-- NC no fiscal sobre A-9912-00138531 (Carlos Boero), contabilizacion y GL OCT-26.
-- Salida: D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\paso2_validacion_final.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\paso2_validacion_final.txt"

PROMPT >>> 1. Comprobantes involucrados (FCs + NC que las acreditan)
WITH base AS (
  SELECT customer_trx_id FROM ra_customer_trx_all
   WHERE org_id = 896 AND trx_number IN ('A-0012-00138530','A-0012-00138531','A-9912-00138531')
), trx AS (
  SELECT customer_trx_id FROM base
  UNION
  SELECT t.customer_trx_id FROM ra_customer_trx_all t WHERE t.previous_customer_trx_id IN (SELECT customer_trx_id FROM base)
  UNION
  SELECT ra.customer_trx_id FROM ar_receivable_applications_all ra
   WHERE ra.application_type = 'CM' AND ra.applied_customer_trx_id IN (SELECT customer_trx_id FROM base)
)
SELECT t.customer_trx_id, t.trx_number, TO_CHAR(t.trx_date,'DD/MM/YYYY') fecha, bs.name origen, tt.name tipo, tt.type clase,
       p.party_name cliente, t.invoice_currency_code mon, t.exchange_rate tc, t.complete_flag,
       t.previous_customer_trx_id prev_trx_id, t.ct_reference, t.interface_header_attribute1 int_att1,
       TO_CHAR(t.creation_date,'DD/MM/YYYY HH24:MI') creado, t.created_by
  FROM ra_customer_trx_all t, trx, ra_batch_sources_all bs, ra_cust_trx_types_all tt, hz_cust_accounts ca, hz_parties p
 WHERE t.customer_trx_id = trx.customer_trx_id
   AND bs.batch_source_id = t.batch_source_id AND bs.org_id = t.org_id
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id
   AND ca.cust_account_id = t.bill_to_customer_id AND p.party_id = ca.party_id
 ORDER BY t.trx_number;

PROMPT >>> 2. Unicidad: A-0012-00138531 debe existir 1 sola vez y la referencia 35000001320438 no duplicada
SELECT 'A-0012-00138531 en org 896: '||COUNT(*) chk FROM ra_customer_trx_all WHERE org_id = 896 AND trx_number = 'A-0012-00138531';
SELECT customer_trx_id, trx_number, ct_reference, interface_header_attribute1
  FROM ra_customer_trx_all
 WHERE org_id = 896 AND (ct_reference IN ('35000001320437','35000001320438')
                         OR interface_header_attribute1 IN ('35000001320437','35000001320438'))
 ORDER BY trx_number;

PROMPT >>> 3. Totales por tipo de linea (138531 nueva debe ser igual a 138530: 1704 + 357.84 = 2061.84)
SELECT t.trx_number, l.line_type, COUNT(*) cant, SUM(l.extended_amount) importe
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all l
 WHERE t.org_id = 896 AND t.trx_number IN ('A-0012-00138530','A-0012-00138531')
   AND l.customer_trx_id = t.customer_trx_id
 GROUP BY t.trx_number, l.line_type
 ORDER BY l.line_type, t.trx_number;

PROMPT >>> 4. Lineas: diferencias entre 138530 y 138531 (sin filas = identicas)
SELECT NVL(a.descr,b.descr) descripcion, a.qty qty_530, b.qty qty_531, a.imp imp_530, b.imp imp_531
  FROM (SELECT l.description descr, SUM(l.quantity_invoiced) qty, SUM(l.extended_amount) imp
          FROM ra_customer_trx_all t, ra_customer_trx_lines_all l
         WHERE t.org_id = 896 AND t.trx_number = 'A-0012-00138530' AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'LINE'
         GROUP BY l.description) a
  FULL OUTER JOIN
       (SELECT l.description descr, SUM(l.quantity_invoiced) qty, SUM(l.extended_amount) imp
          FROM ra_customer_trx_all t, ra_customer_trx_lines_all l
         WHERE t.org_id = 896 AND t.trx_number = 'A-0012-00138531' AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'LINE'
         GROUP BY l.description) b
    ON a.descr = b.descr
 WHERE NVL(a.qty,-1) <> NVL(b.qty,-1) OR NVL(a.imp,-1) <> NVL(b.imp,-1);

PROMPT >>> 5. Payment schedules (A-9912-00138531 debe quedar CL con saldo 0)
SELECT t.trx_number, ps.class, ps.status, ps.amount_due_original, ps.amount_due_remaining, ps.amount_credited,
       ps.acctd_amount_due_remaining, TO_CHAR(ps.gl_date,'DD/MM/YYYY') gl_date, TO_CHAR(ps.gl_date_closed,'DD/MM/YYYY') gl_date_closed
  FROM ra_customer_trx_all t, ar_payment_schedules_all ps
 WHERE t.org_id = 896
   AND (t.trx_number IN ('A-0012-00138530','A-0012-00138531','A-9912-00138531')
        OR t.previous_customer_trx_id IN (SELECT customer_trx_id FROM ra_customer_trx_all
                                           WHERE org_id = 896 AND trx_number IN ('A-0012-00138531','A-9912-00138531')))
   AND ps.customer_trx_id = t.customer_trx_id
 ORDER BY t.trx_number;

PROMPT >>> 6. Aplicaciones sobre A-9912-00138531 y A-0012-00138531
SELECT tf.trx_number fc, tn.trx_number nc, ra.application_type, ra.status, ra.amount_applied, ra.acctd_amount_applied_to,
       TO_CHAR(ra.gl_date,'DD/MM/YYYY') gl_date, TO_CHAR(ra.apply_date,'DD/MM/YYYY') apply_date, ra.posting_control_id
  FROM ar_receivable_applications_all ra, ra_customer_trx_all tf, ra_customer_trx_all tn
 WHERE tf.org_id = 896 AND tf.trx_number IN ('A-0012-00138531','A-9912-00138531')
   AND ra.applied_customer_trx_id = tf.customer_trx_id
   AND tn.customer_trx_id (+) = ra.customer_trx_id
 ORDER BY tf.trx_number;

PROMPT >>> 7. Distribuciones de comprobantes NUEVOS (fecha GL octubre, posteadas)
SELECT t.trx_number, d.account_class, SUM(d.amount) amount, SUM(d.acctd_amount) acctd,
       MIN(TO_CHAR(d.gl_date,'DD/MM/YYYY')) gl_date, MIN(d.posting_control_id) min_pci,
       MIN(TO_CHAR(d.gl_posted_date,'DD/MM/YYYY')) gl_posted
  FROM ra_customer_trx_all t, ra_cust_trx_line_gl_dist_all d
 WHERE t.org_id = 896
   AND (t.trx_number = 'A-0012-00138531'
        OR t.previous_customer_trx_id IN (SELECT customer_trx_id FROM ra_customer_trx_all
                                           WHERE org_id = 896 AND trx_number IN ('A-0012-00138531','A-9912-00138531')))
   AND d.customer_trx_id = t.customer_trx_id AND d.account_set_flag = 'N'
 GROUP BY t.trx_number, d.account_class
 ORDER BY t.trx_number, d.account_class;

PROMPT >>> 8. SLA: eventos y asientos de comprobantes NUEVOS (esperado: P / F / Y, periodo OCT-26, ledgers 7001 y 8001)
SELECT t.trx_number, e.event_id, e.event_type_code, e.event_status_code, e.process_status_code,
       h.ledger_id, h.period_name, TO_CHAR(h.accounting_date,'DD/MM/YYYY') acc_date,
       h.accounting_entry_status_code acc_st, h.gl_transfer_status_code gl_tr
  FROM ra_customer_trx_all t, xla.xla_transaction_entities te, xla_events e, xla_ae_headers h
 WHERE t.org_id = 896
   AND (t.trx_number = 'A-0012-00138531'
        OR t.previous_customer_trx_id IN (SELECT customer_trx_id FROM ra_customer_trx_all
                                           WHERE org_id = 896 AND trx_number IN ('A-0012-00138531','A-9912-00138531')))
   AND te.application_id = 222 AND te.entity_code = 'TRANSACTIONS' AND te.source_id_int_1 = t.customer_trx_id
   AND e.application_id = 222 AND e.entity_id = te.entity_id
   AND h.application_id (+) = 222 AND h.event_id (+) = e.event_id
 ORDER BY t.trx_number, e.event_id, h.ledger_id;

PROMPT >>> 9. Errores de contabilizacion SLA (sin filas = OK)
SELECT t.trx_number, er.event_id, er.message_number, SUBSTR(er.encoded_msg,1,200) msg
  FROM ra_customer_trx_all t, xla.xla_transaction_entities te, xla_accounting_errors er
 WHERE t.org_id = 896
   AND (t.trx_number = 'A-0012-00138531'
        OR t.previous_customer_trx_id IN (SELECT customer_trx_id FROM ra_customer_trx_all
                                           WHERE org_id = 896 AND trx_number IN ('A-0012-00138531','A-9912-00138531')))
   AND te.application_id = 222 AND te.entity_code = 'TRANSACTIONS' AND te.source_id_int_1 = t.customer_trx_id
   AND er.application_id = 222 AND er.entity_id = te.entity_id;

PROMPT >>> 10. Asientos en GL (estado del lote/asiento)
SELECT DISTINCT t.trx_number, jh.ledger_id, jh.period_name, jb.name lote, jh.name asiento, jh.status je_status, jb.status batch_status
  FROM ra_customer_trx_all t, xla.xla_transaction_entities te, xla_ae_headers h, xla_ae_lines al,
       gl_import_references gir, gl_je_headers jh, gl_je_batches jb
 WHERE t.org_id = 896
   AND (t.trx_number = 'A-0012-00138531'
        OR t.previous_customer_trx_id IN (SELECT customer_trx_id FROM ra_customer_trx_all
                                           WHERE org_id = 896 AND trx_number IN ('A-0012-00138531','A-9912-00138531')))
   AND te.application_id = 222 AND te.entity_code = 'TRANSACTIONS' AND te.source_id_int_1 = t.customer_trx_id
   AND h.application_id = 222 AND h.entity_id = te.entity_id
   AND al.application_id = 222 AND al.ae_header_id = h.ae_header_id
   AND gir.gl_sl_link_id = al.gl_sl_link_id AND gir.gl_sl_link_table = al.gl_sl_link_table
   AND jh.je_header_id = gir.je_header_id
   AND jb.je_batch_id = jh.je_batch_id
 ORDER BY t.trx_number, jh.ledger_id;

PROMPT >>> 11. Estado de periodos OCT-26 / NOV-26 (AR OCT-26 deberia volver a C)
SELECT DECODE(ps.application_id,222,'AR',101,'GL') modulo, ps.ledger_id, ps.period_name, ps.closing_status
  FROM gl_period_statuses ps
 WHERE ps.ledger_id IN (7001,8001) AND ps.application_id IN (222,101)
   AND ps.period_name IN ('OCT-26','NOV-26')
 ORDER BY ps.application_id, ps.ledger_id, ps.period_name;

PROMPT ===== FIN =====
SPOOL OFF
