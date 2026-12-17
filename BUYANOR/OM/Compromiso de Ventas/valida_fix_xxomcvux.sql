-- Validación del arreglo XXOMCVUX (Compromiso de Ventas) - BUYANOR UO (org_id 824) - v3 acotada
-- Arranca por las retenciones de cabecera activas (tabla chica) y solo procesa los pedidos con mas de una.
-- FIX = DISTINCT sobre la subconsulta R del reporte -> 1 fila por pedido retenido.
-- Ejecutar con F5 en TOAD.
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
WHENEVER SQLERROR CONTINUE
BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/
SPOOL "D:\soporte_ebs\BUYANOR\OM\Compromiso de Ventas\valida_fix_xxomcvux.txt"

PROMPT >>> 1. Pedidos abiertos de BUYANOR con mas de un hold de cabecera activo (los que el reporte duplica)
SELECT hp.party_name cliente, h.order_number, h.header_id, x.cant_holds
FROM   (SELECT header_id, COUNT(*) cant_holds
        FROM   oe_order_holds_all
        WHERE  line_id IS NULL AND hold_release_id IS NULL AND released_flag = 'N'
        GROUP BY header_id
        HAVING COUNT(*) > 1) x,
       oe_order_headers_all h, hz_cust_accounts ca, hz_parties hp
WHERE  h.header_id = x.header_id
AND    h.org_id = 824
AND    h.open_flag = 'Y'
AND    h.sold_to_org_id = ca.cust_account_id
AND    ca.party_id = hp.party_id
ORDER BY hp.party_name, h.order_number;

PROMPT >>> 2. Detalle de esos holds (nombre del hold y origen)
SELECT h.order_number, hd.name hold_name, hs.hold_entity_code, hs.hold_entity_id, oh.creation_date
FROM   oe_order_holds_all oh, oe_hold_sources_all hs, oe_hold_definitions hd, oe_order_headers_all h
WHERE  oh.header_id = h.header_id
AND    oh.line_id IS NULL AND oh.hold_release_id IS NULL AND oh.released_flag = 'N'
AND    oh.hold_source_id = hs.hold_source_id
AND    hs.hold_id = hd.hold_id
AND    h.org_id = 824 AND h.open_flag = 'Y'
AND    h.header_id IN (SELECT header_id FROM oe_order_holds_all
                       WHERE line_id IS NULL AND hold_release_id IS NULL AND released_flag = 'N'
                       GROUP BY header_id HAVING COUNT(*) > 1)
ORDER BY h.order_number, oh.creation_date;

PROMPT >>> 3. Join R ORIGINAL vs CORREGIDO para esos pedidos (filas que aporta cada pedido al join)
SELECT h.order_number,
       (SELECT COUNT(*) FROM oe_order_holds_v a
         WHERE a.header_id = h.header_id AND a.line_id IS NULL AND a.hold_release_id IS NULL AND a.released_flag = 'N') r_original,
       (SELECT COUNT(*) FROM (SELECT DISTINCT header_id FROM oe_order_holds_v a
                               WHERE a.line_id IS NULL AND a.hold_release_id IS NULL AND a.released_flag = 'N') d
         WHERE d.header_id = h.header_id) r_corregido
FROM   oe_order_headers_all h
WHERE  h.org_id = 824 AND h.open_flag = 'Y'
AND    h.header_id IN (SELECT header_id FROM oe_order_holds_all
                       WHERE line_id IS NULL AND hold_release_id IS NULL AND released_flag = 'N'
                       GROUP BY header_id HAVING COUNT(*) > 1)
ORDER BY h.order_number;

PROMPT >>> 4. Detalle del reporte CORREGIDO para MAYCAR (comparar con el Excel: cada linea una vez)
SELECT h.order_number, p.ordered_item, p.suma_pedido, p.suma_env - p.suma_dev enviadas,
       p.suma_pedido - p.suma_env + p.suma_dev pendientes, p.precio,
       Decode(r.header_id,NULL,'No','Si') retenido
FROM   (SELECT l.header_id, l.inventory_item_id, l.ordered_item, l.unit_selling_price precio, nvl(l.attribute18,-1) color,
               Nvl(Sum(decode(l.line_category_code,'ORDER',l.ordered_quantity)),0) suma_pedido,
               Nvl(Sum(decode(l.line_category_code,'ORDER',l.shipped_quantity)),0) suma_env,
               Nvl(Sum(decode(l.line_category_code,'RETURN',l.ordered_quantity)),0) suma_dev,
               Count(*) nrolineas, SUM(Decode(l.open_flag,'N',1,0)) nrocerradas
        FROM   oe_order_lines_all l, oe_order_headers_all h0, hz_cust_accounts ca, hz_parties hp
        WHERE  l.header_id = h0.header_id
        AND    h0.org_id = 824 AND h0.open_flag = 'Y'
        AND    h0.sold_to_org_id = ca.cust_account_id AND ca.party_id = hp.party_id
        AND    hp.party_name LIKE 'MAYCAR%'
        AND    Nvl(l.cancelled_flag,'X') = 'N' AND l.booked_flag = 'Y' AND Nvl(l.ordered_quantity,0) <> 0
        GROUP BY l.header_id, l.inventory_item_id, l.ordered_item, l.unit_selling_price, l.item_identifier_type, nvl(l.attribute18,-1)
        HAVING Sum(l.ordered_quantity) - Nvl(Sum(l.shipped_quantity),0) > 0) p,
       oe_order_headers_all h,
       (SELECT DISTINCT header_id FROM oe_order_holds_v a
         WHERE a.line_id IS NULL AND a.hold_release_id IS NULL AND a.released_flag = 'N') r   -- FIX
WHERE  h.header_id = p.header_id
AND    h.header_id = r.header_id(+)
AND    p.nrolineas > p.nrocerradas
ORDER BY h.order_number, p.ordered_item;

PROMPT ===== FIN =====
SPOOL OFF
