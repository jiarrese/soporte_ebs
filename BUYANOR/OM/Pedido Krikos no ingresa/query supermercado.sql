BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;

xx_om_krk_orders_pk.process


select *
from dba_source
where upper(name) like 'XX%'
and upper(TEXT)

select *
from hz_cust_site_uses
where site_use_id = 389804


select *
from hz_cust_acct_sites_all
where cust_acct_site_id = 230356

select *
from hz_party_sites
where party_site_id  =7533807

select *
from hz_locations
where location_id = 385472

select (SELECT hsu2.primary_salesrep_id
                                   FROM hz_cust_site_uses hsu2
                                   WHERE hsu2.site_use_code = 'SHIP_TO'
                                   AND   hsu2.site_use_id   = tab.ship_to_org_id
                                   AND   hsu2.status = 'A') xx,
                                   tab.ship_to_org_id,
                                   tab.attribute9,
                                   tab.attribute12,
                                   tab.attribute15,
                                   CUSTOMER_PO_NUMBER, 
                                   tab.*,
                                   tab.rowid
from oe_headers_iface_all tab
where 1=1
and creation_date like sysdate
--and org_ID = 2401
--and ordered_date < to_date('21042023','ddmmyyyy')
--and nvl(PRICE_LIST, 'XX') != 'ARSA SPM INC'
--and order_number in (
--94001055782
--)
order by ordered_date asc

2206003457678


XX_OM_KRK_ORDERS_PK.PROCESS

--update (
select x.*,--x.unit_selling_price, x.attribute4, x.ordered_quantity, x.unit_list_price, x.attribute12,
 x.rowid,
 attribute4,
 unit_selling_price,
 unit_list_price,
 ordered_quantity
from oe_lines_iface_all x
where 1=1
--and org_id = 824
and creation_date like sysdate
--and  attribute15 =841947
--)
--) set attribute13 = '94001055001'


select cross_reference, segment1
from mtl_cross_references ref,
     mtl_system_items mtl
where ref.inventory_item_id = mtl.inventory_item_id
and mtl.organization_id = 101
and ref.cross_reference in (
select distinct attribute2
from oe_lines_iface_all x
where creation_date like sysdate-1
)

order by ORIG_SYS_LINE_REF

select x.*, x.rowid
from oe_lines_iface_all x
where creation_date like sysdate


SELECT cab.default_outbound_line_type_id, linea.NAME
                      FROM oe_transaction_types_v cab,
                           oe_transaction_types_v linea,
                           OE_HEADERS_IFACE_ALL OHIA
                     WHERE linea.transaction_type_id = cab.default_outbound_line_type_id
                       AND cab.transaction_type_id = ohia.order_type_id
                       AND ohia.request_id = 216129955
                       AND ohia.attribute15 = '841472'
                       AND ROWNUM = 1

select *
from ar_customers
where customer_id = 389804

select x.*, x.rowid
from oe_headers_iface_all x
where creation_date like sysdate


SELECT ATTRIBUTE15
FROM oe_headers_iface_all
--WHERE INTERFACE_STATUS LIKE 'El numero del campo OC NUMBER ya esta en uso:%'
)


select *
FROM oe_headers_iface_all
WHERE INTERFACE_STATUS LIKE 'El numero del campo OC NUMBER ya esta en uso:%'


135966 --no borrar
135968 --no borrar

7798032710877

select xx.*, xx.rowid
from oe_headers_iface_all xx
where orig_sys_document_ref = '94000917940009179400091794000917940009170000249409'

where order_number = '9400023222'


select xx.*, xx.rowid
from oe_lines_iface_all xx
where attribute15 in (
select attribute15
from oe_headers_iface_all
where 1=1
and org_ID = 1727
and ordered_date < to_date('21042023','ddmmyyyy'))



select *
from oe_headers_iface_all xx
where 1=1
and org_ID = 1727
and ordered_date < to_date('21042023','ddmmyyyy')

where order_number in (

--4200014704
)
)
and org_id = 1727
--and inventory_item_id is null


where attribute15 = '547725'

where org_id = 1727

where order_number = 226377

SELECT DOC_SEQUENCE_VALUE,DOC_SEQUENCE_ID
FROM AP.AP_INVOICES_ALL
WHERE ORG_ID = 1727 
AND CREATION_DATE LIKE SYSDATE-1


select *
from mtl_parameters
where organization_id = 1878

WHERE BATCH_ID = 1127835





select tab.*, tab.rowid
from oe_headers_iface_all tab
--where attribute15 = '437635'
where 1=1
--abd order_number is null
--and org_id = 1727
and order_number in (
18583602)

select *
from oe_headers_iface_all

where org_id = 1727
order by order_number

select xx.*, xx.rowid
from oe_lines_iface_all xx
where 1=1 
and attribute15  in (
--546132
548808
)


select attribute15
from oe_headers_iface_all tab
where 1=1
and order_number in (
940010543
)
)
--) set ATTRIBUTE13 = '94001051001'
--and inventory_item_id is null
--and attribute2 = '1639963'

update (

select tab.*
from oe_lines_iface_all tab
where attribute15 in (
496223,
496224
)

) set attribute13 = '7798008850422'

 468284

7798321150858
7798321150858
7798321150858

/* para borrar lineas de articulos con ean incorrecto */

select *
from oe_lines_iface_all tab
where 1=1
and inventory_item_id is null
and ATTRIBUTE2 in ('94001006')
and org_id = 1727  


order by attribute15

select *
from oe_headers_iface_all
where attribute15  in (
select attribute15
from oe_lines_iface_all tab
where 1=1
and inventory_item_id is null
and ATTRIBUTE2 = '1591434'
and org_id = 1727 
)


and request_date like sysdate

select *
from ar_customers
where customer_name like 'CYRE%'

where customer_id = 335557

select *
from mtl_system_items_b
where segment1 = 'AR5081'

SELECT ohia.customer_po_number, ooh.cust_po_number, ooh.*
--            INTO v_existe
            FROM oe_order_headers ooh
                ,oe_headers_iface_all ohia
            WHERE ooh.cust_po_number = ohia.customer_po_number
            AND   ooh.ship_to_org_id = ohia.ship_to_org_id
            AND ohia.orig_sys_document_ref = :orig_sys_document_ref
            AND ROWNUM = 1


SELECT hca.cust_account_id,                --customer_id
                           hp.party_name,                       --customer_name
                           hca.account_number,                  --customer_number
                           hsu.location,                        --invoice_to_org
                           hsu.warehouse_id,                    --ship_from_org_id
                           HOU.name,                            --ship_from_org
                           hsu.bill_to_site_use_id,             --invoice_to_org_id
                           hsu.site_use_id,                     --ship_to_org_id
                          HCAS.ECE_TP_LOCATION_CODE,
                          TO_CHAR(TRUNC(BOLINF.XX_OM_ARSA_GET_DEL_DAY(hsu.LOCATION, SYSDATE)),'YYYY/MM/DD HH24:MI:SS') -- 11/12/2017 - EFRE
                          ,HSU.SITE_USE_CODE 
                          , HSU.STATUS
                          ,location_id
                          ,HSU.*
                      FROM hz_cust_acct_sites_all      hcas,
                           hz_cust_site_uses       hsu,
                           hz_parties              hp,
                           hz_cust_accounts        HCA,
                           hr_organization_units_v HOU
                      WHERE hp.party_id = hca.party_id
                       AND hcas.cust_account_id   = hca.cust_account_id
                       AND HCAS.CUST_ACCT_SITE_ID = HSU.CUST_ACCT_SITE_ID
                       AND HOU.ORGANIZATION_ID(+)    = HSU.WAREHOUSE_ID
                       AND HSU.SITE_USE_CODE      = 'SHIP_TO'
                       AND HCAS.STATUS            = 'A'
                       AND HSU.STATUS             = 'A'
--                       and hca.cust_account_id = 931768
                        AND location  in ('7797470000687')                                                                                                                    
                       AND HCAS.ECE_TP_LOCATION_CODE in ( --tab.attribute9
                     '7797470000687'
                       )


select *
from fnd_user
where user_id = 5772

select x.*, x.rowid
from hz_cust_site_uses x
where site_use_id = 365786

select *
from hz_locations
where location_id = 352224

select *
from hz_party_sites
where party_site_id = 6140417

select *
from fnd_user
where user_id  =5772

select *
from hz_cust_acct_sites
where ECE_TP_LOCATION_CODE in (
'7797470000007')

select *
from hz_cust_site_uses
where cust_acct_site_id =    191495          

'7798075310133',
'7798075310171',
'7798075310195',
'7798075310201',
'7798075310225',
'7798075310249',
'7798075310256',
'7798075310270',
'7798075310065',
'7798075310072',
'7798075310089'
)


select *
from hz_cust_acct_sites
where ECE_TP_LOCATION_CODE in ( --tab.attribute9
                       '7797470000007')


select *
from hz_cust_site_uses
where cust_acct_site_id  =191388

NO SE ENCUENTRA GLN CONFIGURADO PARA ESA SUCURSAL - salesrep_id
NO SE ENCUENTRA GLN CONFIGURADO PARA ESA SUCURSAL - salesrep_id



select *
from oe_headers_iface_all tab
where length(tab.attribute9||tab.orig_sys_document_ref) > 50
and nvl(org_id, 1727) = 1727


select *--distinct ATTRIBUTE2
from oe_lines_iface_all
where attribute15 in (
select attribute15
from oe_headers_iface_all
where org_id = 1727)
and attribute2 = '0000000000000'

where order_number in (
'179772')
)
--and inventory_item_id is null

select *
from oe_headers_iface_all
where order_number = '165358'

select *
from mtl_parameters
where organization_id = 1741


select order_number, customer_po_number
from oe_headers_iface_all
where attribute15 in (
select attribute15
from oe_lines_iface_all
where attribute2 in (--= '7790843001366'--'7794396046775'
'7794396046775',
'7794396046782')
)


select *
from oe_lines_iface_all
where attribute2 in (
'7794396046775',
'7794396046782')



select distinct attribute2
from oe_lines_iface_all
where org_id = 1727
and inventory_item_id is null

and creation_Date >= trunc(sysdate)-1

select *
from ar_customers

select attribute12,attribute9 
from oe_headers_iface_all
where order_number = '7600000007'


SELECT *                                     -- ORACLE - CDI: Se agrega validacion para procesar unicamente los registros de la organizacion correspondiente
FROM HR_ALL_ORGANIZATION_UNITS HRO 
WHERE HRO.ORGANIZATION_ID = :v_org_id 
AND HRO.ATTRIBUTE6      = :ATTRIBUTE10

SELECT hca.cust_account_id,                --customer_id
                           hp.party_name,                       --customer_name
                           hca.account_number,                  --customer_number
                           hsu.location,                        --invoice_to_org
                           hsu.warehouse_id,                    --ship_from_org_id
                           HOU.name,                            --ship_from_org
                           hsu.bill_to_site_use_id,             --invoice_to_org_id
                           hsu.site_use_id,                     --ship_to_org_id
                          TO_CHAR(TRUNC(BOLINF.XX_OM_ARSA_GET_DEL_DAY(hsu.LOCATION, SYSDATE)),'YYYY/MM/DD HH24:MI:SS') -- 11/12/2017 - EFRE
                          ,HCAS.ECE_TP_LOCATION_CODE
                          ,HCAS.*
                      FROM hz_cust_acct_sites      hcas,
                           hz_cust_site_uses       hsu,
                           hz_parties              hp,
                           hz_cust_accounts        HCA,
                           hr_organization_units_v HOU
                      WHERE hp.party_id = hca.party_id
                       AND hcas.cust_account_id   = hca.cust_account_id
                       AND HCAS.CUST_ACCT_SITE_ID = HSU.CUST_ACCT_SITE_ID
                       AND HOU.ORGANIZATION_ID    = HSU.WAREHOUSE_ID
                       AND HSU.SITE_USE_CODE      = 'SHIP_TO'
                       AND HCAS.STATUS            = 'A'
                       AND HSU.STATUS             = 'A'                                              
                       AND HCAS.ECE_TP_LOCATION_CODE = :attribute9


select *
from ar_customers

where taxpayer_id || global_attribute12 = '202010151709'

select *
from OE_ORDER_TYPES_V
where order_type_id = 2426

SELECT *
                            FROM HZ_CUST_ACCT_SITES HCAS
                               , HZ_CUST_SITE_USES  HSU
                               , FND_LOOKUP_VALUES  FNL
                               , OE_ORDER_TYPES_V OET
                           WHERE HCAS.CUST_ACCT_SITE_ID    = HSU.CUST_ACCT_SITE_ID
                             AND HSU.SITE_USE_CODE         = 'SHIP_TO'
                             AND HCAS.STATUS               = 'A'
                             AND HSU.STATUS                = 'A'
                             AND FNL.LOOKUP_TYPE           = 'XX_ARSA_TIPO_PEDIDO_ORIGEN' 
                             AND FNL.LANGUAGE              = 'ESA' 
                             AND HSU.ORG_ID                = 1727 
                             AND FNL.MEANING               = OET.DESCRIPTION
                             AND HSU.ORDER_TYPE_ID         = OET.ORDER_TYPE_ID                             
                             AND HCAS.ECE_TP_LOCATION_CODE = :ATTRIBUTE9
                             
                             
select *
from oe_headers_iface_all
--where orig_sys_document_ref like '7600000007%'
where order_number = '7600000007'


SELECT cross_reference, COUNT(1)
FROM mtl_cross_references
GROUP BY cross_reference HAVING COUNT(1) > 1

select cross_reference, segment1--, count(1)--, mtl.organization_id
from mtl_cross_references ref,
     mtl_system_items mtl
where ref.inventory_item_id = mtl.inventory_item_id
and mtl.organization_id = 101
--group by cross_reference, segment1 having count(1) > 1
--, mtl.organization_id
--and mtl.segment1 = 'AR5175'
and ref.cross_reference in (
'7794396000036',
'7794396000043',
'7794396000937',
'7794396001156',
'7794396001163',
'7794396004584',
'7794396004645',
'7794396046751',
'7794396046782',
'7794396046775',
'7794396046799',
'7794396046850',
'7794396046874',
'2104396200001'
)

SELECT * FROM XX_ARSA_INV_EAN_ARTICULOS_V
where articulo = 'AR9104'



AR5168
AR5169
AR5170



'7798321150315')

,
'7798127631841',
'7790843000208',
'7790843001151',
'7790843001205')

,
'7798127631834',
'7798127631841',
'7790843000208',
'7790843001151',
'7790843001205',
'7798153600194'
)

--'7798127631827',
--'7798127631834',
--'7798127631841',
--'7790843000208'
--)
7798321150674
7798321150223
7798321150285
7798321150292
7798321150315
7798321150445
7798321150629
77940339
7790080040876
7790080040890
7790080040906
'7790080040913
'7790080065145
'7790080065183
'7790080065190
'7790080067620
'7790080067637
'7790080067927
'7790080068580
'7798321150070
'7798321150216
)


'7794820015018',
'7794820015162',
'7791564000461',
'0000099923539',
'7794820015193',
'7794820901748',
'7794820014981',
'7794820901700',
'7794820901809',
'7794820901588',
'7791564135453',
'7794820901656',
'7791564136467',
'7794820012598',
'7794820020586',
'7794820015278',
'7794820015155',
'7794820901816',
'7794820003787',
'7794820006337',
'7794820015186',
'7794820011461',
'7791564012488',
'7794820015179',
'7891143018396',
'7794820901717',
'7794820901762',
'7791564136542',
'7794820000595',
'7791564006081',
'7794820000601',
'7794820020678',
'7794820004159',
'7791564000454',
'7794820901649',
'7794820012406',
'7791564012495',
'0000099923538',
'7794820014967',
'7794820020340',
'7794820901755',
'7794820901571',
'7794820901779',
'7794820001653',
'0000099923537',
'7794820901786',
'7794820012567'
) 


select distinct cross_reference
from mtl_cross_references ref

where ref.cross_reference in (
'7790064001701',
'7790064001718',
'7790064001725',
'7790064001909',
'7790064002029',
'7790064000124'
)

'7794396046768'
) 



select *
from oe_lines_iface_all
where attribute2 = '0000099923537'

select *
from mtl_system_items_b
where segment1 in (
'AR5062',
'AR5077',
'AR5061',
'AR5081',
'AR5060',
'AR5054',
'AR5031',
'AR5082',
'AR5030'
)
and organization_id = (select organization_id from mtl_parameters where organization_code = 'R03')

where inventory_item_id in (
4113440,
4110466
)
and organization_id = 101

select *
from oe_transaction_types_vl
where transaction_type_id  =2674

4850094840

7798127631483
7798127631667
7798127631490



select order_number
from oe_headers_iface_all tab
where length(tab.attribute9||tab.orig_sys_document_ref) <=50
and nvl(org_id, 1727) = 1727


update (
select attribute9, length(attribute9),substr(tab.orig_sys_document_ref, length(tab.orig_sys_document_ref)-36, 36), tab.orig_sys_document_ref, order_number, length(tab.attribute9||tab.orig_sys_document_ref)
from oe_headers_iface_all tab
where length(tab.attribute9||tab.orig_sys_document_ref) >50
and nvl(org_id, 1727) = 1727
) set orig_sys_document_ref =substr(orig_sys_document_ref, length(orig_sys_document_ref)-36, 36)  

select *--distinct attribute2
from oe_lines_iface_all
where attribute15 in (
select attribute15 from oe_headers_iface_all tab)
and inventory_item_id is null
and org_id = 1727

where orig_sys_document_ref='779484000003277948400000327794840000032033734')

where length(tab.attribute9||tab.orig_sys_document_ref)< 50)
and order_source_id is null 


UPDATE oe_headers_iface_all tab
SET tab.orig_sys_document_ref = tab.attribute9||tab.orig_sys_document_ref
WHERE tab.request_id          = p_request_id
AND tab.orig_sys_document_ref != tab.attribute9||tab.orig_sys_document_ref -- SOLO CUANDO NO ES LO MISMO
AND NVL(error_flag, 'N')      = 'N';



SELECT hp.party_name,
       hl.address1 ||' - '||hl.city ||' - '|| hl.state
       || 'CP('|| hl.postal_code ||') - '|| hl.province DIRECCION
,hl.*
    FROM hz_parties             hp,
         hz_party_sites         hps,
         hz_locations           hl,
         hz_cust_accounts_all   hca,
         hz_cust_acct_sites_all hcsa,
         hz_cust_site_uses_all  hcsu
    WHERE  hp.party_id            = hps.party_id
    AND    hps.location_id        = hl.location_id
    AND    hp.party_id            = hca.party_id
    AND    hcsa.party_site_id     = hps.party_site_id
    AND    hcsu.cust_acct_site_id = hcsa.cust_acct_site_id
    AND    hca.cust_account_id    = hcsa.cust_account_id
    AND    hcsu.site_use_code     = 'BILL_TO'
    AND    hcsu.org_id            = NVL(FND_PROFILE.VALUE('ORG_ID'),1727)
    AND    hcsu.primary_flag      = 'Y'  

'94000045-004'



SELECT *
FROM AP_PAYMENT_SCHEDULES_ALL
WHERE CHECKRUN_ID IS NOT NULL
AND ORG_ID = 1727
ORDER BY LAST_UPDATE_DATE DESC


STOCK-CTC_412202012132.dat





select *
from OE_LINES_IFACE_ALL
where nvl(org_id, -99) != 1727
and creation_date < trunc(sysdate) - 30

---3349

select *
from OE_HEADERS_IFACE_ALL
where attribute15 in (
select distinct attribute15
from OE_LINES_IFACE_ALL
where nvl(org_id, -99) = 1727
--and creation_date < trunc(sysdate) - 30
)



select *
from oe_headers_iface_all
where org_id = 1727


select *
from oe_lines_iface_all tab
where 1=1
and inventory_item_id is null
and ATTRIBUTE2 = '1591434'
and org_id = 1727 


select *
from oe_lines_iface_all tab
where 1=1
and org_id = 1727

XX_OM_QMTARSA_PKG


select sysdate from dual

/* query alert XX_OM_ARSA_SIN_PED_INGRESADOS */

select DISTINCT TO_CHAR(SYSDATE-1/24, 'DD/MM/YYYY HH24:MI:SS')
--INTO &FECHA
from dual
where 1=1
and (sysdate-1/24) >= (
select max(creation_date) from (
select max(creation_date) creation_date
from OE_HEADERS_IFACE_ALL
where 1=1
and (org_id = 1727 OR org_id IS NULL)
union
select max(creation_date) creation_date
from oe_order_headers_all
where org_id = 1727
and request_id is not null
and cust_po_number not like '0000%'
)
)


select max(creation_date)
from oe_order_headers_all
where org_id = 1727
and request_id is not null

/interface/i_aaaa/PAAA1I/incoming, 
/interface/i_aaaa/PAAA1I/bad, 
/interface/i_aaaa/PAAA1I/incoming/processed, XXKRKP,


select *
from OE_HEADERS_IFACE_ALL
where attribute15 in (
select distinct attribute15
from OE_LINES_IFACE_ALL
where nvl(org_id, -99) = 1727
--and creation_date < trunc(sysdate) - 30
)


select *
from OE_HEADERS_IFACE_ALL
where 1=1
and (org_id = 1727 OR org_id IS NULL) 



select *
from oe_order_headers_all
where order_number = '940530107' 


select attribute19--max(creation_date) creation_date
from oe_order_headers_all
where org_id = 1727
and request_id is not null
and cust_po_number not like '0000%'
order by creation_date desc


select attribute15
from oe_lines_iface_all tab
where 1=1
--and inventory_item_id is null
and ATTRIBUTE2 = '1591434'
and org_id = 1727 

select *--distinct ORIG_SYS_DOCUMENT_REF
from oe_lines_iface_all tab
where 1=1
and attribute15 in (
458702,
458722,
458759,
458740,
458717,
458710,
458745
)




select *
from oe_lines_iface_all
where ordered_quantity = 0
and creation_date >= trunc(sysdate)-1



select *
from oe_headers_iface_all
where org_id = 1727

where creation_date like sysdate

where attribute15 in (
468292,
468293,
468284,
468285,
468286,
468287,
468288,
468289,
468420
)


select *
from oe_lines_iface_all
where org_id = 1727


select *
from oe_order_lines_all
where org_id = 1727
and creation_date like sysdate

order by creation_Date desc




203216

XX_OM_ARSA_KRK_ORDERS_PK

select *
from ar_customers
where customer_name = 'LUENGO GUSTAVO OSVALDO'


select *
FROM
	ra_customer_trx_all xaapi
LEFT OUTER JOIN XX_RA_CUSTOMERS_BILL_TO xrcbt ON
	xaapi.sold_to_customer_id = xrcbt.customer_id
where xrcbt.ACC_SITE_ATTRIBUTE15 = 'ARSAPROV'

trx_number, trx_date, trx_type, cliente, importe_total, importe_aplicado


7798321151428
7798321151428

select *
from mtl_system_items
where inventory_item_id = 4105070


select *
from ar_customers
where customer_id = 91543


select *
FROM zx_lines_det_factors
WHERE application_id = 660
AND entity_code = 'OE_ORDER_HEADERS'
AND event_class_code = 'SALES_TRANSACTION_TAX_QUOTE'
and internal_organization_id = 1727;


XX_OM_ARSA_KRK_ORDERS_PK



select *
from XX_ARSA_APINV_IFACE_TBL


--update (
select *
from ap_invoices_all
where org_id = 1727 
and batch_id = 1127835
--) set TAX_INVOICE_RECORDING_DATE = trunc(sysdate)


select *--count(1)
from oe_headers_iface_all
where org_id = 1727



SELECT *
from oe_headers_iface_all

where orig_sys_docu,e= '11055073063301101154'

select *
FROM qp_secu_list_headers_v 
WHERE LIST_HEADER_ID = 517453

where order_number = 246219

select *
from oe_lines_iface_all
where attribute15 in (
SELECT attribute15
from oe_headers_iface_all
where order_number = 246219)



SELECT *--1 -- ORACLE - CDI: Se agrega validacion para procesar unicamente los registros de la organizacion correspondiente
  FROM HR_ALL_ORGANIZATION_UNITS HRO
 WHERE     HRO.ORGANIZATION_ID = 1727
       AND HRO.ATTRIBUTE6 =  9930715260898
       
       
       
       
select distinct cross_reference, segment1--, mtl.organization_id
from mtl_cross_references ref,
     mtl_system_items mtl
where ref.inventory_item_id = mtl.inventory_item_id
--and mtl.segment1 = 'AR5085'
and ref.cross_reference in (
'7798176000582',
       


select *
from wf_notifications
where 1=1--begin_date like sysdate
and user_key = '41356'





XX_AP_CTACTE_ARSA_PK


select *
from xxarpvbr_temp


select *
from oe_order_headers_all
where org_id = 1727
and request_id = 130904966 


SELECT *
FROM AR_CUSTOMERS
WHERE CUSTOMER_NAME = 'ALBERDI S.A.'


/* Formatted on 7/6/2022 17:08:52 (QP5 v5.318) */
SELECT NVL (hcpe.email_address, '')
  FROM HZ_PARTY_SITES     hps,
       HZ_LOCATIONS       hl,
       HZ_RELATIONSHIPS   hzr,
       PO_VENDORS         pv,
       HZ_PARTIES         hp,
       HZ_CONTACT_POINTS  hcpe
 WHERE     hps.location_id = hl.location_id
       AND NVL (hps.end_date_active, SYSDATE) >= SYSDATE
       AND hps.party_id = hzr.object_id
       AND hzr.relationship_type = 'CONTACT'
       AND hzr.relationship_code = 'CONTACT_OF'
       AND hzr.subject_type = 'PERSON'
       AND hzr.subject_table_name = 'HZ_PARTIES'
       AND hzr.object_type = 'ORGANIZATION'
       AND hzr.object_table_name = 'HZ_PARTIES'
       AND hzr.status = 'A'
       AND (hzr.end_date IS NULL OR hzr.end_date > SYSDATE)
       AND pv.party_id = hzr.object_id
       AND hzr.subject_id = hp.party_id
       AND UPPER (NVL (hp.person_last_name, 'X')) LIKE ('PAGO%')
       AND hcpe.OWNER_TABLE_ID(+) = hzr.PARTY_ID
       AND hcpe.OWNER_TABLE_NAME(+) = 'HZ_PARTIES'
       AND hcpe.CONTACT_POINT_TYPE(+) = 'EMAIL'
       AND hcpe.primary_flag(+) = 'Y'
       AND (hcpe.status IS NULL OR hcpe.status IN ('A', 'I'))
       AND hcpe.EMAIL_ADDRESS IS NOT NULL
       AND EXISTS
               (SELECT 1
                  FROM ap_supplier_contacts ASCS
                 WHERE     (   ASCS.inactive_date IS NULL
                            OR ASCS.inactive_date > SYSDATE)
                       AND hzr.relationship_id = ASCS.relationship_id
                       AND hzr.party_id = ASCS.rel_party_id
                       AND hps.party_site_id = ASCS.org_party_site_id
                       AND hzr.subject_id = ASCS.per_party_id)
       AND PV.vendor_id = :PAY_SUM_FOLDER.VENDOR_ID
       AND hps.party_site_id = :PAY_SUM_FOLDER.PARTY_SITE_ID
       AND ROWNUM <= 1



select *
from fnd_user
where user_id = 6867



select *
from hz_cust_acct_sites
where ORIG_SYSTEM_REFERENCE = '94000075-282'


select *
from fnd_user
where user_id = 6867


select *
from gl_je_headers
where period_name = 'JUN-22'
AND DESCRIPTION = 'Cheques rechazados al 23.06.22'

where je_header_id  =181086966





GMF_GMFINVAL_XMLP_PKG.TOTALCOSTCP_p


select *
from ar_customers
where customer_name = 'MARTIN H - DELLA VEDOVA SUSANA'


SELECT *
  FROM HR_ALL_ORGANIZATION_UNITS HRO
 WHERE     HRO.ORGANIZATION_ID = 1727
 
       AND HRO.ATTRIBUTE6 = OEHI.ATTRIBUTE10
       

select ATTRIBUTE10, OEHI.*
from oe_headers_iface_all OEHI
            WHERE     OEHI.order_source = :p_source
                   --  AND   request_id              IS NULL  -- Agregado para procesar solo nuevas corridas del concurrente
                   AND (   (    :p_order_number IS NULL
                            AND NVL (OEHI.ready_flag, 'N') = 'N'
                            AND (       :p_new_only = 'Y'
                                    AND OEHI.error_flag IS NULL
                                 OR :p_new_only = 'N'))
                        OR (    :p_order_number IS NOT NULL
                            AND OEHI.order_number = :p_order_number))
                   AND EXISTS
                           (SELECT 1 -- ORACLE - CDI: Se agrega validacion para procesar unicamente los registros de la organizacion correspondiente
                              FROM HR_ALL_ORGANIZATION_UNITS HRO
                             WHERE     HRO.ORGANIZATION_ID = :v_org_id
                                   AND HRO.ATTRIBUTE6 = OEHI.ATTRIBUTE10);
                                    
       9930715260898
       
       
       
update (       
select *
from oe_headers_iface_all 
where attribute10 = '9930715260898'
and PRICE_LIST = 'ARSA SPM INC'
) set       attribute10 = '-9930715260898'       


/* PARA VOLVER A METER LOS PEDIDOS DE INC */

update (
select *
from oe_headers_iface_all 
where attribute10 = '-9930715260898'
and PRICE_LIST = 'ARSA SPM INC'
--AND CUSTOMER_PO_NUMBER IN ()
--) set attribute10 = '9930715260898'       
) set org_id = 1727



update (
select *
from oe_headers_iface_all
where org_id = 1727
and order_source = 'Supermercados'
and price_list = 'ARSA SPM INC'
) set org_id = -1727


select *
from oe_headers_iface_all
where org_id = 1727
--and order_source = 'Supermercados'
--and price_list = 'ARSA SPM INC'

select *
from oe_headers_iface_all
where org_id in (1727, -1727)






select *
from all_objects
where object_name like 'XX%COSTO%'
AND OBJECT_TYPE = 'TABLE'
--and status = 'INVALID'


XX_AR_ARSACMG_PKG


SELECT *
FROM XX_ARSA_COSTOS_IND


select *
from oe_lines_iface_all
where org_id = 1727
and attribute15 in (
select attribute15
from oe_headers_iface_all
where org_id = -1727
and order_source = 'Supermercados'
and price_list = 'ARSA SPM INC'
)


select *
from oe_headers_iface_all
where org_id = -1727
and order_source = 'Supermercados'
and price_list = 'ARSA SPM INC'



select *
from wf_notifications
where begin_date like sysdate
order by begin_date desc




select x.*, x.rowid
from oe_lines_iface_all x
where not exists (select 1 from oe_headers_iface_all
where org_id = 1727 
and attribute15 = x.attribute15)




select *
from oe_headers_iface_all tab
where 1=1
and org_ID = 1727
and interface_status is not null


select 

fnd_request.add_delivery_option 



XX_AR_IMP_FACCAEA_PK



select sysdate - 83
from dual


58870463057
58870463057



select *
from oe_lines_iface_all tab
where 1=1
and org_ID = 1727
and attribute15 in (
select attribute15
from oe_headers_iface_all tab
where 1=1
and org_id = 1727
and customer_po_number = :p_customer_po_number
and order_number = :p_order_number
)

select *
from oe_headers_iface_all tab
where 1=1
and org_ID = 1727
and customer_po_number = :p_customer_po_number
and order_number = :p_order_number




select *
from fnd_user
where user_id = 6525



SELECT qlh.name
--          INTO l_list_name
          FROM hz_cust_acct_sites          hcas,
               hz_cust_acct_sites_all_dfv  hcas_dfv,
               HZ_CUST_SITE_USES           hccu,
               qp_qualifiers               qpq,
               qp_list_headers_vl          qlh
         WHERE     hcas.ROWID = hcas_dfv.row_id
               AND hccu.cust_acct_site_id = hcas.cust_acct_site_id
               AND hccu.site_use_id in (270558, 288286)
               AND qpq.qualifier_attr_value = hcas_dfv.xx_ar_canal_sucursal
               AND qpq.qualifier_context = 'XX_CUSTOMER_SITE'
               AND qpq.comparison_operator_code = '='
               AND NVL (TRUNC (qpq.start_date_active), TRUNC (SYSDATE)) <=
                   TRUNC (SYSDATE)
               AND NVL (TRUNC (qpq.end_date_active), TRUNC (SYSDATE)) >=
                   TRUNC (SYSDATE)
               AND qpq.list_type_code = 'PRL'
               AND qpq.active_flag = 'Y'
               AND qlh.list_header_id = qpq.list_header_id
--               AND NVL (TRUNC (qlh.start_date_active), TRUNC (SYSDATE)) <=
--                   TRUNC (SYSDATE)
--               AND NVL (TRUNC (qlh.end_date_active), TRUNC (SYSDATE)) >=
--                   TRUNC (SYSDATE)
               AND qlh.active_flag = 'Y';
               
               
select *
from qp_qualifiers



SELECT NVL (hsu2.ORDER_TYPE_ID,
                                        hsu.ORDER_TYPE_ID)
                                       ORDER_TYPE_ID,
                                   NVL (hsu2.PAYMENT_TERM_ID,
                                        hsu.PAYMENT_TERM_ID)
                                       PAYMENT_TERM_ID              -- SA2-407
                                                      ,
                                   opl.CURRENCY_CODE,
                                   opl.NAME,
                                   opl.PRICE_LIST_ID
                              FROM hz_cust_site_uses  hsu,
                                   hz_cust_site_uses  hsu2,
                                   oe_price_lists_v   opl,
                                   oe_price_lists_v   opl2
                             WHERE     hsu.SITE_USE_CODE = 'BILL_TO'
                                   AND hsu2.SITE_USE_CODE = 'SHIP_TO'
                                   AND hsu.ORG_ID = hsu2.ORG_ID
                                   AND hsu.PRICE_LIST_ID =
                                       opl.PRICE_LIST_ID(+)
                                   AND hsu2.PRICE_LIST_ID =
                                       opl2.PRICE_LIST_ID(+)
                                   AND hsu.SITE_USE_ID in (362853, 362855)
                                   AND hsu2.SITE_USE_ID in (270558, 288286)
                                   
                                   
SELECT *
FROM hz_cust_site_uses
WHERE SITE_USE_ID in (270558, 288286)



select *
from oe_headers_iface_all
where org_id = 1727
--and header_id is  null
and nvl(return_reason_code, 'XX') != 'RETURN'


oe_order_headers_all        

P_ITEM_DELETE_FLAG



SELECT count(1)

from oe_headers_iface_all tab
where 1=1
and org_ID = 1727
and error_flag = 'Y'


select xx.*, xx.rowid
from cst_reconciliation_summary xx
where OPERATING_UNIT_ID = 1727
and po_distribution_id = 1293848

select xx.*, xx.rowid
from cst_ap_po_reconciliation xx
where OPERATING_UNIT_ID = 1727
and po_distribution_id = 1293848



SELECT FROM_CURRENCY, TO_CURRENCY, SHOW_INVERSE_CON_RATE
FROM GL_DAILY_RATES_V
WHERE     FROM_CURRENCY = 'PES'
AND USER_CONVERSION_TYPE = 'Corporate'
AND CONVERSION_DATE = TRUNC (SYSDATE) -- fecha



SELECT *
FROM oe_headers_iface_all
where org_id = 824


SELECT NVL (hsu2.ORDER_TYPE_ID,
                                        hsu.ORDER_TYPE_ID)
                                       ORDER_TYPE_ID,
                                   NVL (hsu2.PAYMENT_TERM_ID,
                                        hsu.PAYMENT_TERM_ID)
                                       PAYMENT_TERM_ID              -- SA2-407
                                                      ,
                                   NVL(opl2.CURRENCY_CODE, opl.CURRENCY_CODE),
                                   NVL(opl2.NAME, opl.NAME),
                                   NVL(opl2.PRICE_LIST_ID, opl.PRICE_LIST_ID),
                                   hsu.SITE_USE_ID,
                                   hsu2.SITE_USE_ID
                              FROM hz_cust_site_uses  hsu,
                                   hz_cust_site_uses  hsu2,
                                   oe_price_lists_v   opl,
                                   oe_price_lists_v   opl2
                             WHERE     hsu.SITE_USE_CODE = 'BILL_TO'
                                   AND hsu2.SITE_USE_CODE = 'SHIP_TO'
                                   AND hsu.ORG_ID = hsu2.ORG_ID
                                   AND hsu.PRICE_LIST_ID =
                                       opl.PRICE_LIST_ID(+)
                                   AND hsu2.PRICE_LIST_ID =
                                       opl2.PRICE_LIST_ID(+)                                                                              
                                   AND hsu.SITE_USE_ID = 270518
--                                       tab.invoice_to_org_id
                                   AND hsu2.SITE_USE_ID = 270525
                                   
select *
from oe_price_lists_v                                   



SELECT OH.ORDER_NUMBER,
                     (SELECT HZP.PARTY_NAME
                        FROM HZ_CUST_ACCT_SITES_ALL HZS,
                             HZ_CUST_SITE_USES_ALL HZU,
                             HZ_PARTY_SITES    HPS,
                             HZ_PARTIES        HZP
                       WHERE     HZU.CUST_ACCT_SITE_ID = HZS.CUST_ACCT_SITE_ID
                             AND HZS.PARTY_SITE_ID = HPS.PARTY_SITE_ID
                             AND HPS.PARTY_ID = HZP.PARTY_ID
                             AND HZU.SITE_USE_ID = OH.SHIP_TO_ORG_ID)
                         PARTY_NAME,
                     (SELECT HZU.LOCATION
                        FROM HZ_CUST_SITE_USES_ALL HZU
                       WHERE HZU.SITE_USE_ID = OH.SHIP_TO_ORG_ID)
                         LOCATION,
                      ION.ORGANIZATION_CODE DEPOSITO
--                INTO &ORDER_NUMBER, &CLIENTE, &SUCURSAL, &DEPOSITO
                FROM OE_ORDER_HEADERS_ALL      OH,
                     OE_ORDER_LINES_ALL          OOL,
                     MTL_PARAMETERS ION,
                     WSH.WSH_DELIVERY_DETAILS    WDD,
                     WSH.WSH_DELIVERY_ASSIGNMENTS WDA
               WHERE     OH.HEADER_ID = OOL.HEADER_ID
                     AND WDD.INVENTORY_ITEM_ID = OOL.INVENTORY_ITEM_ID
                     AND ION.ORGANIZATION_ID = OOL.SHIP_FROM_ORG_ID
                     AND WDD.ORGANIZATION_ID = ION.ORGANIZATION_ID
                     AND OH.ORG_ID = OOL.ORG_ID
                     AND OH.ORG_ID = WDD.ORG_ID
                     AND NVL (OOL.CANCELLED_FLAG, 'N') = 'N'
                     AND OOL.OPEN_FLAG = 'Y'                   --LÍNEA ABIERTA
                     AND OOL.BOOKED_FLAG = 'Y'              --LÍNEA REGISTRADA
                     AND OOL.SHIPPABLE_FLAG = 'Y'             --LÍNEA ENVIABLE
                     AND NVL (OOL.FULFILLED_FLAG, 'N') = 'N'  --LÍNEA CUMPLIDA
                     AND WDD.RELEASED_STATUS = 'Y' --ENVIO EN ETAPAS/CON SELECCIÓN CONFIRMADA
                     AND OH.HEADER_ID = WDD.SOURCE_HEADER_ID
                     AND OOL.LINE_ID = WDD.SOURCE_LINE_ID
                     AND WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
                     AND WDA.DELIVERY_ID IS NULL
                     AND NOT EXISTS
                             (SELECT 1
                                FROM OE_ORDER_HOLDS_ALL HOLDS
                               WHERE     HOLDS.HEADER_ID = OH.HEADER_ID
                                     AND NVL (HOLDS.RELEASED_FLAG, 'N') = 'N')
                     AND NOT EXISTS
                             (SELECT 1
                                FROM XX_OM_PV_LINES_GEN_FILE XLGF
                               WHERE     XLGF.HEADER_ID = OOL.HEADER_ID
                                     AND XLGF.LINE_ID = OOL.LINE_ID)
                     AND NOT EXISTS
                             (SELECT 1
                                FROM XX_OM_QMTARS_TMP XLGF
                               WHERE     XLGF.ORDER_HEADER_ID = OOL.HEADER_ID
                                     AND XLGF.ORDER_LINE_ID = OOL.LINE_ID)
                     -- Ignacio Trujillano // 10/04/2019 // Modificacion por cambio en el LOTE.
                     -- Ignacio Trujillano // 01/10/2021 // Volvemos a activar la funcionalidad para no enviar mas de una linea del mismo articulo
                     AND NOT EXISTS
                             (  SELECT OEL.INVENTORY_ITEM_ID, COUNT (*) CUENTA
                                  FROM WSH.WSH_DELIVERY_DETAILS OEL
                                 WHERE     OEL.SOURCE_HEADER_ID = OOL.HEADER_ID
                                       AND OEL.RELEASED_STATUS = 'Y'
                              GROUP BY OEL.INVENTORY_ITEM_ID
                                HAVING COUNT (*) > 1)
                     -- Ignacio Trujillano // 01/10/2021 // Volvemos a activar la funcionalidad para no enviar mas de una linea del mismo articulo
                     AND OH.ORDER_TYPE_ID IN
                             (SELECT DISTINCT LOOKUP_CODE
                                FROM FND_LOOKUP_VALUES
                               WHERE     LOOKUP_TYPE =
                                         'XX_OM_QMTARS_ORDER_TYPE'
                                     AND LANGUAGE = 'ESA')
                     AND ION.ORGANIZATION_ID IN
                             (SELECT DISTINCT TAG
                                FROM FND_LOOKUP_VALUES
                               WHERE     LOOKUP_TYPE =
                                         'XX_OM_QMTARS_ORDER_TYPE'
                                     AND LANGUAGE = 'ESA')
                     AND OOL.INVENTORY_ITEM_ID NOT IN
                             (SELECT DESCRIPTION
                                FROM FND_LOOKUP_VALUES
                               WHERE     LOOKUP_TYPE = 'XX_ARSA_PALLETS_CFG'
                                     AND LANGUAGE = 'ESA'
                                     AND LOOKUP_CODE = 'XX_ITEM_PALLET')
                      AND (SELECT HZS.GLOBAL_ATTRIBUTE10
                        FROM HZ_CUST_ACCT_SITES_ALL HZS, HZ_CUST_SITE_USES_ALL HZU
                       WHERE     HZU.CUST_ACCT_SITE_ID = HZS.CUST_ACCT_SITE_ID
                             AND HZU.SITE_USE_ID = OH.SHIP_TO_ORG_ID) IS NULL
                     AND (SELECT HZS.GLOBAL_ATTRIBUTE11
                        FROM HZ_CUST_ACCT_SITES_ALL HZS, HZ_CUST_SITE_USES_ALL HZU
                       WHERE     HZU.CUST_ACCT_SITE_ID = HZS.CUST_ACCT_SITE_ID
                             AND HZU.SITE_USE_ID = OH.SHIP_TO_ORG_ID) IS NULL
AND OH.ORDERED_DATE > TO_DATE('01122022','DDMMYYYY')                  
            GROUP BY OH.ORDER_NUMBER,
                     OH.HEADER_ID,
                     OH.ORDER_TYPE_ID,
                     ION.ORGANIZATION_ID,
                     OH.SHIP_TO_ORG_ID,
                     ION.ORGANIZATION_CODE
            ORDER BY OH.ORDER_NUMBER;
            

select *            
from XX_AP_AR_PROV_CLI_V            


SELECT hsu2.WAREHOUSE_ID, ECE_TP_LOCATION_CODE
FROM hz_cust_acct_sites_all HCAS,
hz_cust_site_uses hsu2
WHERE HCAS.ECE_TP_LOCATION_CODE IN (
'7797470100134',
'7797470000687'
)
AND hsu2.site_use_code = 'SHIP_TO'
--AND hcas.cust_account_id   = hca.cust_account_id
AND HCAS.CUST_ACCT_SITE_ID = hsu2.CUST_ACCT_SITE_ID
AND   hsu2.status = 'A'


xx_om_krk_orders_pk.process

select *
from ra_customer_trx_all


select *--attribute6, unit_selling_price, attribute4, ordered_quantity, unit_list_price
from oe_lines_iface_all
where creation_date like sysdate
and ordered_quantity = 0