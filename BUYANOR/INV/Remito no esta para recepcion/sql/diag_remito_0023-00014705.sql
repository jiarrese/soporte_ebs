-- =====================================================================
-- Diagnostico: remito R 0023-00014705 (27/10/2026) BWM -> BTA no aparece
--              para recepcionar en BTA. Nota de Venta 13097. Buyanor 824
-- Ejecutar con F5 en TOAD (PAAA1I). Solo SELECTs.
-- Salida: D:\soporte_ebs\BUYANOR\INV\Remito no esta para recepcion\salidas\diag_remito_0023-00014705.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 4000
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\INV\Remito no esta para recepcion\salidas\diag_remito_0023-00014705.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/

PROMPT >>> 01 Organizaciones BWM / BTA
SELECT mp.organization_id, mp.organization_code, hou.name
  FROM mtl_parameters mp, hr_all_organization_units hou
 WHERE hou.organization_id = mp.organization_id
   AND mp.organization_code IN ('BWM','BTA');

PROMPT >>> 02 Parametros inter-org BWM -> BTA (intransit_type 1=Directo 2=En transito)
SELECT f.organization_code from_org, t.organization_code to_org,
       mip.intransit_type, mip.fob_point, mip.internal_order_required_flag,
       mip.receipt_routing_id
  FROM mtl_interorg_parameters mip, mtl_parameters f, mtl_parameters t
 WHERE f.organization_id = mip.from_organization_id
   AND t.organization_id = mip.to_organization_id
   AND f.organization_code IN ('BWM','BTA')
   AND t.organization_code IN ('BWM','BTA');

PROMPT >>> 03 Cabecera NV 13097 (order_source_id 10 = Pedido interno)
SELECT h.header_id, h.order_number, h.org_id, tt.name order_type,
       h.order_source_id, h.source_document_type_id, h.source_document_id,
       h.orig_sys_document_ref, h.flow_status_code, h.sold_to_org_id,
       h.ship_from_org_id, h.ordered_date, h.creation_date
  FROM oe_order_headers_all h, oe_transaction_types_tl tt
 WHERE tt.transaction_type_id = h.order_type_id
   AND tt.language = USERENV('LANG')
   AND h.order_number = 13097;

PROMPT >>> 04 Lineas NV 13097
SELECT l.header_id, l.line_id, l.line_number||'.'||l.shipment_number lin,
       l.ordered_item, l.ordered_quantity, l.shipped_quantity,
       l.flow_status_code, l.ship_from_org_id, l.ship_to_org_id,
       l.source_document_type_id, l.source_document_id, l.source_document_line_id,
       l.actual_shipment_date
  FROM oe_order_lines_all l
 WHERE l.header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 13097)
 ORDER BY l.header_id, l.line_number, l.shipment_number;

PROMPT >>> 05 Requisicion interna asociada
SELECT prh.segment1 req_num, prh.authorization_status, prl.requisition_line_id,
       prl.line_num, prl.source_type_code, prl.source_organization_id,
       prl.destination_organization_id, prl.destination_type_code,
       prl.quantity, prl.quantity_delivered, prl.closed_code
  FROM po_requisition_lines_all prl, po_requisition_headers_all prh
 WHERE prh.requisition_header_id = prl.requisition_header_id
   AND prl.requisition_line_id IN (
        SELECT l.source_document_line_id FROM oe_order_lines_all l
         WHERE l.header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 13097));

PROMPT >>> 06 Delivery details (released_status C=Enviado; flags interfaz OM/INV)
SELECT wdd.source_header_id, wdd.source_line_id, wdd.delivery_detail_id,
       wdd.inventory_item_id, wdd.organization_id, wdd.lot_number,
       wdd.requested_quantity, wdd.shipped_quantity, wdd.released_status,
       wdd.oe_interfaced_flag, wdd.inv_interfaced_flag, wda.delivery_id
  FROM wsh_delivery_details wdd, wsh_delivery_assignments wda
 WHERE wda.delivery_detail_id (+) = wdd.delivery_detail_id
   AND wdd.source_code = 'OE'
   AND wdd.source_header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 13097)
 ORDER BY wdd.source_line_id, wdd.delivery_detail_id;

PROMPT >>> 07 Resumen delivery details por estado / flags
SELECT wdd.released_status, wdd.oe_interfaced_flag, wdd.inv_interfaced_flag,
       COUNT(*) cant, SUM(wdd.shipped_quantity) qty_env
  FROM wsh_delivery_details wdd
 WHERE wdd.source_code = 'OE'
   AND wdd.source_header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 13097)
 GROUP BY wdd.released_status, wdd.oe_interfaced_flag, wdd.inv_interfaced_flag;

PROMPT >>> 08 Deliveries de la NV (name / waybill / status)
SELECT wnd.delivery_id, wnd.name, wnd.waybill, wnd.status_code, wnd.organization_id,
       wnd.confirm_date, wnd.initial_pickup_date, wnd.attribute_category,
       wnd.attribute1, wnd.attribute2, wnd.attribute3, wnd.attribute4, wnd.attribute5
  FROM wsh_new_deliveries wnd
 WHERE wnd.delivery_id IN (
        SELECT wda.delivery_id FROM wsh_delivery_assignments wda, wsh_delivery_details wdd
         WHERE wda.delivery_detail_id = wdd.delivery_detail_id
           AND wdd.source_code = 'OE'
           AND wdd.source_header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 13097));

PROMPT >>> 09 Stops / interfaz Trip Stop (pending_interface_flag Y = no corrio ITS)
SELECT wdl.delivery_id, wts.stop_id, wts.status_code, wts.pending_interface_flag,
       wts.actual_departure_date, wts.stop_location_id
  FROM wsh_delivery_legs wdl, wsh_trip_stops wts
 WHERE wts.stop_id IN (wdl.pick_up_stop_id, wdl.drop_off_stop_id)
   AND wdl.delivery_id IN (
        SELECT wda.delivery_id FROM wsh_delivery_assignments wda, wsh_delivery_details wdd
         WHERE wda.delivery_detail_id = wdd.delivery_detail_id
           AND wdd.source_code = 'OE'
           AND wdd.source_header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 13097));

PROMPT >>> 10 Busqueda del nro de remito en deliveries (name/waybill/attributes)
SELECT wnd.delivery_id, wnd.name, wnd.waybill, wnd.status_code, wnd.organization_id
  FROM wsh_new_deliveries wnd
 WHERE wnd.creation_date >= DATE '2026-10-20'
   AND (wnd.name LIKE '%14705%' OR wnd.waybill LIKE '%14705%'
        OR wnd.attribute1||wnd.attribute2||wnd.attribute3||wnd.attribute4||wnd.attribute5||
           wnd.attribute6||wnd.attribute7||wnd.attribute8||wnd.attribute9||wnd.attribute10 LIKE '%14705%');

PROMPT >>> 11 Busqueda nro de remito en deliveries (global_attributes JL)
SELECT wnd.delivery_id, wnd.name, wnd.global_attribute_category,
       wnd.global_attribute1, wnd.global_attribute2, wnd.global_attribute3, wnd.global_attribute4
  FROM wsh_new_deliveries wnd
 WHERE wnd.creation_date >= DATE '2026-10-20'
   AND (wnd.global_attribute1||wnd.global_attribute2||wnd.global_attribute3||wnd.global_attribute4||
        wnd.global_attribute5||wnd.global_attribute6||wnd.global_attribute7||wnd.global_attribute8) LIKE '%14705%';

PROMPT >>> 12 Pendientes/errores en MTL_TRANSACTIONS_INTERFACE
SELECT mti.transaction_interface_id, mti.trx_source_line_id, mti.picking_line_id,
       mti.transaction_type_id, mti.organization_id, mti.transfer_organization_id,
       mti.inventory_item_id, mti.transaction_quantity, mti.process_flag, mti.lock_flag,
       mti.error_code, mti.error_explanation, mti.creation_date
  FROM mtl_transactions_interface mti
 WHERE mti.trx_source_line_id IN (
        SELECT line_id FROM oe_order_lines_all
         WHERE header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 13097));

PROMPT >>> 13 Pendientes/errores en MTL_MATERIAL_TRANSACTIONS_TEMP
SELECT mmtt.transaction_temp_id, mmtt.trx_source_line_id, mmtt.move_order_line_id,
       mmtt.transaction_type_id, mmtt.organization_id, mmtt.transaction_quantity,
       mmtt.process_flag, mmtt.error_code, mmtt.error_explanation, mmtt.creation_date
  FROM mtl_material_transactions_temp mmtt
 WHERE mmtt.trx_source_line_id IN (
        SELECT line_id FROM oe_order_lines_all
         WHERE header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 13097));

PROMPT >>> 14 Transacciones de material generadas (62=Envio int en transito, 54=Envio int directo, 33=Salida OV)
SELECT mmt.transaction_id, mmt.transaction_type_id, mtt.transaction_type_name,
       mmt.organization_id, mmt.transfer_organization_id, mmt.inventory_item_id,
       mmt.transaction_quantity, mmt.shipment_number, mmt.trx_source_line_id,
       mmt.picking_line_id, mmt.transaction_date
  FROM mtl_material_transactions mmt, mtl_transaction_types mtt
 WHERE mtt.transaction_type_id = mmt.transaction_type_id
   AND mmt.trx_source_line_id IN (
        SELECT line_id FROM oe_order_lines_all
         WHERE header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 13097))
 ORDER BY mmt.transaction_id;

PROMPT >>> 15 Embarque en Receiving (RCV) por linea de requisicion
SELECT rsh.shipment_header_id, rsh.shipment_num, rsh.receipt_source_code,
       rsh.packing_slip, rsh.waybill_airbill_num, rsh.shipped_date,
       rsl.shipment_line_id, rsl.from_organization_id, rsl.to_organization_id,
       rsl.item_id, rsl.quantity_shipped, rsl.quantity_received,
       rsl.shipment_line_status_code, rsl.requisition_line_id
  FROM rcv_shipment_headers rsh, rcv_shipment_lines rsl
 WHERE rsl.shipment_header_id = rsh.shipment_header_id
   AND rsl.requisition_line_id IN (
        SELECT l.source_document_line_id FROM oe_order_lines_all l
         WHERE l.header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 13097));

PROMPT >>> 16 Busqueda nro de remito en RCV_SHIPMENT_HEADERS
SELECT rsh.shipment_header_id, rsh.shipment_num, rsh.receipt_source_code,
       rsh.packing_slip, rsh.waybill_airbill_num, rsh.organization_id, rsh.ship_to_org_id,
       rsh.shipped_date, rsh.creation_date
  FROM rcv_shipment_headers rsh
 WHERE rsh.creation_date >= DATE '2026-10-20'
   AND (rsh.shipment_num LIKE '%14705%' OR rsh.packing_slip LIKE '%14705%'
        OR rsh.waybill_airbill_num LIKE '%14705%');

PROMPT >>> 17 Embarques internos recibibles en BTA creados desde 26/10
SELECT rsh.shipment_header_id, rsh.shipment_num, rsh.receipt_source_code,
       rsh.packing_slip, rsh.waybill_airbill_num, rsh.shipped_date,
       rsl.from_organization_id, rsl.to_organization_id,
       COUNT(*) lineas, SUM(rsl.quantity_shipped) q_env, SUM(rsl.quantity_received) q_rec,
       MIN(rsl.shipment_line_status_code) st_min, MAX(rsl.shipment_line_status_code) st_max
  FROM rcv_shipment_headers rsh, rcv_shipment_lines rsl
 WHERE rsl.shipment_header_id = rsh.shipment_header_id
   AND rsh.creation_date >= DATE '2026-10-26'
   AND rsh.receipt_source_code IN ('INTERNAL ORDER','INVENTORY')
   AND rsl.to_organization_id = (SELECT organization_id FROM mtl_parameters WHERE organization_code = 'BTA')
 GROUP BY rsh.shipment_header_id, rsh.shipment_num, rsh.receipt_source_code, rsh.packing_slip,
          rsh.waybill_airbill_num, rsh.shipped_date, rsl.from_organization_id, rsl.to_organization_id
 ORDER BY rsh.shipment_header_id;

PROMPT >>> 18 RCV_TRANSACTIONS_INTERFACE pendiente/error para la requisicion
SELECT rti.interface_transaction_id, rti.processing_status_code, rti.transaction_status_code,
       rti.transaction_type, rti.to_organization_id, rti.quantity, rti.shipment_header_id,
       rti.requisition_line_id, rti.creation_date
  FROM rcv_transactions_interface rti
 WHERE rti.requisition_line_id IN (
        SELECT l.source_document_line_id FROM oe_order_lines_all l
         WHERE l.header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 13097));

PROMPT >>> 19 Ultimas ejecuciones Interface Trip Stop (WSHINTERFACE) desde 26/10
SELECT fcr.request_id, fcr.phase_code, fcr.status_code, fcr.actual_start_date,
       fcr.actual_completion_date, fcr.argument_text
  FROM fnd_concurrent_requests fcr, fnd_concurrent_programs fcp
 WHERE fcp.concurrent_program_id = fcr.concurrent_program_id
   AND fcp.application_id = fcr.program_application_id
   AND fcp.concurrent_program_name IN ('WSHINTERFACE','WSHINTERFACES')
   AND fcr.request_date >= DATE '2026-10-26'
 ORDER BY fcr.request_id DESC;

PROMPT ===== FIN =====
SPOOL OFF
