BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,55827,7004);  -- AR   
END;


SELECT xae.event_id,
       xae.ae_header_id,
       xae.encoded_msg,
       xae.message_number
FROM   xla_accounting_errors xae
JOIN   xla_ae_headers xeh ON xeh.ae_header_id = xae.ae_header_id
JOIN   xla_transaction_entities xte ON xte.entity_id = xeh.entity_id
JOIN   ar_cash_receipts_all acr ON acr.cash_receipt_id = xte.source_id_int_1
WHERE  acr.receipt_number = '232702'
AND    acr.org_id = 824
ORDER BY xae.creation_date DESC;


SELECT xeh.ae_header_id,
       xeh.ledger_id,
       xeh.accounting_entry_status_code,
       xeh.gl_transfer_status_code,
       xe.event_id,
       xe.event_status_code,
       xe.process_status_code
FROM   xla_ae_headers xeh
JOIN   xla_transaction_entities xte ON xte.entity_id = xeh.entity_id
JOIN   xla_events xe ON xe.entity_id = xte.entity_id AND xe.event_id = xeh.event_id
JOIN   ar_cash_receipts_all acr ON acr.cash_receipt_id = xte.source_id_int_1
WHERE  acr.receipt_number = '232702'
AND    acr.org_id = 824
ORDER BY xe.event_id, xeh.ae_header_id;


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
WHERE  xal.ae_header_id IN (205608387, 205608388)
ORDER BY xal.ae_header_id, xal.ae_line_num;


SELECT currency_code,
       SUM(accounted_dr)                     total_dr,
       SUM(accounted_cr)                     total_cr,
       SUM(accounted_dr)-SUM(accounted_cr)   diferencia
FROM   xla_ae_lines
WHERE  ae_header_id = 205608388
GROUP BY currency_code;

SELECT code_combination_id, concatenated_segments
FROM   gl_code_combinations_kfv
WHERE  code_combination_id IN (37594, 38098, 37216, 36806);


SELECT ledger_id, name, bal_seg_value_option_code
FROM   gl_ledgers
WHERE  ledger_id = 6003;


-- 1. Limpiar el unrounded de la línea UNAPP
UPDATE xla_ae_lines
SET    unrounded_accounted_dr = 0,
       unrounded_accounted_cr = 0,
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  ae_header_id = 205608388
AND    ae_line_num = 4
AND    accounting_class_code = 'UNAPP';

-- 2. Borrar el error
DELETE FROM xla_accounting_errors
WHERE  ae_header_id = 205608388;

-- 3. Header I ? F
UPDATE xla_ae_headers
SET    accounting_entry_status_code = 'F',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  ae_header_id = 205608388
AND    accounting_entry_status_code = 'I';

-- 4. Header R ? gl_transfer_status NT
UPDATE xla_ae_headers
SET    gl_transfer_status_code = 'NT',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  ae_header_id = 205608387
AND    accounting_entry_status_code = 'R'
AND    gl_transfer_status_code = 'N';

-- 5. Evento I ? P
UPDATE xla_events
SET    event_status_code = 'P',
       process_status_code = 'P',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  event_id = 133161936
AND    process_status_code = 'I';


SELECT ae_header_id, ledger_id, accounting_entry_status_code, gl_transfer_status_code
FROM   xla_ae_headers
WHERE  ae_header_id IN (205608387, 205608388);

SELECT event_id, event_status_code, process_status_code
FROM   xla_events
WHERE  event_id = 133161936;





SELECT gps.ledger_id,
       gl.name,
       gps.period_name,
       gps.closing_status,
       gps.period_type
FROM   gl_period_statuses gps
JOIN   gl_ledgers gl ON gl.ledger_id = gps.ledger_id
WHERE  gps.period_name = 'MAY-26'
AND    gps.application_id = 222
AND    gps.ledger_id IN (6001, 6003)
ORDER BY gps.ledger_id;



-- Ver estado actual
SELECT acrh.cash_receipt_history_id,
       acrh.status,
       acrh.posting_control_id,
       acrh.gl_posted_date,
       acrh.postable_flag
--       acrh.accounting_event_id
FROM   ar_cash_receipt_history_all acrh
WHERE  acrh.cash_receipt_id = 18252624
ORDER BY acrh.cash_receipt_history_id;


UPDATE ar_cash_receipt_history_all
SET    posting_control_id = 1,
       gl_posted_date = TO_DATE('18/05/2026', 'DD/MM/YYYY'),
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  cash_receipt_history_id = 20632820
AND    posting_control_id = -3;

COMMIT;


SELECT cash_receipt_history_id,
       status,
       posting_control_id,
       gl_posted_date,
       postable_flag,
       org_id
FROM   ar_cash_receipt_history_all
WHERE  cash_receipt_id = 18252624;


UPDATE ar_receivable_applications_all
SET    posting_control_id = 1,
       gl_posted_date = TO_DATE('18/05/2026', 'DD/MM/YYYY'),
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  receivable_application_id IN (17953428, 17953413, 17953429)
AND    posting_control_id = -3;

COMMIT;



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
WHERE  xah.entity_id = (
         SELECT xte.entity_id
         FROM   xla_transaction_entities xte
         JOIN   ar_cash_receipts_all acr ON acr.cash_receipt_id = xte.source_id_int_1
         WHERE  acr.receipt_number = '232702'
         AND    acr.org_id = 824
         AND    xte.application_id = 222
       )
ORDER BY xe.event_id, xah.ae_header_id;


SELECT xah.ae_header_id,
       xah.ledger_id,
       xah.accounting_entry_status_code,
       xah.gl_transfer_status_code,
       xah.parent_ae_header_id,
       xe.event_id,
       xe.event_type_code,
       xe.event_status_code
FROM   xla_ae_headers xah
JOIN   xla_events xe ON xe.event_id = xah.event_id
WHERE  xah.entity_id = (
         SELECT entity_id
         FROM   xla_transaction_entities
         WHERE  source_id_int_1 = 18252624
         AND    application_id = 222
         AND    rownum = 1
       )
ORDER BY xe.event_id, xah.ae_header_id;


SELECT xe.event_id,
       xe.event_type_code,
       xe.event_status_code,
       xe.process_status_code,
       xe.event_date
FROM   xla_events xe
WHERE  xe.entity_id = (
         SELECT entity_id
         FROM   xla_transaction_entities
         WHERE  source_id_int_1 = 18252624
         AND    application_id = 222
         AND    rownum = 1
       )
ORDER BY xe.event_id;

UPDATE xla_ae_headers
SET    accounting_entry_status_code = 'F',
       gl_transfer_status_code = 'N',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  ae_header_id = 205608387
AND    accounting_entry_status_code = 'R';

COMMIT;


SELECT ae_header_id, ledger_id, accounting_entry_status_code, gl_transfer_status_code
FROM   xla_ae_headers
WHERE  ae_header_id IN (205608387, 205608388);