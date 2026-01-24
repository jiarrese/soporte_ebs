BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 2401);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;



XX_XTR_VALID_PRES_AUT_TRG



SELECT NVL(hou_dfv.xx_pais_real, xlul.country)
--INTO v_country
FROM hr_all_organization_units          hou
    ,hr_all_organization_units_dfv      hou_dfv
    ,xle_le_ou_ledger_v                 xlul
    ,xtr_parties_v                      xpi
    ,xtr_dealer_codes                   xdc
    ,xtr_company_authorities            xca
WHERE xlul.operating_unit_id = hou.organization_id
AND   xpi.legal_entity_id    = xlul.legal_entity_id
AND   xpi.party_type         = 'C'
AND   xdc.dealer_code        = xca.dealer_code
AND   xca.party_code         = xpi.party_code
AND   hou.rowid              = hou_dfv.row_id 
AND   xdc.user_id            = :v_user_id
--AND   xpi.party_code         = :NEW.COMPANY_CODE


SELECT *
FROM FND_USER
WHERE USER_NAME = 'AELIZONDO'


SELECT X.*, X.ROWID
FROM xtr_dealer_codes X

AELIZONDO

DFURLOTTI
WHERE DEALER_CODE LIKE 'LS%'


SELECT DISTINCT PARTY_CODE
FROM xx_xtr_period_statuses

WHERE 