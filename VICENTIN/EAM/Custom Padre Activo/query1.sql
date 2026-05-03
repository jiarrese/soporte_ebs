BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;



xbol.oracle.apps.eam.workrequest.webui.XxWorkRequestDetailCOEx.processRequest

select *
from csi_item_instances

SELECT REPLACE (cii_parent.instance_number, CHR (13), '') PARENT_ASSET_NUMBER
from csi_item_instances           cii 
,mtl_serial_numbers           msn 
,mtl_object_genealogy         mog 
,mtl_serial_numbers           msn_parent 
,csi_item_instances           cii_parent 
where cii.instance_id              = '57104'              
and cii.inventory_item_id        = msn.inventory_item_id             
and cii.serial_number            = msn.serial_number                 
and msn.gen_object_id            = mog.object_id                (+)  
and mog.parent_object_id         = msn_parent.gen_object_id     (+)  
and mog.genealogy_type (+)       = 5                                 
and sysdate >= nvl (mog.start_date_active(+), sysdate)               
and sysdate <= nvl (mog.end_date_active(+), sysdate)                 
and msn_parent.inventory_item_id = cii_parent.inventory_item_id (+)  
and msn_parent.serial_number     = cii_parent.serial_number     (+)  
