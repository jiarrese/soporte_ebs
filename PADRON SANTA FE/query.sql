BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 1839);
    --fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;




select *--count(1)
from XX_JL_AR_IBSF_CONT
WHERE PUBLICATION_DATE >= TRUNC(SYSDATE)-20
and regime = 'P'
--and cuit = '30525346389'

select *--COUNT(1)
from XX_JL_AR_IBSF_CONT
WHERE 1=1--PUBLICATION_DATE >= TRUNC(SYSDATE)-10
and regime = 'R'
and cuit = '30525346389'
--and rate = 0
--AND CONTRIBUTOR_TYPE = 'C'
--and cuit = 20023106389   
--GROUP BY CUIT HAVING COUNT(1) > 1

JL_ZZ_AR_TX_EXC_CUS_U1

SELECT REGIME, COUNT(*)
FROM BOLINF.XX_JL_AR_IBSF_CONT
GROUP BY REGIME;

SELECT *
FROM FND_CONCURRENT_REQUESTS
WHERE REQUEST_ID  =216513070



select *
from bolinf.XX_JL_AR_IBba_CONT

SELECT *
FROM FND_RESPONSIBILITY
WHERE RESPONSIBILITY_ID = 50642


truncate table   bolinf.XX_JL_AR_IBSF_CONT


XX_JL_AR_PADRON_IBSF_PKG

XX_JL_AP_PADRON_IBSF_PKG

delete
from JL_ZZ_AR_TX_EXC_CUS_ALL
where creation_date like sysdate
and last_updated_by = 6545

where address_id = 77943


XX_JL_AR_PADRON_IBSF_PKG.PROCESS




SELECT       
             jaic.publication_date                                         -- publication_date
           , jaic.start_date                                               -- start_date
           , jaic.end_date                                                 -- end_date
           , NVL(jaic.cuit, hp.jgzz_fiscal_code||hca.global_attribute12)   -- cuit
           , jaic.contributor_type                                         -- contributor_type
           , jaic.add_flag                                                 -- add_flag
           , jaic.update_rate_flag                                         -- update_rate_flag
           , NVL(jaic.rate, :p_rate_default)                                -- rate_perc
           , :p_rate_default                                                -- rate_awt
           , jaic.group_number                                             -- group_perc
           , NULL                                                          -- group_awt
           , 'AR'                                                          -- source
           , hp.party_id                                                   -- party_id
           , hca.cust_account_id                                           -- cust_account_id
           , hcas.cust_acct_site_id                                        -- cust_acct_site_id
           , hl.location_id                                                -- location_id
           , hcsu.site_use_id                                              -- site_use_id
           , hcas.global_attribute8                                        -- contributor_class
           , NVL(hcas.global_attribute9, 'N')                              -- use_cust_site_prof
           , hcas.org_id                                                   -- org_id
           , 'SUCCESS'                                                     -- status
           , fnd_global.conc_request_id                                    -- request_id
           , fnd_global.prog_appl_id                                       -- program_application_id
           , fnd_global.conc_program_id                                    -- program_id
           , SYSDATE                                                       -- program_update_date
           , SYSDATE                                                       -- last_update_date
           , fnd_global.user_id                                            -- last_updated_by
           , SYSDATE                                                       -- creation_date
           , fnd_global.user_id                                            -- created_by
           , fnd_global.login_id                                           -- last_update_login
        FROM hz_cust_accounts_all          hca
           , hz_parties                    hp
           , xx_jl_ar_ibsf_cont            jaic
           , hz_cust_acct_sites_all        hcas
           , hz_cust_site_uses_all         hcsu
           , hz_party_sites                hps
           , hz_locations                  hl
       WHERE hca.global_attribute_category  = 'JL.AR.ARXCUDCI.CUSTOMERS'
         AND hca.global_attribute9          = 'DOMESTIC_ORIGIN'
         AND hca.global_attribute10         = '80'
         AND hca.party_id                   = hp.party_id
         AND hp.jgzz_fiscal_code            = SUBSTR(jaic.cuit,1,10)
         AND hca.global_attribute12         = SUBSTR(jaic.cuit,11)
         AND jaic.regime                    = 'P'
         AND hcsu.status                    = 'A'
--         AND hcsu.site_use_code             =  'SHIP_TO'
         AND hp.jgzz_fiscal_code       IS NOT NULL
         AND hca.global_attribute12    IS NOT NULL
         AND jaic.cuit                      = NVL(:p_cuit, jaic.cuit)
         AND (NVL(jaic.start_date, :p_start_date ) BETWEEN :p_start_date AND :p_end_date
                OR NVL(jaic.end_date, :p_end_date)     BETWEEN :p_start_date AND :p_end_date)
         AND hca.cust_account_id            = hcas.cust_account_id
         AND hcas.global_attribute_category = 'JL.AR.ARXCUDCI.Additional'
         AND hcas.global_attribute8        IS NOT NULL
         AND hcas.party_site_id             = hps.party_site_id
         AND hps.location_id                = hl.location_id
         AND hcas.cust_acct_site_id         = hcsu.cust_acct_site_id
         --AND DECODE(p_all_orgs, 'Y', hcas.org_id, v_org_id) = hcas.org_id
         AND  hcas.org_id = 84;
         
UPDATE ( 
SELECT NAME, ATTRIBUTE2
FROM AP_TAX_CODES
WHERE NAME LIKE 'RSF%' AND ATTRIBUTE2 != 'C'
) SET ATTRIBUTE2 = 'D'

WHERE TAX_TYPE = 'AWT'


SELECT *
FROM XX_JL_AR_IBSF_CONT_TEMP

/* Formatted on 24/2/2026 17:21:42 (QP5 v5.318) */
  SELECT ROWID,
         ORG_ID,
         CREATED_BY,
         CREATION_DATE,
         LAST_UPDATED_BY,
         LAST_UPDATE_DATE,
         LAST_UPDATE_LOGIN,
         TAX_NAME,
         TAX_RATE_ID,
         VENDOR_ID,
         VENDOR_SITE_ID,
         RATE_TYPE,
         START_DATE,
         END_DATE,
         START_AMOUNT,
         END_AMOUNT,
         TAX_RATE,
         COMMENTS,
         GLOBAL_ATTRIBUTE_CATEGORY,
         GLOBAL_ATTRIBUTE1,
         GLOBAL_ATTRIBUTE2,
         GLOBAL_ATTRIBUTE3,
         GLOBAL_ATTRIBUTE4,
         GLOBAL_ATTRIBUTE5,
         GLOBAL_ATTRIBUTE6,
         GLOBAL_ATTRIBUTE7,
         GLOBAL_ATTRIBUTE8,
         GLOBAL_ATTRIBUTE9,
         GLOBAL_ATTRIBUTE10,
         GLOBAL_ATTRIBUTE11,
         GLOBAL_ATTRIBUTE12,
         GLOBAL_ATTRIBUTE13,
         GLOBAL_ATTRIBUTE14,
         GLOBAL_ATTRIBUTE15,
         GLOBAL_ATTRIBUTE16,
         GLOBAL_ATTRIBUTE17,
         GLOBAL_ATTRIBUTE18,
         GLOBAL_ATTRIBUTE19,
         GLOBAL_ATTRIBUTE20
    FROM AP_AWT_TAX_RATES
   WHERE     (rate_type NOT IN ('CERTIFICATE', 'EXCEPTION'))
         AND (TAX_NAME = 'RSF 0')
ORDER BY RATE_TYPE, START_DATE, START_AMOUNT



SELECT province FROM hz_locations 

select *
from xx_jl_ar_ibsf_cont_debug

select *
from xx_jl_ap_ibsf_cont_debug
 
where request_id = 216515406
and cuit = 20060203165


select *
from ap_tax_codes_all
where tax_id = 16369


SELECT min(DECODE(NVL(a.tax_rate,-99), NVL(aatrn.tax_rate,-98), a.tax_id, atcn.tax_id))--, a.tax_rate, aatrn.tax_rate, a.tax_id, atcn.tax_id
                           FROM ap_awt_tax_rates_all       aatrn
                              , ap_tax_codes_all           atcn
                              , xx_jl_ap_ibsf_cont_debug    jaic2
                              , (SELECT jaic3.ROWID            row_id
                                      , atcc.tax_id
                                      , aatrc.tax_rate
                                   FROM ap_awt_tax_rates_all     aatrc
                                      , ap_tax_codes_all         atcc
                                      , xx_jl_ap_ibsf_cont_debug  jaic3
                                  WHERE jaic3.tax_id_current               = atcc.tax_id
                                    AND jaic3.org_id                       = atcc.org_id
                                    AND NVL(atcc.global_attribute_category, 'JL.AR.APXTADTC.TAX_NAMES') = 'JL.AR.APXTADTC.TAX_NAMES'
                                    AND NVL(atcc.global_attribute4, :p_awt_type_code)   = :p_awt_type_code
                                    AND NVL(atcc.tax_type, 'AWT')                      = 'AWT'
                                    AND NVL(atcc.enabled_flag, 'Y')                    = 'Y'  
                                    AND atcc.attribute2                                = nvl(jaic3.contributor_type, 'D')                                   
                                    AND SYSDATE                                       <= NVL(atcc.inactive_date, SYSDATE + 1)
                                    AND atcc.name                                      = aatrc.tax_name(+)
                                    AND atcc.org_id                                    = aatrc.org_id(+)
                                    AND SYSDATE BETWEEN NVL(aatrc.start_date, SYSDATE - 1)
                                                    AND NVL(aatrc.end_date, SYSDATE + 1)
                                    and jaic3.request_id = 216515359
                                    and jaic3.cuit = 34579842611
                                   ) a
                          WHERE 1=1--jaic1.rowid                    = jaic2.rowid
                            AND jaic2.rowid                    = a.row_id(+)
                            AND atcn.global_attribute_category = 'JL.AR.APXTADTC.TAX_NAMES'
                            AND atcn.global_attribute4         = :p_awt_type_code
                            AND atcn.tax_type                  = 'AWT'
                            AND atcn.enabled_flag              = 'Y'          
                            AND atcn.attribute2                = nvl(jaic2.contributor_type, 'D')                  
                            AND SYSDATE                       <= NVL(atcn.inactive_date, SYSDATE + 1)
                            AND jaic2.org_id                   = atcn.org_id
                            AND atcn.name                      = aatrn.tax_name
                            AND jaic2.rate_awt                 = aatrn.tax_rate
                            AND SYSDATE BETWEEN NVL(aatrn.start_date, SYSDATE - 1)
                                            AND NVL(aatrn.end_date, SYSDATE + 1)
                            AND atcn.org_id                    = aatrn.org_id
                            and jaic2.request_id = 216515359
                            and jaic2.cuit = 34579842611
--group by a.tax_id, atcn.tax_id, a.tax_rate, aatrn.tax_rate, a.tax_id, atcn.tax_id                            
                            
                            
SELECT jaic3.ROWID            row_id
                                      , atcc.tax_id
                                      , aatrc.tax_rate
                                      , jaic3.contributor_type
                                      , atcc.attribute2                  
                                   FROM ap_awt_tax_rates_all     aatrc
                                      , ap_tax_codes_all         atcc
                                      , xx_jl_ap_ibsf_cont_debug  jaic3
                                  WHERE jaic3.tax_id_current               = atcc.tax_id
                                    AND jaic3.org_id                       = atcc.org_id
                                    AND NVL(atcc.global_attribute_category, 'JL.AR.APXTADTC.TAX_NAMES') = 'JL.AR.APXTADTC.TAX_NAMES'
                                    AND NVL(atcc.global_attribute4, :p_awt_type_code)   = :p_awt_type_code
                                    AND NVL(atcc.tax_type, 'AWT')                      = 'AWT'
                                    AND NVL(atcc.enabled_flag, 'Y')                    = 'Y'
--                                    AND atcc.attribute2                                = nvl(jaic3.contributor_type, 'D')
                                    AND SYSDATE                                       <= NVL(atcc.inactive_date, SYSDATE + 1)
                                    AND atcc.name                                      = aatrc.tax_name(+)
                                    AND atcc.org_id                                    = aatrc.org_id(+)
                                    AND SYSDATE BETWEEN NVL(aatrc.start_date, SYSDATE - 1)
                                                    AND NVL(aatrc.end_date, SYSDATE + 1)
                                    and jaic3.request_id = 216515359
                                    and jaic3.cuit = 34579842611
                                    
                                    
                                    
UPDATE xx_jl_ap_ibsf_cont_debug jaic1
       SET tax_id_new = (SELECT MIN(DECODE(NVL(a.tax_rate,-99), NVL(aatrn.tax_rate,-98), a.tax_id, atcn.tax_id))
                           FROM ap_awt_tax_rates_all       aatrn
                              , ap_tax_codes_all           atcn
                              , xx_jl_ap_ibsf_cont_debug    jaic2
                              , (SELECT jaic3.ROWID            row_id
                                      , atcc.tax_id
                                      , aatrc.tax_rate
                                   FROM ap_awt_tax_rates_all     aatrc
                                      , ap_tax_codes_all         atcc
                                      , xx_jl_ap_ibsf_cont_debug  jaic3
                                  WHERE jaic3.tax_id_current               = atcc.tax_id
                                    AND jaic3.org_id                       = atcc.org_id
                                    AND NVL(atcc.global_attribute_category, 'JL.AR.APXTADTC.TAX_NAMES') = 'JL.AR.APXTADTC.TAX_NAMES'
                                    AND NVL(atcc.global_attribute4, :p_awt_type_code)   = :p_awt_type_code
                                    AND NVL(atcc.tax_type, 'AWT')                      = 'AWT'
                                    AND NVL(atcc.enabled_flag, 'Y')                    = 'Y'
                                    AND atcc.attribute2                                = nvl(jaic3.contributor_type, 'D')
                                    AND SYSDATE                                       <= NVL(atcc.inactive_date, SYSDATE + 1)
                                    AND atcc.name                                      = aatrc.tax_name(+)
                                    AND atcc.org_id                                    = aatrc.org_id(+)
                                    AND SYSDATE BETWEEN NVL(aatrc.start_date, SYSDATE - 1)
                                                    AND NVL(aatrc.end_date, SYSDATE + 1)
                                   ) a
                          WHERE jaic1.rowid                    = jaic2.rowid
                            AND jaic2.rowid                    = a.row_id(+)
                            AND atcn.global_attribute_category = 'JL.AR.APXTADTC.TAX_NAMES'
                            AND atcn.global_attribute4         = :p_awt_type_code
                            AND atcn.tax_type                  = 'AWT'
                            AND atcn.enabled_flag              = 'Y'                            
                            AND SYSDATE                       <= NVL(atcn.inactive_date, SYSDATE + 1)
                            AND jaic2.org_id                   = atcn.org_id
                            AND atcn.name                      = aatrn.tax_name
                            AND jaic2.rate_awt                 = aatrn.tax_rate
                            AND SYSDATE BETWEEN NVL(aatrn.start_date, SYSDATE - 1)
                                            AND NVL(aatrn.end_date, SYSDATE + 1)
                            AND atcn.org_id                    = aatrn.org_id
                          )
     WHERE 1=1--jaic1.status     = 'SUCCESS'
--       AND jaic1.request_id = fnd_global.conc_request_id
       and jaic1.request_id = 216515359
       and jaic1.cuit = 34579842611;
       
select *
from ap_tax_codes_all
where tax_id = 16415       

select *
from xx_jl_ap_ibsf_cont



SELECT MIN(DECODE(NVL(a.tax_rate,-99), NVL(aatrn.tax_rate,-98), a.tax_id, atcn.tax_id))
FROM ap_awt_tax_rates_all       aatrn
  , ap_tax_codes_all           atcn
  , (select *
        from xx_jl_ar_ibsf_cont
        where regime = 'R')    jaic2
  , (SELECT jaic3.ROWID            row_id
          , atcc.tax_id
          , aatrc.tax_rate
       FROM ap_awt_tax_rates_all     aatrc
          , ap_tax_codes_all         atcc
          , (
                select *
                from xx_jl_ar_ibsf_cont
                where regime = 'R')  jaic3
      WHERE jaic3.tax_id_current               = atcc.tax_id
--        AND jaic3.org_id                       = atcc.org_id
        AND NVL(atcc.global_attribute_category, 'JL.AR.APXTADTC.TAX_NAMES') = 'JL.AR.APXTADTC.TAX_NAMES'
        AND NVL(atcc.global_attribute4, :p_awt_type_code)   = :p_awt_type_code
        AND NVL(atcc.tax_type, 'AWT')                      = 'AWT'
        AND NVL(atcc.enabled_flag, 'Y')                    = 'Y'                                                                        
        AND atcc.attribute2                                = nvl(jaic3.contributor_type, 'D')
        AND SYSDATE                                       <= NVL(atcc.inactive_date, SYSDATE + 1)
        AND atcc.name                                      = aatrc.tax_name(+)
        AND atcc.org_id                                    = aatrc.org_id(+)
        AND SYSDATE BETWEEN NVL(aatrc.start_date, SYSDATE - 1)
                        AND NVL(aatrc.end_date, SYSDATE + 1)
       ) a
WHERE 1=1
AND jaic2.rowid                    = a.row_id(+)
AND atcn.global_attribute_category = 'JL.AR.APXTADTC.TAX_NAMES'
AND atcn.global_attribute4         = :p_awt_type_code
AND atcn.tax_type                  = 'AWT'
AND atcn.enabled_flag              = 'Y'     
AND atcn.attribute2                = nvl(jaic2.contributor_type, 'D')                       
AND SYSDATE                       <= NVL(atcn.inactive_date, SYSDATE + 1)
AND jaic2.org_id                   = atcn.org_id
AND atcn.name                      = aatrn.tax_name
AND jaic2.rate_awt                 = aatrn.tax_rate
AND SYSDATE BETWEEN NVL(aatrn.start_date, SYSDATE - 1)
                AND NVL(aatrn.end_date, SYSDATE + 1)
AND atcn.org_id                    = aatrn.org_id                        


select *
from xx_jl_ar_ibsf_cont
where regime = 'R'
and contributor_type = 'D'
AND RATE = 0.3



select *
from xx_jl_ap_ibsf_debug


select *
from  ap_awt_tax_rates_all       aatrn
  , ap_tax_codes_all           atcn
where atcn.name                      = aatrn.tax_name
AND SYSDATE BETWEEN NVL(aatrn.start_date, SYSDATE - 1)
                AND NVL(aatrn.end_date, SYSDATE + 1)
AND atcn.org_id                    = aatrn.org_id 
and atcn.org_id = 83
AND atcn.global_attribute4         = :p_awt_type_code
AND atcn.tax_type                  = 'AWT'
AND atcn.enabled_flag              = 'Y'     
and tax_name like '%G11%'


select * -- global_attribute10
from ap_awt_tax_rates_all
where org_id = 83
and global_attribute10 is null

and tax_name = 'RSF G4'

30525346389
30525346389


SELECT (SELECT province FROM hz_locations WHERE location_id = xtemp.location_id) pcia
        ,(SELECT hz.party_name FROM  hz_cust_accounts_all  hca,hz_parties hz WHERE hca.cust_account_id = xtemp.cust_account_id AND hz.party_id = hca.party_id) customer_name
        ,xtemp.cust_acct_site_id address_id
--        ,p_tax_category_id       tax_category_id
        ,xtemp.start_date
        ,xtemp.end_date
        --,xtemp.rate_perc
        --,xtemp.tax_id_new
        ,xtemp.cust_account_id
  FROM   (
SELECT
             jaic.publication_date                                         -- publication_date
           , jaic.start_date                                               -- start_date
           , jaic.end_date                                                 -- end_date
           , NVL(jaic.cuit, hp.jgzz_fiscal_code||hca.global_attribute12)   -- cuit
           , jaic.contributor_type                                         -- contributor_type
           , jaic.add_flag                                                 -- add_flag
           , jaic.update_rate_flag                                         -- update_rate_flag
           , NVL(jaic.rate, :p_rate_default)                                -- rate_perc
           , :p_rate_default                                                -- rate_awt
           , jaic.group_number                                             -- group_perc
           , NULL                                                          -- group_awt
           , 'AR'                                                          -- source
           , hp.party_id                                                   -- party_id
           , hca.cust_account_id                                           -- cust_account_id
           , hcas.cust_acct_site_id                                        -- cust_acct_site_id
           , hl.location_id                                                -- location_id
           , hcsu.site_use_id                                              -- site_use_id
           , hcas.global_attribute8                                        -- contributor_class
           , NVL(hcas.global_attribute9, 'N')                              -- use_cust_site_prof
           , hcas.org_id                                                   -- org_id
           , 'SUCCESS'                                                     -- status
           , fnd_global.conc_request_id                                    -- request_id
           , fnd_global.prog_appl_id                                       -- program_application_id
           , fnd_global.conc_program_id                                    -- program_id
           , SYSDATE                                                       -- program_update_date
           , SYSDATE                                                       -- last_update_date
           , fnd_global.user_id                                            -- last_updated_by
           , SYSDATE                                                       -- creation_date
           , fnd_global.user_id                                            -- created_by
           , fnd_global.login_id                                           -- last_update_login
        FROM hz_cust_accounts_all          hca
           , hz_parties                    hp
           , xx_jl_ar_ibsf_cont            jaic
           , hz_cust_acct_sites_all        hcas
           , hz_cust_site_uses_all         hcsu
           , hz_party_sites                hps
           , hz_locations                  hl
       WHERE 1=1
       and hca.global_attribute_category  = 'JL.AR.ARXCUDCI.CUSTOMERS'
         AND hca.global_attribute9          = 'DOMESTIC_ORIGIN'
         AND hca.global_attribute10         = '80'
         AND hca.party_id                   = hp.party_id
         AND hp.jgzz_fiscal_code            = SUBSTR(jaic.cuit,1,10)
         AND hca.global_attribute12         = SUBSTR(jaic.cuit,11)
         AND jaic.regime                    = 'P'
         AND hcsu.status                    = 'A'
         AND hcsu.site_use_code             =  'SHIP_TO'
         AND hp.jgzz_fiscal_code       IS NOT NULL
         AND hca.global_attribute12    IS NOT NULL
         AND jaic.cuit                      = NVL(:p_cuit, jaic.cuit)
         AND (NVL(jaic.start_date, :p_start_date ) BETWEEN :p_start_date AND :p_end_date
                OR NVL(jaic.end_date, :p_end_date)     BETWEEN :p_start_date AND :p_end_date)
         AND hca.cust_account_id            = hcas.cust_account_id
         AND hcas.global_attribute_category = 'JL.AR.ARXCUDCI.Additional'
         AND hcas.global_attribute8        IS NOT NULL
         AND hcas.party_site_id             = hps.party_site_id
         AND hps.location_id                = hl.location_id
         AND hcas.cust_acct_site_id         = hcsu.cust_acct_site_id
         --AND DECODE(p_all_orgs, 'Y', hcas.org_id, v_org_id) = hcas.org_id
         AND  hcas.org_id = 1839) xtemp
         
select FND_PROFILE.VALUE('ORG_ID') from dual         