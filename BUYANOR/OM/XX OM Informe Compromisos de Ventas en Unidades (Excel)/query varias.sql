BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
--    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;

-- XX OM Informe Compromisos de Ventas en Unidades (Excel)

SELECT i.index_name, c.column_position, c.column_name
FROM   dba_ind_columns c, dba_indexes i
WHERE  i.table_name = 'OE_ORDER_LINES_ALL'
AND    i.owner      = 'ONT'
AND    i.index_name = c.index_name
AND    c.index_owner = i.owner
AND    i.index_name IN ('OE_ORDER_LINES_N3','OE_ORDER_LINES_N1','OE_ORDER_LINES_N8')
ORDER  BY i.index_name, c.column_position;

ALTER SESSION SET statistics_level = ALL;


SELECT  org.organization_code dep_from,
	h.ORDERED_DATE,
	(SELECT Max(hr.CREATION_DATE) FROM oe_order_holds oh, oe_hold_releases hr WHERE oh.header_id = p.header_id AND oh.hold_release_id = hr.hold_release_id) fecha_lib,
	/*(SELECT Max(c.INTERFACE_HEADER_ATTRIBUTE4 || ' - ' ||Trunc(xiri.creation_date))
      		FROM oe_order_lines_v o,ra_customer_trx_lines b,ra_customer_trx c,xx_inv_remitos_impresos_v xiri
		WHERE o.INVENTORY_ITEM_ID = p.inventory_item_id AND o.header_id = p.header_id
		AND o.SPLIT_FROM_LINE_ID IS NOT NULL AND o.FLOW_STATUS_CODE='AWAITING_SHIPPING'
		AND o.split_from_line_id = b.interface_line_attribute6 AND b.customer_trx_id = c.customer_trx_id
		AND c.INTERFACE_HEADER_ATTRIBUTE4 = xiri.waybill_airbill AND c.INTERFACE_HEADER_ATTRIBUTE10 = xiri.ORGANIZATION_ID) Remito,*/
	h.SHIP_TO_LOCATION, 
	h.INVOICE_TO_LOCATION, 
	h.SOLD_TO,  h.terms, 
	h.ORDER_NUMBER,
	h.order_type,
	h.cust_po_number ,
	p.*,
	p.Suma_env - p.Suma_dev 													Suma_enviado,
	p.Suma_pedido - p.Suma_env + p.Suma_dev 											Pendientes,
	(p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',1,0)) 									PrecioPes,
	Decode((p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',0,1)),0,NULL,p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',0,1)) 	PrecioDol,
	(p.Suma_pedido - p.Suma_env)* p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',1,0) 						ImportePes,
	Decode((p.Suma_pedido - p.Suma_env)* p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',0,1),0,NULL,p.Suma_pedido - p.Suma_env)* p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',0,1) ImporteDol,
	Decode(r.header_id,NULL,'No','Si') 												Retenido,
	sal.name 															Vendedor,
	bar.cross_reference														ean13,
	neg.descripcion														CF_CLASIFICACION1
FROM
  (SELECT   l.header_id
	,l.inventory_item_id
        	,l.ordered_item
	,l.UNIT_SELLING_PRICE    Precio
            	,l.item_identifier_type
            	,nvl(l.attribute18,-1) Color
            	--,nvl(Sum(l.ORDERED_QUANTITY),0) Suma_pedido
            	--,Nvl(Sum(decode(l.line_category_code,'ORDER',decode(upper(l.order_quantity_uom),'KG',l.ordered_quantity),null)),0) + Nvl(Sum(decode(l.line_category_code,'ORDER',decode(upper(l.ordered_quantity_uom2),'KG',l.ordered_quantity2),null)),0) Suma_pedido
            	--,Nvl(Sum(decode(l.line_category_code,'ORDER',decode(upper(l.order_quantity_uom),'KG',l.shipped_quantity),null)),0) + Nvl(Sum(decode(l.line_category_code,'ORDER',decode(upper(l.ordered_quantity_uom2),'KG',l.shipped_quantity2),null)),0) Suma_env
            	--,Nvl(Sum(decode(l.line_category_code,'RETURN',decode(upper(l.order_quantity_uom),'KG',l.ordered_quantity),null)),0) + Nvl(Sum(decode(l.line_category_code,'RETURN',decode(upper(l.ordered_quantity_uom2),'KG',l.ordered_quantity2),null)),0) Suma_dev
	,Nvl(Sum(decode(l.line_category_code,'ORDER',l.ordered_quantity)),0) Suma_pedido
	,Nvl(Sum(decode(l.line_category_code,'ORDER',l.shipped_quantity)),0) Suma_env
	,Nvl(Sum(decode(l.line_category_code,'RETURN',l.ordered_quantity)),0) Suma_dev
            	--,nvl(Sum(l.SHIPPED_QUANTITY),0) Suma_enviado
            	,Count(*) NroLineas
            	,SUM(Decode(l.open_flag,'N',1,0)) NroCerradas
    FROM    oe_order_lines_v    l
    WHERE   1=1 --Nvl(l.open_flag,'N')        = 'Y'
      	--AND   Nvl(l.cancelled_flag,'X')   = 'N'      	
	--AND   Nvl(l.booked_flag,'X')      = 'Y'
	AND (l.cancelled_flag = 'N' OR l.cancelled_flag IS NULL)
	AND   l.booked_flag      = 'Y'
	AND   Nvl(l.ordered_quantity,0)   <> 0
	AND   Nvl(l.org_id,0)  = Nvl(:P_ORG_ID,0)
	AND   Nvl(l.schedule_ship_date,SYSDATE) <= Nvl(:P_FECHA_PEDIDO_HASTA,Nvl(l.schedule_ship_date,SYSDATE))
	--AND  (HEADER_ID=159560) OR ORDERED_ITEM = 'TE32230'
	--AND ORDERED_ITEM LIKE ('TE41570')
	GROUP BY l.header_id
		,l.inventory_item_id
        		,l.ordered_item
		,UNIT_SELLING_PRICE
		,l.item_identifier_type
		,nvl(l.attribute18,-1)
	HAVING Sum(ORDERED_QUANTITY) - Nvl(Sum(SHIPPED_QUANTITY),0) > 0 ) p
    ,oe_order_headers_v 		h 
    ,ra_salesreps 			sal							-- le saque el _ALL 22/01/2016
    ,MTL_CROSS_REFERENCES 	bar
    ,ORG_ORGANIZATION_DEFINITIONS org
    ,(SELECT header_id FROM oe_order_holds_v a WHERE a.line_id IS NULL AND a.hold_release_id IS NULL AND a.released_flag='N')  r
    ,(SELECT mic.inventory_item_id, nvl(v.description ,' ') descripcion --,SEGMENT2,CATEGORY_CONCAT_SEGS
	FROM MTL_ITEM_CATEGORIES_V mic, fnd_flex_values_vl v, fnd_flex_value_sets f
	WHERE  1=1 --mic.INVENTORY_ITEM_ID = 4074483 --IN (4074483,4074415,2260960)
	AND mic.organization_id = 101 
	AND mic.CATEGORY_SET_ID = 1100000121   -- 'XX_INV_VENTAS' 
	AND f.FLEX_VALUE_SET_ID = 1010411      -- 'XX_INV_LINEA_NEGOCIO'
	AND mic.segment1 = v.flex_value AND f.flex_value_set_id  = v.flex_value_set_id) neg
WHERE 	h.header_id = p.header_id
	AND h.SALESREP_ID = sal.SALESREP_ID
	AND h.SHIP_FROM_ORG_ID = org.organization_id
	AND p.inventory_item_id = bar.inventory_item_id(+)
	AND Nvl(bar.cross_reference_type,'GTIN') = 'GTIN' 
	AND h.header_id = r.header_id(+)
	AND p.inventory_item_id = neg.inventory_item_id(+)
	AND NroLineas > NroCerradas
	--AND Upper(LPad(ordered_item,30,'0')) >= Upper(LPad(Nvl(:P_ARTICULO_DESDE,LPad(ordered_item,30,'0')),30,'0'))
	--AND Upper(LPad(ordered_item,30,'0')) <= Upper(LPad(Nvl(:P_ARTICULO_HASTA,LPad(ordered_item,30,'0')),30,'0')) 
	AND p.inventory_item_id >= nvl(:P_ARTICULO_DESDE, p.inventory_item_id )
	AND p.inventory_item_id <= nvl(:P_ARTICULO_HASTA, p.inventory_item_id )
	AND h.INVOICE_TO_LOCATION >= nvl(:P_SITE_DESDE, h.INVOICE_TO_LOCATION)
	AND h.INVOICE_TO_LOCATION <= nvl(:P_SITE_HASTA, h.INVOICE_TO_LOCATION)
	AND h.SALESREP_ID >= Nvl(:P_VEND_DESDE, h.SALESREP_ID)
	AND h.SALESREP_ID <= Nvl(:P_VEND_HASTA, h.SALESREP_ID)
	AND Nvl(h.SALESREP_ID,-1) = Nvl(Fnd_Profile.value('ONT_DEFAULT_PERSON_ID'),Nvl(h.SALESREP_ID,-1))
	AND h.order_type_id NOT IN (1464) 										--BUY Transferencias Internas 25/11/2015
ORDER BY h.SOLD_TO,h.order_number


select *
from oe_order_lines_all
where booked_flag is null


SELECT mic.inventory_item_id, nvl(v.description ,' ') descripcion --,SEGMENT2,CATEGORY_CONCAT_SEGS
	FROM MTL_ITEM_CATEGORIES_V mic, fnd_flex_values_vl v, fnd_flex_value_sets f
	WHERE  1=1 --mic.INVENTORY_ITEM_ID = 4074483 --IN (4074483,4074415,2260960)
	AND mic.organization_id = 101 
	AND mic.CATEGORY_SET_ID = 1100000121   -- 'XX_INV_VENTAS' 
	AND f.FLEX_VALUE_SET_ID = 1010411      -- 'XX_INV_LINEA_NEGOCIO'
	AND mic.segment1 = v.flex_value AND f.flex_value_set_id  = v.flex_value_set_id
	
	
	
/* nuevo */ 	

SELECT  org.organization_code dep_from,
	h.ORDERED_DATE,
	(SELECT Max(hr.CREATION_DATE) FROM oe_order_holds oh, oe_hold_releases hr WHERE oh.header_id = p.header_id AND oh.hold_release_id = hr.hold_release_id) fecha_lib,
	/*(SELECT Max(c.INTERFACE_HEADER_ATTRIBUTE4 || ' - ' ||Trunc(xiri.creation_date))
      		FROM oe_order_lines_v o,ra_customer_trx_lines b,ra_customer_trx c,xx_inv_remitos_impresos_v xiri
		WHERE o.INVENTORY_ITEM_ID = p.inventory_item_id AND o.header_id = p.header_id
		AND o.SPLIT_FROM_LINE_ID IS NOT NULL AND o.FLOW_STATUS_CODE='AWAITING_SHIPPING'
		AND o.split_from_line_id = b.interface_line_attribute6 AND b.customer_trx_id = c.customer_trx_id
		AND c.INTERFACE_HEADER_ATTRIBUTE4 = xiri.waybill_airbill AND c.INTERFACE_HEADER_ATTRIBUTE10 = xiri.ORGANIZATION_ID) Remito,*/
	h.SHIP_TO_LOCATION, 
	h.INVOICE_TO_LOCATION, 
	h.SOLD_TO,  h.terms, 
	h.ORDER_NUMBER,
	h.order_type,
	h.cust_po_number ,
	p.*,
	p.Suma_env - p.Suma_dev 													Suma_enviado,
	p.Suma_pedido - p.Suma_env + p.Suma_dev 											Pendientes,
	(p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',1,0)) 									PrecioPes,
	Decode((p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',0,1)),0,NULL,p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',0,1)) 	PrecioDol,
	(p.Suma_pedido - p.Suma_env)* p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',1,0) 						ImportePes,
	Decode((p.Suma_pedido - p.Suma_env)* p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',0,1),0,NULL,p.Suma_pedido - p.Suma_env)* p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',0,1) ImporteDol,
	Decode(r.header_id,NULL,'No','Si') 												Retenido,
	sal.name 															Vendedor,
	bar.cross_reference														ean13,
	neg.descripcion														CF_CLASIFICACION1
FROM
  (SELECT   l.header_id
	,l.inventory_item_id
        	,l.ordered_item
	,l.UNIT_SELLING_PRICE    Precio
            	,l.item_identifier_type
            	,nvl(l.attribute18,-1) Color
	,Nvl(Sum(decode(l.line_category_code,'ORDER',l.ordered_quantity)),0) Suma_pedido
	,Nvl(Sum(decode(l.line_category_code,'ORDER',l.shipped_quantity)),0) Suma_env
	,Nvl(Sum(decode(l.line_category_code,'RETURN',l.ordered_quantity)),0) Suma_dev
            	,Count(*) NroLineas
            	,SUM(Decode(l.open_flag,'N',1,0)) NroCerradas
    FROM    oe_order_lines_v    l
    WHERE   1=1
    AND (l.cancelled_flag = 'N' OR l.cancelled_flag IS NULL)
	AND   l.booked_flag               = 'Y'
	AND   Nvl(l.ordered_quantity,0)   <> 0
	AND (:p_org_id is null or l.org_id = :p_org_id)
	AND   Nvl(l.schedule_ship_date,SYSDATE) <= Nvl(:P_FECHA_PEDIDO_HASTA,Nvl(l.schedule_ship_date,SYSDATE))
	AND ( :P_NEGOCIO IS NULL
	      OR EXISTS (
		SELECT 1
		FROM   mtl_item_categories_v mic
		      ,fnd_flex_values_vl    v
		WHERE  mic.inventory_item_id = l.inventory_item_id
		AND    mic.organization_id   = 101
		AND    mic.category_set_id   = 1100000121
		AND    mic.segment1          = v.flex_value
		AND    v.flex_value_set_id   = 1010411
		AND    v.description         = :P_NEGOCIO ) )
	GROUP BY l.header_id
		,l.inventory_item_id
        		,l.ordered_item
		,UNIT_SELLING_PRICE
		,l.item_identifier_type
		,nvl(l.attribute18,-1)
	HAVING Sum(ORDERED_QUANTITY) - Nvl(Sum(SHIPPED_QUANTITY),0) > 0 ) p
    ,oe_order_headers_v 		h 
    ,ra_salesreps 			sal
    ,MTL_CROSS_REFERENCES 	bar
    ,ORG_ORGANIZATION_DEFINITIONS org
    ,(SELECT header_id FROM oe_order_holds_v a WHERE a.line_id IS NULL AND a.hold_release_id IS NULL AND a.released_flag='N')  r
    ,(SELECT mic.inventory_item_id, nvl(v.description ,' ') descripcion
	FROM MTL_ITEM_CATEGORIES_V mic, fnd_flex_values_vl v, fnd_flex_value_sets f
	WHERE  1=1
	AND mic.organization_id = 101 
	AND mic.CATEGORY_SET_ID = 1100000121
	AND f.FLEX_VALUE_SET_ID = 1010411
	AND mic.segment1 = v.flex_value AND f.flex_value_set_id  = v.flex_value_set_id) neg
WHERE 	h.header_id = p.header_id
	AND h.SALESREP_ID = sal.SALESREP_ID
	AND h.SHIP_FROM_ORG_ID = org.organization_id
	AND p.inventory_item_id = bar.inventory_item_id(+)
	AND Nvl(bar.cross_reference_type,'GTIN') = 'GTIN' 
	AND h.header_id = r.header_id(+)
	AND p.inventory_item_id = neg.inventory_item_id(+)
	AND NroLineas > NroCerradas
	AND p.inventory_item_id >= nvl(:P_ARTICULO_DESDE, p.inventory_item_id )
	AND p.inventory_item_id <= nvl(:P_ARTICULO_HASTA, p.inventory_item_id )
	AND h.INVOICE_TO_LOCATION >= nvl(:P_SITE_DESDE, h.INVOICE_TO_LOCATION)
	AND h.INVOICE_TO_LOCATION <= nvl(:P_SITE_HASTA, h.INVOICE_TO_LOCATION)
	AND h.SALESREP_ID >= Nvl(:P_VEND_DESDE, h.SALESREP_ID)
	AND h.SALESREP_ID <= Nvl(:P_VEND_HASTA, h.SALESREP_ID)
	--AND Nvl(h.SALESREP_ID,-1) = Nvl(Fnd_Profile.value('ONT_DEFAULT_PERSON_ID'),Nvl(h.SALESREP_ID,-1))
	AND h.order_type_id NOT IN (1464)
ORDER BY h.SOLD_TO,h.order_number



SELECT  org.organization_code dep_from,
	h.ORDERED_DATE,
	(SELECT Max(hr.CREATION_DATE) FROM oe_order_holds oh, oe_hold_releases hr WHERE oh.header_id = p.header_id AND oh.hold_release_id = hr.hold_release_id) fecha_lib,
	/*(SELECT Max(c.INTERFACE_HEADER_ATTRIBUTE4 || ' - ' ||Trunc(xiri.creation_date))
      		FROM oe_order_lines_v o,ra_customer_trx_lines b,ra_customer_trx c,xx_inv_remitos_impresos_v xiri
		WHERE o.INVENTORY_ITEM_ID = p.inventory_item_id AND o.header_id = p.header_id
		AND o.SPLIT_FROM_LINE_ID IS NOT NULL AND o.FLOW_STATUS_CODE='AWAITING_SHIPPING'
		AND o.split_from_line_id = b.interface_line_attribute6 AND b.customer_trx_id = c.customer_trx_id
		AND c.INTERFACE_HEADER_ATTRIBUTE4 = xiri.waybill_airbill AND c.INTERFACE_HEADER_ATTRIBUTE10 = xiri.ORGANIZATION_ID) Remito,*/
	h.SHIP_TO_LOCATION, 
	h.INVOICE_TO_LOCATION, 
	h.SOLD_TO,  h.terms, 
	h.ORDER_NUMBER,
	h.order_type,
	h.cust_po_number ,
	p.*,
	p.Suma_env - p.Suma_dev 													Suma_enviado,
	p.Suma_pedido - p.Suma_env + p.Suma_dev 											Pendientes,
	(p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',1,0)) 									PrecioPes,
	Decode((p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',0,1)),0,NULL,p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',0,1)) 	PrecioDol,
	(p.Suma_pedido - p.Suma_env)* p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',1,0) 						ImportePes,
	Decode((p.Suma_pedido - p.Suma_env)* p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',0,1),0,NULL,p.Suma_pedido - p.Suma_env)* p.Precio * Decode(nvl(h.transactional_curr_code,'PES'),'PES',0,1) ImporteDol,
	Decode(r.header_id,NULL,'No','Si') 												Retenido,
	sal.name 															Vendedor,
	bar.cross_reference														ean13,
	neg.descripcion														CF_CLASIFICACION1
FROM
  (SELECT   l.header_id
	,l.inventory_item_id
        	,l.ordered_item
	,l.UNIT_SELLING_PRICE    Precio
            	,l.item_identifier_type
            	,nvl(l.attribute18,-1) Color
	,Nvl(Sum(decode(l.line_category_code,'ORDER',l.ordered_quantity)),0) Suma_pedido
	,Nvl(Sum(decode(l.line_category_code,'ORDER',l.shipped_quantity)),0) Suma_env
	,Nvl(Sum(decode(l.line_category_code,'RETURN',l.ordered_quantity)),0) Suma_dev
            	,Count(*) NroLineas
            	,SUM(Decode(l.open_flag,'N',1,0)) NroCerradas
    FROM    oe_order_lines_v    l
           ,( SELECT DISTINCT mic.inventory_item_id
              FROM   mtl_item_categories_v mic
                    ,fnd_flex_values_vl    v
              WHERE  mic.organization_id = 101
              AND    mic.category_set_id = 1100000121
              AND    mic.segment1        = v.flex_value
              AND    v.flex_value_set_id = 1010411
              --AND    v.description       = :P_NEGOCIO 
              ) neg_f
    WHERE   l.inventory_item_id = neg_f.inventory_item_id
      	AND   Nvl(l.cancelled_flag,'X')   = 'N'
	AND   l.booked_flag               = 'Y'
	AND   Nvl(l.ordered_quantity,0)   <> 0
	AND   Nvl(l.org_id,0)  = Nvl(:P_ORG_ID,0)
	AND   Nvl(l.schedule_ship_date,SYSDATE) <= Nvl(:P_FECHA_PEDIDO_HASTA,Nvl(l.schedule_ship_date,SYSDATE))
	GROUP BY l.header_id
		,l.inventory_item_id
        		,l.ordered_item
		,UNIT_SELLING_PRICE
		,l.item_identifier_type
		,nvl(l.attribute18,-1)
	HAVING Sum(ORDERED_QUANTITY) - Nvl(Sum(SHIPPED_QUANTITY),0) > 0 ) p
    ,oe_order_headers_v 		h 
    ,ra_salesreps 			sal
    ,MTL_CROSS_REFERENCES 	bar
    ,ORG_ORGANIZATION_DEFINITIONS org
    ,(SELECT header_id FROM oe_order_holds_v a WHERE a.line_id IS NULL AND a.hold_release_id IS NULL AND a.released_flag='N')  r
    ,(SELECT mic.inventory_item_id, nvl(v.description ,' ') descripcion
	FROM MTL_ITEM_CATEGORIES_V mic, fnd_flex_values_vl v, fnd_flex_value_sets f
	WHERE  1=1
	AND mic.organization_id = 101 
	AND mic.CATEGORY_SET_ID = 1100000121
	AND f.FLEX_VALUE_SET_ID = 1010411
	AND mic.segment1 = v.flex_value AND f.flex_value_set_id  = v.flex_value_set_id) neg
WHERE 	h.header_id = p.header_id
	AND h.SALESREP_ID = sal.SALESREP_ID
	AND h.SHIP_FROM_ORG_ID = org.organization_id
	AND p.inventory_item_id = bar.inventory_item_id(+)
	AND Nvl(bar.cross_reference_type,'GTIN') = 'GTIN' 
	AND h.header_id = r.header_id(+)
	AND p.inventory_item_id = neg.inventory_item_id(+)
	AND NroLineas > NroCerradas
	AND p.inventory_item_id >= nvl(:P_ARTICULO_DESDE, p.inventory_item_id )
	AND p.inventory_item_id <= nvl(:P_ARTICULO_HASTA, p.inventory_item_id )
	AND h.INVOICE_TO_LOCATION >= nvl(:P_SITE_DESDE, h.INVOICE_TO_LOCATION)
	AND h.INVOICE_TO_LOCATION <= nvl(:P_SITE_HASTA, h.INVOICE_TO_LOCATION)
	AND h.SALESREP_ID >= Nvl(:P_VEND_DESDE, h.SALESREP_ID)
	AND h.SALESREP_ID <= Nvl(:P_VEND_HASTA, h.SALESREP_ID)
	AND Nvl(h.SALESREP_ID,-1) = Nvl(Fnd_Profile.value('ONT_DEFAULT_PERSON_ID'),Nvl(h.SALESREP_ID,-1))
	AND h.order_type_id NOT IN (1464)
ORDER BY h.SOLD_TO,h.order_number
