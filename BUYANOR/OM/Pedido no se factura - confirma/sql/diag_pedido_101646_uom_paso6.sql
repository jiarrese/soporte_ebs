-- =====================================================================
-- Paso 6 - Pedido 101646 (Buyanor org 824 / inv org 1748)
-- Init de sesion: apps_initialize(6545,56339,7004) - AR
-- Detalles WSH: 24832172 (PH10195 6.4) / 24832173 (PH10221 9.3)
-- Solo lectura. Ejecutar con F5 en TOAD.
-- Salida: D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\diag_pedido_101646_uom_paso6.txt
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
SET SERVEROUTPUT ON
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\diag_pedido_101646_uom_paso6.txt"

PROMPT >>> 00. Politicas VPD sobre tablas WSH
SELECT object_owner, object_name, policy_name, function, enable
  FROM dba_policies
 WHERE object_name IN ('WSH_DELIVERY_DETAILS','WSH_NEW_DELIVERIES','WSH_DELIVERY_ASSIGNMENTS');

PROMPT >>> 0. Inicializacion de sesion (6545 / 56339 / 7004)
BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR
    dbms_output.put_line('Init OK');
END;
/

PROMPT >>> 1. Detalles WSH 24832172 / 24832173
SELECT wdd.delivery_detail_id, wdd.source_line_id, wdd.organization_id, wdd.inventory_item_id,
       wdd.released_status, wdd.requested_quantity, wdd.requested_quantity_uom,
       wdd.requested_quantity2, wdd.requested_quantity_uom2,
       wdd.src_requested_quantity, wdd.src_requested_quantity2,
       wdd.picked_quantity, wdd.picked_quantity2,
       wdd.shipped_quantity, wdd.shipped_quantity2,
       wdd.subinventory, wdd.lot_number, wdd.move_order_line_id,
       wdd.split_from_delivery_detail_id, wdd.batch_id, wdd.last_update_date
  FROM wsh_delivery_details wdd
 WHERE wdd.delivery_detail_id IN (24832172, 24832173);

PROMPT >>> 2. Todos los detalles WSH del pedido (para comparar 2rias de los que SI salieron)
SELECT wdd.delivery_detail_id, wdd.source_line_id, wdd.inventory_item_id, wdd.released_status,
       wdd.requested_quantity, wdd.requested_quantity2,
       wdd.picked_quantity, wdd.picked_quantity2, wdd.shipped_quantity, wdd.shipped_quantity2
  FROM wsh_delivery_details wdd
 WHERE wdd.source_code = 'OE'
   AND wdd.source_header_id = 11881666
 ORDER BY wdd.source_line_id, wdd.delivery_detail_id;

PROMPT >>> 3. Excepciones de Shipping
SELECT we.exception_id, we.exception_name, we.status, we.message, we.delivery_detail_id, we.creation_date
  FROM wsh_exceptions we
 WHERE we.delivery_detail_id IN (24832172, 24832173)
 ORDER BY we.creation_date;

PROMPT >>> 4. Move orders / MMTT / reservas
SELECT mtrl.line_id mo_line_id, mtrl.txn_source_line_id, mtrl.quantity, mtrl.quantity_detailed,
       mtrl.secondary_quantity, mtrl.secondary_quantity_detailed, mtrl.line_status
  FROM mtl_txn_request_lines mtrl
 WHERE mtrl.txn_source_line_id IN (47449703, 47449704);

SELECT mmtt.transaction_temp_id, mmtt.trx_source_line_id, mmtt.transaction_quantity,
       mmtt.secondary_transaction_quantity, mmtt.error_code, mmtt.error_explanation
  FROM mtl_material_transactions_temp mmtt
 WHERE mmtt.trx_source_line_id IN (47449703, 47449704);

SELECT mr.reservation_id, mr.demand_source_line_id, mr.primary_reservation_quantity,
       mr.secondary_reservation_quantity, mr.subinventory_code, mr.lot_number
  FROM mtl_reservations mr
 WHERE mr.demand_source_line_id IN (47449703, 47449704);

PROMPT ===== FIN =====
SPOOL OFF
