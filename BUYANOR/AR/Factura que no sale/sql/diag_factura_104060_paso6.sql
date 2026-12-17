-- =====================================================================
-- Diagnostico paso 6: direcciones 111630 / 149202 (DIMACOL) duplicadas
-- a nivel site / party site / location / asignaciones. Solo lectura. F5.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 500
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/
ALTER SESSION SET NLS_DATE_FORMAT = 'DD/MM/YYYY HH24:MI:SS';

SPOOL "D:\soporte_ebs\BUYANOR\AR\Factura que no sale\salidas\diag_factura_104060_paso6.txt"

PROMPT >>> 1. Filas de los sites en HZ_CUST_ACCT_SITES_ALL (todas las orgs) y su party site
SELECT cas.cust_acct_site_id, cas.org_id, cas.status, cas.party_site_id, cas.orig_system_reference,
       cas.bill_to_flag, cas.ship_to_flag, cas.last_update_date, fu.user_name modif_por
  FROM hz_cust_acct_sites_all cas, fnd_user fu
 WHERE (cas.cust_acct_site_id IN (111630,149202) OR cas.party_site_id IN (2179036,3898501))
   AND fu.user_id (+) = cas.last_updated_by
 ORDER BY cas.party_site_id, cas.org_id;

PROMPT >>> 2. Party sites y locations
SELECT ps.party_site_id, ps.party_id, ps.location_id, ps.status, ps.identifying_address_flag,
       ps.last_update_date, l.address1, l.city, l.state, l.postal_code, l.country,
       l.last_update_date loc_upd, fu.user_name loc_modif_por
  FROM hz_party_sites ps, hz_locations l, fnd_user fu
 WHERE ps.party_site_id IN (2179036,3898501)
   AND l.location_id = ps.location_id
   AND fu.user_id (+) = l.last_updated_by;

PROMPT >>> 3. HZ_LOC_ASSIGNMENTS de esas locations (duplicados por org?)
SELECT la.location_id, la.org_id, la.loc_id, la.creation_date, fc.user_name creado_por,
       la.last_update_date, fu.user_name modif_por
  FROM hz_loc_assignments la, fnd_user fc, fnd_user fu
 WHERE la.location_id IN (SELECT ps.location_id FROM hz_party_sites ps WHERE ps.party_site_id IN (2179036,3898501))
   AND fc.user_id (+) = la.created_by
   AND fu.user_id (+) = la.last_updated_by
 ORDER BY la.location_id, la.org_id;

PROMPT >>> 4. Otros party sites / cust sites que usan las mismas locations
SELECT ps.location_id, ps.party_site_id, ps.party_id, ps.status, cas.cust_acct_site_id, cas.org_id, cas.status est_site
  FROM hz_party_sites ps, hz_cust_acct_sites_all cas
 WHERE ps.location_id IN (SELECT ps2.location_id FROM hz_party_sites ps2 WHERE ps2.party_site_id IN (2179036,3898501))
   AND cas.party_site_id (+) = ps.party_site_id
 ORDER BY ps.location_id, ps.party_site_id;

PROMPT >>> 5. Cantidad de filas en vistas de direcciones que usa AR (si >1 por address_id = duplicado)
SELECT 'RA_ADDRESSES_ALL' vista, address_id, COUNT(*) cant FROM ra_addresses_all
 WHERE address_id IN (111630,149202) GROUP BY address_id
UNION ALL
SELECT 'RA_ADDRESSES', address_id, COUNT(*) FROM ra_addresses
 WHERE address_id IN (111630,149202) GROUP BY address_id;

PROMPT >>> 6. Usos BILL_TO/SHIP_TO activos por site (lo que valida AutoInvoice)
SELECT su.cust_acct_site_id, su.site_use_code, su.org_id, COUNT(*) activos,
       SUM(DECODE(su.primary_flag,'Y',1,0)) primarios
  FROM hz_cust_site_uses_all su
 WHERE su.cust_acct_site_id IN (111630,149202) AND su.status = 'A'
 GROUP BY su.cust_acct_site_id, su.site_use_code, su.org_id;

PROMPT >>> 7. Columnas con cambio reciente en los dos sites (global attributes / attributes)
SELECT cas.cust_acct_site_id, cas.attribute_category, cas.attribute1, cas.attribute2, cas.attribute3,
       cas.global_attribute_category, cas.global_attribute8, cas.global_attribute9, cas.global_attribute10,
       cas.territory_id, cas.customer_category_code, cas.language, cas.key_account_flag
  FROM hz_cust_acct_sites_all cas
 WHERE cas.cust_acct_site_id IN (111630,149202);

PROMPT >>> 8. Otro cliente de la org 824 con site de varios usos SHIP_TO activos y factura reciente OK (para comparar)
SELECT * FROM (
SELECT t.trx_number, t.creation_date, t.ship_to_site_use_id, su.cust_acct_site_id,
       (SELECT COUNT(*) FROM hz_cust_site_uses_all s2 WHERE s2.cust_acct_site_id = su.cust_acct_site_id
           AND s2.site_use_code = 'SHIP_TO' AND s2.status = 'A') ship_to_activos
  FROM ra_customer_trx_all t, hz_cust_site_uses_all su
 WHERE t.org_id = 824 AND t.batch_source_id = 129235 AND t.creation_date >= SYSDATE - 10
   AND su.site_use_id = t.ship_to_site_use_id)
 WHERE ship_to_activos > 1 AND ROWNUM <= 10;

PROMPT ===== FIN =====
SPOOL OFF
