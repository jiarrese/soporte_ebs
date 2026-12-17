-- =====================================================================
-- TPR (org 896) - Cierre AR NOV-26
-- Diagnostico recibo 21546 (RET IIBB STFE) - error 95277 MRC USD (8001)
-- Solo lectura. Ejecutar con F5 en TOAD (PAAA1I).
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
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\AR\Cierre AR NOV-26\salidas\diag_recibo_21546_mrc.txt"

PROMPT >>> 1. Recibo
SELECT acr.cash_receipt_id, acr.receipt_number, acr.currency_code, acr.amount,
       acr.exchange_rate, acr.exchange_rate_type, acr.exchange_date,
       acr.receipt_date, acr.status, acr.pay_from_customer, acr.receipt_method_id
FROM   ar_cash_receipts_all acr
WHERE  acr.receipt_number = '21546'
AND    acr.org_id = 896
AND    acr.receipt_date BETWEEN TO_DATE('01/11/2026','DD/MM/YYYY') AND TO_DATE('30/11/2026','DD/MM/YYYY');

PROMPT >>> 2. Entidad / eventos XLA
SELECT xte.entity_id, xte.ledger_id, xe.event_id, xe.event_number, xe.event_type_code,
       xe.event_status_code, xe.process_status_code, xe.event_date
FROM   ar_cash_receipts_all acr
JOIN   xla_transaction_entities xte ON xte.application_id = 222
                                   AND xte.entity_code = 'RECEIPTS'
                                   AND xte.source_id_int_1 = acr.cash_receipt_id
                                   AND xte.ledger_id = 7001
JOIN   xla_events xe ON xe.application_id = 222 AND xe.entity_id = xte.entity_id
WHERE  acr.receipt_number = '21546' AND acr.org_id = 896
AND    acr.receipt_date BETWEEN TO_DATE('01/11/2026','DD/MM/YYYY') AND TO_DATE('30/11/2026','DD/MM/YYYY')
ORDER  BY xe.event_number;

PROMPT >>> 3. Headers
SELECT xeh.ae_header_id, xeh.ledger_id, xeh.event_id, xeh.accounting_date,
       xeh.accounting_entry_status_code, xeh.gl_transfer_status_code,
       xeh.balance_type_code, xeh.period_name
FROM   ar_cash_receipts_all acr
JOIN   xla_transaction_entities xte ON xte.application_id = 222 AND xte.entity_code = 'RECEIPTS'
                                   AND xte.source_id_int_1 = acr.cash_receipt_id AND xte.ledger_id = 7001
JOIN   xla_ae_headers xeh ON xeh.application_id = 222 AND xeh.entity_id = xte.entity_id
WHERE  acr.receipt_number = '21546' AND acr.org_id = 896
AND    acr.receipt_date BETWEEN TO_DATE('01/11/2026','DD/MM/YYYY') AND TO_DATE('30/11/2026','DD/MM/YYYY')
ORDER  BY xeh.ledger_id, xeh.ae_header_id;

PROMPT >>> 4. Errores XLA
SELECT xae.event_id, xae.ae_header_id, xae.ledger_id, xae.message_number, xae.encoded_msg
FROM   ar_cash_receipts_all acr
JOIN   xla_transaction_entities xte ON xte.application_id = 222 AND xte.entity_code = 'RECEIPTS'
                                   AND xte.source_id_int_1 = acr.cash_receipt_id AND xte.ledger_id = 7001
JOIN   xla_accounting_errors xae ON xae.application_id = 222 AND xae.entity_id = xte.entity_id
WHERE  acr.receipt_number = '21546' AND acr.org_id = 896
AND    acr.receipt_date BETWEEN TO_DATE('01/11/2026','DD/MM/YYYY') AND TO_DATE('30/11/2026','DD/MM/YYYY');

PROMPT >>> 5. Lineas de todos los headers (primario y MRC)
SELECT xel.ae_header_id, xeh.ledger_id, xel.ae_line_num, xel.accounting_class_code,
       xel.code_combination_id, xel.currency_code,
       xel.entered_dr, xel.entered_cr, xel.accounted_dr, xel.accounted_cr,
       xel.unrounded_entered_dr, xel.unrounded_entered_cr,
       xel.unrounded_accounted_dr, xel.unrounded_accounted_cr,
       xel.currency_conversion_rate, xel.currency_conversion_type, xel.currency_conversion_date,
       xel.gl_sl_link_id, xel.gl_sl_link_table, xel.gl_transfer_mode_code,
       xel.party_type_code, xel.party_id, xel.party_site_id,
       xel.control_balance_flag, xel.analytical_balance_flag, xel.mpa_accrual_entry_flag,
       xel.displayed_line_number
FROM   ar_cash_receipts_all acr
JOIN   xla_transaction_entities xte ON xte.application_id = 222 AND xte.entity_code = 'RECEIPTS'
                                   AND xte.source_id_int_1 = acr.cash_receipt_id AND xte.ledger_id = 7001
JOIN   xla_ae_headers xeh ON xeh.application_id = 222 AND xeh.entity_id = xte.entity_id
JOIN   xla_ae_lines xel ON xel.application_id = 222 AND xel.ae_header_id = xeh.ae_header_id
WHERE  acr.receipt_number = '21546' AND acr.org_id = 896
AND    acr.receipt_date BETWEEN TO_DATE('01/11/2026','DD/MM/YYYY') AND TO_DATE('30/11/2026','DD/MM/YYYY')
ORDER  BY xeh.ledger_id, xel.ae_header_id, xel.ae_line_num;

PROMPT >>> 6. Balance por moneda por header
SELECT xeh.ae_header_id, xeh.ledger_id, xel.currency_code,
       SUM(NVL(xel.entered_dr,0)) ent_dr, SUM(NVL(xel.entered_cr,0)) ent_cr,
       SUM(NVL(xel.accounted_dr,0)) acc_dr, SUM(NVL(xel.accounted_cr,0)) acc_cr,
       SUM(NVL(xel.accounted_dr,0)) - SUM(NVL(xel.accounted_cr,0)) dif_acc
FROM   ar_cash_receipts_all acr
JOIN   xla_transaction_entities xte ON xte.application_id = 222 AND xte.entity_code = 'RECEIPTS'
                                   AND xte.source_id_int_1 = acr.cash_receipt_id AND xte.ledger_id = 7001
JOIN   xla_ae_headers xeh ON xeh.application_id = 222 AND xeh.entity_id = xte.entity_id
JOIN   xla_ae_lines xel ON xel.application_id = 222 AND xel.ae_header_id = xeh.ae_header_id
WHERE  acr.receipt_number = '21546' AND acr.org_id = 896
AND    acr.receipt_date BETWEEN TO_DATE('01/11/2026','DD/MM/YYYY') AND TO_DATE('30/11/2026','DD/MM/YYYY')
GROUP  BY xeh.ae_header_id, xeh.ledger_id, xel.currency_code
ORDER  BY xeh.ledger_id, xel.currency_code;

PROMPT >>> 7. Aplicaciones del recibo
SELECT ara.receivable_application_id, ara.status, ara.application_type, ara.amount_applied,
       ara.amount_applied_from, ara.acctd_amount_applied_from, ara.acctd_amount_applied_to,
       ara.trans_to_receipt_rate, ara.applied_customer_trx_id, ara.gl_date,
       ara.posting_control_id, ara.gl_posted_date, ara.event_id
FROM   ar_cash_receipts_all acr
JOIN   ar_receivable_applications_all ara ON ara.cash_receipt_id = acr.cash_receipt_id
WHERE  acr.receipt_number = '21546' AND acr.org_id = 896
AND    acr.receipt_date BETWEEN TO_DATE('01/11/2026','DD/MM/YYYY') AND TO_DATE('30/11/2026','DD/MM/YYYY')
ORDER  BY ara.receivable_application_id;

PROMPT >>> 8. Historia del recibo (flags de posteo)
SELECT acrh.cash_receipt_history_id, acrh.status, acrh.amount, acrh.acctd_amount,
       acrh.gl_date, acrh.posting_control_id, acrh.gl_posted_date, acrh.event_id
FROM   ar_cash_receipts_all acr
JOIN   ar_cash_receipt_history_all acrh ON acrh.cash_receipt_id = acr.cash_receipt_id
WHERE  acr.receipt_number = '21546' AND acr.org_id = 896
AND    acr.receipt_date BETWEEN TO_DATE('01/11/2026','DD/MM/YYYY') AND TO_DATE('30/11/2026','DD/MM/YYYY')
ORDER  BY acrh.cash_receipt_history_id;

PROMPT >>> 9. Columnas de XLA_AE_LINES (para armar el INSERT)
SELECT column_id, column_name, data_type, nullable
FROM   all_tab_columns
WHERE  owner = 'XLA' AND table_name = 'XLA_AE_LINES'
ORDER  BY column_id;

PROMPT ===== FIN =====
SPOOL OFF
