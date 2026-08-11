-- ============================================================
-- BACKUP TABLE
-- ============================================================
/*CREATE TABLE hz_orig_sys_references_bkp AS
SELECT osr.*
FROM   hz_orig_sys_references osr
WHERE  1=0;

ALTER TABLE hz_orig_sys_references_bkp ADD fix_date DATE;
ALTER TABLE hz_orig_sys_references_bkp ADD fix_comment VARCHAR2(200);
*/
-- ============================================================
-- FIX HZ_ORIG_SYS_REFERENCES - duplicados org83 copiados a org162
-- ============================================================
BEGIN
  -- --------------------------------------------------------
  -- HZ_CUST_ACCT_SITES_ALL
  -- --------------------------------------------------------
  FOR r IN (
    SELECT osr.rowid AS rwd,
           osr.orig_system_ref_id,
           osr.owner_table_id
    FROM   hz_orig_sys_references osr
    JOIN   hz_cust_acct_sites_all cas ON cas.cust_acct_site_id = osr.owner_table_id
    WHERE  osr.orig_system      = 'UNKNOWN'
    AND    osr.status           = 'A'
    AND    osr.owner_table_name = 'HZ_CUST_ACCT_SITES_ALL'
    AND    cas.org_id           = 162
    AND    osr.orig_system_reference <> TO_CHAR(osr.owner_table_id)
    AND    EXISTS (
        SELECT 1
        FROM   hz_orig_sys_references osr2
        WHERE  osr2.orig_system           = osr.orig_system
        AND    osr2.orig_system_reference = osr.orig_system_reference
        AND    osr2.owner_table_name      = osr.owner_table_name
        AND    osr2.owner_table_id       <> osr.owner_table_id
        AND    osr2.status               = 'A'
    )
  ) LOOP
    INSERT INTO hz_orig_sys_references_bkp
    SELECT osr.*, SYSDATE, 'FIX ORG162 HZ_CUST_ACCT_SITES_ALL'
    FROM   hz_orig_sys_references osr
    WHERE  osr.rowid = r.rwd;

    UPDATE hz_orig_sys_references
    SET    orig_system_reference = TO_CHAR(r.owner_table_id),
           last_update_date      = SYSDATE,
           last_updated_by       = fnd_global.user_id
    WHERE  rowid = r.rwd;
  END LOOP;

  -- --------------------------------------------------------
  -- HZ_CUST_SITE_USES_ALL
  -- --------------------------------------------------------
  FOR r IN (
    SELECT osr.rowid AS rwd,
           osr.orig_system_ref_id,
           osr.owner_table_id
    FROM   hz_orig_sys_references osr
    JOIN   hz_cust_site_uses_all  casu ON casu.site_use_id = osr.owner_table_id
    WHERE  osr.orig_system      = 'UNKNOWN'
    AND    osr.status           = 'A'
    AND    osr.owner_table_name = 'HZ_CUST_SITE_USES_ALL'
    AND    casu.org_id          = 162
    AND    osr.orig_system_reference <> TO_CHAR(osr.owner_table_id)
    AND    EXISTS (
        SELECT 1
        FROM   hz_orig_sys_references osr2
        WHERE  osr2.orig_system           = osr.orig_system
        AND    osr2.orig_system_reference = osr.orig_system_reference
        AND    osr2.owner_table_name      = osr.owner_table_name
        AND    osr2.owner_table_id       <> osr.owner_table_id
        AND    osr2.status               = 'A'
    )
  ) LOOP
    INSERT INTO hz_orig_sys_references_bkp
    SELECT osr.*, SYSDATE, 'FIX ORG162 HZ_CUST_SITE_USES_ALL'
    FROM   hz_orig_sys_references osr
    WHERE  osr.rowid = r.rwd;

    UPDATE hz_orig_sys_references
    SET    orig_system_reference = TO_CHAR(r.owner_table_id),
           last_update_date      = SYSDATE,
           last_updated_by       = fnd_global.user_id
    WHERE  rowid = r.rwd;
  END LOOP;

  COMMIT;
END;
/


/* script rollback */
/*
BEGIN
  FOR r IN (SELECT * FROM hz_orig_sys_references_bkp) LOOP
    UPDATE hz_orig_sys_references
    SET    orig_system_reference = r.orig_system_reference,
           last_update_date      = r.last_update_date,
           last_updated_by       = r.last_updated_by
    WHERE  orig_system_ref_id = r.orig_system_ref_id;
  END LOOP;
  COMMIT;
END;
/
*/