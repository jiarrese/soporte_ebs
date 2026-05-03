BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


SELECT lookup_code,
       meaning,
       description,
       enabled_flag,
       start_date_active,
       end_date_active
FROM   fnd_lookup_values
WHERE  lookup_type = 'WIP_EAM_WORK_REQUEST_STATUS'
AND    language     = 'ESA'   -- o 'E' según tu NLS
ORDER  BY lookup_code;



select *
from mfg_lookups
where lookup_type = 'WIP_EAM_WORK_REQ_STATUS'


