-- =====================================================================
-- RENOPACK - Solicitud Interna -> Pedido OM: de donde sale el Tipo de Pedido
-- Diagnostico (solo SELECT). Ejecutar con F5 en TOAD.
-- Salida: D:\soporte_ebs\RENOPACK\OM\Solicitud Interna - Pedido\salidas\diag_tipo_pedido_SI.txt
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
SPOOL "D:\soporte_ebs\RENOPACK\OM\Solicitud Interna - Pedido\salidas\diag_tipo_pedido_SI.txt"

PROMPT >>> 1. Unidad operativa RENOPACK
SELECT organization_id org_id, name FROM hr_operating_units WHERE UPPER(name) LIKE '%RENOPACK%';

PROMPT >>> 2. Tipos de pedido OM que matchean TRANSF / FRACC (todas las OU con nombre RPK)
SELECT t.transaction_type_id, tl.name, t.org_id, t.transaction_type_code, t.order_category_code,
       t.start_date_active, t.end_date_active, t.attribute1, t.attribute2, t.attribute3
  FROM oe_transaction_types_all t, oe_transaction_types_tl tl
 WHERE tl.transaction_type_id = t.transaction_type_id AND tl.language = USERENV('LANG')
   AND (UPPER(tl.name) LIKE '%TRANSF%' OR UPPER(tl.name) LIKE '%FRACC%' OR UPPER(tl.name) LIKE 'RPK%')
 ORDER BY t.org_id, tl.name;

PROMPT >>> 3. Opciones de Compra > Solicitud Interna (PO_SYSTEM_PARAMETERS_ALL) - tipo y origen de pedido por OU
SELECT psp.org_id, hou.name ou, psp.order_type_id, tl.name tipo_pedido, psp.order_source_id, os.name origen_pedido
  FROM po_system_parameters_all psp, hr_operating_units hou, oe_transaction_types_tl tl, oe_order_sources os
 WHERE hou.organization_id = psp.org_id
   AND tl.transaction_type_id(+) = psp.order_type_id AND tl.language(+) = USERENV('LANG')
   AND os.order_source_id(+) = psp.order_source_id
   AND UPPER(hou.name) LIKE '%RENOPACK%';

PROMPT >>> 4. Solicitudes 6434 / 6435 en PO estandar (PO_REQUISITION_HEADERS_ALL)
SELECT prh.requisition_header_id, prh.segment1, prh.org_id, prh.type_lookup_code, prh.authorization_status,
       prh.transferred_to_oe_flag, prh.interface_source_code, prh.creation_date, prh.attribute_category,
       prh.attribute1, prh.attribute2, prh.attribute3, prh.attribute4, prh.attribute5
  FROM po_requisition_headers_all prh
 WHERE prh.segment1 IN ('6434','6435');

PROMPT >>> 5. Pedidos OM originados en esas solicitudes (source_document / orig_sys_document_ref)
SELECT oh.header_id, oh.order_number, oh.org_id, tl.name tipo_pedido, os.name origen, oh.order_source_id,
       oh.orig_sys_document_ref, oh.source_document_type_id, oh.source_document_id, oh.flow_status_code,
       oh.sold_to_org_id, oh.creation_date, fu.user_name creado_por
  FROM oe_order_headers_all oh, oe_transaction_types_tl tl, oe_order_sources os, fnd_user fu
 WHERE tl.transaction_type_id = oh.order_type_id AND tl.language = USERENV('LANG')
   AND os.order_source_id(+) = oh.order_source_id
   AND fu.user_id = oh.created_by
   AND (oh.orig_sys_document_ref IN ('6434','6435')
        OR oh.source_document_id IN (SELECT requisition_header_id FROM po_requisition_headers_all WHERE segment1 IN ('6434','6435'))
        OR oh.creation_date >= TO_DATE('29/10/2026','DD/MM/YYYY'))
   AND oh.org_id IN (SELECT organization_id FROM hr_operating_units WHERE UPPER(name) LIKE '%RENOPACK%')
 ORDER BY oh.creation_date;

PROMPT >>> 6. Pedido 34 (el de la captura) - cabecera completa de origen
SELECT oh.header_id, oh.order_number, tl.name tipo_pedido, oh.order_type_id, os.name origen, oh.orig_sys_document_ref,
       oh.source_document_type_id, oh.source_document_id, oh.sold_to_org_id, oh.ship_to_org_id, oh.invoice_to_org_id,
       oh.price_list_id, oh.salesrep_id, oh.creation_date, oh.created_by, oh.context, oh.attribute1, oh.attribute2, oh.attribute3
  FROM oe_order_headers_all oh, oe_transaction_types_tl tl, oe_order_sources os
 WHERE tl.transaction_type_id = oh.order_type_id AND tl.language = USERENV('LANG')
   AND os.order_source_id(+) = oh.order_source_id
   AND oh.order_number = 34
   AND oh.org_id IN (SELECT organization_id FROM hr_operating_units WHERE UPPER(name) LIKE '%RENOPACK%');

PROMPT >>> 7. Interfaz OM (OE_HEADERS_IFACE_ALL) para esas solicitudes / hoy
SELECT orig_sys_document_ref, order_source_id, order_type_id, order_type, org_id, error_flag, request_id, creation_date
  FROM oe_headers_iface_all
 WHERE orig_sys_document_ref IN ('6434','6435') OR creation_date >= TO_DATE('29/10/2026','DD/MM/YYYY');

PROMPT >>> 8. Tipo de pedido por defecto en el cliente / sitio del pedido 34 (fuente posible de defaulting)
SELECT 'CUENTA' nivel, ca.account_number, ca.order_type_id, tl.name tipo
  FROM hz_cust_accounts ca, oe_transaction_types_tl tl, oe_order_headers_all oh
 WHERE ca.cust_account_id = oh.sold_to_org_id AND oh.order_number = 34
   AND oh.org_id IN (SELECT organization_id FROM hr_operating_units WHERE UPPER(name) LIKE '%RENOPACK%')
   AND tl.transaction_type_id(+) = ca.order_type_id AND tl.language(+) = USERENV('LANG')
UNION ALL
SELECT 'SITE_'||su.site_use_code, TO_CHAR(su.site_use_id), su.order_type_id, tl.name
  FROM hz_cust_site_uses_all su, oe_transaction_types_tl tl, oe_order_headers_all oh
 WHERE su.site_use_id IN (oh.ship_to_org_id, oh.invoice_to_org_id) AND oh.order_number = 34
   AND oh.org_id IN (SELECT organization_id FROM hr_operating_units WHERE UPPER(name) LIKE '%RENOPACK%')
   AND tl.transaction_type_id(+) = su.order_type_id AND tl.language(+) = USERENV('LANG');

PROMPT >>> 9. Funcion / form de "Solicitudes Internas" y "Resumen de Solicitud Interna"
SELECT f.function_name, f.user_function_name, f.type, ff.form_name, a.application_short_name, f.parameters, f.web_html_call
  FROM fnd_form_functions_vl f, fnd_form ff, fnd_application a
 WHERE ff.form_id(+) = f.form_id AND ff.application_id(+) = f.application_id
   AND a.application_id(+) = ff.application_id
   AND (UPPER(f.user_function_name) LIKE '%SOLICITUD%INTERNA%' OR UPPER(f.user_function_name) LIKE '%SOLICITUDES INTERNAS%');

PROMPT >>> 10. Objetos custom relacionados (tablas/paquetes de solicitud interna)
SELECT owner, object_name, object_type, status, last_ddl_time
  FROM dba_objects
 WHERE (object_name LIKE 'XX%SOL%INT%' OR object_name LIKE 'XX%SOLIC%' OR object_name LIKE '%RPK%' OR object_name LIKE 'XX%REQ%INT%')
   AND object_type IN ('TABLE','PACKAGE','PACKAGE BODY','PROCEDURE','FUNCTION','VIEW','TRIGGER')
 ORDER BY owner, object_name, object_type;

PROMPT >>> 11. Codigo custom que crea pedidos y resuelve tipo de pedido (OE_ORDER_PUB / OE_HEADERS_IFACE / ORDER_TYPE)
SELECT owner, name, type, line, SUBSTR(TRIM(text),1,200) text
  FROM dba_source
 WHERE (name LIKE 'XX%' OR owner = 'BOLINF')
   AND (UPPER(text) LIKE '%ORDER_TYPE%' OR UPPER(text) LIKE '%TRANSFERENCIA%' OR UPPER(text) LIKE '%FRACCIONAD%')
   AND name IN (SELECT DISTINCT name FROM dba_source
                 WHERE (name LIKE 'XX%' OR owner = 'BOLINF')
                   AND (UPPER(text) LIKE '%OE_ORDER_PUB%' OR UPPER(text) LIKE '%OE_HEADERS_IFACE_ALL%' OR UPPER(text) LIKE '%PROCESS_ORDER%')
                   AND (UPPER(text) LIKE '%REQUIS%' OR UPPER(text) LIKE '%SOLIC%' OR 1=1))
 ORDER BY owner, name, type, line;

PROMPT >>> 12. Concurrentes de hoy relacionados (Crear Pedidos Internos / Importacion de Pedidos / custom)
SELECT r.request_id, p.user_concurrent_program_name, p.concurrent_program_name, r.phase_code, r.status_code,
       r.actual_start_date, fu.user_name, r.argument_text
  FROM fnd_concurrent_requests r, fnd_concurrent_programs_vl p, fnd_user fu
 WHERE p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id
   AND fu.user_id = r.requested_by
   AND r.request_date >= TO_DATE('29/10/2026','DD/MM/YYYY')
   AND (p.concurrent_program_name IN ('POCISO','OEOIMP') OR UPPER(p.user_concurrent_program_name) LIKE '%PEDIDO%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%SOLICITUD%' OR p.concurrent_program_name LIKE 'XX%RPK%')
 ORDER BY r.request_id;

PROMPT ===== FIN =====
SPOOL OFF
