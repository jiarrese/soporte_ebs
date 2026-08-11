-- Headers y eventos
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
AND    xah.ledger_id = 8001
AND    xah.accounting_entry_status_code = 'I'
ORDER BY xe.event_id, xah.ae_header_id;


-- Líneas de ambos headers MRC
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
WHERE  xal.ae_header_id IN (205764523, 205764533)
ORDER BY xal.ae_header_id, xal.ae_line_num;

-- Balance por currency de ambos
SELECT ae_header_id,
       currency_code,
       SUM(accounted_dr)                   total_dr,
       SUM(accounted_cr)                   total_cr,
       SUM(accounted_dr)-SUM(accounted_cr) diferencia
FROM   xla_ae_lines
WHERE  ae_header_id IN (205764523, 205764533)
GROUP BY ae_header_id, currency_code
ORDER BY ae_header_id, currency_code;


-- Buscar headers primarios de ambos eventos
SELECT xah.ae_header_id,
       xah.ledger_id,
       xah.accounting_entry_status_code,
       xah.gl_transfer_status_code
FROM   xla_ae_headers xah
WHERE  xah.event_id IN (133549284, 133549589)
AND    xah.ledger_id = 7001
ORDER BY xah.event_id;


SELECT ae_header_id,
       MAX(gl_sl_link_id) max_link_id
FROM   xla_ae_lines
WHERE  ae_header_id IN (205764523, 205764533)
GROUP BY ae_header_id;


SELECT xal.ae_header_id,
       xal.ae_line_num,
       xal.accounting_class_code,
       xal.accounted_dr,
       xal.accounted_cr,
       xal.entered_dr,
       xal.entered_cr,
       xal.currency_code,
       xal.code_combination_id
FROM   xla_ae_lines xal
WHERE  xal.ae_header_id IN (205762824, 205762834)
ORDER BY xal.ae_header_id, xal.ae_line_num;