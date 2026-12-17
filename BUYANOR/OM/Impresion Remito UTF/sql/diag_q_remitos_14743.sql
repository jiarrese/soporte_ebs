-- Simula Q_REMITOS de XXOMINVRB para R-0023-00014743 (org 2060)
-- Correr con F5 en TOAD. Salida: salidas\diag_q_remitos_14743.txt
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
WHENEVER SQLERROR CONTINUE
ALTER SESSION SET NLS_LANGUAGE = 'LATIN AMERICAN SPANISH';
BEGIN
  mo_global.set_policy_context('S', 824);
END;
/
SPOOL "D:\soporte_ebs\BUYANOR\OM\Impresion Remito UTF\salidas\diag_q_remitos_14743.txt"

PROMPT >>> 0. Sesion: idioma y usuario
SELECT USERENV('LANG') lang, mo_global.get_current_org_id org_ctx, USER usuario, SYS_CONTEXT('USERENV','CURRENT_SCHEMA') esquema FROM dual;

PROMPT >>> 0b. WDD directo por delivery_detail_id
SELECT delivery_detail_id, inventory_item_id, organization_id, source_line_id, released_status FROM wsh_delivery_details WHERE delivery_detail_id IN (24852765, 24852762, 24852736);

PROMPT >>> 1. Lineas que devuelve Q_REMITOS por producto
SELECT prod_cod, unidad_primaria_code, COUNT(*) lineas, SUM(cantidad_primaria) cant, MIN(Linea_Transaction_ID) min_trx
FROM (
SELECT 'INV'					                                Modulo
      , mmt.waybill_airbill                                                   			Nro
      , xiri.waybill_airbill						
      , substr(mmt.waybill_airbill, 1, 1)			                                Letra_Remito
      , substr(mmt.waybill_airbill, 3, length(mmt.waybill_airbill))           		Nro_Remito
      , To_Number(substr(mmt.waybill_airbill, 3, 4))           	                    	Prefijo
      , fdsa.doc_sequence_id					                Doc_Sequence_Id
      , fdsa.attribute7                                                       			xx_tipo_documento
      , xiri.organization_id						Organization_Id
      , xiri.organization_id                                                  			o_transfer_organization_id
      , mmt.transaction_date					                Fecha
      , xiri.freight_code						Transportista
      , xiri.attribute1 							DNI_Fletero
      , xiri.attribute2							Patente
      , xiri.attribute3							Chofer
      , xiri.attribute4							Acoplado
      , ood.organization_name					                Org_Name_Destino
      , msi.inventory_item_id					                Linea_Item_id
      -------------------------------------------------------------------------------------------------------------------------------------------------------------
      -- , msi.primary_uom_code					                unidad_primaria_code
      /*, Decode ((SELECT Decode(CATEGORY_ID, 19948,1,0)  
            FROM  mtl_item_categories  gic, mtl_category_sets  mcs
            WHERE gic.category_set_id   = mcs.category_set_id
              AND mcs.structure_id      = 50308  AND gic.organization_id   = 101
              AND gic.inventory_item_id = mmt.inventory_item_id),1,mmt.secondary_uom_code,NULL,msi.primary_uom_code) unidad_primaria_code*/
      /*, Decode(msi.primary_uom_code,'UP', mmt.secondary_uom_code,	msi.primary_uom_code)			                unidad_primaria_code*/
     , Decode( 824,824, Decode(msi.primary_uom_code, 	'UP', mmt.secondary_uom_code,	
								'Paq', mmt.secondary_uom_code, 
								'Bot', mmt.secondary_uom_code, 'UTF', mmt.secondary_uom_code, msi.primary_uom_code), msi.primary_uom_code)	unidad_primaria_code

     , msi.primary_unit_of_measure					unidad_primaria
      ---------------
      --, DECODE( mmt.transfer_transaction_id, NULL , ABS(mmt.transaction_quantity), ABS(mmt.transaction_quantity))	cantidad_primaria
      /*, Decode ((SELECT Decode(CATEGORY_ID, 19948,1,0)
            FROM  mtl_item_categories  gic, mtl_category_sets  mcs
            WHERE gic.category_set_id   = mcs.category_set_id
              AND mcs.structure_id      = 50308  AND gic.organization_id   = 101
              AND gic.inventory_item_id = mmt.inventory_item_id),1,Abs(mmt.secondary_transaction_quantity),NULL,ABS(mmt.transaction_quantity)) cantidad_primaria*/
      /*, Decode(msi.primary_uom_code,'UP', Abs(mmt.secondary_transaction_quantity),ABS(mmt.transaction_quantity) ) cantidad_primaria*/
      , Decode( 824,824, Decode(msi.primary_uom_code, 	'UP', Abs(mmt.secondary_transaction_quantity), 
								'Paq', Abs(mmt.secondary_transaction_quantity), 
								'Bot', Abs(mmt.secondary_transaction_quantity), 'UTF', Abs(mmt.secondary_transaction_quantity), Abs(mmt.transaction_quantity)), Abs(mmt.transaction_quantity)) cantidad_primaria

      , bar.cross_reference                                                   			barras
      , fvl.segment1					                                prod_cod
      , fvl.description						                prod_desc
      --, mmt.ATTRIBUTE7						lote                                                ---- Modificado por Fit0 2016-08-16
      , wdd.lot_number						lote
      , mln.parent_lot_number                                                       		loteParent
      , flv.meaning						                copia_imprimir
      , flv.lookup_code						copia_orden
      , xiri.numero_cai						                Numero_CAI
      , xiri.fecha_vto_cai						Fecha_Vto_CAI
      , mmt.transaction_id						Linea_Transaction_ID
      , ffv.description							Tipo_Doc
      , NVL(to_number(fdsa_dfv.xx_inv_cantidad_copias),1)			Cantidad_Copias
      , ffv.description							Desc_Tipo_Doc
      , ppf.full_name							User_Name
      , 'REIMPRESION'						Action
      , DECODE( mmt.transfer_transaction_id, NULL , NULL ,'NOT NULL')	Transfer_Transaction_Id
      , wdd.cust_po_number                  					OC_Cliente
      , wdd.source_header_number            				Nro_Nota_Venta
      , wdd.ship_to_site_use_id             					site_use_id
      , wdd.customer_id						customer_id
      , ord.shipping_instructions           					Instrucciones
      , ord.header_id							order_header_id
      , ordl.UNIT_SELLING_PRICE * ABS(mmt.transaction_quantity)  		order_price
      , to_date(ord.attribute10, 'YYYY/MM/DD HH24:MI:SS')    		order_fecha_ruteo
     FROM mtl_material_transactions_dfv                 mmt_dfv
              , mtl_material_transactions		mmt
              , wsh_delivery_details        wdd
              , OE_ORDER_HEADERS_V        ord
              , OE_ORDER_LINES_V          ordl
              , mtl_transaction_types		mmt_types
              , mtl_system_items_b			msi
              , MTL_SYSTEM_ITEMS_FVL                   fvl
              , MTL_CROSS_REFERENCES                bar
              , org_organization_definitions		ood
              , fnd_doc_sequence_assignments	fdsa
              , apps.fnd_doc_sequence_assignmen_dfv	fdsa_dfv
              , xx_inv_remitos_impresos                         xiri
              , xx_inv_document_assigns		xda
              , mtl_secondary_inventories		mmi
              , po_vendors			pv
              , fnd_flex_values_vl			ffv
              , fnd_flex_value_sets			ffvs
              , fnd_user				fu
              , per_people_f			ppf
              , fnd_lookup_values_vl		flv
              , mtl_item_locations                                   mil
              , mtl_item_locations_dfv                            mil_dfv
              , mtl_lot_numbers                      		mln
 WHERE mmt_dfv.row_id = mmt.rowid
       AND mmt.organization_id = 2060 --923
       --AND mmt.waybill_airbill in ('R-0055-00000089')
       AND mmt.waybill_airbill = NVL( 'R-0023-00014743', mmt.waybill_airbill)
       --AND TRUNC(mmt.transaction_date) BETWEEN NVL( :P_FECHA_DESDE, TRUNC( mmt.transaction_date) ) AND NVL( :P_FECHA_HASTA, TRUNC( mmt.transaction_date) )
       --AND mmt.transaction_set_id = nvl(:P_TRANSACTION_SET_ID, mmt.transaction_set_id)
       AND (( mmt.transfer_transaction_id  IS NOT NULL AND mmt.transaction_quantity < 0 ) OR mmt.transfer_transaction_id  IS NULL )
       AND mmt.transaction_type_id = mmt_types.transaction_type_id
       AND mmt.inventory_item_id = msi.inventory_item_id
       AND mmt.organization_id = msi.organization_id
       AND msi.inventory_item_id = fvl.inventory_item_id
       AND msi.organization_id = fvl.organization_id
       AND mmt.organization_id = ood.organization_id
       AND fdsa_dfv.row_id = fdsa.rowid
       AND fdsa_dfv.xx_inv_tipo_documento IS NOT NULL
       AND NVL(fdsa.end_date, sysdate) > trunc(sysdate)
       AND fdsa.doc_sequence_id = xiri.doc_sequence_id
       AND mmt.waybill_airbill = xiri.waybill_airbill
       AND mmt.organization_id  = xiri.organization_id             -- Fit0 20170130 - Se agrego (+) porque Traia Lineas Duplicadas
       -- AND mmt.source_line_id = wdd.source_line_id          -- Fit0 20150810 - Se saco (-) Traia lineas duplicadas
       AND mmt.picking_line_id = wdd.DELIVERY_DETAIL_ID
       AND mmt.organization_id                 = mln.organization_id(+)
       AND mmt.inventory_item_id               = mln.inventory_item_id(+)
       AND wdd.lot_number                      = mln.lot_number(+)
       AND ord.header_id = ordl.header_id
       AND mmt.trx_source_line_id = ordl.line_id
       AND wdd.inventory_item_id = bar.inventory_item_id(+)
       AND Nvl(bar.cross_reference_type,'GTIN') = 'GTIN'
       AND mmt_dfv.xx_inv_doc_sequence_id = xda.doc_sequence_id(+)
       AND mmt.transfer_organization_id = mmi.organization_id (+)
       AND mmt.transfer_subinventory = mmi.secondary_inventory_name (+)
       AND to_number(mmi.ATTRIBUTE7) = pv.vendor_id(+)
       AND fdsa_dfv.xx_inv_tipo_documento = ffv.flex_value
       AND ffv.flex_value_set_id = ffvs.flex_value_set_id
       AND ffvs.flex_value_set_name = 'XX_INV_TIPO_DOCUMENTO'
       AND mil_dfv.row_id (+) = mil.ROWID
       AND mil.inventory_location_id (+) = mmt.transfer_locator_id
       AND mmt.created_by = fu.user_id(+)
       AND fu.employee_id = ppf.person_id(+)
       AND flv.lookup_type = 'XX_INV_WAYBILL_AIRBILL_COPIES'
       --AND flv.lookup_code <= 1
       AND flv.lookup_code <= NVL(1,1)
       AND 'MTL_MATERIAL_TRANSACTIONS' IN ('MTL_MATERIAL_TRANSACTIONS', 'WSH_NEW_DELIVERIES')
) GROUP BY prod_cod, unidad_primaria_code
ORDER BY 1;

PROMPT >>> 2. Transacciones del remito y si tienen GTIN / pedido / wdd
SELECT mmt.transaction_id, msi.segment1, mmt.picking_line_id, mmt.trx_source_line_id,
       (SELECT COUNT(*) FROM wsh_delivery_details wdd WHERE wdd.delivery_detail_id = mmt.picking_line_id) wdd,
       (SELECT COUNT(*) FROM oe_order_lines_all l WHERE l.line_id = mmt.trx_source_line_id) oel,
       (SELECT COUNT(*) FROM mtl_cross_references b WHERE b.inventory_item_id = mmt.inventory_item_id) xref_total,
       (SELECT COUNT(*) FROM mtl_cross_references b WHERE b.inventory_item_id = mmt.inventory_item_id AND b.cross_reference_type = 'GTIN') xref_gtin
FROM   mtl_material_transactions mmt, mtl_system_items_b msi
WHERE  msi.inventory_item_id = mmt.inventory_item_id
AND    msi.organization_id   = mmt.organization_id
AND    mmt.organization_id   = 2060
AND    mmt.waybill_airbill   = 'R-0023-00014743'
ORDER  BY 2, 1;

PROMPT ===== FIN =====
SPOOL OFF
