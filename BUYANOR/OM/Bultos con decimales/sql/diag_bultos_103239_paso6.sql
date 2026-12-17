/* =====================================================================
   BUYANOR - Pedido 103239 - PASO 6: de donde lee el remito XXOMINVR
   Solo SELECT. Ejecutar con F5 en TOAD.
   Salida: D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\diag_bultos_103239_paso6.txt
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

SPOOL "D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\diag_bultos_103239_paso6.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/

PROMPT >>> 1. Linea OM 2.1 (cantidades que siguen en 48,9)
SELECT line_id, ordered_quantity, shipped_quantity, fulfilled_quantity, invoiced_quantity,
       ordered_quantity2, shipped_quantity2, fulfilled_quantity2
  FROM oe_order_lines_all WHERE line_id = 47475947;

PROMPT >>> 2. Movimientos de inventario de la entrega (siguen en 48,9)
SELECT mmt.transaction_id, mtt.transaction_type_name, mmt.transaction_quantity, mmt.primary_quantity,
       mmt.secondary_transaction_quantity, mmt.subinventory_code, mmt.transfer_subinventory,
       mmt.trx_source_line_id, mmt.picking_line_id, mmt.shipment_number, mmt.waybill_airbill
  FROM mtl_material_transactions mmt, mtl_transaction_types mtt
 WHERE mtt.transaction_type_id = mmt.transaction_type_id
   AND mmt.organization_id = 1748
   AND mmt.inventory_item_id = 502185
   AND mmt.transaction_id IN (172849163, 172849164, 172849206);

PROMPT >>> 3. Tablas custom XX% con la entrega / detalle / linea / remito
SELECT owner, table_name, column_name
  FROM dba_tab_columns
 WHERE owner IN ('BOLINF','APPS','XBOL')
   AND table_name LIKE 'XX%'
   AND column_name IN ('DELIVERY_ID','DELIVERY_DETAIL_ID','SOURCE_LINE_ID','WAYBILL','WAYBILL_AIRBILL','NRO_REMITO')
 ORDER BY owner, table_name, column_name;

PROMPT >>> 4. Vistas / codigo custom que mencionan remitos
SELECT owner, view_name FROM dba_views
 WHERE owner IN ('BOLINF','APPS','XBOL')
   AND (view_name LIKE 'XX%REMIT%' OR view_name LIKE 'XX%OM%INV%');
SELECT DISTINCT owner, name, type FROM dba_source
 WHERE owner IN ('BOLINF','APPS','XBOL')
   AND name LIKE 'XX%'
   AND (UPPER(text) LIKE '%XXOMINVR%' OR UPPER(text) LIKE '%REMITO%CLIENTE%');

PROMPT ===== FIN =====
SPOOL OFF
