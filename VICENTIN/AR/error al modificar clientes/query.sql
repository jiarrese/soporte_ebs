select *
from hz_cust_site_uses_all
where cust_acct_site_id in (
182993,
186382
)


SELECT ORIG_SYSTEM_REFERENCE, count(1)
FROM hz_cust_acct_sites_ALL
WHERE ORIG_SYSTEM_REFERENCE = '21006204'
group by ORIG_SYSTEM_REFERENCE having count(1) > 1


select *
from fnd_user
where user_id = 4472


select x.*, x.rowid--TAX_CATEGORY_ID, ADDRESS_ID, END_DATE_ACTIVE, ORG_ID
from JL_ZZ_AR_TX_EXC_CUS_all x
where org_id = 83
and start_date_active >= trunc(sysdate) - 1
and tax_code like 'IIBB SF%'

and address_id  =7993

where exc_cus_id = 15492473

select *
from AR_DEBUG
where creation_date like sysdate


XX_JL_AR_PADRON_IBSF_PKG.CUSTOMER

select *
from hz_cust_acct_sites_all
where cust_acct_site_id = 8433


select *
from ar_customers
where customer_id  =3231

SELECT x.*, x.rowid--orig_system, orig_system_reference, owner_table_name, owner_table_id, status, count(*) 
FROM hz_orig_sys_references x
WHERE ORIG_SYSTEM_REFERENCE LIKE '21006204%'  


select *
from hz_cust_site_uses_all
where cust_acct_site_id in (
182993,
186382,
183002
)


SELECT *
FROM  HZ_IMP_PARTIES_T

HZ_CUST_ACCT_SITES_ALL


SELECT orig_system,
       orig_system_reference,
       owner_table_name,
       owner_table_id,
       status,
       created_by,
       creation_date,
       x.rowid      
FROM   hz_orig_sys_references x
WHERE  owner_table_name = 'HZ_CUST_ACCT_SITES_ALL'   -- o la entidad que corresponda
AND    ORIG_SYSTEM_REFERENCE like '21006204%'
ORDER BY orig_system, status;


SELECT cas.cust_acct_site_id,
       cas.status,
       cas.creation_date,
       hp.party_name,
       hps.party_site_name,
       hps.status  site_status,
       ca.account_number,
       ca.status   acct_status
FROM   hz_cust_acct_sites_all  cas
JOIN   hz_party_sites          hps ON hps.party_site_id  = cas.party_site_id
JOIN   hz_parties              hp  ON hp.party_id        = hps.party_id
JOIN   hz_cust_accounts        ca  ON ca.cust_account_id = cas.cust_account_id
WHERE  cas.cust_acct_site_id IN (182993, 186382, 183002);


SELECT cas.cust_acct_site_id,
       cas.creation_date,
       casu.site_use_id,
       casu.site_use_code,   -- BILL_TO, SHIP_TO, etc.
       casu.status           use_status,
       casu.primary_flag,
       casu.location,
       cas.org_id
FROM   hz_cust_acct_sites_all cas
LEFT JOIN hz_cust_site_uses_all casu ON casu.cust_acct_site_id = cas.cust_acct_site_id
WHERE  cas.cust_acct_site_id IN (182993, 186382, 183002)
ORDER BY cas.cust_acct_site_id, casu.site_use_code;


-- 183002: site secundario org 83
UPDATE hz_orig_sys_references
SET    orig_system_reference = '21006204-01',
       last_update_date      = SYSDATE,
       last_updated_by       = fnd_global.user_id
WHERE  orig_system           = 'UNKNOWN'
AND    orig_system_reference = '21006204'
AND    owner_table_name      = 'HZ_CUST_ACCT_SITES_ALL'
AND    owner_table_id        = 183002;

-- 186382: site org 162
UPDATE hz_orig_sys_references
SET    orig_system_reference = '21006204-162',
       last_update_date      = SYSDATE,
       last_updated_by       = fnd_global.user_id
WHERE  orig_system           = 'UNKNOWN'
AND    orig_system_reference = '21006204'
AND    owner_table_name      = 'HZ_CUST_ACCT_SITES_ALL'
AND    owner_table_id        = 186382;

COMMIT;


-- Ver todos los duplicados UNKNOWN para los party_sites y parties relacionados
SELECT osr.orig_system,
       osr.orig_system_reference,
       osr.owner_table_name,
       osr.owner_table_id,
       osr.status,
       osr.creation_date
FROM   hz_orig_sys_references osr
WHERE  osr.orig_system = 'UNKNOWN'
AND    osr.status      = 'A'
AND    osr.owner_table_name IN ('HZ_PARTY_SITES','HZ_PARTIES','HZ_CUST_ACCOUNTS','HZ_CUST_ACCT_SITES_ALL','HZ_CUST_SITE_USES_ALL')
AND    osr.orig_system_reference IN (
    SELECT orig_system_reference
    FROM   hz_orig_sys_references
    WHERE  orig_system      = 'UNKNOWN'
    AND    status           = 'A'
    AND    owner_table_name = 'HZ_CUST_ACCT_SITES_ALL'
    AND    owner_table_id   IN (182993, 186382, 183002)
)
ORDER BY osr.owner_table_name, osr.orig_system_reference;


SELECT orig_system,
       orig_system_reference,
       owner_table_name,
       owner_table_id,
       status,
       creation_date
FROM   hz_orig_sys_references
WHERE  owner_table_name = 'HZ_CUST_SITE_USES_ALL'
AND    owner_table_id   IN (318843, 318844, 318871, 327445, 327446)
AND    status           = 'A'
ORDER BY orig_system_reference;


-- 327445: BILL_TO org 162
UPDATE hz_orig_sys_references
SET    orig_system_reference = '327445',
       last_update_date      = SYSDATE,
       last_updated_by       = fnd_global.user_id
WHERE  orig_system           = 'UNKNOWN'
AND    orig_system_reference = '318843'
AND    owner_table_name      = 'HZ_CUST_SITE_USES_ALL'
AND    owner_table_id        = 327445;

-- 327446: SHIP_TO org 162
UPDATE hz_orig_sys_references
SET    orig_system_reference = '327446',
       last_update_date      = SYSDATE,
       last_updated_by       = fnd_global.user_id
WHERE  orig_system           = 'UNKNOWN'
AND    orig_system_reference = '318844'
AND    owner_table_name      = 'HZ_CUST_SITE_USES_ALL'
AND    owner_table_id        = 327446;

COMMIT;


/* FIX MASIVO */

SELECT osr.orig_system,
       osr.orig_system_reference,
       osr.owner_table_name,
       -- site org 83
       MAX(CASE WHEN NVL(casu83.org_id, cas83.org_id) = 83  THEN osr.owner_table_id END) owner_id_83,
       -- site org 162
       MAX(CASE WHEN NVL(casu162.org_id, cas162.org_id) = 162 THEN osr.owner_table_id END) owner_id_162
FROM   hz_orig_sys_references osr
-- join para HZ_CUST_ACCT_SITES_ALL
LEFT JOIN hz_cust_acct_sites_all cas83
       ON cas83.cust_acct_site_id = osr.owner_table_id
      AND osr.owner_table_name    = 'HZ_CUST_ACCT_SITES_ALL'
      AND cas83.org_id            = 83
LEFT JOIN hz_cust_acct_sites_all cas162
       ON cas162.cust_acct_site_id = osr.owner_table_id
      AND osr.owner_table_name     = 'HZ_CUST_ACCT_SITES_ALL'
      AND cas162.org_id            = 162
-- join para HZ_CUST_SITE_USES_ALL
LEFT JOIN hz_cust_site_uses_all casu83
       ON casu83.site_use_id    = osr.owner_table_id
      AND osr.owner_table_name  = 'HZ_CUST_SITE_USES_ALL'
      AND casu83.org_id         = 83
LEFT JOIN hz_cust_site_uses_all casu162
       ON casu162.site_use_id   = osr.owner_table_id
      AND osr.owner_table_name  = 'HZ_CUST_SITE_USES_ALL'
      AND casu162.org_id        = 162
WHERE  osr.orig_system = 'UNKNOWN'
AND    osr.status      = 'A'
AND    osr.owner_table_name IN ('HZ_CUST_ACCT_SITES_ALL','HZ_CUST_SITE_USES_ALL')
GROUP BY osr.orig_system,
         osr.orig_system_reference,
         osr.owner_table_name
HAVING COUNT(*) > 1
   AND MAX(CASE WHEN NVL(casu83.org_id, cas83.org_id)  = 83  THEN 1 END) = 1
   AND MAX(CASE WHEN NVL(casu162.org_id, cas162.org_id) = 162 THEN 1 END) = 1
ORDER BY osr.owner_table_name, osr.orig_system_reference;


SELECT * FROM hz_orig_sys_references_bkp

select *
from hz_cust_site_uses_all
where cust_acct_site_id in (
187256,
187020,
187143
)


select *
fROM hz_cust_acct_sites_ALL
where cust_acct_site_id in (
187256,
187020,
187143
)


select *
from ar_customers
where customer_id in (
3828499,
3855419,
3825884
)