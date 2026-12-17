/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 18_imp_facturas_sircip.sql ***
   SIRCIP - VICENTIN - PASO 35b: BOLINF.XX_AR_IMP_FACTURAS_PK con leyenda SIRCIP en la impresion
   (reporte XXARXNPX "XX AR Impresion de Comprobantes - Modif Precios - XML").
   Cambio: en gen_tabla_ot_imp y gen_tabla_ot_imp_remito (bloque orden 2, percepciones no IVA)
   label_percepcion = apps.xx_sircip_pkg.leyenda(...) cuando la categoria es TOPSI.
   El resto de las percepciones queda igual (meaning del lookup + tasa).
   Cambio 30/10/2026: gen_tabla carga direccion_cliente_ship (direccion de envio: calle, ciudad - provincia),
   igual que Buyanor (antes NULL).
   Requiere: paso 3 (xx_sircip_pkg.leyenda + GRANT EXECUTE a BOLINF).
   *** CORRER SOLO DESPUES DE QUE CLAUDE COMPARE el backup del 17 (PROD) contra TEST: este body se armo con el fuente de TEST. ***
   Rollback: ejecutar salidas\PROD\bkp_xx_ar_imp_facturas_pk_body.sql (paso 17) como BOLINF.
   Correr con F5 en TOAD (como APPS o BOLINF).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso35b_imp_facturas_sircip.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso35b_imp_facturas_sircip.txt

PROMPT >>> 1. Body BOLINF.XX_AR_IMP_FACTURAS_PK
CREATE OR REPLACE PACKAGE BODY bolinf.xx_ar_imp_facturas_pk AS

 /*=========================================================================+
 | BUSCAR_OC                                                                |
 | Description: Busca la OC relacionados a la fc                            |
 +=========================================================================*/
 FUNCTION buscar_oc(p_customer_trx_id IN NUMBER) RETURN CHAR
 IS
    v_oc VARCHAR2(50);

 BEGIN
    SELECT  DISTINCT  ooh.cust_po_number
      INTO  v_oc
      FROM  OE_ORDER_HEADERS             ooh,
            OE_ORDER_LINES               ool,
            RA_CUSTOMER_TRX_LINES        ctl,
            RA_CUSTOMER_TRX              cth
     WHERE  ctl.customer_trx_id    = cth.customer_trx_id
       AND  ool.header_id          = ooh.header_id
       AND  ool.LINE_ID            = Nvl(ctl.INTERFACE_LINE_ATTRIBUTE6,0)
       AND  ctl.CUSTOMER_TRX_ID    = p_customer_trx_id;

    RETURN(v_oc);

 EXCEPTION
      WHEN TOO_MANY_ROWS THEN
        RETURN('Varios');
      WHEN NO_DATA_FOUND THEN
        RETURN('');
      WHEN OTHERS THEN
        RETURN('.');

 END;


 /*=========================================================================+
 | BUSCAR_REMITOS                                                           |
 | Description                                                              |
 |    Busca todos los remitos relacionados a la fc                          |
 | Parameters                                                               |
 +=========================================================================*/
 FUNCTION buscar_remitos(p_customer_trx_id IN NUMBER) RETURN CHAR
 IS
    v_remito VARCHAR2 (5000);
    v_remito_sot VARCHAR2 (5000);
    v_tipo_comp VARCHAR2(5000);
	  v_desc_comp  VARCHAR2(5000);

    CURSOR remitos(p_customer_trx_id number) IS
/*      SELECT DISTINCT 'Remito: '||nvl(waybill,'')||'   Fecha:'||to_char(trunc(confirm_date),'DD/MM/YYYY')	as numero
    		FROM  ra_customer_trx_lines l
		      	  ,wsh_new_deliveries    w
     	  WHERE l.customer_trx_id = p_customer_trx_id
			        AND l.interface_line_attribute3 = w.name;*/
    SELECT  DISTINCT 'Remito: '||Nvl(wnd.waybill,'')||'   Fecha:'||to_char(trunc(wts.actual_departure_date),'DD/MM/YYYY')	as numero
    FROM
       BOLINF.WSH_TRIP_STOPS               WTS,
       BOLINF.WSH_DELIVERY_DETAILS         WDD,
       BOLINF.WSH_DELIVERY_ASSIGNMENTS     WDA,
       BOLINF.WSH_DELIVERY_LEGS            WDL,
       BOLINF.WSH_NEW_DELIVERIES           WND,
       OE_ORDER_LINES               OL,
       RA_CUSTOMER_TRX_LINES        L
    WHERE
         WDA.DELIVERY_ID              =  WND.DELIVERY_ID
         AND   WDA.DELIVERY_ID        =  WDL.DELIVERY_ID
         AND   WDL.PICK_UP_STOP_ID    =  WTS.STOP_ID
         AND   WTS.STOP_LOCATION_ID   =  WDD.SHIP_FROM_LOCATION_ID
         AND   WDD.DELIVERY_DETAIL_ID =  WDA.DELIVERY_DETAIL_ID
         AND   WDD.SOURCE_HEADER_ID   =  OL.HEADER_ID
         AND   WDD.SOURCE_LINE_ID     =  OL.LINE_ID
         AND   OL.LINE_ID             =  NVL(L.INTERFACE_LINE_ATTRIBUTE6,0)
         AND   L.CUSTOMER_TRX_ID      = p_customer_trx_id;

    CURSOR remitos_sot(p_customer_trx_id number) IS
    SELECT DISTINCT SUBSTR(Nvl(wnd.waybill,''),8,8) as numero
    FROM
       BOLINF.WSH_TRIP_STOPS               WTS,
       BOLINF.WSH_DELIVERY_DETAILS         WDD,
       BOLINF.WSH_DELIVERY_ASSIGNMENTS     WDA,
       BOLINF.WSH_DELIVERY_LEGS            WDL,
       BOLINF.WSH_NEW_DELIVERIES           WND,
       OE_ORDER_LINES               OL,
       RA_CUSTOMER_TRX_LINES        L
    WHERE
         WDA.DELIVERY_ID              =  WND.DELIVERY_ID
         AND   WDA.DELIVERY_ID        =  WDL.DELIVERY_ID
         AND   WDL.PICK_UP_STOP_ID    =  WTS.STOP_ID
         AND   WTS.STOP_LOCATION_ID   =  WDD.SHIP_FROM_LOCATION_ID
         AND   WDD.DELIVERY_DETAIL_ID =  WDA.DELIVERY_DETAIL_ID
         AND   WDD.SOURCE_HEADER_ID   =  OL.HEADER_ID
         AND   WDD.SOURCE_LINE_ID     =  OL.LINE_ID
         AND   OL.LINE_ID             =  NVL(L.INTERFACE_LINE_ATTRIBUTE6,0)
         AND   L.CUSTOMER_TRX_ID      = p_customer_trx_id;

    CURSOR remitos_lines_trx(p_customer_trx_id number) IS
    SELECT  attribute12
    FROM    ra_customer_trx_lines
    WHERE   customer_trx_id = p_customer_trx_id
            AND attribute12 IS NOT NULL;

 BEGIN

    v_remito:=NULL;
    v_remito_sot:=NULL;
    IF fnd_profile.value('ORG_ID')= 1717 THEN     -- para los comprobantes de SOTANO en lugar de imprimir el nro de remito imprimir el lugar de entrega de la mercaderia

      FOR x IN remitos_sot(p_customer_trx_id)
      LOOP
        v_remito := v_remito||To_Char(To_Number(x.numero))||' ';
      END LOOP;

      BEGIN
          SELECT
            'ENTREGA: '||
            decode(nvl(hzl.address1,'x'),'x','',hzl.address1) ||
            decode(nvl(hzl.postal_code,'x'),'x','','  ('||hzl.postal_code||')') ||
            decode(nvl(hzl.city,'x'),'x','','  '||hzl.city) ||
            decode(nvl(hzl.province,'x'),'x','',' - '||hzl.province)
          INTO
            v_remito_sot
          FROM
            ra_customer_trx_all rct,
            hz_cust_accounts hca,
            hz_cust_acct_sites_all hcas,   -- left outer join hz_party_sites hzps on hcas.party_site_id=hzps.party_site_id    left outer join hz_locations hzl on hzps.location_id=hzl.location_id,
            hz_cust_site_uses_all hcsu,
            hz_parties hzp,
            hz_party_sites hzps,
            hz_locations hzl
          WHERE 1=1
            AND rct.ship_to_site_use_id = hcsu.site_use_id
            AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
            AND hcas.cust_account_id = hca.cust_account_id
            AND hca.party_id = hzp.party_id
            AND hcas.party_site_id = hzps.party_site_id
            AND hzps.location_id = hzl.location_id
            AND rct.customer_trx_id = p_customer_trx_id;
      EXCEPTION WHEN OTHERS THEN
          v_remito_sot:=NULL;
      END;
      v_remito:=Nvl(v_remito,'')||' '||Nvl(v_remito_sot,'');
    END IF;

    IF v_remito IS NOT NULL THEN
      RETURN(v_remito);
    END IF;

    begin
  			SELECT ty.name,
			         ty.description
		  	INTO   v_tipo_comp,
	  		       v_desc_comp
  			FROM   ra_customer_trx_all t,
      	       ra_cust_trx_types_all ty
			  WHERE  t.cust_trx_type_id=ty.cust_trx_type_id
		  				 and (ty.name='ND DIF CBIO' or ty.name='NC DIF CBIO')
    	         and t.customer_trx_id=p_customer_trx_id;
  	exception when others then
			  	v_tipo_comp:=null;
		  	  v_desc_comp:=null;
	  end;
  	if v_tipo_comp is not null then
	  	return(v_desc_comp);
  	end if;


    v_remito:=NULL;
    FOR x IN remitos(p_customer_trx_id)
    LOOP
      v_remito := v_remito||x.numero||' ';
    END LOOP;

    IF v_remito IS NULL THEN
        FOR y IN remitos_lines_trx(p_customer_trx_id)
        LOOP
          v_remito := v_remito||y.attribute12||' ';
        END LOOP;

        IF v_remito IS NULL THEN
           BEGIN
             SELECT INTERFACE_HEADER_ATTRIBUTE4
             INTO   v_remito
             FROM   ra_customer_trx
             WHERE  customer_trx_id = p_customer_trx_id;
           EXCEPTION
             WHEN OTHERS THEN v_remito:=NULL;
           END;
           IF v_remito IS NOT NULL AND v_remito<>'0' THEN RETURN('Remito: '||v_remito);
           ELSE -- aqui levanta el nro de factura asociado a una NC, pedido por BUYANOR
              BEGIN
                SELECT   'Factura: '||trx_number
                INTO     v_remito
                FROM     ra_customer_trx
                WHERE    customer_trx_id = (SELECT previous_customer_trx_id FROM ra_customer_trx WHERE customer_trx_id=p_customer_trx_id);
              EXCEPTION WHEN OTHERS THEN
                RETURN('Remito:');
              END;
              RETURN(v_remito);
           END IF;
           --RETURN('Remito: '||v_remito);
           --RETURN('Remito: ');
        ELSE
           RETURN('Remito: '||v_remito);
        END IF;
    ELSE
        RETURN(v_remito);
    END IF;
 END;

/*=========================================================================+
| BUSCAR LINEAS EXENTAS                                                    |
| Description                                                              |
|    Busca todos lineas con iva exento                                     |
| Parameters                                                               |
+=========================================================================*/
 FUNCTION buscar_lineas_exentas(p_line_id IN NUMBER) RETURN number
 IS
    v_tax_code number;
 BEGIN
    BEGIN
      SELECT 1
      INTO v_tax_code
      FROM   RA_CUSTOMER_TRX_LINES L
	          ,AR_VAT_TAX T
      WHERE  L.LINK_TO_CUST_TRX_LINE_ID = P_LINE_ID
	           AND L.VAT_TAX_ID           = T.VAT_TAX_ID
	           AND T.TAX_CODE LIKE 'IVA 0%';
    EXCEPTION
      WHEN OTHERS THEN
        v_tax_code:=0;
    END;
    RETURN(v_tax_code);
 END;

FUNCTION get_desc_trx_typy (p_attribute7  IN   ra_customer_trx_all.attribute1%TYPE
                           ,p_tipo        IN   VARCHAR2)
RETURN VARCHAR2
IS
     v_meaning      VARCHAR2(150);
BEGIN
  IF p_tipo = 'OM' THEN
    SELECT description INTO v_meaning
    FROM   fnd_flex_values_vl
    WHERE  (('' IS NULL) OR (structured_hierarchy_level IN (SELECT hierarchy_id
                                                            FROM fnd_flex_hierarchies_vl h
                                                            WHERE  h.flex_value_set_id IN (SELECT flex_value_set_id
                                                                                           FROM   fnd_flex_value_sets
                                                                                           WHERE  flex_value_set_name = 'XX_AP_TIPO_DOC_VENTAS_RG3685')
                                                                                           AND h.hierarchy_name LIKE '')))
    AND   flex_value_set_id IN (SELECT flex_value_set_id
                                FROM   fnd_flex_value_sets
                                WHERE  flex_value_set_name = 'XX_AP_TIPO_DOC_VENTAS_RG3685')
    AND   flex_value = p_attribute7;
  ELSE
    SELECT description INTO v_meaning
    FROM   fnd_flex_values_vl
    WHERE  (('' IS NULL) OR (structured_hierarchy_level IN (SELECT hierarchy_id
                                                          FROM   fnd_flex_hierarchies_vl h
                                                          WHERE  h.flex_value_set_id IN (SELECT flex_value_set_id
                                                                                          FROM   fnd_flex_value_sets
                                                                                          WHERE  flex_value_set_name = 'XX_AR_RG4540_TIPO_DOC')
                                                          AND h.hierarchy_name LIKE '' ) ) )
    AND   flex_value_set_id IN (SELECT flex_value_set_id
                              FROM   fnd_flex_value_sets
                              WHERE  flex_value_set_name = 'XX_AR_RG4540_TIPO_DOC')
    AND   flex_value = p_attribute7;

  END IF;

RETURN v_meaning;
END get_desc_trx_typy;


FUNCTION get_xx4540_om_value(p_interface IN  ra_customer_trx_all.interface_header_attribute6%TYPE)
RETURN VARCHAR2
IS
    v_xx4540        VARCHAR2(150);
    v_attrib18      VARCHAR2(150);
BEGIN

    -- Chequeo que tengo algo en el Attribute18 (Referencia) del Pedido de Venta
    SELECT oh.attribute18 INTO v_attrib18
    FROM   oe_order_lines ol, oe_order_headers oh
    WHERE  ol.header_id = oh.header_id
    AND ol.line_id  = TO_NUMBER(p_interface);

    IF v_attrib18 IS NOT NULL THEN
      RETURN v_attrib18;
    ELSE
      SELECT get_desc_trx_typy (rtt.attribute7,'OM')||' '||SUBSTR(rcta.trx_number, 3, 4)||SUBSTR(rcta.trx_number, 8, 8)
      INTO   v_xx4540
      FROM   ra_customer_trx_all   rcta
            ,ra_cust_trx_types_all rtt
      WHERE  rcta.org_id           = FND_PROFILE.VALUE('ORG_ID')
      AND    rcta.cust_trx_type_id =  rtt.cust_trx_type_id
      AND    rcta.customer_trx_id IN(SELECT ractl.customer_trx_id
                                   FROM   ra_customer_trx_lines ractl
                                   WHERE ractl.customer_trx_line_id  IN (SELECT reference_customer_trx_line_id
                                                                         FROM   oe_order_lines
                                                                         WHERE  line_id  = TO_NUMBER(p_interface)));
      RETURN v_xx4540;
   END IF;
END get_xx4540_om_value;

/*=========================================================================+
| GEN_TABLA                                                                |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla ( p_invoice_num_from   IN VARCHAR,
                      p_invoice_num_to     IN VARCHAR,
                      p_date_from          IN DATE,
                      p_date_to            IN DATE,
                      p_batch_source       IN NUMBER,
                      p_cantidad_copias    IN NUMBER,
                      p_impresion_nd_nc    IN VARCHAR,
                      p_base_currency_code IN VARCHAR)

IS CURSOR xx_cursor_cabecera(p_invoice_num_from IN VARCHAR, p_invoice_num_to IN VARCHAR, p_date_from IN DATE, p_date_to IN DATE, p_batch_source IN NUMBER, p_cantidad_copias IN NUMBER, p_impresion_nd_nc IN VARCHAR, p_base_currency_code IN VARCHAR)
  IS
/*    R12
        SELECT   rct.trx_number                                           trx_number
                ,SUBSTR(rct.trx_number, 3 )                               trx_number_dsp
                ,SUBSTR (rct.trx_number, 1, 1)                            letra_factura
                ,nvl(sitebill.location, rcbill.customer_number)           location
                ,rcbill.customer_number                                   customer_number
                ,SUBSTR (rcbill.jgzz_fiscal_code, 1, 2)
                         || '-'|| SUBSTR (rcbill.jgzz_fiscal_code, 3, 8)
                         || '-'||rcbill.global_attribute12                cuit_cliente
               ,rabill.global_attribute8                                  condicion_iva
               ,rcbill.customer_name                                      cliente_bill
               ,RTRIM (rabill.address1)                                   direccion_cliente_bill1
               ,RTRIM (rabill.address2)                                   direccion_cliente_bill2
               ,RTRIM (rabill.address3)                                   direccion_cliente_bill3
               ,RTRIM (raship.address1)
                         || ' '|| RTRIM (raship.address2)
                         || ' '|| RTRIM (raship.address3)                 direccion_cliente_ship
               ,rabill.city|| ' - ' || rabill.province
                         || ' '   || ft.territory_short_name              loc_prov_cliente_bill
               ,rabill.state                                              estado_cliente_bill
               ,rabill.postal_code                                        cp_cliente_bill
               ,DECODE (types.type,'INV', rt.NAME,' ')                    cond_vta
               ,rct.trx_number|| ' '
                              ||DECODE (TYPES.TYPE
                                 ,'INV', 'FACTURA'
                                 ,'CM', 'NOTA DE CREDITO'
                                 ,'DM', 'NOTA DE DEBITO'
                                 ,' ')                                    tipo_comprob
              ,rct.trx_date                                               fecha
              ,rct.customer_trx_id                                        customer_trx_id
              ,rct.invoice_currency_code                                  moneda_prov
              ,1 AS                                                       tasa
              -- 01-03-2010 Incorporo el calculo de la tasa
              --,1 AS                                                       tasa2
              ,DECODE (rct.invoice_currency_code, p_base_currency_code, 1, rct.exchange_rate*100) tasa2
              ,rct.purchase_order                                         orden_compra
              ,rct.primary_salesrep_id                                    primary_salesrep_id
              ,rct.interface_header_attribute1                            nro_pedido
              ,rct.term_due_date                                          fecha_vto
              ,rt.description                                             term
              ,rbs.batch_source_type                                      ac_batch_source_type
              ,rct.exchange_rate
              ,rabill.address_id
              ,fc.description                                              currency_code_descrip
              ,flv.description                                             copia
              ,hca_dfv.XX_AR_NRO_INCR_IIBB                                 ingresos_brutos
              ,rbs.global_attribute8                                       cai_number
              ,TO_CHAR(fnd_date.canonical_to_date(rbs.global_Attribute9), 'DD/MM/RR')         cai_due_date
---------------------------------------------- 28/03/2011  CAE
              ,nvl(rbs.global_attribute20,'x')                             cae_config
              ,rct.global_attribute17                                      cae_number
--              ,TO_CHAR(fnd_date.canonical_to_date(rct.global_Attribute18), 'DD/MM/RR')        cae_due_date
              ,Decode(nvl(rbs.global_attribute20,'x'), 'x', NULL, TO_CHAR(fnd_date.canonical_to_date(rct.global_Attribute18), 'DD/MM/RR'))  cae_due_date
----------------------------------------------
              ,DECODE(rbs.batch_source_type,'INV',rbs.global_attribute1,rbs.batch_source_id)  source_id
              ,fc.symbol                                                   currency_symbol
              ,DECODE(types.type
                         ,'DM', 'NOTA DE DEBITO'
                         ,'CM', 'NOTA DE CREDITO'
                         , NULL )                                          Tipo_Transaccion
              ,rbs.batch_source_type                                       Tipo_Origen
              ,substr(bolinf.xx_ar_barcode_pk.get_num_bar_code(rbs.batch_source_id, types.cust_trx_type_id, rct.customer_trx_id),1,40)   codigo_de_barras
              ,decode(rct.invoice_currency_code,'PES','$','U$S')           Simbolo
              ,types.type                                                  tipo
              ,types.attribute1                                            tipo_comp
              ,nvl(rct.ct_reference,' ')                                   contrato
              ,bolinf.xx_ar_imp_facturas_pk.buscar_remitos(rct.customer_trx_id) remito
              ,nvl(vend.name,' ')                                          vendedor
              ,nvl(rbs.attribute1,'x')                                     direccion_asociada
              ,rbs.attribute2                                              fecha_inicio_activ
              ,rbs.attribute2                                              attribute2
              ,flv.lookup_code                                             orden
        FROM
               ra_batch_sources               rbs
              ,ra_addresses                   rabill
              ,ra_addresses                   raship
              ,ra_customers                   rcbill
              ,ra_customers                   rcship
              ,ra_terms                       rt
              ,ra_customer_trx                rct
              ,ra_cust_trx_types              types
              ,hz_cust_site_uses              sitebill   --,ra_site_uses                   sitebill  R12
              ,hz_cust_site_uses              siteship   --,ra_site_uses                   siteship  R12
              ,ar_phones_v                    apv
              ,fnd_currencies_vl              fc
              ,fnd_territories_vl             ft
              ,fnd_lookup_values_vl           flv
              ,hz_cust_accounts_dfv           hca_dfv
              ,hz_cust_Accounts               hca
              ,ra_salesreps                   vend
        WHERE
              rbs.batch_source_id                  = rct.batch_source_id
              AND      rct.complete_flag           = 'Y'
              AND      rct.bill_to_site_use_id     = sitebill.site_use_id
              AND      rct.ship_to_site_use_id     = siteship.site_use_id(+)
              AND      rabill.address_id           = sitebill.address_id
              AND      raship.address_id(+)        = siteship.address_id
              AND      rcbill.customer_id          = rct.bill_to_customer_id
              AND      rcship.customer_id(+)       = rct.ship_to_customer_id
              AND      rct.cust_trx_type_id        = TYPES.cust_trx_type_id
              AND      rabill.status               = 'A'
              AND      rt.term_id(+)               = rct.term_id
              AND      fc.currency_code            = rct.invoice_currency_code
              AND      hca.ROWID                   = hca_dfv.row_id
              AND      hca.cust_account_id         = rcbill.customer_id
              AND      apv.owner_table_name (+)    = 'HZ_PARTY_SITES'
              AND      apv.owner_table_id(+)       = rabill.party_site_id
              AND      apv.primary_flag(+)         = 'Y'
              AND      apv.phone_type(+)           = 'GEN'
              AND      apv.status(+)               = 'A'
              AND      ft.territory_code           = rabill.country (+)
              AND      rct.primary_salesrep_id     = vend.salesrep_id (+)
              AND      rct.trx_number              BETWEEN NVL(p_invoice_num_from, rct.trx_number) AND NVL(p_invoice_num_to, rct.trx_number)
              AND      rct.trx_date                BETWEEN NVL(p_date_from, rct.trx_date) AND NVL (p_date_to, rct.trx_date)
              AND      rct.batch_source_id         = NVL (p_batch_source, rct.batch_source_id)
              AND      flv.lookup_type             = 'XX_AR_TRANSACTION_COPIES'
              --------------------------------------------------------------------------------------------
              --AND      flv.lookup_code             <=NVL(p_cantidad_copias, 3)
              AND      flv.lookup_code             <=NVL(p_cantidad_copias, Nvl(rbs.attribute3,2))
              --------------------------------------------------------------------------------------------
              AND      types.type                  = p_impresion_nd_nc
              ---------------------------------------------- 28/03/2011  CAE
              AND      rct.global_attribute17      IS NOT NULL
              AND      rct.global_attribute18      IS NOT NULL;
              ----------------------------------------------
*/
        SELECT   rct.trx_number                                          trx_number
                ,SUBSTR(rct.trx_number, 3 )                            trx_number_dsp
                ,SUBSTR (rct.trx_number, 1, 1)                        letra_factura
                ,sitebill.location                                               location                      --                ,nvl(sitebill.location, rcbill.customer_number)     location
                ,hca.account_number                                      customer_number       --                ,rcbill.customer_number                                   customer_number
                ,substr(hzp.jgzz_fiscal_code, 1, 2)||'-'||substr(hzp.jgzz_fiscal_code, 3, 8)||'-'||hca.global_attribute12                  cuit_cliente--                ,SUBSTR (rcbill.jgzz_fiscal_code, 1, 2)|| '-'|| SUBSTR (rcbill.jgzz_fiscal_code, 3, 8)|| '-'||rcbill.global_attribute12                cuit_cliente
                ,hcas.global_attribute8                                     condicion_iva              --               ,rabill.global_attribute8                                     condicion_iva
                ,hzp.party_name                                              cliente_bill                  --               ,rcbill.customer_name                                      cliente_bill
                ,rtrim(hzl.address1)                                         direccion_cliente_bill1  --               ,RTRIM (rabill.address1)                                   direccion_cliente_bill1
                ,rtrim(hzl.address2)                                         direccion_cliente_bill2  --               ,RTRIM (rabill.address2)                                   direccion_cliente_bill2
                ,rtrim(hzl.address3)                                         direccion_cliente_bill3  --               ,RTRIM (rabill.address3)                                   direccion_cliente_bill3
                -- 30/10/2026: direccion de envio (como Buyanor)
                ,(rtrim(hzl_ship.address1) || ' ' ||
                  rtrim(hzl_ship.address2) || ' ' ||
                  hzl_ship.city||' - '|| hzl_ship.province
                  )                                                               direccion_cliente_ship  --               ,RTRIM (raship.address1)|| ' '|| RTRIM (raship.address2)|| ' '|| RTRIM (raship.address3)     direccion_cliente_ship
                ,hzl.city||' - '|| hzl.province||' '|| ft.territory_short_name     loc_prov_cliente_bill   --               ,rabill.city|| ' - ' || rabill.province|| ' '   || ft.territory_short_name                                        loc_prov_cliente_bill
                ,hzl.state                                                         estado_cliente_bill       --               ,rabill.state                                                      estado_cliente_bill
                ,hzl.postal_code                                               cp_cliente_bill              --               ,rabill.postal_code                                            cp_cliente_bill
                ,DECODE (types.type,'INV', rt.NAME,' ')               cond_vta
                ,rct.trx_number|| ' '||DECODE (TYPES.TYPE,'INV', 'FACTURA','CM', 'NOTA DE CREDITO','DM', 'NOTA DE DEBITO',' ') tipo_comprob
               ,rct.trx_date                                                    fecha
               ,rct.customer_trx_id                                             customer_trx_id
               ,rct.invoice_currency_code                                       moneda_prov
               ,1 AS                                                            tasa
               ,DECODE (rct.invoice_currency_code, p_base_currency_code, 1, rct.exchange_rate*100) tasa2
               --,rct.purchase_order                                            orden_compra              -- Fit0 2023/12
               ,bolinf.xx_ar_imp_facturas_pk.buscar_oc(rct.customer_trx_id)     orden_compra              -- Fit0 2023/12
               ,rct.primary_salesrep_id                                         primary_salesrep_id
               ,rct.interface_header_attribute1                                 nro_pedido
               ,rct.interface_header_attribute2                                 tipo_pedido
               ,CASE WHEN EXISTS
                 (SELECT 1 FROM OE_ORDER_HEADERS_V oh, qp_secu_list_headers_v lp
                  WHERE oh.price_list_id = list_header_id AND (oh.ORDER_NUMBER=rct.interface_header_attribute1)
                  AND (oh.order_type=rct.interface_header_attribute2)
                  AND comments = 'SUBSIDIO') THEN 'Y'
                                             ELSE 'N'
                END                                                     AS subsidio
               ,rct.term_due_date                                          fecha_vto
               ,rt.description                                                  term
               ,rbs.batch_source_type                                    ac_batch_source_type
               ,rct.exchange_rate
              ,hcas.cust_acct_site_id                                    address_id                                             --              ,rabill.address_id
              ,fc.description                                                 currency_code_descrip
              ,flv.description                                                copia
              ,hca_dfv.XX_AR_NRO_INCR_IIBB                      ingresos_brutos
              ,rbs.global_attribute8                                       cai_number
              ,TO_CHAR(fnd_date.canonical_to_date(rbs.global_Attribute9), 'DD/MM/RR')         cai_due_date
---------------------------------------------- 28/03/2011  CAE
              ,nvl(rbs.global_attribute20,'x')                           cae_config
              ,rct.global_attribute17                                      cae_number
              ,Decode(nvl(rbs.global_attribute20,'x'), 'x', NULL, TO_CHAR(fnd_date.canonical_to_date(rct.global_Attribute18), 'DD/MM/RR'))  cae_due_date
----------------------------------------------
              ,DECODE(rbs.batch_source_type,'INV',rbs.global_attribute1,rbs.batch_source_id)  source_id
              ,fc.symbol                                                   currency_symbol
              ,DECODE(types.type,'DM', 'NOTA DE DEBITO','CM', 'NOTA DE CREDITO', NULL ) Tipo_Transaccion              ,rbs.batch_source_type                                       Tipo_Origen
              ,substr(xx_ar_barcode_pk.get_num_bar_code(rbs.batch_source_id, types.cust_trx_type_id, rct.customer_trx_id),1,42)   codigo_de_barras
              --,decode(rct.invoice_currency_code,'PES','$','U$S')           Simbolo
              ,decode(rct.invoice_currency_code,'PES','$','USD','U$S',rct.invoice_currency_code)           Simbolo
              ,types.cust_trx_type_id                                      tipo_id
              ,types.type                                                  tipo
              ,types.attribute1                                            tipo_comp
              ,nvl(rct.ct_reference,' ')                                   contrato
              --,xx_ar_imp_facturas_pk.buscar_remitos(rct.customer_trx_id)   remito
              ,CASE                                                                         -- Nuevo Case para Renopack
                WHEN rct.org_id = 1839 THEN
                  CASE WHEN types.name IN ('FC FRAC','FCE FRAC') THEN 'Remito:'
                  ELSE
                    xx_ar_imp_facturas_pk.buscar_remitos(rct.customer_trx_id)
                  END -- Tipo
               ELSE
                xx_ar_imp_facturas_pk.buscar_remitos(rct.customer_trx_id)
               END remito
              ,nvl(vend.name,' ')                                          vendedor
              ,nvl(rbs.attribute1,'x')                                     direccion_asociada
              ,rbs.attribute2                                              fecha_inicio_activ
              ,rbs.attribute2                                              attribute2
              ,flv.lookup_code                                             orden
              ,CASE
               WHEN rct.attribute_category = 'XXRG4540' THEN
                    CASE
                    WHEN types.type IN ('CM','DM') THEN
                        get_desc_trx_typy(rct.attribute5,NULL)||' '||rct.attribute6||rct.attribute7
                    END
               WHEN (rct.interface_header_context = 'ORDER ENTRY' AND types.type IN ('CM','DM')) THEN
                    get_xx4540_om_value(rct.interface_header_attribute6)
               END   xx4540
               --,NULL xx4540
       FROM
               ra_batch_sources               rbs
              ,hz_cust_site_uses              sitebill     --,ra_site_uses                   sitebill  R12
              ,hz_cust_acct_sites             hcas
              ,hz_cust_accounts               hca
              ,hz_cust_accounts_dfv         hca_dfv
              ,hz_parties                         hzp
              ,hz_party_sites                   hzps
              ,hz_locations                      hzl
              ,fnd_territories_vl               ft
              ,hz_cust_site_uses              siteship   --,ra_site_uses                   siteship  R12
              ,ra_cust_trx_types              types
              ,ra_customer_trx                rct
              ,ra_salesreps                     vend
              ,ra_terms                           rt
              ,fnd_currencies_vl               fc
              ,fnd_lookup_values_vl          flv
              ,hz_cust_acct_sites             hcas_ship
              ,hz_party_sites                 hzps_ship
              ,hz_locations                   hzl_ship
        WHERE
              rbs.batch_source_id                    = rct.batch_source_id
              AND sitebill.cust_acct_site_id        = hcas.cust_acct_site_id
              AND hcas.cust_account_id            = hca.cust_account_id
              AND hca.party_id                         = hzp.party_id
              AND hcas.party_site_id                 = hzps.party_site_id
              AND hzps.location_id                    = hzl.location_id
              AND ft.territory_code                    = hzl.country (+)
              AND hca.ROWID                           = hca_dfv.row_id
              AND siteship.cust_acct_site_id        = hcas_ship.cust_acct_site_id (+)
              AND hcas_ship.party_site_id           = hzps_ship.party_site_id (+)
              AND hzps_ship.location_id             = hzl_ship.location_id (+)
              AND      rct.batch_source_id         = NVL (p_batch_source, rct.batch_source_id)
              AND      rct.trx_number              BETWEEN NVL(p_invoice_num_from, rct.trx_number) AND NVL(p_invoice_num_to, rct.trx_number)
              AND      rct.trx_date                BETWEEN NVL(p_date_from, rct.trx_date) AND NVL (p_date_to, rct.trx_date)
              ---------------------------------------------- 28/03/2011  CAE
              AND      rct.global_attribute17      IS NOT NULL
              AND      rct.global_attribute18      IS NOT NULL
              ----------------------------------------------
              AND      rct.complete_flag            = 'Y'
              AND      rct.primary_salesrep_id   = vend.salesrep_id (+)
              AND      rct.bill_to_site_use_id      = sitebill.site_use_id
              AND      rct.ship_to_site_use_id    = siteship.site_use_id(+)
              AND      rct.cust_trx_type_id         = TYPES.cust_trx_type_id
              AND      types.type                       = p_impresion_nd_nc
              AND      rt.term_id(+)                  = rct.term_id
              AND      fc.currency_code             = rct.invoice_currency_code
              AND      flv.lookup_type                = 'XX_AR_TRANSACTION_COPIES'
              AND      flv.lookup_code               <=NVL(p_cantidad_copias, Nvl(rbs.attribute3,2));


  BEGIN
   FOR x IN xx_cursor_cabecera(p_invoice_num_from, p_invoice_num_to, p_date_from, p_date_to, p_batch_source, p_cantidad_copias, p_impresion_nd_nc, p_base_currency_code)
   LOOP
      INSERT INTO  XX_AR_AUX_CAB
      (   trx_id,
          trx_number,
	 		    trx_number_dsp,
	 		    letra_factura,
	 		    location,
	 		    customer_number,
	 		    cuit_cliente,
	 		    condicion_iva,
	 		    cliente_bill,
	 		    direccion_cliente_bill1,
	 		    direccion_cliente_bill2,
	 		    direccion_cliente_bill3,
	 		    direccion_cliente_ship,
	 		    loc_prov_cliente_bill,
	 		    estado_cliente_bill,
	 		    cp_cliente_bill,
	 		    cond_vta,
	 		    tipo_comprob,
	 		    fecha,
	 		    moneda_prov,
	 		    tasa,
	 		    tasa2,
	 		    orden_compra,
	 		    primary_salesrep_id,
	 		    nro_pedido,
	 		    fecha_vto,
	 		    term,
	 		    ac_batch_source_type,
	 		    exchange_rate,
	 		    address_id,
	 		    currency_code_descrip,
	 		    copia,
	 		    ingresos_brutos,
	 		    cai_number,
	 		    cai_due_date,
---------------------------------------------- 28/03/2011  CAE
          leyenda_cae_cai,
----------------------------------------------
          currency_symbol,
	 		    source_id,
	 		    tipo_transaccion,
	 		    tipo_origen,
	 		    codigo_de_barras,
	 		    simbolo,
          tipo_id,
	 		    tipo,
	 		    tipo_comp,
	 		    contrato,
	 		    remito,
	 		    vendedor,
	 		    direccion_asociada,
 	  	    fecha_inicio_activ,
          orden,
          /*SA2-526*/
          xx4540,
          subsidio)
        VALUES
        (
          x.customer_trx_id,
          x.trx_number,
	   		  x.trx_number_dsp,
	 		    x.letra_factura,
	 		    x.location,
	 		    x.customer_number,
	 		    x.cuit_cliente,
	 		    x.condicion_iva,
	 		    x.cliente_bill,
	 		    x.direccion_cliente_bill1,
	 		    x.direccion_cliente_bill2,
	 		    x.direccion_cliente_bill3,
	 		    x.direccion_cliente_ship,
	 		    x.loc_prov_cliente_bill,
	 		    x.estado_cliente_bill,
	 		    x.cp_cliente_bill,
	 		    x.cond_vta,
	 		    x.tipo_comprob,
	 		    x.fecha,
	 		    x.moneda_prov,
	 		    x.tasa,
	 		    x.tasa2,
	 		    x.orden_compra,
	 		    x.primary_salesrep_id,
	 		    x.nro_pedido,
	 		    x.fecha_vto,
	 		    x.term,
	 		    x.ac_batch_source_type,
	 		    x.exchange_rate,
	 		    x.address_id,
	 		    x.currency_code_descrip,
	 		    x.copia,
	 		    x.ingresos_brutos,
---------------------------------------------- 28/03/2011  CAE
	 		    Decode(x.cae_config,'x',x.cai_number,x.cae_number),
	 		    Decode(x.cae_config,'x',x.cai_due_date,x.cae_due_date),
          Decode(x.cae_config,'x','C.A.I. No.:','C.A.E. No.:'),
----------------------------------------------
	 		    x.currency_symbol,
	 		    x.source_id,
	 		    x.tipo_transaccion,
	 		    x.tipo_origen,
	 		    x.codigo_de_barras,
	 		    x.simbolo,
          x.tipo_id,
	 		    x.tipo,
	 		    x.tipo_comp,
	 		    x.contrato,
	 		    x.remito,
	 		    x.vendedor,
	 		    x.direccion_asociada,
	 		    x.fecha_inicio_activ,
          x.orden,
          x.xx4540,
          x.subsidio);
   END LOOP;
   RETURN;

 /*EXCEPTION
   WHEN others THEN
      xx_debug_pk.debug('trxLines: ERROR Insertando registros en tabla XX_AR_AUX_CAB'||SQLCODE||'-'||SQLERRM, 1 );
      --RETURN;*/

END gen_tabla;


/*=========================================================================+
| GEN_TABLA_CLI                                                                |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_cli ( p_customer_id        IN NUMBER,
                          p_invoice_num_from   IN VARCHAR,
                          p_invoice_num_to     IN VARCHAR,
                          p_date_from          IN DATE,
                          p_date_to            IN DATE,
                          p_batch_source       IN NUMBER,
                          p_cantidad_copias    IN NUMBER,
                          p_impresion_nd_nc    IN VARCHAR,
                          p_base_currency_code IN VARCHAR)

IS CURSOR xx_cursor_cabecera(p_customer_id IN NUMBER, p_invoice_num_from IN VARCHAR, p_invoice_num_to IN VARCHAR, p_date_from IN DATE, p_date_to IN DATE, p_batch_source IN NUMBER, p_cantidad_copias IN NUMBER, p_impresion_nd_nc IN VARCHAR, p_base_currency_code IN VARCHAR)
  IS
        SELECT   rct.trx_number                                          trx_number
                ,SUBSTR(rct.trx_number, 3 )                            trx_number_dsp
                ,SUBSTR (rct.trx_number, 1, 1)                        letra_factura
                ,sitebill.location                                               location                      --                ,nvl(sitebill.location, rcbill.customer_number)     location
                ,hca.account_number                                      customer_number       --                ,rcbill.customer_number                                   customer_number
                ,substr(hzp.jgzz_fiscal_code, 1, 2)||'-'||substr(hzp.jgzz_fiscal_code, 3, 8)||'-'||hca.global_attribute12                  cuit_cliente--                ,SUBSTR (rcbill.jgzz_fiscal_code, 1, 2)|| '-'|| SUBSTR (rcbill.jgzz_fiscal_code, 3, 8)|| '-'||rcbill.global_attribute12                cuit_cliente
                ,hcas.global_attribute8                                     condicion_iva              --               ,rabill.global_attribute8                                     condicion_iva
                ,hzp.party_name                                              cliente_bill                  --               ,rcbill.customer_name                                      cliente_bill
                ,rtrim(hzl.address1)                                         direccion_cliente_bill1  --               ,RTRIM (rabill.address1)                                   direccion_cliente_bill1
                ,rtrim(hzl.address2)                                         direccion_cliente_bill2  --               ,RTRIM (rabill.address2)                                   direccion_cliente_bill2
                ,rtrim(hzl.address3)                                         direccion_cliente_bill3  --               ,RTRIM (rabill.address3)                                   direccion_cliente_bill3
                ,null                                                               direccion_cliente_ship  --               ,RTRIM (raship.address1)|| ' '|| RTRIM (raship.address2)|| ' '|| RTRIM (raship.address3)     direccion_cliente_ship
                ,hzl.city||' - '|| hzl.province||' '|| ft.territory_short_name     loc_prov_cliente_bill   --               ,rabill.city|| ' - ' || rabill.province|| ' '   || ft.territory_short_name                                        loc_prov_cliente_bill
                ,hzl.state                                                         estado_cliente_bill       --               ,rabill.state                                                      estado_cliente_bill
                ,hzl.postal_code                                               cp_cliente_bill              --               ,rabill.postal_code                                            cp_cliente_bill
                ,DECODE (types.type,'INV', rt.NAME,' ')               cond_vta
                ,rct.trx_number|| ' '||DECODE (TYPES.TYPE,'INV', 'FACTURA','CM', 'NOTA DE CREDITO','DM', 'NOTA DE DEBITO',' ') tipo_comprob
               ,rct.trx_date                                                     fecha
               ,rct.customer_trx_id                                          customer_trx_id
               ,rct.invoice_currency_code                                 moneda_prov
               ,1 AS                                                               tasa
               ,DECODE (rct.invoice_currency_code, p_base_currency_code, 1, rct.exchange_rate*100) tasa2
               ,rct.purchase_order                                          orden_compra
               ,rct.primary_salesrep_id                                   primary_salesrep_id
               ,rct.interface_header_attribute1                        nro_pedido
               ,rct.term_due_date                                          fecha_vto
               ,rt.description                                                  term
               ,rbs.batch_source_type                                    ac_batch_source_type
               ,rct.exchange_rate
              ,hcas.cust_acct_site_id                                    address_id                                             --              ,rabill.address_id
              ,fc.description                                                 currency_code_descrip
              ,flv.description                                                copia
              ,hca_dfv.XX_AR_NRO_INCR_IIBB                      ingresos_brutos
              ,rbs.global_attribute8                                       cai_number
              ,TO_CHAR(fnd_date.canonical_to_date(rbs.global_Attribute9), 'DD/MM/RR')         cai_due_date
---------------------------------------------- 28/03/2011  CAE
              ,nvl(rbs.global_attribute20,'x')                           cae_config
              ,rct.global_attribute17                                      cae_number
              ,Decode(nvl(rbs.global_attribute20,'x'), 'x', NULL, TO_CHAR(fnd_date.canonical_to_date(rct.global_Attribute18), 'DD/MM/RR'))  cae_due_date
----------------------------------------------
              ,DECODE(rbs.batch_source_type,'INV',rbs.global_attribute1,rbs.batch_source_id)  source_id
              ,fc.symbol                                                   currency_symbol
              ,DECODE(types.type,'DM', 'NOTA DE DEBITO','CM', 'NOTA DE CREDITO', NULL ) Tipo_Transaccion              ,rbs.batch_source_type                                       Tipo_Origen
              ,substr(xx_ar_barcode_pk.get_num_bar_code(rbs.batch_source_id, types.cust_trx_type_id, rct.customer_trx_id),1,42)   codigo_de_barras
              --,decode(rct.invoice_currency_code,'PES','$','U$S')           Simbolo
              ,decode(rct.invoice_currency_code,'PES','$','USD','U$S',rct.invoice_currency_code)           Simbolo
              ,types.cust_trx_type_id                                      tipo_id
              ,types.type                                                  tipo
              ,types.attribute1                                            tipo_comp
              ,nvl(rct.ct_reference,' ')                                   contrato
              ,xx_ar_imp_facturas_pk.buscar_remitos(rct.customer_trx_id) remito
              ,nvl(vend.name,' ')                                          vendedor
              ,nvl(rbs.attribute1,'x')                                     direccion_asociada
              ,rbs.attribute2                                              fecha_inicio_activ
              ,rbs.attribute2                                              attribute2
              ,flv.lookup_code                                             orden
       FROM
               ra_batch_sources               rbs
              ,hz_cust_site_uses              sitebill     --,ra_site_uses                   sitebill  R12
              ,hz_cust_acct_sites             hcas
              ,hz_cust_accounts               hca
              ,hz_cust_accounts_dfv         hca_dfv
              ,hz_parties                         hzp
              ,hz_party_sites                   hzps
              ,hz_locations                      hzl
              ,fnd_territories_vl               ft
              ,hz_cust_site_uses              siteship   --,ra_site_uses                   siteship  R12
              ,ra_cust_trx_types              types
              ,ra_customer_trx                rct
              ,ra_salesreps                     vend
              ,ra_terms                           rt
              ,fnd_currencies_vl               fc
              ,fnd_lookup_values_vl          flv
        WHERE
              rbs.batch_source_id                    = rct.batch_source_id
              AND sitebill.cust_acct_site_id        = hcas.cust_acct_site_id
              AND hcas.cust_account_id            = hca.cust_account_id
              AND hca.party_id                         = hzp.party_id
              AND hcas.party_site_id                 = hzps.party_site_id
              AND hzps.location_id                    = hzl.location_id
              AND ft.territory_code                    = hzl.country (+)
              AND hca.ROWID                           = hca_dfv.row_id
              AND      rct.batch_source_id         = NVL (p_batch_source, rct.batch_source_id)
              AND      rct.trx_number              BETWEEN NVL(p_invoice_num_from, rct.trx_number) AND NVL(p_invoice_num_to, rct.trx_number)
              AND      rct.trx_date                BETWEEN NVL(p_date_from, rct.trx_date) AND NVL (p_date_to, rct.trx_date)
              ---------------------------------------------- 28/03/2011  CAE
              AND      rct.global_attribute17      IS NOT NULL
              AND      rct.global_attribute18      IS NOT NULL
              ----------------------------------------------
              AND      rct.complete_flag            = 'Y'
              AND      rct.primary_salesrep_id   = vend.salesrep_id (+)
              AND      rct.bill_to_site_use_id      = sitebill.site_use_id
              AND      rct.ship_to_site_use_id    = siteship.site_use_id(+)
              AND      rct.cust_trx_type_id         = TYPES.cust_trx_type_id
              AND      types.type                       = p_impresion_nd_nc
              AND      rt.term_id(+)                  = rct.term_id
              AND      fc.currency_code             = rct.invoice_currency_code
              AND      flv.lookup_type                = 'XX_AR_TRANSACTION_COPIES'
              AND      flv.lookup_code               <=NVL(p_cantidad_copias, Nvl(rbs.attribute3,2))
              AND      hca.cust_account_id           = Nvl(p_customer_id, hca.cust_account_id)
              ;


  BEGIN
   FOR x IN xx_cursor_cabecera(p_customer_id, p_invoice_num_from, p_invoice_num_to, p_date_from, p_date_to, p_batch_source, p_cantidad_copias, p_impresion_nd_nc, p_base_currency_code)
   LOOP
      INSERT INTO  XX_AR_AUX_CAB
      (   trx_id,
          trx_number,
	 		    trx_number_dsp,
	 		    letra_factura,
	 		    location,
	 		    customer_number,
	 		    cuit_cliente,
	 		    condicion_iva,
	 		    cliente_bill,
	 		    direccion_cliente_bill1,
	 		    direccion_cliente_bill2,
	 		    direccion_cliente_bill3,
	 		    direccion_cliente_ship,
	 		    loc_prov_cliente_bill,
	 		    estado_cliente_bill,
	 		    cp_cliente_bill,
	 		    cond_vta,
	 		    tipo_comprob,
	 		    fecha,
	 		    moneda_prov,
	 		    tasa,
	 		    tasa2,
	 		    orden_compra,
	 		    primary_salesrep_id,
	 		    nro_pedido,
	 		    fecha_vto,
	 		    term,
	 		    ac_batch_source_type,
	 		    exchange_rate,
	 		    address_id,
	 		    currency_code_descrip,
	 		    copia,
	 		    ingresos_brutos,
	 		    cai_number,
	 		    cai_due_date,
---------------------------------------------- 28/03/2011  CAE
          leyenda_cae_cai,
----------------------------------------------
          currency_symbol,
	 		    source_id,
	 		    tipo_transaccion,
	 		    tipo_origen,
	 		    codigo_de_barras,
	 		    simbolo,
          tipo_id,
	 		    tipo,
	 		    tipo_comp,
	 		    contrato,
	 		    remito,
	 		    vendedor,
	 		    direccion_asociada,
 	  	    fecha_inicio_activ,
          orden)
        VALUES
        (
          x.customer_trx_id,
          x.trx_number,
	   		  x.trx_number_dsp,
	 		    x.letra_factura,
	 		    x.location,
	 		    x.customer_number,
	 		    x.cuit_cliente,
	 		    x.condicion_iva,
	 		    x.cliente_bill,
	 		    x.direccion_cliente_bill1,
	 		    x.direccion_cliente_bill2,
	 		    x.direccion_cliente_bill3,
	 		    x.direccion_cliente_ship,
	 		    x.loc_prov_cliente_bill,
	 		    x.estado_cliente_bill,
	 		    x.cp_cliente_bill,
	 		    x.cond_vta,
	 		    x.tipo_comprob,
	 		    x.fecha,
	 		    x.moneda_prov,
	 		    x.tasa,
	 		    x.tasa2,
	 		    x.orden_compra,
	 		    x.primary_salesrep_id,
	 		    x.nro_pedido,
	 		    x.fecha_vto,
	 		    x.term,
	 		    x.ac_batch_source_type,
	 		    x.exchange_rate,
	 		    x.address_id,
	 		    x.currency_code_descrip,
	 		    x.copia,
	 		    x.ingresos_brutos,
---------------------------------------------- 28/03/2011  CAE
	 		    Decode(x.cae_config,'x',x.cai_number,x.cae_number),
	 		    Decode(x.cae_config,'x',x.cai_due_date,x.cae_due_date),
          Decode(x.cae_config,'x','C.A.I. No.:','C.A.E. No.:'),
----------------------------------------------
	 		    x.currency_symbol,
	 		    x.source_id,
	 		    x.tipo_transaccion,
	 		    x.tipo_origen,
	 		    x.codigo_de_barras,
	 		    x.simbolo,
          x.tipo_id,
	 		    x.tipo,
	 		    x.tipo_comp,
	 		    x.contrato,
	 		    x.remito,
	 		    x.vendedor,
	 		    x.direccion_asociada,
	 		    x.fecha_inicio_activ,
          x.orden);
   END LOOP;
   RETURN;
END gen_tabla_cli;


/*============================================================================+
| BUSCAR MODIFICADOR DE PRECIO MANUAL                                         |
| Description                                                                 |
|    Busca si existe un modificador de precio manual para una linea de pedido |
| Parameters                                                                  |
+============================================================================*/
FUNCTION buscar_precio_lista(p_interface_line_attribute6 IN NUMBER) RETURN number
IS
  v_precio_lista number;
BEGIN
  BEGIN
    SELECT MAX(a.operand)
    INTO   v_precio_lista
    FROM OE_PRICE_ADJUSTMENTS_V a
    WHERE a.line_id = p_interface_line_attribute6
          and a.list_line_type_code = 'DIS'
    ;

    EXCEPTION
      WHEN OTHERS THEN
        v_precio_lista:=null;
    END;

    IF v_precio_lista IS NULL THEN
      BEGIN
        SELECT MAX(a.operand)
        INTO   v_precio_lista
        FROM OE_PRICE_ADJUSTMENTS_V  a
        WHERE a.line_id = p_interface_line_attribute6
              and a.list_line_type_code = 'SUR'
        ;

      EXCEPTION
        WHEN OTHERS THEN
          v_precio_lista:=null;
      END;
    END IF;

/* fgm comentado por performance ya que el unit_standard_price se obtiene desde
   el report que invoca la funcion

    SELECT a.operand
    INTO   v_precio_lista
    FROM oe_price_adjustments a
	       ,qp_list_lines l
    WHERE a.line_id = p_interface_line_attribute6
          and a.list_line_type_code = 'DIS'
	        and l.list_line_type_code = 'DIS'
	        and a.list_line_id        = l.list_line_id
          and l.automatic_flag      = 'N'              --  la factura A-0050-00000111 de vinos tiene l.automatic_flag='Y'
          --and NVL(a.operand,0)      <> 0
          and rownum                <=1;
    EXCEPTION
      WHEN OTHERS THEN
        v_precio_lista:=null;
    END;

    IF v_precio_lista IS NULL THEN
      BEGIN
        SELECT a.operand
        INTO   v_precio_lista
        FROM OE_PRICE_ADJUSTMENTS_V  a
        WHERE a.line_id = p_interface_line_attribute6
              and a.list_line_type_code = 'SUR'
              and rownum                <=1;
      EXCEPTION
        WHEN OTHERS THEN
          v_precio_lista:=null;
      END;
    END IF;

    IF nvl(v_precio_lista,0) = 0  THEN
      BEGIN
        SELECT lines.unit_standard_price
        INTO   v_precio_lista
        FROM   ra_customer_trx_lines	  lines
        WHERE  lines.interface_line_attribute6 = p_interface_line_attribute6
               AND lines.line_type = 'LINE';
      EXCEPTION
        WHEN OTHERS THEN
          v_precio_lista:=null;
      END;
    END IF;
*/
    RETURN(v_precio_lista);
END;


/*=========================================================================+
| GEN_TABLA_OT_IMP                                                         |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_ot_imp

IS CURSOR xx_cursor_ot_imp
  IS
    SELECT
        ctl_tax.customer_trx_id          trx_id,
        1                                orden,
        SUM(ctl_tax.extended_amount)     otros_impuestos,
        flv.meaning||' '||max(ctl_tax.tax_rate)||'%'  label_percepcion   --flv.meaning                      label_percepcion
    FROM
                XX_AR_AUX_CAB         aux_cab,
                ra_customer_trx_lines ctl_inv_line,
                ra_customer_trx_lines ctl_inv_tax,
                ar_vat_tax            inv_vat,
                ra_customer_trx_lines ctl_line,
                ra_customer_trx_lines ctl_tax,
                ar_vat_tax            vat,
                jl_zz_ar_tx_categry_v cat,
                fnd_lookup_values     flv
    WHERE
              ctl_tax.customer_trx_id                = aux_cab.trx_id
      AND     aux_cab.orden                          <=1
      AND     ctl_tax.link_to_cust_trx_line_id       = ctl_line.customer_trx_line_id
      AND     ctl_tax.line_type                      = 'TAX'
      AND     ctl_tax.vat_tax_id                     = vat.vat_tax_id(+)
      AND     ctl_tax.previous_customer_trx_line_id  = ctl_inv_tax.customer_trx_line_id(+)
      AND     ctl_inv_tax.link_to_cust_trx_line_id   = ctl_inv_line.customer_trx_line_id (+)
      AND     ctl_inv_tax.vat_tax_id                 = inv_vat.vat_tax_id (+)
      AND     cat.tax_category_id                    = TO_NUMBER(vat.global_attribute1)
      AND     cat.tax_category                       LIKE 'VATP%'
      AND     flv.lookup_type                        = 'JLZZ_AR_TX_CATEGRY'
      AND     flv.lookup_code                        = cat.tax_category
      AND     flv.LANGUAGE                           = 'ESA'
    GROUP BY ctl_tax.customer_trx_id,
            flv.meaning,
            ctl_tax.tax_precedence,
            cat.tax_category,
            vat.tax_code,
            ctl_tax.tax_rate
    HAVING SUM(ctl_tax.extended_amount) != 0
  UNION ALL
    SELECT
        ctl_tax.customer_trx_id      trx_id,
        2                            orden,
        SUM(ctl_tax.extended_amount) otros_impuestos,
        -- SIRCIP 29/10/2026: leyenda segun Guia COMARB (general / falta de alta / no inscripto + jurisdiccion)
        CASE WHEN cat.tax_category = 'TOPSI'
             THEN apps.xx_sircip_pkg.leyenda(vat.tax_code, MAX(ctl_tax.tax_rate), ctl_tax.customer_trx_id)
             ELSE flv.meaning||' '||max(ctl_tax.tax_rate)||'%'
        END                          label_percepcion               --flv.meaning                  label_percepcion
    FROM
                XX_AR_AUX_CAB         aux_cab,
                ra_customer_trx_lines ctl_inv_line,
                ra_customer_trx_lines ctl_inv_tax,
                ar_vat_tax            inv_vat,
                ra_customer_trx_lines ctl_line,
                ra_customer_trx_lines ctl_tax,
                ar_vat_tax            vat,
                jl_zz_ar_tx_categry_v cat,
                fnd_lookup_values     flv
    WHERE
              ctl_tax.customer_trx_id                = aux_cab.trx_id
      AND     aux_cab.orden                          <=1
      AND     ctl_tax.link_to_cust_trx_line_id       = ctl_line.customer_trx_line_id
      AND     ctl_tax.line_type                      = 'TAX'
      AND     ctl_tax.vat_tax_id                     = vat.vat_tax_id(+)
      AND     ctl_tax.previous_customer_trx_line_id  = ctl_inv_tax.customer_trx_line_id(+)
      AND     ctl_inv_tax.link_to_cust_trx_line_id   = ctl_inv_line.customer_trx_line_id (+)
      AND     ctl_inv_tax.vat_tax_id                 = inv_vat.vat_tax_id (+)
      AND     cat.tax_category_id                    = TO_NUMBER(vat.global_attribute1)
      AND     cat.tax_category                       NOT LIKE 'VATP%'
      AND     cat.tax_category                       NOT IN ('VAT', 'VATADDL')
      AND     flv.lookup_type                        = 'JLZZ_AR_TX_CATEGRY'
      AND     flv.lookup_code                        = cat.tax_category
      AND     flv.LANGUAGE                           = 'ESA'
    GROUP BY  ctl_tax.customer_trx_id,
              flv.meaning,
              ctl_tax.tax_precedence,
              cat.tax_category,
              vat.tax_code,
              ctl_tax.tax_rate
    HAVING SUM(ctl_tax.extended_amount) != 0;

  BEGIN
   FOR x IN xx_cursor_ot_imp
   LOOP
      INSERT INTO  XX_AR_AUX_OTROS_IMP
        ( trx_id,
          orden,
          otros_impuestos,
          label_percepcion)
      VALUES
        ( x.trx_id,
          x.orden,
          x.otros_impuestos,
          x.label_percepcion);
   END LOOP;
   RETURN;
/** FGBM R12
 EXCEPTION
   WHEN others THEN
      RETURN;
**/
END gen_tabla_ot_imp;



/*=========================================================================+
| GEN_TABLA_BONIFICACIONES                                                 |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_bonificaciones (  p_invoice_num_from   IN VARCHAR,
                                      p_invoice_num_to     IN VARCHAR,
                                      p_date_from          IN DATE,
                                      p_date_to            IN DATE,
                                      p_batch_source       IN NUMBER,
                                      p_impresion_nd_nc    IN VARCHAR)

IS
  v_orden number;
  v_interface_line_attribute6 varchar2(200);

  CURSOR xx_cursor_bonificaciones (p_invoice_num_from IN VARCHAR, p_invoice_num_to IN VARCHAR, p_date_from IN DATE, p_date_to IN DATE, p_batch_source IN NUMBER, p_impresion_nd_nc IN VARCHAR)
  IS
    SELECT
       lines.interface_line_attribute6
      ,s.operand
    FROM
	      ra_customer_trx				  rct,
	      ra_customer_trx_lines	  lines,
        ra_cust_trx_types       types,
        oe_price_adjustments    s
    WHERE
	      lines.customer_trx_id		    = rct.customer_trx_id
        AND	types.cust_trx_type_id  = rct.cust_trx_type_id
        AND	lines.line_type				  = 'LINE'
        AND rct.trx_number          BETWEEN NVL(P_INVOICE_NUM_FROM, rct.trx_number) AND NVL(P_INVOICE_NUM_TO, rct.trx_number)
        AND rct.trx_date            BETWEEN NVL (P_DATE_FROM, rct.trx_date) AND NVL (P_DATE_TO, rct.trx_date)
        AND rct.batch_source_id     = NVL (P_BATCH_SOURCE, rct.batch_source_id)
        AND types.type              = P_IMPRESION_ND_NC
        AND s.orig_sys_discount_ref like 'OE_PRICE_ADJUS%'
        AND s.list_line_type_code   = 'DIS'
        AND s.line_id               = lines.interface_line_attribute6
        AND NVL(s.operand,0)        <> 0
        AND Nvl(PRICING_GROUP_SEQUENCE,0)  <> 5      -- Fit0 25/01/2021
    ORDER BY rct.trx_number
 	          ,lines.interface_line_attribute6;
BEGIN

   v_orden:=1;
   v_interface_line_attribute6:=' ';

   FOR x IN xx_cursor_bonificaciones(p_invoice_num_from, p_invoice_num_to, p_date_from, p_date_to, p_batch_source, p_impresion_nd_nc)
   LOOP
      if v_interface_line_attribute6 <> x.interface_line_attribute6 then
         v_orden:=1;
         v_interface_line_attribute6:=x.interface_line_attribute6;
      else
        v_orden:=v_orden+1;
      end if;

      INSERT INTO  XX_AR_BONIFIC_TRX
        ( interface_line_attribute6,
          orden,
          operand)
      VALUES
        ( x.interface_line_attribute6
         ,v_orden
         ,x.operand);
   END LOOP;
   RETURN;
 EXCEPTION
   WHEN others THEN
      RETURN;
END gen_tabla_bonificaciones;


/*=========================================================================+
| GEN_TABLA_CON_REMITO                                                     |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_con_remito (  p_invoice_num_from   IN VARCHAR,
                                  p_invoice_num_to     IN VARCHAR,
                                  p_date_from          IN DATE,
                                  p_date_to            IN DATE,
                                  p_batch_source       IN NUMBER,
                                  p_cantidad_copias    IN NUMBER,
                                  p_impresion_nd_nc    IN VARCHAR,
                                  p_base_currency_code IN VARCHAR)

IS
  l_remito VARCHAR2(100);
  l_ship_to_site_use_id NUMBER;
  l_transportista VARCHAR2(100);
  l_instrucciones VARCHAR2(1000);
  l_ent_nombre VARCHAR2(1000);
  l_ent_direccion VARCHAR2(1000);
  l_ent_provincia VARCHAR2(1000);
  l_tpte_nombre VARCHAR2(1000);
  l_tpte_direccion VARCHAR2(1000);
  l_tpte_cuit VARCHAR2(1000);
  l_tpte_cond_iva VARCHAR2(1000);
  l_tpte_iibb VARCHAR2(1000);

  CURSOR xx_cursor_cabecera(p_invoice_num_from IN VARCHAR, p_invoice_num_to IN VARCHAR, p_date_from IN DATE, p_date_to IN DATE, p_batch_source IN NUMBER, p_cantidad_copias IN NUMBER, p_impresion_nd_nc IN VARCHAR, p_base_currency_code IN VARCHAR)
  IS
        SELECT   rct.trx_number                                          trx_number
                ,SUBSTR(rct.trx_number, 3 )                            trx_number_dsp
                ,SUBSTR (rct.trx_number, 1, 1)                        letra_factura
                ,sitebill.location                                               location                      --                ,nvl(sitebill.location, rcbill.customer_number)     location
                ,hca.account_number                                      customer_number       --                ,rcbill.customer_number                                   customer_number
                ,substr(hzp.jgzz_fiscal_code, 1, 2)||'-'||substr(hzp.jgzz_fiscal_code, 3, 8)||'-'||hca.global_attribute12                  cuit_cliente--                ,SUBSTR (rcbill.jgzz_fiscal_code, 1, 2)|| '-'|| SUBSTR (rcbill.jgzz_fiscal_code, 3, 8)|| '-'||rcbill.global_attribute12                cuit_cliente
                ,hcas.global_attribute8                                     condicion_iva              --               ,rabill.global_attribute8                                     condicion_iva
                ,hzp.party_name                                              cliente_bill                  --               ,rcbill.customer_name                                      cliente_bill
                ,rtrim(hzl.address1)                                         direccion_cliente_bill1  --               ,RTRIM (rabill.address1)                                   direccion_cliente_bill1
                ,rtrim(hzl.address2)                                         direccion_cliente_bill2  --               ,RTRIM (rabill.address2)                                   direccion_cliente_bill2
                ,rtrim(hzl.address3)                                         direccion_cliente_bill3  --               ,RTRIM (rabill.address3)                                   direccion_cliente_bill3
                ,null                                                               direccion_cliente_ship  --               ,RTRIM (raship.address1)|| ' '|| RTRIM (raship.address2)|| ' '|| RTRIM (raship.address3)     direccion_cliente_ship
                ,hzl.city||' - '|| hzl.province||' '|| ft.territory_short_name     loc_prov_cliente_bill   --               ,rabill.city|| ' - ' || rabill.province|| ' '   || ft.territory_short_name                                        loc_prov_cliente_bill
                ,hzl.state                                                         estado_cliente_bill       --               ,rabill.state                                                      estado_cliente_bill
                ,hzl.postal_code                                               cp_cliente_bill              --               ,rabill.postal_code                                            cp_cliente_bill
                ,DECODE (types.type,'INV', rt.NAME,' ')               cond_vta
                ,rct.trx_number|| ' '||DECODE (TYPES.TYPE,'INV', 'FACTURA','CM', 'NOTA DE CREDITO','DM', 'NOTA DE DEBITO',' ') tipo_comprob
               ,rct.trx_date                                                     fecha
               ,rct.customer_trx_id                                          customer_trx_id
               ,rct.invoice_currency_code                                 moneda_prov
               ,1 AS                                                               tasa
               ,DECODE (rct.invoice_currency_code, p_base_currency_code, 1, rct.exchange_rate*100) tasa2
               ,rct.purchase_order                                          orden_compra
               ,rct.primary_salesrep_id                                   primary_salesrep_id
               ,rct.interface_header_attribute1                        nro_pedido
               ,rct.term_due_date                                          fecha_vto
               ,rt.description                                                  term
               ,rbs.batch_source_type                                    ac_batch_source_type
               ,rct.exchange_rate
              ,hcas.cust_acct_site_id                                    address_id                                             --              ,rabill.address_id
              ,fc.description                                                 currency_code_descrip
              ,flv.description                                                copia
              ,hca_dfv.XX_AR_NRO_INCR_IIBB                      ingresos_brutos
              ,rbs.global_attribute8                                       cai_number
              ,TO_CHAR(fnd_date.canonical_to_date(rbs.global_Attribute9), 'DD/MM/RR')         cai_due_date
---------------------------------------------- 28/03/2011  CAE
              ,nvl(rbs.global_attribute20,'x')                           cae_config
              ,rct.global_attribute17                                      cae_number
              ,Decode(nvl(rbs.global_attribute20,'x'), 'x', NULL, TO_CHAR(fnd_date.canonical_to_date(rct.global_Attribute18), 'DD/MM/RR'))  cae_due_date
----------------------------------------------
              ,DECODE(rbs.batch_source_type,'INV',rbs.global_attribute1,rbs.batch_source_id)  source_id
              ,fc.symbol                                                   currency_symbol
              ,DECODE(types.type,'DM', 'NOTA DE DEBITO','CM', 'NOTA DE CREDITO', NULL ) Tipo_Transaccion              ,rbs.batch_source_type                                       Tipo_Origen
              ,substr(xx_ar_barcode_pk.get_num_bar_code(rbs.batch_source_id, types.cust_trx_type_id, rct.customer_trx_id),1,42)   codigo_de_barras
              --,decode(rct.invoice_currency_code,'PES','$','U$S')           Simbolo
              ,decode(rct.invoice_currency_code,'PES','$','USD','U$S',rct.invoice_currency_code)           Simbolo
              ,types.type                                                  tipo
              ,types.attribute1                                            tipo_comp
              ,nvl(rct.ct_reference,' ')                                   contrato
              ,xx_ar_imp_facturas_pk.buscar_remitos(rct.customer_trx_id) remito
              ,nvl(vend.name,' ')                                          vendedor
              ,nvl(rbs.attribute1,'x')                                     direccion_asociada
              ,rbs.attribute2                                              fecha_inicio_activ
              ,rbs.attribute2                                              attribute2
              ,flv.lookup_code                                             orden
       FROM
               ra_batch_sources               rbs
              ,hz_cust_site_uses              sitebill     --,ra_site_uses                   sitebill  R12
              ,hz_cust_acct_sites             hcas
              ,hz_cust_accounts               hca
              ,hz_cust_accounts_dfv         hca_dfv
              ,hz_parties                         hzp
              ,hz_party_sites                   hzps
              ,hz_locations                      hzl
              ,fnd_territories_vl               ft
              ,hz_cust_site_uses              siteship   --,ra_site_uses                   siteship  R12
              ,ra_cust_trx_types              types
              ,ra_customer_trx                rct
              ,ra_salesreps                     vend
              ,ra_terms                           rt
              ,fnd_currencies_vl               fc
              ,fnd_lookup_values_vl          flv
        WHERE
              rbs.batch_source_id                    = rct.batch_source_id
              AND sitebill.cust_acct_site_id        = hcas.cust_acct_site_id
              AND hcas.cust_account_id            = hca.cust_account_id
              AND hca.party_id                         = hzp.party_id
              AND hcas.party_site_id                 = hzps.party_site_id
              AND hzps.location_id                    = hzl.location_id
              AND ft.territory_code                    = hzl.country (+)
              AND hca.ROWID                           = hca_dfv.row_id
              AND      rct.batch_source_id         = NVL (p_batch_source, rct.batch_source_id)
              AND      rct.trx_number              BETWEEN NVL(p_invoice_num_from, rct.trx_number) AND NVL(p_invoice_num_to, rct.trx_number)
              AND      rct.trx_date                BETWEEN NVL(p_date_from, rct.trx_date) AND NVL (p_date_to, rct.trx_date)
              ---------------------------------------------- 28/03/2011  CAE
              AND      rct.global_attribute17      IS NOT NULL
              AND      rct.global_attribute18      IS NOT NULL
              ----------------------------------------------
              AND      rct.complete_flag            = 'Y'
              AND      rct.primary_salesrep_id   = vend.salesrep_id (+)
              AND      rct.bill_to_site_use_id      = sitebill.site_use_id
              AND      rct.ship_to_site_use_id    = siteship.site_use_id(+)
              AND      rct.cust_trx_type_id         = TYPES.cust_trx_type_id
              AND      types.type                       = p_impresion_nd_nc
              AND      rt.term_id(+)                  = rct.term_id
              AND      fc.currency_code             = rct.invoice_currency_code
              AND      flv.lookup_type                = 'XX_AR_TRANSACTION_COPIES'
              AND      flv.lookup_code               <=NVL(p_cantidad_copias, Nvl(rbs.attribute3,2));


  BEGIN
   FOR x IN xx_cursor_cabecera(p_invoice_num_from, p_invoice_num_to, p_date_from, p_date_to, p_batch_source, p_cantidad_copias, p_impresion_nd_nc, p_base_currency_code)
   LOOP

-- busca el remito
BEGIN
    SELECT  wnd_1.waybill
    INTO    l_remito
    FROM
       BOLINF.WSH_TRIP_STOPS               WTS_1,
       BOLINF.WSH_DELIVERY_DETAILS         WDD_1,
       BOLINF.WSH_DELIVERY_ASSIGNMENTS     WDA_1,
       BOLINF.WSH_DELIVERY_LEGS            WDL_1,
       BOLINF.WSH_NEW_DELIVERIES           WND_1,
       OE_ORDER_LINES                      OL_1,
       RA_CUSTOMER_TRX_LINES               L_1
    WHERE
         WDA_1.DELIVERY_ID              =  WND_1.DELIVERY_ID
         AND   WDA_1.DELIVERY_ID        =  WDL_1.DELIVERY_ID
         AND   WDL_1.PICK_UP_STOP_ID    =  WTS_1.STOP_ID
         AND   WTS_1.STOP_LOCATION_ID   =  WDD_1.SHIP_FROM_LOCATION_ID
         AND   WDD_1.DELIVERY_DETAIL_ID =  WDA_1.DELIVERY_DETAIL_ID
         AND   WDD_1.SOURCE_HEADER_ID   =  OL_1.HEADER_ID
         AND   WDD_1.SOURCE_LINE_ID     =  OL_1.LINE_ID
         AND   OL_1.LINE_ID             =  NVL(L_1.INTERFACE_LINE_ATTRIBUTE6,0)
         AND   L_1.CUSTOMER_TRX_ID      =  x.customer_trx_id
         AND   ROWNUM<=1;
EXCEPTION WHEN OTHERS THEN
			  	l_remito:=null;
END;


IF l_remito IS NOT NULL THEN
-- busca domic entrega, transporte e instrucciones
BEGIN
SELECT
-- mmt.organization_id
--,mmt.waybill_airbill
 wdd.ship_to_site_use_id
,xiri.freight_code
,SubStr(ord.shipping_instructions,1,999)
INTO
  l_ship_to_site_use_id,
  l_transportista,
  l_instrucciones
FROM
     mtl_material_transactions        mmt
   , org_organization_definitions     ood
   , wsh_delivery_details                wdd
   , xx_inv_remitos_impresos          xiri
   , OE_ORDER_HEADERS_V           ord
WHERE     1=1
AND mmt.waybill_airbill = l_remito
AND mmt.organization_id = ood.organization_id
AND OOD.OPERATING_UNIT = fnd_profile.value('ORG_ID')
AND mmt.picking_line_id   = wdd.DELIVERY_DETAIL_ID
AND mmt.waybill_airbill = xiri.waybill_airbill
AND mmt.transaction_reference = ord.header_id
AND   ROWNUM<=1;
EXCEPTION WHEN OTHERS THEN
  l_ship_to_site_use_id:=NULL;
  l_transportista:=NULL;
  l_instrucciones:=' ';
END;
ELSE
  l_ship_to_site_use_id:=NULL;
  l_transportista:=NULL;
  l_instrucciones:=' ';
END IF;


-- DOMICILIO DE ENTREGA
IF l_ship_to_site_use_id IS NOT NULL THEN
    BEGIN
      SELECT
             SubStr(csu.location || ' - ' || party.party_name, 1, 999)
            ,SubStr(loc.address1 || ' - '|| loc.postal_code || ' - ' || loc.city, 1, 999)
            ,SubStr(loc.province || ' - ' || terr.territory_short_name, 1, 999)
            --,'C.U.I.T.: ' || SUBSTR (nvl(party.jgzz_fiscal_code,' '),1,2)|| '-'||SUBSTR (nvl(party.jgzz_fiscal_code,' '),3,8) || '-' || cust.global_attribute12 cuit
            --,dv.attr_value_meaning
            --,'ING. BRUTOS: ' || party.attribute1
      INTO
             l_ent_nombre
            ,l_ent_direccion
            ,l_ent_provincia
      FROM      hz_parties party, hz_cust_accounts cust, hz_cust_acct_sites cas, hz_cust_site_uses csu, hz_party_sites pas, hz_locations loc, fnd_territories_vl terr,  jl_zz_ar_tx_att_cls_lookup_v cv, jl_zz_ar_tx_att_cls_v dv
      WHERE     party.party_id = cust.party_id
            AND cust.cust_account_id    = cas.cust_account_id
            AND cas.cust_acct_site_id = csu.cust_acct_site_id
            AND cas.party_site_id = pas.party_site_id
            AND pas.location_id = loc.location_id
            AND loc.country = terr.territory_code
            AND cas.global_attribute8 =  cv.lookup_code
            AND cv.lookup_code = dv.tax_attr_class_code
            AND cv.attribute_category = 'CONTRIBUTOR_CLASS'
            AND dv.tax_category = 'VAT'
            AND csu.site_use_ID = l_ship_to_site_use_id
            AND   ROWNUM<=1;
    EXCEPTION WHEN OTHERS THEN
            l_ent_nombre:=' ';
            l_ent_direccion:=' ';
            l_ent_provincia:=' ';
    END;
ELSE
      l_ent_nombre:=' ';
      l_ent_direccion:=' ';
      l_ent_provincia:=' ';
END IF;



-- TRANSPORTISTA
IF l_transportista IS NOT NULL THEN
    BEGIN
        SELECT
            SubStr(DECODE(pvs.vendor_site_code,NULL,NULL,pvs.vendor_site_code||' - ')||hp.party_name, 1, 999)
          , SubStr(pvs.address_line1
            || DECODE(pvs.zip, NULL, NULL, ' - ' || pvs.zip)
            || DECODE(pvs.city, NULL, NULL, ' ' || pvs.city)
            || DECODE(pvs.province, NULL, NULL, ' (' || pvs.province || ')')
            || DECODE(pvs.phone, NULL, NULL, ' TE: ' || pvs.phone ||'.'), 1, 999)
          , SubStr('C.U.I.T.: ' || SUBSTR(num_1099, 1, 2) || '-' || SUBSTR(num_1099, 3, 8) || '-'  || SUBSTR(pv.global_attribute12, 1, 2), 1, 999)
          , SubStr(lv.meaning, 1, 999)
          , SubStr('I.B.: ' || pv_dfv1.xx_po_dgre_nro, 1, 999)
        INTO
           l_tpte_nombre
          ,l_tpte_direccion
          ,l_tpte_cuit
          ,l_tpte_cond_iva
          ,l_tpte_iibb
        FROM wsh_carriers    wcv
         , hz_parties        hp
         , po_vendors        pv
         , po_vendor_sites_all        pvs
         , po_vendors1_dfv pv_dfv
         , po_vendors_dfv pv_dfv1
         , fnd_lookup_values_vl lv
        WHERE lv.lookup_type (+) = 'JLZZ_AP_VAT_REG_STAT_CODE'
          AND lv.lookup_code (+) = pv_dfv.vat_reg_status_code
          AND pv_dfv1.row_id (+) = pv.ROWID
          AND pv_dfv.row_id (+) = pv.ROWID
          AND pvs.vendor_site_id (+) = NVL(wcv.supplier_site_id, -999)
          AND pv.vendor_id (+) = NVL(wcv.supplier_id, -999)
          AND wcv.carrier_id = hp.party_id
          AND wcv.freight_code = l_transportista
          AND   ROWNUM<=1;
    EXCEPTION WHEN OTHERS THEN
           l_tpte_nombre:=' ';
           l_tpte_direccion:=' ';
           l_tpte_cuit:=' ';
           l_tpte_cond_iva:=' ';
           l_tpte_iibb:=' ';
    END;
ELSE
           l_tpte_nombre:=' ';
           l_tpte_direccion:=' ';
           l_tpte_cuit:=' ';
           l_tpte_cond_iva:=' ';
           l_tpte_iibb:=' ';
END IF;


      INSERT INTO  XX_AR_AUX_CAB_REMITO
      (   trx_id,
          trx_number,
	 		    trx_number_dsp,
	 		    letra_factura,
	 		    location,
	 		    customer_number,
	 		    cuit_cliente,
	 		    condicion_iva,
	 		    cliente_bill,
	 		    direccion_cliente_bill1,
	 		    direccion_cliente_bill2,
	 		    direccion_cliente_bill3,
	 		    direccion_cliente_ship,
	 		    loc_prov_cliente_bill,
	 		    estado_cliente_bill,
	 		    cp_cliente_bill,
	 		    cond_vta,
	 		    tipo_comprob,
	 		    fecha,
	 		    moneda_prov,
	 		    tasa,
	 		    tasa2,
	 		    orden_compra,
	 		    primary_salesrep_id,
	 		    nro_pedido,
	 		    fecha_vto,
	 		    term,
	 		    ac_batch_source_type,
	 		    exchange_rate,
	 		    address_id,
	 		    currency_code_descrip,
	 		    copia,
	 		    ingresos_brutos,
	 		    cai_number,
	 		    cai_due_date,
---------------------------------------------- 28/03/2011  CAE
          leyenda_cae_cai,
----------------------------------------------
          currency_symbol,
	 		    source_id,
	 		    tipo_transaccion,
	 		    tipo_origen,
	 		    codigo_de_barras,
	 		    simbolo,
	 		    tipo,
	 		    tipo_comp,
	 		    contrato,
	 		    remito,
	 		    vendedor,
	 		    direccion_asociada,
 	  	    fecha_inicio_activ,
          orden,
          instrucciones,
          ent_nombre,
          ent_direccion,
          ent_provincia,
          tpte_nombre,
          tpte_direccion,
          tpte_cuit,
          tpte_cond_iva,
          tpte_iibb)
        VALUES
        (
          x.customer_trx_id,
          x.trx_number,
	   		  x.trx_number_dsp,
	 		    x.letra_factura,
	 		    x.location,
	 		    x.customer_number,
	 		    x.cuit_cliente,
	 		    x.condicion_iva,
	 		    x.cliente_bill,
	 		    x.direccion_cliente_bill1,
	 		    x.direccion_cliente_bill2,
	 		    x.direccion_cliente_bill3,
	 		    x.direccion_cliente_ship,
	 		    x.loc_prov_cliente_bill,
	 		    x.estado_cliente_bill,
	 		    x.cp_cliente_bill,
	 		    x.cond_vta,
	 		    x.tipo_comprob,
	 		    x.fecha,
	 		    x.moneda_prov,
	 		    x.tasa,
	 		    x.tasa2,
	 		    x.orden_compra,
	 		    x.primary_salesrep_id,
	 		    x.nro_pedido,
	 		    x.fecha_vto,
	 		    x.term,
	 		    x.ac_batch_source_type,
	 		    x.exchange_rate,
	 		    x.address_id,
	 		    x.currency_code_descrip,
	 		    x.copia,
	 		    x.ingresos_brutos,
---------------------------------------------- 28/03/2011  CAE
	 		    Decode(x.cae_config,'x',x.cai_number,x.cae_number),
	 		    Decode(x.cae_config,'x',x.cai_due_date,x.cae_due_date),
          Decode(x.cae_config,'x','C.A.I. No.:','C.A.E. No.:'),
----------------------------------------------
	 		    x.currency_symbol,
	 		    x.source_id,
	 		    x.tipo_transaccion,
	 		    x.tipo_origen,
	 		    x.codigo_de_barras,
	 		    x.simbolo,
	 		    x.tipo,
	 		    x.tipo_comp,
	 		    x.contrato,
	 		    x.remito,
	 		    x.vendedor,
	 		    x.direccion_asociada,
	 		    x.fecha_inicio_activ,
          x.orden,
          l_instrucciones,
          l_ent_nombre,
          l_ent_direccion,
          l_ent_provincia,
          l_tpte_nombre,
          l_tpte_direccion,
          l_tpte_cuit,
          l_tpte_cond_iva,
          l_tpte_iibb);
   END LOOP;
   RETURN;
END gen_tabla_con_remito;



/*=========================================================================+
| GEN_TABLA_OT_IMP_REMITO                                                  |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_ot_imp_remito

IS CURSOR xx_cursor_ot_imp
  IS
    SELECT
        ctl_tax.customer_trx_id          trx_id,
        1                                orden,
        SUM(ctl_tax.extended_amount)     otros_impuestos,
        flv.meaning||' '||max(ctl_tax.tax_rate)||'%'  label_percepcion   --flv.meaning                      label_percepcion
    FROM
                XX_AR_AUX_CAB_REMITO         aux_cab,
                ra_customer_trx_lines ctl_inv_line,
                ra_customer_trx_lines ctl_inv_tax,
                ar_vat_tax            inv_vat,
                ra_customer_trx_lines ctl_line,
                ra_customer_trx_lines ctl_tax,
                ar_vat_tax            vat,
                jl_zz_ar_tx_categry_v cat,
                fnd_lookup_values     flv
    WHERE
              ctl_tax.customer_trx_id                = aux_cab.trx_id
      AND     aux_cab.orden                          <=1
      AND     ctl_tax.link_to_cust_trx_line_id       = ctl_line.customer_trx_line_id
      AND     ctl_tax.line_type                      = 'TAX'
      AND     ctl_tax.vat_tax_id                     = vat.vat_tax_id(+)
      AND     ctl_tax.previous_customer_trx_line_id  = ctl_inv_tax.customer_trx_line_id(+)
      AND     ctl_inv_tax.link_to_cust_trx_line_id   = ctl_inv_line.customer_trx_line_id (+)
      AND     ctl_inv_tax.vat_tax_id                 = inv_vat.vat_tax_id (+)
      AND     cat.tax_category_id                    = TO_NUMBER(vat.global_attribute1)
      AND     cat.tax_category                       LIKE 'VATP%'
      AND     flv.lookup_type                        = 'JLZZ_AR_TX_CATEGRY'
      AND     flv.lookup_code                        = cat.tax_category
      AND     flv.LANGUAGE                           = 'ESA'
    GROUP BY ctl_tax.customer_trx_id,
            flv.meaning,
            ctl_tax.tax_precedence,
            cat.tax_category,
            vat.tax_code,
            ctl_tax.tax_rate
    HAVING SUM(ctl_tax.extended_amount) != 0
  UNION ALL
    SELECT
        ctl_tax.customer_trx_id      trx_id,
        2                            orden,
        SUM(ctl_tax.extended_amount) otros_impuestos,
        -- SIRCIP 29/10/2026: leyenda segun Guia COMARB (general / falta de alta / no inscripto + jurisdiccion)
        CASE WHEN cat.tax_category = 'TOPSI'
             THEN apps.xx_sircip_pkg.leyenda(vat.tax_code, MAX(ctl_tax.tax_rate), ctl_tax.customer_trx_id)
             ELSE flv.meaning||' '||max(ctl_tax.tax_rate)||'%'
        END                          label_percepcion               --flv.meaning                  label_percepcion
    FROM
                XX_AR_AUX_CAB_REMITO         aux_cab,
                ra_customer_trx_lines ctl_inv_line,
                ra_customer_trx_lines ctl_inv_tax,
                ar_vat_tax            inv_vat,
                ra_customer_trx_lines ctl_line,
                ra_customer_trx_lines ctl_tax,
                ar_vat_tax            vat,
                jl_zz_ar_tx_categry_v cat,
                fnd_lookup_values     flv
    WHERE
              ctl_tax.customer_trx_id                = aux_cab.trx_id
      AND     aux_cab.orden                          <=1
      AND     ctl_tax.link_to_cust_trx_line_id       = ctl_line.customer_trx_line_id
      AND     ctl_tax.line_type                      = 'TAX'
      AND     ctl_tax.vat_tax_id                     = vat.vat_tax_id(+)
      AND     ctl_tax.previous_customer_trx_line_id  = ctl_inv_tax.customer_trx_line_id(+)
      AND     ctl_inv_tax.link_to_cust_trx_line_id   = ctl_inv_line.customer_trx_line_id (+)
      AND     ctl_inv_tax.vat_tax_id                 = inv_vat.vat_tax_id (+)
      AND     cat.tax_category_id                    = TO_NUMBER(vat.global_attribute1)
      AND     cat.tax_category                       NOT LIKE 'VATP%'
      AND     cat.tax_category                       NOT IN ('VAT', 'VATADDL')
      AND     flv.lookup_type                        = 'JLZZ_AR_TX_CATEGRY'
      AND     flv.lookup_code                        = cat.tax_category
      AND     flv.LANGUAGE                           = 'ESA'
    GROUP BY  ctl_tax.customer_trx_id,
              flv.meaning,
              ctl_tax.tax_precedence,
              cat.tax_category,
              vat.tax_code,
              ctl_tax.tax_rate
    HAVING SUM(ctl_tax.extended_amount) != 0;

  BEGIN
   FOR x IN xx_cursor_ot_imp
   LOOP
      INSERT INTO  XX_AR_AUX_OTROS_IMP
        ( trx_id,
          orden,
          otros_impuestos,
          label_percepcion)
      VALUES
        ( x.trx_id,
          x.orden,
          x.otros_impuestos,
          x.label_percepcion);
   END LOOP;
   RETURN;
END gen_tabla_ot_imp_remito;

/*============================================================================+
|                                        |
+============================================================================*/
FUNCTION descuentos(p_line_id IN NUMBER) RETURN number
IS
  v_descuento number;

BEGIN
  BEGIN
    SELECT Sum(ADJUSTED_AMOUNT)
    INTO  v_descuento
    FROM  oe_price_adjustments
    WHERE line_id = p_line_id
    AND   modifier_level_code = 'LINE'
    AND   Nvl(PRICING_GROUP_SEQUENCE,0) <> 5;    -- Fit0 12/11/2020

EXCEPTION
     WHEN OTHERS THEN v_descuento:=0;
    END;

    RETURN(Nvl(v_descuento,0));
END;

/*============================================================================+
|                                        |
+============================================================================*/
FUNCTION descuento4(p_customer_trx_id IN NUMBER) RETURN number
IS
  v_descuento number;

BEGIN
  BEGIN
    SELECT --SUM(Round(ADJUSTED_AMOUNT,2) * DECODE(types.type,'CM', ABS(lines.quantity_credited), lines.quantity_invoiced))
           Round(SUM(ADJUSTED_AMOUNT * DECODE(types.type,'CM', ABS(lines.quantity_credited), lines.quantity_invoiced)),2)
    INTO v_descuento
    FROM ra_customer_trx				 rct,
	       ra_customer_trx_lines	 lines,
         ra_cust_trx_types       types,
         oe_price_adjustments    s
    WHERE
	       rct.customer_trx_id = lines.customer_trx_id
         AND	rct.cust_trx_type_id = types.cust_trx_type_id
         AND lines.interface_line_attribute6 = s.line_id
         AND	lines.line_type				  = 'LINE'
         AND rct.customer_trx_id     = p_customer_trx_id --3999470 --3999469
         AND s.orig_sys_discount_ref like 'OE_PRICE_ADJUS%'
         AND s.list_line_type_code   = 'DIS'
         AND NVL(s.operand,0)        <> 0
         AND PRICING_GROUP_SEQUENCE = 5;  -- Fit0 12/11/2020 No se usa

EXCEPTION
     WHEN OTHERS THEN v_descuento:=0;
    END;

    RETURN(Nvl(v_descuento,0));
END;


END xx_ar_imp_facturas_pk;

/

SHOW ERRORS PACKAGE BODY bolinf.xx_ar_imp_facturas_pk

PROMPT >>> 2. Estado (esperado VALID)
SELECT owner, object_name, object_type, status, last_ddl_time
  FROM dba_objects
 WHERE owner = 'BOLINF' AND object_name = 'XX_AR_IMP_FACTURAS_PK';

PROMPT >>> 3. Errores de compilacion (esperado 0 filas)
SELECT type, line, position, text FROM dba_errors
 WHERE owner = 'BOLINF' AND name = 'XX_AR_IMP_FACTURAS_PK' ORDER BY sequence;

PROMPT >>> 4. Lineas con la llamada SIRCIP (esperado 2) y con hzl_ship (esperado 5)
SELECT line, TRIM(text) texto FROM dba_source
 WHERE owner = 'BOLINF' AND name = 'XX_AR_IMP_FACTURAS_PK' AND type = 'PACKAGE BODY'
   AND (UPPER(text) LIKE '%XX_SIRCIP_PKG.LEYENDA%' OR UPPER(text) LIKE '%HZL_SHIP%');

PROMPT >>> 5. Objetos invalidos que dependen del paquete
SELECT d.owner, d.name, d.type, o.status
  FROM dba_dependencies d, dba_objects o
 WHERE d.referenced_owner = 'BOLINF' AND d.referenced_name = 'XX_AR_IMP_FACTURAS_PK'
   AND o.owner = d.owner AND o.object_name = d.name AND o.object_type = d.type AND o.status <> 'VALID';

PROMPT ===== FIN =====
SPOOL OFF
