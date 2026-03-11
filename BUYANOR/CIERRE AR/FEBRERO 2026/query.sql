

Select distinct crh.cash_receipt_id cash_receipt_id, crh.cash_receipt_history_id cash_receipt_history_id,
cr.org_id org_id,crh.trx_date trx_date, crh.gl_date gl_date, crh.status status,
crh.current_record_flag current_record_flag, crh.event_id event_id, crh.prv_stat_cash_receipt_hist_id
From ar_cash_receipts_all cr, ar_cash_receipt_history_all crh
Where cr.cash_receipt_id = crh.cash_receipt_id
And cr.cash_receipt_id = decode(&l_cr_id,0,cr.cash_receipt_id,&l_cr_id)
--And crh.gl_date between &l_gl_start_date and &l_gl_end_date
And crh.status = 'CLEARED'
And crh.trx_date < (Select crh_in.trx_date
From ar_cash_receipt_history_all crh_in
Where crh_in.cash_receipt_id = crh.cash_receipt_id
And crh_in.cash_receipt_history_id = crh.prv_stat_cash_receipt_hist_id
And crh_in.status = 'REMITTED'
)
Order By crh.cash_receipt_id, crh.cash_receipt_history_id;


select * from all_tab_columns where table_name = 'AR_DFS_IMPACT' AND COLUMN_NAME = 'POSTING_CONTROL_ID' ;


select *
from AR_DFS_IMPACT


drop table AR_DFS_IMPACT ;


select x.*, x.rowid
from ar_cash_receipt_history_all x
where cash_receipt_id = 18230084


select cra.cash_receipt_id, cra.receipt_number, crh.event_id, crh.gl_date, crh.cash_receipt_history_id, cra.org_id
from ar_cash_receipts_all cra, ar_cash_Receipt_history_all crh
where cra.cash_receipt_id = crh.cash_receipt_id
and crh.posting_control_id = -3
and nvl (crh.postable_flag ,'Y') = 'Y'
--and crh.gl_date BETWEEN l_start_gl_date AND l_end_gl_date
and cra.cash_receipt_id = 18230084
and crh.event_id IS NOT NULL
and NOT EXISTS (SELECT 1
FROM xla_events xe
WHERE xe.application_id = 222
AND xe.event_id = crh.event_id
AND xe.event_status_code <> 'P')
union
select cra.cash_receipt_id, cra.receipt_number, ra.event_id, ra.gl_date, ra.receivable_application_id, cra.org_id
from ar_cash_receipts_all cra, ar_receivable_applications_all ra
where cra.cash_receipt_id = ra.cash_receipt_id
and nvl (ra.postable ,'Y') = 'Y'
and ra.posting_control_id = -3
--and ra.gl_date BETWEEN '&start_gl_date' AND '&end_gl_date'
and cra.cash_receipt_id = 18230084
and ra.event_id IS not NULL
and ra.application_type = 'CASH'
and NOT EXISTS (SELECT 1
FROM xla_events xe
WHERE xe.application_id = 222
AND xe.event_id = ra.event_id
AND xe.event_status_code <> 'P')
union
select cra.cash_receipt_id, cra.receipt_number, mcd.event_id, mcd.gl_date, mcd.misc_cash_distribution_id, cra.org_id
from ar_cash_receipts_all cra, ar_misc_cash_distributions_all mcd
where cra.cash_receipt_id = mcd.cash_receipt_id
and mcd.posting_control_id = -3
--and mcd.gl_date BETWEEN '&start_gl_date' AND '&end_gl_date'
and cra.cash_receipt_id = 18230084
and mcd.event_id IS not NULL
and NOT EXISTS (SELECT 1
FROM xla_events xe
WHERE xe.application_id = 222
AND xe.event_id = mcd.event_id
AND xe.event_status_code <> 'P');




select *
from ar_misc_cash_distributions_all

SELECT *
FROM ar_dfs_impact


select x.*, x.rowid
from AR_RECEIVABLE_APPLICATIONS_ALL x
where cash_receipt_id = 18230084


