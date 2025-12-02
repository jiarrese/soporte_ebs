BEGIN DBMS_SESSION.SET_NLS ('NLS_TERRITORY', '"ARGENTINA"');
DBMS_SESSION.SET_NLS ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
MO_GLOBAL.SET_POLICY_CONTEXT ('S', 1285);
FND_GLOBAL.APPS_INITIALIZE (5563, 55606, 101);-- AR
END;

SELECT 
xah.ledger_id
, apc.check_id 
, pv.vendor_name 
, apc.doc_sequence_value
, xle.event_id
, xle.EVENT_TYPE_CODE
, xle.EVENT_STATUS_CODE
, xle.PROCESS_STATUS_CODE
, xah.ae_headeR_id
, xal.ae_line_num
, xal.ACCOUNTING_CLASS_CODE
, xal.codE_combination_id 
, glcc.concatenated_segments
, xal.ENTERED_DR
, xal.ENTERED_CR
, xal.ACCOUNTED_DR
, xal.ACCOUNTED_CR
, xal.CURRENCY_CONVERSION_RATE
, xal.CURRENCY_CONVERSION_DATE
, xal.UNROUNDED_ACCOUNTED_DR
, xal.UNROUNDED_ACCOUNTED_CR
, xal.UNROUNDED_ENTERED_DR
, xal.UNROUNDED_ENTERED_CR
, XAL.ROWID
FROM xla_ae_lines xal
, xla_ae_headers xah
, xla_events xle
, xla.xla_transaction_entities xte
, gl_code_combinations_kfv glcc
--, ap_invoices_all aia
, ap_checks_all apc
, po_vendors pv
WHERE 1                      = 1
AND glcc.CODE_COMBINATION_ID (+) = xal.CODE_COMBINATION_ID 
and apc.vendor_id            = pv.vendor_id 
AND xal.ae_header_id         = xah.ae_header_id
AND xah.event_id             = xle.event_id
AND xte.entity_id            = xle.entity_id
AND xte.SOURCE_ID_INT_1      = apc.check_id 
--AND xah.ledger_id = 14041
--AND xte.entity_code          = 'AP_INVOICES'
AND xte.entity_code          = 'AP_PAYMENTS'
AND xle.application_id       = 200
--AND apc.check_id = 
AND apc.doc_sequence_value = '54751'
and apc.orG_id = 1285

select *
from xla_transaction_entities
where SOURCE_ID_INT_1      = 9204409 


select x.*, x.rowid
from xla_events x
where event_id in (
133008855,
133008817
)


SELECT X.*, X.ROWID 
FROM xla_ae_lines X
WHERE 1=1
--AND AE_LINE_NUM = 5
AND AE_HEADER_ID in (
204647996,
204647997,
204647994,
204647995)


SELECT X.*, X.ROWID
FROM XLA_AE_HEADERS X
WHERE AE_HEADER_ID IN (
204647996,
204647997,
204647994,
204647995
)


select x.*, x.rowid
from AP_PAYMENT_HISTORY_ALL x
where check_id = 9204409
AND PAYMENT_HISTORY_ID IN (
11921237,
11921240
)


 ap_payment_history_all
 
 
 	

SELECT aeh.ledger_id           LEDGER_ID,
       aeh.ae_header_id        AE_HEADER_ID,
       xte.source_id_int_1     SOURCE_ID_INT_1,
       aeh.ACCOUNTING_DATE     ACCOUNTING_DATE,
       xte.entity_code         ENTITY_CODE,
       xte.security_id_int_1   SECURITY_ID_INT_1,
       xte.transaction_number  TRANSACTION_NUMBER,
       xte.entity_id           ENTITY_ID,
       xte.legal_entity_id     LEGAL_ENTITY_ID,
       xle.event_type_code     EVENT_TYPE_CODE,
       xle.event_date          EVENT_DATE,
       xle.last_update_date    LAST_UPDATE_DATE ,
       xle.creation_date       CREATION_DATE,
       xle.transaction_date    TRANSACTION_DATE,
       aeh.event_id            EVENT_ID,
       aeh.application_id      APPLICATION_ID,
       aeh.accounting_entry_status_code            ACCOUNTING_ENTRY_STATUS_CODE,
       aeh.gl_transfer_status_code                 GL_TRANSFER_STATUS_CODE
      FROM   xla_ae_headers aeh,
             xla_events xle,
             xla.xla_transaction_entities xte
      WHERE  EXISTS (SELECT 1
                     FROM   gl_ledger_relationships glr1,
                            gl_ledger_relationships glr2
                     WHERE  aeh.ledger_id = glr2.target_ledger_id
                            AND glr2.source_ledger_id = glr1.source_ledger_id
                            AND glr2.application_id = glr1.application_id
                            AND glr1.target_ledger_id in ( SELECT set_of_books_id
                                                             FROM   AP_SYSTEM_PARAMETERS_ALL
                                                            WHERE  org_id in (1285))
                            AND glr1.application_id = 101)
             AND xte.entity_id = aeh.entity_id
             AND xte.application_id = aeh.application_id
             AND aeh.gl_transfer_status_code IN ('N','E')
             AND xle.event_status_code = 'P'
             AND xle.event_id = aeh.event_id
             AND xle.application_id = aeh.application_id
            and trunc(aeh.ACCOUNTING_DATE) BETWEEN nvl(to_date('01/10/2025', 'dd/mm/yyyy'), trunc(aeh.accounting_date))
            AND nvl(to_date('31/10/2025', 'dd/mm/yyyy'), trunc(aeh.accounting_date))
            AND xte.application_id = 200
            
select *
from xla_events
where event_id = 132963258            

select x.*, x.rowid
from xla_ae_headers x
where event_id = 132965147

select x.*, x.rowid
from xla_ae_headers x
where ae_header_id in (
204638071,
204638070
)