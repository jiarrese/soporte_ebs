SELECT ai.invoice_id,
           ai.invoice_num,
           aid.invoice_distribution_id,
           aid.awt_invoice_payment_id,
           aid.accounting_event_id,
           ap_invoices_pkg.get_approval_status (
             ai.invoice_id,
             ai.invoice_amount,
             ai.payment_status_flag,
             ai.invoice_type_lookup_code) Approval_Status,
           aid.accounting_date,
           aid.org_id,
           ai.invoice_currency_code,
           ai.party_id,
           ai.vendor_id,
           ai.doc_sequence_value,
           ai.voucher_num,
           ai.invoice_date,
           ai.invoice_amount,
           ai.cancelled_date,
           aid.match_status_flag,
           ai.legal_entity_id,
           aid.po_distribution_id,
           aid.amount,
           aid.detail_tax_dist_id,
           aid.invoice_line_number
    FROM (
           SELECT /*+ qb_name(dview) */ d.invoice_distribution_id FROM ap_invoice_distributions_all d WHERE d.org_id in (84) AND   d.accounting_date BETWEEN         to_date('2026-04-01', 'yyyy-mm-dd') AND         to_date('2026-04-30', 'yyyy-mm-dd')
         ) dists,
         ap_invoices_all ai,
         ap_invoice_distributions_all aid
    WHERE aid.invoice_distribution_id = dists.invoice_distribution_id
    AND   ai.invoice_id = aid.invoice_id
    AND   ai.approval_ready_flag <> 'S'
    AND   aid.posted_flag  in ('N' , 'S', 'P')
    
    
    -- Ver posted_flag actual de estas distribuciones
SELECT invoice_distribution_id,
       posted_flag,
       accounting_event_id
FROM   ap_invoice_distributions_all
WHERE  invoice_id = 12658185
AND    awt_invoice_payment_id = 10459015
AND    accounting_event_id = 133423717;

UPDATE ap_invoice_distributions_all
SET    posted_flag = 'Y',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  invoice_id = 12658185
AND    awt_invoice_payment_id = 10459015
AND    accounting_event_id = 133423717
AND    posted_flag IN ('N','S','P');

COMMIT;

SELECT COUNT(*), posted_flag
FROM   ap_invoice_distributions_all
WHERE  invoice_id = 12658185
AND    accounting_event_id = 133423717
GROUP BY posted_flag;


	

SELECT  aip.invoice_payment_id,
            ac.check_number,
            aip.accounting_event_id,
            aip.accounting_date,
            aip.check_id,
            aip.amount,
            aip.org_id,
            ac.exchange_rate,
            ac.check_date,
            ac.legal_entity_id,
            ac.amount,
            ac.currency_code,
            ac.status_lookup_code,
            ac.party_id,
            ac.vendor_id
    FROM    ap_invoice_payments_all aip,
            ap_checks_All ac
    WHERE   aip.posted_flag IN ('N','S')
    and trunc(aip.ACCOUNTING_DATE) BETWEEN         to_date('2026-04-01', 'yyyy-mm-dd') AND         to_date('2026-04-30', 'yyyy-mm-dd')
    and     aip.org_id in (84)
    AND     ac.check_id = aip.check_id
    
    
    UPDATE ap_invoice_payments_all
SET    posted_flag = 'Y',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  invoice_payment_id = 10459015
AND    posted_flag = 'S';

COMMIT;


SELECT invoice_payment_id, posted_flag, accounting_event_id
FROM   ap_invoice_payments_all
WHERE  invoice_payment_id = 10459015;

UPDATE ap_checks_all
SET    status_lookup_code = 'RECONCILED',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  check_id = 9233472
AND    status_lookup_code = 'RECONCILED UNACCOUNTED';

COMMIT;


	

SELECT  aph.payment_history_id,
            ac.check_number,
            aph.accounting_event_id,
            aph.accounting_date,
            aph.check_id,
            aph.transaction_type,
            aph.org_id,
            ac.exchange_rate,
            ac.check_date,
            ac.legal_entity_id,
                ac.amount,
            ac.currency_code,
              ac.party_id,
            ac.vendor_id
    FROM    ap_payment_history_all aph,
            ap_checks_all ac
    WHERE  aph.posted_flag IN ('N','S')
    and trunc(aph.ACCOUNTING_DATE) BETWEEN         to_date('2026-04-01', 'yyyy-mm-dd') AND         to_date('2026-04-30', 'yyyy-mm-dd')
    and    aph.org_id in (84)
    AND    ac.check_id = aph.check_id
    
    
    UPDATE ap_payment_history_all
SET    posted_flag = 'Y',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  payment_history_id IN (11959891, 11960015)
AND    posted_flag = 'S';

COMMIT;


SELECT payment_history_id, posted_flag, accounting_event_id, transaction_type
FROM   ap_payment_history_all
WHERE  payment_history_id IN (11959891, 11960015);

UPDATE ap_checks_all
SET    status_lookup_code = 'RECONCILED',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  check_id = 9233472
AND    status_lookup_code = 'RECONCILED UNACCOUNTED';

COMMIT;



	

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
                                                            WHERE  org_id in (84))
                            AND glr1.application_id = 101)
             AND xte.entity_id = aeh.entity_id
             AND xte.application_id = aeh.application_id
             AND aeh.gl_transfer_status_code IN ('N','E')
             AND xle.event_status_code = 'P'
             AND xle.event_id = aeh.event_id
             AND xle.application_id = aeh.application_id
            and trunc(aeh.ACCOUNTING_DATE) BETWEEN         to_date('2026-04-01', 'yyyy-mm-dd') AND         to_date('2026-04-30', 'yyyy-mm-dd')
            AND xte.application_id = 200
            
            
UPDATE xla_ae_headers
SET    gl_transfer_status_code = 'NT',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  ae_header_id = 205478365
AND    accounting_entry_status_code = 'R'
AND    gl_transfer_status_code = 'N';

COMMIT;            


SELECT ae_header_id, ledger_id, accounting_entry_status_code, gl_transfer_status_code
FROM   xla_ae_headers
WHERE  ae_header_id = 205478365;



	

select xah.*
from xla_ae_headers xah
where xah.application_id = 200
and xah.accounting_entry_status_code <> 'F'
and xah.gl_transfer_status_code = 'N'
and xah.balance_type_code = 'A'
and xah.parent_ae_header_id is null
and exists
(select 1
from xla_ae_headers xah1
where xah1.application_id =200
and xah1.event_id = xah.event_id
and xah1.entity_id = xah.entity_id
and xah1.balance_type_code = xah.balance_type_code
and xah1.accounting_entry_status_code = 'F'
)
and exists
(select 1
from xla_events xe
where xe.application_id =200
and xe.event_id = xah.event_id
and xe.event_status_code = 'P'
and xe.process_status_code = 'P'
)


WITH invs AS (
       SELECT /*+ materialize */ DISTINCT d.invoice_id FROM ap_invoice_distributions_all d WHERE d.org_id in (84) AND   d.accounting_date BETWEEN         to_date('2026-04-01', 'yyyy-mm-dd') AND         to_date('2026-04-30', 'yyyy-mm-dd')
     )
     SELECT ai.invoice_id,
            ai.invoice_num,
            ai.invoice_date,
            aid.org_id,
            aid.invoice_line_number,
            aid.distribution_line_number,
            'ap_invoice_distributions_all' trx_table,
            aid.invoice_distribution_id trx_id,
            aid.posted_flag,
            aid.accrual_posted_flag,
            aid.cash_posted_flag,
            xe.event_id,
            aid.set_of_books_id ledger_id
     FROM invs,
          ap_invoices_all ai,
          ap_invoice_distributions_all aid,
          xla_events xe,
          gl_ledgers gl
     WHERE (aid.posted_flag = 'N' OR
            (aid.accrual_posted_flag = 'N' AND
             nvl(gl.sla_ledger_cash_basis_flag, 'N') <> 'Y'))
     AND   ai.set_of_books_id = gl.ledger_id
     AND   xe.process_status_code = 'P'
     AND   xe.event_status_code   IN ('N','P')
     AND   ai.invoice_id = aid.invoice_id
     AND   xe.event_id = aid.accounting_event_id
     AND   xe.application_id = 200
     AND   ai.invoice_id = invs.invoice_id
     UNION ALL
     SELECT ai.invoice_id,
            ai.invoice_num,
            ai.invoice_date,
            ai.org_id,
            astd.invoice_line_number,
            astd.distribution_line_number,
            'ap_self_assessed_tax_dist_all' trx_table,
            astd.invoice_distribution_id trx_id,
            astd.posted_flag,
            astd.accrual_posted_flag,
            astd.cash_posted_flag,
            xe.event_id,
            astd.set_of_books_id ledger_id
     FROM invs,
          ap_invoices_all ai,
          ap_self_assessed_tax_dist_all astd,
          xla_events xe,
          gl_ledgers gl
     WHERE (astd.posted_flag = 'N' OR
            (astd.accrual_posted_flag = 'N' AND
             nvl(gl.sla_ledger_cash_basis_flag, 'N') <> 'Y'))
     AND   ai.set_of_books_id = gl.ledger_id
     AND   xe.process_status_code = 'P'
     AND   xe.event_status_code   IN ('N','P')
     AND   ai.invoice_id = astd.invoice_id
     AND   xe.event_id = astd.accounting_event_id
     AND   xe.application_id = 200
     AND   ai.invoice_id = invs.invoice_id
     UNION ALL
     SELECT ai.invoice_id,
            ai.invoice_num,
            ai.invoice_date,
            ai.org_id,
            aph.prepay_line_num,
            NULL,
            'ap_prepay_history_all' trx_table,
            aph.prepay_history_id trx_id,
            aph.posted_flag,
            null,
            null,
            xe.event_id,
            xte.ledger_id ledger_id
     FROM invs,
          ap_invoices_all ai,
          ap_prepay_history_all aph,
          xla_events xe,
          xla_transaction_entities_upg xte
     WHERE posted_flag = 'N'
     AND   process_status_code = 'P'
     AND   xe.event_status_code   IN ('N','P')
     AND   ai.invoice_id = aph.prepay_invoice_id
     AND   xte.security_id_int_1 = aph.org_id
     AND   xe.event_id = aph.accounting_event_id
     AND   xe.entity_id = xte.entity_id
     AND   xe.application_id = xte.application_id
     AND   xte.application_id = 200
     AND   ai.invoice_id = invs.invoice_id
     
     
     UPDATE ap_invoice_distributions_all
SET    accrual_posted_flag = 'Y',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  invoice_id = 12658185
AND    accounting_event_id = 133423717
AND    accrual_posted_flag = 'N';

COMMIT;


SELECT COUNT(*), posted_flag, accrual_posted_flag
FROM   ap_invoice_distributions_all
WHERE  invoice_id = 12658185
AND    accounting_event_id = 133423717
GROUP BY posted_flag, accrual_posted_flag;