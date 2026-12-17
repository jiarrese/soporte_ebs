-- =====================================================================
-- diag_ir_6347_renopack.sql
-- Diagnóstico: Solicitud Interna 6347 (RENOPACK UO) queda Incompleta
-- Origen RRF -> Destino RCR (consignación). Solo lectura.
-- Ejecutar en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Salida: D:\soporte_ebs\RENOPACK\OM\Org RCR\salidas\diag_ir_6347_renopack.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
SET COLSEP '|'
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\RENOPACK\OM\Org RCR\salidas\diag_ir_6347_renopack.txt"

PROMPT >>> 00 INSTANCIA Y BUSQUEDA DE LA SIC 6347 EN TODAS LAS UO
SELECT SYS_CONTEXT('USERENV','DB_NAME') db_name, SYS_CONTEXT('USERENV','SESSION_USER') usuario, SYSDATE FROM dual;
SELECT prh.requisition_header_id, prh.segment1, prh.org_id, hou.name unidad_operativa, prh.type_lookup_code,
       prh.authorization_status, prh.creation_date
  FROM po_requisition_headers_all prh, hr_all_organization_units hou
 WHERE hou.organization_id(+) = prh.org_id
   AND prh.segment1 LIKE '%6347%'
 ORDER BY prh.creation_date DESC;
SELECT organization_id, name FROM hr_all_organization_units WHERE UPPER(name) LIKE '%RENOPACK%';

PROMPT >>> 01 CABECERA DE LA SIC
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT r.requisition_header_id, r.segment1, r.org_id, r.type_lookup_code, r.authorization_status,
       r.approved_date, r.wf_item_type, r.wf_item_key, r.preparer_id, ppf.full_name preparador,
       r.creation_date, r.last_update_date, r.transferred_to_oe_flag, r.cancel_flag, r.closed_code
  FROM r, per_all_people_f ppf
 WHERE ppf.person_id(+) = r.preparer_id
   AND SYSDATE BETWEEN ppf.effective_start_date(+) AND ppf.effective_end_date(+);

PROMPT >>> 02 LINEAS
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT prl.requisition_line_id, prl.line_num, msi.segment1 item, prl.item_id, prl.item_description,
       prl.quantity, prl.unit_price, prl.unit_meas_lookup_code, prl.source_type_code,
       mps.organization_code org_origen, prl.source_organization_id, prl.source_subinventory,
       prl.destination_type_code, mpd.organization_code org_destino, prl.destination_organization_id,
       prl.destination_subinventory, hl.location_code entregar_en, prl.deliver_to_location_id,
       prl.to_person_id, prl.need_by_date, prl.cancel_flag, prl.closed_code, prl.line_location_id,
       prl.transferred_to_oe_flag
  FROM r, po_requisition_lines_all prl, mtl_parameters mps, mtl_parameters mpd,
       mtl_system_items_b msi, hr_locations_all hl
 WHERE prl.requisition_header_id = r.requisition_header_id
   AND mps.organization_id(+) = prl.source_organization_id
   AND mpd.organization_id(+) = prl.destination_organization_id
   AND msi.inventory_item_id(+) = prl.item_id
   AND msi.organization_id(+) = prl.destination_organization_id
   AND hl.location_id(+) = prl.deliver_to_location_id
 ORDER BY prl.line_num;

PROMPT >>> 03 DISTRIBUCIONES (cuenta de cargo)
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT prl.line_num, prd.distribution_id, prd.distribution_num, prd.code_combination_id,
       gcc.concatenated_segments cuenta_cargo, gcc.enabled_flag, gcc.detail_posting_allowed,
       gcc.start_date_active, gcc.end_date_active, prd.req_line_quantity,
       prd.budget_account_id, prd.accrual_account_id, prd.variance_account_id, prd.set_of_books_id
  FROM r, po_requisition_lines_all prl, po_req_distributions_all prd, gl_code_combinations_kfv gcc
 WHERE prl.requisition_header_id = r.requisition_header_id
   AND prd.requisition_line_id(+) = prl.requisition_line_id
   AND gcc.code_combination_id(+) = prd.code_combination_id
 ORDER BY prl.line_num, prd.distribution_num;

PROMPT >>> 04 SEGMENTOS DE LA CUENTA DE CARGO (para comparar con rangos de aprobacion)
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT prl.line_num, gcc.code_combination_id, gcc.segment1, gcc.segment2, gcc.segment3, gcc.segment4,
       gcc.segment5, gcc.segment6, gcc.segment7, gcc.segment8
  FROM r, po_requisition_lines_all prl, po_req_distributions_all prd, gl_code_combinations gcc
 WHERE prl.requisition_header_id = r.requisition_header_id
   AND prd.requisition_line_id = prl.requisition_line_id
   AND gcc.code_combination_id = prd.code_combination_id;

PROMPT >>> 05 ORGANIZACIONES ORIGEN / DESTINO (UO, costeo, cuenta material)
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT ood.organization_id, ood.organization_code, ood.organization_name, ood.operating_unit,
       hou.name unidad_operativa, ood.set_of_books_id, ood.inventory_enabled_flag,
       mp.primary_cost_method, mp.cost_organization_id, mp.master_organization_id,
       mp.material_account, mp.process_enabled_flag, mp.wms_enabled_flag
  FROM org_organization_definitions ood, mtl_parameters mp, hr_operating_units hou
 WHERE mp.organization_id = ood.organization_id
   AND hou.organization_id(+) = ood.operating_unit
   AND ood.organization_id IN (SELECT prl.source_organization_id FROM r, po_requisition_lines_all prl
                                WHERE prl.requisition_header_id = r.requisition_header_id
                               UNION
                               SELECT prl.destination_organization_id FROM r, po_requisition_lines_all prl
                                WHERE prl.requisition_header_id = r.requisition_header_id);

PROMPT >>> 06 RED DE ENVIO ORIGEN -> DESTINO (si no hay fila, no existe)
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT mip.*
  FROM mtl_interorg_parameters mip
 WHERE (mip.from_organization_id, mip.to_organization_id) IN
       (SELECT prl.source_organization_id, prl.destination_organization_id
          FROM r, po_requisition_lines_all prl WHERE prl.requisition_header_id = r.requisition_header_id);

PROMPT >>> 07 ATRIBUTOS DEL ARTICULO EN ORIGEN Y DESTINO
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT mp.organization_code, msi.segment1 item, msi.inventory_item_status_code, msi.enabled_flag,
       msi.internal_order_flag, msi.internal_order_enabled_flag, msi.shippable_item_flag,
       msi.so_transactions_flag, msi.customer_order_enabled_flag, msi.stock_enabled_flag,
       msi.mtl_transactions_enabled_flag, msi.inventory_asset_flag, msi.costing_enabled_flag,
       msi.purchasing_enabled_flag, msi.primary_uom_code, msi.end_date_active
  FROM mtl_system_items_b msi, mtl_parameters mp
 WHERE mp.organization_id = msi.organization_id
   AND (msi.inventory_item_id, msi.organization_id) IN
       (SELECT prl.item_id, prl.source_organization_id FROM r, po_requisition_lines_all prl
         WHERE prl.requisition_header_id = r.requisition_header_id
        UNION
        SELECT prl.item_id, prl.destination_organization_id FROM r, po_requisition_lines_all prl
         WHERE prl.requisition_header_id = r.requisition_header_id);

PROMPT >>> 08 COSTO DEL ARTICULO (precio de la SIC sale del costo en origen)
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT mp.organization_code, cct.cost_type, cic.item_cost, cic.material_cost, cic.last_update_date
  FROM cst_item_costs cic, cst_cost_types cct, mtl_parameters mp
 WHERE cct.cost_type_id = cic.cost_type_id
   AND mp.organization_id = cic.organization_id
   AND (cic.inventory_item_id, cic.organization_id) IN
       (SELECT prl.item_id, prl.source_organization_id FROM r, po_requisition_lines_all prl
         WHERE prl.requisition_header_id = r.requisition_header_id
        UNION
        SELECT prl.item_id, prl.destination_organization_id FROM r, po_requisition_lines_all prl
         WHERE prl.requisition_header_id = r.requisition_header_id);

PROMPT >>> 09 SUBINVENTARIOS ORIGEN / DESTINO
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT mp.organization_code, msi.secondary_inventory_name, msi.asset_inventory, msi.quantity_tracked,
       msi.reservable_type, msi.disable_date, msi.material_account, msi.expense_account
  FROM mtl_secondary_inventories msi, mtl_parameters mp
 WHERE mp.organization_id = msi.organization_id
   AND (msi.organization_id, msi.secondary_inventory_name) IN
       (SELECT prl.destination_organization_id, prl.destination_subinventory FROM r, po_requisition_lines_all prl
         WHERE prl.requisition_header_id = r.requisition_header_id
        UNION
        SELECT prl.source_organization_id, prl.source_subinventory FROM r, po_requisition_lines_all prl
         WHERE prl.requisition_header_id = r.requisition_header_id);

PROMPT >>> 10 UBICACION DE ENTREGA Y ASOCIACION A CLIENTE (necesaria para crear la orden interna)
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT hl.location_id, hl.location_code, hl.inventory_organization_id, hl.inactive_date,
       hl.ship_to_site_flag, hl.receiving_site_flag,
       pla.customer_id, hca.account_number, pla.site_use_id, pla.org_id org_id_asociacion
  FROM hr_locations_all hl, po_location_associations_all pla, hz_cust_accounts hca
 WHERE hl.location_id IN (SELECT prl.deliver_to_location_id FROM r, po_requisition_lines_all prl
                           WHERE prl.requisition_header_id = r.requisition_header_id)
   AND pla.location_id(+) = hl.location_id
   AND hca.cust_account_id(+) = pla.customer_id;

PROMPT >>> 11 HISTORIAL DE ACCIONES
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT pah.sequence_num, pah.action_code, pah.action_date, pah.employee_id, ppf.full_name empleado,
       pah.object_revision_num, pah.approval_path_id, SUBSTR(pah.note,1,500) nota
  FROM r, po_action_history pah, per_all_people_f ppf
 WHERE pah.object_id = r.requisition_header_id
   AND pah.object_type_code = 'REQUISITION'
   AND ppf.person_id(+) = pah.employee_id
   AND SYSDATE BETWEEN ppf.effective_start_date(+) AND ppf.effective_end_date(+)
 ORDER BY pah.sequence_num;

PROMPT >>> 12 WORKFLOW REQAPPRV DE LA SIC
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT wi.item_type, wi.item_key, wi.root_activity, wi.begin_date, wi.end_date, wi.user_key
  FROM r, wf_items wi
 WHERE wi.item_type = 'REQAPPRV'
   AND (wi.item_key = r.wf_item_key OR wi.item_key LIKE r.requisition_header_id || '-%')
 ORDER BY wi.begin_date;

PROMPT >>> 13 ACTIVIDADES DEL WORKFLOW (ruta y errores)
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL'),
     k AS (SELECT wi.item_key FROM r, wf_items wi
            WHERE wi.item_type = 'REQAPPRV'
              AND (wi.item_key = r.wf_item_key OR wi.item_key LIKE r.requisition_header_id || '-%'))
SELECT x.* FROM (
SELECT 'ACT' origen, wias.item_key, wpa.process_name, wpa.instance_label, wias.activity_status,
       wias.activity_result_code, wias.assigned_user, wias.notification_id, wias.begin_date, wias.end_date,
       wias.execution_time, wias.error_name, SUBSTR(wias.error_message,1,500) error_message,
       SUBSTR(wias.error_stack,1,1000) error_stack
  FROM wf_item_activity_statuses wias, wf_process_activities wpa, k
 WHERE wias.item_type = 'REQAPPRV' AND wias.item_key = k.item_key
   AND wpa.instance_id = wias.process_activity
UNION ALL
SELECT 'HIST', wias.item_key, wpa.process_name, wpa.instance_label, wias.activity_status,
       wias.activity_result_code, wias.assigned_user, wias.notification_id, wias.begin_date, wias.end_date,
       wias.execution_time, wias.error_name, SUBSTR(wias.error_message,1,500),
       SUBSTR(wias.error_stack,1,1000)
  FROM wf_item_activity_statuses_h wias, wf_process_activities wpa, k
 WHERE wias.item_type = 'REQAPPRV' AND wias.item_key = k.item_key
   AND wpa.instance_id = wias.process_activity
) x
ORDER BY x.item_key, x.begin_date, x.execution_time;

PROMPT >>> 14 NOTIFICACIONES ENVIADAS
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT wn.notification_id, wn.item_key, wn.message_name, wn.recipient_role, wn.status, wn.mail_status,
       wn.begin_date, wn.end_date, SUBSTR(wn.subject,1,300) asunto
  FROM r, wf_notifications wn
 WHERE wn.message_type = 'REQAPPRV'
   AND (wn.item_key = r.wf_item_key OR wn.item_key LIKE r.requisition_header_id || '-%')
 ORDER BY wn.begin_date;

PROMPT >>> 15 PREPARADOR: ASIGNACION, PUESTO/POSICION, SUPERVISOR, USUARIO
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT ppf.full_name, ppf.employee_number, ppf.business_group_id, paf.assignment_id, paf.primary_flag,
       paf.assignment_type, paf.job_id, pj.name puesto, paf.position_id, pp.name posicion,
       paf.supervisor_id, sup.full_name supervisor, paf.organization_id org_asignacion,
       paf.effective_start_date, paf.effective_end_date,
       (SELECT MAX(fu.user_name) FROM fnd_user fu WHERE fu.employee_id = ppf.person_id) usuario
  FROM r, per_all_people_f ppf, per_all_assignments_f paf, per_jobs pj, per_all_positions pp, per_all_people_f sup
 WHERE ppf.person_id = r.preparer_id
   AND SYSDATE BETWEEN ppf.effective_start_date AND ppf.effective_end_date
   AND paf.person_id = ppf.person_id
   AND SYSDATE BETWEEN paf.effective_start_date AND paf.effective_end_date
   AND paf.assignment_type = 'E'
   AND pj.job_id(+) = paf.job_id
   AND pp.position_id(+) = paf.position_id
   AND sup.person_id(+) = paf.supervisor_id
   AND SYSDATE BETWEEN sup.effective_start_date(+) AND sup.effective_end_date(+);

PROMPT >>> 16 PARAMETROS DEL SISTEMA FINANCIERO DE LA UO (USE_POSITIONS_FLAG)
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT fsp.org_id, fsp.use_positions_flag, fsp.business_group_id, fsp.inventory_organization_id,
       fsp.set_of_books_id, fsp.req_encumbrance_flag
  FROM r, financials_system_params_all fsp
 WHERE fsp.org_id = r.org_id;

PROMPT >>> 17 TIPOS DE DOCUMENTO SOLICITUD EN LA UO
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT pdt.*
  FROM r, po_document_types_all_b pdt
 WHERE pdt.org_id = r.org_id
   AND pdt.document_type_code = 'REQUISITION';

PROMPT >>> 18 ASIGNACIONES DE APROBACION - SOLICITUD INTERNA EN LA UO
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT pcf.control_function_name, pcf.document_subtype, pcf.action_type_code,
       ppc.job_id, pj.name puesto, ppc.position_id, pp.name posicion,
       ppc.control_group_id, pcg.control_group_name, ppc.start_date, ppc.end_date
  FROM r, po_position_controls_all ppc, po_control_functions pcf, po_control_groups_all pcg,
       per_jobs pj, per_all_positions pp
 WHERE ppc.org_id = r.org_id
   AND pcf.control_function_id = ppc.control_function_id
   AND pcf.document_type_code = 'REQUISITION'
   AND pcf.document_subtype = 'INTERNAL'
   AND pcg.control_group_id = ppc.control_group_id
   AND pj.job_id(+) = ppc.job_id
   AND pp.position_id(+) = ppc.position_id
 ORDER BY pj.name, pp.name, pcf.action_type_code;

PROMPT >>> 19 REGLAS DE LOS GRUPOS DE CONTROL (rangos de cuenta, importes)
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT pcg.control_group_name, pcr.control_rule_id, pcr.object_code, pcr.rule_type_code, pcr.amount_limit,
       pcr.inactive_date,
       pcr.segment1_low, pcr.segment1_high, pcr.segment2_low, pcr.segment2_high,
       pcr.segment3_low, pcr.segment3_high, pcr.segment4_low, pcr.segment4_high,
       pcr.segment5_low, pcr.segment5_high, pcr.segment6_low, pcr.segment6_high,
       pcr.segment7_low, pcr.segment7_high, pcr.segment8_low, pcr.segment8_high
  FROM po_control_rules pcr, po_control_groups_all pcg
 WHERE pcg.control_group_id = pcr.control_group_id
   AND pcg.control_group_id IN (SELECT ppc.control_group_id
                                  FROM r, po_position_controls_all ppc, po_control_functions pcf
                                 WHERE ppc.org_id = r.org_id
                                   AND pcf.control_function_id = ppc.control_function_id
                                   AND pcf.document_type_code = 'REQUISITION'
                                   AND pcf.document_subtype = 'INTERNAL')
 ORDER BY pcg.control_group_name, pcr.object_code, pcr.rule_type_code;

PROMPT >>> 20 SOLICITUDES INTERNAS RECIENTES DE LA UO (para comparar con una aprobada)
WITH r AS (SELECT prh.* FROM po_requisition_headers_all prh
            WHERE prh.segment1 = '6347' AND prh.type_lookup_code = 'INTERNAL')
SELECT * FROM (
SELECT prh.segment1, prh.authorization_status, prh.creation_date, ppf.full_name preparador,
       mps.organization_code org_origen, mpd.organization_code org_destino,
       MIN(prd.code_combination_id) ccid_ejemplo, COUNT(*) lineas
  FROM r, po_requisition_headers_all prh, po_requisition_lines_all prl, po_req_distributions_all prd,
       mtl_parameters mps, mtl_parameters mpd, per_all_people_f ppf
 WHERE prh.org_id = r.org_id
   AND prh.type_lookup_code = 'INTERNAL'
   AND prh.creation_date > SYSDATE - 180
   AND prl.requisition_header_id = prh.requisition_header_id
   AND prd.requisition_line_id(+) = prl.requisition_line_id
   AND mps.organization_id(+) = prl.source_organization_id
   AND mpd.organization_id(+) = prl.destination_organization_id
   AND ppf.person_id(+) = prh.preparer_id
   AND SYSDATE BETWEEN ppf.effective_start_date(+) AND ppf.effective_end_date(+)
 GROUP BY prh.segment1, prh.authorization_status, prh.creation_date, ppf.full_name,
          mps.organization_code, mpd.organization_code
 ORDER BY prh.creation_date DESC)
 WHERE ROWNUM <= 30;

PROMPT >>> 21 ERRORES DE CONTROL DE ENVIO (PO_ONLINE_REPORT_TEXT, ultimos 7 dias)
SELECT * FROM (
SELECT port.online_report_id, port.line_num, port.creation_date, port.created_by,
       SUBSTR(port.text_line,1,500) texto
  FROM po_online_report_text port
 WHERE port.creation_date > SYSDATE - 7
 ORDER BY port.online_report_id DESC, port.line_num)
 WHERE ROWNUM <= 200;

PROMPT ===== FIN =====
SPOOL OFF
