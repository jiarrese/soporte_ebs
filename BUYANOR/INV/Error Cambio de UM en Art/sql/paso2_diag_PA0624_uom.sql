-- =====================================================================
-- Buyanor - Diagnostico articulo PA0624: UOM primaria / FRM-40654
-- Paso 2 (solo lectura). Ejecutar con F5 en TOAD (usuario APPS).
-- Salida: ..\salidas\paso2_diag_PA0624_uom.txt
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
SPOOL "D:\soporte_ebs\BUYANOR\INV\Error Cambio de UM en Art\salidas\paso2_diag_PA0624_uom.txt"

PROMPT >>> 1. Usuario 2660 (quien actualizo el 16/10)
SELECT user_id, user_name, description FROM fnd_user WHERE user_id = 2660;

PROMPT >>> 2. Atributos dual UOM / precio por org
SELECT mp.organization_code org, msi.primary_uom_code prim, msi.secondary_uom_code sec,
       msi.tracking_quantity_ind trk, msi.ont_pricing_qty_source prc,
       msi.secondary_default_ind sdef, msi.dual_uom_deviation_high dev_hi, msi.dual_uom_deviation_low dev_lo,
       msi.dual_uom_control duc, msi.unit_of_issue uoi,
       msi.lot_control_code lot, msi.serial_number_control_code ser,
       msi.mtl_transactions_enabled_flag trx_en, msi.stock_enabled_flag stk,
       msi.customer_order_enabled_flag oe, msi.purchasing_enabled_flag po
FROM mtl_system_items_b msi, mtl_parameters mp
WHERE msi.segment1 = 'PA0624'
  AND mp.organization_id = msi.organization_id
ORDER BY mp.organization_code;

PROMPT >>> 3. Nivel de control: significado de los valores
SELECT lookup_type, lookup_code, meaning
FROM fnd_lookup_values
WHERE lookup_type IN ('ITEM_CONTROL_LEVEL_GUI','ITEM_CONTROL_LEVEL')
  AND language = 'ESA'
ORDER BY lookup_type, lookup_code;

PROMPT >>> 4. Nivel de control de atributos dual UOM / precio
SELECT attribute_name, control_level
FROM mtl_item_attributes
WHERE attribute_name IN ('MTL_SYSTEM_ITEMS.ONT_PRICING_QTY_SOURCE',
                         'MTL_SYSTEM_ITEMS.SECONDARY_DEFAULT_IND',
                         'MTL_SYSTEM_ITEMS.DUAL_UOM_DEVIATION_HIGH',
                         'MTL_SYSTEM_ITEMS.DUAL_UOM_DEVIATION_LOW',
                         'MTL_SYSTEM_ITEMS.DUAL_UOM_CONTROL',
                         'MTL_SYSTEM_ITEMS.UNIT_OF_ISSUE')
ORDER BY attribute_name;

PROMPT >>> 5. Otros items de OMA con UOM primaria distinta entre maestra y org hija (cuantos, por org)
SELECT mp.organization_code, COUNT(*) cant
FROM mtl_system_items_b m, mtl_system_items_b c, mtl_parameters mp
WHERE m.organization_id = 101
  AND c.inventory_item_id = m.inventory_item_id
  AND c.organization_id <> 101
  AND c.primary_uom_code <> m.primary_uom_code
  AND mp.organization_id = c.organization_id
GROUP BY mp.organization_code
ORDER BY mp.organization_code;

PROMPT >>> 6. Muestra de 10 items con UOM primaria distinta maestra vs hija (para probar el form)
SELECT * FROM (
  SELECT m.segment1, m.primary_uom_code uom_oma, mp.organization_code, c.primary_uom_code uom_org,
         m.tracking_quantity_ind trk_oma, m.secondary_uom_code sec_oma
  FROM mtl_system_items_b m, mtl_system_items_b c, mtl_parameters mp
  WHERE m.organization_id = 101
    AND c.inventory_item_id = m.inventory_item_id
    AND c.organization_id <> 101
    AND c.primary_uom_code <> m.primary_uom_code
    AND mp.organization_id = c.organization_id
  ORDER BY m.last_update_date DESC)
WHERE ROWNUM <= 10;

PROMPT >>> 7. Items de OMA con tracking P y UOM secundaria informada (caso de OMA/BWM)
SELECT COUNT(*) cant
FROM mtl_system_items_b
WHERE organization_id = 101
  AND tracking_quantity_ind = 'P'
  AND secondary_uom_code IS NOT NULL;

PROMPT >>> 8. Muestra de 10 items con tracking P y secundaria informada
SELECT * FROM (
  SELECT segment1, primary_uom_code, secondary_uom_code, tracking_quantity_ind, ont_pricing_qty_source,
         TO_CHAR(last_update_date,'DD/MM/YYYY') upd
  FROM mtl_system_items_b
  WHERE organization_id = 101
    AND tracking_quantity_ind = 'P'
    AND secondary_uom_code IS NOT NULL
  ORDER BY last_update_date DESC)
WHERE ROWNUM <= 10;

PROMPT >>> 9. Vistas candidatas del form de asignacion a organizaciones
SELECT owner, view_name FROM all_views
WHERE view_name LIKE 'MTL%ORG%ASSIGN%' OR view_name LIKE 'MTL_ITEM_ORG%' OR view_name LIKE 'MTL%ORG_ASSIGN%'
ORDER BY view_name;

PROMPT >>> 10. Item en categorias por org (asignacion de categoria por defecto)
SELECT mp.organization_code, mcs.category_set_name, mc.concatenated_segments
FROM mtl_item_categories mic, mtl_parameters mp, mtl_category_sets_vl mcs, mtl_categories_kfv mc
WHERE mic.inventory_item_id = 5560968
  AND mp.organization_id = mic.organization_id
  AND mcs.category_set_id = mic.category_set_id
  AND mc.category_id = mic.category_id
ORDER BY mp.organization_code, mcs.category_set_name;

PROMPT >>> 11. Locks activos sobre MTL_SYSTEM_ITEMS_B
SELECT s.sid, s.serial#, s.username, s.osuser, s.machine, s.module, s.action,
       TO_CHAR(s.logon_time,'DD/MM/YYYY HH24:MI') logon
FROM v$locked_object lo, dba_objects o, v$session s
WHERE o.object_id = lo.object_id
  AND o.object_name IN ('MTL_SYSTEM_ITEMS_B','MTL_SYSTEM_ITEMS_TL')
  AND s.sid = lo.session_id;

PROMPT ===== FIN =====
SPOOL OFF
