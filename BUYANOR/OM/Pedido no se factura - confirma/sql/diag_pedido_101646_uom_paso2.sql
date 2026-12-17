-- =====================================================================
-- Paso 2 - Diagnóstico pedido 101646 (Buyanor org 824)
-- Lineas abiertas: 6.4 PH10195 (line_id 47449703) / 9.3 PH10221 (line_id 47449704)
-- Solo lectura. Ejecutar con F5 en TOAD.
-- Salida: D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\diag_pedido_101646_uom_paso2.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\diag_pedido_101646_uom_paso2.txt"

PROMPT >>> 1. WSH delivery details de las lineas abiertas (sin joins)
SELECT wdd.delivery_detail_id, wdd.source_line_id, wdd.organization_id, wdd.inventory_item_id,
       wdd.released_status, wdd.requested_quantity, wdd.requested_quantity_uom,
       wdd.requested_quantity2, wdd.requested_quantity_uom2,
       wdd.picked_quantity, wdd.picked_quantity2,
       wdd.shipped_quantity, wdd.shipped_quantity2,
       wdd.cycle_count_quantity, wdd.cycle_count_quantity2,
       wdd.subinventory, wdd.locator_id, wdd.lot_number,
       wdd.move_order_line_id, wdd.split_from_delivery_detail_id, wdd.oe_interfaced_flag, wdd.inv_interfaced_flag
  FROM wsh_delivery_details wdd
 WHERE wdd.source_code = 'OE'
   AND wdd.source_line_id IN (47449703, 47449704)
 ORDER BY wdd.source_line_id, wdd.delivery_detail_id;

PROMPT >>> 2. WSH delivery details de TODO el pedido (por header, sin joins)
SELECT wdd.delivery_detail_id, wdd.source_line_id, wdd.released_status,
       wdd.requested_quantity, wdd.requested_quantity2, wdd.picked_quantity, wdd.picked_quantity2,
       wdd.shipped_quantity, wdd.shipped_quantity2, wdd.oe_interfaced_flag, wdd.inv_interfaced_flag
  FROM wsh_delivery_details wdd
 WHERE wdd.source_code = 'OE'
   AND wdd.source_header_id = 11881666
 ORDER BY wdd.source_line_id, wdd.delivery_detail_id;

PROMPT >>> 3. Asignacion a entrega y estado de la entrega
SELECT wda.delivery_detail_id, wda.delivery_id, wnd.name entrega, wnd.status_code,
       wnd.initial_pickup_date, wnd.confirm_date
  FROM wsh_delivery_assignments wda
  JOIN wsh_delivery_details wdd ON wdd.delivery_detail_id = wda.delivery_detail_id
  LEFT JOIN wsh_new_deliveries wnd ON wnd.delivery_id = wda.delivery_id
 WHERE wdd.source_code = 'OE'
   AND wdd.source_line_id IN (47449703, 47449704);

PROMPT >>> 4. Excepciones de Shipping sobre esas lineas / entregas
SELECT we.exception_id, we.exception_name, we.status, we.message, we.delivery_detail_id,
       we.delivery_id, we.creation_date
  FROM wsh_exceptions we
 WHERE we.delivery_detail_id IN (SELECT delivery_detail_id FROM wsh_delivery_details
                                  WHERE source_code = 'OE' AND source_line_id IN (47449703, 47449704))
    OR we.delivery_id IN (SELECT wda.delivery_id FROM wsh_delivery_assignments wda
                            JOIN wsh_delivery_details wdd ON wdd.delivery_detail_id = wda.delivery_detail_id
                           WHERE wdd.source_code = 'OE' AND wdd.source_line_id IN (47449703, 47449704))
 ORDER BY we.creation_date;

PROMPT >>> 5. Move order lines (pick) asociadas
SELECT mtrl.line_id mo_line_id, mtrl.header_id mo_header_id, mtrl.txn_source_line_id,
       mtrl.quantity, mtrl.quantity_detailed, mtrl.quantity_delivered,
       mtrl.secondary_quantity, mtrl.secondary_quantity_detailed, mtrl.secondary_quantity_delivered,
       mtrl.line_status, mtrl.from_subinventory_code, mtrl.lot_number
  FROM mtl_txn_request_lines mtrl
 WHERE mtrl.txn_source_line_id IN (47449703, 47449704);

PROMPT >>> 6. Tareas de pick pendientes (MMTT)
SELECT mmtt.transaction_temp_id, mmtt.trx_source_line_id, mmtt.move_order_line_id,
       mmtt.transaction_quantity, mmtt.primary_quantity, mmtt.secondary_transaction_quantity,
       mmtt.subinventory_code, mmtt.process_flag, mmtt.error_code, mmtt.error_explanation
  FROM mtl_material_transactions_temp mmtt
 WHERE mmtt.trx_source_line_id IN (47449703, 47449704);

PROMPT >>> 7. Conversiones UOM del item (en cualquier org) y estandar de clase
SELECT msi.segment1 item, muc.inventory_item_id, muc.uom_code, muc.uom_class, muc.conversion_rate, muc.disable_date
  FROM mtl_uom_conversions muc
  JOIN (SELECT DISTINCT inventory_item_id, segment1 FROM mtl_system_items_b
         WHERE segment1 IN ('PH10195','PH10221')) msi ON msi.inventory_item_id = muc.inventory_item_id;

SELECT msi.segment1 item, mucc.from_uom_code, mucc.to_uom_code, mucc.conversion_rate, mucc.disable_date
  FROM mtl_uom_class_conversions mucc
  JOIN (SELECT DISTINCT inventory_item_id, segment1 FROM mtl_system_items_b
         WHERE segment1 IN ('PH10195','PH10221')) msi ON msi.inventory_item_id = mucc.inventory_item_id;

PROMPT >>> 8. Lineas abiertas OE - datos de envio
SELECT l.line_id, l.line_number||'.'||l.shipment_number linea, l.flow_status_code,
       l.ordered_quantity, l.ordered_quantity2, l.shipping_quantity, l.shipping_quantity2,
       l.shipping_interfaced_flag, l.shippable_flag, l.subinventory, l.schedule_ship_date,
       l.visible_demand_flag, l.open_flag
  FROM oe_order_lines_all l
 WHERE l.line_id IN (47449703, 47449704);

PROMPT ===== FIN =====
SPOOL OFF
