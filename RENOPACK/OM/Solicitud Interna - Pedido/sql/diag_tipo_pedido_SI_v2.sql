-- =====================================================================
-- RENOPACK (ORG_ID 1839) - Solicitud Interna -> Pedido OM: origen del Tipo de Pedido (v2)
-- Diagnostico (solo SELECT). Ejecutar con F5 en TOAD.
-- Salida: D:\soporte_ebs\RENOPACK\OM\Solicitud Interna - Pedido\salidas\diag_tipo_pedido_SI_v2.txt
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
SPOOL "D:\soporte_ebs\RENOPACK\OM\Solicitud Interna - Pedido\salidas\diag_tipo_pedido_SI_v2.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
END;
/

PROMPT >>> 0. Idioma de sesion
SELECT USERENV('LANG') lang FROM dual;

PROMPT >>> 1. Unidad operativa 1839
SELECT organization_id org_id, name FROM hr_operating_units WHERE organization_id = 1839;

PROMPT >>> 2. Opciones de Compra > Solicitud Interna (PO_SYSTEM_PARAMETERS_ALL) org 1839
SELECT psp.org_id, psp.order_type_id, tl.name tipo_pedido, psp.order_source_id, os.name origen_pedido,
       psp.last_update_date, fu.user_name modificado_por
  FROM po_system_parameters_all psp, oe_transaction_types_tl tl, oe_order_sources os, fnd_user fu
 WHERE psp.org_id = 1839
   AND tl.transaction_type_id(+) = psp.order_type_id AND tl.language(+) = USERENV('LANG')
   AND os.order_source_id(+) = psp.order_source_id
   AND fu.user_id(+) = psp.last_updated_by;

PROMPT >>> 3. Tipos de pedido de org 1839 (y cualquiera con TRANSF en el nombre)
SELECT t.transaction_type_id, tl.name, t.org_id, t.transaction_type_code, t.order_category_code,
       t.start_date_active, t.end_date_active, t.default_inbound_line_type_id, t.default_outbound_line_type_id
  FROM oe_transaction_types_all t, oe_transaction_types_tl tl
 WHERE tl.transaction_type_id = t.transaction_type_id AND tl.language = USERENV('LANG')
   AND t.transaction_type_code = 'ORDER'
   AND (t.org_id = 1839 OR UPPER(tl.name) LIKE '%TRANSF%')
 ORDER BY t.org_id, tl.name;

PROMPT >>> 4. Solicitudes 6434/6435 org 1839 - lineas (origen / destino)
SELECT prh.segment1 req, prl.line_num, prl.requisition_line_id, prl.source_type_code, prl.source_organization_id,
       prl.destination_organization_id, prl.deliver_to_location_id, prl.item_id, prl.quantity, prl.transferred_to_oe_flag
  FROM po_requisition_headers_all prh, po_requisition_lines_all prl
 WHERE prl.requisition_header_id = prh.requisition_header_id
   AND prh.org_id = 1839 AND prh.segment1 IN ('6434','6435')
 ORDER BY prh.segment1, prl.line_num;

PROMPT >>> 5. Pedidos OM generados por esas solicitudes (cualquier OU)
SELECT oh.header_id, oh.order_number, oh.org_id, tl.name tipo_pedido, oh.order_type_id, os.name origen,
       oh.orig_sys_document_ref, oh.source_document_type_id, oh.source_document_id, oh.flow_status_code,
       oh.sold_to_org_id, oh.creation_date, fu.user_name creado_por, oh.request_id
  FROM oe_order_headers_all oh, oe_transaction_types_tl tl, oe_order_sources os, fnd_user fu
 WHERE tl.transaction_type_id(+) = oh.order_type_id AND tl.language(+) = USERENV('LANG')
   AND os.order_source_id(+) = oh.order_source_id
   AND fu.user_id(+) = oh.created_by
   AND (oh.source_document_id IN (1308005,1308006) OR oh.orig_sys_document_ref IN ('6434','6435'))
 ORDER BY oh.creation_date;

PROMPT >>> 6. Pedido 34 (captura) en cualquier OU, creado hoy
SELECT oh.header_id, oh.order_number, oh.org_id, tl.name tipo_pedido, oh.order_type_id, os.name origen,
       oh.orig_sys_document_ref, oh.source_document_type_id, oh.source_document_id, oh.sold_to_org_id,
       oh.creation_date, fu.user_name creado_por, oh.request_id
  FROM oe_order_headers_all oh, oe_transaction_types_tl tl, oe_order_sources os, fnd_user fu
 WHERE tl.transaction_type_id(+) = oh.order_type_id AND tl.language(+) = USERENV('LANG')
   AND os.order_source_id(+) = oh.order_source_id
   AND fu.user_id(+) = oh.created_by
   AND oh.order_number = 34
   AND oh.creation_date >= TRUNC(SYSDATE) - 3;

PROMPT >>> 7. Interfaz OM para esas solicitudes
SELECT orig_sys_document_ref, order_source_id, order_type_id, order_type, org_id, error_flag, request_id, creation_date
  FROM oe_headers_iface_all
 WHERE orig_sys_document_ref IN ('6434','6435','1308005','1308006') OR creation_date >= TRUNC(SYSDATE) - 1;

PROMPT >>> 8. Tipo de pedido por defecto en cliente / sitios de los pedidos del punto 5
SELECT 'CUENTA' nivel, ca.account_number ref, ca.order_type_id, tl.name tipo
  FROM hz_cust_accounts ca, oe_transaction_types_tl tl
 WHERE ca.cust_account_id IN (SELECT sold_to_org_id FROM oe_order_headers_all
                               WHERE source_document_id IN (1308005,1308006) OR orig_sys_document_ref IN ('6434','6435'))
   AND tl.transaction_type_id(+) = ca.order_type_id AND tl.language(+) = USERENV('LANG')
UNION ALL
SELECT 'SITE_'||su.site_use_code, TO_CHAR(su.site_use_id), su.order_type_id, tl.name
  FROM hz_cust_site_uses_all su, oe_transaction_types_tl tl
 WHERE su.site_use_id IN (SELECT ship_to_org_id FROM oe_order_headers_all
                           WHERE source_document_id IN (1308005,1308006) OR orig_sys_document_ref IN ('6434','6435')
                          UNION SELECT invoice_to_org_id FROM oe_order_headers_all
                           WHERE source_document_id IN (1308005,1308006) OR orig_sys_document_ref IN ('6434','6435'))
   AND tl.transaction_type_id(+) = su.order_type_id AND tl.language(+) = USERENV('LANG');

PROMPT >>> 9. Concurrentes de los ultimos 2 dias: Crear Pedidos Internos / Importacion de Pedidos
SELECT r.request_id, p.concurrent_program_name, p.user_concurrent_program_name, r.phase_code, r.status_code,
       r.actual_start_date, fu.user_name, r.argument_text
  FROM fnd_concurrent_requests r, fnd_concurrent_programs_vl p, fnd_user fu
 WHERE p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id
   AND fu.user_id = r.requested_by
   AND r.request_date >= TRUNC(SYSDATE) - 1
   AND p.concurrent_program_name IN ('POCISO','OEOIMP')
 ORDER BY r.request_id;

PROMPT >>> 10. Triggers custom sobre tablas del circuito
SELECT owner, trigger_name, table_name, triggering_event, status
  FROM dba_triggers
 WHERE table_name IN ('PO_REQUISITION_HEADERS_ALL','PO_REQUISITION_LINES_ALL','OE_HEADERS_IFACE_ALL',
                      'OE_LINES_IFACE_ALL','OE_ORDER_HEADERS_ALL','PO_SYSTEM_PARAMETERS_ALL')
   AND (trigger_name LIKE 'XX%' OR owner = 'BOLINF')
 ORDER BY table_name, trigger_name;

PROMPT >>> 11. Funcion / form "Solicitudes Internas" del menu
SELECT f.function_name, f.user_function_name, ff.form_name, a.application_short_name, f.parameters
  FROM fnd_form_functions_vl f, fnd_form ff, fnd_application a
 WHERE ff.form_id(+) = f.form_id AND ff.application_id(+) = f.application_id
   AND a.application_id(+) = ff.application_id
   AND (UPPER(f.user_function_name) LIKE '%SOLICITUD%INTERNA%' OR UPPER(f.user_function_name) LIKE '%SOLICITUDES INTERNAS%');

PROMPT ===== FIN =====
SPOOL OFF
