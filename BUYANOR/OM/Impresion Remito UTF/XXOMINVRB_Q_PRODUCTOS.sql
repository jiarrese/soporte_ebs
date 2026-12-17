SELECT 
	fvl.segment1 Producto, 
	Count(mmt.INVENTORY_ITEM_ID) Pallets,
	/* Sum(Decode ((SELECT Decode(CATEGORY_ID, 19948,1,0)
			FROM  mtl_item_categories  gic, mtl_category_sets  mcs
			WHERE gic.category_set_id   = mcs.category_set_id
			AND mcs.structure_id      = 50308  -- 'XX_INV_COSTOS'
			AND gic.organization_id   = 101
			AND gic.inventory_item_id = mmt.inventory_item_id),1,Abs(mmt.secondary_transaction_quantity),NULL,ABS(mmt.transaction_quantity))) Bultos */
	Sum(Decode( fnd_profile.Value('ORG_ID'),824, Decode(fvl.primary_uom_code, 'UP', Abs(mmt.secondary_transaction_quantity),
                                                                          'Paq', Abs(mmt.secondary_transaction_quantity),
                                                                          'Bot', Abs(mmt.secondary_transaction_quantity), 'UTF', Abs(mmt.secondary_transaction_quantity), Abs(mmt.transaction_quantity)), Abs(mmt.transaction_quantity))) Bultos

FROM 
	mtl_material_transactions mmt, mtl_system_items_fvl fvl 
WHERE 
	mmt.inventory_item_id	= fvl.inventory_item_id
	AND mmt.organization_id	= fvl.organization_id
	AND (( mmt.transfer_transaction_id  IS NOT NULL AND mmt.transaction_quantity < 0 ) OR mmt.transfer_transaction_id  IS NULL)
	AND mmt.waybill_airbill          	= NVL( :P_NRO_REMITO_DESDE, mmt.waybill_airbill)
	AND mmt.organization_id        	= :SP_ORG_ID
GROUP BY fvl.segment1
ORDER BY 1