

select pov.vendor_name, exp.awt_type_code, exp.exemption_start_date, exp.exemption_end_date
from jl_zz_ap_supp_awt_types exp
join po_vendors pov on exp.vendor_id = pov.vendor_id
where awt_type_code = 'RET_IB_SF'
and exemption_rate is not null
and (exemption_start_date <= trunc(sysdate) and nvl(exemption_end_date, trunc(sysdate)) >= trunc(sysdate))
order by  1 asc