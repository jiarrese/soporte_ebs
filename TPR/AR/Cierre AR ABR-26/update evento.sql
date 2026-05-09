BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 896);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


select *
from fnd_concurrent_requests
where request_id = 217019105

select trx_number, customer_trx_id, CT_REFERENCE
from ra_customer_trx_all
where customer_trx_id in (select *
from ar_receivable_applications_all ara
where ara.cash_receipt_id = &cash_receipt_id
and ara.posting_control_id = -3
and ara.status = 'APP'
and ara.applied_customer_trx_id > 0
and ara.application_ref_num is NULL
and exists
(select 1 from xla_events xe
where xe.event_id = ara.event_id
and xe.PROCESS_STATUS_CODE = 'I'))
and CT_REFERENCE is not null;


select x.*, x.rowid
from ar_receivable_applications_all x
where cash_receipt_id = &cash_receipt_id
and posting_control_id = -3
and application_ref_num is NULL
and exists
(select 1 from xla_events xe
where xe.event_id = x.event_id
and xe.PROCESS_STATUS_CODE = 'I')

35000001310410


select x.application_ref_num, x.rowid
from ar_receivable_applications_all x
where receivable_application_id = 18041057


where org_id = 896
and application_ref_num is not NULL


SELECT distinct cr.cash_Receipt_id , cr.PAY_FROM_CUSTOMER,
cr.CUSTOMER_SITE_USE_ID ,ard.source_id, ard.source_table
FROM ar_Cash_Receipts cr,ar_cash_receipt_history crh,ar_Distributions ard ,xla_events xe
WHERE cr.cash_Receipt_id = crh.cash_Receipt_id
and cr.cash_receipt_id = decode(&l_cash_receipt_id,0,cr.cash_receipt_id,&l_cash_receipt_id)
and cr.PAY_FROM_CUSTOMER is not null
and cr.CUSTOMER_SITE_USE_ID is not null
--and crh.gl_Date between &l_start_gl_date and &l_end_gl_date
and crh.posting_control_id = -3
and crh.event_id is not null
and crh.cash_receipt_history_id = ard.source_id
and ard.source_Table = 'CRH'
and ard.third_party_id is null
and ard.third_party_sub_id is null
and crh.event_id = xe.event_id
and xe.event_Status_code = 'U'
and xe.process_Status_Code = 'I'
UNION
SELECT distinct cr.cash_Receipt_id ,cr.PAY_FROM_CUSTOMER ,
cr.CUSTOMER_SITE_USE_ID ,ard.source_id, ard.source_table
FROM ar_Cash_Receipts cr,ar_Receivable_applications ra,ar_Distributions ard ,xla_events xe
WHERE cr.cash_Receipt_id = ra.cash_Receipt_id
and cr.cash_receipt_id = decode(&l_cash_receipt_id,0,cr.cash_receipt_id,&l_cash_receipt_id)
and cr.PAY_FROM_CUSTOMER is not null
and cr.CUSTOMER_SITE_USE_ID is not null
--and ra.gl_Date between &l_start_gl_date and &l_end_gl_date
and ra.posting_control_id = -3
and ra.event_id is not null
and ra.receivable_application_id = ard.source_id
and ard.source_Table = 'RA'
and ard.third_party_id is null
and ard.third_party_sub_id is null
and ra.event_id = xe.event_id
and xe.event_Status_code = 'U'
and xe.process_Status_Code = 'I' ;


	

select 
xlt.transaction_number RCT_Number,
xlt.source_id_int_1 Cash_Receipt_Id,
xe.event_id,
xe.event_date,
xlt.entity_code,
xe.event_type_code, 
xlt.entity_id,
xae.ae_header_id,
xae.ae_line_num,
xae.ENCODED_MSG
from xla_accounting_errors xae, xla_transaction_entities_upg xlt, xla_events xe
where xe.application_id = 222
and xe.process_status_code = 'I'
and xe.event_date between to_date('01-ABR-2026','DD-MON-YYYY') and to_date('30-ABR-2026','DD-MON-YYYY')
and xlt.ledger_id = 7001
and xlt.security_id_int_1 = 896
and xae.event_id = xe.event_id
and xlt.entity_id = xe.entity_id
and xlt.entity_code = 'RECEIPTS'
order by xe.event_date asc


select *
from xla.xla_ae_headers
where EVENT_ID in (
133419494,
133423206
)
--and gl_transfer_date is null
order by 1
/

select x.rowid,x.*--ae_header_id, gl_sl_link_id, accounting_class_code, code_combination_id, currency_conversion_rate, unrounded_accounted_dr, unrounded_accounted_cr, accounted_dr, accounted_cr, accounting_date
from xla_ae_lines x
where ae_header_id in (
205444211,
205444213
)
order by 1, 2
/


update xla_ae_lines
set currency_conversion_rate = round(currency_conversion_rate,5)
where gl_sl_link_id in (
543535291,
543535294
)


update xla_ae_lines
set unrounded_accounted_dr = accounted_dr
where gl_sl_link_id in (
543535291,
543535292
)
/

update xla_ae_lines
set unrounded_accounted_cr = accounted_cr
where gl_sl_link_id in (

)
/

/
update xla_ae_headers
set accounting_entry_status_code = 'F'
where ae_header_id in (
205444211,
205444213
)
/

update xla_events
set event_status_code = 'P',
    process_status_code = 'P'
where EVENT_ID in (
133419494
)
/

Transferir , crear por las dudas ok todo
Asiento esta en la contabilidad: 



select *  from xla_events
where EVENT_ID in (
132947104
)

select * from all_tab_columns where table_name = 'AR_DFS_IMPACT' AND COLUMN_NAME = 'POSTING_CONTROL_ID' ;

select POSTING_CONTROL_ID, EVENT_ID, X.ROWID, postable_flag
from AR_CASH_RECEIPT_HISTORY_ALL X 
where cash_receipt_id = 18195141


132947104

select POSTING_CONTROL_ID, EVENT_ID, X.ROWID 
from AR_RECEIVABLE_APPLICATIONS_ALL X
where cash_receipt_id = 18317804


SELECT *
FROM AR_DFS_IMPACT


select POSTING_CONTROL_ID, EVENT_ID, X.ROWID, postable_flag
from AR_CASH_RECEIPT_HISTORY_ALL X
WHERE EVENT_ID IS NOT NULL
AND POSTING_CONTROL_ID != -3
--ORDER BY CREATED_DATE DESC

SELECT x.*, x.rowid
FROM XLA_EVENTS x
WHERE EVENT_ID  =132947104

1223501

2038842	


select *
from AR_POSTING_CONTROL
where created_by = 6545


where request_id = 215721226


xla_accounting_pub_pkg.Rebuild_Posting_Control_ID


SELECT xeh.entity_id,
       xeh.ae_header_id,
       xeh.accounting_entry_status_code,
       xeh.accounting_entry_type_code,
       xeh.description,
       xel.ae_line_num,
       --xel.displayed_line_num,
       xel.accounting_class_code,
       xel.accounted_dr,
       xel.accounted_cr,
       xel.entered_dr,
       xel.entered_cr,
       xel.currency_code
FROM   xla_ae_headers xeh
JOIN   xla_ae_lines xel ON xel.ae_header_id = xeh.ae_header_id
WHERE  xeh.ae_header_id IN (205444211, 205444213)
ORDER BY xeh.ae_header_id, xel.ae_line_num;


SELECT *
FROM   xla_accounting_errors
WHERE  ae_header_id IN (205444211, 205444213)
ORDER BY creation_date DESC;

-- Ver los valores del balancing segment por CCID involucrado
SELECT gcc.code_combination_id,
       gcc.segment1,  -- ajustá según cuál sea tu balancing segment
       gcc.segment2,
       gcc.segment3,
       gcc.concatenated_segments
FROM   gl_code_combinations_kfv gcc
WHERE  gcc.code_combination_id IN (50840, 49523, 51634, 50829);


SELECT ledger_id, name, bal_seg_value_option_code,
       enable_budgetary_control_flag,
       complete_flag
FROM   gl_ledgers
WHERE  ledger_id = 8001;


-- Ver aplicaciones del recibo
SELECT ara.applied_payment_schedule_id,
       ara.amount_applied,
       ara.amount_applied_from,
       ara.apply_date,
       ara.status,
       ara.receivables_trx_id,
       aps.amount_due_remaining,
       aps.invoice_currency_code
FROM   ar_receivable_applications_all ara
JOIN   ar_payment_schedules_all aps 
       ON aps.payment_schedule_id = ara.payment_schedule_id
WHERE  ara.cash_receipt_id = (
         18317804
       )
AND    ara.status IN ('APP','UNAPP','UNID')
ORDER BY ara.apply_date;


SELECT acr.receipt_number,
       acr.amount,
       acr.currency_code,
       aps.amount_due_remaining,
       aps.status
FROM   ar_cash_receipts_all acr
JOIN   ar_payment_schedules_all aps 
       ON aps.cash_receipt_id = acr.cash_receipt_id
WHERE  acr.cash_receipt_id = 18317804


SELECT ara.receivable_application_id,
       ara.cash_receipt_id,
       ara.amount_applied,
       ara.amount_applied_from,
       ara.apply_date,
       ara.status,
       ara.application_type,
       ara.receivables_trx_id,
       ara.reversal_gl_date,
       ara.confirmed_flag,
       ara.posting_control_id,
       ara.gl_date,
       ara.creation_date,
       ara.created_by
FROM   ar_receivable_applications_all ara
WHERE  ara.cash_receipt_id = (
         18317804
       )
ORDER BY ara.creation_date, ara.receivable_application_id;


SELECT xe.event_id,
       xe.event_type_code,
       xe.event_status_code,
       xe.process_status_code,
       xe.event_date,
       xe.on_hold_flag
FROM   xla_events xe
JOIN   xla_transaction_entities xte ON xte.entity_id = xe.entity_id
WHERE  xte.entity_id = 129049109
ORDER BY xe.event_id;

SELECT art.name,
       art.type,
       --art.gl_account_ccid,
       art.org_id
FROM   ar_receivables_trx_all art
WHERE  art.receivables_trx_id = 4684;


-- Buscar entidad y eventos por cash_receipt_id
SELECT xte.entity_id,
       xte.source_id_int_1,
       xe.event_id,
       xe.event_type_code,
       xe.event_status_code,
       xe.process_status_code,
       xe.event_date,
       xe.on_hold_flag
FROM   xla_transaction_entities xte
JOIN   xla_events xe ON xe.entity_id = xte.entity_id
--WHERE  xte.application_id = 222
AND    xte.source_id_int_1 = 18317804  -- cash_receipt_id
ORDER BY xe.event_id;

SELECT art.name,
       art.type,
       art.org_id,
       art.code_combination_id
FROM   ar_receivables_trx_all art
WHERE  art.receivables_trx_id = 4684;

-- Buscar entidad por ae_header_id conocidos
SELECT xte.entity_id,
       xte.entity_code,
       xte.source_id_int_1,
       xte.source_id_int_2,
       xte.application_id,
       xe.event_id,
       xe.event_type_code,
       xe.event_status_code,
       xe.process_status_code,
       xe.event_date,
       xe.on_hold_flag
FROM   xla_ae_headers xah
JOIN   xla_transaction_entities xte ON xte.entity_id = xah.entity_id
JOIN   xla_events xe ON xe.entity_id = xte.entity_id
WHERE  xah.ae_header_id IN (205444211,
205444213
)
ORDER BY xe.event_id;

SELECT --xdl.event_id,
--       xdl.line_num,
       xdl.accounting_class_code,
       xdl.entered_dr,
       xdl.entered_cr,
       xdl.accounted_dr,
       xdl.accounted_cr,
       xdl.currency_code,
       xdl.code_combination_id
FROM   xla_ae_lines xdl
JOIN   xla_ae_headers xdh ON xdh.ae_header_id = xdl.ae_header_id
WHERE  xdh.event_id = 133423206
ORDER BY xdl.ae_header_id--, xdl.line_num;

SELECT xdh.ae_header_id,
       xdh.ledger_id,
       xdh.accounting_entry_status_code,
       xdh.accounting_entry_type_code,
       xdh.balance_type_code
FROM   xla_ae_headers xdh
WHERE  xdh.event_id = 133423206;


SELECT xdl.ae_header_id,
       xdl.ae_line_num,
       xdl.accounting_class_code,
       xdl.entered_dr,
       xdl.entered_cr,
       xdl.accounted_dr,
       xdl.accounted_cr,
       xdl.currency_code,
       xdl.code_combination_id,
       xdl.displayed_line_number
FROM   xla_ae_lines xdl
WHERE  xdl.ae_header_id IN (205444215, 205444216)
ORDER BY xdl.ae_header_id, xdl.ae_line_num;


-- Verificar antes
SELECT ae_header_id, ledger_id, accounting_entry_status_code
FROM   xla_ae_headers
WHERE  ae_header_id IN (205444215, 205444216);

SELECT event_id, event_status_code, process_status_code
FROM   xla_events
WHERE  event_id = 133423206;

-- PARCHE - ejecutar en orden
-- 1. Finalizar los ae_headers
UPDATE xla_ae_headers
SET    accounting_entry_status_code = 'F',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  ae_header_id IN (205444215, 205444216)
AND    accounting_entry_status_code = 'D';

-- 2. Marcar el evento como procesado
UPDATE xla_events
SET    event_status_code = 'P',
       process_status_code = 'P',
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  event_id = 133423206
AND    event_status_code = 'U';

COMMIT;

SELECT accounting_error_id,
       ae_header_id,
       ae_line_num,
       encoded_msg
FROM   xla_accounting_errors
WHERE  event_id = 133423206;


SELECT xah.ae_header_id,
       xah.ledger_id,
       xah.event_id,
       xah.accounting_entry_status_code,
       xah.gl_transfer_status_code
       --xah.je_header_id
FROM   xla_ae_headers xah
WHERE  xah.entity_id = 129049109
ORDER BY xah.event_id, xah.ae_header_id;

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
WHERE  xal.ae_header_id = 205444213
ORDER BY xal.ae_line_num;


-- Verificar antes
SELECT accounted_cr, unrounded_accounted_cr
FROM   xla_ae_lines
WHERE  ae_header_id = 205444213
AND    ae_line_num = 4;


UPDATE xla_ae_lines
SET    accounted_cr = 0.01,
       unrounded_accounted_cr = 0.005037,
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  ae_header_id = 205444213
AND    ae_line_num = 4
AND    accounting_class_code = 'UNAPP'
AND    accounted_cr = 0;

COMMIT;


UPDATE xla_ae_lines
SET    accounted_cr = 0.01,
       unrounded_accounted_cr = 0.005037,
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  ae_header_id = 205444213
AND    ae_line_num = 4
AND    accounting_class_code = 'UNAPP'
AND    accounted_cr = 0;

COMMIT;

SELECT xal.ae_line_num,
       xal.accounting_class_code,
       xal.accounted_dr,
       xal.accounted_cr,
       xal.unrounded_accounted_dr,
       xal.unrounded_accounted_cr
FROM   xla_ae_lines xal
WHERE  xal.ae_header_id = 205444213
ORDER BY xal.ae_line_num;


SELECT xab.ae_header_id,
       xab.ledger_id,
       xab.accounting_entry_status_code,
       xab.gl_transfer_status_code,
       xab.completion_acct_seq_value
FROM   xla_ae_headers xab
WHERE  xab.ae_header_id = 205444213;


-- Ver si hay registros en la tabla de transferencia pendiente
SELECT *
FROM   gl_interface
WHERE  reference21 = '205444213'
OR     reference22 = '205444213'
AND    rownum < 10;

SELECT ae_header_id,
       SUM(accounted_dr) total_dr,
       SUM(accounted_cr) total_cr,
       SUM(accounted_dr) - SUM(accounted_cr) diferencia
FROM   xla_ae_lines
WHERE  ae_header_id = 205444213
GROUP BY ae_header_id;


UPDATE xla_ae_lines
SET    accounted_dr = 0.04,
       unrounded_accounted_dr = 0.04,
       last_update_date = SYSDATE,
       last_updated_by = 6545
WHERE  ae_header_id = 205444213
AND    ae_line_num = 2
AND    accounting_class_code = 'EXCHANGE_GAIN_LOSS';

COMMIT;

SELECT SUM(accounted_dr) total_dr,
       SUM(accounted_cr) total_cr,
       SUM(accounted_dr) - SUM(accounted_cr) diferencia
FROM   xla_ae_lines
WHERE  ae_header_id = 205444213;


SELECT ae_line_num,
       accounting_class_code,
       accounted_dr,
       accounted_cr,
       entered_dr,
       entered_cr,
       currency_code
FROM   xla_ae_lines
WHERE  ae_header_id = 205444213
ORDER BY ae_line_num;

SELECT gil.status,
       gil.ledger_id,
       gil.currency_code,
       gil.entered_dr,
       gil.entered_cr,
       gil.accounted_dr,
       gil.accounted_cr,
       gil.reference10,
       gil.je_batch_name
FROM   gl_interface gil
WHERE  gil.je_batch_name LIKE '%5518844%'
OR     gil.je_batch_name LIKE '%5518845%'
OR     gil.je_batch_name LIKE '%5518846%';


SELECT gjb.je_batch_id,
       gjb.name,
       gjb.status,
       gjb.creation_date
FROM   gl_je_batches gjb
WHERE  gjb.name LIKE '%5518844%'
OR     gjb.name LIKE '%5518845%'
OR     gjb.name LIKE '%5518846%';


SELECT *
FROM   xla_transfer_ledger_opts
WHERE  ledger_id IN (7001, 8001);


SELECT xah.ae_header_id,
       xah.ledger_id,
       xah.event_id,
       xah.accounting_entry_status_code,
       xah.gl_transfer_status_code,
       xah.description
FROM   xla_ae_headers xah
WHERE  xah.entity_id = 129049109
ORDER BY xah.ae_header_id;


SELECT ae_line_num,
       accounting_class_code,
       accounted_dr,
       accounted_cr,
       entered_dr,
       entered_cr,
       currency_code
FROM   xla_ae_lines
WHERE  ae_header_id = 205444211
ORDER BY ae_line_num;

SELECT xal.ae_line_num,
       xal.accounting_class_code,
       xal.accounted_dr,
       xal.accounted_cr,
       xal.entered_dr,
       xal.entered_cr,
       xal.currency_code
FROM   xla_ae_headers xah
JOIN   xla_ae_lines xal ON xal.ae_header_id = xah.ae_header_id
WHERE  xah.ledger_id = 8001
AND    xah.gl_transfer_status_code = 'Y'
AND    xah.event_id != 133419494
AND    rownum <= 20
ORDER BY xah.ae_header_id, xal.ae_line_num;


SELECT xal.*
FROM   xla_ae_lines xal
WHERE  xal.ae_header_id = 205444211
AND    xal.accounting_class_code = 'BALANCE'
ORDER BY xal.ae_line_num;


SELECT MAX(gl_sl_link_id) 
FROM xla_ae_lines 
WHERE ae_header_id = 205444213;

SELECT code_combination_id, concatenated_segments 
FROM gl_code_combinations_kfv 
WHERE code_combination_id = 52247;


INSERT INTO xla_ae_lines (
    AE_HEADER_ID, AE_LINE_NUM, APPLICATION_ID, CODE_COMBINATION_ID,
    GL_TRANSFER_MODE_CODE, GL_SL_LINK_ID, ACCOUNTING_CLASS_CODE,
    PARTY_ID, PARTY_SITE_ID, PARTY_TYPE_CODE,
    ENTERED_DR, ENTERED_CR, ACCOUNTED_DR, ACCOUNTED_CR,
    DESCRIPTION, CURRENCY_CODE,
    CURRENCY_CONVERSION_DATE, CURRENCY_CONVERSION_RATE, CURRENCY_CONVERSION_TYPE,
    CONTROL_BALANCE_FLAG, ANALYTICAL_BALANCE_FLAG,
    GL_SL_LINK_TABLE, DISPLAYED_LINE_NUMBER,
    CREATION_DATE, CREATED_BY, LAST_UPDATE_DATE, LAST_UPDATED_BY,
    LAST_UPDATE_LOGIN, PROGRAM_UPDATE_DATE, PROGRAM_APPLICATION_ID,
    PROGRAM_ID, REQUEST_ID,
    UNROUNDED_ACCOUNTED_DR, UNROUNDED_ACCOUNTED_CR,
    GAIN_OR_LOSS_FLAG, UNROUNDED_ENTERED_DR, UNROUNDED_ENTERED_CR,
    MPA_ACCRUAL_ENTRY_FLAG, ACCOUNTING_DATE, LEDGER_ID
)
VALUES (
    205444213, 5, 222, 52247,
    'D', 543535300, 'BALANCE',
    89179, 170016, 'C',
    42.8, NULL, 42.8, NULL,
    'Línea de Balance de Divisa', 'USD',
    '23/04/2026', 1, 'User',
    NULL, NULL,
    'XLAJEL', 5,
    SYSDATE, 6545, SYSDATE, 6545,
    228004935, SYSDATE, 602,
    188153, 217019148,
    42.8, NULL,
    'N', 42.8, NULL,
    'N', '23/04/2026', 8001
);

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
)
VALUES (
    205444213, 6, 222, 52247,
    'D', 543535301, 'BALANCE',
    89179, 170016, 'C',
    NULL, 58942.49, NULL, 42.81,
    'Línea de Balance de Divisa', 'PES',
    NULL, NULL,
    'XLAJEL', 7,
    SYSDATE, 6545, SYSDATE, 6545,
    228004935, SYSDATE, 602,
    188153, 217019148,
    NULL, 42.81,
    'N', NULL, 58942.49,
    'N', '23/04/2026', 8001
);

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
)
VALUES (
    205444213, 7, 222, 52247,
    'D', 543535302, 'BALANCE',
    89179, 170016, 'C',
    6.89, NULL, 0.01, NULL,
    'Línea de Balance de Divisa', 'PES',
    NULL, NULL,
    'XLAJEL', 6,
    SYSDATE, 6545, SYSDATE, 6545,
    228004935, SYSDATE, 602,
    188153, 217019148,
    0.005037, NULL,
    'N', 6.89, NULL,
    'N', '23/04/2026', 8001
);

COMMIT;


SELECT currency_code,
       SUM(accounted_dr) total_dr,
       SUM(accounted_cr) total_cr,
       SUM(accounted_dr) - SUM(accounted_cr) diferencia
FROM   xla_ae_lines
WHERE  ae_header_id = 205444213
GROUP BY currency_code
ORDER BY currency_code;


	

SELECT 
b.receipt_number RCT_Number,
a.cash_receipt_id Cash_Receipt_Id, 
a.event_id,  
a.gl_date,
a.cash_receipt_history_id,
a.postable_flag, 
a.amount, 
a.acctd_amount,  
a.gl_posted_date, 
a.posting_control_id,
to_char(a.last_update_date, 'DD-MON-YYYY HH24:MI:SS') last_update_date, 
to_char(a.creation_date, 'DD-MON-YYYY HH24:MI:SS') creation_date,
a.rowid 
FROM AR_CASH_RECEIPT_HISTORY_ALL a, AR_CASH_RECEIPTS_ALL b
WHERE 1=1
--and a.posting_control_id = -3
and receipt_number = '7894111'
AND a.gl_date between to_date('01-ABR-2026','DD-MON-YYYY') and to_date('30-ABR-2026','DD-MON-YYYY')
AND a.postable_flag = 'Y'
AND b.cash_receipt_id(+) = a.cash_receipt_id
AND NVL(a.org_id, -99) = 896
order by a.cash_receipt_id  asc, a.gl_date


SELECT 
cr.receipt_number RCT_Number,
ra.cash_receipt_id Cash_Receipt_Id, 
ra.event_id,
ra.receivable_application_id,  
ra.applied_customer_trx_id,
ra.application_type, 
ra.status, 
ra.amount_applied, 
ra.acctd_amount_applied_from, 
ra.acctd_amount_applied_to, 
ra.gl_date,
ra.gl_posted_date, 
ra.posting_control_id,
to_char(ra.last_update_date, 'DD-MON-YYYY HH24:MI:SS') last_update_date,
to_char(ra.creation_date, 'DD-MON-YYYY HH24:MI:SS') creation_date,
ra.rowid
FROM AR_RECEIVABLE_APPLICATIONS_ALL RA, ar_cash_receipts_all cr
WHERE ra.cash_receipt_id = cr.cash_receipt_id
AND ra.posting_control_id = -3
AND ra.application_type = 'CASH'
AND ra.gl_date between to_date('01-ABR-2026','DD-MON-YYYY') and to_date('30-ABR-2026','DD-MON-YYYY')
AND NVL(ra.postable, 'Y') = 'Y'
AND NVL(ra.org_id, -99) = 896
order by ra.cash_receipt_id asc, ra.gl_date


select *
from xla_events
where event_id in (
133419494,
133423206
)

4/5/2026