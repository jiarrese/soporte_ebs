-- =====================================================================
-- Diagnostico FC A-0056-00137631 (VICENTIN S.A.I.C. / FC ADM)
-- Objetivo: validar Original vs Saldo tras borrar aplicaciones por update,
--           y ver que impide incompletarla.
-- Solo lectura. Correr con F5 en TOAD.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 200
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\VICENTIN\AR\Importe en comprobante\salidas\diag_trx_A-0056-00137631_v2.txt"

PROMPT >>> 1. Cabecera
SELECT t.customer_trx_id, t.org_id, t.trx_number, t.trx_date,
       tt.name tipo, tt.type clase, t.complete_flag,
       t.invoice_currency_code mon, t.exchange_rate,
       t.bill_to_customer_id, t.previous_customer_trx_id,
       t.last_update_date, t.last_updated_by
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt
 WHERE t.trx_number = 'A-0056-00137631'
   AND tt.cust_trx_type_id = t.cust_trx_type_id
   AND tt.org_id = t.org_id;

PROMPT >>> 2. Lineas por tipo (verdad de la factura)
SELECT l.line_type, COUNT(*) cant, SUM(l.extended_amount) importe
  FROM ra_customer_trx_lines_all l, ra_customer_trx_all t
 WHERE t.trx_number = 'A-0056-00137631'
   AND l.customer_trx_id = t.customer_trx_id
 GROUP BY ROLLUP(l.line_type);

PROMPT >>> 3. Cronograma de pago (Original vs Saldo)
SELECT ps.payment_schedule_id, ps.terms_sequence_number cuota, ps.status, ps.class,
       ps.amount_due_original ado, ps.amount_due_remaining adr,
       ps.amount_line_items_original lin_orig, ps.amount_line_items_remaining lin_rem,
       ps.tax_original tax_orig, ps.tax_remaining tax_rem,
       ps.freight_original, ps.freight_remaining,
       ps.receivables_charges_charged, ps.receivables_charges_remaining,
       ps.amount_applied, ps.amount_adjusted, ps.amount_credited,
       ps.discount_taken_earned, ps.discount_taken_unearned,
       ps.acctd_amount_due_remaining, ps.gl_date, ps.gl_date_closed, ps.actual_date_closed,
       ps.last_update_date, ps.last_updated_by
  FROM ar_payment_schedules_all ps, ra_customer_trx_all t
 WHERE t.trx_number = 'A-0056-00137631'
   AND ps.customer_trx_id = t.customer_trx_id;

PROMPT >>> 4. Distribuciones por clase (REC debe = total lineas)
SELECT d.account_class, d.latest_rec_flag, COUNT(*) cant,
       SUM(d.amount) importe, SUM(d.acctd_amount) acctd,
       MIN(d.gl_posted_date) min_posted, MAX(d.posting_control_id) max_posting_ctl
  FROM ra_cust_trx_line_gl_dist_all d, ra_customer_trx_all t
 WHERE t.trx_number = 'A-0056-00137631'
   AND d.customer_trx_id = t.customer_trx_id
 GROUP BY d.account_class, d.latest_rec_flag
 ORDER BY 1;

PROMPT >>> 5. Aplicaciones que quedan (contra la factura o desde ella)
SELECT ra.receivable_application_id, ra.application_type, ra.status, ra.display,
       ra.amount_applied, ra.line_applied, ra.tax_applied,
       ra.cash_receipt_id, ra.customer_trx_id, ra.applied_customer_trx_id,
       ra.gl_date, ra.posting_control_id, ra.creation_date, ra.last_update_date
  FROM ar_receivable_applications_all ra, ra_customer_trx_all t
 WHERE t.trx_number = 'A-0056-00137631'
   AND (ra.applied_customer_trx_id = t.customer_trx_id
        OR ra.customer_trx_id = t.customer_trx_id)
 ORDER BY ra.creation_date;

PROMPT >>> 6. Ajustes
SELECT a.adjustment_id, a.adjustment_number, a.status, a.type,
       a.amount, a.line_adjusted, a.tax_adjusted, a.gl_date, a.posting_control_id
  FROM ar_adjustments_all a, ra_customer_trx_all t
 WHERE t.trx_number = 'A-0056-00137631'
   AND a.customer_trx_id = t.customer_trx_id;

PROMPT >>> 7. NC / transacciones que referencian a esta factura
SELECT c.customer_trx_id, c.trx_number, c.trx_date, c.complete_flag
  FROM ra_customer_trx_all c, ra_customer_trx_all t
 WHERE t.trx_number = 'A-0056-00137631'
   AND c.previous_customer_trx_id = t.customer_trx_id;

PROMPT >>> 8. Cuadre: lineas vs cronograma vs REC
SELECT t.customer_trx_id,
       (SELECT SUM(extended_amount) FROM ra_customer_trx_lines_all l
         WHERE l.customer_trx_id = t.customer_trx_id) tot_lineas,
       (SELECT SUM(amount) FROM ra_cust_trx_line_gl_dist_all d
         WHERE d.customer_trx_id = t.customer_trx_id
           AND d.account_class = 'REC' AND d.latest_rec_flag = 'Y') tot_rec,
       (SELECT SUM(amount_due_original) FROM ar_payment_schedules_all p
         WHERE p.customer_trx_id = t.customer_trx_id) ps_ado,
       (SELECT SUM(amount_due_remaining) FROM ar_payment_schedules_all p
         WHERE p.customer_trx_id = t.customer_trx_id) ps_adr,
       (SELECT SUM(amount_due_original - amount_due_remaining) FROM ar_payment_schedules_all p
         WHERE p.customer_trx_id = t.customer_trx_id) dif_ado_adr
  FROM ra_customer_trx_all t
 WHERE t.trx_number = 'A-0056-00137631';

PROMPT >>> 9. Eventos XLA de la factura (si hay contabilizados, no incompletar)
SELECT e.event_id, e.event_type_code, e.event_status_code, e.process_status_code,
       e.event_date, h.ae_header_id, h.gl_transfer_status_code, h.accounting_entry_status_code
  FROM xla.xla_transaction_entities te, xla_events e, xla_ae_headers h, ra_customer_trx_all t
 WHERE t.trx_number = 'A-0056-00137631'
   AND te.application_id = 222
   AND te.entity_code = 'TRANSACTIONS'
   AND te.source_id_int_1 = t.customer_trx_id
   AND e.entity_id = te.entity_id
   AND e.application_id = 222
   AND h.event_id(+) = e.event_id
   AND h.application_id(+) = 222
 ORDER BY e.event_id;

PROMPT ===== FIN =====
SPOOL OFF
