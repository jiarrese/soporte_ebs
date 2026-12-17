-- =====================================================================
-- ROLLBACK del fix paso 2 (DIMACOL, org 824): restaura STATUS desde
-- bolinf.bkp_hz_site_uses_20261214. NO HACE COMMIT.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE

ALTER SESSION SET NLS_DATE_FORMAT = 'DD/MM/YYYY HH24:MI:SS';

SPOOL "D:\soporte_ebs\BUYANOR\AR\Factura que no sale\salidas\fix_usos_dimacol_rollback2.txt"

PROMPT >>> 1. Restauracion de STATUS
UPDATE hz_cust_site_uses_all su
   SET (su.status, su.last_update_date, su.last_updated_by, su.last_update_login) =
       (SELECT b.status, b.last_update_date, b.last_updated_by, b.last_update_login
          FROM bolinf.bkp_hz_site_uses_20261214 b WHERE b.site_use_id = su.site_use_id)
      ,su.object_version_number = NVL(su.object_version_number,1) + 1
 WHERE su.site_use_id IN (SELECT b.site_use_id FROM bolinf.bkp_hz_site_uses_20261214 b
                           WHERE b.status <> su.status);

PROMPT >>> 2. Actual vs backup
SELECT su.site_use_id, su.site_use_code, b.status status_backup, su.status status_actual
  FROM hz_cust_site_uses_all su, bolinf.bkp_hz_site_uses_20261214 b
 WHERE b.site_use_id = su.site_use_id
 ORDER BY su.cust_acct_site_id, su.site_use_code, su.site_use_id;

PROMPT >>> Si status_actual = status_backup en todos ejecutar COMMIT
PROMPT ===== FIN =====
SPOOL OFF
