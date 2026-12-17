/* =====================================================================
   DATAFIX - Pedido interno 12769 / Línea 2.2 (line_id 47417031) / PH0106
   Miga de redondeo 0,00096 Bot (WDD 24798571, entrega 12030047, stop 8757514)

   Objetivo:
     - Cancelar el WDD 24798571 y sacarlo de la entrega 12030047
     - Borrar la reserva staged de 0,00096 Bot (lote 2500016222, BWM)
     - Sacar la parada 8757514 de la cola del Interface Trip Stop

   Ejecutar PRIMERO EN TEST. Correr bloque por bloque y validar cada salida.
   Pasos funcionales posteriores (fuera de este script):
     1) Ajuste OPM: baja 0,00096 Bot lote 2500016222 en BWM
     2) Cancelar línea 2.2 desde OM (cancela también WDD 24799320 de 210 Bot)
     3) Verificar requisición interna / org destino (no esperar las 210)
   ===================================================================== */

SET SERVEROUTPUT ON
SET LINESIZE 300
SET PAGESIZE 200

/* ---------------------------------------------------------------------
   0. PRE-CHECKS  (todos deben dar lo esperado antes de seguir)
   --------------------------------------------------------------------- */

-- 0.1 Detalle a cancelar: 1 fila, released_status 'C', 0,00096, flags N/N
SELECT delivery_detail_id, source_line_id, released_status,
       requested_quantity, picked_quantity, shipped_quantity, requested_quantity_uom,
       requested_quantity2, picked_quantity2, shipped_quantity2,
       oe_interfaced_flag, inv_interfaced_flag, move_order_line_id, lot_number, subinventory
FROM   wsh_delivery_details
WHERE  delivery_detail_id = 24798571;

-- 0.2 Asignación: delivery_id = 12030047
SELECT delivery_assignment_id, delivery_id, parent_delivery_detail_id
FROM   wsh_delivery_assignments
WHERE  delivery_detail_id = 24798571;

-- 0.3 La entrega 12030047 solo debe contener el WDD 24798571
SELECT wda.delivery_detail_id, wdd.released_status
FROM   wsh_delivery_assignments wda, wsh_delivery_details wdd
WHERE  wda.delivery_id = 12030047
AND    wdd.delivery_detail_id = wda.delivery_detail_id;

-- 0.4 La parada 8757514 solo debe tener la entrega 12030047
SELECT wdl.delivery_id, wdl.pick_up_stop_id, wdl.drop_off_stop_id
FROM   wsh_delivery_legs wdl
WHERE  wdl.pick_up_stop_id = 8757514
OR     wdl.drop_off_stop_id = 8757514;

SELECT stop_id, trip_id, status_code, pending_interface_flag
FROM   wsh_trip_stops
WHERE  stop_id = 8757514;

-- 0.5 Reserva: 1 sola fila staged por 0,00096 (lote 2500016222)
SELECT reservation_id, organization_id, inventory_item_id, demand_source_line_id,
       reservation_quantity, reservation_uom_code, primary_reservation_quantity,
       secondary_reservation_quantity, staged_flag, subinventory_code, lot_number
FROM   mtl_reservations
WHERE  demand_source_line_id = 47417031;

-- 0.6 Línea de move order del pick
SELECT line_id, line_status, quantity, quantity_detailed, quantity_delivered, uom_code
FROM   mtl_txn_request_lines
WHERE  line_id = 49796302;

-- 0.7 Pendientes en interfaces de INV para esta línea (debe dar 0 filas)
SELECT transaction_interface_id, process_flag, error_code, error_explanation
FROM   mtl_transactions_interface
WHERE  trx_source_line_id = 47417031;

/* ---------------------------------------------------------------------
   1. BACKUPS
   --------------------------------------------------------------------- */
CREATE TABLE xx_bk_wdd_24798571  AS SELECT * FROM wsh_delivery_details      WHERE delivery_detail_id = 24798571;
CREATE TABLE xx_bk_wda_24798571  AS SELECT * FROM wsh_delivery_assignments  WHERE delivery_detail_id = 24798571;
CREATE TABLE xx_bk_mr_47417031   AS SELECT * FROM mtl_reservations          WHERE demand_source_line_id = 47417031;
CREATE TABLE xx_bk_wts_8757514   AS SELECT * FROM wsh_trip_stops            WHERE stop_id = 8757514;
CREATE TABLE xx_bk_mtrl_49796302 AS SELECT * FROM mtl_txn_request_lines     WHERE line_id = 49796302;

/* ---------------------------------------------------------------------
   2. DATAFIX  (aborta con rollback si algún UPDATE/DELETE no toca 1 fila)
   --------------------------------------------------------------------- */
DECLARE
  l_cnt NUMBER;
  PROCEDURE chk(p_step VARCHAR2, p_cnt NUMBER) IS
  BEGIN
    DBMS_OUTPUT.put_line(p_step || ': ' || p_cnt || ' fila(s)');
    IF p_cnt <> 1 THEN
      RAISE_APPLICATION_ERROR(-20001, p_step || ' afectó ' || p_cnt || ' filas (esperado 1)');
    END IF;
  END;
BEGIN
  -- 2.1 Cancelar el WDD de la miga
  UPDATE wsh_delivery_details
  SET    released_status      = 'D',
         cancelled_quantity   = requested_quantity,
         cancelled_quantity2  = requested_quantity2,
         requested_quantity   = 0,
         requested_quantity2  = DECODE(requested_quantity2, NULL, NULL, 0),
         src_requested_quantity  = 0,
         src_requested_quantity2 = DECODE(src_requested_quantity2, NULL, NULL, 0),
         picked_quantity      = NULL,
         picked_quantity2     = NULL,
         shipped_quantity     = NULL,
         shipped_quantity2    = NULL,
         oe_interfaced_flag   = 'X',
         inv_interfaced_flag  = 'X',
         last_update_date     = SYSDATE,
         last_updated_by      = -1
  WHERE  delivery_detail_id = 24798571
  AND    released_status    = 'C';
  chk('WDD 24798571 cancelado', SQL%ROWCOUNT);

  -- 2.2 Desasignar de la entrega 12030047
  UPDATE wsh_delivery_assignments
  SET    delivery_id               = NULL,
         parent_delivery_detail_id = NULL,
         last_update_date          = SYSDATE,
         last_updated_by           = -1
  WHERE  delivery_detail_id = 24798571
  AND    delivery_id        = 12030047;
  chk('WDA desasignado', SQL%ROWCOUNT);

  -- 2.3 Borrar la reserva staged de 0,00096
  DELETE FROM mtl_reservations
  WHERE  reservation_id        = 30022053
  AND    demand_source_line_id = 47417031
  AND    staged_flag           = 'Y';
  chk('Reserva staged borrada', SQL%ROWCOUNT);

  -- 2.4 Cerrar la línea de move order (solo si no está cerrada)
  UPDATE mtl_txn_request_lines
  SET    line_status      = 5,
         last_update_date = SYSDATE,
         last_updated_by  = -1
  WHERE  line_id = 49796302
  AND    line_status NOT IN (5, 6);
  DBMS_OUTPUT.put_line('MOL 49796302 cerrada: ' || SQL%ROWCOUNT || ' fila(s) (0 = ya estaba cerrada)');

  -- 2.5 Sacar la parada de la cola del ITS
  UPDATE wsh_trip_stops
  SET    pending_interface_flag = NULL,
         last_update_date       = SYSDATE,
         last_updated_by        = -1
  WHERE  stop_id = 8757514
  AND    pending_interface_flag IS NOT NULL;
  DBMS_OUTPUT.put_line('Stop 8757514: ' || SQL%ROWCOUNT || ' fila(s) (0 = ya estaba sin flag)');

  DBMS_OUTPUT.put_line('OK - validar con el bloque 3 y luego COMMIT');
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.put_line('ERROR - rollback: ' || SQLERRM);
    RAISE;
END;
/

/* ---------------------------------------------------------------------
   3. VALIDACIÓN (antes del COMMIT)
   --------------------------------------------------------------------- */
SELECT delivery_detail_id, released_status, requested_quantity, cancelled_quantity,
       shipped_quantity, oe_interfaced_flag, inv_interfaced_flag
FROM   wsh_delivery_details
WHERE  source_line_id = 47417031;           -- 24798571 en 'D'; 24799320 en 'R' (210)

SELECT delivery_detail_id, delivery_id
FROM   wsh_delivery_assignments
WHERE  delivery_detail_id = 24798571;       -- delivery_id NULL

SELECT COUNT(*) reservas
FROM   mtl_reservations
WHERE  demand_source_line_id = 47417031;    -- 0

SELECT stop_id, pending_interface_flag
FROM   wsh_trip_stops
WHERE  stop_id = 8757514;                   -- NULL

-- Si todo OK:
-- COMMIT;
-- Si algo no cierra:
-- ROLLBACK;

/* ---------------------------------------------------------------------
   4. POST-PASOS FUNCIONALES + VERIFICACIÓN FINAL
   ---------------------------------------------------------------------
   a) Ajuste OPM en BWM: PH0106, lote 2500016222, -0,00096 Bot
   b) OM: cancelar línea 2.2 del pedido 12769
   c) Revisar requisición interna asociada y org destino
   --------------------------------------------------------------------- */

-- Línea 2.1 CLOSED, 2.2 CANCELLED
SELECT line_id, line_number||'.'||shipment_number linea, ordered_quantity,
       cancelled_quantity, shipped_quantity, flow_status_code, open_flag
FROM   oe_order_lines_all
WHERE  line_id IN (47414201, 47417031);

-- Detalles de la 2.2 todos en 'D'
SELECT delivery_detail_id, released_status
FROM   wsh_delivery_details
WHERE  source_line_id = 47417031;

-- On-hand del lote en BWM (debe quedar en 0 / sin filas)
SELECT moqd.subinventory_code, moqd.lot_number,
       SUM(moqd.primary_transaction_quantity) qty
FROM   mtl_onhand_quantities_detail moqd, mtl_system_items_b msi
WHERE  msi.segment1          = 'PH0106'
AND    msi.organization_id   = moqd.organization_id
AND    msi.inventory_item_id = moqd.inventory_item_id
AND    moqd.subinventory_code = 'BWM'
AND    moqd.lot_number        = '2500016222'
GROUP  BY moqd.subinventory_code, moqd.lot_number;

-- Requisición interna asociada a la línea 2.2
SELECT prl.requisition_line_id, prh.segment1 requisicion, prl.line_num,
       prl.quantity, prl.quantity_cancelled, prl.quantity_delivered,
       prl.cancel_flag, prl.closed_code
FROM   oe_order_lines_all ool, po_requisition_lines_all prl, po_requisition_headers_all prh
WHERE  ool.line_id IN (47414201, 47417031)
AND    prl.requisition_line_id = ool.source_document_line_id
AND    prh.requisition_header_id = prl.requisition_header_id;

-- Rollback de emergencia (desde backups), solo si hace falta:
-- (restaurar con UPDATE ... FROM xx_bk_* o reinsertar xx_bk_mr_47417031 en mtl_reservations)
