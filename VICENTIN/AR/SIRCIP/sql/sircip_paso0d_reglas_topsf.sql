/* =====================================================================
   SIRCIP - Vicentin - PASO 0d: Reglas y esquemas Latin Tax de TOPSF vs TOPSI
   Solo SELECT. Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso0d_reglas_topsf.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso0d_reglas_topsf.txt

PROMPT >>> 1. Tablas Latin Tax (JL_ZZ_AR_TX%) para ubicar reglas / esquemas
SELECT table_name FROM dba_tables WHERE owner = 'JL' AND table_name LIKE 'JL_ZZ_AR_TX%' ORDER BY 1;

PROMPT >>> 2. Reglas de impuesto TOPSF / TOPSI
SELECT c.tax_category, r.*
  FROM jl_zz_ar_tx_rules_all r, jl_zz_ar_tx_categ_all c
 WHERE r.org_id = 83 AND c.tax_category_id = r.tax_category_id AND c.org_id = r.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI')
 ORDER BY c.tax_category, r.priority;

PROMPT >>> 3. Reglas: resumen por categoria / nivel / regla
SELECT c.tax_category, r.tax_rule_level, r.rule, r.priority, COUNT(*) filas
  FROM jl_zz_ar_tx_rules_all r, jl_zz_ar_tx_categ_all c
 WHERE r.org_id = 83 AND c.tax_category_id = r.tax_category_id AND c.org_id = r.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI')
 GROUP BY c.tax_category, r.tax_rule_level, r.rule, r.priority
 ORDER BY 1, 4;

PROMPT >>> 4. Esquemas / tasas por condicion TOPSF (schedules)
SELECT c.tax_category, s.*
  FROM jl_zz_ar_tx_att_cls_all s, jl_zz_ar_tx_categ_all c
 WHERE s.org_id = 83 AND c.tax_category_id = s.tax_category_id AND c.org_id = s.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI')
   AND ROWNUM <= 200;

PROMPT >>> 5. Categoria TOPSF / TOPSI (columna TAX_CODE = codigo por defecto)
SELECT tax_category_id, tax_category, tax_code, tax_rule_set, mandatory_in_class, min_amount,
       min_taxable_basis, threshold_check_level, threshold_check_grp_by
  FROM jl_zz_ar_tx_categ_all WHERE org_id = 83 AND tax_category IN ('TOPSF', 'TOPSI');

PROMPT ===== FIN =====
SPOOL OFF
