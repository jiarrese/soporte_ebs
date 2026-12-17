-- Diagnostico UOM personalizacion Transacciones de Material (GME) - Lote 7009 org 2040
-- Correr con F5 en TOAD. Salida: salidas\diag_uom_lote_7009_v2.txt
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
SPOOL "D:\soporte_ebs\BUYANOR\OPM\Personalizacion Toallitas\salidas\diag_uom_lote_7009_v2.txt"

PROMPT >>> 0. Lotes 7009 en todas las organizaciones
SELECT bh.batch_id, bh.batch_no, bh.organization_id, mp.organization_code, bh.batch_type, bh.batch_status, bh.plan_start_date
  FROM gme_batch_header bh, mtl_parameters mp
 WHERE mp.organization_id = bh.organization_id
   AND bh.batch_no LIKE '%7009%'
 ORDER BY bh.organization_id;

PROMPT >>> 1. Lineas del lote 7009 con UOM primaria/secundaria y conversion desde 1 PAL
SELECT bh.batch_no, bh.organization_id org_id,
       DECODE(md.line_type,-1,'INGR',1,'PROD',2,'SUBP') tipo, md.line_no,
       msi.segment1 item, msi.description,
       md.dtl_um, msi.primary_uom_code uom_prim, msi.secondary_uom_code uom_sec,
       msi.tracking_quantity_ind track, msi.secondary_default_ind sec_def,
       inv_convert.inv_um_convert(md.inventory_item_id,NULL,1,'PAL','UP' ,NULL,NULL) pal_a_up,
       inv_convert.inv_um_convert(md.inventory_item_id,NULL,1,'PAL','Paq',NULL,NULL) pal_a_paq,
       inv_convert.inv_um_convert(md.inventory_item_id,NULL,1,'PAL','UTF',NULL,NULL) pal_a_utf,
       inv_convert.inv_um_convert(md.inventory_item_id,NULL,1,'PAL',msi.primary_uom_code,NULL,NULL) pal_a_prim,
       inv_convert.inv_um_convert(md.inventory_item_id,NULL,1,'PAL',md.dtl_um,NULL,NULL) pal_a_dtl_um
  FROM gme_batch_header bh, gme_material_details md, mtl_system_items_b msi
 WHERE LTRIM(TRIM(bh.batch_no),'0') = '7009'
   AND md.batch_id = bh.batch_id
   AND msi.inventory_item_id = md.inventory_item_id
   AND msi.organization_id = md.organization_id
 ORDER BY md.line_type, md.line_no;

PROMPT >>> 2. Conversiones especificas de articulo (PAL/UTF/UP/Paq/UN)
SELECT msi.segment1 item, c.uom_code, c.uom_class, c.conversion_rate, c.disable_date
  FROM gme_batch_header bh, gme_material_details md, mtl_system_items_b msi, mtl_uom_conversions c
 WHERE LTRIM(TRIM(bh.batch_no),'0') = '7009'
   AND md.batch_id = bh.batch_id
   AND msi.inventory_item_id = md.inventory_item_id AND msi.organization_id = md.organization_id
   AND c.inventory_item_id IN (0, md.inventory_item_id)
   AND UPPER(c.uom_code) IN ('PAL','UTF','UP','PAQ','UN')
 ORDER BY msi.segment1, c.inventory_item_id, c.uom_code;

PROMPT >>> 3. Conversiones entre clases del articulo
SELECT msi.segment1 item, cc.from_uom_code, cc.to_uom_code, cc.conversion_rate, cc.disable_date
  FROM gme_batch_header bh, gme_material_details md, mtl_system_items_b msi, mtl_uom_class_conversions cc
 WHERE LTRIM(TRIM(bh.batch_no),'0') = '7009'
   AND md.batch_id = bh.batch_id
   AND msi.inventory_item_id = md.inventory_item_id AND msi.organization_id = md.organization_id
   AND cc.inventory_item_id = md.inventory_item_id
 ORDER BY msi.segment1;

PROMPT >>> 4. Personalizaciones del form GMEMATTX / GMEBDTED que usan inv_um_convert
SELECT f.form_name, f.function_name, f.sequence, f.description, f.enabled,
       a.target_object, a.property_name, a.argument_type, a.property_value
  FROM fnd_form_custom_rules f, fnd_form_custom_actions a
 WHERE a.rule_id = f.id
   AND UPPER(a.property_value) LIKE '%INV_UM_CONVERT%'
 ORDER BY f.form_name, f.sequence;

PROMPT ===== FIN =====
SPOOL OFF
