-- =====================================================================
-- Paso 4 - Pedido 101646 (Buyanor org 824 / inv org 1748)
-- Igual que paso2 pero CON inicializacion de sesion EBS.
-- Toma usuario 6545 (JARRESE) y la 1ra responsabilidad activa de OM/Shipping que tenga.
-- Solo lectura. Ejecutar con F5 en TOAD.
-- Salida: D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\diag_pedido_101646_uom_paso4.txt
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
SPOOL "D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\diag_pedido_101646_uom_paso4.txt"

PROMPT >>> 0. Responsabilidades OM/Shipping del usuario 6545
SELECT r.responsibility_id, r.application_id, a.application_short_name, rt.responsibility_name
  FROM fnd_user_resp_groups_direct urg
  JOIN fnd_responsibility r     ON r.responsibility_id = urg.responsibility_id AND r.application_id = urg.responsibility_application_id
  JOIN fnd_responsibility_tl rt ON rt.responsibility_id = r.responsibility_id AND rt.application_id = r.application_id AND rt.language = USERENV('LANG')
  JOIN fnd_application a        ON a.application_id = r.application_id
 WHERE urg.user_id = 6545
   AND a.application_short_name IN ('ONT','WSH')
   AND SYSDATE BETWEEN urg.start_date AND NVL(urg.end_date, SYSDATE + 1)
   AND SYSDATE BETWEEN r.start_date AND NVL(r.end_date, SYSDATE + 1)
 ORDER BY a.application_short_name DESC, rt.responsibility_name;

PROMPT >>> 0b. Inicializacion de sesion
DECLARE
  v_resp_id  NUMBER;
  v_appl_id  NUMBER;
  v_name     VARCHAR2(240);
BEGIN
  SELECT responsibility_id, application_id, responsibility_name
    INTO v_resp_id, v_appl_id, v_name
    FROM (SELECT r.responsibility_id, r.application_id, rt.responsibility_name
            FROM fnd_user_resp_groups_direct urg
            JOIN fnd_responsibility r     ON r.responsibility_id = urg.responsibility_id AND r.application_id = urg.responsibility_application_id
            JOIN fnd_responsibility_tl rt ON rt.responsibility_id = r.responsibility_id AND rt.application_id = r.application_id AND rt.language = USERENV('LANG')
            JOIN fnd_application a        ON a.application_id = r.application_id
           WHERE urg.user_id = 6545
             AND a.application_short_name IN ('ONT','WSH')
             AND SYSDATE BETWEEN urg.start_date AND NVL(urg.end_date, SYSDATE + 1)
             AND SYSDATE BETWEEN r.start_date AND NVL(r.end_date, SYSDATE + 1)
           ORDER BY DECODE(a.application_short_name,'WSH',1,2), rt.responsibility_name)
   WHERE ROWNUM = 1;
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545, v_resp_id, v_appl_id);
  dbms_output.put_line('Init OK -> resp_id='||v_resp_id||' appl_id='||v_appl_id||' '||v_name);
EXCEPTION WHEN OTHERS THEN
  dbms_output.put_line('Init ERROR: '||SQLERRM);
END;
/

PROMPT >>> 1. Control: WSH org 1748 ultimos 60 dias
SELECT COUNT(*) cant_wdd, MIN(creation_date) desde, MAX(creation_date) hasta
  FROM wsh_delivery_details
 WHERE organization_id = 1748
   AND creation_date >= SYSDATE - 60;

PROMPT >>> 2. WSH delivery details de las lineas abiertas 6.4 / 9.3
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

PROMPT >>> 3. WSH de lineas cerradas de los mismos items (comparar cantidades 2rias que SI confirmaron)
SELECT wdd.delivery_detail_id, wdd.source_line_id, wdd.released_status,
       wdd.requested_quantity, wdd.requested_quantity2, wdd.picked_quantity, wdd.picked_quantity2,
       wdd.shipped_quantity, wdd.shipped_quantity2, wdd.lot_number
  FROM wsh_delivery_details wdd
 WHERE wdd.source_code = 'OE'
   AND wdd.source_line_id IN (47435129, 47437948, 47443400, 47435132, 47437951)
 ORDER BY wdd.source_line_id, wdd.delivery_detail_id;

PROMPT >>> 4. Asignacion a entrega y estado de la entrega
SELECT wda.delivery_detail_id, wda.delivery_id, wnd.name entrega, wnd.status_code,
       wnd.initial_pickup_date, wnd.confirm_date
  FROM wsh_delivery_assignments wda
  JOIN wsh_delivery_details wdd ON wdd.delivery_detail_id = wda.delivery_detail_id
  LEFT JOIN wsh_new_deliveries wnd ON wnd.delivery_id = wda.delivery_id
 WHERE wdd.source_code = 'OE'
   AND wdd.source_line_id IN (47449703, 47449704);

PROMPT >>> 5. Excepciones de Shipping sobre esas lineas
SELECT we.exception_id, we.exception_name, we.status, we.message, we.delivery_detail_id,
       we.delivery_id, we.creation_date
  FROM wsh_exceptions we
 WHERE we.delivery_detail_id IN (SELECT delivery_detail_id FROM wsh_delivery_details
                                  WHERE source_code = 'OE' AND source_line_id IN (47449703, 47449704))
 ORDER BY we.creation_date;

PROMPT >>> 6. Move order lines (pick) asociadas
SELECT mtrl.line_id mo_line_id, mtrl.header_id mo_header_id, mtrl.txn_source_line_id,
       mtrl.quantity, mtrl.quantity_detailed, mtrl.quantity_delivered,
       mtrl.secondary_quantity, mtrl.secondary_quantity_detailed, mtrl.secondary_quantity_delivered,
       mtrl.line_status, mtrl.from_subinventory_code, mtrl.lot_number
  FROM mtl_txn_request_lines mtrl
 WHERE mtrl.txn_source_line_id IN (47449703, 47449704);

PROMPT >>> 7. Tareas de pick pendientes (MMTT)
SELECT mmtt.transaction_temp_id, mmtt.trx_source_line_id, mmtt.move_order_line_id,
       mmtt.transaction_quantity, mmtt.primary_quantity, mmtt.secondary_transaction_quantity,
       mmtt.subinventory_code, mmtt.lot_number, mmtt.process_flag, mmtt.error_code, mmtt.error_explanation
  FROM mtl_material_transactions_temp mmtt
 WHERE mmtt.trx_source_line_id IN (47449703, 47449704);

PROMPT >>> 8. Reservas
SELECT mr.reservation_id, mr.demand_source_line_id, mr.primary_reservation_quantity,
       mr.secondary_reservation_quantity, mr.detailed_quantity, mr.secondary_detailed_quantity,
       mr.subinventory_code, mr.lot_number
  FROM mtl_reservations mr
 WHERE mr.demand_source_line_id IN (47449703, 47449704);

PROMPT ===== FIN =====
SPOOL OFF
