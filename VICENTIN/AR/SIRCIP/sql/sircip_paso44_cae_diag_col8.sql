/* =====================================================================
   SIRCIP - VICENTIN - PASO 44: Pedido de CAE - diagnostico COLUMN8 del registro 070
   El registro PLANEXWARE-070 (record_id 518) arma COLUMN8 (Codigo Jurisdiccion IIBB)
   con AR_VAT_TAX.GLOBAL_ATTRIBUTE5 del codigo de impuesto de la percepcion.
   Este script muestra la validacion de esa columna y que valor tienen los codigos
   provinciales actuales (TOPSF, TOPCC, etc.) vs los SIRCIP.
   Solo SELECT. Correr con F5 en TOAD (en TEST).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso44_cae_diag_col8.txt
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
SET LONG 100000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso44_cae_diag_col8.txt

PROMPT >>> 1. Columnas del registro 070 (record_id 518) con su validacion
SELECT c.record_id, c.sequence, c.column_name, c.column_description, c.column_type, c.column_length,
       c.enabled_flag, c.required_flag, c.source_column_name,
       REPLACE(REPLACE(c.target_statement, CHR(10), ' '), CHR(13), ' ') target_statement,
       REPLACE(REPLACE(c.validation_statement, CHR(10), ' '), CHR(13), ' ') validation_statement,
       c.validation_message, c.validation_result
  FROM xx_intout_columns c
 WHERE c.interface_id = 1 AND c.record_id = 518
 ORDER BY c.sequence;

PROMPT >>> 2. Codigos de impuesto provinciales/municipales y su GLOBAL_ATTRIBUTE5 (lo que va a COLUMN8)
SELECT avt.org_id, cat.tax_category, cat.tax_regime, avt.tax_code, avt.vat_tax_id, avt.tax_rate,
       avt.printed_tax_name, avt.global_attribute5 ga5, avt.global_attribute6 ga6,
       avt.global_attribute_category gac, avt.start_date, avt.end_date, avt.enabled_flag
  FROM ar_vat_tax_all avt, jl_zz_ar_tx_categ_all cat
 WHERE cat.tax_category_id = TO_NUMBER(avt.global_attribute1)
   AND cat.org_id = avt.org_id
   AND cat.tax_regime IN ('PROVINCIAL', 'MUNICIPAL')
   AND avt.org_id = 83
   AND NVL(avt.end_date, SYSDATE + 1) > ADD_MONTHS(SYSDATE, -24)
 ORDER BY cat.tax_category, avt.tax_code;

PROMPT >>> 3. Valores distintos de GLOBAL_ATTRIBUTE5 por categoria (todas las orgs)
SELECT cat.tax_category, avt.global_attribute5 ga5, COUNT(*) cant, MIN(avt.org_id) org_min, MAX(avt.org_id) org_max
  FROM ar_vat_tax_all avt, jl_zz_ar_tx_categ_all cat
 WHERE cat.tax_category_id = TO_NUMBER(avt.global_attribute1)
   AND cat.org_id = avt.org_id
   AND cat.tax_regime IN ('PROVINCIAL', 'MUNICIPAL')
 GROUP BY cat.tax_category, avt.global_attribute5
 ORDER BY 1, 2;

PROMPT >>> 4. Segmento del GDF de codigos de impuesto que usa GLOBAL_ATTRIBUTE5 (value set)
SELECT u.descriptive_flexfield_name dff, u.descriptive_flex_context_code ctx, u.application_column_name col,
       u.end_user_column_name segmento, u.enabled_flag, u.required_flag, s.flex_value_set_name value_set,
       s.validation_type
  FROM fnd_descr_flex_column_usages u, fnd_flex_value_sets s
 WHERE u.descriptive_flexfield_name LIKE 'JG_AR_VAT_TAX%'
   AND u.application_column_name IN ('GLOBAL_ATTRIBUTE1', 'GLOBAL_ATTRIBUTE5', 'GLOBAL_ATTRIBUTE6')
   AND s.flex_value_set_id(+) = u.flex_value_set_id
 ORDER BY 1, 2, 3;

PROMPT >>> 5. Valores del value set del segmento GLOBAL_ATTRIBUTE5 (si es independiente)
SELECT s.flex_value_set_name, v.flex_value, t.description, v.enabled_flag, v.start_date_active, v.end_date_active
  FROM fnd_flex_values v, fnd_flex_values_tl t, fnd_flex_value_sets s
 WHERE t.flex_value_id = v.flex_value_id AND t.language = 'ESA'
   AND s.flex_value_set_id = v.flex_value_set_id
   AND s.flex_value_set_id IN (SELECT u.flex_value_set_id FROM fnd_descr_flex_column_usages u
                                WHERE u.descriptive_flexfield_name LIKE 'JG_AR_VAT_TAX%'
                                  AND u.application_column_name = 'GLOBAL_ATTRIBUTE5')
 ORDER BY 1, 2;

PROMPT >>> 6. Mensajes de interface de la ultima corrida con error de jurisdiccion
SELECT *
  FROM (SELECT m.*
          FROM xx_intout_trx_messages m
         WHERE m.interface_id = 1
         ORDER BY m.creation_date DESC)
 WHERE ROWNUM <= 30;

PROMPT ===== FIN =====
SPOOL OFF
