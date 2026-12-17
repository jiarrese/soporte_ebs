-- =====================================================================
-- Buyanor - ROLLBACK fix PA0624 (solo si ya se hizo COMMIT del paso 3)
-- Restaura TRACKING_QUANTITY_IND / ONT_PRICING_QTY_SOURCE / LAST_UPDATE_* de OMA y BWM
-- desde bolinf.bkp_msi_pa0624_20261020. NO hace COMMIT.
-- Salida: ..\salidas\paso3_rollback_PA0624_dual_uom.txt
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
SPOOL "D:\soporte_ebs\BUYANOR\INV\Error Cambio de UM en Art\salidas\paso3_rollback_PA0624_dual_uom.txt"

PROMPT >>> 1. UPDATE desde backup (esperado: 2 filas)
UPDATE mtl_system_items_b msi
   SET (tracking_quantity_ind, ont_pricing_qty_source, last_update_date, last_updated_by) =
       (SELECT k.tracking_quantity_ind, k.ont_pricing_qty_source, k.last_update_date, k.last_updated_by
          FROM bolinf.bkp_msi_pa0624_20261020 k
         WHERE k.inventory_item_id = msi.inventory_item_id
           AND k.organization_id = msi.organization_id)
 WHERE msi.inventory_item_id = 5560968
   AND msi.organization_id IN (101, 2060);

PROMPT >>> 2. POST - debe coincidir con el backup
SELECT 'ACTUAL' src, organization_id, tracking_quantity_ind, ont_pricing_qty_source,
       TO_CHAR(last_update_date,'DD/MM/YYYY HH24:MI:SS') upd, last_updated_by
FROM mtl_system_items_b WHERE inventory_item_id = 5560968 AND organization_id IN (101, 2060)
UNION ALL
SELECT 'BACKUP', organization_id, tracking_quantity_ind, ont_pricing_qty_source,
       TO_CHAR(last_update_date,'DD/MM/YYYY HH24:MI:SS'), last_updated_by
FROM bolinf.bkp_msi_pa0624_20261020 WHERE organization_id IN (101, 2060)
ORDER BY 2, 1;

PROMPT >>> SIN COMMIT. Si coincide -> COMMIT en TOAD.
PROMPT ===== FIN =====
SPOOL OFF
