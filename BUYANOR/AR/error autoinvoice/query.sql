select x.*, x.rowid
from ra_interface_lines_all x
where batch_source_name = 'NC FCE A-0041 IMP'


--reference_line_id       269698604 se quita para que ingrese la NC

269706978
269706957
269706963
269706970
269706977


    
select *
from ar_customers
where customer_id = 3204031




select *
from ra_interface_lines_all
where org_id  = 824 
and interface_line_attribute1 = '12702'


bill 230287
ship 230342


select *
from ar_customers
where customer_id = 3204031

SELECT *
FROM HZ_CUST_ACCOUNTS
WHERE CUST_ACCOUNT_ID = 3204031

select x.*, x.rowid
from hz_cust_site_uses_all x
--where location = '17001868' -- REFERENCIA DE SUCURSAL, DEJAR SOLO UN BILL Y UN SHIP ACTIVO
where cust_acct_site_id = 230342

