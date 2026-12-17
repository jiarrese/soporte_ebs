-- =====================================================================
-- Paso 7 - FIX pedido 101646 (Buyanor org 824 / inv org 1748)
-- Corrige requested_quantity2 (Kg) mal prorrateado en split de WSH
--   24832172 PH10195 180 Un : 300 Kg -> 720      (x4)
--   24832173 PH10221 126 Un : 300 Kg -> 221.8104 (x1.7604)
-- Backup: bolinf.bkp_wdd_101646_20261020
-- Ejecutar con F5 en TOAD. El COMMIT esta COMENTADO: revisar bloque 4 y recien ahi COMMIT.
-- Rollback al final (comentado).
-- Salida: D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\fix_pedido_101646_qty2_paso7.txt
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
SPOOL "D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\fix_pedido_101646_qty2_paso7.txt"

PROMPT >>> 0. Inicializacion de sesion (6545 / 56339 / 7004)
BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR
    dbms_output.put_line('Init OK');
END;
/

PROMPT >>> 1. PRE - estado actual
SELECT delivery_detail_id, source_line_id, inventory_item_id, released_status,
       requested_quantity, requested_quantity2, src_requested_quantity2, picked_quantity2, shipped_quantity2,
       last_update_date, last_updated_by
  FROM wsh_delivery_details
 WHERE delivery_detail_id IN (24832172, 24832173);

PROMPT >>> 2. Backup
CREATE TABLE bolinf.bkp_wdd_101646_20261020 AS
SELECT * FROM wsh_delivery_details
 WHERE delivery_detail_id IN (24832172, 24832173);

SELECT COUNT(*) filas_backup FROM bolinf.bkp_wdd_101646_20261020;

PROMPT >>> 3. UPDATE (guard: solo si sigue en 300, en backorder y sin pick)
UPDATE wsh_delivery_details
   SET requested_quantity2 = 720,
       last_update_date    = SYSDATE,
       last_updated_by     = 6545
 WHERE delivery_detail_id  = 24832172
   AND requested_quantity  = 180
   AND requested_quantity2 = 300
   AND released_status     = 'B'
   AND picked_quantity IS NULL;

UPDATE wsh_delivery_details
   SET requested_quantity2 = 221.8104,
       last_update_date    = SYSDATE,
       last_updated_by     = 6545
 WHERE delivery_detail_id  = 24832173
   AND requested_quantity  = 126
   AND requested_quantity2 = 300
   AND released_status     = 'B'
   AND picked_quantity IS NULL;

PROMPT >>> 4. POST - validar: 720 y 221.8104 (= src_requested_quantity2)
SELECT delivery_detail_id, requested_quantity, requested_quantity2, src_requested_quantity2,
       CASE WHEN requested_quantity2 = src_requested_quantity2 THEN 'OK' ELSE 'REVISAR' END control
  FROM wsh_delivery_details
 WHERE delivery_detail_id IN (24832172, 24832173);

-- COMMIT;

-- ===================== ROLLBACK (si hiciera falta despues del COMMIT) =====================
-- UPDATE wsh_delivery_details d
--    SET (requested_quantity2, last_update_date, last_updated_by) =
--        (SELECT b.requested_quantity2, b.last_update_date, b.last_updated_by
--           FROM bolinf.bkp_wdd_101646_20261020 b WHERE b.delivery_detail_id = d.delivery_detail_id)
--  WHERE d.delivery_detail_id IN (24832172, 24832173);
-- COMMIT;

PROMPT ===== FIN =====
SPOOL OFF
