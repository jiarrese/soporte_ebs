/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 10_valida_dff.sql ***
   SIRCIP - VICENTIN (org 83) - PASO 17: Validacion de los 3 DFF SIRCIP
   - Consultas Comunes / JLZZ_STATE_PROVINCE / ATTRIBUTE2 = Fecha Inicio SIRCIP
   - Valores de Segmento Flexfield / XX_AP_TIPO_DOC_VENTAS_RG3685 / ATTRIBUTE1 = Tipo Cbte SIRCIP
   - Excepciones de Impuesto Latino por Sucursales / Global Data Elements / ATTRIBUTE3-4 = Sede / CRC
   Solo SELECT. Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso17_valida_dff.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso17_valida_dff.txt

PROMPT >>> 1. Estado de los DFF (congelado / contexto obligatorio)
SELECT f.descriptive_flexfield_name dff, f.freeze_flex_definition_flag congelado, f.context_required_flag ctx_requerido,
       f.default_context_field_name campo_ref, f.context_column_name
  FROM fnd_descriptive_flexs f
 WHERE f.descriptive_flexfield_name IN ('FND_COMMON_LOOKUPS', 'FND_FLEX_VALUES', 'JL_ZZ_AR_TX_EXC_CUS')
 ORDER BY 1;

PROMPT >>> 2. Contextos requeridos (esperado: JLZZ_STATE_PROVINCE, XX_AP_TIPO_DOC_VENTAS_RG3685, Global Data Elements habilitados)
SELECT c.descriptive_flexfield_name dff, c.descriptive_flex_context_code contexto, c.enabled_flag, c.global_flag
  FROM fnd_descr_flex_contexts c
 WHERE (c.descriptive_flexfield_name = 'FND_COMMON_LOOKUPS' AND c.descriptive_flex_context_code = 'JLZZ_STATE_PROVINCE')
    OR (c.descriptive_flexfield_name = 'FND_FLEX_VALUES' AND c.descriptive_flex_context_code = 'XX_AP_TIPO_DOC_VENTAS_RG3685')
    OR (c.descriptive_flexfield_name = 'JL_ZZ_AR_TX_EXC_CUS' AND c.descriptive_flex_context_code = 'Global Data Elements')
 ORDER BY 1;

PROMPT >>> 3. Segmentos (esperado: ATTRIBUTE2 FND_STANDARD_DATE / ATTRIBUTE1 100 Characters / ATTRIBUTE3-4 10 Characters)
SELECT u.descriptive_flexfield_name dff, u.descriptive_flex_context_code contexto, u.application_column_name columna,
       u.column_seq_num nro, u.end_user_column_name segmento, u.enabled_flag activo, u.display_flag mostrado,
       u.required_flag requerido, s.flex_value_set_name value_set, t.form_left_prompt prompt
  FROM fnd_descr_flex_column_usages u, fnd_flex_value_sets s, fnd_descr_flex_col_usage_tl t
 WHERE ((u.descriptive_flexfield_name = 'FND_COMMON_LOOKUPS' AND u.descriptive_flex_context_code = 'JLZZ_STATE_PROVINCE')
     OR (u.descriptive_flexfield_name = 'FND_FLEX_VALUES' AND u.descriptive_flex_context_code = 'XX_AP_TIPO_DOC_VENTAS_RG3685')
     OR (u.descriptive_flexfield_name = 'JL_ZZ_AR_TX_EXC_CUS'))
   AND s.flex_value_set_id (+) = u.flex_value_set_id
   AND t.application_id (+) = u.application_id
   AND t.descriptive_flexfield_name (+) = u.descriptive_flexfield_name
   AND t.descriptive_flex_context_code (+) = u.descriptive_flex_context_code
   AND t.application_column_name (+) = u.application_column_name
   AND t.language (+) = 'ESA'
 ORDER BY 1, 2, 3;

PROMPT >>> 4. Checklist (esperado OK en las 4 filas)
SELECT 'Fecha inicio SIRCIP (lookup ATTRIBUTE2)' control,
       DECODE(COUNT(*), 0, 'FALTA', 'OK') estado
  FROM fnd_descr_flex_column_usages
 WHERE descriptive_flexfield_name = 'FND_COMMON_LOOKUPS' AND descriptive_flex_context_code = 'JLZZ_STATE_PROVINCE'
   AND application_column_name = 'ATTRIBUTE2' AND enabled_flag = 'Y'
UNION ALL
SELECT 'Tipo cbte SIRCIP (value set ATTRIBUTE1)', DECODE(COUNT(*), 0, 'FALTA', 'OK')
  FROM fnd_descr_flex_column_usages
 WHERE descriptive_flexfield_name = 'FND_FLEX_VALUES' AND descriptive_flex_context_code = 'XX_AP_TIPO_DOC_VENTAS_RG3685'
   AND application_column_name = 'ATTRIBUTE1' AND enabled_flag = 'Y'
UNION ALL
SELECT 'Jurisdiccion sede (excepcion ATTRIBUTE3)', DECODE(COUNT(*), 0, 'FALTA', 'OK')
  FROM fnd_descr_flex_column_usages
 WHERE descriptive_flexfield_name = 'JL_ZZ_AR_TX_EXC_CUS' AND application_column_name = 'ATTRIBUTE3' AND enabled_flag = 'Y'
UNION ALL
SELECT 'CRC (excepcion ATTRIBUTE4)', DECODE(COUNT(*), 0, 'FALTA', 'OK')
  FROM fnd_descr_flex_column_usages
 WHERE descriptive_flexfield_name = 'JL_ZZ_AR_TX_EXC_CUS' AND application_column_name = 'ATTRIBUTE4' AND enabled_flag = 'Y';

PROMPT >>> 5. Datos: fechas de inicio validas en el lookup (formato canonico, contexto JLZZ_STATE_PROVINCE)
SELECT tag jurisdiccion, MAX(meaning) provincia, MAX(attribute_category) contexto, MAX(attribute2) attribute2,
       apps.xx_sircip_pkg.fecha_inicio_jur(tag) fecha_leida_por_proceso
  FROM fnd_lookup_values
 WHERE lookup_type = 'JLZZ_STATE_PROVINCE' AND tag LIKE '9__' AND language = 'US'
 GROUP BY tag ORDER BY tag;

PROMPT >>> 6. Datos: mapeo de tipos de comprobante cargado en el value set RG3685
SELECT fv.flex_value codigo_afip, fv.value_category contexto, fv.attribute1 tipo_sircip
  FROM fnd_flex_value_sets fvs, fnd_flex_values fv
 WHERE fvs.flex_value_set_name = 'XX_AP_TIPO_DOC_VENTAS_RG3685'
   AND fv.flex_value_set_id = fvs.flex_value_set_id
 ORDER BY fv.flex_value;

PROMPT >>> 7. Datos: excepciones TOPSI con sede / CRC
SELECT e.tax_code, COUNT(*) filas, COUNT(e.attribute3) con_sede, COUNT(e.attribute4) con_crc,
       COUNT(e.attribute_category) con_contexto
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c
 WHERE e.org_id = 83 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id AND c.tax_category = 'TOPSI'
 GROUP BY e.tax_code ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
