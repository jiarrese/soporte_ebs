BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,55827,7004);  -- AR   
END;

/* SE CAMBIA EL CAMPO INV_INTERFACED_FLAG DE P A Y */

select x.*, x.rowid
from  wsh_delivery_details x
where delivery_detail_id in (
--22834282, 
--22834283
22631264,
22631265
)