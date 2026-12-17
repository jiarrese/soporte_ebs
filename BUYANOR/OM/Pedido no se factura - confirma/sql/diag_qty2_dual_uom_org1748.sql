-- =====================================================================
-- Deteccion Kg (cantidad secundaria) mal cargada en detalles de envio WSH
-- Buyanor org 824 / inv org 1748 - items Dual UOM fijo (desvio 0)
-- Sintoma: linea queda en "Pedido Pendiente"/backorder y Pick Release no la toma aunque haya stock.
-- Bloque 1: caso puntual pedido 101586 (Sweaters, PH0106)
-- Bloque 2: barrido de TODOS los detalles abiertos (R/B) de la org 1748 con Kg != conversion del item
-- Solo lectura. Ejecutar con F5 en TOAD.
-- Salida: D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\diag_qty2_dual_uom_org1748.txt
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
SET SERVEROUTPUT ON
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\OM\Pedido no se factura - confirma\salidas\diag_qty2_dual_uom_org1748.txt"

PROMPT >>> 0. Inicializacion de sesion (6545 / 56339 / 7004) - necesaria por VPD XX_OM_SECURITY en WSH
BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR
    dbms_output.put_line('Init OK');
END;
/

PROMPT >>> 1. Pedido 101586 - todos los detalles WSH con Kg actual vs esperado
SELECT h.order_number, l.line_number||'.'||l.shipment_number linea, msi.segment1 item,
       wdd.delivery_detail_id, wdd.released_status,
       wdd.requested_quantity un, wdd.requested_quantity2 kg_actual,
       ROUND(inv_convert.inv_um_convert(wdd.inventory_item_id, 5, wdd.requested_quantity,
             wdd.requested_quantity_uom, wdd.requested_quantity_uom2, NULL, NULL), 5) kg_esperado,
       wdd.src_requested_quantity2, l.ordered_quantity, l.ordered_quantity2,
       wdd.split_from_delivery_detail_id, fu.user_name ult_modif, wdd.last_update_date
  FROM wsh_delivery_details wdd
  JOIN oe_order_lines_all l   ON l.line_id = wdd.source_line_id
  JOIN oe_order_headers_all h ON h.header_id = l.header_id
  JOIN mtl_system_items_b msi ON msi.inventory_item_id = wdd.inventory_item_id
                             AND msi.organization_id  = wdd.organization_id
  LEFT JOIN fnd_user fu       ON fu.user_id = wdd.last_updated_by
 WHERE wdd.source_code = 'OE'
   AND h.order_number = 101586
   AND h.org_id = 824
 ORDER BY l.line_number, l.shipment_number, wdd.delivery_detail_id;

PROMPT >>> 2. Barrido org 1748 - detalles abiertos (R/B) Dual UOM fijo con Kg distinto a la conversion
SELECT h.order_number, l.line_number||'.'||l.shipment_number linea, msi.segment1 item,
       wdd.delivery_detail_id, wdd.released_status,
       wdd.requested_quantity un, wdd.requested_quantity2 kg_actual,
       ROUND(inv_convert.inv_um_convert(wdd.inventory_item_id, 5, wdd.requested_quantity,
             wdd.requested_quantity_uom, wdd.requested_quantity_uom2, NULL, NULL), 5) kg_esperado,
       fu.user_name ult_modif, wdd.last_update_date
  FROM wsh_delivery_details wdd
  JOIN oe_order_lines_all l   ON l.line_id = wdd.source_line_id
  JOIN oe_order_headers_all h ON h.header_id = l.header_id
  JOIN mtl_system_items_b msi ON msi.inventory_item_id = wdd.inventory_item_id
                             AND msi.organization_id  = wdd.organization_id
  LEFT JOIN fnd_user fu       ON fu.user_id = wdd.last_updated_by
 WHERE wdd.source_code = 'OE'
   AND wdd.organization_id = 1748
   AND wdd.released_status IN ('R','B')
   AND msi.tracking_quantity_ind = 'PS'
   AND msi.secondary_default_ind = 'F'
   AND wdd.requested_quantity_uom2 IS NOT NULL
   AND (wdd.requested_quantity2 IS NULL
        OR ABS(wdd.requested_quantity2 -
               inv_convert.inv_um_convert(wdd.inventory_item_id, 5, wdd.requested_quantity,
                     wdd.requested_quantity_uom, wdd.requested_quantity_uom2, NULL, NULL)) > 0.001)
 ORDER BY h.order_number, l.line_number, l.shipment_number;

PROMPT ===== FIN =====
SPOOL OFF
