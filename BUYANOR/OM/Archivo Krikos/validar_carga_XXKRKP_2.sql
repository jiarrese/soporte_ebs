-- Revalidacion replicando los criterios reales del package (ltrim de ceros, sites activos SHIP_TO)
SET LINESIZE 200 PAGESIZE 200 VERIFY OFF
COLUMN ean_producto FORMAT A16
COLUMN ean_entrega  FORMAT A15
COLUMN site_ref     FORMAT A16
COLUMN cross_reference FORMAT A16
COLUMN item         FORMAT A30

PROMPT === A) Item por EAN como lo busca el package (ltrim '0' y cualquier org) ===
SELECT l.attribute15 id_carga, l.line_number, l.attribute2 ean_producto,
       x.cross_reference, x.org_independent_flag oi, x.organization_id org_xref,
       x.inventory_item_id, i.segment1 item, i.organization_id org_item
  FROM oe_lines_iface_all l
  LEFT JOIN mtl_cross_references x
         ON x.cross_reference_type = 'GTIN'
        AND LTRIM(x.cross_reference,'0') = LTRIM(l.attribute2,'0')
  LEFT JOIN mtl_system_items_b i
         ON i.inventory_item_id = x.inventory_item_id
        AND i.organization_id IN (SELECT organization_id FROM mtl_parameters
                                   WHERE organization_id = i.organization_id)
 WHERE l.creation_date >= TRUNC(SYSDATE) AND l.created_by = 3 AND l.attribute1 = 'L'
 ORDER BY l.attribute15, l.line_number;

PROMPT === B) Sites activos SHIP_TO por EAN de entrega (esperado: 1 fila por header) ===
SELECT h.attribute15 id_carga, h.attribute9 ean_entrega,
       s.cust_acct_site_id, s.orig_system_reference site_ref,
       s.status st_site, u.site_use_id, u.status st_uso, u.org_id,
       u.warehouse_id, u.price_list_id, u.order_type_id
  FROM oe_headers_iface_all h
  JOIN hz_cust_acct_sites_all s ON s.ece_tp_location_code = h.attribute9
  LEFT JOIN hz_cust_site_uses_all u
         ON u.cust_acct_site_id = s.cust_acct_site_id
        AND u.site_use_code = 'SHIP_TO'
 WHERE h.order_source = 'Supermercados'
   AND h.creation_date >= TRUNC(SYSDATE)
 ORDER BY h.attribute15, s.cust_acct_site_id;
