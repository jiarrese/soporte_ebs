-- =====================================================================
-- RENOPACK - Confirmacion de envio del viaje 3533840 (pedido interno)
-- Error: "La parada RPK FR RENOPACK:SAN LORENZO no puede ser definida en estado CLOSED"
-- Diagnostico (solo SELECT). Ejecutar con F5 en TOAD.
-- Salida: D:\soporte_ebs\RENOPACK\OM\Solicitud Interna - Pedido\salidas\diag_viaje_3533840.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\RENOPACK\OM\Solicitud Interna - Pedido\salidas\diag_viaje_3533840.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
END;
/

PROMPT >>> Inicializacion EBS (UO 1839 RENOPACK - resp RPK OM Ventas Fraccionados - usuario ELBUSEGHIN)
DECLARE
  l_user_id NUMBER; l_resp_id NUMBER; l_appl_id NUMBER;
BEGIN
  SELECT user_id INTO l_user_id FROM fnd_user WHERE user_name = 'ELBUSEGHIN';
  SELECT responsibility_id, application_id INTO l_resp_id, l_appl_id
    FROM fnd_responsibility_vl WHERE responsibility_name = 'RPK OM Ventas Fraccionados' AND ROWNUM = 1;
  mo_global.set_policy_context('S', 1839);
  fnd_global.apps_initialize(l_user_id, l_resp_id, l_appl_id);
  mo_global.set_policy_context('S', 1839);
END;
/

PROMPT >>> 0. Base de datos
SELECT name db, SYSDATE, fnd_global.user_id usr, fnd_global.resp_id resp, mo_global.get_current_org_id org FROM v$database;

PROMPT >>> 1. Viaje y paradas
SELECT t.trip_id, t.name trip, t.status_code trip_status, s.stop_id, s.stop_sequence_number, s.status_code stop_status,
       s.stop_location_id, wl.ui_location_code, s.pending_interface_flag, s.actual_departure_date
  FROM wsh_trips t, wsh_trip_stops s, wsh_locations wl
 WHERE s.trip_id = t.trip_id AND wl.wsh_location_id(+) = s.stop_location_id
   AND (t.name LIKE '%3533840%' OR t.trip_id = 3533840)
 ORDER BY s.stop_sequence_number;

PROMPT >>> 2. Entregas del viaje
SELECT nd.delivery_id, nd.name, nd.status_code, nd.organization_id, nd.ultimate_dropoff_location_id,
       nd.customer_id, nd.initial_pickup_date, nd.ship_method_code
  FROM wsh_new_deliveries nd
 WHERE nd.delivery_id IN (SELECT dl.delivery_id FROM wsh_delivery_legs dl, wsh_trip_stops s, wsh_trips t
                           WHERE dl.pick_up_stop_id = s.stop_id AND s.trip_id = t.trip_id AND (t.name LIKE '%3533840%' OR t.trip_id = 3533840));

PROMPT >>> 3. Lineas de entrega (pedido, tipo, articulo, subinv, lote, cantidades)
SELECT wdd.delivery_detail_id, wda.delivery_id, wdd.source_header_number pedido, wdd.source_header_type_name tipo_pedido,
       wdd.source_line_id, wdd.organization_id, wdd.inventory_item_id, msi.segment1 articulo, wdd.subinventory, wdd.locator_id,
       wdd.lot_number, wdd.released_status, wdd.requested_quantity, wdd.picked_quantity, wdd.shipped_quantity,
       wdd.requested_quantity_uom, wdd.requested_quantity2, wdd.picked_quantity2, wdd.shipped_quantity2,
       wdd.inv_interfaced_flag, wdd.oe_interfaced_flag, wdd.source_document_type_id
  FROM wsh_delivery_details wdd, wsh_delivery_assignments wda, mtl_system_items_b msi
 WHERE wda.delivery_detail_id = wdd.delivery_detail_id
   AND msi.inventory_item_id = wdd.inventory_item_id AND msi.organization_id = wdd.organization_id
   AND wda.delivery_id IN (SELECT dl.delivery_id FROM wsh_delivery_legs dl, wsh_trip_stops s, wsh_trips t
                            WHERE dl.pick_up_stop_id = s.stop_id AND s.trip_id = t.trip_id AND (t.name LIKE '%3533840%' OR t.trip_id = 3533840))
   AND wdd.container_flag = 'N';

PROMPT >>> 4. Excepciones de envio (WSH_EXCEPTIONS) del viaje / paradas / entregas / lineas
SELECT e.exception_id, e.exception_name, e.status, e.message, e.trip_name, e.delivery_id, e.delivery_detail_id,
       e.creation_date
  FROM wsh_exceptions e
 WHERE e.creation_date >= TRUNC(SYSDATE) - 1
   AND (e.trip_name LIKE '%3533840%'
        OR e.trip_id IN (SELECT trip_id FROM wsh_trips WHERE name LIKE '%3533840%' OR trip_id = 3533840)
        OR e.delivery_id IN (SELECT dl.delivery_id FROM wsh_delivery_legs dl, wsh_trip_stops s, wsh_trips t
                              WHERE dl.pick_up_stop_id = s.stop_id AND s.trip_id = t.trip_id AND (t.name LIKE '%3533840%' OR t.trip_id = 3533840)))
 ORDER BY e.creation_date;

PROMPT >>> 5. Periodo de inventario abierto en org origen (hoy)
SELECT acct.organization_id, mp.organization_code, acct.period_name, acct.open_flag, acct.period_start_date, acct.schedule_close_date
  FROM org_acct_periods acct, mtl_parameters mp
 WHERE mp.organization_id = acct.organization_id
   AND acct.organization_id IN (SELECT DISTINCT organization_id FROM wsh_new_deliveries
                                 WHERE delivery_id IN (SELECT dl.delivery_id FROM wsh_delivery_legs dl, wsh_trip_stops s, wsh_trips t
                                                        WHERE dl.pick_up_stop_id = s.stop_id AND s.trip_id = t.trip_id AND (t.name LIKE '%3533840%' OR t.trip_id = 3533840)))
   AND TRUNC(SYSDATE) BETWEEN acct.period_start_date AND acct.schedule_close_date;

PROMPT >>> 6. Red de envio entre organizaciones 2140 -> 2280 (necesaria para pedido interno)
SELECT mip.from_organization_id, mp1.organization_code de, mip.to_organization_id, mp2.organization_code a,
       mip.intransit_type, mip.fob_point, mip.internal_order_required_flag, mip.routing_header_id,
       mip.intransit_inv_account, mip.interorg_transfer_cr_account, mip.interorg_receivables_account,
       mip.interorg_payables_account, mip.interorg_price_var_account
  FROM mtl_interorg_parameters mip, mtl_parameters mp1, mtl_parameters mp2
 WHERE mp1.organization_id = mip.from_organization_id AND mp2.organization_id = mip.to_organization_id
   AND mip.from_organization_id = 2140 AND mip.to_organization_id = 2280;

PROMPT >>> 7. Lineas de pedido origen (tipo de linea, estado, vinculo con la solicitud)
SELECT oh.order_number, ot.name tipo_pedido, ol.line_id, ol.line_number, lt.name tipo_linea, ol.flow_status_code,
       ol.ship_from_org_id, ol.subinventory, ol.source_document_type_id, ol.source_document_line_id, ol.ordered_quantity
  FROM oe_order_lines_all ol, oe_order_headers_all oh, oe_transaction_types_tl ot, oe_transaction_types_tl lt
 WHERE oh.header_id = ol.header_id
   AND ot.transaction_type_id = oh.order_type_id AND ot.language = USERENV('LANG')
   AND lt.transaction_type_id = ol.line_type_id AND lt.language = USERENV('LANG')
   AND ol.line_id IN (SELECT wdd.source_line_id FROM wsh_delivery_details wdd, wsh_delivery_assignments wda
                       WHERE wda.delivery_detail_id = wdd.delivery_detail_id
                         AND wda.delivery_id IN (SELECT dl.delivery_id FROM wsh_delivery_legs dl, wsh_trip_stops s, wsh_trips t
                                                  WHERE dl.pick_up_stop_id = s.stop_id AND s.trip_id = t.trip_id AND (t.name LIKE '%3533840%' OR t.trip_id = 3533840)));

PROMPT >>> 8. Articulos en org destino 2280 (asignados / transaccionables / pedido interno)
SELECT msi.organization_id, msi.segment1, msi.inventory_item_status_code, msi.mtl_transactions_enabled_flag,
       msi.stock_enabled_flag, msi.internal_order_enabled_flag, msi.purchasing_enabled_flag, msi.lot_control_code,
       msi.tracking_quantity_ind, msi.primary_uom_code, msi.secondary_uom_code
  FROM mtl_system_items_b msi
 WHERE msi.organization_id IN (2140, 2280)
   AND msi.inventory_item_id IN (SELECT wdd.inventory_item_id FROM wsh_delivery_details wdd, wsh_delivery_assignments wda
                                  WHERE wda.delivery_detail_id = wdd.delivery_detail_id
                                    AND wda.delivery_id IN (SELECT dl.delivery_id FROM wsh_delivery_legs dl, wsh_trip_stops s, wsh_trips t
                                                             WHERE dl.pick_up_stop_id = s.stop_id AND s.trip_id = t.trip_id AND (t.name LIKE '%3533840%' OR t.trip_id = 3533840)))
 ORDER BY msi.segment1, msi.organization_id;

PROMPT >>> 9. Ultimos mensajes de error de la sesion de envio (FND_LOG, ultimas 2 horas, modulo WSH)
SELECT * FROM (
  SELECT timestamp, module, SUBSTR(message_text,1,250) msg
    FROM fnd_log_messages
   WHERE timestamp >= SYSDATE - 2/24 AND module LIKE 'wsh%' AND log_level >= 4
   ORDER BY timestamp DESC)
 WHERE ROWNUM <= 50;

PROMPT ===== FIN =====
SPOOL OFF
