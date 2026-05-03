BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;

select * from (
SELECT  DISTINCT
         Hca.ORIG_SYSTEM_REFERENCE CUIT,
         hcsu.location SITE,          
         to_char(Trunc(hcsu.creation_date),'dd/mm/yyyy') FECHA_CREACION_SITE,
         hp.party_name NOMBRE,
         hca.account_number,    --  ORAC-210
         (SELECT NAME
          FROM qp_price_lists_v qpl,
               hz_cust_site_uses_all hcsua
         WHERE qpl.price_list_id = hcsua.price_list_id
           AND hcsua.cust_acct_site_id = hcas.cust_acct_site_id
           AND hcsua.site_use_code = 'SHIP_TO'
           AND ROWNUM<=1) "Lista de Precios SHIP",
         (SELECT NAME
          FROM qp_price_lists_v qpl,
               hz_cust_site_uses_all hcsua
         WHERE qpl.price_list_id = hcsua.price_list_id
           AND hcsua.cust_acct_site_id = hcas.cust_acct_site_id
           AND hcsua.site_use_code = 'BILL_TO'
           AND ROWNUM<=1) "Lista de Precios BILL",
         hl.address1 DIRECCION, 
         hl.address2 DIRECCION2, 
         hl.address3 DIRECCION3,
         hl.address3 DIRECCION4, 
         hl.city CIUDAD, 
         hl.province PROVINCIA, 
         hl.postal_code CP, 
         hcsu.site_use_code USO, 
         hcas.attribute15 CANAL, 
         hcas.ece_tp_location_code GLN, 
         wcs.ship_method_meaning METODO_ENVIO, 
         ott.name TIPO_DE_PEDIDO, 
         mp.organization_code DEPOSITO,
         v.salesrep_id,
         v.salesrep_number NRO_VENDEDOR,
         V.name RAZON_VENDEDOR,
         credit.trx_credit_limit,
         credit.overall_credit_limit,
         hcas.global_attribute8 clase_contribuyente,
         cc.meaning descrip_clase_contribuyente,
         hcsu.tax_code tax_code,
         c.profile_class_name perfil_cliente,
         DECODE (NVL (hca.status, 'A'), 'A', 'S', 'N')  cuenta_habilitada,
--         DECODE (NVL (hcas.status, 'A'), 'A', 'S', 'N') site_habilitado           20/03/2018 cambio criterio habilitacion site
         DECODE (NVL (hcsu.status, 'A'), 'A', DECODE (NVL (hcas.status, 'A'), 'A', 'S', 'N'), 'N') site_habilitado             -- A habilitado, I inhabilitado
 ,hcas.GLOBAL_ATTRIBUTE10  latitud
        ,hcas.GLOBAL_ATTRIBUTE11  longitud
       ,(select name from RA_TERMS rat
         where hcsu.PAYMENT_TERM_ID =  rat.term_id ) terminoPago,
        hcas.attribute18 as zona_nielsen,
        (SELECT  LISTAGG(hzps.mailstop, ',') WITHIN GROUP (ORDER BY hzps.mailstop) AS emails
            FROM    hz_cust_account_roles hcar 
                    JOIN hz_parties          hzp    ON hcar.party_id = hzp.party_id
                                                   AND SUBSTR(UPPER(hzp.party_name),1,7) like 'FACTURA'
                    JOIN hz_party_sites      hzps   ON hzp.party_id = hzps.party_id
                                                   AND hzps.mailstop IS NOT NULL
            WHERE   hcar.cust_acct_site_id = hcas.cust_acct_site_id) mail
from   hz_parties hp, 
          hz_party_sites hps, 
          hz_locations hl, 
          hz_cust_accounts hca, 
          hz_cust_acct_sites_all hcas left outer join jl_zz_ar_tx_att_cls_lookup_v cc on cc.lookup_type='CONTRIBUTOR_CLASS' and cc.lookup_code=hcas.global_attribute8,
          hz_cust_site_uses_all hcsu left outer join hz_cust_profile_amts credit on hcsu.site_use_id=credit.site_use_id
                                                      left outer join oe_transaction_types_tl ott on hcsu.order_type_id=ott.transaction_type_id and ott.language='ESA'
                                                      left outer join mtl_parameters mp on hcsu.warehouse_id=mp.organization_id
                                                      left outer join wsh_carrier_services wcs on hcsu.ship_via=wcs.ship_method_code
                                                      left outer join  ra_salesreps_all v on hcsu.primary_salesrep_id = v.salesrep_id
                                                      left outer join HZ_CUSTOMER_PROFILES H on hcsu.site_use_id = h.site_use_id left outer join AR_CUSTOMER_PROFILE_CLASSES_V C on h.profile_class_id=c.customer_profile_class_id
where 
      hp.party_id = hps.party_id
and hps.location_id = hl.location_id 
and hp.party_id = hca.party_id
and hca.cust_account_id = hcas.cust_account_id
and hcas.cust_acct_site_id = hcsu.cust_acct_site_id
and hcas.party_site_id = hps.party_site_id
and hcsu.org_id = mo_global.get_current_org_id
and hcsu.site_use_code = nvl(:p_uso, hcsu.site_use_code)
--and hcas.status = 'A'
order by 1,2
) where mail is not null



SELECT  XX.*
            FROM    hz_cust_acct_sites_all XX
                    JOIN hz_cust_account_roles hcar ON hcar.cust_acct_site_id = xx.cust_acct_site_id 
                    JOIN hz_parties          hzp    ON hcar.party_id = hzp.party_id
--                                                   AND SUBSTR(UPPER(hzp.party_name),1,7) = 'FACTURA'
                    JOIN hz_party_sites      hzps   ON hzp.party_id = hzps.party_id
                                                   AND hzps.mailstop IS NOT NULL            
            where XX.org_id = 824
           -- and xx.cust_acct_site_id = 84852
            
select *
from hz_cust_site_uses_all
where site_use_id = 149175            

select *
from hz_cust_account_roles





SELECT  DISTINCT
         Hca.ORIG_SYSTEM_REFERENCE CUIT,
         hcsu.location SITE,          
         to_char(Trunc(hcsu.creation_date),'dd/mm/yyyy') FECHA_CREACION_SITE,
         hp.party_name NOMBRE,
         hca.account_number,    --  ORAC-210
         (SELECT NAME
          FROM qp_price_lists_v qpl,
               hz_cust_site_uses_all hcsua
         WHERE qpl.price_list_id = hcsua.price_list_id
           AND hcsua.cust_acct_site_id = hcas.cust_acct_site_id
           AND hcsua.site_use_code = 'SHIP_TO'
           AND ROWNUM<=1) "Lista de Precios SHIP",
         (SELECT NAME
          FROM qp_price_lists_v qpl,
               hz_cust_site_uses_all hcsua
         WHERE qpl.price_list_id = hcsua.price_list_id
           AND hcsua.cust_acct_site_id = hcas.cust_acct_site_id
           AND hcsua.site_use_code = 'BILL_TO'
           AND ROWNUM<=1) "Lista de Precios BILL",
         hl.address1 DIRECCION, 
         hl.address2 DIRECCION2, 
         hl.address3 DIRECCION3,
         hl.address3 DIRECCION4, 
         hl.city CIUDAD, 
         hl.province PROVINCIA, 
         hl.postal_code CP, 
         hcsu.site_use_code USO, 
         hcas.attribute15 CANAL, 
         hcas.ece_tp_location_code GLN, 
         wcs.ship_method_meaning METODO_ENVIO, 
         ott.name TIPO_DE_PEDIDO, 
         mp.organization_code DEPOSITO,
         v.salesrep_id,
         v.salesrep_number NRO_VENDEDOR,
         V.name RAZON_VENDEDOR,
         credit.trx_credit_limit,
         credit.overall_credit_limit,
         hcas.global_attribute8 clase_contribuyente,
         cc.meaning descrip_clase_contribuyente,
         hcsu.tax_code tax_code,
         c.profile_class_name perfil_cliente,
         DECODE (NVL (hca.status, 'A'), 'A', 'S', 'N')  cuenta_habilitada,
--         DECODE (NVL (hcas.status, 'A'), 'A', 'S', 'N') site_habilitado           20/03/2018 cambio criterio habilitacion site
         DECODE (NVL (hcsu.status, 'A'), 'A', DECODE (NVL (hcas.status, 'A'), 'A', 'S', 'N'), 'N') site_habilitado             -- A habilitado, I inhabilitado
 ,hcas.GLOBAL_ATTRIBUTE10  latitud
        ,hcas.GLOBAL_ATTRIBUTE11  longitud
       ,(select name from RA_TERMS rat
         where hcsu.PAYMENT_TERM_ID =  rat.term_id ) terminoPago,
        hcas.attribute18 as zona_nielsen,
        (SELECT  LISTAGG(hzps.mailstop, ',') WITHIN GROUP (ORDER BY hzps.mailstop) AS emails
            FROM    hz_cust_account_roles hcar 
                    JOIN hz_parties          hzp    ON hcar.party_id = hzp.party_id
                                                   AND SUBSTR(UPPER(hzp.party_name),1,7) like 'FACTURA'
                    JOIN hz_party_sites      hzps   ON hzp.party_id = hzps.party_id
                                                   AND hzps.mailstop IS NOT NULL
            WHERE   hcar.cust_acct_site_id = hcas.cust_acct_site_id) mail
from   hz_parties hp, 
          hz_party_sites hps, 
          hz_locations hl, 
          hz_cust_accounts hca, 
          hz_cust_acct_sites_all hcas left outer join jl_zz_ar_tx_att_cls_lookup_v cc on cc.lookup_type='CONTRIBUTOR_CLASS' and cc.lookup_code=hcas.global_attribute8,
          hz_cust_site_uses_all hcsu left outer join hz_cust_profile_amts credit on hcsu.site_use_id=credit.site_use_id
                                                      left outer join oe_transaction_types_tl ott on hcsu.order_type_id=ott.transaction_type_id and ott.language='ESA'
                                                      left outer join mtl_parameters mp on hcsu.warehouse_id=mp.organization_id
                                                      left outer join wsh_carrier_services wcs on hcsu.ship_via=wcs.ship_method_code
                                                      left outer join  ra_salesreps_all v on hcsu.primary_salesrep_id = v.salesrep_id
                                                      left outer join HZ_CUSTOMER_PROFILES H on hcsu.site_use_id = h.site_use_id left outer join AR_CUSTOMER_PROFILE_CLASSES_V C on h.profile_class_id=c.customer_profile_class_id
where 
      hp.party_id = hps.party_id
and hps.location_id = hl.location_id 
and hp.party_id = hca.party_id
and hca.cust_account_id = hcas.cust_account_id
and hcas.cust_acct_site_id = hcsu.cust_acct_site_id
and hcas.party_site_id = hps.party_site_id
and hcsu.org_id = mo_global.get_current_org_id
and hcsu.site_use_code = nvl(:p_uso, hcsu.site_use_code)
--and hcas.status = 'A'
&CP_WHERE_FECHA_CREACION_SITE
&CP_WHERE_SITE_DESDE
&CP_WHERE_SITE_HASTA
&CP_WHERE_CLIENTE
&CP_WHERE_CLIENTE_HABILITADO
&CP_WHERE_SITE_HABILITADO
order by 1,2