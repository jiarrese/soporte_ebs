BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;



SELECT 
                                                    trx_number,
	 		    to_number(trx_id) as trx_id,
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
                                                    leyenda_cae_cai,
	 		    cai_number,
	 		    cai_due_date,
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
			xx4540,
			subsidio
FROM              BOLINF.XX_AR_AUX_CAB
ORDER BY     trx_number, 
                        orden



/*
SELECT   rct.trx_number                                                 trx_number
                ,SUBSTR(rct.trx_number, 3 )                           trx_number_dsp
                ,SUBSTR (rct.trx_number, 1, 1)                       letra_factura
                ,nvl(sitebill.location, rcbill.customer_number)    location
                ,rcbill.customer_number                                   customer_number
--                ,rcbill.orig_system_reference                            orig_system_reference
                ,SUBSTR (rcbill.jgzz_fiscal_code, 1, 2)
                                  || '-'|| SUBSTR (rcbill.jgzz_fiscal_code, 3, 8)
                                  || '-'||rcbill.global_attribute12            cuit_cliente
               ,rabill.global_attribute8                                      condicion_iva
               ,rcbill.customer_name                                       cliente_bill
--               ,rcship.customer_name                                     cliente_ship
               ,RTRIM (rabill.address1)                                   direccion_cliente_bill1
               ,RTRIM (rabill.address2)                                   direccion_cliente_bill2
               ,RTRIM (rabill.address3)                                   direccion_cliente_bill3
               ,RTRIM (raship.address1)
                             || ' '|| RTRIM (raship.address2)
                             || ' '|| RTRIM (raship.address3)             direccion_cliente_ship
               ,rabill.city|| ' - ' || rabill.province 
                             || ' '   || ft.territory_short_name               loc_prov_cliente_bill
               ,rabill.state                                                         estado_cliente_bill
               ,rabill.postal_code                                             cp_cliente_bill
--               ,rabill.county                                                     comuna_cliente_bill
--               ,rabill.country                                                    pais_cliente_bill
--               ,rabill.addressee                                               giro_cliente_bill
--               ,raship.city||' '||raship.state                                 loc_cliente_ship
--               ,raship.postal_code||' '||raship.country               loc2_cliente_ship
               ,DECODE (types.type,'INV', rt.NAME,' ')           cond_vta
               ,rct.trx_number|| ' '
                                      ||DECODE (TYPES.TYPE
                                                       ,'INV', 'FACTURA'
                                                       ,'CM', 'NOTA DE CREDITO'
                                                       ,'DM', 'NOTA DE DEBITO'
                                                       ,' ')                             tipo_comprob
              ,rct.trx_date                                                        fecha
              ,rct.customer_trx_id                                            trx_id
--              ,NVL(fc.symbol, rct.invoice_currency_code)      moneda_prov_dsp
              ,rct.invoice_currency_code                                moneda_prov
              ,DECODE (rct.invoice_currency_code
                ,:c_base_currency_code, '1'
                ,rct.exchange_rate) tasa
              ,DECODE (rct.invoice_currency_code
                  ,:c_base_currency_code, 1
                  ,rct.exchange_rate*100) tasa2
              ,rct.purchase_order        orden_compra
--              ,rct.comments guia_despacho
              ,rct.primary_salesrep_id primary_salesrep_id
              ,rct.interface_header_attribute1 nro_pedido
              ,rct.term_due_date fecha_vto
              ,rt.description term
--              ,rct.bill_to_contact_id contact_id
              ,rbs.batch_source_type ac_batch_source_type
--              ,rct.internal_notes instruccion
              ,rct.exchange_rate
              ,rabill.address_id
--              ,rcbill.jgzz_fiscal_code
--                || '-'
--                || rcbill.global_attribute12 taxpayer_id
             ,fc.description currency_code_descrip
--            , apv.area_code ||' '|| apv.phone_number telefono_bill
            , flv.description                     copia
            , hca_dfv.XX_AR_NRO_INCR_IIBB              ingresos_brutos
            , rbs.global_attribute8                                                                                                                                     cai_number
            , TO_CHAR(fnd_date.canonical_to_date(rbs.global_Attribute9), 'DD/MM/RR')                                              cai_due_date
            , fc.symbol                                                                                                                                                        currency_symbol
            , DECODE(rbs.batch_source_type, 'INV', rbs.global_attribute1, rbs.batch_source_id )                                     source_id
--            , fc.symbol                                       currency_symbol
--            , DECODE(types.type
--                         , 'DM', 'DEBITAMOS'
--                         ,'CM', 'ACREDITAMOS'
--                         , NULL )                        Accion
--            , DECODE(types.type
--                         , 'DM', 'DEBE'
--                         ,'CM', 'HABER'
--                         , NULL )                        Debe_Haber               
            , DECODE(types.type
                         , 'DM', 'NOTA DE DEBITO'
                         ,'CM', 'NOTA DE CREDITO'
                         , NULL )                         Tipo_Transaccion
            , rbs.batch_source_type                  Tipo_Origen
            ,substr(bolinf.xx_ar_barcode_pk.get_num_bar_code (rbs.batch_source_id, types.cust_trx_type_id, rct.customer_trx_id),1,40)   codigo_de_barras
            ,decode(rct.invoice_currency_code,'PES','$','U$S') Simbolo
--            ,rct.term_due_date fecha_vencimiento
           ,types.type  tipo
           ,types.attribute1     tipo_comp
           ,nvl(rct.ct_reference,' ') as contrato
           ,bolinf.xx_ar_imp_facturas_pk.buscar_remitos(rct.customer_trx_id) as remito
           ,nvl(vend.name,' ') as vendedor
           ,nvl(rbs.attribute1,'x') as direccion_asociada
           ,rbs.attribute2 as fecha_inicio_activ
FROM     
         ra_batch_sources                   rbs
        ,ra_addresses                          rabill
        ,ra_addresses                          raship
        ,ra_customers                          rcbill
        ,ra_customers                          rcship
        ,ra_terms                                  rt
        ,ra_customer_trx                      rct
        ,ra_cust_trx_types                   types
        ,ra_site_uses                           sitebill
        ,ra_site_uses                           siteship
        ,ar_phones_v                           apv
        ,fnd_currencies_vl                   fc
        ,fnd_territories_vl                     ft
        ,fnd_lookup_values_vl            flv
        ,hz_cust_accounts_dfv           hca_dfv
        ,hz_cust_Accounts                  hca
        ,ra_salesreps                            vend
WHERE   
              rbs.batch_source_id      = rct.batch_source_id
AND      rct.complete_flag           = 'Y'
AND      rct.bill_to_site_use_id   = sitebill.site_use_id
AND      rct.ship_to_site_use_id = siteship.site_use_id(+)
AND      rabill.address_id            = sitebill.address_id
AND      raship.address_id(+)      = siteship.address_id
AND      rcbill.customer_id          = rct.bill_to_customer_id
AND      rcship.customer_id(+)    = rct.ship_to_customer_id
AND      rct.cust_trx_type_id       = TYPES.cust_trx_type_id
AND      rabill.status                    = 'A'
AND      rt.term_id(+)                   = rct.term_id
AND      fc.currency_code          = rct.invoice_currency_code
AND      hca.ROWID                  = hca_dfv.row_id
AND      hca.cust_account_id     = rcbill.customer_id
AND      apv.owner_table_name (+) = 'HZ_PARTY_SITES'
AND      apv.owner_table_id(+)        = rabill.party_site_id
AND      apv.primary_flag(+)             = 'Y'
AND      apv.phone_type(+)             = 'GEN'
AND      apv.status(+)                      = 'A'
AND      ft.territory_code                  = rabill.country (+)
AND      rct.primary_salesrep_id       = vend.salesrep_id (+)
AND      rct.trx_number               BETWEEN NVL(:P_INVOICE_NUM_FROM, rct.trx_number) AND NVL(:P_INVOICE_NUM_TO, rct.trx_number)
AND      rct.trx_date                   BETWEEN NVL (:P_DATE_FROM, rct.trx_date) AND NVL (:P_DATE_TO, rct.trx_date)
AND      rct.batch_source_id      = NVL (:P_BATCH_SOURCE, rct.batch_source_id)
AND      flv.lookup_type             = 'XX_AR_TRANSACTION_COPIES'
AND      flv.lookup_code            <= NVL(:P_CANTIDAD_COPIAS, 3)
AND      types.type                     = :P_IMPRESION_ND_NC
ORDER BY trx_number, flv.lookup_code
*/

bolinf.xx_ar_imp_facturas_pk.gen_tabla


SELECT *
FROM XX_AR_AUX_CAB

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
                ,(rtrim(hzl_ship.address1) || ' ' || 
                  rtrim(hzl_ship.address2) || ' ' ||
                  --rtrim(hzl_ship.address3) || ' ' ||
                  hzl_ship.city||' - '|| hzl_ship.province  
                  )                                                               direccion_cliente_ship  --               ,RTRIM (raship.address1)|| ' '|| RTRIM (raship.address2)|| ' '|| RTRIM (raship.address3)     direccion_cliente_ship
                ,hzl.city||' - '|| hzl.province||' '|| ft.territory_short_name     loc_prov_cliente_bill   --               ,rabill.city|| ' - ' || rabill.province|| ' '   || ft.territory_short_name                                        loc_prov_cliente_bill
                ,hzl.state                                                         estado_cliente_bill       --               ,rabill.state                                                      estado_cliente_bill
                ,hzl.postal_code                                               cp_cliente_bill              --               ,rabill.postal_code                                            cp_cliente_bill
                ,DECODE (types.type,'INV', rt.NAME,' ')               cond_vta
                ,rct.trx_number|| ' '||DECODE (TYPES.TYPE,'INV', 'FACTURA','CM', 'NOTA DE CREDITO','DM', 'NOTA DE DEBITO',' ') tipo_comprob
               ,rct.trx_date                                                     fecha
               ,rct.customer_trx_id                                          customer_trx_id
               ,rct.invoice_currency_code                                 moneda_prov
               ,1 AS                                                               tasa
               ,DECODE (rct.invoice_currency_code, :p_base_currency_code, 1, rct.exchange_rate*100) tasa2
               ,rct.purchase_order                                          orden_compra
               ,rct.primary_salesrep_id                                   primary_salesrep_id
               ,rct.interface_header_attribute1                        nro_pedido
               ,rct.interface_header_attribute2                        tipo_pedido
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
              ,xx_ar_imp_facturas_pk.buscar_remitos(rct.customer_trx_id) remito
              ,nvl(vend.name,' ')                                          vendedor
              ,nvl(rbs.attribute1,'x')                                     direccion_asociada
              ,rbs.attribute2                                              fecha_inicio_activ
              ,rbs.attribute2                                              attribute2
              ,flv.lookup_code                                             orden
              ,CASE
               WHEN rct.attribute_category = 'XXRG4540' THEN
                    CASE
                    WHEN types.type IN ('CM','DM') THEN
                        NULL--get_desc_trx_typy(rct.attribute5,NULL)||' '||rct.attribute6||rct.attribute7
                    END
               WHEN (rct.interface_header_context = 'ORDER ENTRY' AND types.type IN ('CM','DM')) THEN
                    NULL--get_xx4540_om_value(rct.interface_header_attribute6)
               WHEN (interface_header_attribute2 = 'Refacturacion Hidrofilo DTC')                THEN
                    NULL--get_shipping_instructions(rct.interface_header_attribute1,rct.interface_header_attribute2)
               END   xx4540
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
              /* cambios*/  
              ,hz_cust_acct_sites             hcas_ship
              ,hz_cust_accounts               hca_ship
              ,hz_parties                         hzp_ship
              ,hz_party_sites                   hzps_ship
              ,hz_locations                      hzl_ship
        WHERE
              rbs.batch_source_id                    = rct.batch_source_id
              AND sitebill.cust_acct_site_id        = hcas.cust_acct_site_id
              AND hcas.cust_account_id            = hca.cust_account_id
              AND hca.party_id                         = hzp.party_id
              AND hcas.party_site_id                 = hzps.party_site_id
              AND hzps.location_id                    = hzl.location_id
              AND ft.territory_code                    = hzl.country (+)
              AND hca.ROWID                           = hca_dfv.row_id
              /* cambios */
              AND siteship.cust_acct_site_id        = hcas_ship.cust_acct_site_id (+)
              AND hcas_ship.cust_account_id            = hca_ship.cust_account_id (+)
              AND hca_ship.party_id                         = hzp_ship.party_id (+)
              AND hcas_ship.party_site_id                 = hzps_ship.party_site_id (+)
              AND hzps_ship.location_id                    = hzl_ship.location_id (+)    
              /* cambios */          
              AND      rct.batch_source_id         = NVL (:p_batch_source, rct.batch_source_id)
              AND      rct.trx_number              BETWEEN NVL(:p_invoice_num_from, rct.trx_number) AND NVL(:p_invoice_num_to, rct.trx_number)
              AND      rct.trx_date                BETWEEN NVL(:p_date_from, rct.trx_date) AND NVL (:p_date_to, rct.trx_date)
              ---------------------------------------------- 28/03/2011  CAE
              AND      rct.global_attribute17      IS NOT NULL
              AND      rct.global_attribute18      IS NOT NULL
              ----------------------------------------------
              AND      rct.complete_flag            = 'Y'
              AND      rct.primary_salesrep_id   = vend.salesrep_id (+)
              AND      rct.bill_to_site_use_id      = sitebill.site_use_id
              AND      rct.ship_to_site_use_id    = siteship.site_use_id (+)
              AND      rct.cust_trx_type_id         = TYPES.cust_trx_type_id
              AND      types.type                       = :p_impresion_nd_nc
              AND      rt.term_id(+)                  = rct.term_id
              AND      fc.currency_code             = rct.invoice_currency_code
              AND      flv.lookup_type                = 'XX_AR_TRANSACTION_COPIES'
              AND      flv.lookup_code               <=NVL(:p_cantidad_copias, Nvl(rbs.attribute3,2));


SELECT *
FROM ra_cust_trx_types

SELECT *
FROM RA_CUSTOMER_TRX
WHERE TRX_NUMBER = 'A-0033-00056598'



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
               ,DECODE (rct.invoice_currency_code, :p_base_currency_code, 1, rct.exchange_rate*100) tasa2
               ,rct.purchase_order                                          orden_compra
               ,rct.primary_salesrep_id                                   primary_salesrep_id
               ,rct.interface_header_attribute1                        nro_pedido
               ,rct.interface_header_attribute2                        tipo_pedido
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
              ,xx_ar_imp_facturas_pk.buscar_remitos(rct.customer_trx_id) remito
              ,nvl(vend.name,' ')                                          vendedor
              ,nvl(rbs.attribute1,'x')                                     direccion_asociada
              ,rbs.attribute2                                              fecha_inicio_activ
              ,rbs.attribute2                                              attribute2
              ,flv.lookup_code                                             orden
              ,CASE
               WHEN rct.attribute_category = 'XXRG4540' THEN
                    CASE
                    WHEN types.type IN ('CM','DM') THEN
                        1--get_desc_trx_typy(rct.attribute5,NULL)||' '||rct.attribute6||rct.attribute7
                    END
               WHEN (rct.interface_header_context = 'ORDER ENTRY' AND types.type IN ('CM','DM')) THEN
                    1--get_xx4540_om_value(rct.interface_header_attribute6)
               WHEN (interface_header_attribute2 = 'Refacturacion Hidrofilo DTC')                THEN
                    1--get_shipping_instructions(rct.interface_header_attribute1,rct.interface_header_attribute2)
               END   xx4540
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
              AND      rct.batch_source_id         = NVL (:p_batch_source, rct.batch_source_id)
              AND      rct.trx_number              BETWEEN NVL(:p_invoice_num_from, rct.trx_number) AND NVL(:p_invoice_num_to, rct.trx_number)
              AND      rct.trx_date                BETWEEN NVL(:p_date_from, rct.trx_date) AND NVL (:p_date_to, rct.trx_date)
              ---------------------------------------------- 28/03/2011  CAE
              AND      rct.global_attribute17      IS NOT NULL
              AND      rct.global_attribute18      IS NOT NULL
              ----------------------------------------------
              AND      rct.complete_flag            = 'Y'
              AND      rct.primary_salesrep_id   = vend.salesrep_id (+)
              AND      rct.bill_to_site_use_id      = sitebill.site_use_id
              AND      rct.ship_to_site_use_id    = siteship.site_use_id(+)
              AND      rct.cust_trx_type_id         = TYPES.cust_trx_type_id
              AND      types.type                       = :p_impresion_nd_nc
              AND      rt.term_id(+)                  = rct.term_id
              AND      fc.currency_code             = rct.invoice_currency_code
              AND      flv.lookup_type                = 'XX_AR_TRANSACTION_COPIES'
              AND      flv.lookup_code               <=NVL(:p_cantidad_copias, Nvl(rbs.attribute3,2));