BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 164);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


select *
from ap_invoices_all
where invoice_id = 12627096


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
 WHERE (CHECK_ID = 9210250) AND (ORG_ID = 164)
 
 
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
where invoice_id = 12627096           


select *
from ap_checks_all
where check_id = 9210249


           
select x.*, x.rowid
from AP_INVOICE_PAYMENTS_all x
where invoice_id in (12627096, 12627451)           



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