BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
--    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


select *
from XX_JL_AR_IIBB_CF_CONT_TEMP


XX_JL_AR_IIBB_CF_CONT_PK.process



select *
FROM jl_zz_ap_supp_awt_types            jzasat
            ,jl_zz_ap_sup_awt_cd_all            jzasac
            ,jl_zz_ap_inv_dis_wh_all            jzaidw
            ,hr_locations_all                   hl
            ,ap_invoice_distributions_all       AID
            ,ap_invoice_lines_all               ail
            ,ap_invoices_all                    ai
            --,XX_JL_AR_IIBB_CF_cont_temp jaic
       WHERE 1=1
--         AND jaic.status                 != 'ERROR'
--         AND jaic.request_id              = fnd_global.conc_request_id
--         AND jaic.vendor_id               = ai.vendor_id
--         AND jaic.org_id                  = ai.org_id
         AND EXISTS
             (SELECT 1
                FROM ap_payment_schedules_all aps
               WHERE ai.invoice_id                = aps.invoice_id
                 AND NVL(aps.amount_remaining,0) != 0
             )
         AND ai.global_attribute12       != NVL(:p_excluding_trx_letter,'@')
         AND ai.invoice_id                = ail.invoice_id
         AND ail.invoice_id               = aid.invoice_id
         AND ail.line_number              = aid.invoice_line_number
         AND aid.global_attribute3        = hl.location_id(+)
         AND aid.invoice_id               = jzaidw.invoice_id
         AND aid.invoice_distribution_id  = jzaidw.invoice_distribution_id
         AND jzaidw.supp_awt_code_id      = jzasac.supp_awt_code_id
         AND jzasac.supp_awt_type_id      = jzasat.supp_awt_type_id
--         AND jaic.tax_id_new             != NVL(jzasac.tax_id,-1)
         AND jzasat.awt_type_code         = :p_awt_type_code
         and ai.org_id = 824
         
select *         
FROM hr_locations_all                   hl
            ,ap_invoice_distributions_all       aid
            ,ap_invoice_lines_all               ail
            ,ap_invoices_all                    ai
          --  ,XX_JL_AR_IIBB_CF_cont_temp jaic
       WHERE 1=1 
--         AND jaic.status                 != 'ERROR'
--         AND jaic.request_id              = fnd_global.conc_request_id
--         AND jaic.vendor_id               = ai.vendor_id
--         AND jaic.org_id                  = ai.org_id
            and ai.org_id = 824   
         AND EXISTS
             (SELECT 1
                FROM ap_payment_schedules_all aps
               WHERE ai.invoice_id                = aps.invoice_id
                 AND NVL(aps.amount_remaining,0) != 0
             )
         AND ai.global_attribute12       != NVL(:p_excluding_trx_letter,'@')
         AND ai.invoice_id                = ail.invoice_id
         AND ail.invoice_id               = aid.invoice_id
         AND ail.line_number              = aid.invoice_line_number
         AND aid.global_attribute3        = hl.location_id(+)
         AND NOT EXISTS
             (SELECT 1
                FROM jl_zz_ap_supp_awt_types      jzasat
                    ,jl_zz_ap_sup_awt_cd_all      jzasac
                    ,jl_zz_ap_inv_dis_wh_all      jzaidw
               WHERE aid.invoice_id               = jzaidw.invoice_id
                 AND aid.invoice_distribution_id =
                     jzaidw.invoice_distribution_id
                 AND jzaidw.supp_awt_code_id      = jzasac.supp_awt_code_id
                 AND jzasac.supp_awt_type_id      = jzasat.supp_awt_type_id
                     -- 03-Mar-2008 E.Pereiro
                     -- se comenta porque no solo, no deben incluirse las fc
                     -- que tienen tax_id distinto sino tambien las que tienen
                     -- tax_id igual. Se hara insert de estas facturas
                 --AND jaic.tax_id_new              != NVL(jzasac.tax_id,-1)
                 AND jzasat.awt_type_code         = :p_awt_type_code 
                  )
                 
select *
from hr_operating_units
where organization_id = 824    