BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 896);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


select *
from ra_customer_trx_all
where customer_trx_id = 10074521

select *
from ra_cust_trx_types_all
where cust_trx_type_id = 3142



select *
from ar_payment_schedules_all
where customer_trx_id = 10074521


SELECT DESCRIPTION --INTO v_tipo_comprob 
		FROM FND_FLEX_VALUES_VL 
		WHERE (FLEX_VALUE_SET_ID = 1017261) --XX_AP_TIPO_DOC_VENTAS_RG3685
		AND FLEX_VALUE = (SELECT ATTRIBUTE7 FROM ra_cust_trx_types WHERE cust_trx_type_id = :tipo_id) ;