-- =====================================================================
-- TPR UO (ORG_ID 896) - PASO 2b: validacion contable (bloques 7-11 de paso2, optimizados)
-- Los comprobantes NUEVOS se identifican por trx_number y por aplicaciones CM (indexado),
-- sin filtrar por previous_customer_trx_id.
-- Salida: D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\paso2b_validacion_contable.txt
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
SPOOL "D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\paso2b_validacion_contable.txt"

PROMPT >>> 0. Comprobantes nuevos a validar (FC 138531 + NC aplicadas a 138531 / A-9912-00138531)
WITH ids AS (
  SELECT /*+ MATERIALIZE */ customer_trx_id FROM ra_customer_trx_all
   WHERE org_id = 896 AND trx_number = 'A-0012-00138531'
  UNION
  SELECT ra.customer_trx_id FROM ra_customer_trx_all f, ar_receivable_applications_all ra
   WHERE f.org_id = 896 AND f.trx_number IN ('A-0012-00138531','A-9912-00138531')
     AND ra.applied_customer_trx_id = f.customer_trx_id AND ra.application_type = 'CM'
)
SELECT t.customer_trx_id, t.trx_number, TO_CHAR(t.trx_date,'DD/MM/YYYY') fecha, t.previous_customer_trx_id
  FROM ids, ra_customer_trx_all t WHERE t.customer_trx_id = ids.customer_trx_id ORDER BY t.trx_number;

PROMPT >>> 7. Distribuciones (fecha GL octubre, posteadas)
WITH ids AS (
  SELECT /*+ MATERIALIZE */ customer_trx_id FROM ra_customer_trx_all
   WHERE org_id = 896 AND trx_number = 'A-0012-00138531'
  UNION
  SELECT ra.customer_trx_id FROM ra_customer_trx_all f, ar_receivable_applications_all ra
   WHERE f.org_id = 896 AND f.trx_number IN ('A-0012-00138531','A-9912-00138531')
     AND ra.applied_customer_trx_id = f.customer_trx_id AND ra.application_type = 'CM'
)
SELECT t.trx_number, d.account_class, SUM(d.amount) amount, SUM(d.acctd_amount) acctd,
       MIN(TO_CHAR(d.gl_date,'DD/MM/YYYY')) gl_date, MIN(d.posting_control_id) min_pci,
       MIN(TO_CHAR(d.gl_posted_date,'DD/MM/YYYY')) gl_posted
  FROM ids, ra_customer_trx_all t, ra_cust_trx_line_gl_dist_all d
 WHERE t.customer_trx_id = ids.customer_trx_id
   AND d.customer_trx_id = t.customer_trx_id AND d.account_set_flag = 'N'
 GROUP BY t.trx_number, d.account_class
 ORDER BY t.trx_number, d.account_class;

PROMPT >>> 8. SLA: eventos y asientos (esperado P / F / Y, OCT-26, ledgers 7001 y 8001)
WITH ids AS (
  SELECT /*+ MATERIALIZE */ customer_trx_id FROM ra_customer_trx_all
   WHERE org_id = 896 AND trx_number = 'A-0012-00138531'
  UNION
  SELECT ra.customer_trx_id FROM ra_customer_trx_all f, ar_receivable_applications_all ra
   WHERE f.org_id = 896 AND f.trx_number IN ('A-0012-00138531','A-9912-00138531')
     AND ra.applied_customer_trx_id = f.customer_trx_id AND ra.application_type = 'CM'
)
SELECT t.trx_number, e.event_id, e.event_type_code, e.event_status_code, e.process_status_code,
       h.ledger_id, h.period_name, TO_CHAR(h.accounting_date,'DD/MM/YYYY') acc_date,
       h.accounting_entry_status_code acc_st, h.gl_transfer_status_code gl_tr
  FROM ids, ra_customer_trx_all t, xla.xla_transaction_entities te, xla_events e, xla_ae_headers h
 WHERE t.customer_trx_id = ids.customer_trx_id
   AND te.application_id = 222 AND te.ledger_id = 7001 AND te.entity_code = 'TRANSACTIONS'
   AND te.source_id_int_1 = t.customer_trx_id
   AND e.application_id = 222 AND e.entity_id = te.entity_id
   AND h.application_id (+) = 222 AND h.event_id (+) = e.event_id
 ORDER BY t.trx_number, e.event_id, h.ledger_id;

PROMPT >>> 9. Errores de contabilizacion SLA (sin filas = OK)
WITH ids AS (
  SELECT /*+ MATERIALIZE */ customer_trx_id FROM ra_customer_trx_all
   WHERE org_id = 896 AND trx_number = 'A-0012-00138531'
  UNION
  SELECT ra.customer_trx_id FROM ra_customer_trx_all f, ar_receivable_applications_all ra
   WHERE f.org_id = 896 AND f.trx_number IN ('A-0012-00138531','A-9912-00138531')
     AND ra.applied_customer_trx_id = f.customer_trx_id AND ra.application_type = 'CM'
)
SELECT t.trx_number, er.event_id, er.message_number, SUBSTR(er.encoded_msg,1,200) msg
  FROM ids, ra_customer_trx_all t, xla.xla_transaction_entities te, xla_accounting_errors er
 WHERE t.customer_trx_id = ids.customer_trx_id
   AND te.application_id = 222 AND te.ledger_id = 7001 AND te.entity_code = 'TRANSACTIONS'
   AND te.source_id_int_1 = t.customer_trx_id
   AND er.application_id = 222 AND er.entity_id = te.entity_id;

PROMPT >>> 10. Asientos en GL (estado del asiento y lote)
WITH ids AS (
  SELECT /*+ MATERIALIZE */ customer_trx_id FROM ra_customer_trx_all
   WHERE org_id = 896 AND trx_number = 'A-0012-00138531'
  UNION
  SELECT ra.customer_trx_id FROM ra_customer_trx_all f, ar_receivable_applications_all ra
   WHERE f.org_id = 896 AND f.trx_number IN ('A-0012-00138531','A-9912-00138531')
     AND ra.applied_customer_trx_id = f.customer_trx_id AND ra.application_type = 'CM'
)
SELECT DISTINCT t.trx_number, jh.ledger_id, jh.period_name, jb.name lote, jh.name asiento,
       jh.status je_status, jb.status batch_status
  FROM ids, ra_customer_trx_all t, xla.xla_transaction_entities te, xla_ae_headers h, xla_ae_lines al,
       gl_import_references gir, gl_je_headers jh, gl_je_batches jb
 WHERE t.customer_trx_id = ids.customer_trx_id
   AND te.application_id = 222 AND te.ledger_id = 7001 AND te.entity_code = 'TRANSACTIONS'
   AND te.source_id_int_1 = t.customer_trx_id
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
