BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


xx_ap_ret_aplic_defec_comp_pk.process_reten_aplic_comp


SELECT count(1)
         /*   ai.invoice_id
          ,aid.invoice_line_number
          ,aid.invoice_distribution_id
          ,aid.distribution_line_number
	      ,ai.global_attribute12  letra_fc
	      ,ai.vendor_id
	      ,ai.**/
    FROM ap_invoices              ai
        ,ap_invoice_distributions aid
        ,ap_invoice_lines         ail
    WHERE ai.payment_status_flag            IN ('N', 'P') -- No pagada -- Parcialmente Paga
    AND   ai.cancelled_date                 is null
    AND   ai.invoice_id                     = ail.invoice_id
    AND   ail.invoice_id                    = aid.invoice_id
    AND   ail.line_number                   = aid.invoice_line_number
	AND   ai.vendor_id                      = NVL(:p_vendor_id, ai.vendor_id)
	AND   (:p_date_from IS NULL OR ai.invoice_date >= TRUNC(TO_DATE(:p_date_from, 'YYYY-MM-DD HH24:MI:SS')))
    ORDER BY ai.invoice_id
            ,aid.invoice_line_number
            ,aid.distribution_line_number