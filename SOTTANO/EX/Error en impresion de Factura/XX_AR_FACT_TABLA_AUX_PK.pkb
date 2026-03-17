CREATE OR REPLACE PACKAGE BODY BOLINF.xx_ar_fact_tabla_aux_pk AS

/*=========================================================================+
| Public Function                                                          |
|    gen_lineas_de_facturas                                                |
| Description                                                              |
|    Genera una tabla temp con la info a imprimir en las lineas de fc EX   |
| Parameters                                                               |
+=========================================================================*/
FUNCTION gen_lin_mgr_ex  (p_impresion_nd_nc  IN VARCHAR2,
                          p_invoice_num_from IN VARCHAR2,
                          p_invoice_num_to   IN VARCHAR2,
                          p_date_from        IN VARCHAR2,
                          p_date_to          IN VARCHAR2) RETURN BOOLEAN
IS CURSOR xx_cursor(p_impresion_nd_nc VARCHAR2, p_invoice_num_from VARCHAR2, p_invoice_num_to VARCHAR2, p_date_from DATE, p_date_to DATE)
IS
---------------------------------
-- FACURAS (Solo facturas) QUE TIENEN ENVIOS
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
        rct.trx_number                      >=NVL(P_INVOICE_NUM_FROM, rct.trx_number)
    AND rct.trx_number                      <=NVL(P_INVOICE_NUM_TO  , rct.trx_number)
    AND rct.trx_date                        >=NVL(P_DATE_FROM, rct.trx_date)
    AND rct.trx_date                        <=NVL(P_DATE_TO,   rct.trx_date)
    AND rct.customer_trx_id                 = lines.customer_trx_id
    AND types.type                          = P_IMPRESION_ND_NC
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
    AND lines.interface_line_attribute10  = items_l.organization_id (+)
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
-- FACTURAS GENERADAS A MANO SIN RELACION CON OM
---------------------------------    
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
        rct.trx_number                      >=NVL(P_INVOICE_NUM_FROM, rct.trx_number)
    AND rct.trx_number                      <=NVL(P_INVOICE_NUM_TO  , rct.trx_number)
    AND rct.trx_date                        >=NVL(P_DATE_FROM, rct.trx_date)
    AND rct.trx_date                        <=NVL(P_DATE_TO,   rct.trx_date)
    AND rct.customer_trx_id                 = lines.customer_trx_id
    AND types.type                          = P_IMPRESION_ND_NC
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
        trx.trx_number                      >=NVL(P_INVOICE_NUM_FROM, trx.trx_number)
    AND trx.trx_number                      <=NVL(P_INVOICE_NUM_TO  , trx.trx_number)
    AND trx.trx_date                        >=NVL(P_DATE_FROM, trx.trx_date)
    AND trx.trx_date                        <=NVL(P_DATE_TO,   trx.trx_date)
    AND trx.customer_trx_id                 = lines.customer_trx_id
    AND types.type                          = P_IMPRESION_ND_NC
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
        trx.trx_number                      >=NVL(P_INVOICE_NUM_FROM, trx.trx_number)
    AND trx.trx_number                      <=NVL(P_INVOICE_NUM_TO  , trx.trx_number)
    AND trx.trx_date                        >=NVL(P_DATE_FROM, trx.trx_date)
    AND trx.trx_date                        <=NVL(P_DATE_TO,   trx.trx_date)
    AND trx.customer_trx_id                 = lines.customer_trx_id
    AND types.type                          = P_IMPRESION_ND_NC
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
        trx.trx_number                  >=NVL(P_INVOICE_NUM_FROM, trx.trx_number)
    AND trx.trx_number                  <=NVL(P_INVOICE_NUM_TO  , trx.trx_number)
    AND trx.trx_date                    >=NVL(P_DATE_FROM, trx.trx_date)
    AND trx.trx_date                    <=NVL(P_DATE_TO,   trx.trx_date)
    AND trx.customer_trx_id             = lines.customer_trx_id
    AND types.type                      = P_IMPRESION_ND_NC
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
        trx.trx_number                      >=NVL(P_INVOICE_NUM_FROM, trx.trx_number)
    AND trx.trx_number                      <=NVL(P_INVOICE_NUM_TO  , trx.trx_number)
    AND trx.trx_date                        >=NVL(P_DATE_FROM, trx.trx_date)
    AND trx.trx_date                        <=NVL(P_DATE_TO,   trx.trx_date)
    AND types.type='CM'
    AND trx.customer_trx_id                 = lines.customer_trx_id
    AND types.type                          = P_IMPRESION_ND_NC
    AND	types.cust_trx_type_id				      = trx.cust_trx_type_id
    AND	lines.line_type				    	        = 'LINE'
    AND lines.inventory_item_id				      = items.inventory_item_id(+)
    AND lines.interface_line_attribute10    = items.organization_id (+)
    AND lines.warehouse_id(+)               = item_man.organization_id
    AND lines.inventory_item_id(+)          = item_man.inventory_item_id;

    l_cantidad              NUMBER;
    l_cantidad_shipped      NUMBER;
    l_subtotal              NUMBER;
    l_tot_cantidad_shipped  NUMBER;
BEGIN
  BEGIN
    FOR x IN xx_cursor(p_impresion_nd_nc, p_invoice_num_from, p_invoice_num_to, p_date_from, p_date_to)
    LOOP
				BEGIN
          IF x.tipo_linea_archivo='1' THEN
              BEGIN
                SELECT  SUM(NVL(d.shipped_quantity,NVL(d.picked_quantity,0)))
                INTO    l_tot_cantidad_shipped
                FROM    ra_customer_trx_lines	lines,
                        oe_order_lines			  ol,
                        wsh_deliverables_v    d
                WHERE   lines.customer_trx_line_id  = x.customer_trx_line_id
	                      AND ol.line_id(+)		        = NVL(lines.interface_line_attribute6,0)
	                      AND d.source_line_id(+) 	  = ol.line_id
                        AND d.source_header_id(+)	  = ol.header_id;
    				  EXCEPTION
     			      WHEN OTHERS THEN
			 	    		  l_tot_cantidad_shipped:=1;
		    		  END;

              IF l_tot_cantidad_shipped=0 THEN l_tot_cantidad_shipped:=1; END IF;

              IF x.cantidad_shipped=0 THEN
                 l_cantidad_shipped:=1;
              ELSE
                 l_cantidad_shipped:=x.cantidad_shipped;
              END IF;

              l_cantidad :=(x.cantidad_linea/l_tot_cantidad_shipped*x.cantidad_shipped);
              l_subtotal := x.precio_unitario*(x.cantidad_linea/l_tot_cantidad_shipped*l_cantidad_shipped);
          ELSE  -- tipo_linea <> -1
              l_cantidad := x.cantidad_linea;
              l_subtotal := x.subtotal;
          END IF;

          INSERT INTO XX_AR_LIN_MGR_EX
						( CUSTOMER_TRX_ID,
              CUSTOMER_TRX_LINE_ID,
              LINE_NUMBER,
              CONTRATO,
              UNIDAD_DE_MEDIDA,
              CODIGO_ITEM,
              DESCRIPCION,
              DESCRIPCION_LARGA,
              LOTE,
              TIPO_LINEA,
              PRECIO_UNITARIO,
              CANTIDAD,
              SUBTOTAL)
					VALUES
						( x.customer_trx_id,
              x.customer_trx_line_id,
              x.line_number,
              x.contrato,
              x.unidad_de_medida,
              x.codigo_item,
              x.descripcion,
              x.descripcion_larga,
              x.lote,
              x.tipo_linea,
              x.precio_unitario,
              l_cantidad,
              l_subtotal);
				EXCEPTION
     			WHEN OTHERS THEN
			 			RETURN(FALSE);
				END;
    END LOOP;
    RETURN(TRUE);
  EXCEPTION
   WHEN others THEN
      RETURN(FALSE);
  END;
END;



/*=========================================================================+
| Public Function                                                          |
|    gen_comentarios_facturas                                              |
| Description                                                              |
|    Genera una tabla temp con los comentarios a imprimir                  |
| Parameters                                                               |
+=========================================================================*/
FUNCTION gen_comentarios (p_impresion_nd_nc  IN VARCHAR2,
                          p_invoice_num_from IN VARCHAR2,
                          p_invoice_num_to   IN VARCHAR2,
                          p_date_from        IN VARCHAR2,
                          p_date_to          IN VARCHAR2) RETURN BOOLEAN
IS CURSOR xx_cursor(p_impresion_nd_nc VARCHAR2, p_invoice_num_from VARCHAR2, p_invoice_num_to VARCHAR2, p_date_from DATE, p_date_to DATE)
IS
  ----------------------------------------------------------------------------------------
  -- COMENTARIOS PARA LAS FACTURAS DE EXPO
  ----------------------------------------------------------------------------------------
	SELECT 	rct.customer_trx_id        AS customer_trx_id
          ,Nvl(rct.comments,'')      AS comments
	        ,length(rct.comments)      AS length_comments
	FROM    ra_customer_trx           rct
  		    ,ra_cust_trx_types         types
	WHERE rct.cust_trx_type_id   = TYPES.cust_trx_type_id
			  AND      rct.trx_number  BETWEEN NVL(P_INVOICE_NUM_FROM, rct.trx_number) AND NVL(P_INVOICE_NUM_TO, rct.trx_number)
			  AND      rct.trx_date    BETWEEN NVL(P_DATE_FROM, rct.trx_date) AND NVL (P_DATE_TO, rct.trx_date)
			  AND      types.type      = P_IMPRESION_ND_NC;

  v_length         NUMBER;
  v_count          NUMBER;
  v_comments       VARCHAR2(32767);
  v_comments_aux   VARCHAR2(32767);
  v_comments_resto VARCHAR2(32767);
BEGIN
   FOR x IN xx_cursor(p_impresion_nd_nc, p_invoice_num_from, p_invoice_num_to, p_date_from, p_date_to)
   LOOP
           v_length       := x.length_comments;
           v_comments_aux := x.comments;
					 if v_length <> -1 then
							v_count := 0;
              v_comments := v_comments_aux;
  						Loop
									v_comments_aux := substr(v_comments,1,(instr(v_comments,'//',1)-1));
									if instr(v_comments,'//',1) <> 0 then
										v_comments_resto := substr(v_comments,instr(v_comments,'//',1)+2);
										v_comments       := v_comments_resto;
										v_length			   := length(v_comments);
									else
										v_length			   := -1;
										v_count          := v_count+1;
										begin
											insert into XX_AR_COMMENTS_INVOICES
											(comment_id
											 ,customer_trx_id
						  				 ,comment_text)
											Values
											(v_count
						  				 ,x.customer_trx_id
											 ,v_comments);
										exception
		           				when others then
								 				v_length := -1;
										end;
									end if;
									v_count := v_count+1;

									begin
										insert into XX_AR_COMMENTS_INVOICES
										(comment_id
										 ,customer_trx_id
					  				 ,comment_text)
										Values
										(v_count
						  			 ,x.customer_trx_id
										 ,v_comments_aux);
									exception
		           			when others then
								 			v_length := -1;
									end;
  						Exit When v_length = -1;
  						End Loop;
					 end if;
   END LOOP;
   RETURN(TRUE);
 EXCEPTION
   WHEN others THEN
      RETURN(FALSE);
END; -- gen_comentarios

END;  -- xx_ar_fact_tabla_aux_pk
/