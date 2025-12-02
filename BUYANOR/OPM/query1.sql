SELECT *
FROM   xla_accounting_errors err
WHERE  err.request_id = 215512041;

select *
from xla_events
where event_id = 132827075


SELECT *
FROM xla_ae_lines
WHERE AE_HEADER_ID = 204602768


SELECT *
FROM xla_ae_HEADERS
WHERE AE_HEADER_ID IN (
SELECT AE_HEADER_ID
FROM   xla_accounting_errors err
WHERE  err.request_id = 215510273)


SELECT xah.ae_header_id,
       xah.application_id,
       xah.product_rule_code,
--       xpr.name        AS product_rule_name,
--       xpr.description AS product_rule_description,
       xah.event_id,
       xah.ledger_id,
       xah.accounting_date,
       xah.je_category_name,
       xah.gl_transfer_status_code
FROM   xla_ae_headers xah
       LEFT JOIN xla_product_rules_b xpr
              ON xah.application_id   = xpr.application_id
             AND xah.product_rule_code = xpr.product_rule_code
WHERE  xah.accounting_date BETWEEN TO_DATE('01-07-2025','DD-MM-YYYY')
                               AND TO_DATE('31-07-2025','DD-MM-YYYY')
ORDER BY xah.ae_header_id;


XX_OPM_FEED_LOT


SELECT *
FROM FND_APPLICATION
WHERE APPLICATION_ID = 555


/* ==== Parámetros sugeridos ====
   :p_date_from   DATE
   :p_date_to     DATE
   :p_ae_header_id NUMBER (opcional)
*/
SELECT
    -- Header (SLA)
    xah.ae_header_id,
    xah.accounting_date,
    xah.je_category_name,
    xah.gl_transfer_status_code,
    xah.ledger_id,
    gl.name                  AS ledger_name,
    -- Subledger / Fuente (AP, AR, etc.)
    xah.application_id,
    fat.application_name     AS subledger_application,    
    -- Product Rule
    xah.product_rule_code,
    xprt.name                AS product_rule_name,
    xprt.description         AS product_rule_description,
    -- Evento contable
    xe.event_id,
    xe.event_number,
    xe.event_date,
    xe.event_status_code,
    -- Tipo / Clase de evento (legible)
    xet.event_type_code,
    xett.name                AS event_type_name,
    xect.name                AS event_class_name,
    -- Entidad transaccional (útil para rastrear al documento origen)
    xte.entity_id,
    xte.entity_code,
    xte.source_id_int_1,
    xte.source_id_int_2,
    xte.source_id_int_3
FROM xla_ae_headers xah
JOIN xla_events xe
  ON xe.application_id = xah.application_id
 AND xe.event_id       = xah.event_id
LEFT JOIN xla_transaction_entities xte
  ON xte.application_id = xe.application_id
 AND xte.entity_id      = xe.entity_id
LEFT JOIN gl_ledgers gl
  ON gl.ledger_id = xah.ledger_id
/* Product Rule (TL para nombre según idioma de la sesión) */
LEFT JOIN xla_product_rules_tl xprt
  ON xprt.application_id   = xah.application_id
 AND xprt.product_rule_code = xah.product_rule_code
 AND xprt.language          = USERENV('LANG')
/* Nombre de la aplicación fuente (AP/AR/PO, etc.) */
LEFT JOIN fnd_application_tl fat
  ON fat.application_id = xah.application_id
 AND fat.language       = USERENV('LANG')
/* Tipo y Clase de Evento (con nombre legible) */
LEFT JOIN xla_event_types_b xet
  ON xet.application_id  = xe.application_id
 AND xet.event_type_code = xe.event_type_code
LEFT JOIN xla_event_types_tl xett
  ON xett.application_id  = xet.application_id
 AND xett.event_type_code = xet.event_type_code
 AND xett.language        = USERENV('LANG')
LEFT JOIN xla_event_classes_tl xect
  ON xect.application_id  = xet.application_id
 AND xect.event_class_code = xet.event_class_code
 AND xect.language         = USERENV('LANG')
WHERE
      ( :p_ae_header_id IS NULL OR xah.ae_header_id = :p_ae_header_id )
  AND ( :p_date_from   IS NULL OR xah.accounting_date >= :p_date_from )
  AND ( :p_date_to     IS NULL OR xah.accounting_date <  :p_date_to + 1 )
ORDER BY xah.accounting_date DESC, xah.ae_header_id DESC;



/* Parámetros:
   :p_event_id NUMBER (opcional)
   :p_date_from DATE (opcional)
   :p_date_to   DATE (opcional) */
SELECT
  xe.event_id,
  xe.event_number,
  xe.event_date,
  xah.ae_header_id,
  xah.accounting_date,
  xah.je_category_name,
  xal.ae_line_num,
  xal.code_combination_id,
  gcck.concatenated_segments AS account_concat  
--  xae.message_name,
--  xae.message_text
FROM xla_events xe
LEFT JOIN xla_ae_headers xah
  ON xah.application_id = xe.application_id
 AND xah.event_id       = xe.event_id
LEFT JOIN xla_ae_lines xal
  ON xal.ae_header_id   = xah.ae_header_id
LEFT JOIN gl_code_combinations_kfv gcck
  ON gcck.code_combination_id = xal.code_combination_id
LEFT JOIN xla_accounting_errors xae
  ON xae.application_id = xe.application_id
 AND xae.event_id       = xe.event_id
WHERE (:p_event_id  IS NULL OR xe.event_id = :p_event_id)
  AND (:p_date_from IS NULL OR xe.event_date >= :p_date_from)
  AND (:p_date_to   IS NULL OR xe.event_date <  :p_date_to + 1)
ORDER BY xe.event_date DESC, xah.ae_header_id, xal.ae_line_num;


SELECT *
FROM xla_events xe
WHERE xe.event_status_code <> 'P'
AND xe.process_status_code <> 'P'
AND xe.application_id = 275
AND xe.event_id IN
(SELECT DISTINCT xae.event_id
FROM XLA_ACCOUNTING_ERRORS xae
WHERE xae.MESSAGE_NUMBER = 95318
AND xae.application_id = xe.application_id
)
AND EXISTS
(SELECT 1
FROM pa_cc_dist_lines_all pcd
WHERE pcd.acct_event_id = xe.event_id
);