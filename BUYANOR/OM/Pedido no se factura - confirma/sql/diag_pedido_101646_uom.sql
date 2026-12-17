-- =====================================================================
-- Diagnóstico pedido 101646 (Pañalera Norte) - Buyanor org_id 824
-- Ítems PH10195 / PH10221 - sospecha Dual UOM fijo con cantidad 2ria NULL
-- Solo lectura. Ejecutar con F5 en TOAD.
-- Salida: D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\diag_pedido_101646_uom.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\diag_pedido_101646_uom.txt"

PROMPT >>> 1. Cabecera del pedido
SELECT h.header_id, h.order_number, h.org_id, h.flow_status_code, h.booked_flag,
       hp.party_name cliente, h.ordered_date
  FROM oe_order_headers_all h
  JOIN hz_cust_accounts hca ON hca.cust_account_id = h.sold_to_org_id
  JOIN hz_parties hp        ON hp.party_id = hca.party_id
 WHERE h.order_number = 101646
   AND h.org_id = 824;

PROMPT >>> 2. Lineas del pedido (todas) con cantidades primaria / secundaria
SELECT l.line_id, l.line_number||'.'||l.shipment_number linea, msi.segment1 item,
       l.flow_status_code, l.ordered_quantity, l.order_quantity_uom,
       l.ordered_quantity2, l.ordered_quantity_uom2,
       l.shipped_quantity, l.shipped_quantity2, l.shipping_quantity2,
       l.ship_from_org_id, l.split_from_line_id, l.split_by
  FROM oe_order_lines_all l
  JOIN oe_order_headers_all h ON h.header_id = l.header_id
  JOIN mtl_system_items_b msi ON msi.inventory_item_id = l.inventory_item_id
                             AND msi.organization_id  = l.ship_from_org_id
 WHERE h.order_number = 101646
   AND h.org_id = 824
 ORDER BY l.line_number, l.shipment_number;

PROMPT >>> 3. Configuracion Dual UOM de los items en la org de despacho
SELECT DISTINCT msi.organization_id, msi.segment1 item, msi.description,
       msi.primary_uom_code, msi.secondary_uom_code,
       msi.tracking_quantity_ind, msi.secondary_default_ind,
       msi.dual_uom_deviation_high, msi.dual_uom_deviation_low,
       msi.ont_pricing_qty_source, msi.lot_control_code
  FROM mtl_system_items_b msi
  JOIN oe_order_lines_all l   ON l.inventory_item_id = msi.inventory_item_id
                             AND l.ship_from_org_id  = msi.organization_id
  JOIN oe_order_headers_all h ON h.header_id = l.header_id
 WHERE h.order_number = 101646
   AND h.org_id = 824
   AND msi.segment1 IN ('PH10195','PH10221');

PROMPT >>> 4. Detalles de entrega (WSH) - clave: requested_quantity2 / picked / shipped 2rias NULL
SELECT wdd.delivery_detail_id, wdd.source_line_id, msi.segment1 item,
       wdd.released_status, wdd.requested_quantity, wdd.requested_quantity_uom,
       wdd.requested_quantity2, wdd.requested_quantity_uom2,
       wdd.src_requested_quantity, wdd.src_requested_quantity2,
       wdd.picked_quantity, wdd.picked_quantity2,
       wdd.shipped_quantity, wdd.shipped_quantity2,
       wdd.subinventory, wdd.lot_number, wdd.split_from_delivery_detail_id,
       wda.delivery_id
  FROM wsh_delivery_details wdd
  JOIN oe_order_headers_all h ON h.header_id = wdd.source_header_id
  JOIN mtl_system_items_b msi ON msi.inventory_item_id = wdd.inventory_item_id
                             AND msi.organization_id  = wdd.organization_id
  LEFT JOIN wsh_delivery_assignments wda ON wda.delivery_detail_id = wdd.delivery_detail_id
 WHERE h.order_number = 101646
   AND h.org_id = 824
   AND wdd.source_code = 'OE'
   AND msi.segment1 IN ('PH10195','PH10221')
 ORDER BY wdd.source_line_id, wdd.delivery_detail_id;

PROMPT >>> 5. Retenciones activas (cabecera y linea)
SELECT oh.header_id, oh.line_id, hd.name retencion, oh.released_flag, oh.creation_date
  FROM oe_order_holds_all oh
  JOIN oe_hold_sources_all hs ON hs.hold_source_id = oh.hold_source_id
  JOIN oe_hold_definitions hd ON hd.hold_id = hs.hold_id
  JOIN oe_order_headers_all h ON h.header_id = oh.header_id
 WHERE h.order_number = 101646
   AND h.org_id = 824
   AND oh.released_flag = 'N';

PROMPT >>> 6. Reservas sobre las lineas
SELECT mr.reservation_id, mr.demand_source_line_id line_id, msi.segment1 item,
       mr.reservation_quantity, mr.reservation_uom_code,
       mr.secondary_reservation_quantity, mr.secondary_uom_code,
       mr.primary_reservation_quantity, mr.detailed_quantity, mr.secondary_detailed_quantity,
       mr.subinventory_code, mr.lot_number
  FROM mtl_reservations mr
  JOIN oe_order_lines_all l   ON l.line_id = mr.demand_source_line_id
  JOIN oe_order_headers_all h ON h.header_id = l.header_id
  JOIN mtl_system_items_b msi ON msi.inventory_item_id = mr.inventory_item_id
                             AND msi.organization_id  = mr.organization_id
 WHERE h.order_number = 101646
   AND h.org_id = 824
   AND msi.segment1 IN ('PH10195','PH10221');

PROMPT >>> 7. Conversiones de UOM del item (intra-clase e inter-clase)
SELECT 'INTRA' tipo, msi.segment1 item, muc.uom_code, muc.conversion_rate,
       NULL from_uom, NULL to_uom, muc.disable_date
  FROM mtl_uom_conversions muc
  JOIN mtl_system_items_b msi ON msi.inventory_item_id = muc.inventory_item_id
 WHERE msi.segment1 IN ('PH10195','PH10221')
   AND msi.organization_id = (SELECT master_organization_id FROM mtl_parameters WHERE organization_id = 824 AND ROWNUM = 1)
UNION ALL
SELECT 'INTER', msi.segment1, NULL, mucc.conversion_rate,
       mucc.from_uom_code, mucc.to_uom_code, mucc.disable_date
  FROM mtl_uom_class_conversions mucc
  JOIN mtl_system_items_b msi ON msi.inventory_item_id = mucc.inventory_item_id
 WHERE msi.segment1 IN ('PH10195','PH10221')
   AND msi.organization_id = (SELECT master_organization_id FROM mtl_parameters WHERE organization_id = 824 AND ROWNUM = 1);

PROMPT >>> 8. Stock on-hand primario / secundario por subinventario y lote
SELECT msi.segment1 item, moqd.organization_id, moqd.subinventory_code, moqd.lot_number,
       SUM(moqd.primary_transaction_quantity)   qty_primaria,
       SUM(moqd.secondary_transaction_quantity) qty_secundaria,
       moqd.secondary_uom_code
  FROM mtl_onhand_quantities_detail moqd
  JOIN mtl_system_items_b msi ON msi.inventory_item_id = moqd.inventory_item_id
                             AND msi.organization_id  = moqd.organization_id
 WHERE msi.segment1 IN ('PH10195','PH10221')
   AND moqd.organization_id IN (SELECT DISTINCT l.ship_from_org_id
                                  FROM oe_order_lines_all l
                                  JOIN oe_order_headers_all h ON h.header_id = l.header_id
                                 WHERE h.order_number = 101646 AND h.org_id = 824)
 GROUP BY msi.segment1, moqd.organization_id, moqd.subinventory_code, moqd.lot_number, moqd.secondary_uom_code
 ORDER BY 1, 3, 4;

PROMPT >>> 9. Transacciones de interfaz / pendientes con error para esas lineas
SELECT mti.transaction_interface_id, mti.source_line_id, mti.transaction_quantity,
       mti.secondary_transaction_quantity, mti.process_flag, mti.error_code, mti.error_explanation
  FROM mtl_transactions_interface mti
 WHERE mti.source_line_id IN (SELECT l.line_id FROM oe_order_lines_all l
                                JOIN oe_order_headers_all h ON h.header_id = l.header_id
                               WHERE h.order_number = 101646 AND h.org_id = 824);

PROMPT ===== FIN =====
SPOOL OFF
