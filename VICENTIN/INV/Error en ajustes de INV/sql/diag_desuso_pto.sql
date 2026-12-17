-- =====================================================================
-- Vicentin - Diagnostico: subinv DESUSO PTO no disponible para ajustes
-- Ejecutar con F5 en TOAD. Salida: salidas\diag_desuso_pto.txt
-- Solo lectura.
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
SPOOL "D:\soporte_ebs\VICENTIN\INV\Error en ajustes de INV\salidas\diag_desuso_pto.txt"

PROMPT >>> 1. Definicion del subinventario DESUSO PTO (todas las orgs)
SELECT ood.organization_code org, ood.organization_name, msi.organization_id,
       msi.secondary_inventory_name subinv, msi.disable_date,
       msi.status_id, mms.status_code estado_material,
       msi.quantity_tracked, msi.asset_inventory, msi.reservable_type,
       msi.locator_type, msi.availability_type, msi.inventory_atp_code
  FROM mtl_secondary_inventories msi
  JOIN org_organization_definitions ood ON ood.organization_id = msi.organization_id
  LEFT JOIN mtl_material_statuses_vl mms ON mms.status_id = msi.status_id
 WHERE msi.secondary_inventory_name = 'DESUSO PTO';

PROMPT >>> 2. Localizador DESUSO PTO.GENERICO
SELECT mil.organization_id, mil.inventory_location_id,
       mil.concatenated_segments localizador, mil.subinventory_code,
       mil.enabled_flag, mil.disable_date, mil.status_id,
       mms.status_code estado_material
  FROM mtl_item_locations_kfv mil
  LEFT JOIN mtl_material_statuses_vl mms ON mms.status_id = mil.status_id
 WHERE mil.subinventory_code = 'DESUSO PTO';

PROMPT >>> 3. Transacciones NO permitidas por los estados de material del subinv / localizador
SELECT mms.status_code, mtt.transaction_type_id, mtt.transaction_type_name, stc.is_allowed
  FROM mtl_status_transaction_control stc
  JOIN mtl_material_statuses_vl mms ON mms.status_id = stc.status_id
  JOIN mtl_transaction_types mtt ON mtt.transaction_type_id = stc.transaction_type_id
 WHERE stc.is_allowed = 2
   AND stc.status_id IN (SELECT status_id FROM mtl_secondary_inventories WHERE secondary_inventory_name = 'DESUSO PTO'
                         UNION
                         SELECT status_id FROM mtl_item_locations WHERE subinventory_code = 'DESUSO PTO')
 ORDER BY mms.status_code, mtt.transaction_type_name;

PROMPT >>> 4. Atributos de los articulos en las orgs donde existe el subinv
SELECT msib.organization_id, msib.inventory_item_id, msib.segment1 articulo,
       msib.inventory_item_status_code estado_item,
       msib.mtl_transactions_enabled_flag transaccionable,
       msib.stock_enabled_flag stockeable,
       msib.restrict_subinventories_code restr_subinv,
       msib.restrict_locators_code restr_loc,
       msib.location_control_code ctrl_loc,
       msib.lot_control_code lote, msib.serial_number_control_code serie,
       msib.revision_qty_control_code revision,
       msib.primary_uom_code uom, msib.tracking_quantity_ind, msib.secondary_uom_code
  FROM mtl_system_items_b msib
 WHERE msib.segment1 IN ('ANTEOJ_11_0004','VARILL_14_0002','TARUGO_11_0008','PROTEC_11_0003',
                         'FUELLE_11_0013','BULON _12_0022','PROTEC_11_0007')
   AND msib.organization_id IN (SELECT organization_id FROM mtl_secondary_inventories WHERE secondary_inventory_name = 'DESUSO PTO')
 ORDER BY msib.organization_id, msib.segment1;

PROMPT >>> 5. Subinventarios asignados a los articulos (aplica si restr_subinv = 1)
SELECT misi.organization_id, msib.segment1 articulo, misi.secondary_inventory subinv
  FROM mtl_item_sub_inventories misi
  JOIN mtl_system_items_b msib ON msib.inventory_item_id = misi.inventory_item_id
                              AND msib.organization_id = misi.organization_id
 WHERE msib.segment1 IN ('ANTEOJ_11_0004','VARILL_14_0002','TARUGO_11_0008','PROTEC_11_0003',
                         'FUELLE_11_0013','BULON _12_0022','PROTEC_11_0007')
   AND misi.organization_id IN (SELECT organization_id FROM mtl_secondary_inventories WHERE secondary_inventory_name = 'DESUSO PTO')
 ORDER BY misi.organization_id, msib.segment1, misi.secondary_inventory;

PROMPT >>> 6. Estados de articulo: transacciones/stock habilitados
SELECT DISTINCT msib.inventory_item_status_code, mis.inventory_item_status_code_tl, mis.disable_date
  FROM mtl_system_items_b msib
  JOIN mtl_item_status mis ON mis.inventory_item_status_code = msib.inventory_item_status_code
 WHERE msib.segment1 IN ('ANTEOJ_11_0004','VARILL_14_0002','TARUGO_11_0008','PROTEC_11_0003',
                         'FUELLE_11_0013','BULON _12_0022','PROTEC_11_0007');

PROMPT >>> 7. Existencias en DESUSO PTO (detalle)
SELECT moqd.organization_id, msib.segment1 articulo, moqd.subinventory_code subinv,
       mil.concatenated_segments localizador, moqd.locator_id, moqd.lot_number, moqd.revision,
       SUM(moqd.primary_transaction_quantity) qty
  FROM mtl_onhand_quantities_detail moqd
  JOIN mtl_system_items_b msib ON msib.inventory_item_id = moqd.inventory_item_id
                              AND msib.organization_id = moqd.organization_id
  LEFT JOIN mtl_item_locations_kfv mil ON mil.inventory_location_id = moqd.locator_id
                                      AND mil.organization_id = moqd.organization_id
 WHERE moqd.subinventory_code = 'DESUSO PTO'
   AND msib.segment1 IN ('ANTEOJ_11_0004','VARILL_14_0002','TARUGO_11_0008','PROTEC_11_0003',
                         'FUELLE_11_0013','BULON _12_0022','PROTEC_11_0007')
 GROUP BY moqd.organization_id, msib.segment1, moqd.subinventory_code, mil.concatenated_segments,
          moqd.locator_id, moqd.lot_number, moqd.revision
 ORDER BY 1, 2;

PROMPT >>> 8. Estado de lote (si son controlados por lote)
SELECT mln.organization_id, msib.segment1 articulo, mln.lot_number, mln.status_id,
       mms.status_code, mln.expiration_date, mln.disable_flag
  FROM mtl_lot_numbers mln
  JOIN mtl_system_items_b msib ON msib.inventory_item_id = mln.inventory_item_id
                              AND msib.organization_id = mln.organization_id
  LEFT JOIN mtl_material_statuses_vl mms ON mms.status_id = mln.status_id
 WHERE (mln.organization_id, mln.inventory_item_id, mln.lot_number) IN
       (SELECT organization_id, inventory_item_id, lot_number
          FROM mtl_onhand_quantities_detail
         WHERE subinventory_code = 'DESUSO PTO' AND lot_number IS NOT NULL);

PROMPT >>> 9. Reservas sobre esas existencias
SELECT mr.organization_id, msib.segment1 articulo, mr.subinventory_code, mr.locator_id,
       mr.reservation_quantity, mr.demand_source_type_id, mr.demand_source_header_id, mr.creation_date
  FROM mtl_reservations mr
  JOIN mtl_system_items_b msib ON msib.inventory_item_id = mr.inventory_item_id
                              AND msib.organization_id = mr.organization_id
 WHERE msib.segment1 IN ('ANTEOJ_11_0004','VARILL_14_0002','TARUGO_11_0008','PROTEC_11_0003',
                         'FUELLE_11_0013','BULON _12_0022','PROTEC_11_0007');

PROMPT >>> 10. Transacciones pendientes / con error (MMTT y MTI)
SELECT 'MMTT' origen, mmtt.organization_id, msib.segment1 articulo, mmtt.subinventory_code,
       mmtt.transaction_quantity, mmtt.process_flag, mmtt.error_code, mmtt.error_explanation, mmtt.creation_date
  FROM mtl_material_transactions_temp mmtt
  JOIN mtl_system_items_b msib ON msib.inventory_item_id = mmtt.inventory_item_id
                              AND msib.organization_id = mmtt.organization_id
 WHERE msib.segment1 IN ('ANTEOJ_11_0004','VARILL_14_0002','TARUGO_11_0008','PROTEC_11_0003',
                         'FUELLE_11_0013','BULON _12_0022','PROTEC_11_0007')
UNION ALL
SELECT 'MTI', mti.organization_id, msib.segment1, mti.subinventory_code,
       mti.transaction_quantity, mti.process_flag, mti.error_code, mti.error_explanation, mti.creation_date
  FROM mtl_transactions_interface mti
  JOIN mtl_system_items_b msib ON msib.inventory_item_id = mti.inventory_item_id
                              AND msib.organization_id = mti.organization_id
 WHERE msib.segment1 IN ('ANTEOJ_11_0004','VARILL_14_0002','TARUGO_11_0008','PROTEC_11_0003',
                         'FUELLE_11_0013','BULON _12_0022','PROTEC_11_0007');

PROMPT >>> 11. Ultimos movimientos en DESUSO PTO
SELECT * FROM (
SELECT mmt.organization_id, msib.segment1 articulo, mmt.transaction_date, mtt.transaction_type_name,
       mmt.subinventory_code, mmt.transfer_subinventory, mmt.primary_quantity, mmt.transaction_id
  FROM mtl_material_transactions mmt
  JOIN mtl_system_items_b msib ON msib.inventory_item_id = mmt.inventory_item_id
                              AND msib.organization_id = mmt.organization_id
  JOIN mtl_transaction_types mtt ON mtt.transaction_type_id = mmt.transaction_type_id
 WHERE (mmt.subinventory_code = 'DESUSO PTO' OR mmt.transfer_subinventory = 'DESUSO PTO')
 ORDER BY mmt.transaction_date DESC)
 WHERE ROWNUM <= 30;

PROMPT ===== FIN =====
SPOOL OFF
