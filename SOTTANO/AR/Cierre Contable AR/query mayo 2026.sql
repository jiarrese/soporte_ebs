BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 1717);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


-- Estado de ar_cash_receipt_history_all
SELECT acrh.cash_receipt_history_id,
       acrh.status,
       acrh.posting_control_id,
       acrh.gl_posted_date,
       acrh.postable_flag,
--       acrh.accounting_event_id,
       acrh.cash_receipt_id
FROM   ar_cash_receipt_history_all acrh
WHERE  acrh.cash_receipt_id = 18333238
AND    acrh.posting_control_id = -3;


-- Estado de ar_receivable_applications_all
SELECT ara.receivable_application_id,
       ara.status,
       ara.posting_control_id,
       ara.gl_posted_date,
       ara.gl_date
FROM   ar_receivable_applications_all ara
WHERE  ara.cash_receipt_id = 18333238
AND    ara.posting_control_id = -3;


-- Estado de headers y eventos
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
         SELECT entity_id
         FROM   xla_transaction_entities
         WHERE  source_id_int_1 = 18333238
         AND    application_id = 222
         AND    rownum = 1
       )
ORDER BY xe.event_id, xah.ae_header_id;


SELECT xae.event_id,
       xae.ae_header_id,
       xae.encoded_msg,
       xae.message_number
FROM   xla_accounting_errors xae
WHERE  xae.ae_header_id IN (
         SELECT ae_header_id FROM xla_ae_headers
         WHERE  entity_id = (
                  SELECT entity_id
                  FROM   xla_transaction_entities
                  WHERE  source_id_int_1 = 18333238
                  AND    application_id = 222
                  AND    rownum = 1
                )
       );
       
       
SELECT xe.event_id,
       xe.event_type_code,
       xe.event_status_code,
       xe.process_status_code,
       xe.event_date,
       xe.entity_id
FROM   xla_events xe
WHERE  xe.entity_id = (
         SELECT entity_id
         FROM   xla_transaction_entities
         WHERE  source_id_int_1 = 18333238
         AND    application_id = 222
         AND    rownum = 1
       );       
       
SELECT acr.receipt_number,
       acr.cash_receipt_id,
       acr.amount,
       acr.currency_code,
       acr.status,
       acr.org_id
FROM   ar_cash_receipts_all acr
WHERE  acr.cash_receipt_id = 18333238;


SELECT xte.entity_id,
       xte.entity_code,
       xte.source_id_int_1,
       xte.application_id
FROM   xla_transaction_entities xte
WHERE  xte.source_id_int_1 = 18333238
AND    xte.application_id = 222;


-- 1. Headers y eventos generados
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
         SELECT entity_id
         FROM   xla_transaction_entities
         WHERE  source_id_int_1 = 18333238
         AND    application_id = 222
         AND    rownum = 1
       )
ORDER BY xe.event_id, xah.ae_header_id;

-- 2. Error XLA
SELECT xae.ae_header_id,
       xae.event_id,
       xae.message_number,
       xae.encoded_msg
FROM   xla_accounting_errors xae
WHERE  xae.ae_header_id IN (
         SELECT ae_header_id FROM xla_ae_headers
         WHERE  entity_id = (
                  SELECT entity_id FROM xla_transaction_entities
                  WHERE  source_id_int_1 = 18333238
                  AND    application_id = 222
                  AND    rownum = 1
                )
       );
       
       
-- Líneas de ambos headers
SELECT xal.ae_header_id,
       xal.ae_line_num,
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
WHERE  xal.ae_header_id IN (205594941, 205594942)
ORDER BY xal.ae_header_id, xal.ae_line_num;

-- Balance por currency del MRC
SELECT currency_code,
       SUM(accounted_dr)                   total_dr,
       SUM(accounted_cr)                   total_cr,
       SUM(accounted_dr)-SUM(accounted_cr) diferencia
FROM   xla_ae_lines
WHERE  ae_header_id = 205594942
GROUP BY currency_code;       


SELECT ae_line_num,
       accounting_class_code,
       unrounded_accounted_dr,
       unrounded_accounted_cr
FROM   xla_ae_lines
WHERE  ae_header_id = 205594942
AND    ae_line_num IN (4, 5);


-- 1. Borrar el error
DELETE FROM xla_accounting_errors
WHERE  ae_header_id = 205594942;

-- 2. Header MRC I ? F
UPDATE xla_ae_headers
SET    accounting_entry_status_code = 'F',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  ae_header_id = 205594942
AND    accounting_entry_status_code = 'I';

-- 3. Header primario R ? F, N ? N (para que transfiera a GL)
UPDATE xla_ae_headers
SET    accounting_entry_status_code = 'F',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  ae_header_id = 205594941
AND    accounting_entry_status_code = 'R';

-- 4. Evento I ? P
UPDATE xla_events
SET    event_status_code = 'P',
       process_status_code = 'P',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  event_id = 133459152
AND    process_status_code = 'I';

-- Verificar
SELECT ae_header_id, ledger_id, accounting_entry_status_code, gl_transfer_status_code
FROM   xla_ae_headers
WHERE  ae_header_id IN (205594941, 205594942);

SELECT event_id, event_status_code, process_status_code
FROM   xla_events
WHERE  event_id = 133459152;


UPDATE ar_cash_receipt_history_all
SET    posting_control_id = 1,
       gl_posted_date = TO_DATE('22/05/2026', 'DD/MM/YYYY'),
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  cash_receipt_id = 18333238
AND    posting_control_id = -3;

UPDATE ar_receivable_applications_all
SET    posting_control_id = 1,
       gl_posted_date = TO_DATE('22/05/2026', 'DD/MM/YYYY'),
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  receivable_application_id IN (18059029, 18059027, 18059028)
AND    posting_control_id = -3;

COMMIT;