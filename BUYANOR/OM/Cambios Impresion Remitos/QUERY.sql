BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;



select mtl.description, mtltl.description
from mtl_system_items_b mtl
join MTL_SYSTEM_ITEMS_FVL mtltl on mtltl.inventory_item_id = mtl.inventory_item_id and mtltl.organization_id  = mtl.organization_id
where mtl.segment1 like 'PA0465%'



select description
from MTL_SYSTEM_ITEMS_FVL
where segment1 = 'PA0465';