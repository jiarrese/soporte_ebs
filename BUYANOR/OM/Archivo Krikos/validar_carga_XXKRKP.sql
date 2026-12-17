BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


-- Validacion de la carga XXOMKRKP (antes de correr el proceso xx_om_krk_orders_pk.process)
-- Esperado para las 3 pruebas: 3 headers y 5 lineas (2 + 2 + 1), sin huerfanas.
-- Si hoy hubo otras cargas, acotar con AND h.attribute15 BETWEEN <desde> AND <hasta>.
SET LINESIZE 250 PAGESIZE 200 VERIFY OFF

PROMPT === 1) Headers cargados hoy (esperado: 3) ===
SELECT h.attribute15                  id_carga,
       h.orig_sys_document_ref        doc_ref,
       h.order_number,
       h.customer_po_number           oc,
       h.attribute12                  ean_comprador,
       h.attribute10                  ean_proveedor,
       h.attribute9                   ean_entrega,
       h.attribute4                   fecha_oc,
       h.attribute3                   fecha_envio_ped,
       h.attribute19                  due_date,
       h.attribute5                   fecha_hora_envio,
       h.attribute2                   fecha_turno_entrega,
       h.shipping_instructions        observaciones,
       LENGTH(h.shipping_instructions) long_obs,
       h.booked_flag, h.ready_flag, h.error_flag, h.order_source
  FROM oe_headers_iface_all h
 WHERE h.order_source = 'Supermercados'
   AND h.creation_date >= TRUNC(SYSDATE)
 ORDER BY h.attribute15;

PROMPT === 2) Lineas por header (esperado: 2 / 2 / 1) ===
SELECT l.attribute15                  id_carga,
       l.attribute1                   tipo,
       l.line_number,
       l.orig_sys_line_ref,
       l.attribute2                   ean_producto,
       l.attribute3                   un_x_paquete,
       l.attribute4                   cant_unidades,
       l.ordered_quantity,
       l.calculate_price_flag,
       l.unit_selling_price,
       l.unit_list_price
  FROM oe_lines_iface_all l
 WHERE l.creation_date >= TRUNC(SYSDATE)
   AND l.created_by = 3
 ORDER BY l.attribute15, l.line_number;

PROMPT === 3) Lineas huerfanas (sin header) -> esperado: 0 filas ===
SELECT l.attribute15, l.attribute1, l.attribute2, l.ordered_quantity
  FROM oe_lines_iface_all l
 WHERE l.creation_date >= TRUNC(SYSDATE)
   AND l.created_by = 3
   AND NOT EXISTS (SELECT 1 FROM oe_headers_iface_all h
                    WHERE h.attribute15 = l.attribute15);

PROMPT === 4) Headers sin lineas -> esperado: 0 filas ===
SELECT h.attribute15, h.orig_sys_document_ref
  FROM oe_headers_iface_all h
 WHERE h.order_source = 'Supermercados'
   AND h.creation_date >= TRUNC(SYSDATE)
   AND NOT EXISTS (SELECT 1 FROM oe_lines_iface_all l
                    WHERE l.attribute15 = h.attribute15);

PROMPT === 5) Resolucion de cliente/sucursal por EAN de entrega (ATTRIBUTE9) ===
PROMPT     Una fila por site que coincide. SIN_SITE o mas de 1 fila = problema.
SELECT h.attribute15, h.attribute9 ean_entrega,
       NVL2(s.cust_acct_site_id, 'OK', 'SIN_SITE') estado,
       s.cust_acct_site_id, s.cust_account_id, s.orig_system_reference, s.org_id
  FROM oe_headers_iface_all h
  LEFT JOIN hz_cust_acct_sites_all s
         ON s.ece_tp_location_code = h.attribute9
 WHERE h.order_source = 'Supermercados'
   AND h.creation_date >= TRUNC(SYSDATE)
 ORDER BY h.attribute15;

PROMPT === 6) Resolucion de la organizacion por EAN proveedor (ATTRIBUTE10) ===
SELECT h.attribute15, h.attribute10 ean_proveedor,
       NVL2(o.organization_id, 'OK', 'SIN_ORG') estado,
       o.organization_id, o.name
  FROM oe_headers_iface_all h
  LEFT JOIN hr_all_organization_units o
         ON o.attribute6 = h.attribute10
 WHERE h.order_source = 'Supermercados'
   AND h.creation_date >= TRUNC(SYSDATE)
 ORDER BY h.attribute15;

PROMPT === 7) Resolucion del item por EAN (GTIN) de cada linea ===
PROMPT     SIN_ITEM o item repetido = problema.
SELECT l.attribute15, l.line_number, l.attribute2 ean_producto,
       NVL2(x.inventory_item_id, 'OK', 'SIN_ITEM') estado,
       x.inventory_item_id, x.organization_id
  FROM oe_lines_iface_all l
  LEFT JOIN mtl_cross_references x
         ON x.cross_reference = l.attribute2
        AND x.cross_reference_type = 'GTIN'
 WHERE l.creation_date >= TRUNC(SYSDATE)
   AND l.created_by = 3
   AND l.attribute1 = 'L'
 ORDER BY l.attribute15, l.line_number;

PROMPT === 8) Chequeos de formato (esperado: 0 filas) ===
SELECT h.attribute15, 'OC vacia con order_number' motivo
  FROM oe_headers_iface_all h
 WHERE h.order_source = 'Supermercados' AND h.creation_date >= TRUNC(SYSDATE)
   AND h.order_number IS NOT NULL AND h.customer_po_number IS NULL
UNION ALL
SELECT h.attribute15, 'fecha OC (ATTRIBUTE4) no es YYYYMMDD'
  FROM oe_headers_iface_all h
 WHERE h.order_source = 'Supermercados' AND h.creation_date >= TRUNC(SYSDATE)
   AND (h.attribute4 IS NULL OR NOT REGEXP_LIKE(h.attribute4, '^[0-9]{8}$'))
UNION ALL
SELECT h.attribute15, 'observaciones truncadas (56 = tope del campo)'
  FROM oe_headers_iface_all h
 WHERE h.order_source = 'Supermercados' AND h.creation_date >= TRUNC(SYSDATE)
   AND LENGTH(h.shipping_instructions) >= 56
UNION ALL
SELECT l.attribute15, 'cantidad nula o <= 0 en linea ' || l.line_number
  FROM oe_lines_iface_all l
 WHERE l.creation_date >= TRUNC(SYSDATE) AND l.created_by = 3 AND l.attribute1 = 'L'
   AND (l.ordered_quantity IS NULL OR l.ordered_quantity <= 0);


SELECT cross_reference_type, cross_reference, inventory_item_id,
       org_independent_flag, organization_id
  FROM mtl_cross_references
 WHERE LTRIM(cross_reference,'0') IN ('7790064000261','7790064105195',
       '7790064001558','7790064006003','7790064104686')
 ORDER BY cross_reference;
 
 
 SELECT x.cross_reference, x.inventory_item_id, i.segment1, i.description,
       i.organization_id, i.primary_uom_code, i.secondary_uom_code,
       i.inventory_item_status_code status, i.customer_order_enabled_flag pedible
  FROM mtl_cross_references x
  LEFT JOIN mtl_system_items_b i
         ON i.inventory_item_id = x.inventory_item_id
        AND i.organization_id = 1748
 WHERE x.cross_reference_type = 'GTIN'
   AND LTRIM(x.cross_reference,'0') IN ('7790064000261','7790064105195',
       '7790064001558','7790064006003','7790064104686')
 ORDER BY x.cross_reference;
 
 SELECT 'SHIP_TO' uso, u.site_use_id, u.status, u.org_id, u.order_type_id,
       u.price_list_id, u.bill_to_site_use_id
  FROM hz_cust_site_uses_all u WHERE u.site_use_id = 337059
UNION ALL
SELECT 'BILL_TO', b.site_use_id, b.status, b.org_id, b.order_type_id,
       b.price_list_id, NULL
  FROM hz_cust_site_uses_all b
 WHERE b.site_use_id = (SELECT bill_to_site_use_id FROM hz_cust_site_uses_all
                         WHERE site_use_id = 337059);


SELECT h.order_number, h.header_id, h.cust_po_number, h.orig_sys_document_ref,
       h.shipping_instructions, h.order_type_id, h.flow_status_code, h.booked_flag
  FROM oe_order_headers_all h
 WHERE h.header_id IN (11885328, 11885329);

SELECT l.header_id, l.line_number, l.inventory_item_id, l.ordered_quantity,
       l.order_quantity_uom, l.unit_list_price, l.unit_selling_price, l.flow_status_code
  FROM oe_order_lines_all l
 WHERE l.header_id IN (11885328, 11885329)
 ORDER BY l.header_id, l.line_number;