BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 164);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;



select *
from ap_checks_all
where check_id in (
'9250483',
'9251682')


SELECT pv.vendor_name Supplier_Name,
          pvs.address_line1 Supplier_address_line_1,
          pvs.address_line2 Supplier_address_line_2,
          pvs.address_line3 Supplier_address_line_3,
          pvs.city
          ||' - '
          ||pvs.zip Supplier_address_line_4,
          /*
          pv.num_1099
          ||pv.global_attribute12 Supplier_CUIT_or_Tax_Id_Num_13
          */
     -- Para instalaciones en otros paises (URUGUAY, PARAGUAY, ETC)
     -- 30/07/2018
          DECODE(:CP_PAIS_REAL, 'X',
          DECODE (pv.organization_type_lookup_code, 'INDIVIDUAL', pv.individual_1099
          || pv.global_attribute12, 'FOREIGN INDIVIDUAL', pv.individual_1099
          || pv.global_attribute12, 'PARTNERSHIP', pv.individual_1099
          || pv.global_attribute12, 'FOREIGN PARTNERSHIP', pv.individual_1099
          || pv.global_attribute12, pv.num_1099
          || pv.global_attribute12 )
                                    , 'UY', NULL, NULL) Supplier_CUIT_or_Tax_Id_Num_13,               
              NVL(:CP_BENEFICIARY_NAME
                       , NVL(pv.vendor_name_alt , pv.vendor_name ) 
                  )
--        INTO :CP_VENDOR_NAME,
--          :CP_SUPPLIER_ADDRESS_LINE_1,
--          :CP_SUPPLIER_ADDRESS_LINE_2,
--          :CP_SUPPLIER_ADDRESS_LINE_3,
--          :CP_SUPPLIER_ADDRESS_LINE_4,
--          :CP_CUIT_OR_TAX,
--          :CP_BENEFICIARY_NAME
        FROM --po_vendor_sites pvs,
          AP_SUPPLIER_SITES pvs,
          --po_vendors pv
          AP_SUPPLIERS pv
        WHERE pvs.vendor_id        = pv.vendor_id
        AND pvs.global_attribute17 = 'Y'                     --26/10/2017
        AND pv.vendor_id           = :l_supplier_id;