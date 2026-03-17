BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 1717);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;



SELECT    line_number,
                  contrato,
                  unidad_de_medida,
                  codigo_item, 
                  descripcion,
                  descripcion_Larga,
                  lote,
,
                  customer_trx_id                 as   trx_id_lin,
                  tipo_linea,
                  cantidad                            as   cantidad,
                  subtotal                             as   subtotal
                  --SUM(NVL(Cantidad,0))    as   cantidad,
                  --SUM(NVL(Subtotal,0))     as   subtotal
FROM       BOLINF.XX_AR_LIN_MGR_EX lin
WHERE    lin.customer_trx_id   =  :trx_id
ORDER BY
                  line_number,
	  codigo_item, 
                  lote



/*

(





-----------------------------------------------------------------------------------------------------------------------------------------------------
UNION ALL
-----------------------------------------------------------------------------------------------------------------------------------------------------
-- MEMO LINES
SELECT
                NVL(lines.sales_order,' ')      				                contrato,
                NVL(lines.uom_code,' ')                                                                           unidad_de_medida,
                NVL(items.segment1,NVL(item_man.segment1,' '))	                                Codigo_item, 
                NVL(lines.description,' ')         		                                                Descripcion,
                NVL(lines.attribute12,' ')                                                                           Descripcion_Larga,
                NVL(d.lot_number,' ')                                                                               Lote,
                NVL(lines.unit_selling_price,0)                                                                 Precio_unitario,
                trx.customer_trx_id                                                                                   trx_id_lin,
                lines.global_attribute3                                                                              tipo_linea,
                DECODE(types.type
                                , 'CM'
                                , ABS(lines.quantity_credited) 
                                , lines.quantity_invoiced)                      	                                                                             Cantidad,
                ROUND( (NVL( DECODE(types.type
                                                       ,'DM',lines.quantity_invoiced * lines.unit_selling_price
                                                       ,'CM',  lines.quantity_credited * lines.unit_selling_price)
                                                       , extended_amount) ) ,2)    			                                 Subtotal
FROM
	ra_customer_trx						trx,
	ra_cust_trx_types						types,
	ra_customer_trx_lines					lines,
	mtl_system_items						items,
	oe_order_lines						ol,
	wsh_deliverables_v					                d,
                mtl_system_items_b                                                                                 item_man
WHERE
	lines.customer_trx_id				= trx.customer_trx_id
AND	types.cust_trx_type_id				= trx.cust_trx_type_id
AND        ol.line_id(+)					= NVL(lines.interface_line_attribute6,0)
AND        d.source_line_id(+) 				                = ol.line_id
AND        d.source_header_id(+) 				= ol.header_id
AND	lines.line_type				    	= 'LINE'
AND        trx.customer_trx_id					= :trx_id
AND        lines.inventory_item_id				= items.inventory_item_id(+) 
AND        lines.interface_line_attribute10                                                 = items.organization_id (+)
AND        NVL(lines.memo_line_id,(-1))                                                    <> (-1)
AND        lines.warehouse_id(+)                                                               = item_man.organization_id
AND        lines.inventory_item_id(+)                                                          = item_man.inventory_item_id
-----------------------------------------------------------------------------------------------------------------------------------------------------
UNION ALL
-----------------------------------------------------------------------------------------------------------------------------------------------------
-- LINEAS DE DESCRIPCION (Adriana Ricardi)
SELECT
                NVL(lines.sales_order,' ')      				                contrato,
                NVL(lines.uom_code,' ')                                                                           unidad_de_medida,
                ' '	                                Codigo_item, 
                NVL(lines.description,' ')         		                                                Descripcion,
                NVL(lines.attribute12,' ')                                                                           Descripcion_Larga,
                ' '                                                                               Lote,
                NVL(lines.unit_selling_price,1)                                                                 Precio_unitario,
                trx.customer_trx_id                                                                                   trx_id_lin,
                lines.global_attribute3                                                                              tipo_linea,
                DECODE(types.type
                                , 'CM'
                                , nvl(ABS(lines.quantity_credited),1)
                                , nvl(lines.quantity_invoiced,1))                      	                                                                             Cantidad,
                ROUND( (NVL( DECODE(types.type
                                                         ,'DM',decode(nvl(lines.unit_selling_price,0),0,extended_amount,(nvl(lines.quantity_invoiced,1) * nvl(lines.unit_selling_price,1)))
                                                         ,'CM',decode(nvl(lines.unit_selling_price,0),0,extended_amount,(nvl(lines.quantity_credited,1) * nvl(lines.unit_selling_price,1))))
                                                         , extended_amount) ) ,2)    			                                 Subtotal
FROM
	ra_customer_trx						trx,
	ra_cust_trx_types						types,
	ra_customer_trx_lines					lines
WHERE
	lines.customer_trx_id				= trx.customer_trx_id
AND	types.cust_trx_type_id				= trx.cust_trx_type_id
AND	lines.line_type				    	= 'LINE'
AND        trx.customer_trx_id					= :trx_id
AND        NVL(lines.memo_line_id,(-1))                                                    = (-1)
AND        NVL(lines.inventory_item_id,-1)                                                =(-1) 
AND        NVL(lines.inventory_item_id,-1)                                                =(-1)
)
GROUP BY
	                contrato,
                                unidad_de_medida,
	                Codigo_item, 
         		Descripcion,
                                Descripcion_Larga,
                                Lote,
                                Precio_unitario,
                                trx_id_lin,
                                tipo_linea
ORDER BY 1

*/



select *
from hr_operating_units



select *
from XX_AR_LIN_MGR_EX


xx_ar_fact_tabla_aux_pk.gen_lin_mgr_ex


SELECT
    lines.customer_trx_id                                    customer_trx_id,
    lines.customer_trx_line_id                               customer_trx_line_id,
    ol.line_number                                           line_number,              -- Fit0 2025
    '1'                                                      tipo_linea_archivo,
    NVL(lines.sales_order,' ')      			          	       contrato,
    NVL(lines.uom_code,' ')                                  unidad_de_medida,
    NVL(items.segment1,NVL(item_man.segment1,' '))           codigo_item,
    NVL(items_l.description, Nvl(item_man.description,' '))  descripcion,     -- Fit0
    NVL(lines.attribute12,' ')                               descripcion_larga,
    NVL(d.lot_number,' ')                                    lote,
    lines.global_attribute3                                  tipo_linea,
    NVL(lines.unit_selling_price,0)                          precio_unitario,
    NVL(lines.quantity_invoiced,0)                           cantidad_linea,
    SUM(NVL(d.shipped_quantity,NVL(d.picked_quantity,0)))    cantidad_shipped,
    0                                                        subtotal
    FROM
	    ra_customer_trx    	      rct,
	    ra_customer_trx_lines	    lines,
	    ra_cust_trx_types         types,
	    mtl_system_items					items,
	    mtl_system_items_tl			items_l,   --  leo 29-05-2009 lenguage en las desdripciones de los items
	    oe_order_lines						ol,
	    wsh_deliverables_v		    d,
      xx_ex_conceptos           con,
      mtl_system_items_fvl /*b*/        item_man,   -- Fit0 12/04/2021
      -----------------------------------------------
      hz_cust_site_uses         sitebill,     --,ra_site_uses                   sitebill  R12
      hz_cust_acct_sites        hcas,
      hz_cust_accounts          hca
      --ar_addresses_v          domic
      -----------------------------------------------
  WHERE
--        rct.trx_number                      BETWEEN NVL(P_INVOICE_NUM_FROM, rct.trx_number) AND NVL(P_INVOICE_NUM_TO, rct.trx_number)
--    AND rct.trx_date                        BETWEEN NVL(P_DATE_FROM, rct.trx_date)          AND NVL(P_DATE_TO, rct.trx_date)
        rct.trx_number                      >=NVL(:P_INVOICE_NUM_FROM, rct.trx_number)
    AND rct.trx_number                      <=NVL(:P_INVOICE_NUM_TO  , rct.trx_number)
    AND rct.trx_date                        >=NVL(:P_DATE_FROM, rct.trx_date)
    AND rct.trx_date                        <=NVL(:P_DATE_TO,   rct.trx_date)
    AND rct.customer_trx_id                 = lines.customer_trx_id
    AND types.type                          = :P_IMPRESION_ND_NC
    AND rct.cust_trx_type_id                = TYPES.cust_trx_type_id
    AND types.TYPE                          = 'INV'
    AND	lines.line_type				    	        = 'LINE'
    AND ol.line_id(+)					              = NVL(lines.interface_line_attribute6,0)
    AND d.source_line_id(+) 		            = ol.line_id
    AND d.source_header_id(+) 				      = ol.header_id
    AND lines.inventory_item_id				      = items.inventory_item_id(+)
    AND lines.interface_line_attribute10    = items.organization_id (+)
    --------------  leo 29-05-2009 lenguage en las desdripciones de los items
    AND rct.bill_to_site_use_id           = sitebill.site_use_id
    AND sitebill.cust_acct_site_id        = hcas.cust_acct_site_id
    AND hcas.cust_account_id              = hca.cust_account_id
    --AND rct.bill_to_address_id          = domic.address_id
    --AND items_l.language                = nvl(domic.attribute12,'ESA')
    AND Nvl(items_l.LANGUAGE, 'ESA')      = Nvl(hcas.attribute12,'ESA')      -- Fit0 12/04/2021 Nvl porque interface_line_attribute10 is null
    AND lines.inventory_item_id           = items_l.inventory_item_id(+)
    AND lines.warehouse_id  = items_l.organization_id (+)
    --------------
    AND con.org_id                          = lines.org_id
    AND UPPER(nvl(con.concepto,' '))        like('FOB%')
    AND lines.warehouse_id                = item_man.organization_id(+)
    AND lines.inventory_item_id           = item_man.inventory_item_id(+)
    ------------- que el origen sea por envios y que el comprobante sea una factura
    AND rct.created_from                    IN ('XX_EX_POSTFACTURACION', 'XX_EX_PREFACTURACION', 'RAXTRX') -- Fit0 Ver que hago con esto ARXTWMAI
    AND types.type                          =  'INV'
  GROUP BY
    lines.customer_trx_id,
    lines.customer_trx_line_id,
    ol.line_number,
    NVL(lines.sales_order,' '),
    NVL(lines.uom_code,' '),
    NVL(items.segment1,NVL(item_man.segment1,' ')),
    NVL(items_l.description, Nvl(item_man.description,' ')),
    NVL(lines.attribute12,' '),
    NVL(d.lot_number,' '),
    lines.global_attribute3,
    NVL(lines.unit_selling_price,0),
    NVL(lines.quantity_invoiced,0)
    
    
---------------------------------
UNION ALL
-- OTROS COMPROBANTES Y FACTURAS HECHAS CON MEMO LINES
---------------------------------
  SELECT
    lines.customer_trx_id                                     customer_trx_id,
    lines.customer_trx_line_id                                customer_trx_line_id,
    ol.line_number                                            line_number,              -- Fit0 2025
    '2'                                                       tipo_linea_archivo,
    NVL(lines.sales_order,' ')     		          	            contrato,
    NVL(lines.uom_code,' ')                                   unidad_de_medida,
 	  NVL(items.segment1,NVL(item_man.segment1,' '))            codigo_item,
    NVL(lines.description,' ')      		                      descripcion,
    NVL(lines.attribute12,' ')                                descripcion_larga,
    NVL(d.lot_number,' ')                                     lote,
    lines.global_attribute3                                   tipo_linea,
    NVL(lines.unit_selling_price,0)                           precio_unitario,
    NVL(DECODE(types.type
					 ,'CM', ABS(lines.quantity_credited)
					 ,lines.quantity_invoiced),0)                       cantidad_linea,
    0                                                         cantidad_shipped,
    ROUND((NVL(DECODE(types.type
           ,'DM',lines.quantity_invoiced * lines.unit_selling_price
           ,'CM',lines.quantity_credited * lines.unit_selling_price)
           , extended_amount)),2)    			                    subtotal
  FROM
  	ra_customer_trx				  trx,
	  ra_cust_trx_types			  types,
  	ra_customer_trx_lines		lines,
	  mtl_system_items			  items,
  	oe_order_lines				  ol,
	  wsh_deliverables_v		  d,
    mtl_system_items_b      item_man
  WHERE
--        trx.trx_number                      BETWEEN NVL(P_INVOICE_NUM_FROM, trx.trx_number) AND NVL(P_INVOICE_NUM_TO, trx.trx_number)
--    AND trx.trx_date                        BETWEEN NVL(P_DATE_FROM, trx.trx_date)          AND NVL(P_DATE_TO,        trx.trx_date)
        trx.trx_number                      >=NVL(:P_INVOICE_NUM_FROM, trx.trx_number)
    AND trx.trx_number                      <=NVL(:P_INVOICE_NUM_TO  , trx.trx_number)
    AND trx.trx_date                        >=NVL(:P_DATE_FROM, trx.trx_date)
    AND trx.trx_date                        <=NVL(:P_DATE_TO,   trx.trx_date)
    AND trx.customer_trx_id                 = lines.customer_trx_id
    AND types.type                          = :P_IMPRESION_ND_NC
    AND	types.cust_trx_type_id				      = trx.cust_trx_type_id
    AND ol.line_id(+)					              = NVL(lines.interface_line_attribute6,0)
    AND d.source_line_id(+) 				        = ol.line_id
    AND d.source_header_id(+) 				      = ol.header_id
    AND	lines.line_type				    	        = 'LINE'
    AND lines.inventory_item_id				      = items.inventory_item_id(+)
    AND lines.interface_line_attribute10    = items.organization_id (+)
    AND NVL(lines.memo_line_id,(-1))        <> (-1)
    AND lines.warehouse_id(+)               = item_man.organization_id
    AND lines.inventory_item_id(+)          = item_man.inventory_item_id
---------------------------------
UNION ALL
-- 04/10/2017 SOTTANO
-- OTROS COMPROBANTES Y FACTURAS HECHAS CON MEMO LINES sin relacion con ITEM_MAN
---------------------------------
  SELECT
    lines.customer_trx_id                                     customer_trx_id,
    lines.customer_trx_line_id                                customer_trx_line_id,
    ol.line_number                                            line_number,              -- Fit0 2025
    '2'                                                       tipo_linea_archivo,
    NVL(lines.sales_order,' ')     		          	            contrato,
    NVL(lines.uom_code,' ')                                   unidad_de_medida,
 	  NULL                                                      codigo_item,--NVL(items.segment1,NVL(item_man.segment1,' '))            codigo_item,
    NVL(lines.description,' ')      		                      descripcion,
    NVL(lines.attribute12,' ')                                descripcion_larga,
    NVL(d.lot_number,' ')                                     lote,
    lines.global_attribute3                                   tipo_linea,
    NVL(lines.unit_selling_price,0)                           precio_unitario,
    NVL(DECODE(types.type
					 ,'CM', ABS(lines.quantity_credited)
					 ,lines.quantity_invoiced),0)                       cantidad_linea,
    0                                                         cantidad_shipped,
    ROUND((NVL(DECODE(types.type
           ,'DM',lines.quantity_invoiced * lines.unit_selling_price
           ,'CM',lines.quantity_credited * lines.unit_selling_price)
           , extended_amount)),2)    			                    subtotal
  FROM
  	ra_customer_trx				  trx,
	  ra_cust_trx_types			  types,
  	ra_customer_trx_lines		lines,
	  mtl_system_items			  items,
  	oe_order_lines				  ol,
	  wsh_deliverables_v		  d
--    mtl_system_items_b      item_man
  WHERE
--        trx.trx_number                      BETWEEN NVL(P_INVOICE_NUM_FROM, trx.trx_number) AND NVL(P_INVOICE_NUM_TO, trx.trx_number)
--    AND trx.trx_date                        BETWEEN NVL(P_DATE_FROM, trx.trx_date)          AND NVL(P_DATE_TO,        trx.trx_date)
        trx.trx_number                      >=NVL(:P_INVOICE_NUM_FROM, trx.trx_number)
    AND trx.trx_number                      <=NVL(:P_INVOICE_NUM_TO  , trx.trx_number)
    AND trx.trx_date                        >=NVL(:P_DATE_FROM, trx.trx_date)
    AND trx.trx_date                        <=NVL(:P_DATE_TO,   trx.trx_date)
    AND trx.customer_trx_id                 = lines.customer_trx_id
    AND types.type                          = :P_IMPRESION_ND_NC
    AND	types.cust_trx_type_id				      = trx.cust_trx_type_id
    AND ol.line_id(+)					              = NVL(lines.interface_line_attribute6,0)
    AND d.source_line_id(+) 				        = ol.line_id
    AND d.source_header_id(+) 				      = ol.header_id
    AND	lines.line_type				    	        = 'LINE'
    AND lines.inventory_item_id				      = items.inventory_item_id(+)
    AND lines.interface_line_attribute10    = items.organization_id (+)
    AND NVL(lines.memo_line_id,(-1))        <> (-1)
    AND (lines.warehouse_id IS NULL OR lines.inventory_item_id IS NULL)
---------------------------------
UNION ALL
-- OTROS COMPROBANTES Y FACTURAS HECHAS CON LINEAS DE DESCRIPCION
---------------------------------
  SELECT
    lines.customer_trx_id                          customer_trx_id,
    lines.customer_trx_line_id                     customer_trx_line_id,
    1                                              line_number,              -- Fit0 2025
    '3'                                            tipo_linea_archivo,
    NVL(lines.sales_order,' ')     		          	 contrato,
    NVL(lines.uom_code,' ')                        unidad_de_medida,
	  ' '                                            codigo_item,
    NVL(lines.description,' ')      		           descripcion,
    NVL(lines.attribute12,' ')                     descripcion_larga,
    ' '                                            lote,
    lines.global_attribute3                        tipo_linea,
    NVL(lines.unit_selling_price,0)                precio_unitario,
    NVL(DECODE(types.type
					 ,'CM', ABS(lines.quantity_credited)
					 ,lines.quantity_invoiced),0)            cantidad_linea,
    0                                              cantidad_shipped,
    ROUND((NVL(DECODE(types.type
           ,'DM',decode(nvl(lines.unit_selling_price,0),0,extended_amount,(nvl(lines.quantity_invoiced,1) * nvl(lines.unit_selling_price,1)))
           ,'CM',decode(nvl(lines.unit_selling_price,0),0,extended_amount,(nvl(lines.quantity_credited,1) * nvl(lines.unit_selling_price,1))))
           ,extended_amount) ) ,2)    			       subtotal
  FROM
	  ra_customer_trx						trx,
  	ra_cust_trx_types				  types,
	  ra_customer_trx_lines			lines
  WHERE
--        trx.trx_number                  BETWEEN NVL(P_INVOICE_NUM_FROM, trx.trx_number) AND NVL(P_INVOICE_NUM_TO, trx.trx_number)
--    AND trx.trx_date                    BETWEEN NVL(P_DATE_FROM, trx.trx_date)          AND NVL(P_DATE_TO,        trx.trx_date)
        trx.trx_number                  >=NVL(:P_INVOICE_NUM_FROM, trx.trx_number)
    AND trx.trx_number                  <=NVL(:P_INVOICE_NUM_TO  , trx.trx_number)
    AND trx.trx_date                    >=NVL(:P_DATE_FROM, trx.trx_date)
    AND trx.trx_date                    <=NVL(:P_DATE_TO,   trx.trx_date)
    AND trx.customer_trx_id             = lines.customer_trx_id
    AND types.type                      = :P_IMPRESION_ND_NC
    AND	types.cust_trx_type_id				  = trx.cust_trx_type_id
    AND	lines.line_type				    	    = 'LINE'
    AND NVL(lines.memo_line_id,(-1))    = (-1)
    AND NVL(lines.inventory_item_id,-1) = (-1)
    AND NVL(lines.inventory_item_id,-1) = (-1)
---------------------------------
UNION ALL
-- NOTAS DE CREDITO
---------------------------------
  SELECT
    lines.customer_trx_id                                     customer_trx_id,
    lines.customer_trx_line_id                                customer_trx_line_id,
    1                                                         line_number,              -- Fit0 2025
    '4'                                                       tipo_linea_archivo,
    NVL(lines.sales_order,' ')     		          	            contrato,
    NVL(lines.uom_code,' ')                                   unidad_de_medida,
	  NVL(items.segment1,NVL(item_man.segment1,' '))            codigo_item,
    NVL(lines.description,' ')      		                      descripcion,
    NVL(lines.attribute12,' ')                                descripcion_larga,
    ' '                                                       lote,
    lines.global_attribute3                                   tipo_linea,
    NVL(lines.unit_selling_price,0)                           precio_unitario,
    NVL(DECODE(types.type
					 ,'CM', ABS(lines.quantity_credited)
					 ,lines.quantity_invoiced),0)                       cantidad_linea,
    0                                                         cantidad_shipped,
    ROUND(NVL(DECODE(types.type
           ,'DM',lines.quantity_invoiced * lines.unit_selling_price
           ,'CM',lines.quantity_credited * lines.unit_selling_price),lines.EXTENDED_AMOUNT),2)    	subtotal              -- Fit0 02/07/2021
  FROM
  	ra_customer_trx				  trx,
	  ra_cust_trx_types			  types,
  	ra_customer_trx_lines		lines,
	  mtl_system_items			  items,
    mtl_system_items_b      item_man
  WHERE
        trx.trx_number                      >=NVL(:P_INVOICE_NUM_FROM, trx.trx_number)
    AND trx.trx_number                      <=NVL(:P_INVOICE_NUM_TO  , trx.trx_number)
    AND trx.trx_date                        >=NVL(:P_DATE_FROM, trx.trx_date)
    AND trx.trx_date                        <=NVL(:P_DATE_TO,   trx.trx_date)
    AND types.type='CM'
    AND trx.customer_trx_id                 = lines.customer_trx_id
    AND types.type                          = :P_IMPRESION_ND_NC
    AND	types.cust_trx_type_id				      = trx.cust_trx_type_id
    AND	lines.line_type				    	        = 'LINE'
    AND lines.inventory_item_id				      = items.inventory_item_id(+)
    AND lines.interface_line_attribute10    = items.organization_id (+)
    AND lines.warehouse_id(+)               = item_man.organization_id
    AND lines.inventory_item_id(+)          = item_man.inventory_item_id;




select *
from mtl_system_items_tl
where inventory_item_id = 5539925
and organization_id = 1733
and language = 'US'


select *
from hz_cust_acct_sites
where cust_account_i




SELECT    line_number,
                  contrato,
                  unidad_de_medida,
                  codigo_item, 
                  descripcion,
                  descripcion_Larga,
                  lote,
                  precio_unitario,
                  customer_trx_id                 as   trx_id_lin,
                  tipo_linea,
                  cantidad                            as   cantidad,
                  subtotal                             as   subtotal
                  --SUM(NVL(Cantidad,0))    as   cantidad,
                  --SUM(NVL(Subtotal,0))     as   subtotal
FROM       BOLINF.XX_AR_LIN_MGR_EX lin
WHERE    lin.customer_trx_id   =  :trx_id
                  &CP_R12
ORDER BY
                  line_number,
	  codigo_item, 
                  lote
                  
                  
                  
  SELECT
    lines.customer_trx_id                                    customer_trx_id,
    lines.customer_trx_line_id                               customer_trx_line_id,
    ol.line_number                                           line_number,              -- Fit0 2025
    '1'                                                      tipo_linea_archivo,
    NVL(lines.sales_order,' ')      			          	       contrato,
    NVL(lines.uom_code,' ')                                  unidad_de_medida,
    NVL(items.segment1,NVL(item_man.segment1,' '))           codigo_item,
    NVL(items_l.description, Nvl(item_man.description,' '))  descripcion,     -- Fit0
    NVL(lines.attribute12,' ')                               descripcion_larga,
    NVL(d.lot_number,' ')                                    lote,
    lines.global_attribute3                                  tipo_linea,
    NVL(lines.unit_selling_price,0)                          precio_unitario,
    NVL(lines.quantity_invoiced,0)                           cantidad_linea,
    SUM(NVL(d.shipped_quantity,NVL(d.picked_quantity,0)))    cantidad_shipped,
    0                                                        subtotal
    FROM
	    ra_customer_trx    	      rct,
	    ra_customer_trx_lines	    lines,
	    ra_cust_trx_types         types,
	    mtl_system_items					items,
	    mtl_system_items_tl			items_l,   --  leo 29-05-2009 lenguage en las desdripciones de los items
	    oe_order_lines						ol,
	    wsh_deliverables_v		    d,
      xx_ex_conceptos           con,
      mtl_system_items_fvl /*b*/        item_man,   -- Fit0 12/04/2021
      -----------------------------------------------
      hz_cust_site_uses         sitebill,     --,ra_site_uses                   sitebill  R12
      hz_cust_acct_sites        hcas,
      hz_cust_accounts          hca
      --ar_addresses_v          domic
      -----------------------------------------------
  WHERE
--        rct.trx_number                      BETWEEN NVL(P_INVOICE_NUM_FROM, rct.trx_number) AND NVL(P_INVOICE_NUM_TO, rct.trx_number)
--    AND rct.trx_date                        BETWEEN NVL(P_DATE_FROM, rct.trx_date)          AND NVL(P_DATE_TO, rct.trx_date)
        rct.trx_number                      >=NVL(:P_INVOICE_NUM_FROM, rct.trx_number)
    AND rct.trx_number                      <=NVL(:P_INVOICE_NUM_TO  , rct.trx_number)
    AND rct.trx_date                        >=NVL(:P_DATE_FROM, rct.trx_date)
    AND rct.trx_date                        <=NVL(:P_DATE_TO,   rct.trx_date)
    AND rct.customer_trx_id                 = lines.customer_trx_id
    AND types.type                          = :P_IMPRESION_ND_NC
    AND rct.cust_trx_type_id                = TYPES.cust_trx_type_id
    AND types.TYPE                          = 'INV'
    AND	lines.line_type				    	        = 'LINE'
    AND ol.line_id(+)					              = NVL(lines.interface_line_attribute6,0)
    AND d.source_line_id(+) 		            = ol.line_id
    AND d.source_header_id(+) 				      = ol.header_id
    AND lines.inventory_item_id				      = items.inventory_item_id(+)
    AND lines.warehouse_id                = items.organization_id (+)
    --------------  leo 29-05-2009 lenguage en las desdripciones de los items
    AND rct.bill_to_site_use_id           = sitebill.site_use_id
    AND sitebill.cust_acct_site_id        = hcas.cust_acct_site_id
    AND hcas.cust_account_id              = hca.cust_account_id
    --AND rct.bill_to_address_id          = domic.address_id
    --AND items_l.language                = nvl(domic.attribute12,'ESA')
    AND Nvl(items_l.LANGUAGE, 'ESA')      = Nvl(hcas.attribute12,'ESA')      -- Fit0 12/04/2021 Nvl porque interface_line_attribute10 is null
    AND lines.inventory_item_id           = items_l.inventory_item_id(+)
    AND lines.warehouse_id                = items_l.organization_id (+)
    --------------
    AND con.org_id                          = lines.org_id
    AND UPPER(nvl(con.concepto,' '))        like('FOB%')
    AND lines.warehouse_id                = item_man.organization_id(+)
    AND lines.inventory_item_id           = item_man.inventory_item_id(+)
    ------------- que el origen sea por envios y que el comprobante sea una factura
    AND rct.created_from                    =  'ARXTWMAI' 
    AND types.type                          =  'INV'
  GROUP BY
    lines.customer_trx_id,
    lines.customer_trx_line_id,
    ol.line_number,
    NVL(lines.sales_order,' '),
    NVL(lines.uom_code,' '),
    NVL(items.segment1,NVL(item_man.segment1,' ')),
    NVL(items_l.description, Nvl(item_man.description,' ')),
    NVL(lines.attribute12,' '),
    NVL(d.lot_number,' '),
    lines.global_attribute3,
    NVL(lines.unit_selling_price,0),
    NVL(lines.quantity_invoiced,0)                  