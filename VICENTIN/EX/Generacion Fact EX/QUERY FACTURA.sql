BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;




--UPDATE (
SELECT *
FROM XX_EX_ORDER_HEADERS_ALL
where org_id = 83
order by creation_date desc

WHERE HEADER_ID = 11843113
--) SET ATTRIBUTE3 = 'PRUEBA FOB'

--ATTRIBUTE3 ES LEYENDA FOB
--ATTRIBUTE4 ES LEYENDA CIF


 select nvl(attribute12,'ESA')
--	into l_retorno
  from hz_cust_acct_sites   --from ar_addresses_v
  where cust_account_id = :cust_account_id 
  and cust_acct_site_id = :cust_acct_site_id 
  and status = 'A';

select nvl(attribute12,'ESA')
--	into l_retorno
	from hz_cust_acct_sites   --from ar_addresses_v
	where address_id = :address_id;
	
	
SELECT   rct.trx_number                                trx_number
        ,SUBSTR(rct.trx_number, 3 )                    trx_number_dsp
        ,SUBSTR (rct.trx_number,1,1)                  letra_factura
        ,hca.account_number                              customer_number--,rcbill.customer_number                                    customer_number
        ,sitebill.location                                         sucursal_cliente
        ,substr(hzp.jgzz_fiscal_code, 1, 2)||'-'||substr(hzp.jgzz_fiscal_code, 3, 8)||'-'||hca.global_attribute12                  cuit_cliente     --                ,SUBSTR (rcbill.jgzz_fiscal_code, 1, 2)|| '-'|| SUBSTR (rcbill.jgzz_fiscal_code, 3, 8)|| '-'||rcbill.global_attribute12                cuit_cliente
        ,hcas.global_attribute8                             condicion_iva
        ,hzp.party_name                                      cliente_bill
        ,null                                                           cliente_ship                         -------------,rcship.customer_name                           cliente_ship
        ,RTRIM (hzl.address1)                              direccion_cliente_bill1
        ,RTRIM (hzl.address2)                              direccion_cliente_bill2
        ,RTRIM (hzl.address3)                              direccion_cliente_bill3
        ,null                                                           direccion_cliente_ship         --------------,RTRIM (raship.address1)|| ' '|| RTRIM (raship.address2)|| ' '|| RTRIM (raship.address3)                   direccion_cliente_ship
        ,hzl.city ||' - ' || hzl.province || ' '|| ft.territory_short_name                        loc_prov_cliente_bill
        ,hzl.state                                                   estado_cliente_bill
        ,hzl.postal_code                                        cp_cliente_bill
        ,hzl.county                                                comuna_cliente_bill
        ,hzl.country                                               pais_cliente_bill
        ,null                                                           giro_cliente_bill                    ---------        ,hzl.addressee                                       giro_cliente_bill
        ,null                                                           loc_cliente_ship                   ---------        ,raship.city|| ' '|| raship.state                  loc_cliente_ship
        ,null                                                           loc2_cliente_ship                 ---------        ,raship.postal_code||' '||raship.country    loc2_cliente_ship
        ,DECODE (TYPES.TYPE,'INV',rt.NAME,' ')    cond_vta
        ,rct.trx_number|| ' '||DECODE (TYPES.TYPE,'INV', 'FACTURA','CM', 'NOTA DE CREDITO','DM', 'NOTA DE DEBITO',' ')    tipo_comprob
        ,rct.trx_date                                                fecha
        ,rct.customer_trx_id                                    trx_id
        ,NVL(fc.symbol, rct.invoice_currency_code)         moneda_prov_dsp
        ,rct.invoice_currency_code                                   moneda_prov
        ,DECODE (rct.invoice_currency_code
                          ,:c_base_currency_code, '1'
                          ,rct.exchange_rate)                              tasa
        ,DECODE (rct.invoice_currency_code
                         ,:c_base_currency_code, 1
                         ,rct.exchange_rate*100)                    tasa2
        ,rct.purchase_order                                            orden_compra
        ,rct.comments                                                    guia_despacho
        ,rct.primary_salesrep_id                                      primary_salesrep_id
        ,rct.interface_header_attribute1                         nro_pedido
        ,rct.term_due_date                                             fecha_vto
        ,rct.term_id
        ,rt.description                                                     term
        ,rct.bill_to_contact_id                                        contact_id
        ,rbs.batch_source_type                                     ac_batch_source_type
        ,rct.internal_notes                                              instruccion
        ,rct.exchange_rate
        ,hcas.cust_acct_site_id                                     address_id         -----------,rabill.address_id   R12 
        ,hca.cust_account_id                                         cust_account_id                                                  -- 2014-01-06 cambio tabla para buscar idioma de facturacion
        ,null                                                                     taxpayer_id       ---------        , rcbill.jgzz_fiscal_code|| '-'|| rcbill.global_attribute12         taxpayer_id
        ,fc.description                                                     currency_code_descrip
        ,null                                                                     telefono_bill        --        , apv.area_code ||' '|| apv.phone_number         telefono_bill
        , flv.description                                                   copia
        , hca_dfv.XX_AR_NRO_INCR_IIBB                  ingresos_brutos
        , fc.symbol                                                          currency_symbol
        , DECODE(rbs.batch_source_type, 'INV', rbs.global_attribute1, rbs.batch_source_id )  source_id
        , fc.symbol                                                         currency_symbol
        , DECODE(types.type
                         , 'DM', 'DEBITAMOS'
                         ,'CM', 'ACREDITAMOS'
                         , NULL )                                              accion
        , DECODE(types.type
                         , 'DM', 'DEBE'
                         ,'CM', 'HABER'
                         , NULL )                                              debe_haber               
        , DECODE(types.type
                         , 'DM', 'NOTA DE DEBITO'
                         ,'CM', 'NOTA DE CREDITO'
                         , NULL )                                                tipo_transaccion
        , rbs.batch_source_type                                        tipo_origen
-------------------------------------------------------------------------------------------------------------------
        ,rct.global_attribute17                                                                                          cai_number
        ,TO_CHAR(fnd_date.canonical_to_date(rct.global_Attribute18), 'DD/MM/RR')            cai_due_date
        ,substr(bolinf.xx_ar_barcode_pk.get_cae_num_bar_code(rbs.batch_source_id, types.cust_trx_type_id, rct.customer_trx_id),1,40)   codigo_de_barras
-------------------------------------------------------------------------------------------------------------------
        ,decode(nvl(rct.invoice_currency_code,'PES'),'PES','$',rct.invoice_currency_code) Simbolo
        ,nvl(rct.invoice_currency_code,'PES')                  invoice_currency_code
        ,rct.term_due_date                                               fecha_vencimiento
        ,types.type                                                            tipo
       ,types.attribute1                                                     tipo_comp
       ,NVL(rct_ex.condicion_pago_lookup_code,' ')     condicion_pago
       ,NVL(rct_ex.attribute2,'x')                                      carta_de_credito
----------------------------------------------------
       ,null  as banco_cuenta                                          ---------       ,NVL(bank.bank_account_name_alt,'Cuenta')           banco_cuenta
       ,null  as banco_descripcion                                   ---------       ,NVL(bank.description, ' ')                                      banco_descripcion
       ,null  as banco_nombre                                         ---------       ,NVL(branch.bank_name,' ')                                   banco_nombre
       ,null  as banco_ciudad                                          ---------       ,NVL(branch.bank_branch_name,' ')                       banco_ciudad
       ,BOLINF.XX_REPORTES_PKG.REPLACEXMLSPECIALCHARS(replace(NVL(bank.bank_account_name_alt,'Cuenta'),'á','a'))           banco_cuenta          --         ,'.'||NVL(bank.bank_account_name_alt,'Cuenta')           banco_cuenta
        ,NVL(bank.description, '.')                                      banco_descripcion
        ,NVL(branch.bank_name,'.')                                   banco_nombre
        ,NVL(branch.bank_branch_name,'.')                       banco_ciudad    
----------------------------------------------------
       ,NVL(rct.fob_point,' ')                                             incoterm
       ,NVL(rct_ex.attribute3,' ')                                       destino_fob
       ,NVL(rct_ex.attribute4,' ')                                       destino_incoterm
       ,DECODE( SIGN( rct.trx_date - To_date(fnd_profile.Value('XX_AR_FECHA_QR'),'DD/MM/RRRR')),1,'QR',-1,'CB',0,'QR','ER') qrcb      
FROM     
         ra_batch_sources                   rbs
--        ,ra_addresses                          rabill
--        ,ra_addresses                          raship
--        ,ar_addresses_v                      idioma_cli
--        ,ra_customers                          rcbill
--        ,ra_customers                          rcship
        ,ra_terms                                  rt
        ,ra_customer_trx                      rct
        ,ra_cust_trx_types                   types
        ,hz_cust_site_uses                 sitebill     --,ra_site_uses                   sitebill  R12
,hz_cust_acct_sites             hcas
,hz_cust_accounts              hca
,hz_parties                           hzp        
,hz_party_sites                     hzps
,hz_locations                        hzl
,fnd_territories_vl                 ft
,hz_cust_accounts_dfv         hca_dfv
        ,hz_cust_site_uses              siteship     --,ra_site_uses                   siteship  R12
--        ,ar_phones_v                          apv
        ,fnd_currencies_vl                   fc
--        ,fnd_territories_tl                      ft
        ,fnd_lookup_values_vl            flv
--        ,hz_cust_accounts_dfv           hca_dfv
--        ,hz_cust_Accounts                  hca
        ,xx_ex_customer_trx                rct_ex
----------------------------------------------------
--        ,ap_bank_accounts_all            bank
--        ,ap_bank_branches            branch
       ,ce_bank_accounts            bank
       ,ce_bank_branches_v          branch
----------------------------------------------------
WHERE   
              rbs.batch_source_id         = rct.batch_source_id
              AND      rct.bill_to_site_use_id      = sitebill.site_use_id
---              
              AND sitebill.cust_acct_site_id        = hcas.cust_acct_site_id
              AND hcas.cust_account_id            = hca.cust_account_id
              AND hca.party_id                         = hzp.party_id    
              AND hcas.party_site_id                 = hzps.party_site_id          
              AND hzps.location_id                    = hzl.location_id       
              AND ft.territory_code                    = hzl.country (+)                         
              AND hca.ROWID                          = hca_dfv.row_id            
-----                
              AND      rct.ship_to_site_use_id    = siteship.site_use_id(+)                       
--AND      rct.bill_to_site_use_id        = sitebill.site_use_id
--AND      rct.ship_to_site_use_id      = siteship.site_use_id(+)
--AND      rabill.address_id                 = sitebill.address_id
--AND      raship.address_id(+)           = siteship.address_id
--AND      rcbill.customer_id               = rct.bill_to_customer_id
--AND      rcship.customer_id(+)         = rct.ship_to_customer_id
AND      rct.cust_trx_type_id            = TYPES.cust_trx_type_id
--AND      rabill.status                         = 'A'
AND      rt.term_id(+)                        = rct.term_id
AND      fc.currency_code               = rct.invoice_currency_code
--AND      hca.ROWID                       = hca_dfv.row_id
--AND      hca.cust_account_id          = rcbill.customer_id
--AND      apv.owner_table_name (+) = 'HZ_PARTY_SITES'
--AND      apv.owner_table_id(+)        = rabill.party_site_id
--AND      apv.primary_flag(+)             = 'Y'
--AND      apv.phone_type(+)             = 'GEN'
--AND      apv.status(+)                      = 'A'
--AND      ft.territory_code                  = rabill.country (+)
--------------------------------------------------------------------------------------------------------------------------------------------
--AND      ft.language                            = nvl(idioma_cli.attribute12,'ESA')
--AND      idioma_cli.address_id         = rabill.address_id
--------------------------------------------------------------------------------------------------------------------------------------------
AND      rct_ex.customer_trx_id(+)    = NVL(rct.customer_trx_id, 0)
----------------------------------------------------
--AND      bank.bank_account_id(+)   = NVL(rct_ex.attribute1, 0)
--AND      branch.bank_branch_id(+)  = NVL(bank.bank_branch_id, 0)
AND      bank.bank_account_id(+)   =  NVL(rct_ex.attribute1, 0)  --10192
AND      branch.branch_party_id(+) = bank.bank_branch_id
----------------------------------------------------
AND      rct.trx_number                     >=NVL(:P_INVOICE_NUM_FROM, rct.trx_number) 
AND      rct.trx_number                     <=NVL(:P_INVOICE_NUM_TO,      rct.trx_number)
AND      rct.trx_date                          >=NVL(:P_DATE_FROM, rct.trx_date)
AND      rct.trx_date                          <=NVL(:P_DATE_TO, rct.trx_date)
AND      rct.batch_source_id            = NVL (:P_BATCH_SOURCE, rct.batch_source_id)
AND      flv.lookup_type                   = 'XX_AR_TRANSACTION_COPIES'
AND      flv.lookup_code                 <= NVL(:P_CANTIDAD_COPIAS, 3)
AND      types.type                           = :P_IMPRESION_ND_NC 
--Modificacion Factura Electronica----------------------------------------------------------------------------------------
AND ((rbs.global_attribute20 = 'CAE EXPORTACION' AND NVL(rct.global_attribute17, 'NULO') <> 'NULO' AND NVL(rct.global_attribute18, 'NULO') <> 'NULO' ) OR NVL(rbs.global_attribute20, 'NULO') <> 'CAE EXPORTACION')
---------------------------------------------------------------------------------------------------------------------------------------------
&CP_R12
ORDER BY trx_number, flv.lookup_code;




/*
SELECT   rct.trx_number                                trx_number
        ,SUBSTR(rct.trx_number, 3 )                  trx_number_dsp
        ,SUBSTR (rct.trx_number,1,1)                letra_factura
        ,rcbill.customer_number                          customer_number
        ,sitebill.location			       sucursal_cliente
        ,SUBSTR (rcbill.jgzz_fiscal_code,1,2)
          || '-'
          || SUBSTR (rcbill.jgzz_fiscal_code,3,8)
          || '-'
          || rcbill.global_attribute12                       cuit_cliente
        ,rabill.global_attribute8                            condicion_iva
        ,rcbill.customer_name                             cliente_bill
        ,rcship.customer_name                           cliente_ship
        ,RTRIM (rabill.address1)                         direccion_cliente_bill1
        ,RTRIM (rabill.address2)                         direccion_cliente_bill2
        ,RTRIM (rabill.address3)                         direccion_cliente_bill3
        ,RTRIM (raship.address1)
          || ' '
          || RTRIM (raship.address2)
          || ' '
          || RTRIM (raship.address3)                   direccion_cliente_ship
        ,rabill.city || ' - ' 
          || rabill.province || ' ' 
          || ft.territory_short_name                        loc_prov_cliente_bill
        ,rabill.state                                              estado_cliente_bill
        ,rabill.postal_code                                  cp_cliente_bill
        ,rabill.county                                           comuna_cliente_bill
        ,rabill.country                                          pais_cliente_bill
        ,rabill.addressee                                     giro_cliente_bill
        ,raship.city
          || ' '
          || raship.state                                        loc_cliente_ship
        ,raship.postal_code
          ||' '|| raship.country                                loc2_cliente_ship
        ,DECODE (TYPES.TYPE
                          ,'INV'
                          ,rt.NAME,' ')                          cond_vta
        , rct.trx_number|| ' '
            ||DECODE (TYPES.TYPE
                             ,'INV', 'FACTURA'
                             ,'CM', 'NOTA DE CREDITO'
                             ,'DM', 'NOTA DE DEBITO'
                             ,' ')                                                  tipo_comprob
        ,rct.trx_date                                                        fecha
        ,rct.customer_trx_id                                            trx_id
        ,NVL(fc.symbol, rct.invoice_currency_code)      moneda_prov_dsp
        ,rct.invoice_currency_code                                moneda_prov
        ,DECODE (rct.invoice_currency_code
                          ,:c_base_currency_code, '1'
                          ,rct.exchange_rate)                          tasa
        ,DECODE (rct.invoice_currency_code
                         ,:c_base_currency_code, 1
                         ,rct.exchange_rate*100)                    tasa2
        ,rct.purchase_order                                            orden_compra
        ,rct.comments                                                     guia_despacho
        ,rct.primary_salesrep_id                                      primary_salesrep_id
        ,rct.interface_header_attribute1                         nro_pedido
        ,rct.term_due_date                                             fecha_vto
        ,rct.term_id
        ,rt.description	                                                   term
        ,rct.bill_to_contact_id                                         contact_id
        ,rbs.batch_source_type                                      ac_batch_source_type
        ,rct.internal_notes                                               instruccion
        ,rct.exchange_rate
        ,rabill.address_id
        , rcbill.jgzz_fiscal_code
           || '-'|| rcbill.global_attribute12                             taxpayer_id
        ,fc.description                                                     currency_code_descrip
--        , apv.area_code ||' '|| apv.phone_number         telefono_bill
        , flv.description                                                   copia
        , hca_dfv.XX_AR_NRO_INCR_IIBB                  ingresos_brutos
        , fc.symbol                                                                                                                      currency_symbol
        , DECODE(rbs.batch_source_type, 'INV', rbs.global_attribute1, rbs.batch_source_id )  source_id
        , fc.symbol                                                                                                                      currency_symbol
        , DECODE(types.type
                         , 'DM', 'DEBITAMOS'
                         ,'CM', 'ACREDITAMOS'
                         , NULL )                                              accion
        , DECODE(types.type
                         , 'DM', 'DEBE'
                         ,'CM', 'HABER'
                         , NULL )                                              debe_haber               
        , DECODE(types.type
                         , 'DM', 'NOTA DE DEBITO'
                         ,'CM', 'NOTA DE CREDITO'
                         , NULL )                                              tipo_transaccion
        , rbs.batch_source_type                                       tipo_origen
-------------------------------------------------------------------------------------------------------------------
        , rct.global_attribute17                                                                                                     cai_number
        , TO_CHAR(fnd_date.canonical_to_date(rct.global_Attribute18), 'DD/MM/RR')            cai_due_date
       ,substr(bolinf.xx_ar_barcode_pk.get_cae_num_bar_code(rbs.batch_source_id, types.cust_trx_type_id, rct.customer_trx_id),1,40)   codigo_de_barras
-------------------------------------------------------------------------------------------------------------------
        ,decode(nvl(rct.invoice_currency_code,'PES'),'PES','$',rct.invoice_currency_code) Simbolo
        ,nvl(rct.invoice_currency_code,'PES')                  invoice_currency_code
        ,rct.term_due_date                                               fecha_vencimiento
        ,types.type                                                            tipo
       ,types.attribute1                                                     tipo_comp
       ,NVL(rct_ex.condicion_pago_lookup_code,' ')      condicion_pago
       ,NVL(rct_ex.attribute2,'x')                                       carta_de_credito
       ,NVL(bank.bank_account_name_alt,'Cuenta')	     banco_cuenta
       ,NVL(bank.description, ' ')                                      banco_descripcion
       ,NVL(branch.bank_name,' ')		     banco_nombre
       ,NVL(branch.bank_branch_name,' ')	     banco_ciudad
       ,NVL(rct.fob_point,' ')                                             incoterm
       ,NVL(rct_ex.attribute3,' ')                                       destino_fob
       ,NVL(rct_ex.attribute4,' ')                                       destino_incoterm
FROM     
         ra_batch_sources                   rbs
        ,ra_addresses                          rabill
        ,ra_addresses                          raship
        ,ar_addresses_v                      idioma_cli
        ,ra_customers                          rcbill
        ,ra_customers                          rcship
        ,ra_terms                                  rt
        ,ra_customer_trx                      rct
        ,ra_cust_trx_types                   types
        ,ra_site_uses                           sitebill
        ,ra_site_uses                           siteship
        ,ar_phones_v                          apv
        ,fnd_currencies_vl                   fc
        ,fnd_territories_tl                      ft
        ,fnd_lookup_values_vl            flv
        ,hz_cust_accounts_dfv           hca_dfv
        ,hz_cust_Accounts                  hca
        ,xx_ex_customer_trx                rct_ex
        ,ap_bank_accounts_all	        bank
        ,ap_bank_branches	        branch
WHERE   
              rbs.batch_source_id         = rct.batch_source_id
AND      rct.bill_to_site_use_id        = sitebill.site_use_id
AND      rct.ship_to_site_use_id      = siteship.site_use_id(+)
AND      rabill.address_id                 = sitebill.address_id
AND      raship.address_id(+)           = siteship.address_id
AND      rcbill.customer_id               = rct.bill_to_customer_id
AND      rcship.customer_id(+)         = rct.ship_to_customer_id
AND      rct.cust_trx_type_id            = TYPES.cust_trx_type_id
AND      rabill.status                         = 'A'
AND      rt.term_id(+)                        = rct.term_id
AND      fc.currency_code               = rct.invoice_currency_code
AND      hca.ROWID                       = hca_dfv.row_id
AND      hca.cust_account_id          = rcbill.customer_id
AND      apv.owner_table_name (+) = 'HZ_PARTY_SITES'
AND      apv.owner_table_id(+)        = rabill.party_site_id
AND      apv.primary_flag(+)             = 'Y'
AND      apv.phone_type(+)             = 'GEN'
AND      apv.status(+)                      = 'A'
AND      ft.territory_code                  = rabill.country (+)
--------------------------------------------------------------------------------------------------------------------------------------------
AND      ft.language	                        = nvl(idioma_cli.attribute12,'ESA')
AND      idioma_cli.address_id         = rabill.address_id
--------------------------------------------------------------------------------------------------------------------------------------------
AND      rct_ex.customer_trx_id(+)    = NVL(rct.customer_trx_id, 0)
AND      bank.bank_account_id(+)   = NVL(rct_ex.attribute1, 0)
AND      branch.bank_branch_id(+)  = NVL(bank.bank_branch_id, 0)
AND      rct.trx_number                     >=NVL(:P_INVOICE_NUM_FROM, rct.trx_number) 
AND      rct.trx_number                     <=NVL(:P_INVOICE_NUM_TO,      rct.trx_number)
AND      rct.trx_date                          >=NVL(:P_DATE_FROM, rct.trx_date)
AND      rct.trx_date                          <=NVL(:P_DATE_TO, rct.trx_date)
AND      rct.batch_source_id            = NVL (:P_BATCH_SOURCE, rct.batch_source_id)
AND      flv.lookup_type                   = 'XX_AR_TRANSACTION_COPIES'
AND      flv.lookup_code                 <= NVL(:P_CANTIDAD_COPIAS, 3)
AND      types.type                           = :P_IMPRESION_ND_NC 
--Modificacion Factura Electronica----------------------------------------------------------------------------------------
AND ((rbs.global_attribute20 = 'CAE EXPORTACION' 
          AND NVL(rct.global_attribute17, 'NULO') <> 'NULO' 
          AND NVL(rct.global_attribute18, 'NULO') <> 'NULO' )  
    OR NVL(rbs.global_attribute20, 'NULO') <> 'CAE EXPORTACION')
---------------------------------------------------------------------------------------------------------------------------------------------
ORDER BY trx_number, flv.lookup_code
*/
	


/* Formatted on 19/2/2026 15:47:18 (QP5 v5.318) */
  SELECT ORDER_NUMBER,
         TRANSACTION_TYPE,
         LINE_NUMBER,
         NRO_PERMISO,
         LINEA_ENTREGA,
         ITEM_CODE,
         ITEM_DESCRIPTION,
         CANT_SOLICITADA_ORIGEN,
         UOM_ORIGEN_DSP,
         CANT_SOLICITADA,
         UOM_DSP,
         CANT_SELECCIONADA,
         PICKED_GROSS_QUANTITY,
         NUMBER_OF_PACKAGES,
         TARE,
         SUBINVENTORY,
         LOT_NUMBER,
         DEPOSITO,
         SELECT_PARA_FACTURACION,
         FACTURADO_FLAG,
         FACTURACION_COMPLETA_FLAG,
         TRX_NUMBER,
         ROW_ID,
         PACKING_LIST_LINE_ID,
         PACKING_LIST_HEADER_ID,
         DELIVERY_DETAIL_ID,
         CUSTOMER_ID,
         CUSTOMER_NAME,
         TRANSACTION_TYPE_ID,
         HEADER_ID,
         LINE_ID,
         INVENTORY_ITEM_ID,
         ORGANIZATION_ID,
         CUSTOMER_TRX_LINE_ID,
         SALESREP_ID,
         DATE_REQUESTED,
         SHIP_TO_ORG_ID,
         SHIPPING_METHOD_CODE,
         FOB_POINT_CODE,
         MARCA,
         CODIGO_PUERTO_DESTINO,
         TIPO_EMBARQUE_LOOKUP_CODE,
         CODIGO_ADUANA_INTERVINIENTE,
         CODIGO_ADUANA_SALIDA,
         MODO_FACTURACION_LOOKUP_CODE,
         SHIP_TOLERANCE_ABOVE,
         CURRENCY_CODE,
         REQUESTED_QUANTITY_UOM_ORIGEN,
         REQUESTED_QUANTITY_UOM,
         CONSIGNACION_PERMISO_EMB_ID,
         ATTRIBUTE1,
         ATTRIBUTE2,
         ATTRIBUTE3,
         ATTRIBUTE4,
         ATTRIBUTE5,
         ATTRIBUTE6,
         ATTRIBUTE7,
         ATTRIBUTE8,
         ATTRIBUTE9,
         ATTRIBUTE10,
         ATTRIBUTE11,
         ATTRIBUTE12,
         ATTRIBUTE13,
         ATTRIBUTE14,
         ATTRIBUTE15,
         CONTEXT,
         LAST_UPDATE_DATE,
         LAST_UPDATED_BY,
         LAST_UPDATE_LOGIN,
         CREATION_DATE,
         CREATED_BY,
         PROGRAM_APPLICATION_ID,
         PROGRAM_ID,
         PROGRAM_UPDATE_DATE,
         REQUEST_ID,
         ORG_ID
    FROM XX_EX_PACKING_LIST_LINES_V
   WHERE (PACKING_LIST_HEADER_ID = '24065')
ORDER BY ORDER_NUMBER,
         LINE_NUMBER,
         NRO_PERMISO,
         LINEA_ENTREGA
         
         
/* Formatted on 19/2/2026 16:15:20 (QP5 v5.318) */
SELECT GROUP_ID,
       CUSTOMER_NAME,
       BILL_ADDRESS,
       TRANSACTION_NAME,
       BATCH_SOURCE_NAME,
       TERM_NAME,
       PURCHASE_ORDER,
       CURRENCY_CODE,
       FACTURACION_ID,
       BILL_CUSTOMER_ID,
       SHIP_ADDRESS_ID,
       BILL_ADDRESS_ID
  FROM XX_EX_FACTURACION_PREVIEW_V
 WHERE (FACTURACION_ID = '4097')         
 
 
 XX_EX_FACT_LINES_PK
 
 XX_EX_FACTURACION_PUB_PK
 
 
 select x.*, x.rowid
 from ra_interface_lines_all x
 where creation_date like sysdate
 
 select *
 from XX_AR_LIN_MGR_EX
 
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
                  (select odl.SHIPPED_QUANTITY2 || ' ' || SHIPPING_QUANTITY_UOM2
                    from ra_customer_trx_lines_v racl, oe_order_lines_all odl
                    where  racl.oe_header_id = odl.header_id
                    and racl.sales_order_line = odl.line_number
                    and racl.customer_trx_id = lin.customer_trx_id
                    and racl.customer_trx_line_id = lin.customer_trx_line_id
                    and odl.SHIPPED_QUANTITY2 != 0) uom_secundaria
                  --SUM(NVL(Cantidad,0))    as   cantidad,
                  --SUM(NVL(Subtotal,0))     as   subtotal
FROM       BOLINF.XX_AR_LIN_MGR_EX lin
WHERE    lin.customer_trx_id   =  :trx_id
                  &CP_R12
ORDER BY
                  line_number,
	  codigo_item, 
                  lote
select secondary_uom_code
from mtl_system_items msi
where msi.organization_id != 101
and rownum = 1
and msi.segment1 = 'JUGO003'


select odl.SHIPPED_QUANTITY2 || ' ' || SHIPPING_QUANTITY_UOM2
from ra_customer_trx_lines_v racl, oe_order_lines odl
where  racl.oe_header_id = odl.header_id
and racl.sales_order_line = odl.line_number
and racl.customer_trx_id = 10056359 
and odl.SHIPPED_QUANTITY2 != 0

customer_trx_line_id = 269169481


select *
from ra_customer_trx_lines_v
where customer_trx_line_id = 269169481

select *
from MTL_UOM_CONVERSIONS 
where uom_code = 'T3'

select *
from MTL_UNITS_OF_MEASURE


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
from ra_interface_lines_all
where org_id = 164



SELECT cotizacion
--  INTO v_cotizacion
  FROM xx_ex_permisos_embarque_all
 WHERE permiso_embarque_id = :permiso_embarque_id;
 
 
 
 SELECT  efl.line_id,
        ef.fecha_facturacion,
        epel.permiso_embarque_id,
        eoh.fecha_base_cv_lookup_code,
        eoh.condicion_pago_lookup_code,
        eoh.condicion_pago_trx_id,
        eoh.precio_revisable_flag,
        SUM(efl.cantidad_facturada) cantidad_facturada,
        SUM(epll.picked_gross_quantity) cantidad_facturada_bruta,
        --> Acvera - 21-JUL-2005 - Issue 74.
        SUM(epll.tare) cantidad_facturada_tara,
        ef.calculo_cptos_factura_flag,
        --> Acvera - 21-JUL-2005 - Fin modificacion <--
        efl.facturacion_id,
        ooh.fob_point_code condicion_venta
FROM    xx_ex_permisos_emb_lineas epel,
        xx_ex_order_headers       eoh,
        oe_order_headers        ooh,
        oe_order_lines          ool,
        xx_ex_packing_list_lines  epll,
        xx_ex_facturacion         ef,
        xx_ex_facturacion_lineas  efl
WHERE   efl.facturacion_id         = :p_facturacion_id
  AND   eoh.header_id              = ool.header_id
  AND   ooh.header_id              = ool.header_id
  AND   ool.line_id                = efl.line_id
  AND   epll.packing_list_line_id  = efl.packing_list_line_id
  AND   efl.facturacion_id         = ef.facturacion_id
  AND   epel.permiso_emb_linea_id  = efl.permiso_emb_linea_id
  AND   :p_modo_facturacion <> 'PRE_FAC'
GROUP BY efl.line_id,
        eoh.fecha_base_cv_lookup_code,
        ef.fecha_facturacion,
        epel.permiso_embarque_id,
        eoh.condicion_pago_lookup_code,
        eoh.condicion_pago_trx_id,
        eoh.precio_revisable_flag,
        --> Acvera - 21-JUL-2005 - Issue 74.
        ef.calculo_cptos_factura_flag,
        --> Acvera - 21-JUL-2005 - Fin Modificacion.
        efl.facturacion_id,
        ooh.fob_point_code
UNION
SELECT  efl.line_id,
        ef.fecha_facturacion,
        epel.permiso_embarque_id,
        eoh.fecha_base_cv_lookup_code,
        eoh.condicion_pago_lookup_code,
        eoh.condicion_pago_trx_id,
        eoh.precio_revisable_flag,
        SUM(efl.cantidad_facturada) cantidad_facturada,
        Sum(Nvl(epel.ordered_quantity, Nvl(ool.shipped_quantity, ool.ordered_quantity))) cantidad_facturada_bruta,
        --> Acvera - 21-JUL-2005 - Issue 74.
        Sum(Nvl(epel.ordered_quantity, Nvl(ool.shipped_quantity, ool.ordered_quantity))) cantidad_facturada_tara,
        ef.calculo_cptos_factura_flag,
        --> Acvera - 21-JUL-2005 - Fin modificacion <--
        efl.facturacion_id,
        ooh.fob_point_code condicion_venta
FROM    xx_ex_permisos_emb_lineas epel,
        xx_ex_order_headers       eoh,
        oe_order_headers        ooh,
        oe_order_lines          ool,
        xx_ex_facturacion         ef,
        xx_ex_facturacion_lineas  efl
WHERE   efl.facturacion_id         = :p_facturacion_id
  AND   eoh.header_id              = ool.header_id
  AND   ooh.header_id              = ool.header_id
  AND   ool.line_id                = efl.line_id
  AND   efl.facturacion_id         = ef.facturacion_id
  AND   epel.permiso_emb_linea_id  = efl.permiso_emb_linea_id
  AND NOT EXISTS (SELECT 1
                  FROM ra_customer_trx_lines rctl
                  WHERE rctl.interface_line_attribute6 = ool.line_id
                  AND   rctl.interface_line_context = 'ORDER ENTRY')
  AND   :p_modo_facturacion  = 'PRE_FAC'
GROUP BY efl.line_id,
        eoh.fecha_base_cv_lookup_code,
        ef.fecha_facturacion,
        epel.permiso_embarque_id,
        eoh.condicion_pago_lookup_code,
        eoh.condicion_pago_trx_id,
        eoh.precio_revisable_flag,
        --> Acvera - 21-JUL-2005 - Issue 74.
        ef.calculo_cptos_factura_flag,
        --> Acvera - 21-JUL-2005 - Fin Modificacion.
        efl.facturacion_id,
        ooh.fob_point_code
        
        
        xx_ex_error_pk
        
select *
from xx_debug_messages
where debug_sequence > 1675008792
order by debug_sequence asc


SELECT *
FROM RA_INTERFACE_LINES_ALL
WHERE ORG_ID = 164


Line ID:47237377

Line ID:47237376

Line ID:47237375


SELECT *
FROM OE_ORDER_LINES_ALL
WHERE LINE_ID IN (
47237375,
47237376,
47237377)


SELECT  ril.interface_line_attribute6 line_id,
        ril.interface_line_id,
        ril.currency_code,
        ril.unit_selling_price,
        ril.orig_system_bill_customer_id,
        ril.orig_system_ship_address_id,
        ril.orig_system_bill_address_id,
        ril.cust_trx_type_id,
        ril.warehouse_id,
        ril.inventory_item_id,
        ril.memo_line_id,
        ril.attribute3 concepto_id
        -- ADR 07/02/21  BEGIN
        , ril.attribute12
        , ril.attribute13
        , ril.attribute14
        , ril.attribute15
        -- ADR 07/02/21  END
FROM    ra_interface_lines_ALL ril
WHERE   ril.interface_line_attribute6 = :p_line_id
--ADR
--AND     ril.header_attribute1 IS NULL
AND     ril.header_attribute8 IS NULL
AND     interface_status != 'P';


47237375
47237376
47237377


SELECT *
FROM xx_ex_facturacion_lineas_ALL
WHERE ORG_ID = 164


SELECT *
FROM RA_CUSTOMER_TRX_ALL
WHERE ORG_ID = 164
AND TRX_NUMBER LIKE 'E%'
ORDER BY CREATION_DATE DESC


SELECT *
FROM XX_INV_REMITOS_IMPRESOS
WHERE WAYBILL_AIRBILL = 'R-0075-28012026'


SELECT *
FROM FND_CONCURRENT_REQUESTS
WHERE REQUEST_ID = 216506331


select *
from ra_customer_trx_all
where trx_number in (
'E-0075-00000004',
'E-0075-00000006'
)



select *
from ra_customer_trx_lines_all
where customer_trx_id in (
10056359,
10057357
)




SELECT   rct.trx_number                                trx_number
        ,SUBSTR(rct.trx_number, 3 )                    trx_number_dsp
        ,SUBSTR (rct.trx_number,1,1)                  letra_factura
        ,hca.account_number                              customer_number--,rcbill.customer_number                                    customer_number
        ,sitebill.location                                         sucursal_cliente
        ,substr(hzp.jgzz_fiscal_code, 1, 2)||'-'||substr(hzp.jgzz_fiscal_code, 3, 8)||'-'||hca.global_attribute12                  cuit_cliente     --                ,SUBSTR (rcbill.jgzz_fiscal_code, 1, 2)|| '-'|| SUBSTR (rcbill.jgzz_fiscal_code, 3, 8)|| '-'||rcbill.global_attribute12                cuit_cliente
        ,hcas.global_attribute8                             condicion_iva
        ,hzp.party_name                                      cliente_bill
        ,null                                                           cliente_ship                         -------------,rcship.customer_name                           cliente_ship
        ,RTRIM (hzl.address1)                              direccion_cliente_bill1
        ,RTRIM (hzl.address2)                              direccion_cliente_bill2
        ,RTRIM (hzl.address3)                              direccion_cliente_bill3
        ,null                                                           direccion_cliente_ship         --------------,RTRIM (raship.address1)|| ' '|| RTRIM (raship.address2)|| ' '|| RTRIM (raship.address3)                   direccion_cliente_ship
        ,hzl.city ||' - ' || hzl.province || ' '|| ft.territory_short_name                        loc_prov_cliente_bill
        ,hzl.state                                                   estado_cliente_bill
        ,hzl.postal_code                                        cp_cliente_bill
        ,hzl.county                                                comuna_cliente_bill
        ,hzl.country                                               pais_cliente_bill
        ,null                                                           giro_cliente_bill                    ---------        ,hzl.addressee                                       giro_cliente_bill
        ,null                                                           loc_cliente_ship                   ---------        ,raship.city|| ' '|| raship.state                  loc_cliente_ship
        ,null                                                           loc2_cliente_ship                 ---------        ,raship.postal_code||' '||raship.country    loc2_cliente_ship
        ,DECODE (TYPES.TYPE,'INV',rt.NAME,' ')    cond_vta
        ,rct.trx_number|| ' '||DECODE (TYPES.TYPE,'INV', 'FACTURA','CM', 'NOTA DE CREDITO','DM', 'NOTA DE DEBITO',' ')    tipo_comprob
        ,rct.trx_date                                                fecha
        ,rct.customer_trx_id                                    trx_id
        ,NVL(fc.symbol, rct.invoice_currency_code)         moneda_prov_dsp
        ,rct.invoice_currency_code                                   moneda_prov
        ,DECODE (rct.invoice_currency_code
                          ,:c_base_currency_code, '1'
                          ,rct.exchange_rate)                              tasa
        ,DECODE (rct.invoice_currency_code
                         ,:c_base_currency_code, 1
                         ,rct.exchange_rate*100)                    tasa2
        ,rct.purchase_order                                            orden_compra
        ,rct.comments                                                    guia_despacho
        ,rct.primary_salesrep_id                                      primary_salesrep_id
        ,rct.interface_header_attribute1                         nro_pedido
        ,rct.term_due_date                                             fecha_vto
        ,rct.term_id
        ,rt.description                                                     term
        ,rct.bill_to_contact_id                                        contact_id
        ,rbs.batch_source_type                                     ac_batch_source_type
        ,rct.internal_notes                                              instruccion
        ,rct.exchange_rate
        ,hcas.cust_acct_site_id                                     address_id         -----------,rabill.address_id   R12 
        ,hca.cust_account_id                                        cust_account_id                                                  -- 2014-01-06 cambio tabla para buscar idioma de facturacion
        ,null                                                                     taxpayer_id       ---------        , rcbill.jgzz_fiscal_code|| '-'|| rcbill.global_attribute12         taxpayer_id
        ,fc.description                                                     currency_code_descrip
        ,null                                                                     telefono_bill        --        , apv.area_code ||' '|| apv.phone_number         telefono_bill
        , flv.description                                                   copia
        , hca_dfv.XX_AR_NRO_INCR_IIBB                  ingresos_brutos
        , fc.symbol                                                          currency_symbol
        , DECODE(rbs.batch_source_type, 'INV', rbs.global_attribute1, rbs.batch_source_id )  source_id
        , fc.symbol                                                         currency_symbol
        , DECODE(types.type
                         , 'DM', 'DEBITAMOS'
                         ,'CM', 'ACREDITAMOS'
                         , NULL )                                              accion
        , DECODE(types.type
                         , 'DM', 'DEBE'
                         ,'CM', 'HABER'
                         , NULL )                                              debe_haber               
        , DECODE(types.type
                         , 'DM', 'NOTA DE DEBITO'
                         ,'CM', 'NOTA DE CREDITO'
                         , NULL )                                                tipo_transaccion
        , rbs.batch_source_type                                        tipo_origen
-------------------------------------------------------------------------------------------------------------------
        ,rct.global_attribute17                                                                                          cai_number
        ,TO_CHAR(fnd_date.canonical_to_date(rct.global_Attribute18), 'DD/MM/RR')            cai_due_date
        ,substr(bolinf.xx_ar_barcode_pk.get_cae_num_bar_code(rbs.batch_source_id, types.cust_trx_type_id, rct.customer_trx_id),1,40)   codigo_de_barras
-------------------------------------------------------------------------------------------------------------------
        ,decode(nvl(rct.invoice_currency_code,'PES'),'PES','$',rct.invoice_currency_code) Simbolo
        ,nvl(rct.invoice_currency_code,'PES')                  invoice_currency_code
        ,rct.term_due_date                                               fecha_vencimiento
        ,types.type                                                            tipo
       ,types.attribute1                                                     tipo_comp
       ,NVL(rct_ex.condicion_pago_lookup_code,' ')     condicion_pago
       ,NVL(rct_ex.attribute2,'x')                                      carta_de_credito
----------------------------------------------------
       ,null  as banco_cuenta                                          ---------       ,NVL(bank.bank_account_name_alt,'Cuenta')           banco_cuenta
       ,null  as banco_descripcion                                   ---------       ,NVL(bank.description, ' ')                                      banco_descripcion
       ,null  as banco_nombre                                         ---------       ,NVL(branch.bank_name,' ')                                   banco_nombre
       ,null  as banco_ciudad                                          ---------       ,NVL(branch.bank_branch_name,' ')                       banco_ciudad
       ,BOLINF.XX_REPORTES_PKG.REPLACEXMLSPECIALCHARS(replace(NVL(bank.bank_account_name_alt,'Cuenta'),'á','a'))           banco_cuenta          --         ,'.'||NVL(bank.bank_account_name_alt,'Cuenta')           banco_cuenta
        ,NVL(bank.description, '.')                                      banco_descripcion
        ,NVL(branch.bank_name,'.')                                   banco_nombre
        ,NVL(branch.bank_branch_name,'.')                       banco_ciudad    
----------------------------------------------------
       ,NVL(rct.fob_point,' ')                                             incoterm
       ,NVL(rct_ex.attribute3,' ')                                       destino_fob
       ,NVL(rct_ex.attribute4,' ')                                       destino_incoterm
       ,DECODE( SIGN( rct.trx_date - To_date(fnd_profile.Value('XX_AR_FECHA_QR'),'DD/MM/RRRR')),1,'QR',-1,'CB',0,'QR','ER') qrcb      
FROM     
ra_batch_sources                   rbs
,ra_terms                                  rt
,ra_customer_trx                      rct
,ra_cust_trx_types                   types
,hz_cust_site_uses                 sitebill     --,ra_site_uses                   sitebill  R12
,hz_cust_acct_sites             hcas
,hz_cust_accounts              hca
,hz_parties                           hzp        
,hz_party_sites                     hzps
,hz_locations                        hzl
,fnd_territories_vl                 ft
,hz_cust_accounts_dfv         hca_dfv
,hz_cust_site_uses              siteship     --,ra_site_uses                   siteship  R12
,fnd_currencies_vl                   fc
,fnd_lookup_values_vl            flv
,xx_ex_customer_trx                rct_ex
----------------------------------------------------
,ce_bank_accounts            bank
,ce_bank_branches_v          branch
----------------------------------------------------
WHERE   
              rbs.batch_source_id         = rct.batch_source_id
              AND      rct.bill_to_site_use_id      = sitebill.site_use_id
              AND sitebill.cust_acct_site_id        = hcas.cust_acct_site_id
              AND hcas.cust_account_id            = hca.cust_account_id
              AND hca.party_id                         = hzp.party_id    
              AND hcas.party_site_id                 = hzps.party_site_id          
              AND hzps.location_id                    = hzl.location_id       
              AND ft.territory_code                    = hzl.country (+)                         
              AND hca.ROWID                          = hca_dfv.row_id            
              AND      rct.ship_to_site_use_id    = siteship.site_use_id(+)                       
AND      rct.cust_trx_type_id            = TYPES.cust_trx_type_id
AND      rt.term_id(+)                        = rct.term_id
AND      fc.currency_code               = rct.invoice_currency_code
--------------------------------------------------------------------------------------------------------------------------------------------
AND      rct_ex.customer_trx_id(+)    = NVL(rct.customer_trx_id, 0)
----------------------------------------------------
AND      bank.bank_account_id(+)   =  NVL(rct_ex.attribute1, 0)  --10192
AND      branch.branch_party_id(+) = bank.bank_branch_id
----------------------------------------------------
AND      rct.trx_number                     >=NVL(:P_INVOICE_NUM_FROM, rct.trx_number) 
AND      rct.trx_number                     <=NVL(:P_INVOICE_NUM_TO,      rct.trx_number)
AND      rct.trx_date                          >=NVL(:P_DATE_FROM, rct.trx_date)
AND      rct.trx_date                          <=NVL(:P_DATE_TO, rct.trx_date)
AND      rct.batch_source_id            = NVL (:P_BATCH_SOURCE, rct.batch_source_id)
AND      flv.lookup_type                   = 'XX_AR_TRANSACTION_COPIES'
AND      flv.lookup_code                 <= NVL(:P_CANTIDAD_COPIAS, 3)
AND      types.type                           = :P_IMPRESION_ND_NC 
--Modificacion Factura Electronica----------------------------------------------------------------------------------------
AND ((rbs.global_attribute20 = 'CAE EXPORTACION' AND NVL(rct.global_attribute17, 'NULO') <> 'NULO' AND NVL(rct.global_attribute18, 'NULO') <> 'NULO' ) OR NVL(rbs.global_attribute20, 'NULO') <> 'CAE EXPORTACION')
---------------------------------------------------------------------------------------------------------------------------------------------
ORDER BY trx_number, flv.lookup_code;


  SELECT con.*--COUNT(LINES.CUSTOMER_TRX_LINE_ID)
--	INTO l_lineas
	FROM
		ra_customer_trx						trx,
		ra_cust_trx_types					types,
		ra_customer_trx_lines			lines,
		mtl_system_items					items,
		oe_order_lines						ol,
		wsh_deliverables_v				d,
    xx_ex_conceptos           con
	WHERE
		lines.customer_trx_id				= trx.customer_trx_id
		AND	types.cust_trx_type_id	= trx.cust_trx_type_id
		AND ol.line_id(+)					  = NVL(lines.interface_line_attribute6,0)
		AND d.source_line_id(+) 		= ol.line_id
		AND d.source_header_id(+) 	= ol.header_id
		AND	lines.line_type				 	= 'LINE'
		AND trx.customer_trx_id			= :trx_id
		AND lines.inventory_item_id	= items.inventory_item_id(+) 
		AND lines.interface_line_attribute10  = items.organization_id (+)
		AND con.concepto_id(+)                = lines.attribute3
		AND con.org_id                        = lines.org_id
--		AND UPPER(NVL(con.concepto,' '))      like('FLETE%');
		
		
  SELECT Nvl(sum(TO_NUMBER(Decode(fnd_profile.Value('ICX_NUMERIC_CHARACTERS'), ',.', REPLACE(NVL(rct_ex.attribute5,'0'), '.', ','), NVL(rct_ex.attribute5,'0')))),0) PP
--		INTO l_flete_forzado
		FROM	xx_ex_customer_trx rct_ex
		WHERE rct_ex.customer_trx_id  = :trx_id;		
		
		
SELECT NVL(
    SUM(
        TO_NUMBER(
            REPLACE(
                REPLACE(
                    NVL(rct_ex.attribute5, '0'),
                    '.',   -- 1ro: eliminar separador de miles (punto)
                    ''
                ),
                ',',       -- 2do: reemplazar coma decimal por punto
                '.'
            )
        )
    ), 0
) AS PP
FROM xx_ex_customer_trx rct_ex
WHERE rct_ex.customer_trx_id = :trx_id;		
		
SELECT *
FROM xx_ex_customer_trx
WHERE CUSTOMER_TRX_ID = 10057357		


10056359
10057357

SELECT *
FROM xx_ex_conceptos


select *
from ra_customer_trx_all
where trx_number in (
'E-0075-00000004',
'E-0075-00000006'
)



select *
from ra_customer_trx_lines_all
where customer_trx_id in (
10056359,
10057357
)

SELECT *
FROM wsh_deliverables_v
WHERE SOURCE_LINE_ID IN (
47237369,
47237370,
47237371
)

SELECT NVL(
    SUM(
        CASE fnd_profile.VALUE('ICX_NUMERIC_CHARACTERS')
            WHEN ',.'  -- decimal=coma, miles=punto  (ej: 1.234,56)
            THEN TO_NUMBER(NVL(rct_ex.attribute5,'0'), '999G999G999D99', 'NLS_NUMERIC_CHARACTERS='',.''')
            ELSE       -- decimal=punto, miles=coma  (ej: 1,234.56)
                 TO_NUMBER(NVL(rct_ex.attribute5,'0'), '999G999G999D99', 'NLS_NUMERIC_CHARACTERS=''.,''')
        END
    ), 0
) AS PP
FROM xx_ex_customer_trx rct_ex
WHERE rct_ex.customer_trx_id = :trx_id;


SELECT *--
--  INTO v_cotizacion
  FROM xx_ex_permisos_embarque_all
  where permiso_embarque_id = 23489
  
  
SELECT  efl.line_id,
        ef.fecha_facturacion,
        epel.permiso_embarque_id,
        eoh.fecha_base_cv_lookup_code,
        eoh.condicion_pago_lookup_code,
        eoh.condicion_pago_trx_id,
        eoh.precio_revisable_flag,
        SUM(efl.cantidad_facturada) cantidad_facturada,
        SUM(epll.picked_gross_quantity) cantidad_facturada_bruta,
        --> Acvera - 21-JUL-2005 - Issue 74.
        SUM(epll.tare) cantidad_facturada_tara,
        ef.calculo_cptos_factura_flag,
        --> Acvera - 21-JUL-2005 - Fin modificacion <--
        efl.facturacion_id,
        ooh.fob_point_code condicion_venta
FROM    xx_ex_permisos_emb_lineas epel,
        xx_ex_order_headers       eoh,
        oe_order_headers        ooh,
        oe_order_lines          ool,
        xx_ex_packing_list_lines  epll,
        xx_ex_facturacion         ef,
        xx_ex_facturacion_lineas  efl
WHERE   efl.facturacion_id         = :p_facturacion_id
  AND   eoh.header_id              = ool.header_id
  AND   ooh.header_id              = ool.header_id
  AND   ool.line_id                = efl.line_id
  AND   epll.packing_list_line_id  = efl.packing_list_line_id
  AND   efl.facturacion_id         = ef.facturacion_id
  AND   epel.permiso_emb_linea_id  = efl.permiso_emb_linea_id
  AND   :p_modo_facturacion <> 'PRE_FAC'
GROUP BY efl.line_id,
        eoh.fecha_base_cv_lookup_code,
        ef.fecha_facturacion,
        epel.permiso_embarque_id,
        eoh.condicion_pago_lookup_code,
        eoh.condicion_pago_trx_id,
        eoh.precio_revisable_flag,
        --> Acvera - 21-JUL-2005 - Issue 74.
        ef.calculo_cptos_factura_flag,
        --> Acvera - 21-JUL-2005 - Fin Modificacion.
        efl.facturacion_id,
        ooh.fob_point_code
UNION
SELECT  efl.line_id,
        ef.fecha_facturacion,
        epel.permiso_embarque_id,
        eoh.fecha_base_cv_lookup_code,
        eoh.condicion_pago_lookup_code,
        eoh.condicion_pago_trx_id,
        eoh.precio_revisable_flag,
        SUM(efl.cantidad_facturada) cantidad_facturada,
        Sum(Nvl(epel.ordered_quantity, Nvl(ool.shipped_quantity, ool.ordered_quantity))) cantidad_facturada_bruta,
        --> Acvera - 21-JUL-2005 - Issue 74.
        Sum(Nvl(epel.ordered_quantity, Nvl(ool.shipped_quantity, ool.ordered_quantity))) cantidad_facturada_tara,
        ef.calculo_cptos_factura_flag,
        --> Acvera - 21-JUL-2005 - Fin modificacion <--
        efl.facturacion_id,
        ooh.fob_point_code condicion_venta
FROM    xx_ex_permisos_emb_lineas epel,
        xx_ex_order_headers       eoh,
        oe_order_headers        ooh,
        oe_order_lines          ool,
        xx_ex_facturacion         ef,
        xx_ex_facturacion_lineas  efl
WHERE   efl.facturacion_id         = :p_facturacion_id
  AND   eoh.header_id              = ool.header_id
  AND   ooh.header_id              = ool.header_id
  AND   ool.line_id                = efl.line_id
  AND   efl.facturacion_id         = ef.facturacion_id
  AND   epel.permiso_emb_linea_id  = efl.permiso_emb_linea_id
  AND NOT EXISTS (SELECT 1
                  FROM ra_customer_trx_lines rctl
                  WHERE rctl.interface_line_attribute6 = ool.line_id
                  AND   rctl.interface_line_context = 'ORDER ENTRY')
  AND   :p_modo_facturacion  = 'PRE_FAC'
GROUP BY efl.line_id,
        eoh.fecha_base_cv_lookup_code,
        ef.fecha_facturacion,
        epel.permiso_embarque_id,
        eoh.condicion_pago_lookup_code,
        eoh.condicion_pago_trx_id,
        eoh.precio_revisable_flag,
        --> Acvera - 21-JUL-2005 - Issue 74.
        ef.calculo_cptos_factura_flag,
        --> Acvera - 21-JUL-2005 - Fin Modificacion.
        efl.facturacion_id,
        ooh.fob_point_code;  
  
SELECT  ec.concepto,
        ec.concepto_id,
        efd.precio_unit_moneda_pedido,
        ec.memo_line_id,
        ec.utiliza_memo_line_flag,
        ec.descripcion,
        efd2.precio_unitario_total,
        --> Acvera - 22-JUL-2005 - Issue 74
        NULL tipo_concepto,
        efd.fob_detail_id
        --> Acvera - 22-JUL-2005 - Fin Modificacion.
FROM    xx_ex_fob_details_all efd,
        xx_ex_conceptos_all    ec,
         (SELECT round(SUM(precio_unit_moneda_pedido),10) precio_unitario_total
            FROM   xx_ex_fob_details_all
          WHERE  line_id           = xx_ex_gral_pk.get_source_line_id(:p_line_id)
            AND    permiso_embarque_id = :p_permiso_embarque_id
            AND    afecta_fob = 'Y'  /** NORA **/
        ) efd2
WHERE   efd.line_id             = xx_ex_gral_pk.get_source_line_id(:p_line_id)
AND     efd.permiso_embarque_id = :p_permiso_embarque_id
AND     ec.concepto_id          = efd.concepto_id
AND     efd.afecta_fob          = 'Y'
--fgm
UNION ALL
SELECT  ec.concepto,
        ec.concepto_id,
        efd.precio_unit_moneda_pedido,
        ec.memo_line_id,
        ec.utiliza_memo_line_flag,
        ec.descripcion,
        efd2.precio_unitario_total,
        --> Acvera - 22-JUL-2005 - Issue 74
        NULL tipo_concepto,
        efd.fob_detail_id
        --> Acvera - 22-JUL-2005 - Fin Modificacion.
FROM    xx_ex_fob_details_all efd,
        xx_ex_conceptos_all    ec,
         (SELECT round(SUM(precio_unit_moneda_pedido),10) precio_unitario_total
            FROM   xx_ex_fob_details_all
          WHERE  line_id           = :p_line_id
            AND    permiso_embarque_id = :p_permiso_embarque_id
            AND    afecta_fob = 'Y'  /** NORA **/
        ) efd2
WHERE   efd.line_id             = :p_line_id
AND     efd.permiso_embarque_id = :p_permiso_embarque_id
AND     ec.concepto_id          = efd.concepto_id
AND     efd.afecta_fob          = 'Y'
--> Acvera - 21-JUL-2005 - Issue 74.
--  Se agrega este select, para levantar la linea correspondiente a Aviso 7.
UNION ALL
SELECT  ec.concepto,     -- ojo, es el concepto de aviso7
        ec.concepto_id,  -- ojo, es el concepto_id de aviso7
        NULL,            -- efd.precio_unit_moneda_pedido,
        ec.memo_line_id, -- aviso7 no soporta memo_lines
        ec.utiliza_memo_line_flag,
        ec.descripcion,  -- Descripcion de Aviso7
        NULL,             -- efd2.precio_unitario_total
        'AVISO7' tipo_concepto,
        NULL
FROM    xx_ex_cptos_por_cond_venta eccv,
        xx_ex_conceptos_all        ec
WHERE   eccv.condicion_venta    = :p_condicion_venta
AND     eccv.nivel              = 'FACTURACION'
AND     eccv.concepto_id        = ec.concepto_id
AND     TRUNC(SYSDATE) <= NVL(TRUNC(ec.fecha_inactivo),SYSDATE) -- recupera conceptos activos
AND     :p_calculo_cptos_factura_flag = 'Y';  


select *
from xx_ex_facturacion


select *
from xx_ex_fob_details_all
where org_id = 164
and permiso_embarque_id = 23489


SELECT * 
FROM XX_DEBUG_MESSAGES
ORDER BY DEBUG_SEQUENCE ASC