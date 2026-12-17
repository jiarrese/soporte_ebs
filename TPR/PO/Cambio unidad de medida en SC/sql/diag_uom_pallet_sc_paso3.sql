-- =====================================================================
-- TPR - SC UDM Pallet - PASO 3
-- Datos del articulo PANTAL_11_0100 / 0102: UDM por org, unidad de
-- emision, conversiones, ASL y orgs de inventario de TPR UO.
-- Solo SELECTs. F5 en TOAD. Salida: salidas\diag_uom_pallet_sc_paso3.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 1000
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\PO\Cambio unidad de medida en SC\salidas\diag_uom_pallet_sc_paso3.txt"

PROMPT >>> 1. Organizaciones de inventario de TPR UO (896)
SELECT ood.organization_id || ' | ' || ood.organization_code || ' | ' || ood.organization_name
       || ' | OU=' || ood.operating_unit linea
  FROM org_organization_definitions ood
 WHERE ood.operating_unit = 896
    OR UPPER(ood.organization_name) LIKE '%PUERTO ROSARIO%';

PROMPT >>> 2. Articulo PANTAL_11_010% en todas las orgs
SELECT msi.inventory_item_id || ' | org=' || msi.organization_id || ' ' || ood.organization_code
       || ' | ' || msi.segment1
       || ' | prim=' || msi.primary_uom_code || '/' || msi.primary_unit_of_measure
       || ' | emision=' || msi.unit_of_issue
       || ' | sec=' || msi.secondary_uom_code
       || ' | compras=' || msi.purchasing_enabled_flag
       || ' | interno=' || msi.internal_order_enabled_flag
       || ' | upd=' || TO_CHAR(msi.last_update_date, 'DD/MM/YYYY') linea
  FROM mtl_system_items_b           msi
     , org_organization_definitions ood
 WHERE ood.organization_id(+) = msi.organization_id
   AND msi.segment1 LIKE 'PANTAL_11_010%'
 ORDER BY msi.segment1, msi.organization_id;

PROMPT >>> 3. Unidad de emision de los articulos PA% en TPR vs otros prefijos (control)
SELECT ood.organization_code || ' | ' || SUBSTR(msi.segment1, 1, 2)
       || ' | prim=' || msi.primary_unit_of_measure || ' | emision=' || NVL(msi.unit_of_issue, '(null)')
       || ' | cant=' || COUNT(*) linea
  FROM mtl_system_items_b           msi
     , org_organization_definitions ood
 WHERE ood.organization_id = msi.organization_id
   AND ood.operating_unit  = 896
   AND msi.purchasing_enabled_flag = 'Y'
   AND SUBSTR(msi.segment1, 1, 2) IN ('PA', 'PE', 'PI', 'PL', 'PO', 'PR', 'PU', 'CA', 'BO')
 GROUP BY ood.organization_code, SUBSTR(msi.segment1, 1, 2), msi.primary_unit_of_measure, msi.unit_of_issue
 ORDER BY 1;

PROMPT >>> 4. Conversiones de UDM del articulo (y conversiones estandar de Pallet)
SELECT NVL(TO_CHAR(c.inventory_item_id), 'STD') || ' | ' || c.uom_code || ' / ' || c.unit_of_measure
       || ' | clase=' || c.uom_class || ' | rate=' || c.conversion_rate
       || ' | baja=' || TO_CHAR(c.disable_date, 'DD/MM/YYYY') linea
  FROM mtl_uom_conversions c
 WHERE c.inventory_item_id IN (SELECT msi.inventory_item_id FROM mtl_system_items_b msi
                                WHERE msi.segment1 LIKE 'PANTAL_11_010%')
    OR (c.inventory_item_id = 0 AND c.uom_code IN ('PAL', 'Pv'));

PROMPT >>> 5. ASL del articulo (lista de proveedores aprobados) y UDM de compra
SELECT asl.asl_id || ' | owning_org=' || asl.owning_organization_id || ' | using_org=' || asl.using_organization_id
       || ' | vendor=' || asl.vendor_id || ' | item_prov=' || asl.primary_vendor_item
       || ' | uom_compra=' || att.purchasing_unit_of_measure linea
  FROM po_approved_supplier_list asl
     , po_asl_attributes         att
 WHERE att.asl_id(+) = asl.asl_id
   AND asl.item_id IN (SELECT msi.inventory_item_id FROM mtl_system_items_b msi
                        WHERE msi.segment1 LIKE 'PANTAL_11_010%');

PROMPT >>> 6. Estado actual de las reglas 2760 / 2761 en esta base
SELECT r.id || ' | seq=' || r.sequence || ' | enabled=' || r.enabled
       || ' | upd=' || TO_CHAR(r.last_update_date, 'DD/MM/YYYY HH24:MI') linea
  FROM fnd_form_custom_rules r
 WHERE r.id IN (2760, 2761);

PROMPT ===== FIN =====
SPOOL OFF
