-- =====================================================================
-- Paso 5 - Pedido 101646 (Buyanor org 824 / inv org 1748)
-- Init de sesion con usuario 6508 (el que confirma/cierra las lineas del pedido)
-- Detalles WSH: 24832172 (PH10195 6.4) / 24832173 (PH10221 9.3)
-- Solo lectura. Ejecutar con F5 en TOAD.
-- Salida: D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\diag_pedido_101646_uom_paso5.txt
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
SPOOL "D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\diag_pedido_101646_uom_paso5.txt"

PROMPT >>> 0. Responsabilidades activas del usuario 6508 (WSH/ONT/INV)
SELECT u.user_name, r.responsibility_id, r.application_id, a.application_short_name, rt.responsibility_name
  FROM fnd_user u
  JOIN fnd_user_resp_groups_direct urg ON urg.user_id = u.user_id
  JOIN fnd_responsibility r     ON r.responsibility_id = urg.responsibility_id AND r.application_id = urg.responsibility_application_id
  JOIN fnd_responsibility_tl rt ON rt.responsibility_id = r.responsibility_id AND rt.application_id = r.application_id AND rt.language = USERENV('LANG')
  JOIN fnd_application a        ON a.application_id = r.application_id
 WHERE u.user_id = 6508
   AND a.application_short_name IN ('WSH','ONT','INV')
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
           WHERE urg.user_id = 6508
             AND a.application_short_name IN ('WSH','ONT','INV')
             AND SYSDATE BETWEEN urg.start_date AND NVL(urg.end_date, SYSDATE + 1)
             AND SYSDATE BETWEEN r.start_date AND NVL(r.end_date, SYSDATE + 1)
           ORDER BY DECODE(a.application_short_name,'WSH',1,'ONT',2,3), rt.responsibility_name)
   WHERE ROWNUM = 1;
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6508, v_resp_id, v_appl_id);
  dbms_output.put_line('Init OK -> user 6508 resp_id='||v_resp_id||' appl_id='||v_appl_id||' '||v_name);
EXCEPTION WHEN OTHERS THEN
  dbms_output.put_line('Init ERROR: '||SQLERRM);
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
