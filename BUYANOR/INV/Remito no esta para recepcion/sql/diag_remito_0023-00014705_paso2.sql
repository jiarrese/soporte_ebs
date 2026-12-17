-- =====================================================================
-- Paso 2: remito R 0023-00014705 recibido automaticamente en org 1772 (no BTA)
-- Ejecutar con F5 en TOAD (PAAA1I). Solo SELECTs.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 1000
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\INV\Remito no esta para recepcion\salidas\diag_remito_0023-00014705_paso2.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/

PROMPT >>> 01 Org 1772 / 1748 / 2060
SELECT mp.organization_id, mp.organization_code, hou.name, hou.location_id
  FROM mtl_parameters mp, hr_all_organization_units hou
 WHERE hou.organization_id = mp.organization_id
   AND mp.organization_id IN (1772, 1748, 2060);

PROMPT >>> 02 Inter-org desde BWM (2060) a 1772 y 1748
SELECT mip.from_organization_id, mip.to_organization_id, mip.intransit_type,
       mip.fob_point, mip.internal_order_required_flag
  FROM mtl_interorg_parameters mip
 WHERE mip.from_organization_id = 2060
   AND mip.to_organization_id IN (1772, 1748);

PROMPT >>> 03 Requisicion 32271 cabecera + lineas (quien la cargo, deliver_to)
SELECT prh.requisition_header_id, prh.segment1, prh.creation_date, fu.user_name creado_por,
       prl.line_num, prl.item_id, prl.quantity, prl.destination_organization_id,
       prl.deliver_to_location_id, hl.location_code, prl.destination_subinventory,
       prl.source_organization_id, prl.source_subinventory
  FROM po_requisition_headers_all prh, po_requisition_lines_all prl,
       fnd_user fu, hr_locations_all hl
 WHERE prl.requisition_header_id = prh.requisition_header_id
   AND fu.user_id = prh.created_by
   AND hl.location_id (+) = prl.deliver_to_location_id
   AND prh.segment1 = '32271'
   AND prh.org_id = 824;

PROMPT >>> 04 Destino real del ingreso (subinventario / locator en 1772)
SELECT mmt.organization_id, mmt.subinventory_code, mmt.locator_id,
       mmt.inventory_item_id, COUNT(*) movs, SUM(mmt.primary_quantity) qty
  FROM mtl_material_transactions mmt
 WHERE mmt.transaction_type_id = 95
   AND mmt.shipment_number = '12033092'
 GROUP BY mmt.organization_id, mmt.subinventory_code, mmt.locator_id, mmt.inventory_item_id;

PROMPT >>> 05 On-hand actual en 1772 de los lotes del remito
SELECT moq.organization_id, moq.subinventory_code, moq.inventory_item_id, msi.segment1,
       SUM(moq.primary_transaction_quantity) onhand, COUNT(DISTINCT moq.lot_number) lotes
  FROM mtl_onhand_quantities_detail moq, mtl_system_items_b msi
 WHERE msi.inventory_item_id = moq.inventory_item_id
   AND msi.organization_id = moq.organization_id
   AND moq.organization_id = 1772
   AND moq.inventory_item_id IN (502185, 2260960, 2260961)
   AND moq.lot_number IN (
        SELECT wdd.lot_number FROM wsh_delivery_details wdd
         WHERE wdd.source_header_id = 11887531 AND wdd.source_code = 'OE')
 GROUP BY moq.organization_id, moq.subinventory_code, moq.inventory_item_id, msi.segment1;

PROMPT >>> 06 Otras requisiciones internas recientes con destino 1772 (para ver si es habitual o error)
SELECT prh.segment1, prh.creation_date, fu.user_name, prl.source_organization_id,
       prl.destination_organization_id, COUNT(*) lineas
  FROM po_requisition_headers_all prh, po_requisition_lines_all prl, fnd_user fu
 WHERE prl.requisition_header_id = prh.requisition_header_id
   AND fu.user_id = prh.created_by
   AND prh.org_id = 824
   AND prl.source_type_code = 'INVENTORY'
   AND prl.destination_organization_id = 1772
   AND prh.creation_date >= ADD_MONTHS(SYSDATE, -6)
 GROUP BY prh.segment1, prh.creation_date, fu.user_name, prl.source_organization_id, prl.destination_organization_id
 ORDER BY prh.creation_date DESC;

PROMPT ===== FIN =====
SPOOL OFF
