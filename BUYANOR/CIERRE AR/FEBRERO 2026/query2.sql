select x.*, x.rowid
from xla.xla_ae_headers x
where EVENT_ID in ( 
133082852
--133087051
)
--and gl_transfer_date is null
order by 1
/

select X.*, X.ROWID--ae_header_id, gl_sl_link_id, accounting_class_code, code_combination_id, currency_conversion_rate, unrounded_accounted_dr, unrounded_accounted_cr, accounted_dr, accounted_cr, accounting_date
from xla_ae_lines X
where ae_header_id in (
205340621,
205340622
)
order by 1, 2
/


update xla_ae_lines
set currency_conversion_rate = round(currency_conversion_rate,5)
where gl_sl_link_id in (
542224066,
542224067,
542224069,
542224070
)


update xla_ae_lines
set unrounded_accounted_dr = accounted_dr
where gl_sl_link_id in (
542224066
)
/

update xla_ae_lines
set unrounded_accounted_cr = accounted_cr
where gl_sl_link_id in (
542224067,
542224068,
542224070
)
/

/
update xla_ae_headers
set accounting_entry_status_code = 'F'
where ae_header_id in (
205322564,
205323911
)
/

update xla_events
set event_status_code = 'P',
    process_status_code = 'P'
where EVENT_ID in (
133082852
)
/


select *
from xla_events
where EVENT_ID in (
133082852)


update ar_receivable_applications_all
set posting_control_id = '9999999',
      gl_posted_date = TO_DATE('01-DEC-2020', 'DD-MON-YYYY')
where receivable_application_id in (10608279, 10608280)



select x.*, x.rowid
from ar_receivable_applications_all x
where cash_receipt_id = 18230084


select x.*, x.rowid
from xla_events x
where EVENT_ID in (
133082852,
133087051
)