BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


SELECT reservation_id, organization_id, subinventory_code, 
       locator_id, reservation_quantity, demand_source_line_id
FROM inv.mtl_reservations
WHERE inventory_item_id = 502204
AND organization_id = 1748;


select 

SELECT ooh.order_number, ool.line_id, ool.flow_status_code,
       ool.shipping_quantity, ool.subinventory
FROM oe_order_headers_all ooh, oe_order_lines_all ool
WHERE ooh.header_id = ool.header_id
AND ooh.order_number = &nro_pedido
and ool.line_id = 47404731;

SELECT ool.line_id, ool.inventory_item_id, ool.ship_from_org_id,
       ool.subinventory, ool.flow_status_code,
       ool.ordered_quantity, ool.open_flag,
       ool.schedule_ship_date, ool.request_date
FROM oe_order_lines_all ool
WHERE ool.line_id = 47404731;


-- 1) Reserva de esa línea puntual
SELECT r.subinventory_code, r.locator_id, r.reservation_quantity,
       r.organization_id
FROM inv.mtl_reservations r
WHERE r.demand_source_line_id = 47404731;

-- 2) Atributos del ítem en la org 1748
SELECT pick_components_flag, mtl_transactions_enabled_flag,
       customer_order_enabled_flag, item_type
FROM mtl_system_items_b
WHERE inventory_item_id = 502204
AND organization_id = 1748;

-- 3) Stock real por subinventario para ese ítem en la org 1748
SELECT subinventory_code, SUM(transaction_quantity) qty
FROM mtl_onhand_quantities_detail
WHERE organization_id = 1748
AND inventory_item_id = 502204
GROUP BY subinventory_code;


SELECT delivery_detail_id, released_status, source_line_id,
       requested_quantity, shipped_quantity, subinventory,
       inventory_item_id, organization_id, container_flag,
       delivery_id, oe_interfaced_flag
FROM wsh_delivery_details
WHERE source_line_id = 47404731;


SELECT h.order_hold_id, h.hold_id, hd.name, h.line_id
FROM oe_hold_sources h, oe_lookups hd
WHERE h.line_id = 47404731
AND h.released_flag = 'N';



SELECT delivery_detail_id, released_status, source_line_id,
       requested_quantity, shipped_quantity, subinventory,
       inventory_item_id, organization_id, container_flag,
       oe_interfaced_flag, move_order_line_id
FROM wsh_delivery_details
WHERE source_line_id = 47404731;


SELECT wda.delivery_id, wdd.released_status, wdd.delivery_detail_id
FROM wsh_delivery_details wdd, wsh_delivery_assignments wda
WHERE wdd.source_line_id = 47404731
AND wdd.delivery_detail_id = wda.delivery_detail_id (+);


-- 1) ¿El ítem tiene control de lote? Si el lote recibido en agosto tiene 
--    fecha de expiración o status que lo excluye de picking
SELECT lot_control_code
FROM mtl_system_items_b
WHERE inventory_item_id = 502204
AND organization_id = 1748;

-- Si lot_control_code = 2 (controlado por lote), revisar:
SELECT lot_number, expiration_date, status_id, origination_date
FROM mtl_lot_numbers
WHERE inventory_item_id = 502204
AND organization_id = 1748;

-- 2) ¿El ítem tiene lista restringida de subinventarios que no incluya BTA,
--    aunque físicamente el stock esté ahí?
SELECT restrict_subinventories_code
FROM mtl_system_items_b
WHERE inventory_item_id = 502204
AND organization_id = 1748;

-- Si restrict_subinventories_code = 1 (restringido), revisar la lista:
SELECT *
FROM mtl_item_sub_inventories
WHERE inventory_item_id = 502204
AND organization_id = 1748;

SELECT restrict_locators_code, location_control_code
FROM mtl_system_items_b
WHERE inventory_item_id = 502204
AND organization_id = 1748;

-- Buscar el/los concurrent requests de Pick Release que tocaron esta línea
SELECT request_id, request_date, phase_code, status_code, actual_completion_date
FROM fnd_concurrent_requests
WHERE concurrent_program_id = (
    SELECT concurrent_program_id FROM fnd_concurrent_programs_vl
    WHERE user_concurrent_program_name = 'Generación de Lista de Selección'
)
AND request_date BETWEEN TO_DATE('01/06/2026','DD/MM/YYYY') AND SYSDATE
ORDER BY request_date DESC;


-- 1) Hold específico en esta línea (nunca lo confirmamos)
SELECT h.hold_id, hd.name, h.line_id, h.released_flag
FROM oe_hold_sources h, oe_lookups hd
WHERE h.line_id = 47404731
AND h.released_flag = 'N';

-- 2) Reservas de OTRAS líneas/pedidos contra el mismo stock en BTA
--    (por si el disponible neto ya está comprometido por otra demanda,
--    aunque el on-hand total muestre 2233)
SELECT demand_source_line_id, reservation_quantity, subinventory_code
FROM inv.mtl_reservations
WHERE inventory_item_id = 502204
AND organization_id = 1748;


-- 1) Serial control (por si el ítem lo tiene y no hay seriales disponibles/asignables)
SELECT serial_number_control_code
FROM mtl_system_items_b
WHERE inventory_item_id = 502204
AND organization_id = 1748;

-- 2) Si BTA está marcado como reservable a nivel subinventario
SELECT reservable_type
FROM mtl_secondary_inventories
WHERE secondary_inventory_name = 'BTA'
AND organization_id = 1748;

-- 3) Si quedó un Move Order colgado en estado Pendiente para este delivery detail
--    (a veces existe aunque move_order_line_id en wsh_delivery_details quedó null)
SELECT h.request_number, l.line_id, l.line_status, l.quantity, l.quantity_delivered
FROM mtl_txn_request_headers h, mtl_txn_request_lines l
WHERE h.header_id = l.header_id
AND l.inventory_item_id = 502204
AND l.organization_id = 1748
AND h.header_id IN (
    SELECT header_id FROM mtl_txn_request_lines
    WHERE txn_source_line_id = 47404731
);

SELECT ool.order_quantity_uom, msi.primary_uom_code
FROM oe_order_lines_all ool, mtl_system_items_b msi
WHERE ool.line_id = 47404731
AND msi.inventory_item_id = ool.inventory_item_id
AND msi.organization_id = ool.ship_from_org_id;