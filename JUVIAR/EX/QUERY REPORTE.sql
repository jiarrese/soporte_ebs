BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 164);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;



select *
from mtl_system_items
where segment1 = 'JUGOFLETE'


SELECT DISTINCT
  HCA.CUST_ACCOUNT_ID customer_id
, plh.puerto
, plh.nro_packing_list
, PLH.PACKING_LIST_HEADER_ID
, PLH.FECHA_EMISION
, plh.observaciones
, plh.marca
, PLL.PACKING_LIST_LINE_ID
, oe.ORDERED_QUANTITY                                     CANT_SOLICITADA          
, NVL(WDD.PICKED_QUANTITY,PLL.PICKED_QUANTITY)        CANT_SELECCIONADA   
, oe.PRICING_QUANTITY_UOM REQUESTED_QUANTITY_UOM_ORIGEN   
, OE.ORDER_QUANTITY_UOM REQUESTED_QUANTITY_UOM1                  
, HZP.PARTY_NAME                 CUSTOMER_NAME
, hca.ACCOUNT_NUMBER    customer_number
, wdd.inventory_item_id
, wdd.item_description
, wdd.item_description||'-'  item
, wdd.organization_id
, wdd.SHIPPED_QUANTITY
, wdd.requested_quantity_uom
, plh.SHIP_METHOD_LOOKUP_CODE           ship_method_code
, wcs.ship_method_meaning
, wdd.source_header_id
, wdd.delivery_detail_id
, wdd.lot_number
, oe.attribute10
, oe.line_number
, NVL(HZP.TAX_REFERENCE, HZP.JGZZ_FISCAL_CODE || HCA.GLOBAL_ATTRIBUTE12) JGZZ_FISCAL_CODE
, HZL.ADDRESS1||' '||HZL.ADDRESS2||' '||HZL.ADDRESS3  CUST_ADDRESS 
, HZL.CITY  CUST_CITY
, HZL.STATE CUST_STATE
, HZL.POSTAL_CODE CUST_ZIP
, HZL.CITY||','||HZL.STATE||' '||HZL.POSTAL_CODE  CUST_CITY_STATE
, FT2_VL.TERRITORY_SHORT_NAME	 CUST_COUNTRY
, company.logo_asoc
, company.C_shipper_cuit                                                           shipper_cuit
, company.C_shipper_ib                                                              shipper_ib
, company.C_shipper_ImptoInter                                                 shipper_ImptoInter
, company.C_shipper_inicio                                                         shipper_inicio
, company.C_shipper_condIVA                                                   shipper_condIVA
, pll.number_of_packages
, pll.picked_gross_quantity
, pll.tare
, address.loc_address
, address.loc_city
, address.province_name
FROM
  (
    SELECT REG.REGISTERED_NAME C_NAME, NULL LOGO_ASOC, HRL.LOCATION_CODE C_DIRECCION, FLV.DESCRIPTION C_SHIPPER_CONDIVA,		  
    NULL C_SHIPPER_IMPTOINTER, SUBSTR(REG.REGISTRATION_NUMBER,1,2)||'-'||SUBSTR(REG.REGISTRATION_NUMBER,3,8)||'-'||SUBSTR(REG.REGISTRATION_NUMBER,-1) C_SHIPPER_CUIT, 
    HRL.GLOBAL_ATTRIBUTE20 C_SHIPPER_IB, TO_DATE(SUBSTR(HRL.GLOBAL_ATTRIBUTE14,1,10), 'rrrr/mm/dd') C_SHIPPER_INICIO,
    HRL.GLOBAL_ATTRIBUTE15 C_NRO_CAI, TO_CHAR(TO_DATE(HRL.GLOBAL_ATTRIBUTE16),'DD/MM/YYYY') C_FECHA_CAI
    FROM XLE_ENTITY_PROFILES lep, XLE_REGISTRATIONS reg, XLE_JURISDICTIONS_B jur, HR_LOCATIONS_ALL HRL, fnd_lookup_values_vl  flv
    WHERE lep.transacting_entity_flag = 'Y'
    AND lep.legal_entity_id = reg.source_id
    AND reg.source_table = 'XLE_ENTITY_PROFILES'
    AND reg.identifying_flag = 'Y'
    AND jur.jurisdiction_id = reg.jurisdiction_id
    AND HRL.LOCATION_ID = REG.LOCATION_ID
    AND FLV.LOOKUP_CODE = HRL.GLOBAL_ATTRIBUTE1
    AND flv.lookup_type = 'ORGANIZATION_CLASS'  
    AND LEP.LEGAL_ENTITY_ID IN (SELECT HOU.DEFAULT_LEGAL_CONTEXT_ID
    FROM   hr_operating_units hou WHERE  1=1 AND hou.organization_id = mo_global.get_current_org_id)
  ) company,
 (select HRL.ADDRESS_LINE_1||' '||HRL.ADDRESS_LINE_2||' '||HRL.ADDRESS_LINE_3  LOC_ADDRESS 
    , HRL.TOWN_OR_CITY  LOC_CITY
    , PRV.PROVINCE_NAME,
    HRO.organization_id 
    from HR_ORGANIZATION_UNITS_V  hro,
    HR_LOCATIONS_ALL HRL,
    JL_AR_AP_PROVINCES PRV
    where hro.location_id = hrl.location_id
    AND HRO.REGION_2 = PRV.PROVINCE_CODE ) address,
  wsh_carrier_services_v   wcs,
  xx_ex_packing_list_headers  plh,
  xx_ex_packing_list_lines    pll,
  WSH_DELIVERY_DETAILS      wdd,
  OE_ORDER_LINES OE,
  HZ_CUST_ACCOUNTS HCA,  
  HZ_CUST_ACCT_SITES HCAS,  
  HZ_LOCATIONS HZL, 
  HZ_PARTY_SITES HZPS,
  HZ_PARTIES HZP,
  fnd_territories_vl        ft2_vl,
  mtl_system_items          mtl
WHERE plh.packing_list_header_id = pll.packing_list_header_id  
  AND plh.ship_method_lookup_code = wcs.ship_method_code
  AND WDD.DELIVERY_DETAIL_ID = PLL.DELIVERY_DETAIL_ID
  AND wdd.customer_id = HCA.CUST_ACCOUNT_ID
  AND OE.LINE_ID = WDD.SOURCE_LINE_ID
  AND HZPS.LOCATION_ID        = HZL.LOCATION_ID
  AND HCA.PARTY_ID            = HZP.PARTY_ID
  AND HZPS.STATUS             = 'A'
  AND HCAS.PARTY_SITE_ID      = HZPS.PARTY_SITE_ID
  AND HCA.CUST_ACCOUNT_ID     = HCAS.CUST_ACCOUNT_ID 
  AND FT2_VL.TERRITORY_CODE(+) = HZL.COUNTRY
  AND wdd.INVENTORY_ITEM_ID     = MTL.INVENTORY_ITEM_ID
  AND wdd.organization_id       = MTL.ORGANIZATION_ID
  AND wdd.organization_id       = address.ORGANIZATION_ID
  AND wdd.SHIP_TO_LOCATION_ID   = HZL.LOCATION_ID
  AND UPPER(NVL(MTL.ATTRIBUTE3, 'XX')) != 'NO'
  AND ( :P_NRO_PACKING_DESDE IS NULL OR PLH.NRO_PACKING_LIST BETWEEN :P_NRO_PACKING_DESDE AND :P_NRO_PACKING_HASTA)
  AND ( :P_FECHA_DESDE IS NULL OR  TRUNC(plh.fecha_emision) BETWEEN :P_FECHA_DESDE AND :P_FECHA_HASTA)  
order by OE.LINE_NUMBER


select HRL.ADDRESS_LINE_1||' '||HRL.ADDRESS_LINE_2||' '||HRL.ADDRESS_LINE_3  CUST_ADDRESS 
, HRL.TOWN_OR_CITY  CUST_CITY
, PRV.PROVINCE_NAME,
HRO.organization_id 
from HR_ORGANIZATION_UNITS_V  hro,
HR_LOCATIONS_ALL HRL,
JL_AR_AP_PROVINCES PRV
where hro.location_id = hrl.location_id
AND HRO.REGION_2 = PRV.PROVINCE_CODE 


SELECT *
FROM HZ_LOCATIONS 
WHERE LOCATION_ID = 386637


SELECT *
FROM WSH_DELIVERY_DETAILS 
WHERE DELIVERY_DETAIL_ID = 24616978




SELECT value
FROM nls_database_parameters
WHERE parameter = 'NLS_CHARACTERSET';


select *
from xx_debug_messages
where creation_date like sysdate 
order by debug_sequence asc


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
FROM    ra_interface_lines ril
WHERE   ril.interface_line_attribute6 = :p_line_id
--ADR
--AND     ril.header_attribute1 IS NULL
AND     ril.header_attribute8 IS NULL
AND     interface_status != 'P';



select *
FROM    ra_interface_lines_all
where interface_line_attribute1 = '16'

where creation_date like sysdate
