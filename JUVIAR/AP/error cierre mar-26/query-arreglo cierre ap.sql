	

SELECT aid.*, AID.ROWID
--    FROM     ap_invoice_distributions_all aid
--    WHERE aid.invoice_id = 12651824
--    
--    
    FROM     ap_invoices_all ai,
         ap_invoice_distributions_all aid
    WHERE 1=1--aid.invoice_distribution_id = dists.invoice_distribution_id
    AND   ai.invoice_id = aid.invoice_id
    AND   ai.approval_ready_flag <> 'S'
    AND   aid.posted_flag  in ('N' , 'S', 'P')
    and aid.invoice_id = 12651824
    
    
select *
from xla.xla_transaction_entities
where source_id_int_1  in (12651824); -- ID de la transaccion o pago o entidad que sea
    
select *
from xla_events
where entity_id = 129013450


select *
from xla.xla_ae_headers
where EVENT_ID in (
133375243, 133378142)


select x.*, x.rowid--ae_header_id, gl_sl_link_id, accounting_class_code, code_combination_id, currency_conversion_rate, unrounded_accounted_dr, unrounded_accounted_cr, accounted_dr, accounted_cr, accounting_date
from xla_ae_lines x
where ae_header_id in (
205328318,
205328831
)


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
            ac.vendor_id,
            AIP.ROWID, AIP.posted_flag
    FROM    ap_invoice_payments_all aip,
            ap_checks_All ac
    WHERE   aip.posted_flag IN ('N','S')
    AND     AIP.INVOICE_PAYMENT_ID = 10452465
    and     aip.org_id in (164)
    AND     ac.check_id = aip.check_id
    
    
    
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
            ac.vendor_id,
             aph.posted_flag,  aph.ROWID
    FROM    ap_payment_history_all aph,
            ap_checks_all ac
    WHERE  aph.posted_flag IN ('N','S')
    and APH.PAYMENT_HISTORY_ID IN (11952687, 11954006)
    and    aph.org_id in (164)
    AND    ac.check_id = aph.check_id
    
    
    
WITH invs AS (
       SELECT /*+ materialize */ DISTINCT d.invoice_id FROM ap_invoice_distributions_all d WHERE d.org_id in (164) AND   d.accounting_date BETWEEN         to_date('2026-03-01', 'YYYY-MM-DD') AND         to_date('2026-03-31', 'YYYY-MM-DD')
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
            aid.set_of_books_id ledger_id, aid.*
     FROM 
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
     AND ai.INVOICE_ID   =12651824
     
     
SELECT AID.*, AID.ROWID
FROM ap_invoice_distributions_all aid
WHERE      aiD.INVOICE_ID   =12651824
AND aid.accrual_posted_flag = 'N'