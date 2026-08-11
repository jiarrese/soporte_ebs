BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 164);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


XX_ARSA_APINV_IFACE_PKG


SELECT POVS.*--EPPM.PAYMENT_METHOD_CODE
--              INTO L_PAYMENT_METHOD_CODE
              FROM PO_VENDORS               POV,
                   PO_VENDOR_SITES_ALL      POVS,
                   IBY_EXT_PARTY_PMT_MTHDS  EPPM,
                   IBY_EXTERNAL_PAYEES_ALL  IEP
             WHERE     POV.VENDOR_ID = POVS.VENDOR_ID
                   AND POVS.ORG_ID = 164--fnd_global.org_id
                   AND EPPM.PRIMARY_FLAG(+) = 'Y'
                   AND EPPM.EXT_PMT_PARTY_ID(+) = IEP.EXT_PAYEE_ID
                   AND IEP.PARTY_SITE_ID(+) = POVS.PARTY_SITE_ID
                   AND IEP.SUPPLIER_SITE_ID(+) = POVS.VENDOR_SITE_ID
                   AND IEP.ORG_ID(+) = POVS.ORG_ID
                   AND NVL(POVS.PAY_SITE_FLAG, 'N') = 'Y'
                   AND IEP.ORG_TYPE = 'OPERATING_UNIT'
                   AND (   POVS.STATUS = 'A'
                        OR NVL (POVS.INACTIVE_DATE, SYSDATE) >= SYSDATE)
                   AND POV.NUM_1099 || POV.GLOBAL_ATTRIBUTE12 =
                       :P_SUPPLIER_NAME;
                       
SELECT *--VENDOR_ID
--INTO L_VENDOR_ID
FROM AP_SUPPLIERS APS
WHERE (APS.NUM_1099 || APS.GLOBAL_ATTRIBUTE12) = :P_SUPPLIER_NAME;                       



SELECT 
    xep.legal_entity_id          AS "Legal Entity ID",
    xep.name                     AS "Legal Entity Name",
    gl.ledger_id                 AS "Ledger ID",
    gl.name                      AS "Ledger Name",
    hou.organization_id          AS "Operating Unit ID",
    hou.name                     AS "Operating Unit Name",
    glev.flex_segment_value      AS "Company Code / BSV",
    reg.registration_number      AS "Registration Number"
FROM 
    xle_entity_profiles xep
    INNER JOIN xle_registrations reg 
        ON xep.legal_entity_id = reg.source_id 
        --AND reg.source_table = 'XLE_ENTITY_PROFILES'
    INNER JOIN hr_operating_units hou 
        ON hou.default_legal_context_id = xep.legal_entity_id
    INNER JOIN gl_ledgers gl 
        ON hou.set_of_books_id = gl.ledger_id
    INNER JOIN gl_legal_entities_bsvs glev 
        ON glev.legal_entity_id = xep.legal_entity_id
WHERE 1=1
--    xep.transacting_entity_flag = 'Y' -- Ensures it is a valid transacting entity
    -- AND xep.legal_entity_id = :p_legal_entity_id -- Uncomment to filter by ID
ORDER BY 
    xep.name, 
    hou.name;
    
    
SELECT *
FROM xle_entity_profiles    


SELECT *
FROM xle_registrations


select default_legal_context_id
from hr_operating_units
where org_id = 