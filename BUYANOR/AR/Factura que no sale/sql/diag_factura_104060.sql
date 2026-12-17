-- =====================================================================
-- Diagnostico: pedido 104060 (BUYANOR UO, org 824) sin factura
-- Cliente DIMACOL S.R.L. (CONSIGNACIONES) - remito 39-72384
-- Ejecutar con F5 en TOAD. Solo lectura.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 500
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/
ALTER SESSION SET NLS_DATE_FORMAT = 'DD/MM/YYYY HH24:MI:SS';

SPOOL "D:\soporte_ebs\BUYANOR\AR\Factura que no sale\salidas\diag_factura_104060.txt"

PROMPT >>> 1. Cabecera del pedido
SELECT h.header_id, h.order_number, h.org_id, h.flow_status_code, h.booked_flag,
       t.name tipo_pedido, h.order_type_id, h.sold_to_org_id, h.invoice_to_org_id,
       h.creation_date, h.last_update_date
  FROM oe_order_headers_all h, oe_transaction_types_tl t
 WHERE h.order_number = 104060 AND h.org_id = 824
   AND t.transaction_type_id = h.order_type_id AND t.language = USERENV('LANG');

PROMPT >>> 2. Lineas del pedido
SELECT l.line_id, l.line_number||'.'||l.shipment_number linea, l.ordered_item,
       l.ordered_quantity, l.shipped_quantity, l.invoiced_quantity,
       l.flow_status_code, l.invoice_interface_status_code, l.open_flag, l.cancelled_flag,
       lt.name tipo_linea, l.line_type_id, l.invoice_to_org_id,
       l.actual_shipment_date, l.last_update_date
  FROM oe_order_lines_all l, oe_order_headers_all h, oe_transaction_types_tl lt
 WHERE h.order_number = 104060 AND h.org_id = 824 AND l.header_id = h.header_id
   AND lt.transaction_type_id = l.line_type_id AND lt.language = USERENV('LANG')
 ORDER BY l.line_number, l.shipment_number;

PROMPT >>> 3. Detalles de entrega / entrega / parada (Interface Trip Stop)
SELECT wdd.delivery_detail_id, wdd.source_line_id, wdd.released_status,
       wdd.oe_interfaced_flag, wdd.inv_interfaced_flag, wdd.shipped_quantity,
       wnd.delivery_id, wnd.name entrega, wnd.status_code est_entrega,
       wts.stop_id, wts.status_code est_parada, wts.pending_interface_flag,
       wts.actual_departure_date
  FROM wsh_delivery_details wdd, wsh_delivery_assignments wda, wsh_new_deliveries wnd,
       wsh_delivery_legs wdl, wsh_trip_stops wts, oe_order_headers_all h
 WHERE h.order_number = 104060 AND h.org_id = 824
   AND wdd.source_header_id = h.header_id AND wdd.source_code = 'OE'
   AND wda.delivery_detail_id = wdd.delivery_detail_id
   AND wnd.delivery_id (+) = wda.delivery_id
   AND wdl.delivery_id (+) = wnd.delivery_id
   AND wts.stop_id (+) = wdl.pick_up_stop_id
 ORDER BY wdd.source_line_id;

PROMPT >>> 4. Workflow de las lineas (OEOL) - actividades no completas
SELECT s.item_key line_id, pa.process_name, pa.activity_name, s.activity_status,
       s.activity_result_code, s.begin_date, s.end_date,
       SUBSTR(s.error_message,1,300) error_message
  FROM wf_item_activity_statuses s, wf_process_activities pa
 WHERE s.item_type = 'OEOL'
   AND s.item_key IN (SELECT TO_CHAR(l.line_id) FROM oe_order_lines_all l, oe_order_headers_all h
                       WHERE h.order_number = 104060 AND h.org_id = 824 AND l.header_id = h.header_id)
   AND pa.instance_id = s.process_activity
   AND s.activity_status <> 'COMPLETE'
 ORDER BY s.item_key, s.begin_date;

PROMPT >>> 5. Workflow de las lineas (OEOL) - ultimas 5 actividades por linea
SELECT * FROM (
SELECT s.item_key line_id, pa.activity_name, s.activity_status, s.activity_result_code,
       s.begin_date, s.end_date,
       ROW_NUMBER() OVER (PARTITION BY s.item_key ORDER BY s.begin_date DESC, s.end_date DESC NULLS FIRST) rn
  FROM wf_item_activity_statuses s, wf_process_activities pa
 WHERE s.item_type = 'OEOL'
   AND s.item_key IN (SELECT TO_CHAR(l.line_id) FROM oe_order_lines_all l, oe_order_headers_all h
                       WHERE h.order_number = 104060 AND h.org_id = 824 AND l.header_id = h.header_id)
   AND pa.instance_id = s.process_activity)
 WHERE rn <= 5
 ORDER BY line_id, rn;

PROMPT >>> 6. Lineas en RA_INTERFACE_LINES_ALL
SELECT il.interface_line_id, il.interface_line_context, il.interface_line_attribute1 pedido,
       il.interface_line_attribute6 line_id, il.batch_source_name, il.cust_trx_type_id,
       il.orig_system_bill_customer_id, il.orig_system_bill_address_id,
       il.interface_status, il.request_id, il.creation_date, il.org_id
  FROM ra_interface_lines_all il
 WHERE il.sales_order = '104060' OR il.interface_line_attribute1 = '104060';

PROMPT >>> 7. Errores de AutoInvoice
SELECT e.interface_line_id, SUBSTR(e.message_text,1,300) mensaje, e.invalid_value
  FROM ra_interface_errors_all e
 WHERE e.interface_line_id IN (SELECT il.interface_line_id FROM ra_interface_lines_all il
                                WHERE il.sales_order = '104060' OR il.interface_line_attribute1 = '104060');

PROMPT >>> 8. Facturas generadas para el pedido (si hubiera)
SELECT DISTINCT t.customer_trx_id, t.trx_number, t.trx_date, t.cust_trx_type_id,
       t.batch_source_id, t.org_id, t.creation_date
  FROM ra_customer_trx_lines_all tl, ra_customer_trx_all t
 WHERE tl.interface_line_attribute1 = '104060'
   AND tl.interface_line_context = 'ORDER ENTRY'
   AND t.customer_trx_id = tl.customer_trx_id;

PROMPT >>> 9. Tipo de pedido / linea -> origen de lote y tipo de transaccion AR (estado y vigencia)
SELECT ott.transaction_type_id, ottl.name, ott.transaction_type_code,
       ott.invoice_source_id, bs.name origen_lote, bs.status est_origen, bs.start_date ini_origen, bs.end_date fin_origen,
       ott.cust_trx_type_id, ctt.name tipo_trx_ar, ctt.status est_tipo_trx, ctt.start_date ini_tipo, ctt.end_date fin_tipo,
       ott.end_date_active fin_tipo_om
  FROM oe_transaction_types_all ott, oe_transaction_types_tl ottl,
       ra_batch_sources_all bs, ra_cust_trx_types_all ctt
 WHERE ott.transaction_type_id IN (
        SELECT h.order_type_id FROM oe_order_headers_all h WHERE h.order_number = 104060 AND h.org_id = 824
        UNION
        SELECT l.line_type_id FROM oe_order_lines_all l, oe_order_headers_all h
         WHERE h.order_number = 104060 AND h.org_id = 824 AND l.header_id = h.header_id)
   AND ottl.transaction_type_id = ott.transaction_type_id AND ottl.language = USERENV('LANG')
   AND bs.batch_source_id (+) = ott.invoice_source_id AND bs.org_id (+) = ott.org_id
   AND ctt.cust_trx_type_id (+) = ott.cust_trx_type_id AND ctt.org_id (+) = ott.org_id;

PROMPT >>> 10. Cliente / sites de facturacion y envio (estado y quien lo modifico)
SELECT 'FACTURAR' uso, ca.account_number, ca.status est_cuenta, su.site_use_id, su.site_use_code,
       su.location, su.status est_uso, su.primary_flag, cas.status est_site, cas.cust_acct_site_id,
       su.last_update_date upd_uso, fu1.user_name upd_uso_por,
       cas.last_update_date upd_site, fu2.user_name upd_site_por
  FROM hz_cust_site_uses_all su, hz_cust_acct_sites_all cas, hz_cust_accounts ca,
       fnd_user fu1, fnd_user fu2
 WHERE su.site_use_id IN (SELECT h.invoice_to_org_id FROM oe_order_headers_all h WHERE h.order_number = 104060 AND h.org_id = 824
                          UNION SELECT l.invoice_to_org_id FROM oe_order_lines_all l, oe_order_headers_all h
                                 WHERE h.order_number = 104060 AND h.org_id = 824 AND l.header_id = h.header_id)
   AND cas.cust_acct_site_id = su.cust_acct_site_id
   AND ca.cust_account_id = cas.cust_account_id
   AND fu1.user_id (+) = su.last_updated_by
   AND fu2.user_id (+) = cas.last_updated_by
UNION ALL
SELECT 'ENVIAR', ca.account_number, ca.status, su.site_use_id, su.site_use_code,
       su.location, su.status, su.primary_flag, cas.status, cas.cust_acct_site_id,
       su.last_update_date, fu1.user_name, cas.last_update_date, fu2.user_name
  FROM hz_cust_site_uses_all su, hz_cust_acct_sites_all cas, hz_cust_accounts ca,
       fnd_user fu1, fnd_user fu2
 WHERE su.site_use_id IN (SELECT h.ship_to_org_id FROM oe_order_headers_all h WHERE h.order_number = 104060 AND h.org_id = 824)
   AND cas.cust_acct_site_id = su.cust_acct_site_id
   AND ca.cust_account_id = cas.cust_account_id
   AND fu1.user_id (+) = su.last_updated_by
   AND fu2.user_id (+) = cas.last_updated_by;

PROMPT >>> 11. Todos los sites/usos del cliente (para ver si hay inactivos o duplicados)
SELECT ca.account_number, cas.cust_acct_site_id, cas.status est_site, su.site_use_id,
       su.site_use_code, su.location, su.status est_uso, su.primary_flag,
       su.last_update_date, fu.user_name upd_por
  FROM hz_cust_accounts ca, hz_cust_acct_sites_all cas, hz_cust_site_uses_all su, fnd_user fu
 WHERE ca.cust_account_id IN (SELECT h.sold_to_org_id FROM oe_order_headers_all h WHERE h.order_number = 104060 AND h.org_id = 824)
   AND cas.cust_account_id = ca.cust_account_id AND cas.org_id = 824
   AND su.cust_acct_site_id = cas.cust_acct_site_id
   AND fu.user_id (+) = su.last_updated_by
 ORDER BY su.site_use_code, su.status, su.site_use_id;

PROMPT >>> 12. Programas programados/pendientes: Workflow Background, Interface Trip Stop, AutoInvoice
SELECT r.request_id, p.concurrent_program_name prog, pt.user_concurrent_program_name nombre,
       r.phase_code, r.status_code, r.hold_flag, r.requested_start_date,
       r.resubmit_interval, r.resubmit_interval_unit_code, r.resubmit_end_date,
       fu.user_name solicitado_por, SUBSTR(r.argument_text,1,200) argumentos
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, fnd_user fu
 WHERE p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id
   AND pt.concurrent_program_id = p.concurrent_program_id AND pt.application_id = p.application_id
   AND pt.language = USERENV('LANG')
   AND (p.concurrent_program_name IN ('FNDWFBG','RAXMTR','RAXTRX') OR p.concurrent_program_name LIKE 'WSHINTERFACE%')
   AND r.phase_code = 'P'
   AND fu.user_id (+) = r.requested_by
 ORDER BY p.concurrent_program_name, r.requested_start_date;

PROMPT >>> 13. Ejecuciones ultimos 7 dias de esos programas (fases/estados, cancelaciones, errores)
SELECT r.request_id, p.concurrent_program_name prog, r.phase_code, r.status_code, r.hold_flag,
       r.actual_start_date, r.actual_completion_date, fu.user_name solicitado_por,
       r.parent_request_id, SUBSTR(r.argument_text,1,200) argumentos,
       SUBSTR(r.completion_text,1,200) completion_text
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p, fnd_user fu
 WHERE p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id
   AND (p.concurrent_program_name IN ('FNDWFBG','RAXMTR','RAXTRX') OR p.concurrent_program_name LIKE 'WSHINTERFACE%')
   AND r.request_date >= SYSDATE - 7
   AND fu.user_id (+) = r.requested_by
 ORDER BY r.request_date DESC;

PROMPT >>> 14. Resumen por estado de ejecuciones de esos programas (ultimos 60 dias) - detecta cancelaciones recurrentes
SELECT p.concurrent_program_name prog, r.phase_code, r.status_code, COUNT(*) cant,
       MIN(r.request_date) desde, MAX(r.request_date) hasta
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p
 WHERE p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id
   AND (p.concurrent_program_name IN ('FNDWFBG','RAXMTR','RAXTRX') OR p.concurrent_program_name LIKE 'WSHINTERFACE%')
   AND r.request_date >= SYSDATE - 60
 GROUP BY p.concurrent_program_name, r.phase_code, r.status_code
 ORDER BY 1,2,3;

PROMPT >>> 15. Lineas OEOL diferidas / en error en Invoice Interface (todo el ambiente, org 824)
SELECT pa.activity_name, s.activity_status, COUNT(*) cant, MIN(s.begin_date) mas_vieja
  FROM wf_item_activity_statuses s, wf_process_activities pa, oe_order_lines_all l
 WHERE s.item_type = 'OEOL' AND pa.instance_id = s.process_activity
   AND s.activity_status IN ('DEFERRED','ERROR','NOTIFIED')
   AND l.line_id = TO_NUMBER(s.item_key) AND l.org_id = 824
 GROUP BY pa.activity_name, s.activity_status
 ORDER BY 3 DESC;

PROMPT >>> 16. Lineas org 824 enviadas, cerradas o no, sin facturar (ultimos 30 dias)
SELECT h.order_number, l.line_id, l.flow_status_code, l.invoice_interface_status_code,
       l.shipped_quantity, l.invoiced_quantity, l.actual_shipment_date
  FROM oe_order_lines_all l, oe_order_headers_all h
 WHERE l.org_id = 824 AND h.header_id = l.header_id
   AND l.actual_shipment_date >= SYSDATE - 30
   AND NVL(l.shipped_quantity,0) > 0
   AND NVL(l.invoiced_quantity,0) = 0
   AND NVL(l.invoice_interface_status_code,'X') <> 'YES'
 ORDER BY l.actual_shipment_date;

PROMPT ===== FIN =====
SPOOL OFF
