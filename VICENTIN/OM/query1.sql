BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


SELECT demand_source_line_id, reservation_id, 
       primary_reservation_quantity, supply_source_type_id,
       demand_source_type_id
FROM mtl_reservations
WHERE inventory_item_id = (
    SELECT inventory_item_id FROM mtl_system_items_b 
    WHERE segment1 = 'FR0649' AND rownum = 1
);

SELECT wdd.delivery_detail_id,
       wdd.released_status,
       wdd.move_order_line_id,
       wdd.picked_quantity,
       wdd.requested_quantity,
       wdd.source_line_id
FROM wsh_delivery_details wdd
WHERE wdd.source_line_id in (
33504820,
33504854,
33509740,
33509863
)
AND wdd.source_code = 'OE';



SELECT mmt.transaction_id,
       mmt.transaction_type_id,
       mmt.transaction_quantity,
       mmt.transaction_date,
       mmt.subinventory_code,
       mmt.trx_source_line_id,
       mtt.transaction_type_name
FROM mtl_material_transactions mmt
JOIN mtl_transaction_types mtt 
  ON mmt.transaction_type_id = mtt.transaction_type_id
WHERE mmt.trx_source_line_id in (
33504820,
33504854,
33509740,
33509863
)
ORDER BY mmt.transaction_date DESC;


-- Verificar antes de borrar
SELECT * FROM mtl_reservations 
WHERE reservation_id in (
21502833,
21502845,
21509472,
21509484,
21502842,
21502854,
21509481,
21509493
);

-- Eliminar la reserva huérfana
DELETE FROM mtl_reservations 
WHERE reservation_id in (
21502833,
21502845,
21509472,
21509484,
21502842,
21502854,
21509481,
21509493
);

COMMIT;


SELECT * FROM mtl_reservations
where inventory_item_id = (select inventory_item_id from mtl_system_items where segment1 = 'FR0649' AND organization_id = (
select organization_id from mtl_parameters where organization_code = 'VRF'))



select *--sum (transaction_quantity)
from mtl_onhand_quantities
where inventory_item_id = (select inventory_item_id from mtl_system_items where segment1 = 'FR0649' AND organization_id = (
select organization_id from mtl_parameters where organization_code = 'VRF'))
and subinventory_code = 'VRF'
--and create_transaction_id = 126104008

order by creation_Date desc

SET DEFINE OFF;
Insert into APPS.MTL_ONHAND_QUANTITIES
   (INVENTORY_ITEM_ID, ORGANIZATION_ID, DATE_RECEIVED, LAST_UPDATE_DATE, LAST_UPDATED_BY, 
    CREATION_DATE, CREATED_BY, LAST_UPDATE_LOGIN, TRANSACTION_QUANTITY, SUBINVENTORY_CODE, 
    CREATE_TRANSACTION_ID, UPDATE_TRANSACTION_ID, LOT_NUMBER, ORIG_DATE_RECEIVED, COST_GROUP_ID, 
    CONTAINERIZED_FLAG, SECONDARY_UOM_CODE, SECONDARY_TRANSACTION_QUANTITY)
 Values
   (4049518, 1818, TO_DATE('13/3/2024 15:13:36', 'DD/MM/YYYY HH24:MI:SS'), TO_DATE('13/3/2024 15:14:39', 'DD/MM/YYYY HH24:MI:SS'), 4533, 
    TO_DATE('13/3/2024 15:14:39', 'DD/MM/YYYY HH24:MI:SS'), 4533, 4533, 234, 'VRF', 
    126104008, 126104008, 'F1', TO_DATE('13/3/2024 15:13:36', 'DD/MM/YYYY HH24:MI:SS'), 130035, 
    2, 'Lt', 3159);
COMMIT;
