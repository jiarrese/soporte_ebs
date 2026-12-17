/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 07a_valida_categoria.sql ***
   SIRCIP - Vicentin (org 83) - PASO 6a: Validacion categoria TOPSI vs TOPSF
   (lookups, categoria, valores de condicion, reglas, clases). Solo SELECT.
   Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso6a_valida_categoria.txt
   Cada bloque de comparacion muestra solo DIFERENCIAS (esperado 0 filas).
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso6a_valida_categoria.txt

PROMPT >>> 1. Lookups TOPSI / TO SI * (deben existir en ESA y US, habilitados)
SELECT lookup_type, lookup_code, language, meaning, enabled_flag, start_date_active, end_date_active
  FROM fnd_lookup_values
 WHERE (lookup_type = 'JLZZ_AR_TX_CATEGRY' AND lookup_code = 'TOPSI')
    OR (lookup_type = 'ORGANIZATION_ATTRIBUTE' AND lookup_code = 'TO SI ORG STATUS')
    OR (lookup_type = 'CONTRIBUTOR_ATTRIBUTE' AND lookup_code = 'TO SI CONT STATUS')
    OR (lookup_type = 'TRANSACTION_ATTRIBUTE' AND lookup_code = 'TO SI TRANS STATUS')
 ORDER BY lookup_type, language;

PROMPT >>> 2. Categoria TOPSF vs TOPSI
SELECT tax_category_id, tax_category, description, threshold_check_level, threshold_check_grp_by,
       min_amount, min_taxable_basis, min_percentage, tax_inclusive, org_tax_attribute, cus_tax_attribute,
       txn_tax_attribute, mandatory_in_class, tax_rule_set, tax_authority_code, tributary_substitution,
       used_to_reduce, tax_categ_to_reduce_id, tax_code, print_flag, start_date_active, end_date_active
  FROM jl_zz_ar_tx_categ_all
 WHERE org_id = 83 AND tax_category IN ('TOPSF', 'TOPSI')
 ORDER BY tax_category;

PROMPT >>> 3. Atributos de condicion por categoria (cat_att)
SELECT c.tax_category, a.*
  FROM jl_zz_ar_tx_cat_att_all a, jl_zz_ar_tx_categ_all c
 WHERE a.org_id = 83 AND c.tax_category_id = a.tax_category_id AND c.org_id = a.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI')
 ORDER BY c.tax_category, 3;

PROMPT >>> 4. DIFERENCIAS valores de condicion (att_val) TOPSF vs TOPSI (esperado 0 filas)
WITH v AS (
  SELECT c.tax_category cat, a.tax_attribute_type tipo, a.tax_attribute_value valor, a.default_to_class def
    FROM jl_zz_ar_tx_att_val_all a, jl_zz_ar_tx_categ_all c
   WHERE a.org_id = 83 AND c.tax_category_id = a.tax_category_id AND c.org_id = a.org_id
     AND c.tax_category IN ('TOPSF', 'TOPSI'))
SELECT NVL(f.tipo, i.tipo) tipo, NVL(f.valor, i.valor) valor, f.def def_topsf, i.def def_topsi,
       CASE WHEN i.valor IS NULL THEN 'FALTA EN TOPSI'
            WHEN f.valor IS NULL THEN 'SOBRA EN TOPSI'
            ELSE 'DEFAULT DISTINTO' END dif
  FROM (SELECT * FROM v WHERE cat = 'TOPSF') f
  FULL OUTER JOIN (SELECT * FROM v WHERE cat = 'TOPSI') i
    ON i.tipo = f.tipo AND i.valor = f.valor
 WHERE f.valor IS NULL OR i.valor IS NULL OR NVL(f.def, 'N') <> NVL(i.def, 'N')
 ORDER BY 1, 2;

PROMPT >>> 5. Valores de condicion TOPSI con nombre de atributo (debe ser TO SI ...)
SELECT a.tax_attribute_type, a.tax_attribute_name, a.tax_attribute_value, a.default_to_class
  FROM jl_zz_ar_tx_att_val_all a, jl_zz_ar_tx_categ_all c
 WHERE a.org_id = 83 AND c.tax_category_id = a.tax_category_id AND c.org_id = a.org_id
   AND c.tax_category = 'TOPSI'
 ORDER BY 1, 3;

PROMPT >>> 6. Reglas TOPSF vs TOPSI
SELECT c.tax_category, r.tax_rule_level, r.rule, r.contributor_type, r.cust_trx_type_id, r.priority, r.description
  FROM jl_zz_ar_tx_rules_all r, jl_zz_ar_tx_categ_all c
 WHERE r.org_id = 83 AND c.tax_category_id = r.tax_category_id AND c.org_id = r.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI')
 ORDER BY r.priority, c.tax_category;

PROMPT >>> 7. DIFERENCIAS clases habilitadas (att_cls) TOPSF vs TOPSI (esperado 0 filas)
WITH k AS (
  SELECT c.tax_category cat, s.tax_attr_class_type tipo, s.tax_attr_class_code clase,
         s.tax_attribute_name atributo, s.tax_attribute_value valor
    FROM jl_zz_ar_tx_att_cls_all s, jl_zz_ar_tx_categ_all c
   WHERE s.org_id = 83 AND c.tax_category_id = s.tax_category_id AND c.org_id = s.org_id
     AND c.tax_category IN ('TOPSF', 'TOPSI')
     AND s.enabled_flag = 'Y')
SELECT NVL(f.tipo, i.tipo) tipo, NVL(f.clase, i.clase) clase, f.valor valor_topsf, i.valor valor_topsi,
       i.atributo atributo_topsi,
       CASE WHEN i.clase IS NULL THEN 'FALTA EN TOPSI'
            WHEN f.clase IS NULL THEN 'SOBRA EN TOPSI'
            WHEN f.valor <> i.valor THEN 'VALOR DISTINTO'
            ELSE 'ATRIBUTO NO ES TO SI' END dif
  FROM (SELECT * FROM k WHERE cat = 'TOPSF') f
  FULL OUTER JOIN (SELECT * FROM k WHERE cat = 'TOPSI') i
    ON i.tipo = f.tipo AND i.clase = f.clase
 WHERE f.clase IS NULL OR i.clase IS NULL OR f.valor <> i.valor OR i.atributo NOT LIKE 'TO SI %'
 ORDER BY 1, 2;

PROMPT >>> 8. Clases TOPSI cargadas
SELECT s.tax_attr_class_type, s.tax_attr_class_code, s.tax_attribute_name, s.tax_attribute_value, s.enabled_flag
  FROM jl_zz_ar_tx_att_cls_all s, jl_zz_ar_tx_categ_all c
 WHERE s.org_id = 83 AND c.tax_category_id = s.tax_category_id AND c.org_id = s.org_id
   AND c.tax_category = 'TOPSI'
 ORDER BY 1, 2;

PROMPT >>> 9. Detalle de categoria / ubicacion (cat_dtl, locn) TOPSF vs TOPSI
SELECT c.tax_category, d.*
  FROM jl_zz_ar_tx_cat_dtl_all d, jl_zz_ar_tx_categ_all c
 WHERE d.org_id = 83 AND c.tax_category_id = d.tax_category_id AND c.org_id = d.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI')
 ORDER BY c.tax_category;
SELECT c.tax_category, l.*
  FROM jl_zz_ar_tx_locn_all l, jl_zz_ar_tx_categ_all c
 WHERE l.org_id = 83 AND c.tax_category_id = l.tax_category_id AND c.org_id = l.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI')
 ORDER BY c.tax_category;

PROMPT ===== FIN =====
SPOOL OFF
