/* =====================================================================
   BUYANOR (org_id 824) - Pedido 103239 con bultos decimales
   Remito 39-72025 / Factura 41-14314
   Diagnostico (solo SELECT). Ejecutar con F5 en TOAD.
   Salida: D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\diag_bultos_103239.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 4000
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\diag_bultos_103239.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/

PROMPT >>> 1. Cabecera del pedido
SELECT h.header_id, h.order_number, h.org_id, h.order_type_id, h.flow_status_code,
       h.ordered_date, h.sold_to_org_id, h.context,
       h.attribute1||'|'||h.attribute2||'|'||h.attribute3||'|'||h.attribute4||'|'||h.attribute5||'|'||
       h.attribute6||'|'||h.attribute7||'|'||h.attribute8||'|'||h.attribute9||'|'||h.attribute10||'|'||
       h.attribute11||'|'||h.attribute12||'|'||h.attribute13||'|'||h.attribute14||'|'||h.attribute15 attrs_1_15
  FROM oe_order_headers_all h
 WHERE h.order_number = 103239
   AND h.org_id = 824;

PROMPT >>> 2. Lineas del pedido (cantidades primaria/secundaria + DFF)
SELECT l.line_id, l.line_number||'.'||l.shipment_number lin, l.ordered_item, l.inventory_item_id,
       l.ship_from_org_id, l.ordered_quantity, l.order_quantity_uom,
       l.ordered_quantity2, l.ordered_quantity_uom2,
       l.shipped_quantity, l.shipped_quantity2, l.invoiced_quantity,
       l.unit_selling_price, l.flow_status_code, l.split_from_line_id, l.context,
       l.attribute1||'|'||l.attribute2||'|'||l.attribute3||'|'||l.attribute4||'|'||l.attribute5||'|'||
       l.attribute6||'|'||l.attribute7||'|'||l.attribute8||'|'||l.attribute9||'|'||l.attribute10||'|'||
       l.attribute11||'|'||l.attribute12||'|'||l.attribute13||'|'||l.attribute14||'|'||l.attribute15 attrs_1_15
  FROM oe_order_lines_all l
 WHERE l.header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 103239 AND org_id = 824)
 ORDER BY l.line_number, l.shipment_number;

PROMPT >>> 3. Articulos del pedido (UOM primaria/secundaria, dual UOM, DFF)
SELECT msi.organization_id, msi.inventory_item_id, msi.segment1, msi.description,
       msi.primary_uom_code, msi.secondary_uom_code, msi.tracking_quantity_ind,
       msi.dual_uom_control, msi.secondary_default_ind, msi.dual_uom_deviation_high, msi.dual_uom_deviation_low,
       msi.unit_weight, msi.weight_uom_code, msi.attribute_category,
       msi.attribute1||'|'||msi.attribute2||'|'||msi.attribute3||'|'||msi.attribute4||'|'||msi.attribute5||'|'||
       msi.attribute6||'|'||msi.attribute7||'|'||msi.attribute8||'|'||msi.attribute9||'|'||msi.attribute10||'|'||
       msi.attribute11||'|'||msi.attribute12||'|'||msi.attribute13||'|'||msi.attribute14||'|'||msi.attribute15 attrs_1_15
  FROM mtl_system_items_b msi
 WHERE (msi.inventory_item_id, msi.organization_id) IN
       (SELECT l.inventory_item_id, l.ship_from_org_id
          FROM oe_order_lines_all l
         WHERE l.header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 103239 AND org_id = 824));

PROMPT >>> 4. Conversiones UOM (especificas del articulo y estandar de las UOM involucradas)
SELECT muc.inventory_item_id, muc.uom_code, muc.uom_class, muc.conversion_rate, muc.disable_date
  FROM mtl_uom_conversions muc
 WHERE muc.inventory_item_id IN (SELECT l.inventory_item_id FROM oe_order_lines_all l
                                  WHERE l.header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 103239 AND org_id = 824))
    OR (muc.inventory_item_id = 0
        AND muc.uom_class IN (SELECT uom_class FROM mtl_units_of_measure
                               WHERE uom_code IN (SELECT l.order_quantity_uom FROM oe_order_lines_all l
                                                   WHERE l.header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 103239 AND org_id = 824))))
 ORDER BY muc.inventory_item_id, muc.uom_class, muc.uom_code;

SELECT mucc.inventory_item_id, mucc.from_uom_code, mucc.to_uom_code, mucc.conversion_rate, mucc.disable_date
  FROM mtl_uom_class_conversions mucc
 WHERE mucc.inventory_item_id IN (SELECT l.inventory_item_id FROM oe_order_lines_all l
                                   WHERE l.header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 103239 AND org_id = 824));

PROMPT >>> 5. Delivery details (cantidades enviadas + DFF)
SELECT wdd.delivery_detail_id, wdd.source_line_id, wda.delivery_id, wdd.container_flag,
       wdd.requested_quantity, wdd.requested_quantity_uom, wdd.shipped_quantity,
       wdd.requested_quantity2, wdd.requested_quantity_uom2, wdd.shipped_quantity2,
       wdd.released_status, wdd.net_weight, wdd.gross_weight, wdd.attribute_category,
       wdd.attribute1||'|'||wdd.attribute2||'|'||wdd.attribute3||'|'||wdd.attribute4||'|'||wdd.attribute5||'|'||
       wdd.attribute6||'|'||wdd.attribute7||'|'||wdd.attribute8||'|'||wdd.attribute9||'|'||wdd.attribute10||'|'||
       wdd.attribute11||'|'||wdd.attribute12||'|'||wdd.attribute13||'|'||wdd.attribute14||'|'||wdd.attribute15 attrs_1_15
  FROM wsh_delivery_details wdd, wsh_delivery_assignments wda
 WHERE wda.delivery_detail_id = wdd.delivery_detail_id
   AND wdd.source_code = 'OE'
   AND wdd.source_header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 103239 AND org_id = 824)
 ORDER BY wdd.source_line_id, wdd.delivery_detail_id;

PROMPT >>> 6. Entregas (number_of_lpn, waybill, DFF)
SELECT wnd.delivery_id, wnd.name, wnd.waybill, wnd.number_of_lpn, wnd.gross_weight, wnd.net_weight,
       wnd.weight_uom_code, wnd.status_code, wnd.confirm_date, wnd.attribute_category,
       wnd.attribute1||'|'||wnd.attribute2||'|'||wnd.attribute3||'|'||wnd.attribute4||'|'||wnd.attribute5||'|'||
       wnd.attribute6||'|'||wnd.attribute7||'|'||wnd.attribute8||'|'||wnd.attribute9||'|'||wnd.attribute10||'|'||
       wnd.attribute11||'|'||wnd.attribute12||'|'||wnd.attribute13||'|'||wnd.attribute14||'|'||wnd.attribute15 attrs_1_15,
       wnd.global_attribute_category,
       wnd.global_attribute1||'|'||wnd.global_attribute2||'|'||wnd.global_attribute3||'|'||wnd.global_attribute4||'|'||
       wnd.global_attribute5||'|'||wnd.global_attribute6||'|'||wnd.global_attribute7||'|'||wnd.global_attribute8 gattrs_1_8
  FROM wsh_new_deliveries wnd
 WHERE wnd.delivery_id IN (SELECT wda.delivery_id
                             FROM wsh_delivery_details wdd, wsh_delivery_assignments wda
                            WHERE wda.delivery_detail_id = wdd.delivery_detail_id
                              AND wdd.source_code = 'OE'
                              AND wdd.source_header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 103239 AND org_id = 824));

PROMPT >>> 7. Documentos de la entrega (numeracion de remito)
SELECT wdi.entity_name, wdi.entity_id, wdi.document_type, wdi.sequence_number, wdi.status, wdi.creation_date
  FROM wsh_document_instances wdi
 WHERE wdi.entity_name = 'WSH_NEW_DELIVERIES'
   AND wdi.entity_id IN (SELECT wda.delivery_id
                           FROM wsh_delivery_details wdd, wsh_delivery_assignments wda
                          WHERE wda.delivery_detail_id = wdd.delivery_detail_id
                            AND wdd.source_code = 'OE'
                            AND wdd.source_header_id IN (SELECT header_id FROM oe_order_headers_all WHERE order_number = 103239 AND org_id = 824));

PROMPT >>> 8. Factura (cabecera)
SELECT t.customer_trx_id, t.trx_number, t.trx_date, t.cust_trx_type_id, t.batch_source_id,
       t.interface_header_attribute1, t.interface_header_attribute3, t.attribute_category,
       t.attribute1||'|'||t.attribute2||'|'||t.attribute3||'|'||t.attribute4||'|'||t.attribute5||'|'||
       t.attribute6||'|'||t.attribute7||'|'||t.attribute8||'|'||t.attribute9||'|'||t.attribute10||'|'||
       t.attribute11||'|'||t.attribute12||'|'||t.attribute13||'|'||t.attribute14||'|'||t.attribute15 attrs_1_15,
       t.global_attribute_category,
       t.global_attribute1||'|'||t.global_attribute2||'|'||t.global_attribute3||'|'||t.global_attribute4||'|'||
       t.global_attribute5||'|'||t.global_attribute6||'|'||t.global_attribute7||'|'||t.global_attribute8||'|'||
       t.global_attribute9||'|'||t.global_attribute10 gattrs_1_10
  FROM ra_customer_trx_all t
 WHERE t.org_id = 824
   AND (t.interface_header_attribute1 = '103239' OR t.trx_number LIKE '%14314%');

PROMPT >>> 9. Factura (lineas)
SELECT tl.customer_trx_id, tl.customer_trx_line_id, tl.line_number, tl.line_type, tl.inventory_item_id,
       tl.quantity_invoiced, tl.uom_code, tl.unit_selling_price, tl.extended_amount,
       tl.interface_line_attribute3, tl.interface_line_attribute6, tl.attribute_category,
       tl.attribute1||'|'||tl.attribute2||'|'||tl.attribute3||'|'||tl.attribute4||'|'||tl.attribute5||'|'||
       tl.attribute6||'|'||tl.attribute7||'|'||tl.attribute8||'|'||tl.attribute9||'|'||tl.attribute10||'|'||
       tl.attribute11||'|'||tl.attribute12||'|'||tl.attribute13||'|'||tl.attribute14||'|'||tl.attribute15 attrs_1_15,
       tl.global_attribute_category,
       tl.global_attribute1||'|'||tl.global_attribute2||'|'||tl.global_attribute3||'|'||tl.global_attribute4||'|'||
       tl.global_attribute5||'|'||tl.global_attribute6||'|'||tl.global_attribute7||'|'||tl.global_attribute8 gattrs_1_8
  FROM ra_customer_trx_lines_all tl
 WHERE tl.customer_trx_id IN (SELECT t.customer_trx_id FROM ra_customer_trx_all t
                               WHERE t.org_id = 824
                                 AND (t.interface_header_attribute1 = '103239' OR t.trx_number LIKE '%14314%'))
   AND tl.line_type = 'LINE'
 ORDER BY tl.customer_trx_id, tl.line_number;

PROMPT >>> 10. Columnas con BULTO en esquemas custom/apps
SELECT owner, table_name, column_name, data_type, data_precision, data_scale
  FROM all_tab_columns
 WHERE UPPER(column_name) LIKE '%BULTO%'
   AND owner NOT IN ('SYS','SYSTEM')
 ORDER BY owner, table_name, column_name;

PROMPT >>> 11. DFF con prompt "Bulto"
SELECT u.application_id, u.descriptive_flexfield_name, u.descriptive_flex_context_code,
       u.application_column_name, u.form_left_prompt, b.flex_value_set_id
  FROM fnd_descr_flex_col_usage_tl u, fnd_descr_flex_column_usages b
 WHERE u.application_id = b.application_id
   AND u.descriptive_flexfield_name = b.descriptive_flexfield_name
   AND u.descriptive_flex_context_code = b.descriptive_flex_context_code
   AND u.application_column_name = b.application_column_name
   AND u.language = USERENV('LANG')
   AND UPPER(u.form_left_prompt) LIKE '%BULTO%';

PROMPT >>> 12. Programas que imprimieron remito/factura (ultimos 60 dias)
SELECT r.request_id, r.request_date, p.concurrent_program_name, p.user_concurrent_program_name,
       r.phase_code, r.status_code, SUBSTR(r.argument_text,1,400) args
  FROM fnd_concurrent_requests r, fnd_concurrent_programs_vl p
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id = r.program_application_id
   AND r.request_date > SYSDATE - 60
   AND (r.argument_text LIKE '%103239%' OR r.argument_text LIKE '%72025%' OR r.argument_text LIKE '%14314%')
 ORDER BY r.request_date;

PROMPT ===== FIN =====
SPOOL OFF
