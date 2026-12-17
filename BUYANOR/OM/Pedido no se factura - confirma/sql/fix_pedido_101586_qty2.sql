-- =====================================================================
-- FIX pedido 101586 (Sweaters) - Buyanor org 824 / inv org 1748
-- Corrige requested_quantity2 (Kg) del saldo de backorder
--   24834217 PH0106 120 Un : 324 Kg -> 684 (x5.7)
-- Origen: 10.1 confirmada 240 Un / 1728 Kg (debia 1368) -> saldo hereda 2052-1728=324
-- Backup: bolinf.bkp_wdd_101586_20261022
-- Ejecutar con F5 en TOAD. COMMIT COMENTADO: revisar bloque 4 y recien ahi COMMIT.
-- Salida: D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\fix_pedido_101586_qty2.txt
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
SPOOL "D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\fix_pedido_101586_qty2.txt"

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
 WHERE delivery_detail_id = 24834217;

PROMPT >>> 2. Backup
CREATE TABLE bolinf.bkp_wdd_101586_20261022 AS
SELECT * FROM wsh_delivery_details
 WHERE delivery_detail_id = 24834217;

SELECT COUNT(*) filas_backup FROM bolinf.bkp_wdd_101586_20261022;

PROMPT >>> 3. UPDATE (guard: solo si sigue en 324, en backorder y sin pick)
UPDATE wsh_delivery_details
   SET requested_quantity2 = 684,
       last_update_date    = SYSDATE,
       last_updated_by     = 6545
 WHERE delivery_detail_id  = 24834217
   AND requested_quantity  = 120
   AND requested_quantity2 = 324
   AND released_status     = 'B'
   AND picked_quantity IS NULL;

PROMPT >>> 4. POST - validar: 684 = conversion del item
SELECT delivery_detail_id, requested_quantity, requested_quantity2,
       ROUND(inv_convert.inv_um_convert(inventory_item_id, 5, requested_quantity,
             requested_quantity_uom, requested_quantity_uom2, NULL, NULL), 5) kg_esperado,
       CASE WHEN ABS(requested_quantity2 - inv_convert.inv_um_convert(inventory_item_id, 5, requested_quantity,
             requested_quantity_uom, requested_quantity_uom2, NULL, NULL)) <= 0.001 THEN 'OK' ELSE 'REVISAR' END control
  FROM wsh_delivery_details
 WHERE delivery_detail_id = 24834217;

-- COMMIT;

-- ===================== ROLLBACK (si hiciera falta despues del COMMIT) =====================
-- UPDATE wsh_delivery_details d
--    SET (requested_quantity2, last_update_date, last_updated_by) =
--        (SELECT b.requested_quantity2, b.last_update_date, b.last_updated_by
--           FROM bolinf.bkp_wdd_101586_20261022 b WHERE b.delivery_detail_id = d.delivery_detail_id)
--  WHERE d.delivery_detail_id = 24834217;
-- COMMIT;

PROMPT ===== FIN =====
SPOOL OFF
