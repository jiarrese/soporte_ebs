/* =====================================================================
   SIRCIP - BUYANOR (org 824) - PASO B0: Diagnostico previo (solo SELECT)
   Define: si los objetos SIRCIP ya existen en esta base, que categoria de
   percepcion IIBB usar como modelo, grupos de impuesto, clases de contribuyente,
   cuentas, grupo de solicitudes y estado de la org 824.
   Correr con F5 en TOAD conectado a BUYANOR TEST.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\buyanor\salidas\sircip_b0_diagnostico.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\buyanor\salidas\sircip_b0_diagnostico.txt

PROMPT >>> 1. Instancia / base / unidades operativas
SELECT applications_system_name instancia_ebs FROM fnd_product_groups;
SELECT instance_name, host_name FROM v$instance;
SELECT organization_id org_id, name FROM hr_operating_units WHERE organization_id IN (83, 824) ORDER BY 1;

PROMPT >>> 2. Objetos SIRCIP existentes en esta base (si aparecen, NO repetir pasos 1-4 y 8)
SELECT owner, object_name, object_type, status, last_ddl_time FROM dba_objects
 WHERE object_name LIKE 'XX_SIRCIP%' ORDER BY owner, object_name, object_type;
SELECT concurrent_program_name, enabled_flag FROM fnd_concurrent_programs WHERE concurrent_program_name LIKE 'XXARSIRCIP%';
SELECT lookup_type, lookup_code, language FROM fnd_lookup_values
 WHERE (lookup_type = 'JLZZ_AR_TX_CATEGRY' AND lookup_code = 'TOPSI')
    OR lookup_code IN ('TO SI ORG STATUS', 'TO SI CONT STATUS', 'TO SI TRANS STATUS') ORDER BY 1, 3;
SELECT a.application_short_name, a.basepath FROM fnd_application a WHERE a.application_short_name = 'XBOL';

PROMPT >>> 3. Categorias Latin Tax Engine org 824
SELECT tax_category_id, tax_category, threshold_check_level, threshold_check_grp_by, min_taxable_basis,
       org_tax_attribute, cus_tax_attribute, txn_tax_attribute, tax_authority_code, end_date_active
  FROM jl_zz_ar_tx_categ_all WHERE org_id = 824 ORDER BY tax_category;

PROMPT >>> 4. Impuestos usados en facturas org 824 ultimos 90 dias (para elegir categoria modelo IIBB)
SELECT c.tax_category, v.tax_code, COUNT(*) lineas, SUM(DECODE(SIGN(l.extended_amount), 0, 0, 1)) con_importe
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all l, ar_vat_tax_all_b v, jl_zz_ar_tx_categ_all c
 WHERE t.org_id = 824 AND t.trx_date >= TRUNC(SYSDATE) - 90
   AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'TAX'
   AND v.vat_tax_id = l.vat_tax_id
   AND c.tax_category_id (+) = TO_NUMBER(v.global_attribute1) AND c.org_id (+) = v.org_id
 GROUP BY c.tax_category, v.tax_code ORDER BY 1, 3 DESC;

PROMPT >>> 5. Reglas de las categorias TOP* org 824
SELECT c.tax_category, r.tax_rule_level, r.rule, r.contributor_type, r.cust_trx_type_id, r.priority
  FROM jl_zz_ar_tx_rules_all r, jl_zz_ar_tx_categ_all c
 WHERE r.org_id = 824 AND c.tax_category_id = r.tax_category_id AND c.org_id = r.org_id
   AND c.tax_category LIKE 'TOP%'
 ORDER BY 1, r.priority;

PROMPT >>> 6. Grupos de impuesto org 824 y categorias TOP* que contienen
SELECT gv.tax_code grupo, COUNT(*) categorias,
       LISTAGG(CASE WHEN c.tax_category LIKE 'TOP%' THEN c.tax_category END, ',') WITHIN GROUP (ORDER BY c.tax_category) tops
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b gv
 WHERE g.org_id = 824 AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
   AND gv.vat_tax_id (+) = g.group_tax_id
 GROUP BY gv.tax_code ORDER BY 1;

PROMPT >>> 7. Clases de contribuyente con condiciones TOP* (org 824) y clases usadas en sitios
SELECT c.tax_category, s.tax_attr_class_code, s.tax_attribute_value, s.enabled_flag
  FROM jl_zz_ar_tx_att_cls_all s, jl_zz_ar_tx_categ_all c
 WHERE s.org_id = 824 AND c.tax_category_id = s.tax_category_id AND c.org_id = s.org_id
   AND c.tax_category LIKE 'TOP%' AND s.tax_attr_class_type = 'CONTRIBUTOR_CLASS' AND s.enabled_flag = 'Y'
 ORDER BY 1, 2;
SELECT hcas.global_attribute8 clase, NVL(hcas.global_attribute9, 'N') usa_perfil_sitio, COUNT(*) sitios
  FROM hz_cust_acct_sites_all hcas
 WHERE hcas.org_id = 824 AND hcas.status = 'A'
 GROUP BY hcas.global_attribute8, NVL(hcas.global_attribute9, 'N') ORDER BY 3 DESC;

PROMPT >>> 8. Clases de organizacion / transaccion con condiciones TOP* (org 824)
SELECT c.tax_category, s.tax_attr_class_type, s.tax_attr_class_code, s.tax_attribute_value
  FROM jl_zz_ar_tx_att_cls_all s, jl_zz_ar_tx_categ_all c
 WHERE s.org_id = 824 AND c.tax_category_id = s.tax_category_id AND c.org_id = s.org_id
   AND c.tax_category LIKE 'TOP%' AND s.tax_attr_class_type IN ('ORGANIZATION_CLASS', 'TRANSACTION_CLASS')
   AND s.enabled_flag = 'Y'
 ORDER BY 1, 2, 3;

PROMPT >>> 9. Perfiles de sucursal y excepciones por categoria (org 824)
SELECT c.tax_category, COUNT(DISTINCT cc.address_id) sitios_con_perfil
  FROM jl_zz_ar_tx_cus_cls_all cc, jl_zz_ar_tx_categ_all c
 WHERE cc.org_id = 824 AND c.tax_category_id = cc.tax_category_id AND c.org_id = cc.org_id
 GROUP BY c.tax_category ORDER BY 1;
SELECT c.tax_category, COUNT(*) excepciones, MAX(e.end_date_active) ult_vigencia
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c
 WHERE e.org_id = 824 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id
 GROUP BY c.tax_category ORDER BY 1;

PROMPT >>> 10. Cuentas de los codigos IIBB de percepcion org 824
SELECT v.tax_code, v.tax_rate, gcc.concatenated_segments cuenta
  FROM ar_vat_tax_all_b v, gl_code_combinations_kfv gcc
 WHERE v.org_id = 824 AND v.tax_code LIKE 'IIBB%' AND NVL(v.end_date, SYSDATE) >= SYSDATE
   AND gcc.code_combination_id (+) = v.tax_account_id
 ORDER BY 1;

PROMPT >>> 11. Concurrentes de padron IIBB y sus grupos de solicitudes (para registrar los SIRCIP)
SELECT p.concurrent_program_name, t.user_concurrent_program_name, rg.request_group_name, ga.application_short_name grupo_app
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl t, fnd_request_group_units u, fnd_request_groups rg, fnd_application ga
 WHERE t.concurrent_program_id = p.concurrent_program_id AND t.application_id = p.application_id AND t.language = 'US'
   AND (p.concurrent_program_name LIKE 'XXJL%' OR p.concurrent_program_name LIKE 'XXAR%IIBB%' OR UPPER(t.user_concurrent_program_name) LIKE '%PADRON%')
   AND u.request_unit_type = 'P' AND u.unit_application_id = p.application_id AND u.request_unit_id = p.concurrent_program_id
   AND rg.request_group_id = u.request_group_id AND rg.application_id = u.application_id
   AND ga.application_id = rg.application_id
 ORDER BY 3, 1;

PROMPT >>> 12. Provincias de sitios de entrega org 824 (texto en HZ_LOCATIONS)
SELECT hl.province, COUNT(*) sitios
  FROM hz_cust_acct_sites_all s, hz_cust_site_uses_all su, hz_party_sites ps, hz_locations hl
 WHERE s.org_id = 824 AND s.status = 'A'
   AND su.cust_acct_site_id = s.cust_acct_site_id AND su.site_use_code = 'SHIP_TO' AND su.status = 'A'
   AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
 GROUP BY hl.province ORDER BY 2 DESC;

PROMPT ===== FIN =====
SPOOL OFF
