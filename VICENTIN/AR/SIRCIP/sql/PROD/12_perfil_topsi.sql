/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 12_perfil_topsi.sql ***
   SIRCIP - Vicentin (org 83) - PASO 13: Perfil de sucursal TOPSI faltante
   Error APP-JL-62545 al facturar: los sitios con perfil propio de sucursal
   (JL_ZZ_AR_TX_CUS_CLS_ALL) deben tener una fila por cada categoria del grupo.
   Agrega TOPSI / TO SI CONT STATUS / DEFAULT (misma clase del sitio) en todos
   los sitios que tienen perfil y no tienen TOPSI.
   Backup (filas insertadas): BOLINF.BKP_SIRCIP_CUSCLS_20261022
   Rollback:
     DELETE FROM jl_zz_ar_tx_cus_cls_all WHERE cus_class_id IN
       (SELECT cus_class_id FROM bolinf.bkp_sircip_cuscls_20261022); COMMIT;
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso13_perfil_topsi.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso13_perfil_topsi.txt

PROMPT >>> 1. PRE: sitios con perfil propio, con y sin TOPSI
SELECT COUNT(DISTINCT cc.address_id) sitios_con_perfil,
       COUNT(DISTINCT CASE WHEN c.tax_category = 'TOPSF' THEN cc.address_id END) con_topsf,
       COUNT(DISTINCT CASE WHEN c.tax_category = 'TOPSI' THEN cc.address_id END) con_topsi
  FROM jl_zz_ar_tx_cus_cls_all cc, jl_zz_ar_tx_categ_all c
 WHERE cc.org_id = 83 AND c.tax_category_id = cc.tax_category_id AND c.org_id = cc.org_id;

PROMPT >>> 2. PRE: sitio del error (ubicacion 19002239) - categorias en su perfil
SELECT su.location, su.site_use_code, s.cust_acct_site_id, s.global_attribute8 clase, s.global_attribute9 usa_perfil_sitio,
       c.tax_category, cc.tax_attribute_name, cc.tax_attribute_value
  FROM hz_cust_site_uses_all su, hz_cust_acct_sites_all s, jl_zz_ar_tx_cus_cls_all cc, jl_zz_ar_tx_categ_all c
 WHERE su.org_id = 83 AND su.location = '19002239'
   AND s.cust_acct_site_id = su.cust_acct_site_id
   AND cc.address_id (+) = s.cust_acct_site_id AND cc.org_id (+) = 83
   AND c.tax_category_id (+) = cc.tax_category_id AND c.org_id (+) = cc.org_id
 ORDER BY c.tax_category;

PROMPT >>> 3. Filas a insertar (backup)
CREATE TABLE bolinf.bkp_sircip_cuscls_20261022 AS
SELECT jl_zz_ar_tx_cus_cls_s.NEXTVAL cus_class_id, x.address_id, x.tax_attr_class_code
  FROM (SELECT cc.address_id, MAX(cc.tax_attr_class_code) tax_attr_class_code
          FROM jl_zz_ar_tx_cus_cls_all cc
         WHERE cc.org_id = 83
           AND NOT EXISTS (SELECT 1 FROM jl_zz_ar_tx_cus_cls_all c2, jl_zz_ar_tx_categ_all k
                            WHERE c2.address_id = cc.address_id AND c2.org_id = 83
                              AND k.tax_category_id = c2.tax_category_id AND k.org_id = c2.org_id
                              AND k.tax_category = 'TOPSI')
         GROUP BY cc.address_id) x;
SELECT COUNT(*) filas_a_insertar FROM bolinf.bkp_sircip_cuscls_20261022;

PROMPT >>> 4. INSERT perfil TOPSI DEFAULT
INSERT INTO jl_zz_ar_tx_cus_cls_all
       (cus_class_id, address_id, tax_attr_class_code, tax_category_id, tax_attribute_name, tax_attribute_value,
        enabled_flag, org_id, last_updated_by, last_update_date, last_update_login, creation_date, created_by)
SELECT b.cus_class_id, b.address_id, b.tax_attr_class_code, k.tax_category_id, k.cus_tax_attribute, 'DEFAULT',
       'Y', 83, 6545, SYSDATE, -1, SYSDATE, 6545
  FROM bolinf.bkp_sircip_cuscls_20261022 b, jl_zz_ar_tx_categ_all k
 WHERE k.org_id = 83 AND k.tax_category = 'TOPSI';
COMMIT;

PROMPT >>> 5. POST: todos los sitios con perfil deben tener TOPSI (con_topsi = sitios_con_perfil)
SELECT COUNT(DISTINCT cc.address_id) sitios_con_perfil,
       COUNT(DISTINCT CASE WHEN c.tax_category = 'TOPSI' THEN cc.address_id END) con_topsi
  FROM jl_zz_ar_tx_cus_cls_all cc, jl_zz_ar_tx_categ_all c
 WHERE cc.org_id = 83 AND c.tax_category_id = cc.tax_category_id AND c.org_id = cc.org_id;

PROMPT ===== FIN =====
SPOOL OFF
