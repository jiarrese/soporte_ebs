BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


select *
from BNE_LAYOUT_COLS
where last_update_date like sysdate


select *
from BNE_INTERFACE_COLS_b
where last_update_date like sysdate

select *
from all_objects
where object_name like 'BNE%'
and object_type = 'TABLE'

SELECT *
FROM BNE_LAYOUT_COLS