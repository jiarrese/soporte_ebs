/* SIRCIP - PASO 0f: que es GLOBAL_ATTRIBUTE3 del DFF global de codigos de impuesto. Solo SELECT. */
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso0f_dff_tax_codes.txt

PROMPT >>> 1. Segmentos del contexto JL.AR.ARXSUVAT.AR_VAT_TAX (DFF global de codigos de impuesto)
SELECT u.descriptive_flexfield_name dff, u.descriptive_flex_context_code contexto, u.application_column_name columna,
       u.column_seq_num, u.end_user_column_name segmento, t.form_left_prompt prompt, u.enabled_flag, s.flex_value_set_name value_set
  FROM fnd_descr_flex_column_usages u, fnd_descr_flex_col_usage_tl t, fnd_flex_value_sets s
 WHERE u.descriptive_flex_context_code = 'JL.AR.ARXSUVAT.AR_VAT_TAX'
   AND t.application_id = u.application_id
   AND t.descriptive_flexfield_name = u.descriptive_flexfield_name
   AND t.descriptive_flex_context_code = u.descriptive_flex_context_code
   AND t.application_column_name = u.application_column_name
   AND t.language = 'ESA'
   AND s.flex_value_set_id (+) = u.flex_value_set_id
 ORDER BY u.column_seq_num;

PROMPT >>> 2. Valores de GLOBAL_ATTRIBUTE3 en codigos IIBB / percepciones org 83
SELECT global_attribute3, COUNT(*) codigos, MIN(tax_code) ejemplo, MAX(tax_code) ejemplo2
  FROM ar_vat_tax_all_b WHERE org_id = 83 AND (tax_code LIKE 'IIBB%' OR tax_code LIKE 'SIRCIP%' OR tax_code LIKE 'PERC%')
 GROUP BY global_attribute3 ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
