/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 07c_diag_categoria.sql ***
   SIRCIP - VICENTIN - 07c: TOPSI no aparece en las listas de Reglas / Clases / Grupos (FRM-40212).
   Compara TOPSI vs TOPSF en: lookup por idioma, categoria (todas las columnas), atributos de condicion,
   y la vista que usan las pantallas (JL_ZZ_AR_TX_CATEGRY_V). Solo SELECT.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\07c_diag_categoria.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\07c_diag_categoria.txt

PROMPT >>> 1. Lookups por idioma (TOPSI debe estar igual que TOPSF: ESA y US, habilitado, sin fechas)
SELECT lookup_type, lookup_code, language, meaning, enabled_flag, start_date_active, end_date_active,
       view_application_id, security_group_id, tag
  FROM fnd_lookup_values
 WHERE (lookup_type = 'JLZZ_AR_TX_CATEGRY' AND lookup_code IN ('TOPSF', 'TOPSI'))
    OR (lookup_type IN ('CONTRIBUTOR_ATTRIBUTE', 'ORGANIZATION_ATTRIBUTE', 'TRANSACTION_ATTRIBUTE')
        AND lookup_code IN ('TO SF CONT STATUS', 'TO SI CONT STATUS', 'TO SF ORG STATUS', 'TO SI ORG STATUS',
                            'TO SF TRANS STATUS', 'TO SI TRANS STATUS'))
 ORDER BY 1, 2, 3;

PROMPT >>> 2. Categoria TOPSF vs TOPSI (todas las columnas)
SELECT * FROM jl_zz_ar_tx_categ_all WHERE tax_category IN ('TOPSF', 'TOPSI') ORDER BY org_id, tax_category;

PROMPT >>> 3. Vista que usan las pantallas (debe traer TOPSI igual que TOPSF)
SELECT * FROM jl_zz_ar_tx_categry_v WHERE tax_category IN ('TOPSF', 'TOPSI');

PROMPT >>> 4. Atributos de condicion por categoria
SELECT c.tax_category, a.*
  FROM jl_zz_ar_tx_cat_att_all a, jl_zz_ar_tx_categ_all c
 WHERE c.tax_category IN ('TOPSF', 'TOPSI') AND a.tax_category_id = c.tax_category_id AND a.org_id = c.org_id
 ORDER BY c.tax_category, a.tax_attribute_type;

PROMPT >>> 5. Valores de condicion por categoria (cantidad)
SELECT c.tax_category, c.org_id, COUNT(*) valores
  FROM jl_zz_ar_tx_att_val_all v, jl_zz_ar_tx_categ_all c
 WHERE c.tax_category IN ('TOPSF', 'TOPSI') AND v.tax_category_id = c.tax_category_id AND v.org_id = c.org_id
 GROUP BY c.tax_category, c.org_id;

PROMPT >>> 6. Texto de la vista JL_ZZ_AR_TX_CATEGRY_V
SELECT text FROM all_views WHERE view_name = 'JL_ZZ_AR_TX_CATEGRY_V';

PROMPT ===== FIN =====
SPOOL OFF
