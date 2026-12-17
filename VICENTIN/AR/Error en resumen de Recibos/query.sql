BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;

SELECT *
FROM fnd_lookup_values_vl
WHERE lookup_type = 'XX_CE_CODIGO_BANCOS_BCRA'

--update (
SELECT receipt_number, receipt_date, attribute8
FROM AR_CASH_RECEIPTS_ALL
WHERE ORG_ID = 83
--and receipt_date >= to_date('01012026', 'ddmmyyyy')
AND ATTRIBUTE8 IS NOT NULL
AND ATTRIBUTE8  NOT IN (
SELECT lookup_code
FROM fnd_lookup_values_vl
WHERE lookup_type = 'XX_CE_CODIGO_BANCOS_BCRA'
)
--) set attribute8 = null;
