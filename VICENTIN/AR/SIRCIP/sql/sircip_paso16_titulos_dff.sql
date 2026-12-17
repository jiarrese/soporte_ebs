/* SIRCIP - VICENTIN - PASO 16: Aplicacion y titulo exactos de los DFF a definir (para la pantalla Segmentos de Flexfield Descriptivo). Solo SELECT. */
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso16_titulos_dff.txt

PROMPT >>> 1. Aplicacion / titulo por idioma
SELECT f.descriptive_flexfield_name dff, t.language, a.application_name aplicacion, t.title titulo
  FROM fnd_descriptive_flexs f, fnd_descriptive_flexs_tl t, fnd_application_tl a
 WHERE f.descriptive_flexfield_name IN ('FND_COMMON_LOOKUPS', 'FND_FLEX_VALUES', 'JL_ZZ_AR_TX_EXC_CUS')
   AND t.application_id = f.application_id
   AND t.descriptive_flexfield_name = f.descriptive_flexfield_name
   AND t.language IN ('ESA', 'US')
   AND a.application_id = f.application_id
   AND a.language = t.language
 ORDER BY 1, 2;

PROMPT >>> 2. Contextos y segmentos actuales
SELECT u.descriptive_flexfield_name dff, u.descriptive_flex_context_code contexto, u.application_column_name columna,
       u.end_user_column_name segmento, u.enabled_flag, s.flex_value_set_name value_set
  FROM fnd_descr_flex_column_usages u, fnd_flex_value_sets s
 WHERE u.descriptive_flexfield_name IN ('FND_COMMON_LOOKUPS', 'FND_FLEX_VALUES', 'JL_ZZ_AR_TX_EXC_CUS')
   AND (u.descriptive_flexfield_name = 'JL_ZZ_AR_TX_EXC_CUS'
        OR u.descriptive_flex_context_code IN ('JLZZ_STATE_PROVINCE', 'XX_AP_TIPO_DOC_VENTAS_RG3685'))
   AND s.flex_value_set_id (+) = u.flex_value_set_id
 ORDER BY 1, 2, 3;

PROMPT ===== FIN =====
SPOOL OFF
