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


/* setear el attribute4*/ 

--update (
select x.*, x.rowid
from wip_eam_work_requests x
WHERE MAINTENANCE_OBJECT_ID = 23433
and attribute4 = 'ORGANIZACION PLANTAS SAN LOREN'
--) set attribute4 = 'ORGANIZACION PLANTAS SAN LOREN'
 
order by 2

where work_request_number = 38891


15800

select *
from csi_item_instances 
WHERE INSTANCE_NUMBER in (
'TE-ALM-CRR-CTCSC4',        --TE-ALM-CLD-CELDA 4
'PP-EXT-TNQ-DECANTADOR',    --PP-EXT-LGC-EXTRACCION
'PR-AGR-PLM-924K2'          --ORGANIZACION PLANTAS SAN LOREN
)


select *
from csi_item_instances 
WHERE INSTANCE_NUMBER = 'PP-EXT-LGC-EXTRACCION'


select x.*, x.rowid
from wip_eam_work_requests x
WHERE organization_id = 1745 


ARE-EDI-LGC-PATGTOCOM