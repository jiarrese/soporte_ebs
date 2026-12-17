-- =====================================================================
-- Buyanor - Fix articulo PA0624 (inventory_item_id 5560968)
-- Paso 3: OMA (101) y BWM (2060) quedan igual que BPA (1643):
--         primaria UTF / secundaria Un / seguimiento PS / precio = el de BPA
-- Solo cambia TRACKING_QUANTITY_IND y ONT_PRICING_QTY_SOURCE (el resto ya coincide con BPA).
-- Ejecutar con F5 en TOAD. NO hace COMMIT: revisar la salida y recien ahi COMMIT en TOAD.
-- Salida: ..\salidas\paso3_fix_PA0624_dual_uom.txt
-- Rollback: paso3_rollback_PA0624_dual_uom.sql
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
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\INV\Error Cambio de UM en Art\salidas\paso3_fix_PA0624_dual_uom.txt"

PROMPT >>> 1. Backup BOLINF (las 7 orgs del item)
CREATE TABLE bolinf.bkp_msi_pa0624_20261020 AS
SELECT * FROM mtl_system_items_b WHERE inventory_item_id = 5560968;

SELECT COUNT(*) filas_backup FROM bolinf.bkp_msi_pa0624_20261020;

PROMPT >>> 2. PRE - estado actual OMA / BPA / BWM
SELECT mp.organization_code org, msi.primary_uom_code prim, msi.secondary_uom_code sec,
       msi.tracking_quantity_ind trk, msi.ont_pricing_qty_source prc, msi.secondary_default_ind sdef,
       msi.dual_uom_control duc, msi.dual_uom_deviation_high dev_hi, msi.dual_uom_deviation_low dev_lo,
       TO_CHAR(msi.last_update_date,'DD/MM/YYYY HH24:MI:SS') upd, msi.last_updated_by
FROM mtl_system_items_b msi, mtl_parameters mp
WHERE msi.inventory_item_id = 5560968
  AND msi.organization_id IN (101, 1643, 2060)
  AND mp.organization_id = msi.organization_id
ORDER BY mp.organization_code;

PROMPT >>> 3. UPDATE OMA y BWM copiando seguimiento y precio de BPA (esperado: 2 filas)
UPDATE mtl_system_items_b msi
   SET (tracking_quantity_ind, ont_pricing_qty_source) =
       (SELECT b.tracking_quantity_ind, b.ont_pricing_qty_source
          FROM mtl_system_items_b b
         WHERE b.inventory_item_id = 5560968
           AND b.organization_id = 1643),
       last_update_date = SYSDATE,
       last_updated_by  = 6545
 WHERE msi.inventory_item_id = 5560968
   AND msi.organization_id IN (101, 2060)
   AND msi.primary_uom_code = 'UTF'
   AND msi.secondary_uom_code = 'Un'
   AND msi.tracking_quantity_ind = 'P';

PROMPT >>> 4. POST - OMA / BPA / BWM deben quedar identicos en prim/sec/trk/prc/sdef/duc
SELECT mp.organization_code org, msi.primary_uom_code prim, msi.secondary_uom_code sec,
       msi.tracking_quantity_ind trk, msi.ont_pricing_qty_source prc, msi.secondary_default_ind sdef,
       msi.dual_uom_control duc, msi.dual_uom_deviation_high dev_hi, msi.dual_uom_deviation_low dev_lo,
       TO_CHAR(msi.last_update_date,'DD/MM/YYYY HH24:MI:SS') upd, msi.last_updated_by
FROM mtl_system_items_b msi, mtl_parameters mp
WHERE msi.inventory_item_id = 5560968
  AND msi.organization_id IN (101, 1643, 2060)
  AND mp.organization_id = msi.organization_id
ORDER BY mp.organization_code;

PROMPT >>> 5. Control - items de OMA con seguimiento P y secundaria informada (esperado: 0)
SELECT COUNT(*) cant
FROM mtl_system_items_b
WHERE organization_id = 101
  AND tracking_quantity_ind = 'P'
  AND secondary_uom_code IS NOT NULL;

PROMPT >>> 6. Control - orgs sin cambios (BAJ/BFP/BTA/BUY deben seguir Un / P / P)
SELECT mp.organization_code org, msi.primary_uom_code prim, msi.secondary_uom_code sec,
       msi.tracking_quantity_ind trk, msi.ont_pricing_qty_source prc
FROM mtl_system_items_b msi, mtl_parameters mp
WHERE msi.inventory_item_id = 5560968
  AND msi.organization_id NOT IN (101, 1643, 2060)
  AND mp.organization_id = msi.organization_id
ORDER BY mp.organization_code;

PROMPT >>> SIN COMMIT. Si el POST esta OK -> COMMIT en TOAD. Si no -> ROLLBACK.
PROMPT ===== FIN =====
SPOOL OFF
