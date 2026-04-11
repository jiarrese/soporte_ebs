select *
from xla_ae_lines 
where ledger_id = 3005
and accounting_class_code = 'CASH_CLEARING'
order by creation_date desc

select *
from gl_code_combinations
where segment2 = '30202032'

where code_combination_id in  (4511, 4591, 1827580)

select *
from xla.xla_transaction_entities
where source_id_int_1  in (9228803, 9228802); -- ID de la transaccion o pago o entidad que sea


select *
from xla_events
where entity_id in (129015500, 129015498);


select *
from xla.xla_ae_headers
where EVENT_ID in (
133378142,
133381751,
133378140,
133381322
)
--and gl_transfer_date is null
order by 1
/

select x.*, x.rowid--ae_header_id, gl_sl_link_id, accounting_class_code, code_combination_id, currency_conversion_rate, unrounded_accounted_dr, unrounded_accounted_cr, accounted_dr, accounted_cr, accounting_date
from xla_ae_lines x
where ae_header_id in (
205336583,
205336584,
205336585,
205336586,
205331444,
205331965,
205334671,
205335255
)
order by 1, 2
/


update xla_ae_lines
set currency_conversion_rate = round(currency_conversion_rate,5)
where gl_sl_link_id in (
543180158,
543180159,
543180160,
543180161,
543180162,
543180163,
543180164,
543180165,
543180166,
543180167,
543180168,
543180169,
543180170,
543180171,
543180172,
543180173,
543180174,
543180175,
543180176,
543180177,
543180178,
543180179,
543180180,
543180181,
543180182,
543180183,
543180184,
543180185
)


update xla_ae_lines
set unrounded_accounted_dr = accounted_dr
where gl_sl_link_id in (
543180164,
543180165,
543180181
)
/

update xla_ae_lines
set unrounded_accounted_cr = accounted_cr
where gl_sl_link_id in (
543180182,
543180167,
543180168,
543180169,
543180181
)
/

/
update xla_ae_headers
set accounting_entry_status_code = 'F'
where ae_header_id in (
205336583,
205336584,
205336585,
205336586
)
/

update xla_events
set event_status_code = 'P',
    process_status_code = 'P'
where EVENT_ID in (
133378142,
133381751
)
/


select *
from ce_bank_accounts
where bank_account_name like 'SUPERV%JUV%'



SELECT *
FROM ALL_OBJECTS
WHERE OBJECT_NAME LIKE '%GL%LINES%'

SELECT X.*, X.ROWID
FROM GL_JE_LINES X
WHERE JE_HEADER_ID in (62367081)
order by JE_HEADER_ID, je_line_num

859570.78		627.49
100730.95		73.53
51571.19		37.65



	205331965 Pagos PES
	205331444 Pagos PES

SELECT X.*, X.ROWID
FROM GL_JE_headers X
WHERE JE_HEADER_ID = 62367081


100824.08 

72.59


13.16
72.51
727.7



