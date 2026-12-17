/* =====================================================================
   SIRCIP - VICENTIN - PROD 31: Percepcion Formosa (TOPFO) - cliente SANTA RITA S.R.L.
   El cliente es de FORMOSA (sitio 193936, sede SIRCIP 909, clase C-RI-PIVA-FSA-L).
   En el pedido 10874 no aparece TOPFO, y en los ultimos 6 meses sus facturas no tuvieron
   percepcion de Formosa. Revisa el setup TOPFO: categoria, grupos (y fechas fin), reglas,
   clases del sitio, excepciones, y si Vicentin percibio TOPFO a algun cliente en 12 meses.
   Solo SELECT. Correr con F5 en TOAD (en PROD).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\31_diag_topfo_santa_rita.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\31_diag_topfo_santa_rita.txt

PROMPT >>> 1. Categoria TOPFO (org 83)
SELECT c.tax_category_id, c.tax_category, c.tax_regime, c.start_date_active, c.end_date_active,
       c.threshold_check_grp_by, c.min_amount, c.min_taxable_basis, c.min_percentage
  FROM jl_zz_ar_tx_categ_all c
 WHERE c.org_id = 83 AND c.tax_category IN ('TOPFO', 'TOPSF', 'TOPSI');

PROMPT >>> 2. Grupos de impuesto con TOPFO / TOPSF / TOPSI (fechas y codigo)
SELECT gv.tax_code grupo, c.tax_category, g.tax_code, g.start_date_active, g.end_date_active
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b gv
 WHERE g.org_id = 83
   AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
   AND c.tax_category IN ('TOPFO', 'TOPSF', 'TOPSI')
   AND gv.vat_tax_id (+) = g.group_tax_id
 ORDER BY 1, 2, 4;

PROMPT >>> 3. Reglas TOPFO por tipo de transaccion
SELECT c.tax_category, tt.name tipo_trx, r.tax_rule_level, r.rule, r.priority, r.contributor_type
  FROM jl_zz_ar_tx_rules_all r, jl_zz_ar_tx_categ_all c, ra_cust_trx_types_all tt
 WHERE r.org_id = 83
   AND c.tax_category_id = r.tax_category_id AND c.org_id = r.org_id
   AND c.tax_category = 'TOPFO'
   AND tt.cust_trx_type_id (+) = r.cust_trx_type_id AND tt.org_id (+) = r.org_id
 ORDER BY tt.name, r.priority;

PROMPT >>> 4. Clases / condiciones del sitio 193936 (todas las categorias)
SELECT c.tax_category, cc.tax_attr_class_code, cc.tax_attribute_name, cc.tax_attribute_value, cc.enabled_flag
  FROM jl_zz_ar_tx_cus_cls_all cc, jl_zz_ar_tx_categ_all c
 WHERE cc.address_id = 193936
   AND c.tax_category_id = cc.tax_category_id AND c.org_id = cc.org_id
 ORDER BY 1;

PROMPT >>> 5. Excepciones del sitio 193936 (todas las categorias)
SELECT c.tax_category, e.tax_code, e.start_date_active, e.end_date_active, e.attribute2, e.creation_date
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c
 WHERE e.address_id = 193936
   AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id
 ORDER BY 1, 3 DESC;

PROMPT >>> 6. Percepcion Formosa (TOPFO) facturada en org 83 - ultimos 12 meses por mes y codigo
SELECT TO_CHAR(t.trx_date, 'YYYY-MM') mes, v.tax_code, COUNT(DISTINCT t.customer_trx_id) cbtes, SUM(l.extended_amount) importe
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all l, ar_vat_tax_all_b v, jl_zz_ar_tx_categ_all c
 WHERE t.org_id = 83
   AND t.trx_date >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -12)
   AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'TAX'
   AND v.vat_tax_id = l.vat_tax_id
   AND c.tax_category_id = TO_NUMBER(v.global_attribute1) AND c.org_id = v.org_id
   AND c.tax_category = 'TOPFO'
 GROUP BY TO_CHAR(t.trx_date, 'YYYY-MM'), v.tax_code
 ORDER BY 1, 2;

PROMPT >>> 7. Clientes de Formosa con FC FRAC en los ultimos 6 meses: con y sin TOPFO
SELECT CASE WHEN EXISTS (SELECT 1 FROM ra_customer_trx_lines_all l, ar_vat_tax_all_b v, jl_zz_ar_tx_categ_all c
                          WHERE l.customer_trx_id = t.customer_trx_id AND l.line_type = 'TAX'
                            AND v.vat_tax_id = l.vat_tax_id AND c.tax_category_id = TO_NUMBER(v.global_attribute1)
                            AND c.org_id = v.org_id AND c.tax_category = 'TOPFO') THEN 'CON TOPFO' ELSE 'SIN TOPFO' END topfo,
       COUNT(*) facturas, COUNT(DISTINCT t.bill_to_customer_id) clientes
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt, hz_cust_site_uses_all su, hz_cust_acct_sites_all s,
       hz_party_sites ps, hz_locations hl
 WHERE t.org_id = 83
   AND t.trx_date >= ADD_MONTHS(TRUNC(SYSDATE), -6)
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id AND tt.type = 'INV'
   AND su.site_use_id = NVL(t.ship_to_site_use_id, t.bill_to_site_use_id)
   AND s.cust_acct_site_id = su.cust_acct_site_id AND ps.party_site_id = s.party_site_id
   AND hl.location_id = ps.location_id AND UPPER(hl.province) = 'FORMOSA'
 GROUP BY CASE WHEN EXISTS (SELECT 1 FROM ra_customer_trx_lines_all l, ar_vat_tax_all_b v, jl_zz_ar_tx_categ_all c
                          WHERE l.customer_trx_id = t.customer_trx_id AND l.line_type = 'TAX'
                            AND v.vat_tax_id = l.vat_tax_id AND c.tax_category_id = TO_NUMBER(v.global_attribute1)
                            AND c.org_id = v.org_id AND c.tax_category = 'TOPFO') THEN 'CON TOPFO' ELSE 'SIN TOPFO' END;

PROMPT >>> 8. Formosa en el lookup de provincias (fecha inicio SIRCIP: debe estar vacia, no adherida)
SELECT lookup_code, meaning, tag, attribute2 fecha_inicio_sircip, enabled_flag
  FROM fnd_lookup_values
 WHERE lookup_type = 'JLZZ_STATE_PROVINCE' AND language = 'ESA'
   AND UPPER(lookup_code) LIKE '%FORMOSA%';

PROMPT ===== FIN =====
SPOOL OFF
