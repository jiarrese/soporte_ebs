BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
--    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


/* Formatted on 9/6/2026 17:59:43 (QP5 v5.318) */
  SELECT TIPO,
         ORG_ID,
         ORGANIZACION,
         NUMERO,
         CUIT,
         SITE,
         USO_SITE,
         NOMBRE,
         FECHA_CLI_PROV,
         FECHA_SITE,
         CIUDAD,
         DIRECCION,
         CP,
         CUENTA_HABILITADA,
         SITE_HABILITADO,
         CLASIFICACION_CUENTA,
         CATEGORIA_SITE,
         SITE_PRIMARIO_AP,
         CLASE_CONTRIBUYENTE,
         COMB_CONTABLE,
         CANAL
    FROM BOLINF.XX_AP_AR_PROV_CLI_V
   WHERE     1 = 1
         AND (nombre LIKE 'BUYANOR%Hidro%')
         AND ((tipo LIKE 'PROV' OR uso_site NOT LIKE 'SHIP'))
ORDER BY NOMBRE,
         ORGANIZACION,
         TIPO,
         SITE,
         USO_SITE
         
         
bolinf.xx_ar_cot_pk.xx_genera_archivo         



select distinct 
 wnd.delivery_id
,wdd.ship_to_site_use_id
,re.waybill_airbill as remito
,to_char(trunc(re.creation_date),'YYYYMMDD') as fecha_emision
,'91' as codigo_dgi                                                                                              --  10/05/2019  Cambio formato a partir del 03/06/2019		
,'091' as codigo_dgi                                                                                            --  10/05/2019  Cambio formato a partir del 03/06/2019		
,' R' as tipo
,'0'||substr(re.waybill_airbill,3,4) as prefijo
,substr(re.waybill_airbill,3,4) as prefijo_old
,substr(re.waybill_airbill,8,8) as numero
,to_char(trunc(re.creation_date),'YYYYMMDD') as fecha_salida_transporte
,' ' as hora_salida_transporte
,'E' as sujeto_generador
-- DESTINO
,nvl(party.global_attribute9,'DOMESTIC_ORIGIN') as destinatario_nac_extrang
,'0' as destinatario_consumidor_final
,' '  as destinatario_tipo_documento
,' '  as destinatario_documento
,decode(substr(party.party_name,1,49), 'BUYANOR S.A. - Dep.Hidrofilo - CUIT.3058712102-2', '30587121022', (nvl(party.jgzz_fiscal_code,' ')||cust.global_attribute12)) as destinatario_cuit
,substr(party.party_name,1,49)  as  destinatario_razon_social
,'1'  as destinatario_tenedor
,Substr(Nvl( translate(loc.address1, '·ÈÌÛ˙¡…Õ”⁄Ò—∞', 'aeiouAEIOUnN*'),  bolinf.xx_ar_cot_pk.calcular_destino((Nvl(party.jgzz_fiscal_code,' ')||cust.global_attribute12), 'CALLE')    ),1,40) as destino_domicilio_calle
,'0'                                                                                                  as destino_domicilio_numero
,'S/N'                                                                                             as destino_domicilio_comple
,' '                                                                                                   as destino_domicilio_piso
,' '                                                                                                   as destino_domicilio_dto
,' '                                                                                                   as destino_domicilio_barrio
,substr(nvl(loc.postal_code, bolinf.xx_ar_cot_pk.calcular_destino((nvl(party.jgzz_fiscal_code,' ')||cust.global_attribute12),'CP')),1,8)  as destino_domicilio_codigopostal
,substr(nvl(loc.city, bolinf.xx_ar_cot_pk.calcular_destino((nvl(party.jgzz_fiscal_code,' ')||cust.global_attribute12),'CIUDAD') ),1,50)    as  destino_domicilio_localidad
,upper(nvl(loc.province,  bolinf.xx_ar_cot_pk.calcular_destino((nvl(party.jgzz_fiscal_code,' ')||cust.global_attribute12),'PROVINCIA') )) as provincia
,' '                                                                                                    as propio_destino_domicilio_cod
,'NO'                                                                                                as entrega_domicilio_origen
-- ORIGEN
,nvl(hr.global_attribute11,'0')||nvl(hr.global_attribute12,'0')     as origen_cuit  --,lpad(nvl(hr.global_attribute11,'0')||nvl(hr.global_attribute12,'0'),11,'0')     as origen_cuit
,substr(nvl(hr.global_attribute9,' '),1,50)                                 as origen_razon_social  -- ,rpad(substr(nvl(hr.global_attribute9,' '),1,50),50,' ')                                  as origen_razon_social
,'0'                                                                                         as emisor_tenedor
,substr(hr_2.address_line_1,1,40)                                         as origen_domicilio_calle  --,rpad(substr(hr_2.address_line_1,1,40),40,' ')                                          as origen_domicilio_calle
,'0'                                                                                        as origen_domicilio_numero
,'S/N  '                                                                                  as origen_domicilio_comple
,' '                                                                                          as origen_domicilio_piso
,' '                                                                                          as origen_domicilio_dto
,' '                                                                                          as origen_domicilio_barrio
,substr(nvl(hr_2.postal_code,' '),1,8)                                      as origen_domicilio_codigopostal  --,rpad(substr(nvl(hr_2.postal_code,' '),1,8),8,' ')                                        as origen_domicilio_codigopostal
,substr(nvl(hr_2.town_or_city,' '),1,50)                                   as origen_domicilio_localidad  --,rpad(substr(nvl(hr_2.town_or_city,' '),1,50),50,' ')                                    as origen_domicilio_localidad
,upper(fn_2.meaning)                                                            as origen_domicilio_provincia
-- TRANSPORTISTA
-- ,pv.num_1099||pv.global_attribute12               as transportista_cuit  --,lpad(nvl(pv.num_1099,'0')||nvl(pv.global_attribute12,'0'),11,'0')               as transportista_cuit
,decode(nvl(re.freight_code,'x'),'x',  pv2.num_1099||pv2.global_attribute12, pv.num_1099||pv.global_attribute12)               as transportista_cuit  --,lpad(nvl(pv.num_1099,'0')||nvl(pv.global_attribute12,'0'),11,'0')               as transportista_cuit
,' '                            as tipo_recorrido
,' '                            as recorrido_localidad 
,' '                            as recorrido_calle
,' '                            as recorrido_ruta
,'AAA999'               as patente_vehiculo --SA2-482
,' '                            as patente_acoplado
,bolinf.xx_ar_cot_pk.calcular_importe(re.waybill_airbill,  nvl(hr.global_attribute11,'0')||nvl(hr.global_attribute12,'0'),  (nvl(party.jgzz_fiscal_code,' ')||cust.global_attribute12) )    as importe  --,'0'                           as importe
--FROM    XX_INV_REMITOS_IMPRESOS_V           RE              -- Remitos
FROM     XX_INV_REMITOS_IMPRESOS_V RE left outer join wsh.wsh_carriers wcv on re.freight_code=wcv.freight_code left outer join hz_parties hp on hp.party_id=wcv.carrier_id left outer join po_vendors pv on NVL(wcv.supplier_id,-999)=pv.vendor_id 
            , WSH.WSH_NEW_DELIVERIES           WND                   -- Cabecera de entrega de Pedidos
            , WSH.wsh_delivery_assignments                     WDA
            , WSH.WSH_DELIVERY_DETAILS           WDD       -- Detalle de entrega de Pedidos
            , HR_ORGANIZATION_UNITS_V           O_ORG       -- Organizacion origen
            , MTL_SYSTEM_ITEMS               ITEMS       -- Items de inventario
            , fnd_doc_sequence_assignments                     fdsa
-- DESTINO
--            , XX_RA_CUSTOMERS_BILL_TO                    CLI
            ,hz_parties party
            ,hz_cust_accounts cust
            ,hz_cust_acct_sites cas
--            ,hz_cust_site_uses csu
            ,hz_cust_site_uses csu left outer join wsh_carrier_services wcs on csu.ship_via=wcs.ship_method_code left outer join wsh_carriers wc on wcs.carrier_id=wc.carrier_id left outer join hz_parties hp2 on wc.carrier_id=hp2.party_id left outer join po_vendors pv2 on NVL(wc.supplier_id,-999)=pv2.vendor_id 
            ,hz_party_sites pas 
            ,hz_locations loc
            ,fnd_territories_vl terr
-- ORIGEN
            ,hr_locations_all                                           hr
            ,xx_inv_document_assigns                          a_2
            ,hr_locations_all                                           hr_2 left outer join fnd_lookups fn_2 on hr_2.region_2 = fn_2.lookup_code AND fn_2.lookup_type = 'JLZZ_STATE_PROVINCE'   -- 21/02/2019 cambio relacion  fnd_lookups del origen
--            ,fnd_lookups                                              fn_2   -- 21/02/2019 cambio relacion  fnd_lookups del origen
-- TRANSPORTISTA
/*
            ,WSH.wsh_carriers                                           wcv
            ,hz_parties                                               hp
            ,po_vendors                                               pv  */
WHERE
re.source_table in ('WSH_NEW_DELIVERIES')  -- Origen: remitos a clientes
AND re.waybill_airbill                =  :P_NRO_REMITO
AND re.waybill_airbill                =  wnd.waybill
AND re.organization_id            =  wnd.organization_id
AND wnd.delivery_id               =  wda.delivery_id
AND wda.delivery_detail_id     =  wdd.delivery_detail_id
AND wnd.organization_id        =  o_org.organization_id
AND wdd.inventory_item_id    =  items.inventory_item_id
AND items.organization_id      =  wdd.organization_id
AND fdsa.doc_sequence_id   =  re.doc_sequence_id
-- DESTINO
--AND CLI.site_use_id              =  wdd.ship_to_site_use_id
            AND party.party_id = cust.party_id            
            AND cust.cust_account_id    = cas.cust_account_id 
            AND cas.cust_acct_site_id = csu.cust_acct_site_id
            AND cas.party_site_id = pas.party_site_id
            AND pas.location_id = loc.location_id 
            AND loc.country = terr.territory_code   
            AND csu.site_use_ID = wdd.ship_to_site_use_id                                                                                                                      
-- ORIGEN
AND hr.location_id                 =  jg_zz_company_info.get_location_id
AND re.doc_sequence_id      = a_2.doc_sequence_id
AND a_2.attribute3                =  hr_2.location_code
--AND fn_2.lookup_type           =  'JLZZ_STATE_PROVINCE'                  -- 21/02/2019 cambio relacion  fnd_lookups del origen
--AND hr_2.region_2                 =  fn_2.lookup_code                                 -- 21/02/2019 cambio relacion  fnd_lookups del origen
-- TRANSPORTISTA
/*
AND pv.vendor_id (+)            =  NVL(wcv.supplier_id, -999)
AND wcv.carrier_id                =  hp.party_id
AND wcv.freight_code          =  re.freight_code
*/



select *
from xx_inv_remitos_impresos
where waybill_airbill like 'R-%-00067930'