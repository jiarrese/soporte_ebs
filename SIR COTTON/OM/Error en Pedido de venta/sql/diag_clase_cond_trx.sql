-- =====================================================================
-- SIR COTTON (ORG_ID 995) - Pedido 2258 - APP-JL-62527
-- "Ingrese un valor en el campo Clase de Condicion de Transaccion"
-- Diagnostico: GDF del articulo TE31170 vs articulos que funcionan
-- Ejecutar con F5 en TOAD. Solo lectura.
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
SPOOL "D:\soporte_ebs\SIR COTTON\OM\Error en Pedido de venta\salidas\diag_clase_cond_trx.txt"

PROMPT >>> 1. Mapeo de segmentos GDF (items y lineas OM) - que ATTRIBUTE es la Clase Condicion Transaccion
SELECT c.descriptive_flexfield_name dff, c.descriptive_flex_context_code contexto,
       c.application_column_name columna, c.end_user_column_name segmento,
       c.required_flag req, c.enabled_flag hab, c.default_type, c.default_value
  FROM fnd_descr_flex_column_usages c
 WHERE c.descriptive_flexfield_name IN ('JG_MTL_SYSTEM_ITEMS','JG_OE_ORDER_LINES','JG_OE_ORDER_HEADERS')
   AND c.descriptive_flex_context_code LIKE 'JL.AR%'
 ORDER BY 1, 2, c.column_seq_num;

PROMPT >>> 2. Cabecera pedido 2258 (org 995)
SELECT h.header_id, h.order_number, h.org_id, h.order_type_id, t.name tipo_pedido,
       h.ship_from_org_id, h.sold_to_org_id, h.flow_status_code,
       h.global_attribute_category gac, h.global_attribute1 ga1, h.global_attribute2 ga2, h.global_attribute3 ga3
  FROM oe_order_headers_all h, oe_transaction_types_tl t
 WHERE h.order_number = 2258 AND h.org_id = 995
   AND t.transaction_type_id = h.order_type_id AND t.language = USERENV('LANG');

PROMPT >>> 3. Tipo de pedido: almacen por defecto
SELECT t.transaction_type_id, t.warehouse_id, p.organization_code
  FROM oe_transaction_types_all t, oe_order_headers_all h, mtl_parameters p
 WHERE h.order_number = 2258 AND h.org_id = 995
   AND t.transaction_type_id = h.order_type_id AND p.organization_id(+) = t.warehouse_id;

PROMPT >>> 4. Lineas existentes del pedido 2258 (si hay)
SELECT l.line_number||'.'||l.shipment_number linea, l.ordered_item, l.ship_from_org_id,
       l.global_attribute_category gac, l.global_attribute1 ga1, l.global_attribute2 ga2,
       l.global_attribute3 ga3, l.global_attribute4 ga4, l.global_attribute5 ga5, l.global_attribute6 ga6
  FROM oe_order_lines_all l, oe_order_headers_all h
 WHERE h.order_number = 2258 AND h.org_id = 995 AND l.header_id = h.header_id;

PROMPT >>> 5. Articulo TE31170 - GDF en todas las organizaciones
SELECT p.organization_code org, i.organization_id, i.inventory_item_id, i.segment1, i.inventory_item_status_code status,
       i.customer_order_enabled_flag coe, i.global_attribute_category gac,
       i.global_attribute1 ga1, i.global_attribute2 ga2, i.global_attribute3 ga3, i.global_attribute4 ga4,
       i.global_attribute5 ga5, i.global_attribute6 ga6, i.global_attribute7 ga7, i.global_attribute8 ga8,
       i.global_attribute9 ga9, i.global_attribute10 ga10, i.creation_date, i.last_update_date
  FROM mtl_system_items_b i, mtl_parameters p
 WHERE i.segment1 = 'TE31170' AND p.organization_id = i.organization_id
 ORDER BY p.organization_code;

PROMPT >>> 6. Articulos TE pedidos OK en org 995 (pedidos 2200-2257) - GDF del item en el almacen de la linea
SELECT DISTINCT p.organization_code org, i.segment1, i.global_attribute_category gac,
       i.global_attribute1 ga1, i.global_attribute2 ga2, i.global_attribute3 ga3, i.global_attribute4 ga4,
       i.global_attribute5 ga5, i.global_attribute6 ga6, i.global_attribute7 ga7, i.global_attribute8 ga8
  FROM oe_order_headers_all h, oe_order_lines_all l, mtl_system_items_b i, mtl_parameters p
 WHERE h.order_number BETWEEN 2200 AND 2257 AND h.org_id = 995
   AND l.header_id = h.header_id
   AND i.inventory_item_id = l.inventory_item_id AND i.organization_id = l.ship_from_org_id
   AND p.organization_id = i.organization_id
   AND i.segment1 LIKE 'TE%';

PROMPT >>> 7. GDF de lineas OK en org 995 (pedidos 2200-2257)
SELECT h.order_number, l.ordered_item, l.ship_from_org_id, l.global_attribute_category gac,
       l.global_attribute1 ga1, l.global_attribute2 ga2, l.global_attribute3 ga3,
       l.global_attribute4 ga4, l.global_attribute5 ga5, l.global_attribute6 ga6
  FROM oe_order_headers_all h, oe_order_lines_all l
 WHERE h.order_number BETWEEN 2200 AND 2257 AND h.org_id = 995
   AND l.header_id = h.header_id
   AND ROWNUM <= 20;

PROMPT >>> 8. Clases de condicion de transaccion definidas (Latin Tax)
SELECT DISTINCT a.org_id, a.tax_attr_class_type, a.tax_attr_class_code, a.enabled_flag
  FROM jl_zz_ar_tx_att_cls a
 WHERE a.tax_attr_class_type = 'TRANSACTION_CLASS'
 ORDER BY 1, 3;

PROMPT ===== FIN =====
SPOOL OFF
