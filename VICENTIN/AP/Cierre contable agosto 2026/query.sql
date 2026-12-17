
-- Headers y eventos del pago
SELECT xah.ae_header_id,
       xah.ledger_id,
       xah.accounting_entry_status_code,
       xah.gl_transfer_status_code,
       xe.event_id,
       xe.event_status_code,
       xe.process_status_code,
       xe.event_type_code
FROM   xla_ae_headers xah
JOIN   xla_events xe ON xe.event_id = xah.event_id
JOIN   xla_accounting_errors xae ON xae.ae_header_id = xah.ae_header_id
WHERE  xae.message_number = 95277
AND    xah.accounting_entry_status_code IN ('I','R')
AND    xah.ledger_id IN (
         SELECT ledger_id FROM gl_ledgers 
         WHERE name LIKE '%Vicentin%'
       )
ORDER BY xe.event_id, xah.ae_header_id;


SELECT ledger_id, name, currency_code, bal_seg_value_option_code
FROM   gl_ledgers
WHERE  name LIKE '%Vicentin%';

-- Todos los headers del evento
SELECT xah.ae_header_id,
       xah.ledger_id,
       xah.accounting_entry_status_code,
       xah.gl_transfer_status_code
FROM   xla_ae_headers xah
WHERE  xah.event_id = 228667045
ORDER BY xah.ledger_id;

-- Líneas del header MRC
SELECT xal.ae_line_num,
       xal.accounting_class_code,
       xal.accounted_dr,
       xal.accounted_cr,
       xal.entered_dr,
       xal.entered_cr,
       xal.unrounded_accounted_dr,
       xal.unrounded_accounted_cr,
       xal.currency_code,
       xal.code_combination_id
FROM   xla_ae_lines xal
WHERE  xal.ae_header_id = 285995264
ORDER BY xal.ae_line_num;

-- Balance por currency
SELECT currency_code,
       SUM(accounted_dr)                   total_dr,
       SUM(accounted_cr)                   total_cr,
       SUM(accounted_dr)-SUM(accounted_cr) diferencia
FROM   xla_ae_lines
WHERE  ae_header_id = 285995264
GROUP BY currency_code;

SELECT ae_header_id, ledger_id, accounting_entry_status_code, gl_transfer_status_code
FROM   xla_ae_headers
WHERE  event_id = 228667045
ORDER BY ledger_id;




-- 1. Borrar el error
DELETE FROM xla_accounting_errors
WHERE  ae_header_id = 285995264;

-- 2. Header MRC I ? F
UPDATE xla_ae_headers
SET    accounting_entry_status_code = 'F',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  ae_header_id = 285995264
AND    accounting_entry_status_code = 'I';

-- 3. Header primario R ? F
UPDATE xla_ae_headers
SET    accounting_entry_status_code = 'F',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  ae_header_id = 285995263
AND    accounting_entry_status_code = 'R';

-- 4. Evento I ? P
UPDATE xla_events
SET    event_status_code = 'P',
       process_status_code = 'P',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  event_id = 228667045
AND    process_status_code = 'I';

-- Verificar
SELECT ae_header_id, ledger_id, accounting_entry_status_code, gl_transfer_status_code
FROM   xla_ae_headers
WHERE  ae_header_id IN (285995263, 285995264);

SELECT event_id, event_status_code, process_status_code
FROM   xla_events
WHERE  event_id = 228667045;


-- ap_payment_history_all
SELECT aph.payment_history_id,
       aph.posted_flag,
       aph.accounting_event_id,
       aph.transaction_type
FROM   ap_payment_history_all aph
WHERE  aph.accounting_event_id = 228667045
AND    aph.posted_flag IN ('N','S');


UPDATE ap_payment_history_all
SET    posted_flag = 'Y',
       last_update_date = SYSDATE
--       last_updated_by = 6545
WHERE  payment_history_id = 4146561
AND    posted_flag = 'N';

COMMIT;


-- ap_invoice_payments_all
SELECT aip.invoice_payment_id,
       aip.posted_flag,
       aip.accounting_event_id
FROM   ap_invoice_payments_all aip
WHERE  aip.accounting_event_id = 228667045
AND    aip.posted_flag IN ('N','S');

-- ap_invoice_distributions_all (AWT)
SELECT aid.invoice_distribution_id,
       aid.posted_flag,
       aid.accounting_event_id
FROM   ap_invoice_distributions_all aid
WHERE  aid.accounting_event_id = 228667045
AND    aid.posted_flag IN ('N','S');


UPDATE ap_invoice_payments_all
SET    posted_flag = 'Y',
       last_update_date = SYSDATE
--       last_updated_by = 6545
WHERE  invoice_payment_id IN (5194361, 5194362)
AND    posted_flag = 'N';

UPDATE ap_invoice_distributions_all
SET    posted_flag = 'Y',
       last_update_date = SYSDATE
--       last_updated_by = 6545
WHERE  invoice_distribution_id BETWEEN 76798417 AND 76798461
AND    accounting_event_id = 228667045
AND    posted_flag = 'N';

COMMIT;


SELECT COUNT(*), posted_flag
FROM   ap_invoice_distributions_all
WHERE  invoice_distribution_id BETWEEN 76798417 AND 76798461
GROUP BY posted_flag;

SELECT invoice_payment_id, posted_flag
FROM   ap_invoice_payments_all
WHERE  invoice_payment_id IN (5194361, 5194362);