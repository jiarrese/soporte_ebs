-- Diagnostico UTF en remito Buyanor (ORG_ID 824) - item PA0624
-- Correr con F5 en TOAD. Salida: salidas\diag_utf_remito.txt
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\OM\Impresion Remito UTF\salidas\diag_utf_remito.txt"

PROMPT >>> 1. Setup del item PA0624 (UOM primaria/secundaria, dual UOM)
SELECT msi.organization_id, msi.segment1, msi.primary_uom_code,
       DUMP(msi.primary_uom_code) dump_primary,
       msi.secondary_uom_code, msi.tracking_quantity_ind,
       msi.secondary_default_ind, msi.ont_pricing_qty_source
FROM   mtl_system_items_b msi
WHERE  msi.segment1 = 'PA0624';

PROMPT >>> 2. Ultimas transacciones con remito del PA0624 (lo que lee el report)
SELECT * FROM (
  SELECT mmt.transaction_id, mmt.organization_id, mmt.waybill_airbill,
         mmt.transaction_date, mmt.transaction_uom,
         mmt.transaction_quantity, mmt.primary_quantity,
         mmt.secondary_uom_code, mmt.secondary_transaction_quantity,
         msi.primary_uom_code,
         DECODE(msi.primary_uom_code,'UP',mmt.secondary_uom_code,'Paq',mmt.secondary_uom_code,
                'Bot',mmt.secondary_uom_code,'UTF',mmt.secondary_uom_code,msi.primary_uom_code) uom_que_deberia_salir,
         DECODE(msi.primary_uom_code,'UP',ABS(mmt.secondary_transaction_quantity),'Paq',ABS(mmt.secondary_transaction_quantity),
                'Bot',ABS(mmt.secondary_transaction_quantity),'UTF',ABS(mmt.secondary_transaction_quantity),ABS(mmt.transaction_quantity)) cant_que_deberia_salir
  FROM   mtl_material_transactions mmt, mtl_system_items_b msi
  WHERE  msi.inventory_item_id = mmt.inventory_item_id
  AND    msi.organization_id   = mmt.organization_id
  AND    msi.segment1          = 'PA0624'
  AND    mmt.waybill_airbill IS NOT NULL
  ORDER  BY mmt.transaction_id DESC
) WHERE ROWNUM <= 30;

PROMPT >>> 3. Organizaciones de inventario de esas transacciones y su UO
SELECT DISTINCT ood.organization_id, ood.organization_code, ood.organization_name, ood.operating_unit
FROM   org_organization_definitions ood
WHERE  ood.organization_id IN (SELECT mmt.organization_id
                               FROM mtl_material_transactions mmt, mtl_system_items_b msi
                               WHERE msi.inventory_item_id = mmt.inventory_item_id
                               AND msi.organization_id = mmt.organization_id
                               AND msi.segment1 = 'PA0624'
                               AND mmt.waybill_airbill IS NOT NULL);

PROMPT >>> 4. UOM UTF definida
SELECT uom_code, unit_of_measure, uom_class, base_uom_flag, disable_date
FROM   mtl_units_of_measure
WHERE  UPPER(uom_code) = 'UTF';

PROMPT ===== FIN =====
SPOOL OFF
