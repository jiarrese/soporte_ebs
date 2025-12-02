select *
from xla.xla_ae_headers
where EVENT_ID in (
132946538
)
--and gl_transfer_date is null
order by 1
/

select ae_header_id, gl_sl_link_id, accounting_class_code, code_combination_id, currency_conversion_rate, unrounded_accounted_dr, unrounded_accounted_cr, accounted_dr, accounted_cr, accounting_date
from xla_ae_lines
where ae_header_id in (
204980148,
204980149
)
order by 1, 2
/


update xla_ae_lines
set currency_conversion_rate = round(currency_conversion_rate,5)
where gl_sl_link_id in (
541366149,
541366151,
541366152
)


update xla_ae_lines
set unrounded_accounted_dr = accounted_dr
where gl_sl_link_id in (
541366149,
541366150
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
204980148,
204980149
)
/

update xla_events
set event_status_code = 'P',
    process_status_code = 'P'
where EVENT_ID in (
132946538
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
where cash_receipt_id = 18195141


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