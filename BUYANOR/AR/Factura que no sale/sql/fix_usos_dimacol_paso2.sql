-- =====================================================================
-- FIX paso 2: DIMACOL (cuenta 73163) - org 824 - UPDATE directo de STATUS
-- (la API HZ_CUST_ACCOUNT_SITE_V2PUB devolvio ORA-01403 en el paso 1).
-- Antes de correrlo: ejecutar ROLLBACK (descarta lo pendiente del paso 1).
-- Backup ya existente: bolinf.bkp_hz_site_uses_20261214 (17 filas).
-- Deja activos: site 111630 -> BILL_TO 325137, SHIP_TO 382204
--               site 149202 -> BILL_TO 325141, SHIP_TO 348195
-- NO HACE COMMIT. Rollback: fix_usos_dimacol_rollback2.sql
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

SPOOL "D:\soporte_ebs\BUYANOR\AR\Factura que no sale\salidas\fix_usos_dimacol_paso2.txt"

PROMPT >>> 1. PRE: filas a inactivar (deben ser 12, todas en A)
SELECT su.site_use_id, su.cust_acct_site_id, su.site_use_code, su.status, su.object_version_number
  FROM hz_cust_site_uses_all su
 WHERE su.site_use_id IN (192745,192746,325130,325139,339801,348193,
                          239647,325132,334004,336677,339803,342187)
   AND su.cust_acct_site_id IN (111630,149202)
 ORDER BY su.cust_acct_site_id, su.site_use_code, su.site_use_id;

PROMPT >>> 2. Backup existente (debe dar 17)
SELECT COUNT(*) filas_backup FROM bolinf.bkp_hz_site_uses_20261214;

PROMPT >>> 3. UPDATE
UPDATE hz_cust_site_uses_all su
   SET su.status                = 'I'
      ,su.object_version_number = NVL(su.object_version_number,1) + 1
      ,su.last_update_date      = SYSDATE
      ,su.last_updated_by       = 6545
      ,su.last_update_login     = -1
 WHERE su.site_use_id IN (192745,192746,325130,325139,339801,348193,
                          239647,325132,334004,336677,339803,342187)
   AND su.cust_acct_site_id IN (111630,149202)
   AND su.status = 'A'
   AND su.org_id = 824;

SELECT 'Filas actualizadas: ' || COUNT(*) resultado
  FROM hz_cust_site_uses_all su
 WHERE su.site_use_id IN (192745,192746,325130,325139,339801,348193,
                          239647,325132,334004,336677,339803,342187)
   AND su.status = 'I' AND su.last_update_date >= SYSDATE - 1/1440 * 5;

PROMPT >>> 4. POST: estado de los usos
SELECT su.site_use_id, su.cust_acct_site_id, su.site_use_code, su.status, su.primary_flag,
       su.last_update_date, su.object_version_number
  FROM hz_cust_site_uses_all su
 WHERE su.cust_acct_site_id IN (111630,149202)
 ORDER BY su.cust_acct_site_id, su.site_use_code, su.status, su.site_use_id;

PROMPT >>> 5. POST: activos por site y uso (debe dar 1 en cada fila)
SELECT su.cust_acct_site_id, su.site_use_code, COUNT(*) activos
  FROM hz_cust_site_uses_all su
 WHERE su.cust_acct_site_id IN (111630,149202) AND su.status = 'A'
   AND su.site_use_code IN ('BILL_TO','SHIP_TO')
 GROUP BY su.cust_acct_site_id, su.site_use_code
 ORDER BY 1,2;

PROMPT >>> Si el punto 3 da 12 y el 5 da 1 en cada fila ejecutar COMMIT - si no ejecutar ROLLBACK
PROMPT ===== FIN =====
SPOOL OFF
