BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 1717);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


select *
from ap_invoices_all
where invoice_id = 12638092


/* Formatted on 9/12/2025 11:42:51 (QP5 v5.318) */
SELECT INVOICE_NUM,
       INVOICE_DATE,
       ACCOUNTING_DATE,
       INVOICE_AMOUNT,
       AMOUNT,
       DESCRIPTION,
       ROW_ID,
       ACCRUAL_POSTED_FLAG,
       ACCTS_PAY_CODE_COMBINATION_ID,
       ASSETS_ADDITION_FLAG,
       ASSET_CODE_COMBINATION_ID,
       ATTRIBUTE1,
       ATTRIBUTE10,
       ATTRIBUTE11,
       ATTRIBUTE12,
       ATTRIBUTE13,
       ATTRIBUTE14,
       ATTRIBUTE15,
       ATTRIBUTE2,
       ATTRIBUTE3,
       ATTRIBUTE4,
       ATTRIBUTE5,
       ATTRIBUTE6,
       ATTRIBUTE7,
       ATTRIBUTE8,
       ATTRIBUTE9,
       ATTRIBUTE_CATEGORY,
       BANK_ACCOUNT_NUM,
       BANK_ACCOUNT_TYPE,
       BANK_NUM,
       CASH_JE_BATCH_ID,
       CASH_POSTED_FLAG,
       CHECK_ID,
       CREATED_BY,
       CREATION_DATE,
       DISCOUNT_LOST,
       DISCOUNT_TAKEN,
       EXCHANGE_DATE,
       EXCHANGE_RATE,
       EXCHANGE_RATE_TYPE,
       FUTURE_PAY_CODE_COMBINATION_ID,
       GAIN_CODE_COMBINATION_ID,
       GLOBAL_ATTRIBUTE_CATEGORY,
       GLOBAL_ATTRIBUTE1,
       GLOBAL_ATTRIBUTE2,
       GLOBAL_ATTRIBUTE3,
       GLOBAL_ATTRIBUTE4,
       GLOBAL_ATTRIBUTE5,
       GLOBAL_ATTRIBUTE6,
       GLOBAL_ATTRIBUTE7,
       GLOBAL_ATTRIBUTE8,
       GLOBAL_ATTRIBUTE9,
       GLOBAL_ATTRIBUTE10,
       GLOBAL_ATTRIBUTE11,
       GLOBAL_ATTRIBUTE12,
       GLOBAL_ATTRIBUTE13,
       GLOBAL_ATTRIBUTE14,
       GLOBAL_ATTRIBUTE15,
       GLOBAL_ATTRIBUTE16,
       GLOBAL_ATTRIBUTE17,
       GLOBAL_ATTRIBUTE18,
       GLOBAL_ATTRIBUTE19,
       GLOBAL_ATTRIBUTE20,
       INVOICE_BASE_AMOUNT,
       INVOICE_ID,
       INVOICE_PAYMENT_ID,
       JE_BATCH_ID,
       LAST_UPDATED_BY,
       LAST_UPDATE_DATE,
       LAST_UPDATE_LOGIN,
       LOSS_CODE_COMBINATION_ID,
       PAYMENT_BASE_AMOUNT,
       PAYMENT_NUM,
       PERIOD_NAME,
       POSTED_FLAG,
       SET_OF_BOOKS_ID,
       OTHER_INVOICE_ID,
       CHECK_NUMBER,
       CHECK_DATE,
       CHECK_AMOUNT,
       CHECK_TYPE,
       CHECK_STATUS,
       PAYMENT_TYPE,
       AMOUNT_PAID,
       JE_BATCH_NAME,
       SET_OF_BOOKS_NAME,
       ORG_ID
  FROM AP_INVOICE_PAYMENTS_V
 WHERE (CHECK_ID = 9210250) AND (ORG_ID = 1717)
 
 
     SELECT AIP.ROWID                          ROW_ID,
           AIP.ACCOUNTING_DATE                ACCOUNTING_DATE,
           AIP.ACCRUAL_POSTED_FLAG            ACCRUAL_POSTED_FLAG,
           AIP.ACCTS_PAY_CODE_COMBINATION_ID  ACCTS_PAY_CODE_COMBINATION_ID,
           AIP.AMOUNT                         AMOUNT,
           AIP.ASSETS_ADDITION_FLAG           ASSETS_ADDITION_FLAG,
           AIP.ASSET_CODE_COMBINATION_ID      ASSET_CODE_COMBINATION_ID,
           AIP.ATTRIBUTE1                     ATTRIBUTE1,
           AIP.ATTRIBUTE10                    ATTRIBUTE10,
           AIP.ATTRIBUTE11                    ATTRIBUTE11,
           AIP.ATTRIBUTE12                    ATTRIBUTE12,
           AIP.ATTRIBUTE13                    ATTRIBUTE13,
           AIP.ATTRIBUTE14                    ATTRIBUTE14,
           AIP.ATTRIBUTE15                    ATTRIBUTE15,
           AIP.ATTRIBUTE2                     ATTRIBUTE2,
           AIP.ATTRIBUTE3                     ATTRIBUTE3,
           AIP.ATTRIBUTE4                     ATTRIBUTE4,
           AIP.ATTRIBUTE5                     ATTRIBUTE5,
           AIP.ATTRIBUTE6                     ATTRIBUTE6,
           AIP.ATTRIBUTE7                     ATTRIBUTE7,
           AIP.ATTRIBUTE8                     ATTRIBUTE8,
           AIP.ATTRIBUTE9                     ATTRIBUTE9,
           AIP.ATTRIBUTE_CATEGORY             ATTRIBUTE_CATEGORY,
           AIP.BANK_ACCOUNT_NUM               BANK_ACCOUNT_NUM,
           AIP.BANK_ACCOUNT_TYPE              BANK_ACCOUNT_TYPE,
           AIP.BANK_NUM                       BANK_NUM,
           AIP.CASH_JE_BATCH_ID               CASH_JE_BATCH_ID,
           AIP.CASH_POSTED_FLAG               CASH_POSTED_FLAG,
           AIP.CHECK_ID                       CHECK_ID,
           AIP.CREATED_BY                     CREATED_BY,
           AIP.CREATION_DATE                  CREATION_DATE,
           AIP.DISCOUNT_LOST                  DISCOUNT_LOST,
           AIP.DISCOUNT_TAKEN                 DISCOUNT_TAKEN,
           AIP.EXCHANGE_DATE                  EXCHANGE_DATE,
           AIP.EXCHANGE_RATE                  EXCHANGE_RATE,
           AIP.EXCHANGE_RATE_TYPE             EXCHANGE_RATE_TYPE,
           AIP.FUTURE_PAY_CODE_COMBINATION_ID FUTURE_PAY_CODE_COMBINATION_ID,
           AIP.FUTURE_PAY_POSTED_FLAG         FUTURE_PAY_POSTED_FLAG,
           AIP.GAIN_CODE_COMBINATION_ID       GAIN_CODE_COMBINATION_ID,
           AIP.INVOICE_BASE_AMOUNT            INVOICE_BASE_AMOUNT,
           AIP.INVOICE_ID                     INVOICE_ID,
           AIP.INVOICE_PAYMENT_ID             INVOICE_PAYMENT_ID,
           AIP.JE_BATCH_ID                    JE_BATCH_ID,
           AIP.LAST_UPDATED_BY                LAST_UPDATED_BY,
           AIP.LAST_UPDATE_DATE               LAST_UPDATE_DATE,
           AIP.LAST_UPDATE_LOGIN              LAST_UPDATE_LOGIN,
           AIP.LOSS_CODE_COMBINATION_ID       LOSS_CODE_COMBINATION_ID,
           AIP.PAYMENT_BASE_AMOUNT            PAYMENT_BASE_AMOUNT,
           AIP.PAYMENT_NUM                    PAYMENT_NUM,
           AIP.PERIOD_NAME                    PERIOD_NAME,
           AIP.POSTED_FLAG                    POSTED_FLAG,
           AIP.SET_OF_BOOKS_ID                SET_OF_BOOKS_ID,
           AIP.INVOICE_PAYMENT_TYPE           INVOICE_PAYMENT_TYPE,
           AIP.OTHER_INVOICE_ID               OTHER_INVOICE_ID,
           AC.CHECK_NUMBER                    CHECK_NUMBER,
           AC.CHECK_DATE                      CHECK_DATE,
           AC.AMOUNT                          CHECK_AMOUNT,
           IBY1.payment_method_name           CHECK_TYPE,
           ALC2.DISPLAYED_FIELD               CHECK_STATUS,
           ALC3.DISPLAYED_FIELD               PAYMENT_TYPE,
           AI.INVOICE_NUM                     INVOICE_NUM,
           AI.INVOICE_DATE                    INVOICE_DATE,
           AI.INVOICE_AMOUNT                  INVOICE_AMOUNT,
           AI.AMOUNT_PAID                     AMOUNT_PAID,
           AI.DESCRIPTION                     DESCRIPTION,
           GJB.NAME                           JE_BATCH_NAME,
           GSOB.NAME                          SET_OF_BOOKS_NAME,
           AIP.EXTERNAL_BANK_ACCOUNT_ID       EXTERNAL_BANK_ACCOUNT_ID,
           APS.EXTERNAL_BANK_ACCOUNT_ID       APS_EXTERNAL_BANK_ACCOUNT_ID,
           AIP.GLOBAL_ATTRIBUTE_CATEGORY,
           AIP.GLOBAL_ATTRIBUTE1,
           AIP.GLOBAL_ATTRIBUTE2,
           AIP.GLOBAL_ATTRIBUTE3,
           AIP.GLOBAL_ATTRIBUTE4,
           AIP.GLOBAL_ATTRIBUTE5,
           AIP.GLOBAL_ATTRIBUTE6,
           AIP.GLOBAL_ATTRIBUTE7,
           AIP.GLOBAL_ATTRIBUTE8,
           AIP.GLOBAL_ATTRIBUTE9,
           AIP.GLOBAL_ATTRIBUTE10,
           AIP.GLOBAL_ATTRIBUTE11,
           AIP.GLOBAL_ATTRIBUTE12,
           AIP.GLOBAL_ATTRIBUTE13,
           AIP.GLOBAL_ATTRIBUTE14,
           AIP.GLOBAL_ATTRIBUTE15,
           AIP.GLOBAL_ATTRIBUTE16,
           AIP.GLOBAL_ATTRIBUTE17,
           AIP.GLOBAL_ATTRIBUTE18,
           AIP.GLOBAL_ATTRIBUTE19,
           AIP.GLOBAL_ATTRIBUTE20,
           AIP.ORG_ID                         ORG_ID,
           AC.PAYMENT_ID,
           AIP.REVERSAL_INV_PMT_ID                              /*bug4879944*/
                                  ,
           AIP.REVERSAL_FLAG                                    /*bug4879944*/
                            /* Bug 7535348*/
                            ,
           AIP.REMIT_TO_SUPPLIER_NAME,
           AIP.REMIT_TO_SUPPLIER_ID,
           AIP.REMIT_TO_SUPPLIER_SITE,
           AIP.REMIT_TO_SUPPLIER_SITE_ID,
           AI.RELATIONSHIP_ID                                 /* Bug 7535348*/
      
      
      select * 
      FROM AP_INVOICE_PAYMENTS       AIP,
           AP_INVOICES_ALL           AI,
--           AP_CHECKS_ALL             AC,
--           iby_payment_methods_vl    iby1,
--           AP_LOOKUP_CODES           ALC2,
--           AP_LOOKUP_CODES           ALC3,
--           GL_JE_BATCHES             GJB,
--           GL_SETS_OF_BOOKS          GSOB,
           AP_PAYMENT_SCHEDULES_ALL  APS
     WHERE  1=1
           And   AIP.INVOICE_ID = AI.INVOICE_ID
--           AND AIP.CHECK_ID = AC.CHECK_ID
--           AND IBY1.PAYMENT_METHOD_CODE(+) = AC.PAYMENT_METHOD_CODE
--           AND ALC2.LOOKUP_TYPE(+) = 'CHECK STATE'
--           AND ALC2.LOOKUP_CODE(+) = AC.STATUS_LOOKUP_CODE
--           AND ALC3.LOOKUP_TYPE(+) = 'NLS TRANSLATION'
--           AND ALC3.LOOKUP_CODE(+) = AIP.INVOICE_PAYMENT_TYPE
--           AND AIP.JE_BATCH_ID = GJB.JE_BATCH_ID(+)
--           AND AIP.SET_OF_BOOKS_ID = GSOB.SET_OF_BOOKS_ID
           AND APS.INVOICE_ID = AIP.INVOICE_ID
           AND APS.PAYMENT_NUM = AIP.PAYMENT_NUM
           AND aip.check_id = 9210249--9210250;
           
select *
from AP_INVOICE_PAYMENTS
where invoice_id = 12638092           


select *
from ap_checks_all
where check_id = 9210249


           
select SUM(AMOUNT) --x.*, x.rowid, 
from AP_INVOICE_PAYMENTS_all x
where invoice_id in (12638092)           


           
select x.*, x.rowid
from AP_PAYMENT_SCHEDULES_all x
where invoice_id in (12638092)


select aph.*, aph.rowid
       from ap.ap_payment_history_all aph
      where not exists (select 1
                from ap.ap_invoice_payments_all aip
               where aip.accounting_event_id = aph.accounting_event_id
                 and aip.check_id = aph.check_id
                 and aip.org_id = aph.org_id)
        and transaction_type not like '%CLEAR%'
          and transaction_type not like '%ADJUSTED%'
          and transaction_type not like '%MATURITY%'
          and aph.accounting_date BETWEEN nvl(to_date('2025-11-01', 'yyyy-mm-dd'), aph.accounting_date )
        AND nvl(to_date('2025-11-30', 'yyyy-mm-dd'), aph.accounting_date)
        and aph.org_id in (164)
        
        
SELECT xte.ledger_id            LEDGER_ID,
       xte.source_id_int_1      SOURCE_ID_INT_1,
       xte.security_id_int_1    SECURITY_ID_INT_1,
       xte.entity_code          ENTITY_CODE,
       xte.legal_entity_id      LEGAL_ENTITY_ID,
       xle.event_status_code    EVENT_STATUS_CODE,
       xle.process_status_code  PROCESS_STATUS_CODE,
       xle.application_id       APPLICATION_ID,
       xle.event_id             EVENT_ID,
       xle.event_number         EVENT_NUMBER,
       xle.on_hold_flag         ON_HOLD_FLAG,
       xle.event_type_code      EVENT_TYPE_CODE,
       xle.event_date           EVENT_DATE,
       xte.transaction_number   TRANSACTION_NUMBER,
       xle.last_update_date     LAST_UPDATE_DATE ,
       xle.creation_date        CREATION_DATE,
       xle.transaction_date     TRANSACTION_DATE
FROM   xla_events xle,
       xla.xla_transaction_entities xte,
       xla_ledger_options xlo
WHERE  xle.entity_id = xte.entity_id
       AND xle.application_id = xte.application_id
       and trunc(xle.EVENT_DATE) BETWEEN nvl(to_date('2025-11-01', 'yyyy-mm-dd'), trunc(xle.event_date))
       AND nvl(to_date('2025-11-30', 'yyyy-mm-dd'), trunc(xle.event_date))
       AND xle.application_id = 200
       AND xle.event_type_code <> 'MANUAL'
       AND xle.event_status_code IN ('I','U')
       AND xle.process_status_code IN ('I','U','R','D','E')
       AND xle.application_id = xlo.application_id
       AND xlo.capture_event_flag = 'Y'
       AND EXISTS (SELECT 1
                   FROM   gl_ledger_relationships glr1,
                          gl_ledger_relationships glr2
                   WHERE  glr1.target_ledger_id = xlo.ledger_id
                          AND glr2.target_ledger_id in ( SELECT set_of_books_id FROM   AP_SYSTEM_PARAMETERS_ALL WHERE  org_id in (164))
                          AND glr2.source_ledger_id = glr1.source_ledger_id
                          AND glr2.application_id = glr1.application_id
                          AND (glr1.target_ledger_id = xte.ledger_id
                                OR glr1.primary_ledger_id = xte.ledger_id)
                          AND (glr1.relationship_type_code = 'SUBLEDGER'
                                OR (glr1.target_ledger_category_code = 'PRIMARY'
                                    AND glr1.relationship_type_code = 'NONE'))
                          AND glr2.application_id = 101)
       AND xte.application_id = 200        
       
       
       
select x.*, x.rowid
from xla_transaction_entities x
where source_id_int_1 in (9210249)      


     SELECT ac.check_id,
            ac.check_number,
            ac.org_id,
            ac.check_date,
            ac.amount,
            ac.currency_code,
            ac.vendor_id,
            xe.event_id,
            xe.event_type_code,
            xe.event_status_code,
            xe.process_status_code,
            xe.upg_batch_id,
            xe.event_date
     FROM ap_checks_all ac,
          xla_events xe,
          xla_transaction_entities_upg xte,
          ap_system_parameters_all asp,
          (
            SELECT /*+ qb_name(cview) */ 9210250 check_id FROM dual
          ) chks
     WHERE ac.check_id = nvl(xte.source_id_int_1, -99)
     AND   asp.org_id = ac.org_id
     AND   xte.ledger_id = asp.set_of_books_id
     AND   xte.application_id = 200
     AND   xte.entity_code = 'AP_PAYMENTS'
     AND   xte.entity_id = xe.entity_id
     AND   xe.application_id = xte.application_id
     AND   NOT EXISTS (
             SELECT 1 FROM ap_payment_history_all aph
             WHERE aph.check_id = ac.check_id
             AND   aph.accounting_event_id = xe.event_id)
     AND   ac.check_id = chks.check_id
     
     
     
WITH invs AS (
       SELECT /*+ materialize */ 12638092 invoice_id FROM dual
     )
     SELECT ap.invoice_id,
            ap.invoice_num,
            ap.invoice_date,
            ap.org_id,
            ap.reason
     FROM (
            SELECT 'Incorrect Amt Paid' Reason,
                   ai.invoice_id,
                   ai.invoice_num,
                   ai.invoice_date,
                   ai.org_id,
                   ai.invoice_amount,
                   ai.amount_paid,
                   (SELECT ap_utilities_pkg.ap_round_currency(sum(aid.amount) *
                            nvl(ai.payment_cross_rate,1),ai.payment_currency_code)
                    FROM ap_invoice_distributions_all aid,
                         ap_invoice_lines_all ail
                    WHERE ail.invoice_id = ai.invoice_id
                    AND aid.invoice_id = ai.invoice_id
                    AND ail.line_number = aid.invoice_line_number
                    AND aid.prepay_distribution_id is not null
                    AND nvl(ail.invoice_includes_prepay_flag,'N')<>'Y') prepay_amt,
                   (SELECT sum(aip.amount) FROM ap_invoice_payments_all aip
                    WHERE aip.invoice_id = ai.invoice_id) pay_amt
            FROM invs,
                 ap_invoices_all ai
            WHERE ai.validation_request_id is null
            AND   ai.cancelled_date is null
            AND   ai.invoice_id = invs.invoice_id
          ) ap
     WHERE (nvl(ap.pay_amt,0)-nvl(ap.prepay_amt,0)) <> nvl(ap.amount_paid,0)
     UNION ALL
     SELECT ap.invoice_id,
            ap.invoice_num,
            ap.invoice_date,
            ap.org_id,
            ap.reason
     FROM (
            SELECT /*+ ordered use_nl(ai) */
                   'Incorrect Amt Remaining' Reason,
                   ai.invoice_id,
                   ai.invoice_num,
                   ai.invoice_date,
                   ai.org_id,
                   ai.invoice_amount,
                   ai.amount_paid,
                   nvl(ai.discount_amount_taken,0) disc_amt,
                   nvl(ai.payment_cross_rate,1) payment_cross_rate,
                   (SELECT ap_utilities_pkg.ap_round_currency(sum(ail.amount) *
                             nvl(ai.payment_cross_rate,1),ai.payment_currency_code)
                    FROM ap_invoice_lines_all ail
                    WHERE ail.invoice_id = ai.invoice_id
                    AND ail.line_type_lookup_code = 'AWT') awt_amt,
                   (SELECT ap_utilities_pkg.ap_round_currency(sum(ail.retained_amount) *
                             nvl(ai.payment_cross_rate,1),ai.payment_currency_code)
                    FROM ap_invoice_lines_all ail
                    WHERE ail.invoice_id = ai.invoice_id
                    AND nvl(ai.net_of_retainage_flag,'N')<>'Y') retained_amt,
                   (SELECT ap_utilities_pkg.ap_round_currency(sum(aid.amount) *
                             nvl(ai.payment_cross_rate,1),ai.payment_currency_code)
                    FROM ap_invoice_distributions_all aid,
                         ap_invoice_lines_all ail
                    WHERE ail.invoice_id = ai.invoice_id
                    AND   aid.invoice_id = ai.invoice_id
                    AND   ail.line_number = aid.invoice_line_number
                    AND   aid.prepay_distribution_id is not null
                    AND   nvl(ail.invoice_includes_prepay_flag,'N')<>'Y') prepay_amt,
                   (SELECT sum(aip.amount) FROM ap_invoice_payments_all aip
                    WHERE aip.invoice_id = ai.invoice_id) pay_amt,
                   (SELECT /*+ no_unnest */ sum(amount_remaining)
                    FROM ap_payment_schedules_all aps
                    WHERE aps.invoice_id = ai.invoice_id) amount_remain
            FROM invs,
                 ap_invoices_all ai
            WHERE ai.validation_request_id is null
            AND   ai.cancelled_date is null
            AND   ai.invoice_id = invs.invoice_id
          ) ap
     WHERE (((ap.invoice_amount * ap.payment_cross_rate) - disc_amt +
              nvl(ap.awt_amt,0) + nvl(ap.retained_amt,0)) -
             (nvl(ap.pay_amt,0) - nvl(ap.prepay_amt,0))) <>
              nvl(ap.amount_remain,0)
     UNION ALL
     SELECT ai.invoice_id,
            ai.invoice_num,
            ai.invoice_date,
            ai.org_id,
            'Null Amt Remaining'
     FROM invs,
          ap_invoices_all ai,
          ap_payment_schedules_all ap
     WHERE ap.amount_remaining is null
     AND   ap.invoice_id = ai.invoice_id
     AND   ap.checkrun_id is null
     AND   ai.invoice_id = invs.invoice_id
     UNION ALL
     SELECT /*+ no_query_transformation */
            ap.invoice_id,
            ap.invoice_num,
            ap.invoice_date,
            ap.org_id,
            ap.reason
     FROM (
            SELECT /*+ ordered use_nl(ai, aps1) */
                   'Fully paid but Payment_status_flag not Y' reason,
                   ai.invoice_id,
                   ai.invoice_num,
                   ai.invoice_date,
                   ai.org_id,
                   ai.invoice_amount,
                   ai.amount_paid,
                   (SELECT ap_utilities_pkg.ap_round_currency(sum(aid.amount) *
                             nvl(ai.payment_cross_rate,1),ai.payment_currency_code)
                    FROM ap_invoice_distributions_all aid,
                         ap_invoice_lines_all ail
                    WHERE ail.invoice_id = ai.invoice_id
                    AND aid.invoice_id = ai.invoice_id
                    AND ail.line_number = aid.invoice_line_number
                    AND aid.prepay_distribution_id is not null
                    AND nvl(ail.invoice_includes_prepay_flag,'N')<>'Y') prepay_amt,
                   (SELECT sum(aip.amount) FROM ap_invoice_payments_all aip
                    WHERE aip.invoice_id = ai.invoice_id) pay_amt,
                   (SELECT sum(aps.amount_remaining)
                    FROM ap_payment_schedules_all aps
                    WHERE aps.invoice_id = ai.invoice_id) amount_remain
            FROM invs,
                 ap_invoices_all ai,
                 ap_payment_schedules_all aps1
            WHERE ai.invoice_id = invs.invoice_id
            AND   aps1.invoice_id = ai.invoice_id
            AND   (ai.payment_status_flag <> 'Y' OR aps1.payment_status_flag<>'Y')
            AND   ai.cancelled_date is null
            AND   ai.validation_request_id is null
            AND   aps1.checkrun_id is null
          ) ap
     WHERE nvl(ap.pay_amt,0) - nvl(ap.prepay_amt,0) = nvl(ap.amount_paid,0)
     AND   ap.amount_paid <> 0
     AND   ap.amount_remain = 0
     UNION ALL
     SELECT ap.invoice_id,
            ap.invoice_num,
            ap.invoice_date,
            ap.org_id,
            ap.reason
     FROM (
            SELECT 'Inv unpaid but Payment_status_flag not N' Reason,
                   ai.invoice_id,
                   ai.invoice_num,
                   ai.invoice_date,
                   ai.org_id,
                   ai.invoice_amount,
                   ai.amount_paid
            FROM invs,
                 ap_invoices_all ai,
                 ap_payment_schedules_all aps
            WHERE ai.invoice_id = aps.invoice_id
            AND   (nvl(ai.payment_status_flag,'N') <> 'N' OR
                   nvl(aps.payment_status_flag,'N') <> 'N')
            AND   ai.cancelled_date is null
            AND   aps.amount_remaining <> 0
            AND   ai.validation_request_id is null
            AND   aps.checkrun_id is null
            AND   ai.invoice_id = invs.invoice_id
          ) ap
     WHERE nvl(ap.amount_paid,0)=0
     UNION ALL
     SELECT ai.invoice_id,
            ai.invoice_num,
            ai.invoice_date,
            ap.org_id,
            'Null Payment status flag' Reason
     FROM invs,
          ap_invoices_all ai,
          ap_payment_schedules_all ap
     WHERE (ap.payment_status_flag is null OR
            ai.payment_status_flag is null)
     AND   ai.validation_request_id is null
     AND   ap.invoice_id = ai.invoice_id
     AND   ap.checkrun_id is null
     AND   ai.invoice_id = invs.invoice_id
     UNION ALL
     SELECT ap.invoice_id,
            ap.invoice_num,
            ap.invoice_date,
            ap.org_id,
            ap.reason
     FROM (
            SELECT 'Wrong pay status flag for partial paid invoices' reason,
                   ai.invoice_id,
                   ai.invoice_num,
                   ai.invoice_date,
                   ai.org_id,
                   ai.invoice_amount,
                   ai.amount_paid,
                   nvl(ai.discount_amount_taken,0) disc_amt,
                   (SELECT ap_utilities_pkg.ap_round_currency(sum(aid.amount) *
                             nvl(ai.payment_cross_rate,1),ai.payment_currency_code)
                    FROM ap_invoice_distributions_all aid,
                         ap_invoice_lines_all ail
                    WHERE ail.invoice_id = ai.invoice_id
                    AND   aid.invoice_id = ai.invoice_id
                    AND   ail.line_number = aid.invoice_line_number
                    AND   aid.prepay_distribution_id is not null
                    AND   nvl(ail.invoice_includes_prepay_flag,'N')<>'Y') prepay_amt,
                   (SELECT sum(aip.amount) FROM ap_invoice_payments_all aip
                    WHERE aip.invoice_id = ai.invoice_id) pay_amt,
                   (SELECT sum(aps.amount_remaining) FROM ap_payment_schedules_all aps
                    WHERE aps.invoice_id = ai.invoice_id) amount_remain
            FROM invs,
                 ap_invoices_all ai
            WHERE ai.payment_status_flag in ('N','Y')
            AND   ai.cancelled_date is null
            AND   ai.validation_request_id is null
            AND   ai.invoice_id = invs.invoice_id
          ) ap
     WHERE nvl(ap.amount_remain,0) <> 0
     AND   nvl(ap.amount_paid,0) <> 0
     AND   (nvl(ap.prepay_amt,0) <> 0 OR
            nvl(ap.pay_amt,0) <> 0)
     UNION ALL
     SELECT ap.invoice_id,
            ap.invoice_num,
            ap.invoice_date,
            ap.org_id,
            ap.Reason
     FROM (
            SELECT 'Incorrect pay status flag for partial paid invoices' Reason,
                   ai.invoice_id,
                   ai.invoice_num,
                   ai.invoice_date,
                   aps.org_id,
                   aps.payment_num,
                   aps.amount_remaining,
                   aps.gross_amount,
                   aps.payment_status_flag,
                   (SELECT AP_UTILITIES_PKG.ap_round_currency(sum(aid.amount) *
                             nvl(ai.payment_cross_rate,1),ai.payment_currency_code)
                    FROM ap_invoice_distributions_all aid
                    WHERE aid.invoice_id = ai.invoice_id
                    AND   aid.line_type_lookup_code = 'AWT'
                    AND   aid.awt_invoice_payment_id is null) inv_awt_amt,
                   (SELECT sum(aps.gross_amount) FROM ap_payment_schedules_all aps
                    WHERE aps.invoice_id = ai.invoice_id) tot_gross_amt
            FROM invs,
                 ap_invoices_all ai,
                 ap_payment_schedules_all aps
            WHERE ai.invoice_id = aps.invoice_id
            AND   aps.amount_remaining <> 0
            AND   ai.cancelled_date is null
            AND   ai.validation_request_id is null
            AND   aps.checkrun_id is null
            AND   nvl(ai.historical_flag,'N')<>'Y'
            AND   ai.invoice_id = invs.invoice_id
          ) ap
     WHERE ap.gross_amount<>0
     AND   ap.tot_gross_amt<>0
     AND   ap.payment_status_flag <>
             decode(nvl(ap.amount_remaining,0),
               0, 'Y',
               (ap.gross_amount + (nvl(ap.inv_awt_amt,0) *
                 nvl(ap.gross_amount,0) / nvl(ap.tot_gross_amt,1))), 'N',
               'P')
     UNION ALL
     SELECT ai.invoice_id,
            ai.invoice_num,
            ai.invoice_date,
            ai.org_id,
            'Inc Amt Remn, paid for cancelled invs' Reason
     FROM invs,
          ap_invoices_all ai
     WHERE ai.cancelled_date is not null
     AND   (nvl(ai.amount_paid,0) <> 0 OR
           EXISTS (
             SELECT 1 FROM ap_payment_schedules_all aps
             WHERE aps.invoice_id = ai.invoice_id
             AND amount_remaining <> 0))
     AND   ai.validation_request_id is null
     AND   ai.invoice_id = invs.invoice_id
     UNION ALL
     SELECT  ai.invoice_id,
             ai.invoice_num,
             ai.invoice_date,
             ai.org_id,
             'Incorrect Gross Amount on Schedule'
     FROM invs,
          ap_invoices ai
     WHERE ai.invoice_id = invs.invoice_id
     AND   ((ai.pay_curr_invoice_amount <>
               ap_utilities_pkg.ap_round_currency((ai.invoice_amount - (
                 CASE
                   WHEN nvl(ai.net_of_retainage_flag, 'N') = 'N' THEN
                     nvl(abs(ap_invoices_utility_pkg.get_retained_total(
                               ai.invoice_id,
                               ai.org_id)),0)
                   ELSE 0
                 END)) * ai.payment_cross_rate,
                 ai.payment_currency_code)
             ) OR
             (ai.pay_curr_invoice_amount <> (
                SELECT sum(aps.gross_amount)
                FROM ap_payment_schedules_all aps
                WHERE aps.invoice_id = ai.invoice_id)))
     AND   ai.historical_flag is null
     AND   EXISTS (
             SELECT 1 FROM ap_payment_schedules_all aps
             WHERE aps.invoice_id = ai.invoice_id
             HAVING count(aps.invoice_id) = 1)
     AND   ai.cancelled_date is null
     AND   ai.validation_request_id is null     
     
     
SELECT X.*, X.ROWID
FROM ap_temp_data_driver_17942317 X    






     FROM (
            SELECT 'Incorrect Amt Paid' Reason,
                   ai.invoice_id,
                   ai.invoice_num,
                   ai.invoice_date,
                   ai.org_id,
                   ai.invoice_amount,
                   ai.amount_paid,
                   (SELECT ap_utilities_pkg.ap_round_currency(sum(aid.amount) *
                            nvl(ai.payment_cross_rate,1),ai.payment_currency_code)
                    FROM ap_invoice_distributions_all aid,
                         ap_invoice_lines_all ail
                    WHERE ail.invoice_id = ai.invoice_id
                    AND aid.invoice_id = ai.invoice_id
                    AND ail.line_number = aid.invoice_line_number
                    AND aid.prepay_distribution_id is not null
                    AND nvl(ail.invoice_includes_prepay_flag,'N')<>'Y') prepay_amt,
                   (SELECT sum(aip.amount) FROM ap_invoice_payments_all aip
                    WHERE aip.invoice_id = ai.invoice_id) pay_amt
            FROM invs,
                 ap_invoices_all ai
            WHERE ai.validation_request_id is null
            AND   ai.cancelled_date is null
            AND   ai.invoice_id = invs.invoice_id
          ) ap
     WHERE (nvl(ap.pay_amt,0)-nvl(ap.prepay_amt,0)) <> nvl(ap.amount_paid,0)
     
     
     
     WITH invs AS (
       SELECT /*+ materialize */ 12638092 invoice_id FROM dual
     )
     SELECT ap.*, (((ap.invoice_amount * ap.payment_cross_rate) - disc_amt +
              nvl(ap.awt_amt,0) + nvl(ap.retained_amt,0)) -
             (nvl(ap.pay_amt,0) - nvl(ap.prepay_amt,0))) PP
     FROM (
            SELECT /*+ ordered use_nl(ai) */
                   'Incorrect Amt Remaining' Reason,
                   ai.invoice_id,
                   ai.invoice_num,
                   ai.invoice_date,
                   ai.org_id,
                   ai.invoice_amount,
                   ai.amount_paid,
                   nvl(ai.discount_amount_taken,0) disc_amt,
                   nvl(ai.payment_cross_rate,1) payment_cross_rate,
                   (SELECT ap_utilities_pkg.ap_round_currency(sum(ail.amount) *
                             nvl(ai.payment_cross_rate,1),ai.payment_currency_code)
                    FROM ap_invoice_lines_all ail
                    WHERE ail.invoice_id = ai.invoice_id
                    AND ail.line_type_lookup_code = 'AWT') awt_amt,
                   (SELECT ap_utilities_pkg.ap_round_currency(sum(ail.retained_amount) *
                             nvl(ai.payment_cross_rate,1),ai.payment_currency_code)
                    FROM ap_invoice_lines_all ail
                    WHERE ail.invoice_id = ai.invoice_id
                    AND nvl(ai.net_of_retainage_flag,'N')<>'Y') retained_amt,
                   (SELECT ap_utilities_pkg.ap_round_currency(sum(aid.amount) *
                             nvl(ai.payment_cross_rate,1),ai.payment_currency_code)
                    FROM ap_invoice_distributions_all aid,
                         ap_invoice_lines_all ail
                    WHERE ail.invoice_id = ai.invoice_id
                    AND   aid.invoice_id = ai.invoice_id
                    AND   ail.line_number = aid.invoice_line_number
                    AND   aid.prepay_distribution_id is not null
                    AND   nvl(ail.invoice_includes_prepay_flag,'N')<>'Y') prepay_amt,
                   (SELECT sum(aip.amount) FROM ap_invoice_payments_all aip
                    WHERE aip.invoice_id = ai.invoice_id) pay_amt,
                   (SELECT /*+ no_unnest */ sum(amount_remaining)
                    FROM ap_payment_schedules_all aps
                    WHERE aps.invoice_id = ai.invoice_id) amount_remain
            FROM invs,
                 ap_invoices_all ai
            WHERE ai.validation_request_id is null
            AND   ai.cancelled_date is null
            AND   ai.invoice_id = invs.invoice_id
          ) ap
     WHERE (((ap.invoice_amount * ap.payment_cross_rate) - disc_amt +
              nvl(ap.awt_amt,0) + nvl(ap.retained_amt,0)) -
             (nvl(ap.pay_amt,0) - nvl(ap.prepay_amt,0))) <>
              nvl(ap.amount_remain,0)
              
              
              
SELECT /*+ no_unnest */ sum(amount_remaining)
                    FROM ap_payment_schedules_all aps
                    WHERE aps.invoice_id = 12638092              
                    
                    
/* inv_curr_gross_amount tiene que tener lo que te va quedando de la factura menos lo que 
pagan en ese schedule */                     
                    
select INV_CURR_GROSS_AMOUNT, x.*, x.rowid
from AP_PAYMENT_SCHEDULES_all x
where invoice_id in (12638092)
                    