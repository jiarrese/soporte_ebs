BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


XX AR ProForma por Mail

bolinf.xx_ar_proforma_por_mail_pk.send_proforma_call


select *
from xx_om_proforma
where header_id = 11880770
order by creation_date desc


SELECT ol.ordered_item, ol.ordered_quantity, ol.order_quantity_uom, msi.description,Round(ol.unit_selling_price,2) PrecioVentaUnitario
 , ol.unit_list_price, ol.tax_value,price_list, Round(ol.ordered_quantity * ol.unit_selling_price,2) precio_ext
 ,Nvl((SELECT operand FROM (
        SELECT s.operand,ROW_NUMBER() OVER (PARTITION BY line_id ORDER BY line_id) AS orden
        FROM oe_price_adjustments s
        WHERE s.orig_sys_discount_ref like 'OE_PRICE_ADJUS%' AND s.list_line_type_code = 'DIS'
        AND s.header_id = :header_id AND s.line_id   = ol.line_id
        AND NVL(s.operand,0) <> 0 AND Nvl(PRICING_GROUP_SEQUENCE,0) <> 5) WHERE orden = 1),0) Bonif1
 ,Nvl((SELECT operand FROM (
        SELECT s.operand,ROW_NUMBER() OVER (PARTITION BY line_id ORDER BY line_id) AS orden
        FROM oe_price_adjustments s
        WHERE s.orig_sys_discount_ref like 'OE_PRICE_ADJUS%' AND s.list_line_type_code = 'DIS'
        AND s.header_id = :header_id AND s.line_id   = ol.line_id
        AND NVL(s.operand,0) <> 0 AND Nvl(PRICING_GROUP_SEQUENCE,0) <> 5) WHERE orden = 2),0) Bonif2
 ,Nvl((SELECT operand FROM (
        SELECT s.operand,ROW_NUMBER() OVER (PARTITION BY line_id ORDER BY line_id) AS orden
        FROM oe_price_adjustments s
        WHERE s.orig_sys_discount_ref like 'OE_PRICE_ADJUS%' AND s.list_line_type_code = 'DIS'
        AND s.header_id = :header_id AND s.line_id   = ol.line_id
        AND NVL(s.operand,0) <> 0 AND Nvl(PRICING_GROUP_SEQUENCE,0) <> 5) WHERE orden = 3),0) Bonif3
 ,Nvl((SELECT operand FROM (
        SELECT s.operand,ROW_NUMBER() OVER (PARTITION BY line_id ORDER BY line_id) AS orden
        FROM oe_price_adjustments s
        WHERE s.orig_sys_discount_ref like 'OE_PRICE_ADJUS%' AND s.list_line_type_code = 'DIS'
        AND s.header_id = :header_id AND s.line_id   = ol.line_id
        AND NVL(s.operand,0) <> 0 AND Nvl(PRICING_GROUP_SEQUENCE,0) <> 5) WHERE orden = 4),0) Bonif4
FROM OE_ORDER_LINES_V ol , MTL_SYSTEM_ITEMS_FVL msi
WHERE ol.inventory_item_id = msi.inventory_item_id
AND ol.ship_from_org_id = msi.organization_id
AND ol.Item_Type_Code NOT IN ('CLASS','OPTION','CONFIG','INCLUDED')
AND ((ol.top_model_line_id IS NOT NULL
AND ol.top_model_line_id=ol.line_id) OR (ol.top_model_line_id IS NULL))
AND (ol.HEADER_ID=:header_id) 
ORDER BY ol.line_number, ol.shipment_number, Nvl(ol.option_number,-1), Nvl(ol.component_number,-1), Nvl(ol.service_number,-1);


/*SELECT
               lines.line_number,
	 DECODE(types.type
                                , 'CM'
                                , ABS(lines.quantity_credited) 
                                , lines.quantity_invoiced)                      	                                                                             Cantidad,
                NVL(lines.uom_code,' ')                                                                                                                        uni_medida_print,
                --items.segment1					                                                             Codigo_item, 
                DECODE(substr(items.segment1,1,2)
                                ,'PH', substr(items.segment1,3,1000)
                                ,items.segment1)  			                                                                             Codigo_item, 
                --lines.description                                                                                                                                  Descripcion,
                decode(nvl(crf.cross_reference,'x'),'x',' ',crf.cross_reference||' - ')||lines.description                               Descripcion,
                lines.unit_selling_price,                                                                                                                          
	Round(lines.unit_standard_price + bolinf.xx_ar_imp_facturas_pk.descuentos(lines.interface_line_attribute6),2) Precio_unitario,
                lines.unit_standard_price, 
	-------------------------------------- para tener en cuenta un modificador de precio ingresado en forma manual -----------------------------------------------------------------------------------------------------------------------------------------
                --NVL(lines.unit_standard_price, lines.unit_selling_price)                                                                        Precio_unitario_lista,
                NVL( bolinf.xx_ar_imp_facturas_pk.buscar_precio_lista(lines.interface_line_attribute6), NVL(lines.unit_standard_price, lines.unit_selling_price) )    Precio_unitario_lista,
	-------------------------------------- para tener en cuenta un modificador de precio ingresado en forma manual -----------------------------------------------------------------------------------------------------------------------------------------
                ROUND( (NVL( DECODE(types.type,'DM',lines.quantity_invoiced * lines.unit_selling_price,'CM',  lines.quantity_credited * lines.unit_selling_price), extended_amount) ) ,2) 	Subtotal,
	ROUND( (NVL( DECODE(types.type,'DM',lines.quantity_invoiced * lines.unit_selling_price,'CM',lines.quantity_credited * lines.unit_selling_price),lines.quantity_invoiced * Round((lines.unit_standard_price 
				+ bolinf.xx_ar_imp_facturas_pk.descuentos(lines.interface_line_attribute6)),2))) ,2) 						Subtotal4,
	ROUND( (NVL( DECODE(types.type,'DM',lines.quantity_invoiced * lines.unit_selling_price,'CM',  lines.quantity_credited * lines.unit_selling_price), extended_amount) ) ,2) -
      	ROUND( (NVL( DECODE(types.type,'DM',lines.quantity_invoiced * lines.unit_selling_price,'CM',lines.quantity_credited * lines.unit_selling_price)
                                                       ,lines.quantity_invoiced * Round((lines.unit_standard_price + bolinf.xx_ar_imp_facturas_pk.descuentos(lines.interface_line_attribute6)),2))) ,2) 	Especial,

	lines.customer_trx_line_id					Line_id,
	lines.interface_line_attribute7				    	Picking_line_id,
	lines.interface_line_attribute6					So_line_id,
	lines.inventory_item_id					Item_id,
	items.primary_uom_code					Unidad_medida_code,
	items.primary_unit_of_measure				Unidad_medida	,
	items.organization_id,
                NVL(DECODE(NVL(lines.global_attribute3,'X'),'T-NO GRAVADOS','T-NO GRAVADOS',(DECODE(bolinf.xx_ar_imp_facturas_pk.buscar_lineas_exentas(lines.customer_trx_line_id),1,'T-NO GRAVADOS',lines.global_attribute3))),'X')  tipo_linea,
--                lines.global_attribute3                                                                              tipo_linea,
                types.type,
	NVL(pa1.operand,0)*(-1)                                                                            Bonif1,
                NVL(pa2.operand,0)*(-1)                                                                            Bonif2,
	NVL(pa3.operand,0)*(-1)                                                                            Bonif3,
	NVL(pa4.operand,0)*(-1)                                                                            Bonif4,
	items_dfv.xx_uo_cuenta_y_orden								
FROM
	ra_customer_trx						trx,
	ra_cust_trx_types						types,
	ra_customer_trx_lines					lines,
	mtl_system_items						items,
	mtl_system_items_b_dfv                                                                          items_dfv,
                mtl_cross_references                                                                               crf,
	(SELECT interface_line_attribute6 ,operand FROM  bolinf.xx_ar_bonific_trx WHERE orden = 1) pa1,
	(select interface_line_attribute6 ,operand from   bolinf.xx_ar_bonific_trx where  orden = 2) pa2,
	(select interface_line_attribute6 ,operand from   bolinf.xx_ar_bonific_trx where  orden = 3) pa3,
	(select interface_line_attribute6 ,operand from   bolinf.xx_ar_bonific_trx where  orden = 4) pa4
WHERE
	lines.customer_trx_id				= trx.customer_trx_id
AND	types.cust_trx_type_id				= trx.cust_trx_type_id
AND	lines.line_type				    	= 'LINE'
AND        trx.customer_trx_id					= :trx_id
AND        items.rowid                                                                               = items_dfv.row_id(+)
AND        lines.inventory_item_id				= items.inventory_item_id(+) 
AND        lines.warehouse_id 			                                = items.organization_id (+)
AND        lines.inventory_item_id                                                             = crf.inventory_item_id (+) 
AND        lines.interface_line_attribute6                                                   = pa1.interface_line_attribute6 (+)
AND        lines.interface_line_attribute6                                                   = pa2.interface_line_attribute6 (+)
AND        lines.interface_line_attribute6                                                   = pa3.interface_line_attribute6 (+)
AND	lines.interface_line_attribute6                                                   = pa4.interface_line_attribute6 (+)
AND        nvl(CRF.CROSS_REFERENCE_TYPE,'GTIN') = 'GTIN'
&CP_Fit0
ORDER BY 1*/


SELECT 
	operand,
	tax_rate_code,
	Sum(adjusted_amount) sum_tax
FROM 
	OE_PRICE_ADJUSTMENTS opa, ZX_RATES_B ZRB
WHERE 
	OPA.TAX_RATE_ID = ZRB.TAX_RATE_ID(+)
AND 	opa.header_id = :header_id
AND 	opa.list_line_type_code = 'TAX'
&CP_Fit0
GROUP BY 
	operand, tax_rate_code
ORDER BY 
	operand
	
	
SELECT 
	opa.*
FROM 
	OE_PRICE_ADJUSTMENTS opa, ZX_RATES_B ZRB
WHERE 
	OPA.TAX_RATE_ID = ZRB.TAX_RATE_ID(+)
AND 	opa.header_id = :header_id
AND 	opa.list_line_type_code = 'TAX'
and     zrb.tax_rate_code = 'IIBB SF 3.50'
&CP_Fit0



-- 1) Encontrar el Modifier List Header/Line de IIBB SF 3.5% en QP
SELECT qll.list_line_id, qll.list_header_id, qlh.name AS list_name,
       qll.list_line_type_code, qll.arithmetic_operator, qll.operand,
       qll.price_break_type_code, qll.tax_code, qll.tax_rate_id,
       qll.automatic_flag, qll.start_date_active, qll.end_date_active
FROM   qp_list_lines qll
JOIN   qp_list_headers_b qlh ON qlh.list_header_id = qll.list_header_id
WHERE  qll.tax_rate_id = 16326          -- IIBB SF 3.50 vigente
OR     qll.tax_code    = 'IIBB SF 3.50';

-- 2) Si tiene price_break_type_code <> NULL, ver los tramos del quiebre
--    (aquí debería aparecer el 360.000 como breakpoint)
SELECT pbl.price_break_id, pbl.list_line_id, pbl.pricing_attribute_id,
       pbl.price_break_type_code, pbl.range_break_qty_low_value,
       pbl.range_break_qty_high_value, pbl.operand, pbl.arithmetic_operator
FROM   qp_price_break_lines_v pbl
WHERE  pbl.list_line_id = &list_line_id;   -- del paso 1


-- Columnas reales de QP_LIST_LINES
SELECT column_name, data_type
FROM   all_tab_columns
WHERE  table_name = 'QP_LIST_LINES'
ORDER  BY column_id;


-- Filtrando únicamente por tax_rate_id, que sabemos que existe en OE_PRICE_ADJUSTMENTS
-- y presumiblemente también en QP_LIST_LINES (falta confirmar con la query de arriba)
SELECT *
FROM   qp_list_lines
WHERE  tax_rate_id = 16326;


-- 1) Encontrar el/los list_line_id de IIBB SF 3.5% realmente usados en pedidos
SELECT DISTINCT opa.list_line_id, opa.list_header_id
FROM   oe_price_adjustments opa
WHERE  opa.tax_rate_id = 16326;   -- IIBB SF 3.50 vigente


-- 2) Configuración del modificador: tipo de break y atributo de acumulación
SELECT list_line_id, list_header_id, list_line_type_code,
       price_break_type_code, continuous_price_break_flag,
       accum_context, accum_attribute, accum_attr_run_src_flag,
       arithmetic_operator, operand
FROM   qp_list_lines
WHERE  list_line_id IN (&list_line_id);  -- usar los ids del paso 1


-- 3) Los tramos del price break para esa línea (aquí debería estar el 360.000)
SELECT price_break_id, list_line_id, pricing_attribute_id,
       price_break_type_code, range_break_qty_low_value,
       range_break_qty_high_value, operand, arithmetic_operator
FROM   qp_price_break_lines_v
WHERE  list_line_id IN (&list_line_id);


-- 4) Para ESTE pedido puntual: reconstruir cómo el pricing engine procesó
--    cada línea, en el orden real de creación del ajuste (no line_number)
SELECT opa.line_id, opa.list_line_id, opa.operand, opa.adjusted_amount,
       opa.updated_flag, opa.creation_date, opa.pricing_phase_id,
       opa.automatic_flag
FROM   oe_price_adjustments opa
WHERE  opa.header_id           = &header_id
AND    opa.list_line_type_code = 'TAX'
ORDER  BY opa.creation_date;