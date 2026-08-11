SELECT mti.transaction_interface_id,
       msi.segment1 item_code,
       mti.transaction_date,
       mti.transaction_quantity,
       mti.transaction_uom,
       mti.error_code,
       mti.error_explanation
FROM mtl_transactions_interface mti
JOIN mtl_system_items_b msi ON msi.inventory_item_id = mti.inventory_item_id
                             AND msi.organization_id = mti.organization_id
WHERE mti.organization_id = (SELECT organization_id FROM org_organization_definitions WHERE organization_code='BTA')
  AND mti.error_code IS NOT NULL
ORDER BY mti.transaction_date;



select *
from mtl_transactions_interface
where transaction_headeR_id in (
171623831
)


UPDATE mtl_transactions_interface
SET transaction_date   = SYSDATE,
    error_code         = NULL,
    error_explanation  = NULL,
    last_updated_by    = 6545,
    last_update_date   = SYSDATE
WHERE transaction_headeR_id = 171623831;


SELECT mti.transaction_interface_id,
       msi.segment1              item_code,
       mti.transaction_quantity  primaria,
       mti.transaction_uom       uom_primaria,
       mti.primary_quantity,
       mti.secondary_transaction_quantity secundaria,
       mti.secondary_uom_code    uom_secundaria,
       mti.error_code,
       mti.error_explanation
FROM mtl_transactions_interface mti
JOIN mtl_system_items_b msi ON msi.inventory_item_id = mti.inventory_item_id
                             AND msi.organization_id = mti.organization_id
WHERE transaction_headeR_id = 171625871;


SELECT segment1 item_code,
       primary_uom_code,
       dual_uom_control,        -- 'F' = Fixed, otro = Default/Variable
       secondary_uom_code,
       tracking_quantity_ind,   -- 'PRI' o 'SEC' -> cuál manda
       dual_uom_deviation_high,
       dual_uom_deviation_low
FROM mtl_system_items_b
WHERE organization_id = (SELECT organization_id FROM org_organization_definitions WHERE organization_code='BTA')
  AND segment1 IN ('PA0601','PH0134');
  
  
  SELECT inventory_item_id, uom_code, conversion_rate
FROM mtl_uom_conversions
WHERE inventory_item_id IN (SELECT inventory_item_id FROM mtl_system_items_b
                             WHERE organization_id = (SELECT organization_id FROM org_organization_definitions WHERE organization_code='BTA')
                             AND segment1 IN ('PA0601','PH0134'))
ORDER BY inventory_item_id, uom_code;


SELECT mti.transaction_interface_id, mti.source_header_id, mti.source_line_id,
       oola.line_id, oola.ordered_quantity, oola.shipped_quantity,
       wda.delivery_detail_id, wda.gross_weight, wda.net_weight
FROM mtl_transactions_interface mti
LEFT JOIN oe_order_lines_all oola ON oola.line_id = mti.source_line_id
LEFT JOIN wsh_delivery_details wda ON wda.source_line_id = mti.source_line_id
WHERE mti.transaction_interface_id IN (171621130, 171621126, 171621116);


-- Setup Dual UOM del ítem
SELECT msi.organization_id, ood.organization_code, msi.segment1 item_code,
       msi.primary_uom_code, msi.dual_uom_control, msi.secondary_uom_code,
       msi.tracking_quantity_ind, msi.dual_uom_deviation_high, msi.dual_uom_deviation_low
FROM mtl_transactions_interface mti
JOIN mtl_system_items_b msi ON msi.inventory_item_id = mti.inventory_item_id
                             AND msi.organization_id = mti.organization_id
JOIN org_organization_definitions ood ON ood.organization_id = msi.organization_id
WHERE mti.transaction_interface_id IN (171621130, 171621126, 171621116);


-- Tasa de conversión fija Un<->Kg
SELECT muc.inventory_item_id, muc.uom_code, muc.conversion_rate, muc.disable_date
FROM mtl_uom_conversions muc
WHERE muc.inventory_item_id IN (
  SELECT DISTINCT mti.inventory_item_id
  FROM mtl_transactions_interface mti
  WHERE mti.transaction_interface_id IN (171621130, 171621126, 171621116)
)
ORDER BY muc.inventory_item_id, muc.uom_code;


-- 1) Organization_id real de cada fila (para no asumir de nuevo)
SELECT transaction_interface_id, organization_id, inventory_item_id
FROM mtl_transactions_interface
WHERE transaction_interface_id IN (171621130, 171621126, 171621116);

-- 2) Setup Dual UOM del ítem, SIN restringir por organization_id
SELECT organization_id, segment1 item_code, primary_uom_code,
       dual_uom_control, secondary_uom_code, tracking_quantity_ind,
       dual_uom_deviation_high, dual_uom_deviation_low
FROM mtl_system_items_b
WHERE inventory_item_id IN (4067836, 4109054);

-- 3) Detalle a nivel LOTE de estas 3 transacciones
SELECT mtli.transaction_interface_id, mtli.lot_number,
       mtli.transaction_quantity, mtli.primary_quantity,
       mtli.secondary_transaction_quantity
FROM mtl_transaction_lots_interface mtli
WHERE mtli.transaction_interface_id IN (171621130, 171621126, 171621116);

-- 4) Tasa fija de conversión POR LOTE (si aplica)
SELECT lot_number, inventory_item_id, secondary_uom_code, conversion_rate
FROM mtl_lot_uom_conversions
WHERE lot_number IN (
  SELECT DISTINCT lot_number FROM mtl_transaction_lots_interface
  WHERE transaction_interface_id IN (171621130, 171621126, 171621116)
);


SELECT lot_number, subinventory_code, locator_id,
       transaction_quantity      primaria_on_hand,
       secondary_transaction_quantity kg_on_hand
FROM mtl_onhand_quantities_detail
WHERE organization_id = 1748
  AND inventory_item_id = 4109054   -- PA0601
  AND lot_number = 'H1';
  
  
  SELECT lot_number, c_attribute1, c_attribute2, c_attribute3,
       attribute1, attribute2, attribute3, attribute_category
FROM mtl_lot_numbers
WHERE inventory_item_id = 4109054
  AND organization_id = 1748
  AND lot_number = 'H1';
  
  
  SELECT mtli.transaction_interface_id, mtli.lot_number,
       mtli.transaction_quantity, mtli.secondary_transaction_quantity
FROM mtl_transaction_lots_interface mtli
WHERE mtli.transaction_interface_id = 171621126;


-- A) Transacción de origen del lote H1 (para confirmar 9,6 con el dato "fundacional", no por mayoría)
SELECT transaction_id, transaction_date, transaction_type_id,
       transaction_quantity, secondary_transaction_quantity,
       transaction_quantity/NULLIF(secondary_transaction_quantity,0) inv_ratio
FROM mtl_material_transactions
WHERE organization_id = 1748
  AND inventory_item_id = 4109054
  AND transaction_source_id IS NOT NULL
  AND EXISTS (SELECT 1 FROM mtl_transaction_lot_numbers mtln
              WHERE mtln.transaction_id = mtl_material_transactions.transaction_id
              AND mtln.lot_number = 'H1')
ORDER BY transaction_date ASC
FETCH FIRST 5 ROWS ONLY;

-- B) On-hand de PH0134 (4067836) en org 1748, para sacar SU tasa propia
SELECT subinventory_code,
       transaction_quantity primaria_on_hand,
       secondary_transaction_quantity kg_on_hand,
       secondary_transaction_quantity/NULLIF(transaction_quantity,0) ratio
FROM mtl_onhand_quantities_detail
WHERE organization_id = 1748
  AND inventory_item_id = 4067836;
  
  
UPDATE mtl_transactions_interface
SET secondary_transaction_quantity = -288,
    error_code        = NULL,
    error_explanation = NULL,
    last_updated_by   = 6545,
    last_update_date  = SYSDATE
WHERE transaction_interface_id = 171621116;

UPDATE mtl_transactions_interface
SET secondary_transaction_quantity = -144,
    error_code        = NULL,
    error_explanation = NULL,
    last_updated_by   = 6545,
    last_update_date  = SYSDATE
WHERE transaction_interface_id = 171621130;

UPDATE mtl_transactions_interface
SET secondary_transaction_quantity = -7.8,
    error_code        = NULL,
    error_explanation = NULL,
    last_updated_by   = 6545,
    last_update_date  = SYSDATE
WHERE transaction_interface_id = 171621126;



SELECT transaction_interface_id, transaction_quantity, secondary_transaction_quantity,
       error_code, error_explanation
FROM mtl_transactions_interface
WHERE transaction_interface_id IN (171621116, 171621130, 171621126);