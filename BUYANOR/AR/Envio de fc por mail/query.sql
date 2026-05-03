BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


XX_AR_ARSA_ENVDOCUS_PKG



select *
from XX_AR_ENVDOCUS_TMP 
order by creation_date desc


XX_AR_MAILINVOICE


XX_AR_FACTURAS_POR_MAIL_PK


Owner	Type	Name	Status
APPS	TRIGGER	XX_AR_FE_TRX_AU_TRG	VALID

--update (
select x.*, x.rowid
from XX_AR_COMP_MAIL_ALL x
where org_id = 824
and id != 203147
and creation_date >= trunc(sysdate)-1
--) set enviar_automatico = 'Y'


203147  rodolfomunnich@gmail.com


select *
from hr_operating_units


Owner	Type	Name	Status
BOLINF	TRIGGER	INS_XX_AR_COMP_MAIL_ALL	VALID



SELECT rctt.type, nvl(rctt.attribute13, 'SMSI'), nvl(rct.sold_to_customer_id,-1)
--    INTO v_type, v_impre, v_sold_to_customer_id
    FROM ra_cust_trx_types_all rctt
             ,ra_customer_trx_all   rct
    WHERE rctt.cust_trx_type_id = rct.cust_trx_type_id
    AND   rctt.org_id           = rct.org_id
    and rct.trx_date like sysdate
    

select *
from ar_customers
where customer_id = 3845837

SELECT  CASE
            WHEN hzps.mailstop IS NOT NULL AND r.attribute11 IS NOT NULL THEN 'MAIL CLI + VENDEDOR'
            WHEN hzps.mailstop IS NOT NULL                               THEN 'SOLO MAIL CLIENTE'
            WHEN r.attribute11 IS NOT NULL                               THEN 'SOLO MAIL VENDEDOR'
            ELSE                                                              'SIN MAIL'
        END                         AS estado_mail,
        COUNT(DISTINCT hca.cust_account_id)  AS cant_cuentas,
        COUNT(hcsu.site_use_id)              AS cant_sucursales
FROM    hz_cust_accounts_all        hca
        JOIN hz_parties             hzp_cli  ON hca.party_id = hzp_cli.party_id
        JOIN hz_cust_acct_sites_all hcas     ON hca.cust_account_id = hcas.cust_account_id
        JOIN hz_cust_site_uses_all  hcsu     ON hcas.cust_acct_site_id = hcsu.cust_acct_site_id
                                            AND hcsu.site_use_code = 'BILL_TO'
        LEFT JOIN hz_cust_account_roles     hcar     ON hcas.cust_acct_site_id = hcar.cust_acct_site_id
        LEFT JOIN hz_parties                hzp_fact ON hcar.party_id = hzp_fact.party_id
                                                     AND SUBSTR(UPPER(hzp_fact.party_name),1,7) = 'FACTURA'
        LEFT JOIN hz_party_sites            hzps     ON hzp_fact.party_id = hzps.party_id
                                                     AND hzps.mailstop IS NOT NULL
        LEFT JOIN ra_salesreps_all          s        ON s.org_id = 824
        LEFT JOIN jtf_rs_resource_extns_vl  r        ON s.resource_id = r.resource_id
WHERE   hcas.org_id = 824
--AND     hcas.customer_category_code = 'FRACCIONADOS'
AND     hcsu.status = 'A'
GROUP BY
        CASE
            WHEN hzps.mailstop IS NOT NULL AND r.attribute11 IS NOT NULL THEN 'MAIL CLI + VENDEDOR'
            WHEN hzps.mailstop IS NOT NULL                               THEN 'SOLO MAIL CLIENTE'
            WHEN r.attribute11 IS NOT NULL                               THEN 'SOLO MAIL VENDEDOR'
            ELSE                                                              'SIN MAIL'
        END
ORDER BY 1;

SELECT  hca.account_number,
        hzp_cli.party_name                          AS nombre_cliente,
        hcsu.location,
        hzps.mailstop                               AS email_cli,
        r.attribute11                               AS email_rep,
        -- replica exacta de la logica del package
        CASE
            WHEN hzps.mailstop IS NOT NULL AND r.attribute11 IS NOT NULL
                THEN hzps.mailstop || ',' || r.attribute11
            WHEN hzps.mailstop IS NOT NULL
                THEN hzps.mailstop
            WHEN r.attribute11 IS NOT NULL
                THEN r.attribute11
            ELSE NULL
        END                                         AS mail_to_resultante,
        CASE
            WHEN hzps.mailstop IS NULL AND r.attribute11 IS NULL
                THEN 'SIN MAIL - NO SE ENVIARIA'
            ELSE 'OK'
        END                                         AS estado
FROM    hz_cust_accounts_all        hca
        JOIN hz_parties             hzp_cli  ON hca.party_id = hzp_cli.party_id
        JOIN hz_cust_acct_sites_all hcas     ON hca.cust_account_id = hcas.cust_account_id
        JOIN hz_cust_site_uses_all  hcsu     ON hcas.cust_acct_site_id = hcsu.cust_acct_site_id
                                            AND hcsu.site_use_code = 'BILL_TO'
        -- mail cliente via rol FACTURA
        LEFT JOIN hz_cust_account_roles     hcar     ON hcas.cust_acct_site_id = hcar.cust_acct_site_id
        LEFT JOIN hz_parties                hzp_fact ON hcar.party_id = hzp_fact.party_id
                                                     AND SUBSTR(UPPER(hzp_fact.party_name),1,7) = 'FACTURA'
        LEFT JOIN hz_party_sites            hzps     ON hzp_fact.party_id = hzps.party_id
                                                     AND hzps.mailstop IS NOT NULL
        -- mail vendedor
        LEFT JOIN ra_customer_trx_all       rct      ON rct.bill_to_site_use_id = hcsu.site_use_id
                                                     AND rct.org_id = 824
                                                     AND ROWNUM <= 1   -- solo para obtener el salesrep
        LEFT JOIN ra_salesreps_all          s        ON rct.primary_salesrep_id = s.salesrep_id
        LEFT JOIN jtf_rs_resource_extns_vl  r        ON s.resource_id = r.resource_id
WHERE   hcas.org_id = 824
--AND     hcas.customer_category_code = 'FRACCIONADOS'
AND     hcsu.status = 'A'
ORDER BY estado, hzp_cli.party_name;



select *
from XX_AR_COMP_MAIL_ALL 
where org_id = 824
order by creation_date desc



Owner	Type	Name	Status
BOLINF	TRIGGER	INS_XX_AR_COMP_MAIL_ALL	VALID


Owner	Type	Name	Status
APPS	TRIGGER	XX_AR_FE_TRX_AU_TRG	VALID


select *
from XX_AR_FE_TRX
order by creation_date desc


SELECT rctt.type, nvl(rctt.attribute13, 'SMSI'), nvl(rct.sold_to_customer_id,-1)
--    INTO v_type, v_impre, v_sold_to_customer_id
    FROM ra_cust_trx_types_all rctt
             ,ra_customer_trx_all   rct
    WHERE rctt.cust_trx_type_id = rct.cust_trx_type_id
    AND   rctt.org_id           = rct.org_id
    AND   rct.customer_trx_id   = :customer_trx_id;
    
    
SELECT
     f.bill_to_customer_id
    ,f.org_id
    ,cust.CUST_ACCOUNT_ID
    ,cust.ORIG_SYSTEM_REFERENCE
    ,SubStr(P.PARTY_NAME,1,99) party_name
    ,cas.cust_acct_site_id
    ,CSU.SITE_USE_ID
    ,CSU.LOCATION
    ,F.CUSTOMER_TRX_ID
    ,F.TRX_NUMBER
    ,Trunc(F.TRX_DATE) TRX_DATE
    ,TY.NAME TIPO
    ,TY.DESCRIPTION DESC_TIPO
    ,SubStr(Nvl(u.email_address,'consultas@vicentin.com.ar'), 1, 100) EMAIL_ADDRESS_FROM
    ,SubStr(REPLACE(hzps.mailstop,' ','') ,1 , 100)  EMAIL_ADDRESS_CLI
    ,SubStr(REPLACE(r.attribute11,' ','') ,1 , 100)  EMAIL_ADDRESS_REP
  FROM  ra_customer_trx_ALL f   left OUTER JOIN fnd_user u ON f.created_by=u.user_id
                                left OUTER JOIN ra_salesreps_all s  ON f.primary_salesrep_id=s.salesrep_id
                                                left OUTER JOIN JTF_RS_RESOURCE_EXTNS_VL R on s.resource_id=r.resource_id --bolinf.jtf_rs_defresources_v r on s.resource_id=r.resource_id
                                left OUTER JOIN hz_cust_account_roles hcar ON f.bill_to_address_id=hcar.cust_acct_site_id
                                                left OUTER JOIN hz_parties hzp  ON hcar.party_id=hzp.party_id AND substr(upper(hzp.party_name),1,7)='FACTURA'
                                                                left OUTER JOIN hz_party_sites hzps ON hzp.party_id=hzps.party_id
       ,RA_CUST_TRX_TYPES_ALL TY
       ,hz_cust_site_uses_ALL csu
       ,hz_cust_acct_sites_ALL cas
       ,hz_cust_accounts_ALL cust
       ,hz_party_sites p_site
       ,hz_parties p
  WHERE 1=1
        AND F.CUSTOMER_TRX_ID = :p_customer_trx_id
        --AND F.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
        --AND F.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
        AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
        AND (Nvl(TY.attribute13,'SMSI')='SMSI' OR Nvl(TY.attribute13,'N')='SMNI')  -- 14/08/2018 Cambio los valores S/N por otros 4 que permiten manejar el envio de mail y la impresion automatica -- que el tipo de comprobante tenga la marca para ser enviado por mail
        AND CSU.site_use_id=f.bill_to_site_use_id
        AND CSU.site_use_code = 'BILL_TO'
        AND CAS.cust_acct_site_id = CSU.cust_acct_site_id
--        AND cas.customer_category_code = 'FRACCIONADOS'                         -- por el momento solo se envian en forma automatica las facturas cuyo cliente (DOMICILIO) corresponda a categor?FRACCIONADO
        AND CUST.cust_account_id = CAS.cust_account_id
        AND CAS.party_site_id = P_SITE.party_site_id
        AND P_SITE.PARTY_ID=P.PARTY_ID    
        
    SELECT  Upper(hlv.global_attribute8)
--    INTO    v_compania
    FROM    hr_locations_v           hlv
           ,hr_organization_units_v  houv
           ,ra_customer_trx_all      rct
    WHERE   hlv.location_id = houv.location_id
            AND houv.organization_id = rct.org_id
            AND rct.customer_trx_id = :customer_trx_id;        
            
            
select *
from ra_customer_trx_all r, 
hz_cust_account_roles  hcar,
hz_parties hzp,
ar_customers arc  
where r.bill_to_address_id=hcar.cust_acct_site_id
and r.org_id = 824
and hcar.party_id=hzp.party_id
AND substr(upper(hzp.party_name),1,7)='FACTURA'
and r.bill_to_customer_id = arc.customer_id



select name, description, attribute13
from RA_CUST_TRX_TYPES_ALL
where org_id = 824


SELECT
     f.bill_to_customer_id
    ,f.org_id
    ,cust.CUST_ACCOUNT_ID
    ,cust.ORIG_SYSTEM_REFERENCE
    ,SubStr(party.party_name,1,99) party_name
    ,cas.cust_acct_site_id
    ,CSU.SITE_USE_ID
    ,CSU.LOCATION
    ,F.CUSTOMER_TRX_ID
    ,F.TRX_NUMBER
    ,Trunc(F.TRX_DATE) TRX_DATE
    ,TY.NAME TIPO
    ,TY.DESCRIPTION DESC_TIPO
    ,SubStr(REPLACE(CONT.EMAIL_ADDRESS||Decode(Nvl(r.source_number,'x'),'x','',','||r.source_number),' ','') ,1 , 100)  EMAIL_ADDRESS
    --,CONT.EMAIL_ADDRESS||Decode(Nvl(r.source_number,'x'),'x','',','||r.source_number) EMAIL_ADDRESS
  FROM  RA_CUSTOMER_TRX F left OUTER JOIN ra_salesreps_all s ON f.primary_salesrep_id=s.salesrep_id left OUTER JOIN jtf_rs_defresources_v r ON s.resource_id=r.resource_id
       ,RA_CUST_TRX_TYPES TY
       ,hz_parties party
       ,hz_cust_accounts cust
       ,hz_cust_acct_sites cas
       ,hz_cust_site_uses csu
       ,hz_party_sites p_site
       ,hz_contact_points cont
  WHERE 1=1
--        AND TRUNC(F.TRX_DATE)>=Trunc(P_FECHA_DESDE)
--	      AND TRUNC(F.TRX_DATE)<=Trunc(P_FECHA_HASTA)
        AND (F.TRX_DATE)>=TO_DATE( TO_CHAR( Nvl(:P_FECHA_DESDE, F.TRX_DATE), 'dd/mm/yyyy')||' 00:00:00', 'dd/mm/yyyy hh24:mi:ss')
        AND (F.TRX_DATE)<=TO_DATE( TO_CHAR( Nvl(:P_FECHA_HASTA, F.TRX_DATE), 'dd/mm/yyyy')||' 23:59:59', 'dd/mm/yyyy hh24:mi:ss')
        AND F.TRX_NUMBER LIKE Nvl(:p_comprobante_like,F.TRX_NUMBER)||'%'
        AND F.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
        AND F.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
        AND cust.party_id = party.party_id
        AND CUST.cust_account_id = CAS.cust_account_id
        AND CAS.party_site_id = P_SITE.party_site_id
        AND CAS.cust_acct_site_id = CSU.cust_acct_site_id
        AND CSU.site_use_code = 'BILL_TO'
        AND CSU.site_use_id=f.bill_to_site_use_id
        AND CONT.owner_table_name = 'HZ_PARTY_SITES'
        AND P_SITE.party_site_id=CONT.owner_table_id
        AND nvl(CONT.primary_flag,'N')='Y'
        AND nvl(CONT.CONTact_point_type,'x')='EMAIL'
        AND nvl(CONT.CONTact_point_purpose,'x')='COMP_MAIL'
        AND CONT.EMAIL_ADDRESS IS NOT NULL
--        AND F.CUSTOMER_TRX_ID NOT IN (SELECT CUSTOMER_TRX_ID FROM BOLINF.XX_AR_COMP_MAIL_ALL)
        AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
        --AND Nvl(TY.attribute13,'N')='Y'                      --que el tipo de comprobante tenga la marca para ser enviado por mail
        AND (Nvl(TY.attribute13,'N')='SMSI' OR Nvl(TY.attribute13,'N')='SMNI')  -- 14/08/2018 Cambio los valores S/N por otros 4 que permiten manejar el envio de mail y la impresion automatica -- que el tipo de comprobante tenga la marca para ser enviado por mail
        AND Nvl(cas.customer_category_code,'x') <> 'VINOS'   -- los comprobantes de vinos se enviaran al vendedor, en consecuencia se verifica el correo del vendedor y no del cliente
        AND Nvl(cas.customer_category_code,'x') <> 'HIDROFILO'-- los comprobantes de HIDROFILO (Buyanor), el mail no se toma de la cuenta del cliente sino del deposito desde donde se envia la mercaderia
  UNION ALL
-- clientes que tienen cargado el correo con las tablas de R12
  SELECT
     f.bill_to_customer_id
    ,f.org_id
    ,hca.cust_account_id
    ,hca.orig_system_reference
    ,SubStr(hzp.party_name,1,99) party_name
    --,hzp.party_name
    ,hcas.cust_acct_site_id
    ,hcsu.site_use_id
    ,hcsu.location
    ,f.customer_trx_id
    ,f.trx_number
    ,Trunc(f.trx_date) trx_date
    ,ty.name tipo
    ,ty.description desc_tipo
    ,SubStr(REPLACE(hzps.mailstop,' ','') ,1 , 100)  EMAIL_ADDRESS
--    ,hzps.mailstop email_address
from
         ra_customer_trx_partial_v f,
         RA_CUST_TRX_TYPES TY,
         -- cuenta de correo para el envio de facturas
         hz_cust_account_roles hcar,
         hz_parties hzp,
         hz_party_sites hzps,
         --datos del cliente
         hz_cust_accounts hca,
         hz_cust_acct_sites hcas,
         hz_cust_site_uses hcsu
 where 1=1
--        AND TRUNC(F.TRX_DATE)>=Trunc(P_FECHA_DESDE)
--        AND TRUNC(F.TRX_DATE)<=Trunc(P_FECHA_HASTA)
        AND (F.TRX_DATE)>=TO_DATE( TO_CHAR( Nvl(:P_FECHA_DESDE, F.TRX_DATE), 'dd/mm/yyyy')||' 00:00:00', 'dd/mm/yyyy hh24:mi:ss')
        AND (F.TRX_DATE)<=TO_DATE( TO_CHAR( Nvl(:P_FECHA_HASTA, F.TRX_DATE), 'dd/mm/yyyy')||' 23:59:59', 'dd/mm/yyyy hh24:mi:ss')
        AND F.TRX_NUMBER LIKE Nvl(:p_comprobante_like,F.TRX_NUMBER)||'%'
        AND F.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
        AND F.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
--        AND F.CUSTOMER_TRX_ID NOT IN (SELECT CUSTOMER_TRX_ID FROM BOLINF.XX_AR_COMP_MAIL_ALL)
        AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
        --AND Nvl(TY.attribute13,'N')='Y'                      --que el tipo de comprobante tenga la marca para ser enviado por mail
        AND (Nvl(TY.attribute13,'N')='SMSI' OR Nvl(TY.attribute13,'N')='SMNI')  -- 14/08/2018 Cambio los valores S/N por otros 4 que permiten manejar el envio de mail y la impresion automatica -- que el tipo de comprobante tenga la marca para ser enviado por mail
        -- cuenta de correo para el envio de facturas
        and f.raa_bill_to_address_id = hcar.cust_acct_site_id
        and hcar.party_id = hzp.party_id
        and substr(hzp.party_name,1,7) = 'FACTURA'
        and hzps.mailstop is not null
        and hzp.party_id = hzps.party_id
        -- datos del cliente
        and f.bill_to_site_use_id = hcsu.site_use_id
        and hcsu.cust_acct_site_id = hcas.cust_acct_site_id
        and hcas.cust_account_id = hca.cust_account_id
        and Nvl(hcas.customer_category_code,'x') <> 'VINOS'   -- los comprobantes de vinos se enviaran al vendedor
        and Nvl(hcas.customer_category_code,'x') <> 'HIDROFILO'-- los comprobantes de HIDROFILO (Buyanor), el mail no se toma de la cuenta del cliente sino del deposito desde donde se envia la mercaderia
  UNION ALL
-- comprobantes de clientes VINOS, el mail no es destinado al cliente sino al vendedor asignado al mismo
  SELECT
     f.bill_to_customer_id
    ,f.org_id
    ,cust.CUST_ACCOUNT_ID
    ,cust.ORIG_SYSTEM_REFERENCE
    ,SubStr(party.party_name,1,99) party_name
    --,party.party_name
    ,cas.cust_acct_site_id
    ,CSU.SITE_USE_ID
    ,CSU.LOCATION
    ,F.CUSTOMER_TRX_ID
    ,F.TRX_NUMBER
    ,Trunc(F.TRX_DATE) TRX_DATE
    ,TY.NAME TIPO
    ,TY.DESCRIPTION DESC_TIPO
    ,SubStr(REPLACE(r.attribute11,' ','') ,1 , 100)  EMAIL_ADDRESS
    --,r.attribute11 EMAIL_ADDRESS
  FROM  RA_CUSTOMER_TRX F
       ,ra_salesreps_all s
       ,bolinf.jtf_rs_defresources_v r
       ,RA_CUST_TRX_TYPES TY
       ,hz_parties party
       ,hz_cust_accounts cust
       ,hz_cust_acct_sites cas
       ,hz_cust_site_uses csu
       ,hz_party_sites p_site
  WHERE 1=1
--        AND TRUNC(F.TRX_DATE)>=Trunc(P_FECHA_DESDE)
--        AND TRUNC(F.TRX_DATE)<=Trunc(P_FECHA_HASTA)
        AND (F.TRX_DATE)>=TO_DATE( TO_CHAR( Nvl(:P_FECHA_DESDE, F.TRX_DATE), 'dd/mm/yyyy')||' 00:00:00', 'dd/mm/yyyy hh24:mi:ss')
        AND (F.TRX_DATE)<=TO_DATE( TO_CHAR( Nvl(:P_FECHA_HASTA, F.TRX_DATE), 'dd/mm/yyyy')||' 23:59:59', 'dd/mm/yyyy hh24:mi:ss')
        AND F.TRX_NUMBER LIKE Nvl(:p_comprobante_like,F.TRX_NUMBER)||'%'
        AND F.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
        AND F.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
        AND cust.party_id = party.party_id
        AND CUST.cust_account_id = CAS.cust_account_id
        AND CAS.party_site_id = P_SITE.party_site_id
        AND CAS.cust_acct_site_id = CSU.cust_acct_site_id
        AND CSU.site_use_code = 'BILL_TO'
        AND CSU.site_use_id=f.bill_to_site_use_id
--        AND F.CUSTOMER_TRX_ID NOT IN (SELECT CUSTOMER_TRX_ID FROM BOLINF.XX_AR_COMP_MAIL_ALL)
        AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
        --AND Nvl(TY.attribute13,'N')='Y'                      --que el tipo de comprobante tenga la marca para ser enviado por mail
        AND (Nvl(TY.attribute13,'N')='SMSI' OR Nvl(TY.attribute13,'N')='SMNI')  -- 14/08/2018 Cambio los valores S/N por otros 4 que permiten manejar el envio de mail y la impresion automatica -- que el tipo de comprobante tenga la marca para ser enviado por mail
        AND Nvl(cas.customer_category_code,'x') = 'VINOS'   -- los comprobantes de vinos se enviaran al vendedor
        AND f.primary_salesrep_id=s.salesrep_id
        AND s.resource_id=r.resource_id
        AND r.attribute11 is not NULL
  UNION ALL
-- comprobantes de clientes VINOS, el mail no es destinado al cliente sino al vendedor asignado al mismo
-- se agrega este select para que: si el VENDEDOR no tiene mail se envie el comprobante de VINOS al cliente
  SELECT
     f.bill_to_customer_id
    ,f.org_id
    ,cust.CUST_ACCOUNT_ID
    ,cust.ORIG_SYSTEM_REFERENCE
    ,SubStr(hzp.party_name,1,99) party_name
    --,hzp.party_name
    ,cas.cust_acct_site_id
    ,CSU.SITE_USE_ID
    ,CSU.LOCATION
    ,F.CUSTOMER_TRX_ID
    ,F.TRX_NUMBER
    ,Trunc(F.TRX_DATE) TRX_DATE
    ,TY.NAME TIPO
    ,TY.DESCRIPTION DESC_TIPO
    ,SubStr(REPLACE(hzps.mailstop,' ','') ,1 , 100)  EMAIL_ADDRESS
  FROM
        ra_customer_trx_partial_v f
       ,ra_salesreps_all s
       ,bolinf.jtf_rs_defresources_v r
       ,RA_CUST_TRX_TYPES TY
       -- cuenta de correo para el envio de facturas
       ,hz_parties hzp
       ,hz_party_sites hzps
       ,hz_cust_account_roles hcar
       --
       ,hz_cust_accounts cust
       ,hz_cust_acct_sites cas
       ,hz_cust_site_uses csu
       ,hz_party_sites p_site
  WHERE 1=1
        AND (F.TRX_DATE)>= TO_DATE( TO_CHAR( Nvl(:P_FECHA_DESDE, F.TRX_DATE), 'dd/mm/yyyy')||' 00:00:00', 'dd/mm/yyyy hh24:mi:ss')
        AND (F.TRX_DATE)<= TO_DATE( TO_CHAR( Nvl(:P_FECHA_HASTA, F.TRX_DATE), 'dd/mm/yyyy')||' 23:59:59', 'dd/mm/yyyy hh24:mi:ss')
        AND F.TRX_NUMBER LIKE Nvl(:p_comprobante_like,F.TRX_NUMBER)||'%'
        AND F.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
        AND F.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
        AND CUST.cust_account_id = CAS.cust_account_id
        AND CAS.party_site_id = P_SITE.party_site_id
        AND CAS.cust_acct_site_id = CSU.cust_acct_site_id
        AND CSU.site_use_code = 'BILL_TO'
        AND CSU.site_use_id=f.bill_to_site_use_id
--        AND F.CUSTOMER_TRX_ID NOT IN (SELECT CUSTOMER_TRX_ID FROM BOLINF.XX_AR_COMP_MAIL_ALL)
        AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
        --AND Nvl(TY.attribute13,'N')='Y'                     -- que el tipo de comprobante tenga la marca para ser enviado por mail
        AND (Nvl(TY.attribute13,'N')='SMSI' OR Nvl(TY.attribute13,'N')='SMNI')  -- 14/08/2018 Cambio los valores S/N por otros 4 que permiten manejar el envio de mail y la impresion automatica -- que el tipo de comprobante tenga la marca para ser enviado por mail
        AND Nvl(cas.customer_category_code,'x') = 'VINOS'   -- los comprobantes de vinos se enviaran al vendedor
        AND s.resource_id=r.resource_id
        AND f.primary_salesrep_id=s.salesrep_id
        AND r.attribute11 is NULL                           -- los comprobantes de VINOS cuyo vendedor no tiene mail se envian al cliente, si este tiene mail
        -- cuenta de correo para el envio de facturas
        and f.raa_bill_to_address_id = hcar.cust_acct_site_id
        and hcar.party_id = hzp.party_id
        and substr(hzp.party_name,1,7) = 'FACTURA'
        and hzps.mailstop is not null
        and hzp.party_id = hzps.party_id
  UNION ALL
-- comprobantes de clientes HIDROFILO (Buyanor), el mail no se toma de la cuenta del cliente sino del deposito desde donde se envia la mercaderia
  SELECT
     f.bill_to_customer_id
    ,f.org_id
    ,cust.CUST_ACCOUNT_ID
    ,cust.ORIG_SYSTEM_REFERENCE
    ,SubStr(party.party_name,1,99) party_name
    --,party.party_name
    ,cas.cust_acct_site_id
    ,CSU.SITE_USE_ID
    ,CSU.LOCATION
    ,F.CUSTOMER_TRX_ID
    ,F.TRX_NUMBER
    ,Trunc(F.TRX_DATE) TRX_DATE
    ,TY.NAME TIPO
    ,TY.DESCRIPTION DESC_TIPO
    ,SubStr(REPLACE(dep.attribute5,' ','') ,1 , 100)  EMAIL_ADDRESS
    --,dep.attribute5 EMAIL_ADDRESS
  FROM  RA_CUSTOMER_TRX F
       ,RA_CUST_TRX_TYPES TY
       ,hz_parties party
       ,hz_cust_accounts cust
       ,hz_cust_acct_sites cas
       ,hz_cust_site_uses csu
       ,hz_party_sites p_site
       ,hr_all_organization_units dep
  WHERE 1=1
        --AND TRUNC(F.TRX_DATE)>=Trunc(P_FECHA_DESDE)
        --AND TRUNC(F.TRX_DATE)<=Trunc(P_FECHA_HASTA)
        AND (F.TRX_DATE)>=TO_DATE( TO_CHAR( Nvl(:P_FECHA_DESDE, F.TRX_DATE), 'dd/mm/yyyy')||' 00:00:00', 'dd/mm/yyyy hh24:mi:ss')
        AND (F.TRX_DATE)<=TO_DATE( TO_CHAR( Nvl(:P_FECHA_HASTA, F.TRX_DATE), 'dd/mm/yyyy')||' 23:59:59', 'dd/mm/yyyy hh24:mi:ss')
        AND F.TRX_NUMBER LIKE Nvl(:p_comprobante_like,F.TRX_NUMBER)||'%'
        AND F.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
        AND F.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
        AND cust.party_id = party.party_id
        AND CUST.cust_account_id = CAS.cust_account_id
        AND CAS.party_site_id = P_SITE.party_site_id
        AND CAS.cust_acct_site_id = CSU.cust_acct_site_id
        AND CSU.site_use_code = 'BILL_TO'
        AND CSU.site_use_id=f.bill_to_site_use_id
--        AND F.CUSTOMER_TRX_ID NOT IN (SELECT CUSTOMER_TRX_ID FROM BOLINF.XX_AR_COMP_MAIL_ALL)
        AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
        --AND Nvl(TY.attribute13,'N')='Y'                         --que el tipo de comprobante tenga la marca para ser enviado por mail
        AND (Nvl(TY.attribute13,'N')='SMSI' OR Nvl(TY.attribute13,'N')='SMNI')  -- 14/08/2018 Cambio los valores S/N por otros 4 que permiten manejar el envio de mail y la impresion automatica -- que el tipo de comprobante tenga la marca para ser enviado por mail
        AND Nvl(cas.customer_category_code,'x') = 'HIDROFILO'   -- los comprobantes de HIDROFILO (buyanor) sen envian al mail cargado en el deposito
        AND f.interface_header_attribute10 = dep.organization_id
        AND dep.attribute5 is not NULL;   -- que el deposito tenga mail cargado en el attribute5
