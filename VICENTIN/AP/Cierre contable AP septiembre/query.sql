BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(1095,56339,7004);  -- AR   
END;


SELECT xah.ae_header_id, xah.ledger_id, xah.accounting_entry_status_code,
       xah.gl_transfer_status_code, xe.event_id, xe.event_status_code,
       xe.process_status_code
FROM xla_ae_headers xah
JOIN xla_events xe ON xah.event_id = xe.event_id
JOIN xla_transaction_entities xte ON xe.entity_id = xte.entity_id
JOIN ap_payment_history_all aph ON xte.source_id_int_1 = aph.payment_history_id
JOIN ap_checks_all ac ON aph.check_id = ac.check_id
WHERE xte.application_id = 200
  AND ac.check_number = '291583'
ORDER BY xah.ledger_id, xah.ae_header_id;


SELECT ae_header_id, ledger_id, accounting_entry_status_code, 
       gl_transfer_status_code, creation_date
FROM xla_ae_headers
WHERE event_id = 61226544
ORDER BY ledger_id, ae_header_id;

SELECT ac.check_id, ac.check_number, ac.org_id, ac.check_date,
       aph.payment_history_id, aph.transaction_type
FROM ap_checks_all ac
JOIN ap_payment_history_all aph ON ac.check_id = aph.check_id
WHERE ac.check_number = '291583'
ORDER BY ac.check_date DESC;


SELECT xah.ae_header_id, xah.ledger_id, xah.accounting_entry_status_code,
       xah.gl_transfer_status_code, xe.event_id, xe.event_status_code,
       xe.process_status_code, xah.creation_date
FROM xla_ae_headers xah
JOIN xla_events xe ON xah.event_id = xe.event_id
JOIN xla_transaction_entities xte ON xe.entity_id = xte.entity_id
WHERE xte.application_id = 200
  AND xte.source_id_int_1 = 4155658
ORDER BY xah.ledger_id, xah.ae_header_id;

SELECT xte.entity_id, xte.source_id_int_1, xte.ledger_id, xte.creation_date
FROM xla_transaction_entities xte
WHERE xte.application_id = 200
  AND xte.source_id_int_1 = 4155658
ORDER BY xte.creation_date DESC;


SELECT aph.payment_history_id, aph.check_id, aph.transaction_type, 
       aph.creation_date, aph.posted_flag
FROM ap_payment_history_all aph
WHERE aph.check_id = 4020293
ORDER BY aph.creation_date DESC;


SELECT xte.entity_id, xte.source_id_int_1, xte.ledger_id, xte.creation_date
FROM xla_transaction_entities xte
WHERE xte.application_id = 200
  AND xte.source_id_int_2 = 4020293
ORDER BY xte.creation_date DESC;

SELECT xe.event_id, xe.event_status_code, xe.process_status_code,
       xe.event_date, xe.entity_id, xte.source_id_int_1, xte.ledger_id
FROM xla_events xe
JOIN xla_transaction_entities xte ON xe.entity_id = xte.entity_id
WHERE xte.application_id = 200
  AND xte.ledger_id IN (1001, 1003)
  AND xe.event_date = TO_DATE('30/09/2026','DD/MM/YYYY')
  AND xe.event_class_code = 'PAYMENTS'
  AND xe.process_status_code IN ('E','I','U')
ORDER BY xe.event_id DESC;

SELECT xe.event_id, xe.event_status_code, xe.process_status_code,
       xe.event_date, xe.entity_id, xte.source_id_int_1, xte.ledger_id
FROM xla_events xe
JOIN xla_transaction_entities xte ON xe.entity_id = xte.entity_id
WHERE xte.application_id = 200
  AND xte.ledger_id IN (1001, 1003)
  AND xe.event_date = TO_DATE('30/09/2026','DD/MM/YYYY')
  AND xe.process_status_code IN ('E','I','U')
ORDER BY xe.event_id DESC;

SELECT ae_header_id, ledger_id, accounting_entry_status_code,
       gl_transfer_status_code, creation_date
FROM xla_ae_headers
WHERE event_id = 231590137
ORDER BY ledger_id, ae_header_id;


SELECT accounting_class_code, currency_code,
       SUM(accounted_dr) sum_dr, SUM(accounted_cr) sum_cr
FROM xla_ae_lines
WHERE ae_header_id = 287466115
GROUP BY accounting_class_code, currency_code
ORDER BY currency_code, accounting_class_code;


SELECT ae_line_num, accounting_class_code, code_combination_id,
       currency_code, entered_dr, entered_cr, accounted_dr, accounted_cr,
       gl_sl_link_id, displayed_line_number
FROM xla_ae_lines
WHERE ae_header_id = 287466115
ORDER BY ae_line_num;

SELECT cc.code_combination_id, cc.segment1, cc.segment2, cc.segment3,
       cc.segment4, cc.segment5, cc.segment6
FROM gl_code_combinations cc
WHERE cc.code_combination_id IN (1165,1166,1248,1250,9863,1438,1049,4394)
ORDER BY cc.code_combination_id;


SELECT DISTINCT code_combination_id, accounting_class_code
FROM xla_ae_lines
WHERE ae_header_id IN (
    SELECT ae_header_id FROM xla_ae_headers
    WHERE event_id IN (
        SELECT event_id FROM xla_ae_headers WHERE ledger_id = 1003
    )
    AND ledger_id = 1003
    AND accounting_entry_status_code = 'F'
)
AND accounting_class_code = 'BALANCE'
AND ROWNUM <= 5;


SELECT ael.code_combination_id, COUNT(*)
FROM xla_ae_lines ael
JOIN xla_ae_headers xah ON ael.ae_header_id = xah.ae_header_id
WHERE xah.ledger_id = 1003
  AND xah.accounting_entry_status_code = 'F'
  AND ael.accounting_class_code = 'BALANCE'
  AND ROWNUM <= 100
GROUP BY ael.code_combination_id
ORDER BY COUNT(*) DESC;


SELECT MAX(gl_sl_link_id) FROM xla_ae_lines WHERE ae_header_id = 287466115;


-- 1. Limpiar error residual
DELETE FROM xla_accounting_errors WHERE ae_header_id IN (287466114, 287466115);

-- 2. INSERT líneas BALANCE en MRC (287466115)
-- BALANCE DR: compensa el CR total (1,014.37)
INSERT INTO xla_ae_lines (
    AE_HEADER_ID, AE_LINE_NUM, APPLICATION_ID, CODE_COMBINATION_ID,
    GL_TRANSFER_MODE_CODE, GL_SL_LINK_ID, ACCOUNTING_CLASS_CODE,
    PARTY_ID, PARTY_SITE_ID, PARTY_TYPE_CODE,
    ENTERED_DR, ENTERED_CR, ACCOUNTED_DR, ACCOUNTED_CR,
    DESCRIPTION, CURRENCY_CODE,
    CONTROL_BALANCE_FLAG, ANALYTICAL_BALANCE_FLAG,
    GL_SL_LINK_TABLE, DISPLAYED_LINE_NUMBER,
    CREATION_DATE, CREATED_BY, LAST_UPDATE_DATE, LAST_UPDATED_BY,
    LAST_UPDATE_LOGIN, PROGRAM_UPDATE_DATE, PROGRAM_APPLICATION_ID,
    PROGRAM_ID, REQUEST_ID,
    UNROUNDED_ACCOUNTED_DR, UNROUNDED_ACCOUNTED_CR,
    GAIN_OR_LOSS_FLAG, UNROUNDED_ENTERED_DR, UNROUNDED_ENTERED_CR,
    MPA_ACCRUAL_ENTRY_FLAG, ACCOUNTING_DATE, LEDGER_ID
) VALUES (
    287466115, 10, 200, 1438,
    'D', 691087737, 'BALANCE',
    NULL, NULL, NULL,
    1014.37, NULL, 1014.37, NULL,
    'Línea de Balance de Divisa', 'PES',
    NULL, NULL,
    'XLAJEL', 10,
    SYSDATE, 6545, SYSDATE, 6545,
    NULL, SYSDATE, 200,
    NULL, NULL,
    1014.37, NULL,
    'N', 1014.37, NULL,
    'N', TO_DATE('30/09/2026','DD/MM/YYYY'), 1003
);

-- BALANCE CR: compensa el DR total (1,014.37)
INSERT INTO xla_ae_lines (
    AE_HEADER_ID, AE_LINE_NUM, APPLICATION_ID, CODE_COMBINATION_ID,
    GL_TRANSFER_MODE_CODE, GL_SL_LINK_ID, ACCOUNTING_CLASS_CODE,
    PARTY_ID, PARTY_SITE_ID, PARTY_TYPE_CODE,
    ENTERED_DR, ENTERED_CR, ACCOUNTED_DR, ACCOUNTED_CR,
    DESCRIPTION, CURRENCY_CODE,
    CONTROL_BALANCE_FLAG, ANALYTICAL_BALANCE_FLAG,
    GL_SL_LINK_TABLE, DISPLAYED_LINE_NUMBER,
    CREATION_DATE, CREATED_BY, LAST_UPDATE_DATE, LAST_UPDATED_BY,
    LAST_UPDATE_LOGIN, PROGRAM_UPDATE_DATE, PROGRAM_APPLICATION_ID,
    PROGRAM_ID, REQUEST_ID,
    UNROUNDED_ACCOUNTED_DR, UNROUNDED_ACCOUNTED_CR,
    GAIN_OR_LOSS_FLAG, UNROUNDED_ENTERED_DR, UNROUNDED_ENTERED_CR,
    MPA_ACCRUAL_ENTRY_FLAG, ACCOUNTING_DATE, LEDGER_ID
) VALUES (
    287466115, 11, 200, 1438,
    'D', 691087738, 'BALANCE',
    NULL, NULL, NULL,
    NULL, 1014.37, NULL, 1014.37,
    'Línea de Balance de Divisa', 'PES',
    NULL, NULL,
    'XLAJEL', 11,
    SYSDATE, 6545, SYSDATE, 6545,
    NULL, SYSDATE, 200,
    NULL, NULL,
    NULL, 1014.37,
    'N', NULL, 1014.37,
    'N', TO_DATE('30/09/2026','DD/MM/YYYY'), 1003
);

-- 3. Actualizar status headers
UPDATE xla_ae_headers 
SET accounting_entry_status_code = 'F',
    last_update_date = SYSDATE, last_updated_by = 6545
WHERE ae_header_id IN (287466114, 287466115);

-- 4. Actualizar evento
UPDATE xla_events 
SET event_status_code = 'P', process_status_code = 'P',
    last_update_date = SYSDATE, last_updated_by = 6545
WHERE event_id = 231590137;

COMMIT;


-- Payment History
SELECT payment_history_id, check_id, posted_flag, transaction_type
FROM ap_payment_history_all
WHERE check_id = 4020293;

-- Invoice Payments
SELECT invoice_payment_id, check_id, posted_flag
FROM ap_invoice_payments_all
WHERE check_id = 4020293;

-- Invoice Distributions
SELECT invoice_distribution_id, posted_flag, accrual_posted_flag, accounting_event_id
FROM ap_invoice_distributions_all
WHERE accounting_event_id = 231590137;


UPDATE ap_payment_history_all 
SET posted_flag = 'Y', last_update_date = SYSDATE, last_updated_by = 6545
WHERE payment_history_id = 4155658;

UPDATE ap_invoice_payments_all 
SET posted_flag = 'Y', last_update_date = SYSDATE, last_updated_by = 6545
WHERE invoice_payment_id = 5205012;

UPDATE ap_invoice_distributions_all 
SET posted_flag = 'Y', accrual_posted_flag = 'Y',
    last_update_date = SYSDATE, last_updated_by = 6545
WHERE invoice_distribution_id IN (77018325,77018326,77018327,77018328,77018329,77018330,77018331);

COMMIT;