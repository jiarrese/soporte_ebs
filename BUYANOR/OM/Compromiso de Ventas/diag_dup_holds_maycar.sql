-- Diagnóstico duplicados XXOMCVUX (Compromiso de Ventas) - cliente MAYCAR, BUYANOR UO (org_id 824)
-- Ejecutar con F5 en TOAD. Salida: D:\soporte_ebs\BUYANOR\OM\Compromiso de Ventas\diag_dup_holds_maycar.txt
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
SPOOL "D:\soporte_ebs\BUYANOR\OM\Compromiso de Ventas\diag_dup_holds_maycar.txt"

PROMPT >>> 1. Retenciones de cabecera activas por pedido (subquery R del reporte) - MAYCAR
SELECT h.order_number, h.header_id, COUNT(*) cant_holds_cab_activos
FROM   oe_order_headers_all h, oe_order_holds_v a
WHERE  a.header_id = h.header_id
AND    a.line_id IS NULL AND a.hold_release_id IS NULL AND a.released_flag = 'N'
AND    h.org_id = 824
AND    h.order_number BETWEEN 102718 AND 102735
GROUP BY h.order_number, h.header_id
ORDER BY h.order_number;

PROMPT >>> 2. Detalle de esas retenciones (hold, origen, fecha)
SELECT h.order_number, oh.order_hold_id, hd.name hold_name,
       hs.hold_entity_code, hs.hold_entity_id, hs.hold_source_id,
       oh.creation_date, oh.released_flag
FROM   oe_order_headers_all h, oe_order_holds_all oh, oe_hold_sources_all hs, oe_hold_definitions hd
WHERE  oh.header_id = h.header_id
AND    oh.line_id IS NULL AND oh.hold_release_id IS NULL AND oh.released_flag = 'N'
AND    oh.hold_source_id = hs.hold_source_id
AND    hs.hold_id = hd.hold_id
AND    h.org_id = 824
AND    h.order_number BETWEEN 102718 AND 102735
ORDER BY h.order_number, oh.order_hold_id;

PROMPT >>> 3. Pedidos de toda la UO con >1 retención de cabecera activa (impacto en el reporte)
SELECT h.order_number, h.sold_to_org_id, COUNT(*) cant_holds
FROM   oe_order_headers_all h, oe_order_holds_v a
WHERE  a.header_id = h.header_id
AND    a.line_id IS NULL AND a.hold_release_id IS NULL AND a.released_flag = 'N'
AND    h.org_id = 824 AND h.open_flag = 'Y'
GROUP BY h.order_number, h.sold_to_org_id
HAVING COUNT(*) > 1
ORDER BY h.order_number;

PROMPT ===== FIN =====
SPOOL OFF
