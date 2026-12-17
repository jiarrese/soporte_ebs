-- Impacto de cambiar 'UP' fijo por UOM primaria en personalizacion GMETTMTX seq 40
-- Articulos de org <> 2040 con conversion PAL especifica donde PAL->UP difiere de PAL->primaria
-- Correr con F5 en TOAD. Salida: salidas\chk_impacto_uom_primaria.txt
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
SET COLSEP ";"
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\OPM\Personalizacion Toallitas\salidas\chk_impacto_uom_primaria.txt"

PROMPT >>> 1. Articulos con conversion PAL especifica: PAL->UP vs PAL->primaria (solo los que difieren)
SELECT * FROM (
SELECT mp.organization_code org, msi.organization_id, msi.segment1 item, SUBSTR(msi.description,1,60) descr,
       msi.primary_uom_code uom_prim, msi.secondary_uom_code uom_sec,
       inv_convert.inv_um_convert(msi.inventory_item_id,NULL,1,'PAL','UP',NULL,NULL) pal_a_up,
       inv_convert.inv_um_convert(msi.inventory_item_id,NULL,1,'PAL',msi.primary_uom_code,NULL,NULL) pal_a_prim
  FROM mtl_system_items_b msi, mtl_parameters mp
 WHERE mp.organization_id = msi.organization_id
   AND msi.organization_id <> 2040
   AND EXISTS (SELECT 1 FROM gme_material_details md
                WHERE md.inventory_item_id = msi.inventory_item_id
                  AND md.organization_id = msi.organization_id
                  AND md.line_type = 1)
   AND EXISTS (SELECT 1 FROM mtl_uom_conversions c
                WHERE c.inventory_item_id = msi.inventory_item_id
                  AND c.uom_code = 'PAL' AND c.disable_date IS NULL)
) WHERE NVL(pal_a_up,-1) <> NVL(pal_a_prim,-1)
 ORDER BY org, item;

PROMPT >>> 2. Resumen por UOM primaria de productos con conversion PAL (org <> 2040)
SELECT mp.organization_code org, msi.primary_uom_code, COUNT(*) cant
  FROM mtl_system_items_b msi, mtl_parameters mp
 WHERE mp.organization_id = msi.organization_id
   AND msi.organization_id <> 2040
   AND EXISTS (SELECT 1 FROM gme_material_details md
                WHERE md.inventory_item_id = msi.inventory_item_id
                  AND md.organization_id = msi.organization_id AND md.line_type = 1)
   AND EXISTS (SELECT 1 FROM mtl_uom_conversions c
                WHERE c.inventory_item_id = msi.inventory_item_id
                  AND c.uom_code = 'PAL' AND c.disable_date IS NULL)
 GROUP BY mp.organization_code, msi.primary_uom_code
 ORDER BY 1,2;

PROMPT ===== FIN =====
SPOOL OFF
