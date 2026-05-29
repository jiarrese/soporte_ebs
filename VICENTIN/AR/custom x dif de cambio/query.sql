BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


XX_AR_RECPROV_PK


select *
from ra_customer_trx_all
where trx_number = 'A-0059-00035814'


select *
from ra_customer_trx_lines_all
where customer_trx_id = 4660785

select *
from ar_memo_lines
where memo_line_id = 1023


XX_AR_DIF_CBIO_PK


select *
from xx_ar_cust_trx_lines_all
order by creation_date desc


SELECT global_attribute_category,
       global_attribute1,
       global_attribute2,
       global_attribute3       
FROM   ra_customer_trx_lines_all
WHERE  customer_trx_id = 4660785
ORDER BY line_type, line_number;


select *
from XX_AR_CUST_TRX_LINES_ALL