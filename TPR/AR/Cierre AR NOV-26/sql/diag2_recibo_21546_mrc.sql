-- =====================================================================
-- TPR (org 896) - Cierre AR NOV-26
-- Diagnostico 2 recibo 21546 - cash_receipt_id 18401097 - event_id 133660402
-- Solo lectura. Ejecutar con F5 en TOAD (PAAA1I).
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 600
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\AR\Cierre AR NOV-26\salidas\diag2_recibo_21546_mrc.txt"

PROMPT >>> 1. Entidad (tabla base)
SELECT entity_id, ledger_id, entity_code, source_id_int_1, transaction_number, legal_entity_id
FROM   xla.xla_transaction_entities
WHERE  application_id = 222
AND    entity_code = 'RECEIPTS'
AND    source_id_int_1 = 18401097;

PROMPT >>> 2. Evento
SELECT event_id, entity_id, event_number, event_type_code, event_status_code,
       process_status_code, event_date, on_hold_flag
FROM   xla_events
WHERE  application_id = 222
AND    event_id = 133660402;

PROMPT >>> 3. Headers
SELECT ae_header_id, ledger_id, entity_id, event_id, event_type_code, accounting_date,
       accounting_entry_status_code, gl_transfer_status_code, balance_type_code,
       period_name, je_category_name, request_id
FROM   xla_ae_headers
WHERE  application_id = 222
AND    event_id = 133660402
ORDER  BY ledger_id, ae_header_id;

PROMPT >>> 4. Errores XLA
SELECT event_id, ae_header_id, ledger_id, ae_line_num, message_number, encoded_msg
FROM   xla_accounting_errors
WHERE  application_id = 222
AND    event_id = 133660402;

PROMPT >>> 5. Lineas (primario y MRC)
SELECT xel.ae_header_id, xel.ledger_id, xel.ae_line_num, xel.displayed_line_number,
       xel.accounting_class_code, xel.code_combination_id, xel.currency_code,
       xel.entered_dr, xel.entered_cr, xel.accounted_dr, xel.accounted_cr,
       xel.unrounded_entered_dr, xel.unrounded_entered_cr,
       xel.unrounded_accounted_dr, xel.unrounded_accounted_cr,
       xel.currency_conversion_rate, xel.currency_conversion_type,
       TO_CHAR(xel.currency_conversion_date,'DD/MM/YYYY') conv_date,
       xel.gl_sl_link_id, xel.gl_sl_link_table, xel.gl_transfer_mode_code,
       xel.party_type_code, xel.party_id, xel.party_site_id,
       xel.control_balance_flag, xel.analytical_balance_flag, xel.gain_or_loss_flag,
       xel.mpa_accrual_entry_flag, xel.business_class_code,
       TO_CHAR(xel.accounting_date,'DD/MM/YYYY') acc_date,
       xel.source_table, xel.source_id, xel.description
FROM   xla_ae_headers xeh
JOIN   xla_ae_lines xel ON xel.application_id = 222 AND xel.ae_header_id = xeh.ae_header_id
WHERE  xeh.application_id = 222
AND    xeh.event_id = 133660402
ORDER  BY xel.ledger_id, xel.ae_header_id, xel.ae_line_num;

PROMPT >>> 6. Balance por moneda por header
SELECT xeh.ae_header_id, xeh.ledger_id, xel.currency_code,
       SUM(NVL(xel.entered_dr,0)) ent_dr, SUM(NVL(xel.entered_cr,0)) ent_cr,
       SUM(NVL(xel.accounted_dr,0)) acc_dr, SUM(NVL(xel.accounted_cr,0)) acc_cr,
       SUM(NVL(xel.accounted_dr,0)) - SUM(NVL(xel.accounted_cr,0)) dif_acc
FROM   xla_ae_headers xeh
JOIN   xla_ae_lines xel ON xel.application_id = 222 AND xel.ae_header_id = xeh.ae_header_id
WHERE  xeh.application_id = 222
AND    xeh.event_id = 133660402
GROUP  BY xeh.ae_header_id, xeh.ledger_id, xel.currency_code
ORDER  BY xeh.ledger_id, xel.currency_code;

PROMPT >>> 7. Distribution links (primario y MRC)
SELECT xdl.ae_header_id, xdl.ae_line_num, xdl.source_distribution_type,
       xdl.source_distribution_id_num_1, xdl.accounting_line_code,
       xdl.unrounded_entered_dr, xdl.unrounded_entered_cr,
       xdl.unrounded_accounted_dr, xdl.unrounded_accounted_cr
FROM   xla_distribution_links xdl
WHERE  xdl.application_id = 222
AND    xdl.ae_header_id IN (SELECT xeh.ae_header_id
                            FROM   xla_ae_headers xeh
                            WHERE  xeh.application_id = 222
                            AND    xeh.event_id = 133660402)
ORDER  BY xdl.ae_header_id, xdl.ae_line_num;

PROMPT >>> 8. Max gl_sl_link_id y max ae_line_num del header MRC
SELECT xeh.ae_header_id, MAX(xel.ae_line_num) max_line, MAX(xel.gl_sl_link_id) max_link
FROM   xla_ae_headers xeh
JOIN   xla_ae_lines xel ON xel.application_id = 222 AND xel.ae_header_id = xeh.ae_header_id
WHERE  xeh.application_id = 222
AND    xeh.event_id = 133660402
GROUP  BY xeh.ae_header_id;

PROMPT >>> 9. Ledger MRC - opcion de saldo
SELECT ledger_id, name, currency_code, bal_seg_value_option_code
FROM   gl_ledgers
WHERE  ledger_id IN (7001, 8001);

PROMPT ===== FIN =====
SPOOL OFF
