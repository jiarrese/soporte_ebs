BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


SELECT ool.line_id, ool.line_number||'.'||ool.shipment_number linea,
       ool.ordered_quantity, ool.order_quantity_uom,
       ool.shipped_quantity, ool.flow_status_code,
       ool.ship_tolerance_below, ool.ship_tolerance_above,
       wdd.requested_quantity, wdd.requested_quantity_uom,
       wdd.shipped_quantity  wdd_shipped,
       wdd.src_requested_quantity, wdd.src_requested_quantity_uom,
       wdd.oe_interfaced_flag, wdd.inv_interfaced_flag
FROM   wsh_delivery_details wdd, oe_order_lines_all ool
WHERE  wdd.delivery_detail_id = 24798571
AND    ool.line_id = wdd.source_line_id;


SELECT inv_convert.inv_um_convert(msi.inventory_item_id, 5, 0.00096,
         '<requested_quantity_uom>', '<order_quantity_uom>', NULL, NULL) conv
FROM   mtl_system_items_b msi
WHERE  msi.segment1 = 'PH0106' AND msi.organization_id = 2060;


SELECT uom_code, unit_of_measure, uom_class, base_uom_flag, disable_date
FROM   mtl_units_of_measure
WHERE  uom_code IN ('Bot','PAL');

SELECT msi.inventory_item_id, msi.primary_uom_code
FROM   mtl_system_items_b msi
WHERE  msi.segment1 = 'PH0106' AND msi.organization_id = 2060;

-- intra-clase (estándar e item-específica)
SELECT inventory_item_id, uom_code, uom_class, conversion_rate, disable_date, last_update_date, last_updated_by
FROM   mtl_uom_conversions
WHERE  uom_code IN ('Bot','PAL') AND inventory_item_id IN (0, 4116998);

-- inter-clase
SELECT from_uom_code, to_uom_code, conversion_rate, disable_date, last_update_date, last_updated_by
FROM   mtl_uom_class_conversions
WHERE  inventory_item_id = 4116998;

SELECT wdd.move_order_line_id, wdd.picked_quantity, wdd.subinventory, wdd.locator_id,
       mmt.transaction_id, mmt.transaction_date, mmt.transaction_type_id,
       mmt.transaction_quantity, mmt.transaction_uom,
       mmt.subinventory_code, mmt.transfer_subinventory
FROM   wsh_delivery_details wdd, mtl_material_transactions mmt
WHERE  wdd.delivery_detail_id = 24798571
AND    mmt.move_order_line_id(+) = wdd.move_order_line_id;

-- historia del split
SELECT line_id, line_number||'.'||shipment_number linea, ordered_quantity,
       order_quantity_uom, shipped_quantity, flow_status_code, split_from_line_id, creation_date
FROM   oe_order_lines_all
WHERE  header_id = (SELECT header_id FROM oe_order_lines_all WHERE line_id = 47417031)
AND    line_number = 2;

SELECT wdd.delivery_detail_id, wdd.source_header_number, wdd.source_line_number,
       wdd.requested_quantity, wdd.requested_quantity_uom,
       wdd.src_requested_quantity, wdd.src_requested_quantity_uom, wdd.released_status
FROM   wsh_delivery_details wdd
WHERE  wdd.source_code = 'OE'
AND    wdd.requested_quantity_uom <> wdd.src_requested_quantity_uom
AND    wdd.requested_quantity < 0.01
AND    NVL(wdd.oe_interfaced_flag,'N') = 'N'
AND    wdd.released_status NOT IN ('D');