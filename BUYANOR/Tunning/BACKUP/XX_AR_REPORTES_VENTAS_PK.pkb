CREATE OR REPLACE PACKAGE BODY BOLINF.xx_ar_reportes_ventas_pk AS

/*=========================================================================+
| CALCULAR_KG                                                              |
+=========================================================================*/
Function calcular_Kg (p_inventory_item_id in VARCHAR2, p_organization_id IN VARCHAR2, p_linea IN VARCHAR2, p_tipo IN VARCHAR2)
return NUMBER
IS
v_kg NUMBER;
BEGIN
    v_kg := 0;
    IF p_linea = 'Hidrofilos' THEN
     BEGIN
      SELECT (1/conversion_rate) Kg
      INTO v_kg
	    FROM MTL_UOM_CLASS_CONVERSIONS cc,
		      (SELECT inventory_item_id
			     FROM MTL_ITEM_CATEGORIES_V
			     WHERE organization_id=p_organization_id  --101
				   AND CATEGORY_SET_ID=1100000121
				   AND segment1 = 'HIDROFILO'
				   AND segment2 IN ('ALGODON','ALGODONPE','ALGPRACTIP','ALGPREMIUM','ALGSUPER','ALGSUPERPE','ESPECIFICOS')) cat
	    WHERE cc.inventory_item_id = p_inventory_item_id
		  AND cc.inventory_item_id = cat.inventory_item_id;

      EXCEPTION
      when others then
         v_kg:=0;
     END;
    ELSE
         v_kg:=1;
    END IF;
    return v_kg;
END calcular_Kg;



/*=========================================================================+
| CALCULAR_OTRA_UNIDAD                                                     |
| Description                                                              |
| Parameters                                                               |
+=========================================================================*/
Function calcular_otra_unidad (p_inventory_item_id in VARCHAR2, p_from_uom_code IN VARCHAR2, p_to_uom_code IN VARCHAR2)
return NUMBER
IS
v_conv NUMBER;
BEGIN
    v_conv := 0;
    BEGIN
      SELECT (conversion_rate)
      INTO v_conv
      FROM MTL_UOM_CLASS_CONVERSIONS CC
      WHERE cc.inventory_item_id = p_inventory_item_id
            AND cc.from_uom_code = p_from_uom_code
            AND cc.to_uom_code   = p_to_uom_code;
      EXCEPTION
      when others then
         v_conv:=0;
    END;
    return v_conv;
END calcular_otra_unidad;




/*=========================================================================+
| CALCULAR_NE                                                              |
| Description                                                              |
| Parameters                                                               |
+=========================================================================*/
Function calcular_NE(p_item_id in varchar2)
return NUMBER
IS
l_ne NUMBER;
BEGIN
    l_ne:=0;
    BEGIN
      SELECT to_number(substr(mcbk.segment2,4,100))
      INTO   l_ne
      FROM   gmi_item_categories    gic
            ,ic_item_mst_b          iimb
            ,mtl_category_sets_tl   mcs
            ,mtl_categories_b_kfv   mcbk
      WHERE  gic.item_id          = iimb.item_id
             and    mcs.category_set_id  = gic.category_set_id
             and    mcs.language         = 'ESA'
             and    gic.category_id      = mcbk.category_id
             and    Nvl(mcbk.segment2,'N/A')<>('N/A')
             and    iimb.item_id = p_item_id
             and    mcs.category_set_name = 'XX_INV_HIL_V_TITULO';
    EXCEPTION
      when others then
        l_ne:=0;
    END;
  	return l_ne;
END calcular_NE;


/*=========================================================================+
| CALCULAR_NE_R12                                                          |
| Description                                                              |
| Parameters                                                               |
+=========================================================================*/
Function calcular_NE_R12(p_inventory_item_id in VARCHAR2, p_organization_id IN varchar2)
return NUMBER
IS
l_ne NUMBER;
BEGIN
    l_ne:=0;
    BEGIN
      /* R12
      SELECT to_number(substr(mcbk.segment2,4,100))
      INTO   l_ne
      FROM   gmi_item_categories    gic
            ,ic_item_mst_b          iimb
            ,mtl_category_sets_tl   mcs
            ,mtl_categories_b_kfv   mcbk
      WHERE  gic.item_id          = iimb.item_id
             and    mcs.category_set_id  = gic.category_set_id
             and    mcs.language         = 'ESA'
             and    gic.category_id      = mcbk.category_id
             and    Nvl(mcbk.segment2,'N/A')<>('N/A')
             and    iimb.item_id = p_item_id
             and    mcs.category_set_name = 'XX_INV_HIL_V_TITULO';*/
      SELECT  to_number(substr(cat.segment2,4,100))
      INTO    l_ne
      FROM    mtl_item_categories_v cat
      WHERE   cat.inventory_item_id      = p_inventory_item_id
              AND cat.organization_id    = p_organization_id
              and Nvl(cat.segment2,'N/A')<>('N/A')
              and cat.category_set_name  = 'XX_INV_HIL_V_TITULO';
    EXCEPTION
      when others then
        l_ne:=0;
    END;
  	return l_ne;
END calcular_NE_R12;


/*=========================================================================+
| GEN_TABLA_REP_VENTAS                                                     |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_rep_ventas (P_FECHA_DESDE       IN DATE,
                                P_FECHA_HASTA       IN DATE,
                                P_UNIDAD_DE_NEGOCIO IN VARCHAR)

IS CURSOR xx_cursor_rep_ventas(P_FECHA_DESDE DATE, P_FECHA_HASTA DATE, P_UNIDAD_DE_NEGOCIO VARCHAR) is
    /* R12
    select distinct(l.customer_trx_line_id) as customer_trx_line_id
    from  ra_customer_trx           h
          ,ra_customer_trx_lines    l
          ,mtl_system_items         items
          ,ic_item_mst_b            iimb
          ,gmi_item_categories      gic
          ,mtl_category_sets_tl     mcs
          ,mtl_categories_b_kfv     mcbk
    where h.complete_flag             = 'Y'
          and h.customer_trx_id       =l.customer_trx_id
          and l.line_type             = 'LINE'
          and l.inventory_item_id     = items.inventory_item_id
          and l.warehouse_id          = items.organization_id
          and items.segment1          = iimb.item_no
          and gic.item_id             = iimb.item_id
          and mcs.category_set_id     = gic.category_set_id
          and mcs.language            = 'ESA'
          and gic.category_id         = mcbk.category_id
          and mcs.category_set_name   = 'XX_INV_UNI_NEGOCIO'
          and mcbk.concatenated_segments not in ('N/A.N/A','N/A')
          --and mcbk.segment1           = nvl(p_unidad_de_negocio,mcbk.segment1)
          and mcbk.concatenated_segments = nvl(p_unidad_de_negocio,mcbk.concatenated_segments)
          and trunc(h.trx_date)          >= nvl(p_fecha_desde,trunc(h.trx_date))
          and trunc(h.trx_date)          <= nvl(p_fecha_hasta,trunc(h.trx_date)); */
    select distinct(l.customer_trx_line_id) as customer_trx_line_id
    from  ra_customer_trx           h
          ,ra_customer_trx_lines    l
          ,mtl_system_items         items
          /* R12
          ,ic_item_mst_b            iimb
          ,gmi_item_categories      gic
          ,mtl_category_sets_tl     mcs
          ,mtl_categories_b_kfv     mcbk*/
          ,mtl_item_categories_v c
    where h.complete_flag             = 'Y'
          and h.customer_trx_id       =l.customer_trx_id
          and l.line_type             = 'LINE'
          and l.inventory_item_id     = items.inventory_item_id
          and l.warehouse_id          = items.organization_id
          /* R12
          and items.segment1          = iimb.item_no
          and gic.item_id             = iimb.item_id
          and mcs.category_set_id     = gic.category_set_id
          and mcs.language            = 'ESA'
          and gic.category_id         = mcbk.category_id
          and mcs.category_set_name   = 'XX_INV_UNI_NEGOCIO'
          and mcbk.concatenated_segments not in ('N/A.N/A','N/A')
          and mcbk.concatenated_segments = nvl(p_unidad_de_negocio,mcbk.concatenated_segments)
          */
           and items.inventory_item_id   = c.inventory_item_id
           and items.organization_id     = c.organization_id
           and c.category_set_name       = 'XX_INV_UNI_NEGOCIO'
           and c.category_concat_segs    not in ('N/A.N/A','N/A')
           and c.category_concat_segs    = nvl(p_unidad_de_negocio,c.category_concat_segs)
           and trunc(h.trx_date)         >= nvl(p_fecha_desde,trunc(h.trx_date))
           and trunc(h.trx_date)         <= nvl(p_fecha_hasta,trunc(h.trx_date));

BEGIN
    DELETE FROM BOLINF.XX_AR_REP_VENTAS;
    FOR x IN xx_cursor_rep_ventas(P_FECHA_DESDE, P_FECHA_HASTA, P_UNIDAD_DE_NEGOCIO)
    LOOP
      INSERT INTO  BOLINF.XX_AR_REP_VENTAS
      ( CUSTOMER_TRX_LINE_ID)
      VALUES
      ( X.CUSTOMER_TRX_LINE_ID);
    END LOOP;
    RETURN;
  EXCEPTION
    WHEN others THEN
      RETURN;
END;


/*=========================================================================+
| GEN_TABLA_REP_VENTAS_SEG                                                 |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_rep_ventas_seg (P_FECHA_DESDE       IN DATE,
                                    P_FECHA_HASTA       IN DATE,
                                    P_UNIDAD_DE_NEGOCIO IN VARCHAR,
                                    P_ARTICULO_DESDE    IN VARCHAR,
                                    P_ARTICULO_HASTA    IN VARCHAR,
                                    P_CLIENTE           IN NUMBER)

IS CURSOR xx_cursor_rep_ventas(P_FECHA_DESDE DATE, P_FECHA_HASTA DATE, P_UNIDAD_DE_NEGOCIO VARCHAR, P_ARTICULO_DESDE VARCHAR, P_ARTICULO_HASTA VARCHAR, P_CLIENTE NUMBER) is
    /* R12
    select distinct l.customer_trx_line_id
		   			       ,mcbk.concatenated_segments
    from  ra_customer_trx           h
          ,ra_customer_trx_lines    l
          ,mtl_system_items         items
          ,ic_item_mst_b            iimb
          ,gmi_item_categories      gic
          ,mtl_category_sets_tl     mcs
          ,mtl_categories_b_kfv     mcbk
    where h.complete_flag             = 'Y'
          and h.customer_trx_id       =l.customer_trx_id
          and l.line_type             = 'LINE'
          and l.inventory_item_id     = items.inventory_item_id
          and l.warehouse_id          = items.organization_id
          and items.segment1          = iimb.item_no
          and gic.item_id             = iimb.item_id
          and mcs.category_set_id     = gic.category_set_id
          and mcs.language            = 'ESA'
          and gic.category_id         = mcbk.category_id
          and mcs.category_set_name   = 'XX_INV_UNI_NEGOCIO'
          and mcbk.concatenated_segments not in ('N/A.N/A','N/A')
          and mcbk.concatenated_segments = nvl(p_unidad_de_negocio,mcbk.concatenated_segments)
          and trunc(h.trx_date)          >= nvl(p_fecha_desde,trunc(h.trx_date))
          and trunc(h.trx_date)          <= nvl(p_fecha_hasta,trunc(h.trx_date))
    		  and upper(items.segment1)      >= upper(nvl(p_articulo_desde,items.segment1))
  	   	  and upper(items.segment1)      <= upper(nvl(p_articulo_hasta,items.segment1))
          and Nvl(h.sold_to_customer_id,nvl(h.bill_to_customer_id,0)) = nvl(p_cliente,Nvl(h.sold_to_customer_id,nvl(h.bill_to_customer_id,0))); */  -- leo 12/10/2011
          --and Nvl(h.sold_to_customer_id,0)      =  nvl(p_cliente,Nvl(h.sold_to_customer_id,0));                                                -- leo 12/10/2011
    select distinct l.customer_trx_line_id
                   ,c.category_concat_segs  concatenated_segments -- R12      ,mcbk.concatenated_segments
    from  ra_customer_trx           h
          ,ra_customer_trx_lines    l
          ,mtl_system_items         items
          /* R12
          ,ic_item_mst_b            iimb
          ,gmi_item_categories      gic
          ,mtl_category_sets_tl     mcs
          ,mtl_categories_b_kfv     mcbk*/
          ,mtl_item_categories_v c
    where h.complete_flag             = 'Y'
          and h.customer_trx_id       =l.customer_trx_id
          and l.line_type             = 'LINE'
          and l.inventory_item_id     = items.inventory_item_id
          and l.warehouse_id          = items.organization_id
          /* R12
          and items.segment1          = iimb.item_no
          and gic.item_id             = iimb.item_id
          and mcs.category_set_id     = gic.category_set_id
          and mcs.language            = 'ESA'
          and gic.category_id         = mcbk.category_id
          and mcs.category_set_name   = 'XX_INV_UNI_NEGOCIO'
          and mcbk.concatenated_segments not in ('N/A.N/A','N/A')
          and mcbk.concatenated_segments = nvl(p_unidad_de_negocio,mcbk.concatenated_segments)  */
          and items.inventory_item_id = c.inventory_item_id
          and items.organization_id   = c.organization_id
          and c.category_concat_segs  not in ('N/A.N/A','N/A')
          and c.category_set_name     = 'XX_INV_UNI_NEGOCIO'
          and c.category_concat_segs  = nvl(p_unidad_de_negocio,c.category_concat_segs)
          and trunc(h.trx_date)       >= nvl(p_fecha_desde,trunc(h.trx_date))
          and trunc(h.trx_date)       <= nvl(p_fecha_hasta,trunc(h.trx_date))
          and upper(items.segment1)   >= upper(nvl(p_articulo_desde,items.segment1))
          and upper(items.segment1)   <= upper(nvl(p_articulo_hasta,items.segment1))
          and Nvl(h.sold_to_customer_id,nvl(h.bill_to_customer_id,0)) = nvl(p_cliente,Nvl(h.sold_to_customer_id,nvl(h.bill_to_customer_id,0)));  -- leo 12/10/2011

BEGIN
    DELETE FROM BOLINF.XX_AR_REP_VENTAS;
    FOR x IN xx_cursor_rep_ventas(P_FECHA_DESDE, P_FECHA_HASTA, P_UNIDAD_DE_NEGOCIO, P_ARTICULO_DESDE, P_ARTICULO_HASTA, P_CLIENTE)
    LOOP
      INSERT INTO  BOLINF.XX_AR_REP_VENTAS
      ( CUSTOMER_TRX_LINE_ID,
        UNIDAD_NEGOCIO)
      VALUES
      ( X.CUSTOMER_TRX_LINE_ID,
        X.CONCATENATED_SEGMENTS);
    END LOOP;
    RETURN;
  EXCEPTION
    WHEN others THEN
      RETURN;
END;


/*=========================================================================+
| GEN_TABLA_LINEAS_DETALLE                                                 |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_lineas_detalle (P_FECHA_DESDE       IN DATE,
                                    P_FECHA_HASTA       IN DATE,
                                    P_UNIDAD_DE_NEGOCIO IN VARCHAR)

IS CURSOR xx_cursor_lineas_detalle(P_FECHA_DESDE DATE, P_FECHA_HASTA DATE, P_UNIDAD_DE_NEGOCIO VARCHAR) is
/* R12
select
		      v.flex_value_id                    as detalle_id
			   ,v.description                      as linea
         ,mcbk.segment2                      as tipo
         ,count(iimb.item_no)                as cant_lineas
         --,sum(nvl(l.quantity_invoiced,0))    as unidades                                                               leo 09/09/2009
         ,Sum(Nvl(decode(nvl(ty.type,'INV'),'CM',(abs(l.quantity_credited)*-1),l.quantity_invoiced),0))  as unidades  -- leo 09/09/2009
         --,sum(nvl(l.quantity_invoiced,0))    as kilos                                                                  leo 09/09/2009
         ,Sum(Nvl(decode(nvl(ty.type,'INV'),'CM',(abs(l.quantity_credited)*-1),l.quantity_invoiced),0))  as kilos     -- leo 09/09/2009
         ,Round(sum(nvl(l.extended_amount,0) * nvl(h.exchange_rate,1)),2) as pesos
         ,Round(sum(nvl(plazo.due_days,0) * nvl(l.extended_amount,0) * nvl(h.exchange_rate,1)),2) as plazo_por_pesos
         ,Round(sum(nvl(bolinf.xx_ar_reportes_ventas_pk.calcular_NE(iimb.item_id),0)),2) as tot_NE
         ,Round(sum(decode(nvl(h.invoice_currency_code,'PES'),'PES', (nvl(l.extended_amount,0)/nvl(c.conversion_rate,1)), nvl(l.extended_amount,0))),2) as dolares
from    ra_customer_trx           h
       ,ra_customer_trx_lines     l
       ,ra_cust_trx_types         ty        -- leo 09/09/2009
       ,mtl_system_items          items
       ,ra_terms_lines            plazo
       ,gl_daily_rates_v          c
       ,ic_item_mst_b             iimb
       ,gmi_item_categories       gic
       ,mtl_category_sets_tl      mcs
       ,mtl_categories_b_kfv      mcbk
       ,bolinf.xx_ar_rep_ventas   aux
		   ,fnd_flex_value_sets       f
	  	 ,fnd_flex_values_vl        v
where h.complete_flag                  = 'Y'
           and trunc(c.conversion_date)= trunc(h.trx_date)
           and c.from_currency         = 'USD'
           and c.to_currency           = 'PES'
           and c.user_conversion_type  = 'Corporate'
           and h.customer_trx_id       = l.customer_trx_id
           and l.line_type             = 'LINE'
           and h.cust_trx_type_id      = ty.cust_trx_type_id         -- leo 09/09/2009
           and l.inventory_item_id     = items.inventory_item_id
           and l.warehouse_id          = items.organization_id
           and h.term_id               = plazo.term_id (+)
           and items.segment1          = iimb.item_no
           and gic.item_id             = iimb.item_id
           and mcs.category_set_id     = gic.category_set_id
           and mcs.language            = 'ESA'
           and gic.category_id         = mcbk.category_id
           and mcs.category_set_name   = 'XX_INV_VENTAS'
           and mcbk.concatenated_segments not in ('N/A.N/A','N/A')
           ---
		       and mcbk.segment1           = v.flex_value
           and f.flex_value_set_name   = 'XX_INV_LINEA_NEGOCIO'
	  			 and f.flex_value_set_id     = v.flex_value_set_id
           ---
           and trunc(h.trx_date)       >= nvl(p_fecha_desde,trunc(h.trx_date))
           and trunc(h.trx_date)       <= nvl(p_fecha_hasta,trunc(h.trx_date))
           and l.customer_trx_line_id  =  aux.customer_trx_line_id
group by
		      v.flex_value_id
			   ,v.description
         ,mcbk.segment2;  */
select
          v.flex_value_id                    as detalle_id
         ,v.description                      as linea
         ,nvl(cat.segment2,' ')              as tipo    --,mcbk.segment2                      as tipo
         ,count(cat.inventory_item_id)       as cant_lineas  --R12 ,count(iimb.item_no)                as cant_lineas
         ,Sum(Nvl(decode(nvl(ty.type,'INV'),'CM',(abs(l.quantity_credited)*-1),l.quantity_invoiced),0))  as unidades  -- leo 09/09/2009
         ,Sum(Nvl(decode(nvl(ty.type,'INV'),'CM',(abs(l.quantity_credited*bolinf.xx_ar_reportes_ventas_pk.calcular_Kg(cat.inventory_item_id, cat.organization_id,v.description,Nvl(cat.segment2,' ')))*-1),l.quantity_invoiced*bolinf.xx_ar_reportes_ventas_pk.calcular_Kg(cat.inventory_item_id, cat.organization_id,v.description,Nvl(cat.segment2,' '))),0))  as kilos     -- leo 09/09/2009  -- Fit0 30/07/2015
         ,Round(sum(nvl(l.extended_amount,0) * nvl(h.exchange_rate,1)),2) as pesos
         ,Round(sum(nvl(plazo.due_days,0) * nvl(l.extended_amount,0) * nvl(h.exchange_rate,1)),2) as plazo_por_pesos
         --R12  ,Round(sum(nvl(bolinf.xx_ar_reportes_ventas_pk.calcular_NE(iimb.item_id),0)),2) as tot_NE
         ,Round(sum(nvl(bolinf.xx_ar_reportes_ventas_pk.calcular_NE_R12(cat.inventory_item_id, cat.organization_id),0)),2) as tot_NE
         ,Round(sum(decode(nvl(h.invoice_currency_code,'PES'),'PES', (nvl(l.extended_amount,0)/nvl(c.conversion_rate,1)), nvl(l.extended_amount,0))),2) as dolares
from    ra_customer_trx           h
       ,ra_customer_trx_lines     l
       ,ra_cust_trx_types         ty        -- leo 09/09/2009
       ,mtl_system_items          items
       ,ra_terms_lines            plazo
       ,gl_daily_rates_v          c
       /* R12
       ,ic_item_mst_b             iimb
       ,gmi_item_categories       gic
       ,mtl_category_sets_tl      mcs
       ,mtl_categories_b_kfv      mcbk */
       ,mtl_item_categories_v     cat
       ,bolinf.xx_ar_rep_ventas   aux
       ,fnd_flex_value_sets       f
       ,fnd_flex_values_vl        v
where h.complete_flag                  = 'Y'
           and trunc(c.conversion_date)= trunc(h.trx_date)
           and c.from_currency         = 'USD'
           and c.to_currency           = 'PES'
           and c.user_conversion_type  = 'Corporate'
           and h.customer_trx_id       = l.customer_trx_id
           and l.line_type             = 'LINE'
           and h.cust_trx_type_id      = ty.cust_trx_type_id         -- leo 09/09/2009
           and l.inventory_item_id     = items.inventory_item_id
           and l.warehouse_id          = items.organization_id
           and h.term_id               = plazo.term_id (+)
           /* R12
           and items.segment1          = iimb.item_no
           and gic.item_id             = iimb.item_id
           and mcs.category_set_id     = gic.category_set_id
           and mcs.language            = 'ESA'
           and gic.category_id         = mcbk.category_id
           and mcs.category_set_name   = 'XX_INV_VENTAS'
           and mcbk.concatenated_segments not in ('N/A.N/A','N/A')
           and mcbk.segment1           = v.flex_value
           and f.flex_value_set_name   = 'XX_INV_LINEA_NEGOCIO'
           and f.flex_value_set_id     = v.flex_value_set_id
           */
           and items.inventory_item_id = cat.inventory_item_id
           and items.organization_id   = cat.organization_id
           and cat.category_set_name   = 'XX_INV_VENTAS'
           and cat.category_concat_segs not in ('N/A.N/A','N/A')
           --
           and cat.segment1            = v.flex_value
           and f.flex_value_set_name   = 'XX_INV_LINEA_NEGOCIO'
           and f.flex_value_set_id     = v.flex_value_set_id
           and trunc(h.trx_date)       >= nvl(p_fecha_desde,trunc(h.trx_date))
           and trunc(h.trx_date)       <= nvl(p_fecha_hasta,trunc(h.trx_date))
           and l.customer_trx_line_id  =  aux.customer_trx_line_id
group by
           v.flex_value_id
          ,v.description
          ,nvl(cat.segment2,' ');   --,mcbk.segment2;

BEGIN
    DELETE FROM BOLINF.XX_AR_LINEAS_DETALLE;
    FOR x IN xx_cursor_lineas_detalle(P_FECHA_DESDE, P_FECHA_HASTA, P_UNIDAD_DE_NEGOCIO)
    LOOP
      INSERT INTO  BOLINF.XX_AR_LINEAS_DETALLE
      ( detalle_id,
        linea,
	      tipo,
	      cant_lineas,
   	    unidades,
	      kilos,
	      pesos,
	      plazo_por_pesos,
	      tot_ne,
	      dolares)
      VALUES
      ( x.detalle_id,
        x.linea,
	      x.tipo,
	      x.cant_lineas,
   	    x.unidades,
	      x.kilos,
	      x.pesos,
	      x.plazo_por_pesos,
	      x.tot_ne,
	      x.dolares);
    END LOOP;
    RETURN;
  EXCEPTION
    WHEN others THEN
      RETURN;
END;

/*=========================================================================+
| GEN_TABLA_LINEAS_CANAL                                                   |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_lineas_canal   (P_FECHA_DESDE       IN DATE,
                                    P_FECHA_HASTA       IN DATE,
                                    P_UNIDAD_DE_NEGOCIO IN VARCHAR)

IS CURSOR xx_cursor_lineas_canal(P_FECHA_DESDE DATE, P_FECHA_HASTA DATE, P_UNIDAD_DE_NEGOCIO VARCHAR) is
/* R12
select
		      v.flex_value_id                    as detalle_id
			   ,v.description                      as linea
         ,nvl(t.attribute8,'Local')          as tipo
         ,count(iimb.item_no)                as cant_lineas
         --,sum(nvl(l.quantity_invoiced,0)+Nvl(l.quantity_credited,0))    as unidades                                 -- leo 09/09/2009
         ,Sum(Nvl(decode(nvl(ty.type,'INV'),'CM',(abs(l.quantity_credited)*-1),l.quantity_invoiced),0))  as unidades  -- leo 09/09/2009
         --,sum(nvl(l.quantity_invoiced,0)+Nvl(l.quantity_credited,0))    as kilos                                    -- leo 09/09/2009
         ,Sum(Nvl(decode(nvl(ty.type,'INV'),'CM',(abs(l.quantity_credited)*-1),l.quantity_invoiced),0))  as kilos     -- leo 09/09/2009
         ,Round(sum(nvl(l.extended_amount,0) * nvl(h.exchange_rate,1)),2) as pesos
         ,Round(sum(nvl(plazo.due_days,0) * nvl(l.extended_amount,0) * nvl(h.exchange_rate,1)),2) as plazo_por_pesos
         ,Round(sum(nvl(bolinf.xx_ar_reportes_ventas_pk.calcular_NE(iimb.item_id),0)),2) as tot_NE
         ,Round(sum(decode(nvl(h.invoice_currency_code,'PES'),'PES', (nvl(l.extended_amount,0)/nvl(c.conversion_rate,1)), nvl(l.extended_amount,0))),2) as dolares
from   ra_customer_trx           h   left outer join ra_terms_lines   plazo on nvl(h.term_id,-1) = plazo.term_id
                                     left outer join gl_daily_rates_v c     on trunc(c.conversion_date)= trunc(h.trx_date) and c.from_currency='USD' and c.to_currency='PES' and c.user_conversion_type='Corporate'
       ,ra_customer_trx_lines     l
       ,ra_cust_trx_types         ty        -- leo 09/09/2009
       ,mtl_system_items          items
       --,ra_terms_lines            plazo
       ,ra_cust_trx_types         t
       --,gl_daily_rates_v          c
       ,ic_item_mst_b             iimb
       ,gmi_item_categories       gic
       ,mtl_category_sets_tl      mcs
       ,mtl_categories_b_kfv      mcbk
       ,bolinf.xx_ar_rep_ventas   aux
		   ,fnd_flex_value_sets       f
	  	 ,fnd_flex_values_vl        v
where h.complete_flag                  = 'Y'
           and h.cust_trx_type_id      = t.cust_trx_type_id
           --and trunc(c.conversion_date)= trunc(h.trx_date)
           --and c.from_currency         = 'USD'
           --and c.to_currency           = 'PES'
           --and c.user_conversion_type  = 'Corporate'
           and h.customer_trx_id       = l.customer_trx_id
           and l.line_type             = 'LINE'
           and h.cust_trx_type_id      = ty.cust_trx_type_id         -- leo 09/09/2009
           and l.inventory_item_id     = items.inventory_item_id
           and l.warehouse_id          = items.organization_id
           --and h.term_id               = plazo.term_id (+)
           and items.segment1          = iimb.item_no
           and gic.item_id             = iimb.item_id
           and mcs.category_set_id     = gic.category_set_id
           and mcs.language            = 'ESA'
           and gic.category_id         = mcbk.category_id
           and mcs.category_set_name   = 'XX_INV_VENTAS'
           and mcbk.concatenated_segments not in ('N/A.N/A','N/A')
           ---
		       and mcbk.segment1           = v.flex_value
           and f.flex_value_set_name   = 'XX_INV_LINEA_NEGOCIO'
	  			 and f.flex_value_set_id     = v.flex_value_set_id
           ---
           and trunc(h.trx_date)       >= nvl(p_fecha_desde,trunc(h.trx_date))
           and trunc(h.trx_date)       <= nvl(p_fecha_hasta,trunc(h.trx_date))
           and l.customer_trx_line_id  =  aux.customer_trx_line_id
group by
		      v.flex_value_id
			   ,v.description
         ,nvl(t.attribute8,'Local')
         ,nvl(ty.type,'INV');   */
select
		      v.flex_value_id                    as detalle_id
			   ,v.description                      as linea
         ,nvl(t.attribute8,'Local')          as tipo
         ,count(cat.inventory_item_id)       as cant_lineas  --R12 ,count(iimb.item_no)                as cant_lineas
         ,Sum(Nvl(decode(nvl(ty.type,'INV'),'CM',(abs(l.quantity_credited)*-1),l.quantity_invoiced),0))  as unidades  -- leo 09/09/2009
         ,Sum(Nvl(decode(nvl(ty.type,'INV'),'CM',(abs(l.quantity_credited)*-1),l.quantity_invoiced),0))  as kilos     -- leo 09/09/2009
         ,Round(sum(nvl(l.extended_amount,0) * nvl(h.exchange_rate,1)),2) as pesos
         ,Round(sum(nvl(plazo.due_days,0) * nvl(l.extended_amount,0) * nvl(h.exchange_rate,1)),2) as plazo_por_pesos
         --R12 ,Round(sum(nvl(bolinf.xx_ar_reportes_ventas_pk.calcular_NE(iimb.item_id),0)),2) as tot_NE
         ,Round(sum(nvl(bolinf.xx_ar_reportes_ventas_pk.calcular_NE_R12(cat.inventory_item_id, cat.organization_id),0)),2) as tot_NE
         ,Round(sum(decode(nvl(h.invoice_currency_code,'PES'),'PES', (nvl(l.extended_amount,0)/nvl(c.conversion_rate,1)), nvl(l.extended_amount,0))),2) as dolares
from   ra_customer_trx           h   left outer join ra_terms_lines   plazo on nvl(h.term_id,-1) = plazo.term_id
                                     left outer join gl_daily_rates_v c     on trunc(c.conversion_date)= trunc(h.trx_date) and c.from_currency='USD' and c.to_currency='PES' and c.user_conversion_type='Corporate'
       ,ra_customer_trx_lines     l
       ,ra_cust_trx_types         ty        -- leo 09/09/2009
       ,mtl_system_items          items
       ,ra_cust_trx_types         t
       /* R12
       ,ic_item_mst_b             iimb
       ,gmi_item_categories       gic
       ,mtl_category_sets_tl      mcs
       ,mtl_categories_b_kfv      mcbk */
       ,mtl_item_categories_v     cat
       ,bolinf.xx_ar_rep_ventas   aux
		   ,fnd_flex_value_sets       f
	  	 ,fnd_flex_values_vl        v
where h.complete_flag                  = 'Y'
           and h.cust_trx_type_id      = t.cust_trx_type_id
           and h.customer_trx_id       = l.customer_trx_id
           and l.line_type             = 'LINE'
           and h.cust_trx_type_id      = ty.cust_trx_type_id         -- leo 09/09/2009
           and l.inventory_item_id     = items.inventory_item_id
           and l.warehouse_id          = items.organization_id
           /* R12
           and items.segment1          = iimb.item_no
           and gic.item_id             = iimb.item_id
           and mcs.category_set_id     = gic.category_set_id
           and mcs.language            = 'ESA'
           and gic.category_id         = mcbk.category_id
           and mcs.category_set_name   = 'XX_INV_VENTAS'
           and mcbk.concatenated_segments not in ('N/A.N/A','N/A')
		       and mcbk.segment1           = v.flex_value
           and f.flex_value_set_name   = 'XX_INV_LINEA_NEGOCIO'
	  			 and f.flex_value_set_id     = v.flex_value_set_id */
           and items.inventory_item_id = cat.inventory_item_id
           and items.organization_id   = cat.organization_id
           and cat.category_set_name   = 'XX_INV_VENTAS'
           and cat.category_concat_segs not in ('N/A.N/A','N/A')
           and cat.segment1            = v.flex_value
           and f.flex_value_set_name   = 'XX_INV_LINEA_NEGOCIO'
           and f.flex_value_set_id     = v.flex_value_set_id
           and trunc(h.trx_date)       >= nvl(p_fecha_desde,trunc(h.trx_date))
           and trunc(h.trx_date)       <= nvl(p_fecha_hasta,trunc(h.trx_date))
           and l.customer_trx_line_id  =  aux.customer_trx_line_id
group by
		      v.flex_value_id
			   ,v.description
         ,nvl(t.attribute8,'Local')
         ,nvl(ty.type,'INV');

BEGIN
    DELETE FROM BOLINF.XX_AR_LINEAS_DETALLE;
    FOR x IN xx_cursor_lineas_canal(P_FECHA_DESDE, P_FECHA_HASTA, P_UNIDAD_DE_NEGOCIO)
    LOOP
      INSERT INTO  BOLINF.XX_AR_LINEAS_DETALLE
      ( detalle_id,
        linea,
	      tipo,
	      cant_lineas,
   	    unidades,
	      kilos,
	      pesos,
	      plazo_por_pesos,
	      tot_ne,
	      dolares)
      VALUES
      ( x.detalle_id,
        x.linea,
	      x.tipo,
	      x.cant_lineas,
   	    x.unidades,
	      x.kilos,
	      x.pesos,
	      x.plazo_por_pesos,
	      x.tot_ne,
	      x.dolares);
    END LOOP;
    RETURN;
  EXCEPTION
    WHEN others THEN
      RETURN;
END;


/*=========================================================================+
| GEN_TABLA_LINEAS_CATEGORIA                                               |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_lineas_categoria (P_FECHA_DESDE       IN DATE,
                                      P_FECHA_HASTA       IN DATE,
                                      P_UNIDAD_DE_NEGOCIO IN VARCHAR,
                                      P_ORDEN             IN VARCHAR,
                                      P_ARTICULO_DESDE    IN VARCHAR,
                                      P_ARTICULO_HASTA    IN VARCHAR,
                                      P_CLIENTE           IN NUMBER)

IS CURSOR xx_cursor_lineas_categoria(P_FECHA_DESDE DATE, P_FECHA_HASTA DATE, P_UNIDAD_DE_NEGOCIO VARCHAR, P_ORDEN VARCHAR, P_ARTICULO_DESDE VARCHAR, P_ARTICULO_HASTA VARCHAR, P_CLIENTE NUMBER) is
/* R12
select
       decode(p_orden,'C',CLI.location,'F',to_char(trunc(h.trx_date),'YYYYMMDD'),'P',items.segment1)                                                 as orden
      ,decode(p_orden,'C',CLI.location||'  '||cli.customer_name,'F',to_char(trunc(h.trx_date),'DD/MM/YYYY'),'P',items.segment1||'  '||l.description) as print_orden
      ,aux.unidad_negocio                       as unidad_negocio
  	  ,v.description                            as clasificacion
      ,v2.description                           as sub_clasificacion
  	  ,CLI.location                            as sucursal_cliente
	    ,CLI.location||' '||cli.customer_name    as nombre_cliente
		  ,h.trx_number                             as nro_factura
		  ,trunc(h.trx_date)                        as fecha_factura
		  ,nvl(waybill_number,' ')                  as nro_remito
		  ,items.segment1                           as cod_producto
	    ,l.description                            as des_producto
      --,sum(nvl(l.quantity_invoiced,0)+Nvl(l.quantity_credited,0))      as cantidad                                  leo 09/09/2009
      ,Sum(Nvl(decode(nvl(ty.type,'INV'),'CM',(abs(l.quantity_credited)*-1),l.quantity_invoiced),0))  as cantidad  -- leo 09/09/2009
      ,Round(sum(nvl(l.extended_amount,0) * nvl(h.exchange_rate,1)),2) as pesos
      ,Round(sum(decode(nvl(h.invoice_currency_code,'PES'),'PES', (nvl(l.extended_amount,0)/nvl(c.conversion_rate,1)), nvl(l.extended_amount,0))),2) as dolares
from   ra_customer_trx           h   left outer join ra_terms_lines   plazo on nvl(h.term_id,-1) = plazo.term_id
                                     left outer join gl_daily_rates_v c     on trunc(c.conversion_date)= trunc(h.trx_date) and c.from_currency='USD' and c.to_currency='PES' and c.user_conversion_type='Corporate'
      ,ra_customer_trx_lines     l
      ,ra_cust_trx_types         ty        -- leo 09/09/2009
      ,mtl_system_items          items
      ,ic_item_mst_b             iimb
      ,gmi_item_categories       gic
      ,mtl_category_sets_tl      mcs
      ,mtl_categories_b_kfv      mcbk
      ,bolinf.xx_ar_rep_ventas   aux
 	  ,fnd_flex_value_sets       f
  	  ,fnd_flex_values_vl        v
      ,fnd_flex_value_sets       f2
      ,fnd_flex_values_vl        v2
      , XX_RA_CUSTOMERS_BILL_TO   CLI
where h.complete_flag             = 'Y'
      and h.bill_to_site_use_id   = CLI.site_use_id
      and h.customer_trx_id       = l.customer_trx_id
      and l.line_type             = 'LINE'
      and h.cust_trx_type_id      = ty.cust_trx_type_id         -- leo 09/09/2009
      and l.inventory_item_id     = items.inventory_item_id
      and l.warehouse_id          = items.organization_id
      and items.segment1          = iimb.item_no
      and gic.item_id             = iimb.item_id
      and mcs.category_set_id     = gic.category_set_id
      and mcs.language            = 'ESA'
      and gic.category_id         = mcbk.category_id
      and mcs.category_set_name   = 'XX_INV_VENTAS'
      and mcbk.concatenated_segments not in ('N/A.N/A','N/A')
      and mcbk.segment1           = v.flex_value
      and f.flex_value_set_name   = 'XX_INV_LINEA_NEGOCIO'
 	    and f.flex_value_set_id     = v.flex_value_set_id
		  and f2.flex_value_set_name  = 'XX_INV_TIPO_PRODUCTO'
	  	and f2.flex_value_set_id    = v2.flex_value_set_id
  		and v2.flex_value           = mcbk.segment2
      and trunc(h.trx_date)       >= nvl(p_fecha_desde,trunc(h.trx_date))
      and trunc(h.trx_date)       <= nvl(p_fecha_hasta,trunc(h.trx_date))
      and l.customer_trx_line_id  = aux.customer_trx_line_id
		  and upper(items.segment1)   >= upper(nvl(p_articulo_desde,items.segment1))
 		  and upper(items.segment1)   <= upper(nvl(p_articulo_hasta,items.segment1))
      and cli.customer_id         =  nvl(p_cliente,cli.customer_id)
group by
       decode(p_orden,'C',CLI.location,'F',to_char(trunc(h.trx_date),'YYYYMMDD'),'P',items.segment1)
      ,decode(p_orden,'C',CLI.location||'  '||cli.customer_name,'F',to_char(trunc(h.trx_date),'DD/MM/YYYY'),'P',items.segment1||'  '||l.description)
      ,aux.unidad_negocio
      ,v.description
      ,v2.description
      ,CLI.location
	    ,cli.customer_name
	 	  ,h.trx_number
		  ,trunc(h.trx_date)
      ,nvl(waybill_number,' ')
		  ,items.segment1
	    ,l.description
      ,nvl(ty.type,'INV'); */
select
       decode(p_orden,'C',CLI.location,'F',to_char(trunc(h.trx_date),'YYYYMMDD'),'P',items.segment1)                                                 as orden
      ,decode(p_orden,'C',CLI.location||'  '||cli.customer_name,'F',to_char(trunc(h.trx_date),'DD/MM/YYYY'),'P',items.segment1||'  '||l.description) as print_orden
      ,aux.unidad_negocio                       as unidad_negocio
  	  ,v.description                            as clasificacion
      ,v2.description                           as sub_clasificacion
  	  ,CLI.location                            as sucursal_cliente
	    ,CLI.location||' '||cli.customer_name    as nombre_cliente
		  ,h.trx_number                             as nro_factura
		  ,trunc(h.trx_date)                        as fecha_factura
		  ,nvl(waybill_number,' ')                  as nro_remito
		  ,items.segment1                           as cod_producto
	    ,l.description                            as des_producto
      --,sum(nvl(l.quantity_invoiced,0)+Nvl(l.quantity_credited,0))      as cantidad                                  leo 09/09/2009
      ,Sum(Nvl(decode(nvl(ty.type,'INV'),'CM',(abs(l.quantity_credited)*-1),l.quantity_invoiced),0))  as cantidad  -- leo 09/09/2009
      ,Round(sum(nvl(l.extended_amount,0) * nvl(h.exchange_rate,1)),2) as pesos
      ,Round(sum(decode(nvl(h.invoice_currency_code,'PES'),'PES', (nvl(l.extended_amount,0)/nvl(c.conversion_rate,1)), nvl(l.extended_amount,0))),2) as dolares
from   ra_customer_trx           h   left outer join ra_terms_lines   plazo on nvl(h.term_id,-1) = plazo.term_id
                                     left outer join gl_daily_rates_v c     on trunc(c.conversion_date)= trunc(h.trx_date) and c.from_currency='USD' and c.to_currency='PES' and c.user_conversion_type='Corporate'
       ,ra_customer_trx_lines     l
       ,ra_cust_trx_types         ty        -- leo 09/09/2009
       ,mtl_system_items          items
       /* R12
       ,ic_item_mst_b             iimb
       ,gmi_item_categories       gic
       ,mtl_category_sets_tl      mcs
       ,mtl_categories_b_kfv      mcbk */
       ,mtl_item_categories_v     cat
       ,bolinf.xx_ar_rep_ventas   aux
    	 ,fnd_flex_value_sets       f
  	   ,fnd_flex_values_vl        v
       ,fnd_flex_value_sets       f2
       ,fnd_flex_values_vl        v2
       , XX_RA_CUSTOMERS_BILL_TO  CLI
where h.complete_flag             = 'Y'
      and h.bill_to_site_use_id   = CLI.site_use_id
      and h.customer_trx_id       = l.customer_trx_id
      and l.line_type             = 'LINE'
      and h.cust_trx_type_id      = ty.cust_trx_type_id         -- leo 09/09/2009
      and l.inventory_item_id     = items.inventory_item_id
      and l.warehouse_id          = items.organization_id
      /* R12
      and items.segment1          = iimb.item_no
      and gic.item_id             = iimb.item_id
      and mcs.category_set_id     = gic.category_set_id
      and mcs.language            = 'ESA'
      and gic.category_id         = mcbk.category_id
      and mcs.category_set_name   = 'XX_INV_VENTAS'
      and mcbk.concatenated_segments not in ('N/A.N/A','N/A')
      and mcbk.segment1           = v.flex_value
      and f.flex_value_set_name   = 'XX_INV_LINEA_NEGOCIO'
      and f.flex_value_set_id     = v.flex_value_set_id */
      and items.inventory_item_id = cat.inventory_item_id
      and items.organization_id   = cat.organization_id
      and cat.category_set_name   = 'XX_INV_VENTAS'
      and cat.category_concat_segs not in ('N/A.N/A','N/A')
      and cat.segment1            = v.flex_value
      and f.flex_value_set_name   = 'XX_INV_LINEA_NEGOCIO'
      and f.flex_value_set_id     = v.flex_value_set_id
      --R12 and v2.flex_value           = mcbk.segment2
      and cat.segment2            = v2.flex_value
		  and f2.flex_value_set_name  = 'XX_INV_TIPO_PRODUCTO'
	  	and f2.flex_value_set_id    = v2.flex_value_set_id
      and trunc(h.trx_date)       >= nvl(p_fecha_desde,trunc(h.trx_date))
      and trunc(h.trx_date)       <= nvl(p_fecha_hasta,trunc(h.trx_date))
      and l.customer_trx_line_id  = aux.customer_trx_line_id
		  and upper(items.segment1)   >= upper(nvl(p_articulo_desde,items.segment1))
 		  and upper(items.segment1)   <= upper(nvl(p_articulo_hasta,items.segment1))
      and cli.customer_id         =  nvl(p_cliente,cli.customer_id)
group by
       decode(p_orden,'C',CLI.location,'F',to_char(trunc(h.trx_date),'YYYYMMDD'),'P',items.segment1)
      ,decode(p_orden,'C',CLI.location||'  '||cli.customer_name,'F',to_char(trunc(h.trx_date),'DD/MM/YYYY'),'P',items.segment1||'  '||l.description)
      ,aux.unidad_negocio
      ,v.description
      ,v2.description
      ,CLI.location
	    ,cli.customer_name
	 	  ,h.trx_number
		  ,trunc(h.trx_date)
      ,nvl(waybill_number,' ')
		  ,items.segment1
	    ,l.description
      ,nvl(ty.type,'INV');

BEGIN
    DELETE FROM BOLINF.XX_AR_VENTAS_CATEGORIA;
    FOR x IN xx_cursor_lineas_categoria(P_FECHA_DESDE, P_FECHA_HASTA, P_UNIDAD_DE_NEGOCIO, P_ORDEN, P_ARTICULO_DESDE, P_ARTICULO_HASTA, P_CLIENTE)
    LOOP
      INSERT INTO  BOLINF.XX_AR_VENTAS_CATEGORIA
      ( orden
       ,print_orden
       ,unidad_negocio
  	   ,clasificacion
       ,sub_clasificacion
  	   ,sucursal_cliente
	     ,nombre_cliente
		   ,nro_factura
		   ,fecha_factura
		   ,nro_remito
		   ,cod_producto
	     ,des_producto
       ,cantidad
       ,pesos
       ,dolares)
      VALUES
      ( x.ORDEN
       ,x.PRINT_ORDEN
       ,x.UNIDAD_NEGOCIO
       ,x.CLASIFICACION
       ,x.SUB_CLASIFICACION
       ,x.SUCURSAL_CLIENTE
       ,x.NOMBRE_CLIENTE
       ,x.NRO_FACTURA
       ,x.FECHA_FACTURA
       ,x.NRO_REMITO
       ,x.COD_PRODUCTO
       ,x.DES_PRODUCTO
       ,x.CANTIDAD
       ,x.PESOS
       ,x.DOLARES);
    END LOOP;
    RETURN;
  EXCEPTION
    WHEN others THEN
      RETURN;
END;



/*=========================================================================+
| GEN_TABLA_ITEM_NEGOCIO                                                   |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_item_negocio (P_FECHA_DESDE    IN DATE,
                                  P_FECHA_HASTA    IN DATE,
                                  P_UNIDAD_NEGOCIO IN VARCHAR)

IS CURSOR xx_cursor_item_negocio(P_FECHA_DESDE DATE, P_FECHA_HASTA DATE, P_UNIDAD_NEGOCIO VARCHAR) is
    select distinct a.segment1                as item
   	               ,mcbk.concatenated_segments  as unidad_negocio
    from
          --ic_item_mst_b            iimb -- R12
          -- ,gmi_item_categories      gic  -- R12
          MTL_ITEM_CATEGORIES       gic
          ,mtl_category_sets_tl     mcs
          ,mtl_categories_b_kfv     mcbk
          ,mtl_system_items_fvl     a
          ,ra_customer_trx_lines    b
          ,ra_customer_trx          c
          --, XX_RA_CUSTOMERS_BILL_TO CC
          ,ra_cust_trx_types        f
          ,hr_organization_units    g
    where  1 = 1
            --  a.segment1              = iimb.item_no
--          and b.warehouse_id          = a.organization_id
          --and gic.item_id             = iimb.item_id
          and gic.inventory_item_id   = a.inventory_item_id
          and mcs.category_set_id     = gic.category_set_id
          -- and gic.item_id             = iimb.item_id
          and mcs.category_set_id     = gic.category_set_id
          and mcs.language            = 'ESA'
          and gic.category_id         = mcbk.category_id(+)
          and mcs.category_set_name   = 'XX_INV_UNI_NEGOCIO'
          and mcbk.concatenated_segments not in ('N/A.N/A','N/A')
          and a.organization_id = 101
          and a.inventory_item_id = b.inventory_item_id
          and b.customer_trx_id = c.customer_trx_id
          --and c.bill_to_site_use_id = CC.site_use_id
          and c.cust_trx_type_id = f.cust_trx_type_id
          and b.warehouse_id = g.organization_id
          and c.trx_date >= P_FECHA_DESDE           -- sacado el Trunc por persoglia team
          and c.trx_date <= P_FECHA_HASTA           -- sacado el trunc por persoglia team
          AND Upper(mcbk.concatenated_segments) = Upper(Nvl(P_UNIDAD_NEGOCIO,mcbk.concatenated_segments))
    order by  a.segment1;

BEGIN
    DELETE FROM BOLINF.XX_AR_ITEM_NEGOCIO;
    FOR x IN xx_cursor_item_negocio(P_FECHA_DESDE, P_FECHA_HASTA, P_UNIDAD_NEGOCIO)
    LOOP
      INSERT INTO  BOLINF.XX_AR_ITEM_NEGOCIO
      ( ITEM
       ,UNIDAD_NEGOCIO)
      VALUES
      ( X.ITEM
       ,X.UNIDAD_NEGOCIO);
    END LOOP;
    RETURN;
  EXCEPTION
    WHEN others THEN
      RETURN;
END;

END;  -- package
/