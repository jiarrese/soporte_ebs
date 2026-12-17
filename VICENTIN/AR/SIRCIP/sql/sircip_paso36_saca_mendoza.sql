/* =====================================================================
   SIRCIP - VICENTIN (org 83) - PASO 36: Mendoza (913) NO aplica SIRCIP (Nora 25/11/2026)
   Adheridas: 906 Chaco, 911 La Pampa, 916 Rio Negro, 918 San Juan,
              922 Santiago del Estero, 923 Tierra del Fuego.
   1) Lookup JLZZ_STATE_PROVINCE: ATTRIBUTE2 (Fecha Inicio SIRCIP) en NULL para 913.
   2) Si el paso 26 cerro TOPMN (grupos / excepciones), lo revierte desde los backups del 23/10.
   3) Borra las excepciones TOPSI de sitios en Mendoza (generadas en las pruebas).
   Backups: BOLINF.BKP_SIRCIP_PROV_20261125 (lookup), BOLINF.BKP_SIRCIP_EXCMN_20261125 (excepciones TOPSI)
   Rollback lookup:
     UPDATE fnd_lookup_values v SET attribute2 = (SELECT b.attribute2 FROM bolinf.bkp_sircip_prov_20261125 b
      WHERE b.lookup_type = v.lookup_type AND b.lookup_code = v.lookup_code AND b.language = v.language)
      WHERE v.lookup_type = 'JLZZ_STATE_PROVINCE' AND v.tag = '913'; COMMIT;
   Rollback excepciones:
     INSERT INTO jl_zz_ar_tx_exc_cus_all SELECT * FROM bolinf.bkp_sircip_excmn_20261125; COMMIT;
   Correr con F5 en TOAD (como APPS).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso36_saca_mendoza.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso36_saca_mendoza.txt

PROMPT >>> 1. Backup lookup
CREATE TABLE bolinf.bkp_sircip_prov_20261125 AS
SELECT * FROM fnd_lookup_values WHERE lookup_type = 'JLZZ_STATE_PROVINCE';
SELECT COUNT(*) filas_backup FROM bolinf.bkp_sircip_prov_20261125;

PROMPT >>> 2. Mendoza (913) sin fecha de inicio SIRCIP
UPDATE fnd_lookup_values v
   SET v.attribute2 = NULL, v.last_update_date = SYSDATE, v.last_updated_by = 6545
 WHERE v.lookup_type = 'JLZZ_STATE_PROVINCE' AND v.tag = '913' AND v.attribute2 IS NOT NULL;
COMMIT;
SELECT tag jurisdiccion, MAX(meaning) provincia, MAX(attribute2) fecha_inicio
  FROM fnd_lookup_values WHERE lookup_type = 'JLZZ_STATE_PROVINCE' AND tag LIKE '9__'
 GROUP BY tag ORDER BY tag;

PROMPT >>> 3. Revertir paso 26 en TOPMN (grupos y excepciones), si se habia cerrado
UPDATE jl_zz_ar_tx_groups_all g
   SET g.end_date_active = (SELECT b.end_date_active FROM bolinf.bkp_sircip_topend_20261023 b
                             WHERE b.tax_group_record_id = g.tax_group_record_id),
       g.last_update_date = SYSDATE, g.last_updated_by = 6545
 WHERE g.tax_group_record_id IN (SELECT b.tax_group_record_id FROM bolinf.bkp_sircip_topend_20261023 b, jl_zz_ar_tx_categ_all c
                                  WHERE c.tax_category_id = b.tax_category_id AND c.org_id = b.org_id AND c.tax_category = 'TOPMN');
UPDATE jl_zz_ar_tx_exc_cus_all e
   SET e.end_date_active = (SELECT b.end_date_active FROM bolinf.bkp_sircip_excend_20261023 b WHERE b.exc_cus_id = e.exc_cus_id),
       e.last_update_date = SYSDATE, e.last_updated_by = 6545
 WHERE e.exc_cus_id IN (SELECT b.exc_cus_id FROM bolinf.bkp_sircip_excend_20261023 b, jl_zz_ar_tx_categ_all c
                         WHERE c.tax_category_id = b.tax_category_id AND c.org_id = b.org_id AND c.tax_category = 'TOPMN');
COMMIT;
SELECT c.tax_category, COUNT(*) filas_cerradas_por_paso26
  FROM bolinf.bkp_sircip_topend_20261023 b, jl_zz_ar_tx_categ_all c
 WHERE c.tax_category_id = b.tax_category_id AND c.org_id = b.org_id
 GROUP BY c.tax_category;

PROMPT >>> 4. Backup y borrado de excepciones TOPSI de sitios en Mendoza
CREATE TABLE bolinf.bkp_sircip_excmn_20261125 AS
SELECT e.* FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c, hz_cust_acct_sites_all s, hz_party_sites ps, hz_locations hl
 WHERE e.org_id = 83 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id AND c.tax_category = 'TOPSI'
   AND s.cust_acct_site_id = e.address_id AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
   AND apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province) = '913';
SELECT COUNT(*) excepciones_topsi_mendoza FROM bolinf.bkp_sircip_excmn_20261125;
DELETE FROM jl_zz_ar_tx_exc_cus_all WHERE exc_cus_id IN (SELECT exc_cus_id FROM bolinf.bkp_sircip_excmn_20261125);
COMMIT;

PROMPT >>> 5. POST: excepciones TOPSI por jurisdiccion del sitio (no debe aparecer 913)
SELECT apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province) jurisdiccion, e.tax_code, COUNT(*) sitios
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c, hz_cust_acct_sites_all s, hz_party_sites ps, hz_locations hl
 WHERE e.org_id = 83 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id AND c.tax_category = 'TOPSI'
   AND s.cust_acct_site_id = e.address_id AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
 GROUP BY apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province), e.tax_code ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
