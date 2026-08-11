


select *
from ra_interface_lines_all
where org_id  = 824 
and interface_line_attribute1 = '99631'


bill 1249738
ship 1249738


select *
from ar_customers
where customer_id = 1249738

SELECT *
FROM HZ_CUST_ACCOUNTS
WHERE CUST_ACCOUNT_ID = 1249738

select x.*, x.rowid
from hz_cust_site_uses_all x
where location = '17000004' -- REFERENCIA DE SUCURSAL, DEJAR SOLO UN BILL Y UN SHIP ACTIVO

where cust_acct_site_id = 149202


select *
from hz_cust_acct_sites_all
where cust_acct_site_id = 149202