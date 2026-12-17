/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 07d_diag_valores.sql ***
   SIRCIP - VICENTIN - 07d: error CHECK_DEFAULT_TO_CLASS al cargar valores de condicion de TOPSI.
   Muestra lo que hay grabado para TOPSI (todas las OU) y el codigo del control. Solo SELECT.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\07d_diag_valores.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\07d_diag_valores.txt

PROMPT >>> 1. Categoria TOPSI (todas las OU)
SELECT tax_category_id, org_id, org_tax_attribute, cus_tax_attribute, txn_tax_attribute,
       TO_CHAR(last_update_date, 'DD/MM HH24:MI') actualizado
  FROM jl_zz_ar_tx_categ_all WHERE tax_category = 'TOPSI' ORDER BY org_id;

PROMPT >>> 2. Atributos de condicion de TOPSI (todas las OU)
SELECT a.org_id, a.tax_attribute_type, a.tax_attribute_name, a.mandatory_in_class, a.determining_factor,
       a.grouping_attribute, TO_CHAR(a.creation_date, 'DD/MM HH24:MI') creado
  FROM jl_zz_ar_tx_cat_att_all a
 WHERE a.tax_category_id = (SELECT MAX(tax_category_id) FROM jl_zz_ar_tx_categ_all WHERE tax_category = 'TOPSI')
 ORDER BY 1, 2;

PROMPT >>> 3. Valores de condicion de TOPSI grabados (todas las OU)
SELECT v.org_id, v.tax_attribute_type, v.tax_attribute_name, v.tax_attribute_value, v.default_to_class,
       TO_CHAR(v.creation_date, 'DD/MM HH24:MI') creado
  FROM jl_zz_ar_tx_att_val_all v
 WHERE v.tax_category_id = (SELECT MAX(tax_category_id) FROM jl_zz_ar_tx_categ_all WHERE tax_category = 'TOPSI')
 ORDER BY 1, 2, 3, 4;

PROMPT >>> 4. Valores de TOPSF en org 83 (referencia)
SELECT v.tax_attribute_type, v.tax_attribute_name, v.tax_attribute_value, v.default_to_class
  FROM jl_zz_ar_tx_att_val_all v, jl_zz_ar_tx_categ_all c
 WHERE c.tax_category = 'TOPSF' AND c.org_id = 83 AND v.tax_category_id = c.tax_category_id AND v.org_id = 83
 ORDER BY 1, 2, 3;

PROMPT >>> 5. Codigo del control CHECK_DEFAULT_TO_CLASS
SELECT line, text FROM all_source
 WHERE name = 'JL_ZZ_AR_TX_ATT_VAL_PKG' AND type = 'PACKAGE BODY'
   AND line BETWEEN (SELECT MIN(line) FROM all_source WHERE name = 'JL_ZZ_AR_TX_ATT_VAL_PKG' AND type = 'PACKAGE BODY'
                      AND UPPER(text) LIKE '%PROCEDURE CHECK_DEFAULT_TO_CLASS%')
                AND (SELECT MIN(line) FROM all_source WHERE name = 'JL_ZZ_AR_TX_ATT_VAL_PKG' AND type = 'PACKAGE BODY'
                      AND UPPER(text) LIKE '%PROCEDURE CHECK_DEFAULT_TO_CLASS%') + 70
 ORDER BY line;

PROMPT ===== FIN =====
SPOOL OFF
