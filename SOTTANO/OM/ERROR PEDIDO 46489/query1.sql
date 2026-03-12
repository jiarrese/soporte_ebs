BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 2401);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


SELECT demand_source_line_id, reservation_id, 
       primary_reservation_quantity, supply_source_type_id,
       demand_source_type_id
FROM mtl_reservations
WHERE inventory_item_id = (
    SELECT inventory_item_id FROM mtl_system_items_b 
    WHERE segment1 = 'VFW20MAMB0434' AND rownum = 1
);

SELECT wdd.delivery_detail_id,
       wdd.released_status,
       wdd.move_order_line_id,
       wdd.picked_quantity,
       wdd.requested_quantity,
       wdd.source_line_id
FROM wsh_delivery_details wdd
WHERE wdd.source_line_id = 47022736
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
WHERE mmt.trx_source_line_id = 47022736
ORDER BY mmt.transaction_date DESC;


-- Verificar antes de borrar
SELECT * FROM mtl_reservations 
WHERE reservation_id = 29043770;

-- Eliminar la reserva huérfana
DELETE FROM mtl_reservations 
WHERE reservation_id = 29043770;

COMMIT;