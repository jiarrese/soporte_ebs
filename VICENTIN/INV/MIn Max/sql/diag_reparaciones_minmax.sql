-- =====================================================================
-- Vicentin - Diagnostico reparaciones / Min-Max / FIFO (EBS R12.1.3)
-- Consulta de Gaston (Consulta tecnica reparaciones, Min-Max y costeo FIFO)
-- Solo SELECT. Correr con F5 en TOAD.
-- Salida: D:\soporte_ebs\VICENTIN\INV\MIn Max\salidas\diag_reparaciones_minmax.txt
-- Filtro: organizaciones de inventario de la UO 83 (Vicentin)
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 500
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
END;
/

SPOOL "D:\soporte_ebs\VICENTIN\INV\MIn Max\salidas\diag_reparaciones_minmax.txt"

PROMPT >>> 00. Sesion (idioma) y UO de las organizaciones 103 y 104
SELECT USERENV('LANG') lang FROM dual;

SELECT hoi.organization_id,
       hou.name organizacion,
       hoi.org_information3 operating_unit
  FROM hr_organization_information hoi,
       hr_all_organization_units hou
 WHERE hou.organization_id = hoi.organization_id
   AND hoi.org_information_context = 'Accounting Information'
   AND hoi.organization_id IN (103,104)
 ORDER BY hoi.organization_id;

PROMPT >>> 01. Organizaciones de inventario UO 83 - metodo de costeo, EAM, WMS
SELECT ood.organization_id,
       ood.organization_code,
       ood.organization_name,
       mp.primary_cost_method,
       DECODE(mp.primary_cost_method,1,'STANDARD',2,'AVERAGE',5,'FIFO',6,'LIFO','OTRO') cost_method,
       mp.cost_organization_id,
       mp.eam_enabled_flag,
       mp.maint_organization_id,
       mp.wms_enabled_flag,
       mp.default_cost_group_id
  FROM org_organization_definitions ood,
       mtl_parameters mp
 WHERE mp.organization_id = ood.organization_id
   AND ood.operating_unit = 83
 ORDER BY ood.organization_code;

PROMPT >>> 02. Productos instalados (INV, PO, BOM, CST, WIP, EAM, MRP)
SELECT fa.application_short_name,
       fpi.status,
       DECODE(fpi.status,'I','Instalado','S','Compartido','N','No instalado',fpi.status) estado,
       fpi.patch_level
  FROM fnd_product_installations fpi,
       fnd_application fa
 WHERE fa.application_id = fpi.application_id
   AND fa.application_short_name IN ('INV','PO','BOM','CST','WIP','EAM','MRP','WPS','CSE')
 ORDER BY fa.application_short_name;

PROMPT >>> 03. Subinventarios - atributos (availability 1=neteable 2=no neteable - reservable 1=Si 2=No - ATP 1=Si 2=No)
SELECT ood.organization_code,
       msi.secondary_inventory_name,
       msi.description,
       msi.asset_inventory,
       msi.quantity_tracked,
       msi.availability_type,
       msi.reservable_type,
       msi.inventory_atp_code,
       msi.locator_type,
       msi.depreciable_flag,
       msi.subinventory_type,
       msi.disable_date
  FROM mtl_secondary_inventories msi,
       org_organization_definitions ood
 WHERE ood.organization_id = msi.organization_id
   AND ood.operating_unit = 83
 ORDER BY ood.organization_code, msi.availability_type, msi.secondary_inventory_name;

PROMPT >>> 04. Existencias en subinventarios NO neteables (riesgo de Include Non-nettable = Si)
SELECT ood.organization_code,
       moq.subinventory_code,
       COUNT(DISTINCT moq.inventory_item_id) cant_items,
       SUM(moq.primary_transaction_quantity) cant_total
  FROM mtl_onhand_quantities_detail moq,
       mtl_secondary_inventories msi,
       org_organization_definitions ood
 WHERE msi.organization_id = moq.organization_id
   AND msi.secondary_inventory_name = moq.subinventory_code
   AND msi.availability_type = 2
   AND ood.organization_id = moq.organization_id
   AND ood.operating_unit = 83
 GROUP BY ood.organization_code, moq.subinventory_code
 ORDER BY ood.organization_code, moq.subinventory_code;

PROMPT >>> 05. Ejecuciones del reporte Min-Max (INVISMMX) ultimos 180 dias - parametros usados
SELECT fcr.request_id,
       TO_CHAR(fcr.request_date,'DD/MM/YYYY HH24:MI') fecha,
       fu.user_name,
       fcr.phase_code,
       fcr.status_code,
       fcr.argument_text
  FROM fnd_concurrent_requests fcr,
       fnd_concurrent_programs fcp,
       fnd_user fu
 WHERE fcp.concurrent_program_id = fcr.concurrent_program_id
   AND fcp.application_id = fcr.program_application_id
   AND fcp.concurrent_program_name = 'INVISMMX'
   AND fu.user_id = fcr.requested_by
   AND fcr.request_date > SYSDATE - 180
 ORDER BY fcr.request_date DESC;

PROMPT >>> 06. Parametros definidos del programa INVISMMX (orden de argument_text)
SELECT fdfcu.column_seq_num,
       fdfcu.end_user_column_name,
       fdfcu.default_value
  FROM fnd_descr_flex_col_usage_vl fdfcu,
       fnd_concurrent_programs fcp
 WHERE fcp.concurrent_program_name = 'INVISMMX'
   AND fdfcu.application_id = fcp.application_id
   AND fdfcu.descriptive_flexfield_name = '$SRS$.' || fcp.concurrent_program_name
   AND fdfcu.enabled_flag = 'Y'
 ORDER BY fdfcu.column_seq_num;

PROMPT >>> 07. Items Min-Max por organizacion (inventory_planning_code 2 = Min-Max)
SELECT ood.organization_code,
       msib.inventory_planning_code,
       COUNT(*) cant_items
  FROM mtl_system_items_b msib,
       org_organization_definitions ood
 WHERE ood.organization_id = msib.organization_id
   AND ood.operating_unit = 83
 GROUP BY ood.organization_code, msib.inventory_planning_code
 ORDER BY ood.organization_code, msib.inventory_planning_code;

PROMPT >>> 08. Items planificados Min-Max a nivel SUBINVENTARIO
SELECT ood.organization_code,
       misi.secondary_inventory,
       COUNT(*) cant_items
  FROM mtl_item_sub_inventories misi,
       org_organization_definitions ood
 WHERE ood.organization_id = misi.organization_id
   AND ood.operating_unit = 83
   AND misi.inventory_planning_code = 2
 GROUP BY ood.organization_code, misi.secondary_inventory
 ORDER BY ood.organization_code, misi.secondary_inventory;

PROMPT >>> 09. Resumen items con USADO / REPARAD en la descripcion
SELECT ood.organization_code,
       COUNT(*) cant_items,
       SUM(DECODE(msib.inventory_planning_code,2,1,0)) con_minmax,
       SUM(DECODE(msib.serial_number_control_code,1,0,1)) con_serie,
       SUM(DECODE(msib.lot_control_code,2,1,0)) con_lote,
       SUM(DECODE(msib.eam_item_type,3,1,0)) reconstruibles_eam
  FROM mtl_system_items_b msib,
       org_organization_definitions ood
 WHERE ood.organization_id = msib.organization_id
   AND ood.operating_unit = 83
   AND (UPPER(msib.description) LIKE '%USADO%' OR UPPER(msib.description) LIKE '%REPARAD%')
 GROUP BY ood.organization_code
 ORDER BY ood.organization_code;

PROMPT >>> 10. Detalle items USADO / REPARADO con atributos de planificacion, serie, lote y EAM
SELECT ood.organization_code,
       msib.inventory_item_id,
       msib.segment1 item,
       msib.description,
       msib.inventory_item_status_code status,
       msib.inventory_planning_code plan_code,
       msib.min_minmax_quantity min_q,
       msib.max_minmax_quantity max_q,
       msib.source_type,
       msib.planner_code,
       msib.serial_number_control_code serie,
       msib.lot_control_code lote,
       msib.eam_item_type,
       msib.inventory_asset_flag,
       msib.costing_enabled_flag,
       msib.build_in_wip_flag,
       msib.outside_operation_flag
  FROM mtl_system_items_b msib,
       org_organization_definitions ood
 WHERE ood.organization_id = msib.organization_id
   AND ood.operating_unit = 83
   AND (UPPER(msib.description) LIKE '%USADO%' OR UPPER(msib.description) LIKE '%REPARAD%')
 ORDER BY ood.organization_code, msib.description;

PROMPT >>> 11. Relaciones de articulos existentes que involucran items USADO / REPARADO
SELECT mri.organization_id,
       mri.relationship_type_id,
       ml.meaning relacion,
       a.segment1 item_desde,
       a.description desc_desde,
       b.segment1 item_hasta,
       b.description desc_hasta,
       mri.reciprocal_flag
  FROM mtl_related_items mri,
       mtl_system_items_b a,
       mtl_system_items_b b,
       mfg_lookups ml
 WHERE a.inventory_item_id = mri.inventory_item_id
   AND a.organization_id = (SELECT master_organization_id FROM mtl_parameters WHERE organization_id = a.organization_id)
   AND b.inventory_item_id = mri.related_item_id
   AND b.organization_id = a.organization_id
   AND ml.lookup_type (+) = 'MTL_RELATIONSHIP_TYPES'
   AND ml.lookup_code (+) = mri.relationship_type_id
   AND (UPPER(a.description) LIKE '%USADO%' OR UPPER(a.description) LIKE '%REPARAD%'
        OR UPPER(b.description) LIKE '%USADO%' OR UPPER(b.description) LIKE '%REPARAD%')
 ORDER BY a.segment1;

PROMPT >>> 12. Relaciones de articulos por tipo (todo el maestro)
SELECT mri.relationship_type_id,
       ml.meaning relacion,
       COUNT(*) cant
  FROM mtl_related_items mri,
       mfg_lookups ml
 WHERE ml.lookup_type (+) = 'MTL_RELATIONSHIP_TYPES'
   AND ml.lookup_code (+) = mri.relationship_type_id
 GROUP BY mri.relationship_type_id, ml.meaning
 ORDER BY mri.relationship_type_id;

PROMPT >>> 13. Capas FIFO existentes por organizacion (cst_inv_layers)
SELECT ood.organization_code,
       COUNT(DISTINCT cil.inventory_item_id) items_con_capas,
       COUNT(*) capas,
       SUM(DECODE(SIGN(cil.layer_quantity),1,1,0)) capas_con_saldo
  FROM cst_inv_layers cil,
       org_organization_definitions ood
 WHERE ood.organization_id = cil.organization_id
   AND ood.operating_unit = 83
 GROUP BY ood.organization_code
 ORDER BY ood.organization_code;

PROMPT >>> 14. Clases contables WIP (asset no estandar = 3, mantenimiento = 6)
SELECT ood.organization_code,
       wac.class_code,
       wac.class_type,
       ml.meaning tipo,
       wac.description,
       wac.disable_date
  FROM wip_accounting_classes wac,
       org_organization_definitions ood,
       mfg_lookups ml
 WHERE ood.organization_id = wac.organization_id
   AND ood.operating_unit = 83
   AND ml.lookup_type (+) = 'WIP_CLASS_TYPE'
   AND ml.lookup_code (+) = wac.class_type
 ORDER BY ood.organization_code, wac.class_type, wac.class_code;

PROMPT >>> 15. Parametros WIP por organizacion
SELECT ood.organization_code,
       wp.default_discrete_class,
       wp.default_pull_supply_subinv
  FROM wip_parameters wp,
       org_organization_definitions ood
 WHERE ood.organization_id = wp.organization_id
   AND ood.operating_unit = 83
 ORDER BY ood.organization_code;

PROMPT >>> 16. Solicitudes de compra de reparacion ultimos 12 meses (descripcion con REPAR)
SELECT pltt.line_type,
       prl.destination_type_code,
       DECODE(prl.item_id,NULL,'SIN ITEM','CON ITEM') item,
       COUNT(*) cant_lineas,
       MIN(prl.creation_date) desde,
       MAX(prl.creation_date) hasta
  FROM po_requisition_lines_all prl,
       po_requisition_headers_all prh,
       po_line_types_tl pltt
 WHERE prh.requisition_header_id = prl.requisition_header_id
   AND prh.org_id = 83
   AND pltt.line_type_id = prl.line_type_id
   AND pltt.language = USERENV('LANG')
   AND UPPER(prl.item_description) LIKE '%REPAR%'
   AND prl.creation_date > ADD_MONTHS(SYSDATE,-12)
 GROUP BY pltt.line_type, prl.destination_type_code, DECODE(prl.item_id,NULL,'SIN ITEM','CON ITEM')
 ORDER BY cant_lineas DESC;

PROMPT >>> 17. Muestra 30 lineas de solicitud de reparacion recientes
SELECT * FROM (
SELECT prh.segment1 solicitud,
       prl.line_num,
       TO_CHAR(prl.creation_date,'DD/MM/YYYY') fecha,
       pltt.line_type,
       prl.destination_type_code,
       prl.destination_subinventory,
       prl.item_id,
       prl.item_description,
       prl.quantity,
       prl.unit_price
  FROM po_requisition_lines_all prl,
       po_requisition_headers_all prh,
       po_line_types_tl pltt
 WHERE prh.requisition_header_id = prl.requisition_header_id
   AND prh.org_id = 83
   AND pltt.line_type_id = prl.line_type_id
   AND pltt.language = USERENV('LANG')
   AND UPPER(prl.item_description) LIKE '%REPAR%'
 ORDER BY prl.creation_date DESC)
 WHERE ROWNUM <= 30;

PROMPT ===== FIN =====
SPOOL OFF
