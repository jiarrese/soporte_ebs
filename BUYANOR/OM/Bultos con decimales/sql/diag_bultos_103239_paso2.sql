/* =====================================================================
   BUYANOR (org_id 824 / org inv 1748) - Bultos con decimales - PASO 2
   Origen del stock fraccionado en PH10166 y alcance en otros articulos.
   Solo SELECT. Ejecutar con F5 en TOAD (despues del paso 1).
   Salida: D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\diag_bultos_103239_paso2.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 4000
SET PAGESIZE 50000
SET LONG 200000
SET LONGCHUNKSIZE 200000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\diag_bultos_103239_paso2.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/

PROMPT >>> 1. Flag Indivisible y decimales de los articulos dual UOM del pedido
SELECT msi.segment1, msi.inventory_item_id, msi.primary_uom_code, msi.secondary_uom_code,
       msi.tracking_quantity_ind, msi.secondary_default_ind, msi.indivisible_flag,
       msi.lot_control_code, msi.lot_divisible_flag
  FROM mtl_system_items_b msi
 WHERE msi.organization_id = 1748
   AND msi.inventory_item_id IN (502185, 2260961, 502190, 502205, 4108916, 4067834, 4067835,
                                 4067837, 4067838, 4074414, 4074415, 4118992, 4047567)
 ORDER BY msi.segment1;

PROMPT >>> 2. Resumen Indivisible en org 1748 (articulos activos vendibles, por UOM primaria)
SELECT msi.primary_uom_code, msi.tracking_quantity_ind, NVL(msi.indivisible_flag,'N') indivisible, COUNT(*) cant
  FROM mtl_system_items_b msi
 WHERE msi.organization_id = 1748
   AND msi.customer_order_enabled_flag = 'Y'
   AND msi.inventory_item_status_code <> 'Inactive'
 GROUP BY msi.primary_uom_code, msi.tracking_quantity_ind, NVL(msi.indivisible_flag,'N')
 ORDER BY 1,2,3;

PROMPT >>> 3. Stock disponible PH10166 (detalle por subinv/lote)
SELECT moqd.subinventory_code, moqd.locator_id, moqd.lot_number,
       SUM(moqd.primary_transaction_quantity) qty_un, SUM(moqd.secondary_transaction_quantity) qty_kg
  FROM mtl_onhand_quantities_detail moqd
 WHERE moqd.organization_id = 1748
   AND moqd.inventory_item_id = 502185
 GROUP BY moqd.subinventory_code, moqd.locator_id, moqd.lot_number
 ORDER BY 1,3;

PROMPT >>> 4. Ultimos 120 dias: transacciones PH10166 con cantidad Un no entera
SELECT mmt.transaction_id, mmt.transaction_date, mtt.transaction_type_name, mmt.transaction_source_type_id,
       mmt.subinventory_code, mmt.transaction_quantity, mmt.transaction_uom, mmt.primary_quantity,
       mmt.secondary_transaction_quantity, mmt.secondary_uom_code, mmt.source_code, mmt.transaction_reference,
       mmt.created_by
  FROM mtl_material_transactions mmt, mtl_transaction_types mtt
 WHERE mtt.transaction_type_id = mmt.transaction_type_id
   AND mmt.organization_id = 1748
   AND mmt.inventory_item_id = 502185
   AND mmt.transaction_date > SYSDATE - 120
   AND mmt.primary_quantity <> TRUNC(mmt.primary_quantity)
 ORDER BY mmt.transaction_date;

PROMPT >>> 5. Org 1748: articulos con stock fraccionado en UOM primaria Un
SELECT msi.segment1, msi.description, msi.tracking_quantity_ind, NVL(msi.indivisible_flag,'N') indivisible,
       SUM(moqd.primary_transaction_quantity) qty_un, SUM(moqd.secondary_transaction_quantity) qty_sec
  FROM mtl_onhand_quantities_detail moqd, mtl_system_items_b msi
 WHERE msi.inventory_item_id = moqd.inventory_item_id
   AND msi.organization_id = moqd.organization_id
   AND moqd.organization_id = 1748
   AND msi.primary_uom_code = 'Un'
 GROUP BY msi.segment1, msi.description, msi.tracking_quantity_ind, NVL(msi.indivisible_flag,'N')
HAVING SUM(moqd.primary_transaction_quantity) <> TRUNC(SUM(moqd.primary_transaction_quantity))
 ORDER BY msi.segment1;

PROMPT >>> 6. Org 1748: tipos de transaccion que generan Un fraccionadas (ultimos 180 dias)
SELECT mtt.transaction_type_name, msi.tracking_quantity_ind, COUNT(*) cant, COUNT(DISTINCT mmt.inventory_item_id) articulos
  FROM mtl_material_transactions mmt, mtl_transaction_types mtt, mtl_system_items_b msi
 WHERE mtt.transaction_type_id = mmt.transaction_type_id
   AND msi.inventory_item_id = mmt.inventory_item_id
   AND msi.organization_id = mmt.organization_id
   AND mmt.organization_id = 1748
   AND msi.primary_uom_code = 'Un'
   AND mmt.transaction_date > SYSDATE - 180
   AND mmt.primary_quantity <> TRUNC(mmt.primary_quantity)
 GROUP BY mtt.transaction_type_name, msi.tracking_quantity_ind
 ORDER BY cant DESC;

PROMPT >>> 7. Org 1748: entregas con Un fraccionadas (ultimos 180 dias)
SELECT msi.segment1, COUNT(*) lineas, MIN(wdd.last_update_date) desde, MAX(wdd.last_update_date) hasta
  FROM wsh_delivery_details wdd, mtl_system_items_b msi
 WHERE msi.inventory_item_id = wdd.inventory_item_id
   AND msi.organization_id = wdd.organization_id
   AND wdd.organization_id = 1748
   AND wdd.source_code = 'OE'
   AND wdd.requested_quantity_uom = 'Un'
   AND wdd.released_status = 'C'
   AND wdd.shipped_quantity <> TRUNC(wdd.shipped_quantity)
   AND wdd.last_update_date > SYSDATE - 180
 GROUP BY msi.segment1
 ORDER BY 2 DESC;

PROMPT >>> 8. Linea pendiente 2.2 del pedido (backorder 5.1 Un)
SELECT wdd.delivery_detail_id, wdd.source_line_id, wdd.requested_quantity, wdd.requested_quantity2,
       wdd.released_status, wdd.subinventory, wdd.lot_number
  FROM wsh_delivery_details wdd
 WHERE wdd.source_line_id = 47480074;

PROMPT >>> 9. Definicion vista del remito (BULTOS)
SELECT text FROM all_views WHERE owner = 'BOLINF' AND view_name = 'XX_INV_DETALLE_REMITOS_V';

PROMPT ===== FIN =====
SPOOL OFF
