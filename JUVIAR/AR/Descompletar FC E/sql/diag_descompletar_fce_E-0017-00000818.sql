-- =====================================================================
-- JUVIAR (org_id 164) - Diagnóstico: por qué no se puede descompletar
-- FC E-0017-00000818 (Origen FC E-0017 MAN, Tipo FC EXPO RUT, USD 33.882,98)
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
SET PAGESIZE 5000
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\JUVIAR\AR\Descompletar FC E\salidas\diag_descompletar_fce_E-0017-00000818.txt"

PROMPT >>> 1. Cabecera de la transaccion
SELECT t.customer_trx_id, t.trx_number, t.org_id, t.trx_date, t.complete_flag,
       t.status_trx, t.cust_trx_type_id, t.batch_source_id, t.set_of_books_id,
       t.invoice_currency_code, t.previous_customer_trx_id, t.initial_customer_trx_id,
       t.printing_option, t.printing_pending, t.printing_count,
       t.printing_original_date, t.printing_last_printed,
       t.interface_header_context, t.created_by, t.creation_date,
       t.last_updated_by, t.last_update_date
  FROM ra_customer_trx_all t
 WHERE t.trx_number = 'E-0017-00000818' AND t.org_id = 164;

PROMPT >>> 2. Atributos / Global attributes (localizacion, CAE, etc.)
SELECT t.customer_trx_id, t.attribute_category,
       t.attribute1, t.attribute2, t.attribute3, t.attribute4, t.attribute5,
       t.attribute6, t.attribute7, t.attribute8, t.attribute9, t.attribute10,
       t.attribute11, t.attribute12, t.attribute13, t.attribute14, t.attribute15,
       t.global_attribute_category,
       t.global_attribute1, t.global_attribute2, t.global_attribute3, t.global_attribute4,
       t.global_attribute5, t.global_attribute6, t.global_attribute7, t.global_attribute8,
       t.global_attribute9, t.global_attribute10, t.global_attribute11, t.global_attribute12,
       t.global_attribute13, t.global_attribute14, t.global_attribute15, t.global_attribute16,
       t.global_attribute17, t.global_attribute18, t.global_attribute19, t.global_attribute20
  FROM ra_customer_trx_all t
 WHERE t.trx_number = 'E-0017-00000818' AND t.org_id = 164;

PROMPT >>> 3. Tipo de transaccion y origen
SELECT tt.cust_trx_type_id, tt.name, tt.type, tt.post_to_gl, tt.accounting_affect_flag,
       tt.allow_overapplication_flag, tt.creation_sign, tt.global_attribute_category,
       tt.global_attribute1, tt.global_attribute2, tt.global_attribute3, tt.global_attribute4
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt
 WHERE t.trx_number = 'E-0017-00000818' AND t.org_id = 164
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id;

SELECT bs.batch_source_id, bs.name, bs.batch_source_type, bs.auto_trx_numbering_flag,
       bs.global_attribute_category, bs.global_attribute1, bs.global_attribute2,
       bs.global_attribute3, bs.global_attribute4, bs.global_attribute5, bs.global_attribute6
  FROM ra_customer_trx_all t, ra_batch_sources_all bs
 WHERE t.trx_number = 'E-0017-00000818' AND t.org_id = 164
   AND bs.batch_source_id = t.batch_source_id AND bs.org_id = t.org_id;

PROMPT >>> 4. Cuotas (payment schedules) - actividad
SELECT ps.payment_schedule_id, ps.terms_sequence_number, ps.due_date, ps.status,
       ps.amount_due_original, ps.amount_due_remaining, ps.amount_applied,
       ps.amount_credited, ps.amount_adjusted, ps.amount_in_dispute,
       ps.selected_for_receipt_batch_id, ps.reserved_type, ps.reserved_value
  FROM ra_customer_trx_all t, ar_payment_schedules_all ps
 WHERE t.trx_number = 'E-0017-00000818' AND t.org_id = 164
   AND ps.customer_trx_id = t.customer_trx_id
 ORDER BY ps.terms_sequence_number;

PROMPT >>> 5. Aplicaciones (recibos / NC aplicados a la factura)
SELECT ra.receivable_application_id, ra.application_type, ra.status, ra.display,
       ra.amount_applied, ra.apply_date, ra.gl_date, ra.cash_receipt_id,
       ra.customer_trx_id, ra.applied_customer_trx_id, ra.posting_control_id, ra.gl_posted_date
  FROM ra_customer_trx_all t, ar_receivable_applications_all ra
 WHERE t.trx_number = 'E-0017-00000818' AND t.org_id = 164
   AND (ra.applied_customer_trx_id = t.customer_trx_id OR ra.customer_trx_id = t.customer_trx_id);

PROMPT >>> 6. Ajustes
SELECT a.adjustment_id, a.adjustment_number, a.status, a.type, a.amount, a.gl_date,
       a.posting_control_id, a.gl_posted_date
  FROM ra_customer_trx_all t, ar_adjustments_all a
 WHERE t.trx_number = 'E-0017-00000818' AND t.org_id = 164
   AND a.customer_trx_id = t.customer_trx_id;

PROMPT >>> 7. NC / documentos que referencian a la factura
SELECT c.customer_trx_id, c.trx_number, c.trx_date, c.complete_flag, c.cust_trx_type_id
  FROM ra_customer_trx_all t, ra_customer_trx_all c
 WHERE t.trx_number = 'E-0017-00000818' AND t.org_id = 164
   AND c.previous_customer_trx_id = t.customer_trx_id;

PROMPT >>> 8. Distribuciones - contabilizacion (posting_control_id <> -3 = transferido a GL)
SELECT d.account_class, d.gl_date, d.amount, d.acctd_amount,
       d.posting_control_id, d.gl_posted_date, d.account_set_flag, d.event_id
  FROM ra_customer_trx_all t, ra_cust_trx_line_gl_dist_all d
 WHERE t.trx_number = 'E-0017-00000818' AND t.org_id = 164
   AND d.customer_trx_id = t.customer_trx_id
 ORDER BY d.account_class;

PROMPT >>> 9. Eventos y asientos XLA
SELECT e.event_id, e.event_type_code, e.event_date, e.event_status_code, e.process_status_code,
       h.ae_header_id, h.ledger_id, h.accounting_entry_status_code, h.gl_transfer_status_code,
       h.gl_transfer_date
  FROM ra_customer_trx_all t, xla.xla_transaction_entities te, xla_events e, xla_ae_headers h
 WHERE t.trx_number = 'E-0017-00000818' AND t.org_id = 164
   AND te.application_id = 222 AND te.entity_code = 'TRANSACTIONS'
   AND te.source_id_int_1 = t.customer_trx_id
   AND e.application_id = 222 AND e.entity_id = te.entity_id
   AND h.application_id (+) = 222 AND h.event_id (+) = e.event_id;

PROMPT >>> 10. Estado del periodo AR de la fecha contable
SELECT ps.ledger_id, ps.period_name, ps.closing_status, ps.start_date, ps.end_date
  FROM ra_customer_trx_all t, ra_cust_trx_line_gl_dist_all d, gl_period_statuses ps
 WHERE t.trx_number = 'E-0017-00000818' AND t.org_id = 164
   AND d.customer_trx_id = t.customer_trx_id AND d.account_class = 'REC' AND d.latest_rec_flag = 'Y'
   AND ps.application_id = 222 AND ps.set_of_books_id = t.set_of_books_id
   AND d.gl_date BETWEEN ps.start_date AND ps.end_date
   AND NVL(ps.adjustment_period_flag,'N') = 'N';

PROMPT >>> 11. Opciones de sistema AR org 164 (cambio de transacciones impresas)
SELECT sp.org_id, sp.change_printed_invoice_flag, sp.accounting_method
  FROM ar_system_parameters_all sp
 WHERE sp.org_id = 164;

PROMPT >>> 12. Personalizaciones de formulario sobre Transacciones (ARXTWMAI)
SELECT r.id rule_id, r.form_name, r.function_name, r.description, r.trigger_event,
       r.trigger_object, r.enabled, SUBSTR(r.condition,1,300) condition
  FROM fnd_form_custom_rules r
 WHERE r.form_name = 'ARXTWMAI'
 ORDER BY r.sequence;

SELECT a.rule_id, a.sequence, a.action_type, a.target_object, a.property_name,
       SUBSTR(a.property_value,1,200) property_value, a.enabled, a.summary
  FROM fnd_form_custom_rules r, fnd_form_custom_actions a
 WHERE r.form_name = 'ARXTWMAI' AND a.rule_id = r.id
 ORDER BY a.rule_id, a.sequence;

PROMPT >>> 13. Tablas custom / localizacion con CUSTOMER_TRX_ID que tengan registros de esta factura (CAE / FE)
DECLARE
  v_id  NUMBER;
  v_cnt NUMBER;
BEGIN
  SELECT customer_trx_id INTO v_id FROM ra_customer_trx_all
   WHERE trx_number = 'E-0017-00000818' AND org_id = 164 AND ROWNUM = 1;
  FOR c IN (SELECT tc.owner, tc.table_name
              FROM all_tab_columns tc, all_tables tb
             WHERE tc.column_name = 'CUSTOMER_TRX_ID'
               AND tb.owner = tc.owner AND tb.table_name = tc.table_name
               AND (tc.owner IN ('BOLINF','XBOL','JL') OR tc.table_name LIKE 'XX%' OR tc.table_name LIKE 'JL%')
               AND tb.temporary = 'N')
  LOOP
    BEGIN
      EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM '||c.owner||'.'||c.table_name||' WHERE customer_trx_id = :1'
        INTO v_cnt USING v_id;
      IF v_cnt > 0 THEN
        DBMS_OUTPUT.PUT_LINE(c.owner||'.'||c.table_name||' -> '||v_cnt||' fila(s)');
      END IF;
    EXCEPTION WHEN OTHERS THEN NULL;
    END;
  END LOOP;
END;
/

PROMPT >>> 14. Triggers custom sobre RA_CUSTOMER_TRX_ALL
SELECT owner, trigger_name, trigger_type, triggering_event, status
  FROM all_triggers
 WHERE table_name = 'RA_CUSTOMER_TRX_ALL'
   AND (trigger_name LIKE 'XX%' OR owner IN ('BOLINF','XBOL'));

PROMPT ===== FIN =====
SPOOL OFF
