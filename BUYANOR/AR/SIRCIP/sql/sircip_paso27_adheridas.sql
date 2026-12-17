/* =====================================================================
   SIRCIP - BUYANOR (org 824) - PASO 27: Jurisdicciones adheridas reales (Nora 27/10/2026)
   Adheridas: 906 Chaco, 911 La Pampa, 913 Mendoza, 916 Rio Negro, 918 San Juan,
              922 Santiago del Estero, 923 Tierra del Fuego.
   1) Lookup JLZZ_STATE_PROVINCE: ATTRIBUTE2 (Fecha Inicio SIRCIP) solo en esas 7; el resto en NULL.
      *** Fecha: en TEST 2026/10/01 (para el padron de prueba 202610). En PROD usar la fecha real
          (inicio de percepciones SIRCIP: 2026/12/01) -> cambiar el literal en el bloque 2. ***
   2) Revierte el paso 26 en las categorias que ya NO pasan a SIRCIP (grupos y excepciones, desde los backups).
   3) Borra las excepciones TOPSI de sitios en provincias no adheridas (generadas en las pruebas).
   Backups: BOLINF.BKP_SIRCIP_PROV_20261027 (lookup), BOLINF.BKP_SIRCIP_EXCSI_20261027 (excepciones TOPSI)
   Salida: D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso27_adheridas.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso27_adheridas.txt

PROMPT >>> 1. Backup lookup
CREATE TABLE bolinf.bkp_sircip_prov_20261027 AS
SELECT * FROM fnd_lookup_values WHERE lookup_type = 'JLZZ_STATE_PROVINCE';
SELECT COUNT(*) filas_backup FROM bolinf.bkp_sircip_prov_20261027;

PROMPT >>> 2. Fecha inicio SIRCIP solo en las 7 jurisdicciones adheridas (resto NULL)
UPDATE fnd_lookup_values v
   SET v.attribute_category = 'JLZZ_STATE_PROVINCE',
       v.attribute2 = CASE WHEN v.tag IN ('906','911','913','916','918','922','923')
                           THEN '2026/10/01 00:00:00' END,
       v.last_update_date = SYSDATE, v.last_updated_by = 6545
 WHERE v.lookup_type = 'JLZZ_STATE_PROVINCE'
   AND (v.tag IN ('906','911','913','916','918','922','923') OR v.attribute2 IS NOT NULL);
COMMIT;
SELECT tag jurisdiccion, MAX(meaning) provincia, MAX(attribute2) fecha_inicio
  FROM fnd_lookup_values WHERE lookup_type = 'JLZZ_STATE_PROVINCE' AND tag LIKE '9__' AND language = 'US'
 GROUP BY tag ORDER BY tag;

PROMPT >>> 3. Revertir paso 26 (grupos) en categorias que no pasan a SIRCIP
UPDATE jl_zz_ar_tx_groups_all g
   SET g.end_date_active = (SELECT b.end_date_active FROM bolinf.bkp_sircip_topend_20261023 b
                             WHERE b.tax_group_record_id = g.tax_group_record_id),
       g.last_update_date = SYSDATE, g.last_updated_by = 6545
 WHERE g.tax_group_record_id IN (SELECT b.tax_group_record_id FROM bolinf.bkp_sircip_topend_20261023 b, jl_zz_ar_tx_categ_all c
                                  WHERE c.tax_category_id = b.tax_category_id AND c.org_id = b.org_id
                                    AND c.tax_category NOT IN ('TOPCC','TOPLP','TOPMN','TOPRN','TOPSJ','TOPSE','TOPTF'));

PROMPT >>> 4. Revertir paso 26 (excepciones) en categorias que no pasan a SIRCIP
UPDATE jl_zz_ar_tx_exc_cus_all e
   SET e.end_date_active = (SELECT b.end_date_active FROM bolinf.bkp_sircip_excend_20261023 b WHERE b.exc_cus_id = e.exc_cus_id),
       e.last_update_date = SYSDATE, e.last_updated_by = 6545
 WHERE e.exc_cus_id IN (SELECT b.exc_cus_id FROM bolinf.bkp_sircip_excend_20261023 b, jl_zz_ar_tx_categ_all c
                         WHERE c.tax_category_id = b.tax_category_id AND c.org_id = b.org_id
                           AND c.tax_category NOT IN ('TOPCC','TOPLP','TOPMN','TOPRN','TOPSJ','TOPSE','TOPTF'));
INSERT INTO jl_zz_ar_tx_exc_cus_all
SELECT b.* FROM bolinf.bkp_sircip_excend_20261023 b, jl_zz_ar_tx_categ_all c
 WHERE c.tax_category_id = b.tax_category_id AND c.org_id = b.org_id
   AND c.tax_category NOT IN ('TOPCC','TOPLP','TOPMN','TOPRN','TOPSJ','TOPSE','TOPTF')
   AND NOT EXISTS (SELECT 1 FROM jl_zz_ar_tx_exc_cus_all x WHERE x.exc_cus_id = b.exc_cus_id);
COMMIT;

PROMPT >>> 5. Backup y borrado de excepciones TOPSI en provincias no adheridas
CREATE TABLE bolinf.bkp_sircip_excsi_20261027 AS
SELECT e.* FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c, hz_cust_acct_sites_all s, hz_party_sites ps, hz_locations hl
 WHERE e.org_id = 824 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id AND c.tax_category = 'TOPSI'
   AND s.cust_acct_site_id = e.address_id AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
   AND NVL(apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province), 'x')
       NOT IN ('906','911','913','916','918','922','923');
SELECT COUNT(*) excepciones_topsi_a_borrar FROM bolinf.bkp_sircip_excsi_20261027;
DELETE FROM jl_zz_ar_tx_exc_cus_all WHERE exc_cus_id IN (SELECT exc_cus_id FROM bolinf.bkp_sircip_excsi_20261027);
COMMIT;

PROMPT >>> 6. POST: grupos de categorias provinciales cerradas (deben quedar solo las de las 7 adheridas)
SELECT gv.tax_code grupo, c.tax_category, g.tax_group_record_id, g.end_date_active
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b gv
 WHERE g.org_id = 824 AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
   AND g.tax_group_record_id IN (SELECT tax_group_record_id FROM bolinf.bkp_sircip_topend_20261023)
   AND gv.vat_tax_id (+) = g.group_tax_id
 ORDER BY 2, 1;

PROMPT >>> 7. POST: excepciones TOPSI que quedan por jurisdiccion del sitio
SELECT apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province) jurisdiccion, e.tax_code, COUNT(*) sitios
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c, hz_cust_acct_sites_all s, hz_party_sites ps, hz_locations hl
 WHERE e.org_id = 824 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id AND c.tax_category = 'TOPSI'
   AND s.cust_acct_site_id = e.address_id AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
 GROUP BY apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province), e.tax_code ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
