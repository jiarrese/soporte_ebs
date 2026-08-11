BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 1717);   
END;

select *
from hr_operating_units

SELECT
    hp.party_name                               AS cliente,
    hca.account_number                          AS numero_cliente,
    hp.jgzz_fiscal_code || hca.global_attribute12 AS cuit,
    -- Datos de la sucursal
    hps.address1                                AS direccion,
    hps.city                                    AS ciudad,
    hps.state                                   AS provincia,
    hou.name                                    AS unidad_operativa,
    -- Datos de la excepción
    exc.tax_category                            AS categoria_impuesto,
    exc.tax_code                                AS codigo_impuesto,
    exc.description                             AS descripcion_impuesto,
    exc.tax_rate                                AS tasa,
    exc.base_rate                               AS tasa_base,
    exc.start_date_active                       AS vigencia_desde,
    exc.end_date_active                         AS vigencia_hasta
FROM
    jl_zz_ar_tx_exc_cus_v       exc
    -- ADDRESS_ID -> HZ_CUST_ACCT_SITES_ALL
    JOIN hz_cust_acct_sites_all  hcas ON hcas.cust_acct_site_id = exc.address_id
    JOIN hz_cust_accounts        hca  ON hca.cust_account_id    = hcas.cust_account_id
    JOIN hz_parties              hp   ON hp.party_id            = hca.party_id
    -- Dirección física de la sucursal
    JOIN hz_party_sites          hpsi ON hpsi.party_site_id     = hcas.party_site_id
    JOIN hz_locations            hps  ON hps.location_id        = hpsi.location_id
    JOIN hr_operating_units      hou  ON hou.organization_id    = exc.org_id
WHERE 1=1
  and    (
         -- Excepciones Misiones
         UPPER(exc.tax_category) LIKE '%TOPMI%'
         OR UPPER(exc.tax_code)  LIKE '%MISIONES%'
         OR UPPER(exc.tax_code)  LIKE '%MI%'
         OR exc.tax_category     = 'TOPMI'
     )
--     OR
--     (
--         UPPER(exc.tax_code)        LIKE '%PERC%'
--         OR UPPER(exc.description)  LIKE '%PERC%'
--         OR UPPER(exc.tax_category) LIKE '%VATPERC%'
--     )
ORDER BY
    hp.party_name,
    exc.tax_category,
    exc.tax_code;