-- =====================================================================
-- TPR - SC UDM Pallet - PASO 2
-- Detalle de reglas 2760 / 2761 (XX_PO_..._CHANGE_UNIT (PC% - Pallet))
-- y quien usa articulos PC% / PA% con UDM Pallet en SC (por UO).
-- Solo SELECTs. F5 en TOAD. Salida: salidas\diag_uom_pallet_sc_paso2.txt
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
SPOOL "D:\soporte_ebs\TPR\PO\Cambio unidad de medida en SC\salidas\diag_uom_pallet_sc_paso2.txt"

PROMPT >>> 1. Condicion exacta de las reglas 2760 / 2761 (texto y bytes)
SELECT r.id || ' | ' || r.description || ' | [' || r.condition || '] | len=' || LENGTH(r.condition) linea
  FROM fnd_form_custom_rules r
 WHERE r.id IN (2760, 2761);

SELECT r.id || ' | ' || DUMP(r.condition, 1016) linea
  FROM fnd_form_custom_rules r
 WHERE r.id IN (2760, 2761);

PROMPT >>> 2. Todas las acciones de las reglas 2760 / 2761
SELECT a.rule_id || ' | act=' || a.action_id || ' | seq=' || a.sequence || ' | en=' || a.enabled
       || ' | tipo=' || a.action_type || ' | obj=' || a.object_type || ' | target=' || a.target_object
       || ' | prop=' || a.property_name || ' | valor=[' || a.property_value || ']'
       || ' | builtin=' || a.builtin_type || ' | args=[' || a.builtin_arguments || ']'
       || ' | msg=[' || a.message_text || '] | lang=' || a.language linea
  FROM fnd_form_custom_actions a
 WHERE a.rule_id IN (2760, 2761)
 ORDER BY a.rule_id, a.sequence;

PROMPT >>> 3. Lineas de SC desde 01/06/2022 con articulo PC% o PA%, por UO / prefijo / UDM
SELECT prl.org_id
       || ' | ' || SUBSTR(msi.segment1, 1, 2)
       || ' | ' || prl.unit_meas_lookup_code
       || ' | ' || prh.type_lookup_code
       || ' | lineas=' || COUNT(*)
       || ' | desde=' || TO_CHAR(MIN(prl.creation_date), 'DD/MM/YYYY')
       || ' | hasta=' || TO_CHAR(MAX(prl.creation_date), 'DD/MM/YYYY') linea
  FROM po_requisition_lines_all   prl
     , po_requisition_headers_all prh
     , mtl_system_items_b         msi
 WHERE prh.requisition_header_id = prl.requisition_header_id
   AND msi.inventory_item_id     = prl.item_id
   AND msi.organization_id       = prl.destination_organization_id
   AND prl.creation_date        >= TO_DATE('01/06/2022', 'DD/MM/YYYY')
   AND (msi.segment1 LIKE 'PC%' OR msi.segment1 LIKE 'PA%')
 GROUP BY prl.org_id, SUBSTR(msi.segment1, 1, 2), prl.unit_meas_lookup_code, prh.type_lookup_code
 ORDER BY 1;

PROMPT >>> 4. Articulos PC% habilitados para compras (muestra, por org)
SELECT ood.operating_unit || ' | ' || ood.organization_code || ' | ' || msi.segment1
       || ' | ' || msi.primary_unit_of_measure || ' | ' || msi.description linea
  FROM mtl_system_items_b           msi
     , org_organization_definitions ood
 WHERE ood.organization_id         = msi.organization_id
   AND msi.segment1             LIKE 'PC%'
   AND msi.purchasing_enabled_flag = 'Y'
   AND ROWNUM                     <= 100;

PROMPT >>> 5. UDM Pallet y similares (todas las traducciones)
SELECT u.language || ' | ' || u.uom_code || ' | ' || u.unit_of_measure || ' | ' || u.unit_of_measure_tl
       || ' | ' || u.uom_class || ' | baja=' || TO_CHAR(u.disable_date, 'DD/MM/YYYY') linea
  FROM mtl_units_of_measure_tl u
 WHERE UPPER(u.unit_of_measure) LIKE 'PA%'
    OR UPPER(u.unit_of_measure_tl) LIKE 'PA%'
    OR UPPER(u.uom_code) LIKE 'PA%'
    OR UPPER(u.uom_code) LIKE 'PC%';

PROMPT ===== FIN =====
SPOOL OFF
