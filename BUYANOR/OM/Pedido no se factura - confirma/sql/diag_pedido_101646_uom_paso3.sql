-- =====================================================================
-- Paso 3 - Pedido 101646 (Buyanor org 824 / inv org 1748)
-- OE dice shipping_interfaced_flag=Y pero WSH no trae filas para TODO el pedido.
-- Descartar sesion/ambiente y ver estado WF de las lineas abiertas.
-- Solo lectura. Ejecutar con F5 en TOAD.
-- Salida: D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\diag_pedido_101646_uom_paso3.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\diag_pedido_101646_uom_paso3.txt"

PROMPT >>> 1. Sesion / instancia
SELECT SYS_CONTEXT('USERENV','DB_NAME') db_name, SYS_CONTEXT('USERENV','SESSION_USER') usuario,
       SYS_CONTEXT('USERENV','CURRENT_SCHEMA') esquema, SYSDATE FROM dual;

PROMPT >>> 2. Que es WSH_DELIVERY_DETAILS para esta sesion (sinonimo / tabla)
SELECT owner, object_name, object_type, status FROM all_objects
 WHERE object_name = 'WSH_DELIVERY_DETAILS';
SELECT owner, synonym_name, table_owner, table_name, db_link FROM all_synonyms
 WHERE synonym_name = 'WSH_DELIVERY_DETAILS';

PROMPT >>> 3. Hay WSH para otros pedidos de la org 1748 en el ultimo mes?
SELECT COUNT(*) cant_wdd, MIN(creation_date) desde, MAX(creation_date) hasta
  FROM wsh_delivery_details
 WHERE organization_id = 1748
   AND creation_date >= SYSDATE - 60;

PROMPT >>> 4. WSH del pedido buscando por source_header_number (por si el header_id no matchea)
SELECT delivery_detail_id, source_header_id, source_header_number, source_line_id, released_status,
       requested_quantity, requested_quantity2
  FROM wsh_delivery_details
 WHERE source_header_number = '101646';

PROMPT >>> 5. Historial de purga de WSH (si existe)
SELECT COUNT(*) cant_hist FROM wsh_delivery_details
 WHERE source_line_id IN (SELECT line_id FROM oe_order_lines_all WHERE header_id = 11881666);

PROMPT >>> 6. Lineas del pedido - fechas de envio y facturacion
SELECT l.line_id, l.line_number||'.'||l.shipment_number linea, l.flow_status_code,
       l.actual_shipment_date, l.shipping_interfaced_flag, l.invoice_interface_status_code,
       l.invoiced_quantity, l.fulfilled_flag, l.creation_date, l.last_update_date, l.last_updated_by
  FROM oe_order_lines_all l
 WHERE l.header_id = 11881666
 ORDER BY l.line_number, l.shipment_number;

PROMPT >>> 7. Workflow de las lineas abiertas - actividades activas / con error
SELECT wias.item_key, wpa.process_name, wpa.instance_label actividad, wias.activity_status,
       wias.activity_result_code, wias.begin_date, wias.error_name, wias.error_message
  FROM wf_item_activity_statuses wias
  JOIN wf_process_activities wpa ON wpa.instance_id = wias.process_activity
 WHERE wias.item_type = 'OEOL'
   AND wias.item_key IN ('47449703','47449704')
 ORDER BY wias.item_key, wias.begin_date;

PROMPT >>> 8. Mensajes de proceso OM sobre el pedido
SELECT m.line_id, m.process_activity, mt.message_text, m.creation_date
  FROM oe_processing_msgs m
  JOIN oe_processing_msgs_tl mt ON mt.transaction_id = m.transaction_id AND mt.language = USERENV('LANG')
 WHERE m.header_id = 11881666
 ORDER BY m.creation_date;

PROMPT ===== FIN =====
SPOOL OFF
