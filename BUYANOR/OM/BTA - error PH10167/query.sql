SELECT mti.transaction_interface_id, mti.transaction_quantity primaria,
       mti.secondary_transaction_quantity secundaria,
       ROUND(mti.transaction_quantity * (1/0.3334), 5) secundaria_esperada,
       mti.error_explanation
FROM mtl_transactions_interface mti
JOIN mtl_system_items_b msi ON msi.inventory_item_id = mti.inventory_item_id
                             AND msi.organization_id = mti.organization_id
WHERE msi.segment1 = 'PH10167'
  AND mti.error_code IS NOT NULL;
  
  
  
SELECT *--inventory_item_id, uom_class, from_unit_of_measure, to_unit_of_measure, conversion_rate
FROM mtl_uom_class_conversions
WHERE inventory_item_id = (
  SELECT inventory_item_id FROM mtl_system_items_b
  WHERE segment1 = 'PH10167'
    AND organization_id = (SELECT organization_id FROM org_organization_definitions WHERE organization_code='BTA')
);


UPDATE mtl_transactions_interface
SET secondary_transaction_quantity = -269.94601,  -- ajustar si el conversion_rate real da otro valor
    error_code = NULL,
    error_explanation = NULL,
    last_updated_by = 6545,
    last_update_date = SYSDATE
WHERE transaction_interface_id = 171675562;