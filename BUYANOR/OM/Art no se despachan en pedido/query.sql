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



-- 1) Estado de las líneas del pedido para ese ítem
SELECT ool.line_id, ool.inventory_item_id, ool.flow_status_code,
       ool.subinventory, ool.ship_from_org_id, ool.open_flag,
       ool.ordered_quantity, ool.shipped_quantity, ool.invoiced_quantity
FROM oe_order_lines_all ool, oe_order_headers_all ooh
WHERE ooh.header_id = ool.header_id
AND ooh.order_number = 100530
AND ool.inventory_item_id = (
    SELECT inventory_item_id FROM mtl_system_items_b
    WHERE segment1 = 'PH10166' AND organization_id = &org_id
);

-- 2) Delivery detail de la línea pendiente (una vez identificado el line_id)
SELECT delivery_detail_id, released_status, source_line_id,
       requested_quantity, shipped_quantity, subinventory,
       oe_interfaced_flag, move_order_line_id
FROM wsh_delivery_details
WHERE source_line_id = &line_id_pendiente;

-- 3) Reserva
SELECT subinventory_code, locator_id, reservation_quantity
FROM inv.mtl_reservations
WHERE demand_source_line_id = &line_id_pendiente;


-- Stock físico con status de material, no solo cantidad bruta
SELECT *
FROM mtl_onhand_quantities_detail ohd,
     mtl_material_statuses_vl ms
WHERE ohd.organization_id = 1748
AND ohd.inventory_item_id = 502185
AND ohd.status_id = ms.status_id (+);


SELECT atp_flag, atp_components_flag, atp_rule_id
FROM mtl_system_items_b
WHERE inventory_item_id = 502185
AND organization_id = 1748;


select min(name), max(name)
from  WSH_NEW_DELIVERIES_V 
where  organization_id = 1748
and last_updated_by = 6545
and status_code = 'OP'
and last_update_date like sysdate 


-- 1) ¿La organización 1748 tiene WMS habilitado?
SELECT wms_enabled_flag
FROM mtl_parameters
WHERE organization_id = 1748;

-- 2) Si es 'Y', el subinventario de staging (BTA) necesita un locator default.
--    Verificar si BTA tiene locators definidos y si alguno está marcado como default de staging
SELECT inventory_location_id, subinventory_code, segment1, disable_date
FROM mtl_item_locations
WHERE subinventory_code = 'BTA'
AND organization_id = 1748;


WSH_PICK_LIST.RELEASE_BATCH


CURSOR c_get_backordered_details(l_batch_id NUMBER) IS


SELECT wdd.delivery_detail_id, wda.delivery_id
FROM   wsh_delivery_details wdd,
       wsh_delivery_assignments_v wda,
       wsh_new_deliveries wnd
WHERE  wdd.batch_id = l_batch_id
AND    wdd.delivery_detail_id = wda.delivery_detail_id
AND    wdd.released_status = 'B'
AND    wdd.replenishment_status IS NULL          -- <-- ACÁ
AND    wda.delivery_id = wnd.delivery_id(+);


SELECT delivery_detail_id, released_status, replenishment_status, batch_id
FROM wsh_delivery_details
WHERE delivery_detail_id IN (24799326);


SELECT wdd.delivery_detail_id, wdd.source_line_id, wdd.released_status,
       wdd.requested_quantity, wdd.shipped_quantity, wdd.subinventory,
       wdd.inventory_item_id, wdd.organization_id, wdd.oe_interfaced_flag,
       wdd.move_order_line_id,
       ool.line_id, ool.flow_status_code, ool.subinventory AS line_subinv,
       ooh.order_number
FROM wsh_delivery_details wdd,
     oe_order_lines_all ool,
     oe_order_headers_all ooh
WHERE wdd.delivery_detail_id = 24799326
AND wdd.source_line_id = ool.line_id
AND ool.header_id = ooh.header_id;


SELECT delivery_detail_id, released_status, requested_quantity,
       creation_date, last_update_date
FROM wsh_delivery_details
WHERE source_line_id = 47409681
ORDER BY creation_date;

SELECT *--rule_id, name, sale_order_only, existing_rsvs_only_flag
FROM wsh_picking_rules
WHERE name = 'BTA';


WSH_PR_CRITERIA.Get_Lines


-- 1) Reservable a nivel de subinventario BTA (no a nivel ítem, que ya vimos)
SELECT reservable_type
FROM mtl_secondary_inventories
WHERE secondary_inventory_name = 'BTA'
AND organization_id = 1748;

-- 2) Status del ítem en la org (activo/inactivo, transacciones habilitadas)
SELECT inventory_item_status_code, mtl_transactions_enabled_flag,
       purchasing_item_flag, positive_measurement_error
FROM mtl_system_items_b
WHERE inventory_item_id = 502185
AND organization_id = 1748;


-- 1) Valor del profile a nivel sitio/responsabilidad
SELECT profile_option_name, profile_option_value
FROM fnd_profile_options_vl pov, fnd_profile_option_values pv
WHERE pov.profile_option_id = pv.profile_option_id
AND pov.profile_option_name = 'WSH_HONOR_PICK_FROM'
AND pv.level_id = 10001; -- site level

-- 2) El batch más reciente generado para tu línea puntual, y su pick_from_subinventory
SELECT batch_id, pick_from_subinventory, pick_from_locator_id,
       existing_rsvs_only_flag, backorders_only_flag
FROM wsh_picking_batches
WHERE delivery_detail_id = 24799326
ORDER BY creation_date DESC;

SELECT we.exception_id, we.creation_date, we.delivery_detail_id,
       we.exception_name, wetl.description
FROM wsh_exceptions we,
     wsh_exception_definitions_tl wetl
WHERE we.exception_definition_id = wetl.exception_definition_id (+)
AND we.delivery_detail_id IN (24799326, 24794570)
ORDER BY we.creation_date DESC;

SELECT *
FROM wsh_exceptions
WHERE delivery_detail_id = 24799326
ORDER BY creation_date DESC
FETCH FIRST 5 ROWS ONLY;

SELECT column_name
FROM all_tab_columns
WHERE table_name = 'WSH_EXCEPTIONS'
ORDER BY column_id;


SELECT exception_id, creation_date, exception_name, message, error_message,
       delivery_detail_id, status, severity, batch_id
FROM wsh_exceptions
WHERE delivery_detail_id IN (24799326, 24794570)
ORDER BY creation_date DESC;


SELECT exception_id, creation_date, exception_name, message, error_message,
       delivery_detail_id, inventory_item_id, status, severity
FROM wsh_exceptions
WHERE inventory_item_id = 502185
ORDER BY creation_date DESC
FETCH FIRST 20 ROWS ONLY;

-- Demanda total abierta (todas las líneas pendientes) para el ítem en la org
SELECT SUM(ool.ordered_quantity - NVL(ool.shipped_quantity,0)) AS demanda_abierta
FROM oe_order_lines_all ool
WHERE ool.inventory_item_id = 502185
AND ool.ship_from_org_id = 1748
AND ool.flow_status_code = 'AWAITING_SHIPPING'
AND ool.open_flag = 'Y';

-- Disponible neto real (on-hand menos reservas ya comprometidas de OTRAS líneas)
SELECT SUM(transaction_quantity) AS onhand_bta
FROM mtl_onhand_quantities_detail
WHERE organization_id = 1748
AND inventory_item_id = 502185
AND subinventory_code = 'BTA';


SELECT ooh.order_number,
       ool.line_id,
       ool.ordered_quantity,
       NVL(ool.shipped_quantity,0) AS ya_despachado,
       ool.ordered_quantity - NVL(ool.shipped_quantity,0) AS pendiente,
       ool.schedule_ship_date,
       ool.request_date,
       ool.creation_date AS linea_creada,
       ool.shipment_priority_code,
       ROUND(SYSDATE - ool.request_date) AS dias_vencido
FROM oe_order_lines_all ool, oe_order_headers_all ooh
WHERE ool.header_id = ooh.header_id
AND ool.inventory_item_id = 502185
AND ool.ship_from_org_id = 1748
AND ool.flow_status_code = 'AWAITING_SHIPPING'
AND ool.open_flag = 'Y'
ORDER BY ool.request_date ASC;

SELECT *
FROM fnd_concurrent_requests
WHERE concurrent_program_id = (
    SELECT concurrent_program_id FROM fnd_concurrent_programs_vl
    WHERE user_concurrent_program_name = 'Generación de Lista de Selección - SRS'
)
AND request_date >= TRUNC(SYSDATE)
ORDER BY request_date DESC
FETCH FIRST 20 ROWS ONLY;



-- 1) Disponible AHORA MISMO, justo antes de tu intento
SELECT SUM(transaction_quantity) AS onhand_bta_ahora
FROM mtl_onhand_quantities_detail
WHERE organization_id = 1748
AND inventory_item_id = 502185
AND subinventory_code = 'BTA';

-- 2) ¿Qué pasó con la línea?
SELECT x.rowid, delivery_detail_id, released_status, requested_quantity, last_update_date, subinventory
FROM wsh_delivery_details x
WHERE source_line_id = 47409681
ORDER BY creation_date DESC
FETCH FIRST 1 ROWS ONLY;

-- 3) Excepción nueva, si la hay
SELECT *--exception_id, creation_date, message
FROM wsh_exceptions
WHERE inventory_item_id = 502185
ORDER BY creation_date DESC
FETCH FIRST 3 ROWS ONLY;


-- Todas las reservas activas para este ítem en BTA, sin filtrar por línea
SELECT reservation_id, demand_source_line_id, demand_source_type_id,
       subinventory_code, locator_id, reservation_quantity,
       requirement_date, creation_date
FROM inv.mtl_reservations
WHERE inventory_item_id = 502185
AND organization_id = 1748
ORDER BY creation_date DESC;


SELECT *
FROM mtl_item_sub_defaults
WHERE inventory_item_id = 502185
AND organization_id = 1748;


SELECT line_id, subinventory, preferred_grade, ship_from_org_id,
       attribute1, attribute2, attribute3, attribute4, attribute5
FROM oe_order_lines_all
WHERE line_id = 47409681;


-- 1) ¿Hay algún registro MMTT asociado a esta línea/move order?
SELECT *
FROM mtl_material_transactions_temp mmtt
WHERE mmtt.inventory_item_id = 502185
AND mmtt.organization_id = 1748;


-- 2) Reservas duplicadas para la línea (el patrón descrito: split de pedido dejó
--    una reserva extra con cantidad ya "vista" en otro lado)
SELECT reservation_id, demand_source_line_id, primary_reservation_quantity,
       detailed_quantity, creation_date, last_update_date
FROM inv.mtl_reservations
WHERE inventory_item_id = 502185
AND organization_id = 1748
AND demand_source_line_id IN (
    SELECT line_id FROM oe_order_lines_all
    WHERE inventory_item_id = 502185
    AND ship_from_org_id = 1748
);


-- Move orders (no solo de pick release) para el ítem, en cualquier estado,
-- que puedan estar reteniendo cantidad sin liberarla
SELECT mth.header_id, mth.request_number, mth.move_order_type, mth.date_completed,
       mtl.line_id, mtl.line_status, mtl.quantity, mtl.quantity_delivered,
       mtl.subinventory
FROM mtl_txn_request_headers mth, mtl_txn_request_lines mtl
WHERE mtl.header_id = mth.header_id
AND mtl.inventory_item_id = 502185
AND mtl.organization_id = 1748
AND mth.date_completed IS NULL  -- no completados: podrían estar "colgados"
ORDER BY mth.creation_date DESC;

SELECT column_name
FROM all_tab_columns
WHERE table_name = 'MTL_TXN_REQUEST_HEADERS'
AND column_name LIKE '%DATE%'
ORDER BY column_id;


SELECT column_name
FROM all_tab_columns
WHERE table_name = 'MTL_TXN_REQUEST_HEADERS'
AND (column_name LIKE '%STATUS%' OR column_name LIKE '%HEADER%')
ORDER BY column_id;


SELECT mth.header_id, mth.request_number, mth.move_order_type,
       mth.header_status, mth.status_date,
       mtl.line_id, mtl.line_status, mtl.quantity, mtl.quantity_delivered,
       mtl.subinventory
FROM mtl_txn_request_headers mth, mtl_txn_request_lines mtl
WHERE mtl.header_id = mth.header_id
AND mtl.inventory_item_id = 502185
AND mtl.organization_id = 1748
ORDER BY mth.creation_date DESC;

SELECT mth.header_id, mth.request_number, mth.move_order_type,
       mth.header_status, mth.status_date,
       mtl.line_id, mtl.line_status, mtl.quantity, mtl.quantity_delivered
FROM mtl_txn_request_headers mth, mtl_txn_request_lines mtl
WHERE mtl.header_id = mth.header_id
AND mtl.inventory_item_id = 502185
AND mtl.organization_id = 1748
ORDER BY mth.creation_date DESC;


SELECT mth.header_id, mth.request_number, mth.header_status, mth.status_date,
       mtl.line_id, mtl.line_status, mtl.quantity, mtl.quantity_delivered
FROM mtl_txn_request_headers mth, mtl_txn_request_lines mtl
WHERE mtl.header_id = mth.header_id
AND mtl.inventory_item_id = 502185
AND mtl.organization_id = 1748
AND mth.header_status <> 7
ORDER BY mth.creation_date DESC;


SELECT mth.header_id, mth.request_number, mth.header_status,
       mtl.line_id, mtl.line_status, mtl.quantity, mtl.quantity_delivered,
       (mtl.quantity - mtl.quantity_delivered) AS pendiente
FROM mtl_txn_request_headers mth, mtl_txn_request_lines mtl
WHERE mtl.header_id = mth.header_id
AND mtl.inventory_item_id = 502185
AND mtl.organization_id = 1748
AND NVL(mtl.quantity,0) <> NVL(mtl.quantity_delivered,0)
ORDER BY mth.creation_date DESC;


SELECT *
FROM org_acct_periods
WHERE organization_id = 1748
ORDER BY period_start_date DESC
FETCH FIRST 6 ROWS ONLY;


SELECT ool.line_id, ool.schedule_ship_date, ool.request_date,
       ooh.order_number
FROM oe_order_lines_all ool, oe_order_headers_all ooh
WHERE ool.line_id = 47409681
AND ool.header_id = ooh.header_id;

SELECT exception_id, creation_date, exception_name, message, error_message,
       delivery_detail_id, inventory_item_id, status, severity
FROM wsh_exceptions
WHERE inventory_item_id = 502185
ORDER BY creation_date DESC
FETCH FIRST 20 ROWS ONLY;


SELECT delivery_detail_id, date_scheduled, released_status, source_line_id
FROM wsh_delivery_details
WHERE source_line_id = 47409681
ORDER BY creation_date DESC
FETCH FIRST 1 ROWS ONLY;

Inv_Move_Order_Pub.Create_Move_Order_Lines

INV_PICK_RELEASE_PVT

SELECT name, type, line, text
FROM all_source
WHERE text LIKE '%CLEAR_BACKORDER_CACHE%'
AND owner IN ('APPS','INV','WSH')
ORDER BY name, type, line;



BEGIN
   inv_pick_release_pvt.clear_backorder_cache;
END;
/



-- 1) Ubicar la estructura del Key Flexfield "Sales Order" (aplication_id de INV = 401)
SELECT ffs.id_flex_code, ffs.id_flex_num, ffs.application_id,
       ffs.id_flex_structure_code, ffs.id_flex_structure_name
FROM fnd_id_flex_structures_vl ffs
WHERE ffs.id_flex_code = 'MKTS'  -- código estándar del Sales Order KFF en INV
ORDER BY ffs.id_flex_num;

-- 2) Ver los segmentos definidos y su orden (segment_num)
SELECT ffs.id_flex_structure_name, ffseg.segment_name, ffseg.segment_num,
       ffseg.application_column_name, ffseg.enabled_flag
FROM fnd_id_flex_segments ffseg, fnd_id_flex_structures_vl ffs
WHERE ffseg.id_flex_code = 'MKTS'
AND ffseg.id_flex_num = ffs.id_flex_num
AND ffseg.application_id = ffs.application_id
ORDER BY ffs.id_flex_structure_name, ffseg.segment_num;


SELECT id_flex_code, id_flex_num, application_id, id_flex_structure_name
FROM fnd_id_flex_structures_vl
WHERE UPPER(id_flex_structure_name) LIKE '%SALES ORDER%'
OR UPPER(id_flex_structure_name) LIKE '%PEDIDO%';


SELECT sid, serial#, username, module, program
FROM v$session
WHERE username = 'JARRESE'  -- o tu usuario de aplicación
ORDER BY logon_time DESC;


SELECT *
FROM mtl_system_items_b
WHERE inventory_item_id = 502185
AND organization_id = 1748;


SELECT *
FROM oe_order_lines_all
WHERE line_id = 47409681;

SELECT lookup_code, meaning, description
FROM fnd_lookup_values
WHERE lookup_type = 'MTL_DUAL_UOM_CONTROL'
AND language = 'US'
ORDER BY lookup_code;

SELECT msi.inventory_item_id, msi.segment1, msi.description,
       msi.dual_uom_control, msi.secondary_uom_code,
       msi.dual_uom_deviation_high, msi.dual_uom_deviation_low,
       msi.tracking_quantity_ind
FROM mtl_system_items_b msi
WHERE msi.organization_id = 1748
AND msi.secondary_uom_code IS NOT NULL
AND (UPPER(msi.description) LIKE '%ALGODON%' 
     OR UPPER(msi.description) LIKE '%HIDROFILO%'
     OR msi.segment1 LIKE 'PH1%')
ORDER BY msi.dual_uom_control, msi.segment1;


-- 1) Estado real de las líneas del move order
SELECT mtl.line_id, mtl.line_status, mtl.quantity, mtl.quantity_detailed,
       mtl.quantity_delivered, mtl.date_required, mtl.inventory_item_id
FROM mtl_txn_request_lines mtl
WHERE mtl.header_id = (
    SELECT header_id FROM mtl_txn_request_headers
    WHERE request_number = '14356695'
);

-- 2) ¿Hay transacciones pendientes en MMTT atadas a estas líneas?
SELECT mmtt.*, mmtt.rowid
FROM mtl_material_transactions_temp mmtt
WHERE mmtt.move_order_line_id IN (
    SELECT line_id FROM mtl_txn_request_lines
    WHERE header_id = (
        SELECT header_id FROM mtl_txn_request_headers
        WHERE request_number = '14356695'
    )
);

select *
from oe_order_headers
where header_id = 10056197

SELECT wdd.delivery_detail_id, wdd.source_line_id, wdd.released_status,
       wdd.move_order_line_id
FROM wsh_delivery_details wdd
WHERE wdd.move_order_line_id IN (
    SELECT line_id FROM mtl_txn_request_lines
    WHERE header_id = (
        SELECT header_id FROM mtl_txn_request_headers
        WHERE request_number = '14356695'
    )
);