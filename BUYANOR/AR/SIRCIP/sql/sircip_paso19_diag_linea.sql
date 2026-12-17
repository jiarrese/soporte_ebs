/* =====================================================================
   SIRCIP - BUYANOR (org 824) - PASO 19: Diagnostico error al guardar linea
   Cliente CENCOSUD 114944 / sitio envio 17002685-003 (Cordoba) / origen FC A-0033 MAN DTC
   Solo SELECT. Salida: D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso19_diag_linea.txt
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
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso19_diag_linea.txt

PROMPT >>> 1. Sitio de envio y de facturacion (clase de contribuyente / usa perfil propio)
SELECT su.location, su.site_use_code, s.cust_acct_site_id, s.global_attribute8 clase, s.global_attribute9 usa_perfil_sitio,
       hl.province, su.tax_code
  FROM hz_cust_accounts_all hca, hz_cust_acct_sites_all s, hz_cust_site_uses_all su, hz_party_sites ps, hz_locations hl
 WHERE hca.account_number = '114944'
   AND s.cust_account_id = hca.cust_account_id AND s.org_id = 824
   AND su.cust_acct_site_id = s.cust_acct_site_id AND su.location IN ('17002685-003', '17002685')
   AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id;

PROMPT >>> 2. Perfil de sucursal del sitio de envio (todas las categorias)
SELECT c.tax_category, cc.tax_attr_class_code, cc.tax_attribute_name, cc.tax_attribute_value, cc.enabled_flag
  FROM hz_cust_accounts_all hca, hz_cust_acct_sites_all s, hz_cust_site_uses_all su,
       jl_zz_ar_tx_cus_cls_all cc, jl_zz_ar_tx_categ_all c
 WHERE hca.account_number = '114944' AND s.cust_account_id = hca.cust_account_id AND s.org_id = 824
   AND su.cust_acct_site_id = s.cust_acct_site_id AND su.location = '17002685-003'
   AND cc.address_id = s.cust_acct_site_id AND cc.org_id = 824
   AND c.tax_category_id = cc.tax_category_id AND c.org_id = cc.org_id
 ORDER BY 1;

PROMPT >>> 3. Excepciones del sitio de envio
SELECT c.tax_category, e.tax_code, e.start_date_active, e.end_date_active, e.attribute2, e.attribute3, e.attribute4
  FROM hz_cust_accounts_all hca, hz_cust_acct_sites_all s, hz_cust_site_uses_all su,
       jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c
 WHERE hca.account_number = '114944' AND s.cust_account_id = hca.cust_account_id AND s.org_id = 824
   AND su.cust_acct_site_id = s.cust_acct_site_id AND su.location = '17002685-003'
   AND e.address_id = s.cust_acct_site_id AND e.org_id = 824
   AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id
 ORDER BY 1, 3;

PROMPT >>> 4. Categorias del grupo GRDEB y si la clase del sitio tiene condicion para cada una
SELECT c.tax_category,
       (SELECT MAX(a.tax_attribute_value) FROM jl_zz_ar_tx_att_cls_all a
         WHERE a.tax_attr_class_type = 'CONTRIBUTOR_CLASS' AND a.tax_category_id = g.tax_category_id AND a.org_id = 824
           AND a.enabled_flag = 'Y'
           AND a.tax_attr_class_code = (SELECT s.global_attribute8 FROM hz_cust_accounts_all hca, hz_cust_acct_sites_all s, hz_cust_site_uses_all su
                                         WHERE hca.account_number = '114944' AND s.cust_account_id = hca.cust_account_id AND s.org_id = 824
                                           AND su.cust_acct_site_id = s.cust_acct_site_id AND su.location = '17002685-003')) cond_clase_sitio
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b gv
 WHERE g.org_id = 824 AND gv.vat_tax_id = g.group_tax_id AND gv.tax_code = 'GRDEB'
   AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
 ORDER BY 1;

PROMPT >>> 5. Grupo GRDEB completo (columnas)
SELECT c.tax_category, g.*
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b gv
 WHERE g.org_id = 824 AND gv.vat_tax_id = g.group_tax_id AND gv.tax_code = 'GRDEB'
   AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI')
 ORDER BY 1;

PROMPT >>> 6. Articulo PA0605: clase de transaccion LTE / clasificacion fiscal
SELECT msi.segment1, msi.organization_id, msi.global_attribute_category, msi.global_attribute1, msi.global_attribute2,
       msi.global_attribute3, msi.tax_code
  FROM mtl_system_items_b msi
 WHERE msi.segment1 = 'PA0605' AND ROWNUM <= 5;

PROMPT >>> 7. Mensajes de error recientes (FND_LOG, ultimas 2 horas, JL / ZX / AR)
SELECT * FROM (
SELECT m.timestamp, m.module, SUBSTR(m.message_text, 1, 400) mensaje
  FROM fnd_log_messages m
 WHERE m.timestamp >= SYSDATE - 2/24
   AND m.log_level >= 5
   AND (m.module LIKE 'jl%' OR m.module LIKE 'zx%' OR m.module LIKE 'ar%' OR m.module LIKE 'JL%')
 ORDER BY m.timestamp DESC) WHERE ROWNUM <= 50;

PROMPT ===== FIN =====
SPOOL OFF
