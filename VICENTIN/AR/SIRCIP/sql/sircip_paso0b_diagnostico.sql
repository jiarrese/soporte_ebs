/* =====================================================================
   SIRCIP - Vicentin (org 83) - PASO 0b: Diagnostico complementario (solo SELECT)
   Corrige bloques 1, 2, 8 y 9 del paso0 y trae el modelo de carga del
   padron Santa Fe (XX_JL_AR_PADRON_IBSF_PKG) para replicarlo en SIRCIP.
   Correr con F5 en TOAD. Salidas:
   D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso0b_diagnostico.txt
   D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso0b_fuente_ibsf.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso0b_diagnostico.txt

PROMPT >>> 0. Idioma de la sesion e idiomas instalados
SELECT USERENV('LANG') lang_sesion FROM dual;
SELECT language_code, installed_flag FROM fnd_languages WHERE installed_flag IN ('B','I');

PROMPT >>> 1. Lookup JLZZ_STATE_PROVINCE (todos los idiomas)
SELECT language, lookup_code, meaning, tag, enabled_flag, attribute_category, attribute1, attribute2, attribute3
  FROM fnd_lookup_values
 WHERE lookup_type = 'JLZZ_STATE_PROVINCE'
 ORDER BY language, lookup_code;

PROMPT >>> 1b. Value set XX_AP_PROVINCE_CODE (usado en ATTRIBUTE1 del lookup)
SELECT fv.flex_value, fvt.description, fv.enabled_flag
  FROM fnd_flex_value_sets fvs, fnd_flex_values fv, fnd_flex_values_tl fvt
 WHERE fvs.flex_value_set_name = 'XX_AP_PROVINCE_CODE'
   AND fv.flex_value_set_id = fvs.flex_value_set_id
   AND fvt.flex_value_id = fv.flex_value_id
 ORDER BY fvt.language, fv.flex_value;

PROMPT >>> 2. Value set XX_AP_TIPO_DOC_VENTAS_RG3685 + DFF (contexto = VALUE_CATEGORY)
SELECT fvt.language, fv.flex_value, fvt.description, fv.enabled_flag, fv.value_category,
       fv.attribute1, fv.attribute2, fv.attribute3, fv.attribute4, fv.attribute5
  FROM fnd_flex_value_sets fvs, fnd_flex_values fv, fnd_flex_values_tl fvt
 WHERE fvs.flex_value_set_name = 'XX_AP_TIPO_DOC_VENTAS_RG3685'
   AND fv.flex_value_set_id = fvs.flex_value_set_id
   AND fvt.flex_value_id = fv.flex_value_id
 ORDER BY fvt.language, fv.flex_value;

PROMPT >>> 3. Contextos DFF existentes en FND_FLEX_VALUES (para ver si ya hay uno por value set)
SELECT descriptive_flex_context_code contexto, enabled_flag
  FROM fnd_descr_flex_contexts
 WHERE descriptive_flexfield_name = 'FND_FLEX_VALUES'
 ORDER BY 1;

PROMPT >>> 4. Concurrentes de padrones / IIBB (por ejecutable, sin filtro de idioma)
SELECT DISTINCT a.application_short_name app, p.concurrent_program_name corto,
       t.user_concurrent_program_name nombre, e.executable_name, e.execution_method_code metodo,
       e.execution_file_name ejecutable, p.enabled_flag
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl t, fnd_executables e, fnd_application a
 WHERE t.concurrent_program_id = p.concurrent_program_id
   AND t.application_id = p.application_id
   AND e.executable_id = p.executable_id
   AND e.application_id = p.executable_application_id
   AND a.application_id = p.application_id
   AND (UPPER(e.execution_file_name) LIKE '%PADRON%' OR UPPER(e.execution_file_name) LIKE '%IIBB%'
        OR UPPER(e.executable_name) LIKE '%PADRON%' OR UPPER(t.user_concurrent_program_name) LIKE '%PADR%'
        OR UPPER(e.execution_file_name) LIKE '%IBSF%')
 ORDER BY 1, 2;

PROMPT >>> 5. Ultimas 30 ejecuciones de esos concurrentes (argumentos = archivo / ruta)
SELECT * FROM (
SELECT r.request_id, p.concurrent_program_name corto, r.actual_start_date, r.phase_code, r.status_code,
       SUBSTR(r.argument_text, 1, 400) argumentos, SUBSTR(r.completion_text, 1, 200) resultado
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p, fnd_executables e
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id = r.program_application_id
   AND e.executable_id = p.executable_id
   AND e.application_id = p.executable_application_id
   AND (UPPER(e.execution_file_name) LIKE '%PADRON%' OR UPPER(e.execution_file_name) LIKE '%IIBB%'
        OR UPPER(e.executable_name) LIKE '%PADRON%' OR UPPER(e.execution_file_name) LIKE '%IBSF%')
 ORDER BY r.request_id DESC)
 WHERE ROWNUM <= 30;

PROMPT >>> 6. Parametros de los concurrentes de padron
SELECT p.concurrent_program_name corto, u.column_seq_num, u.end_user_column_name parametro,
       u.default_type, u.default_value, s.flex_value_set_name value_set
  FROM fnd_concurrent_programs p, fnd_executables e, fnd_descr_flex_column_usages u, fnd_flex_value_sets s
 WHERE e.executable_id = p.executable_id
   AND e.application_id = p.executable_application_id
   AND (UPPER(e.execution_file_name) LIKE '%PADRON%' OR UPPER(e.executable_name) LIKE '%PADRON%'
        OR UPPER(e.execution_file_name) LIKE '%IBSF%')
   AND u.application_id = p.application_id
   AND u.descriptive_flexfield_name = '$SRS$.' || p.concurrent_program_name
   AND s.flex_value_set_id (+) = u.flex_value_set_id
 ORDER BY 1, 2;

PROMPT >>> 7. Codigos de impuesto IIBB SF / CH (patron: un codigo por alicuota?)
SELECT v.vat_tax_id, v.tax_code, v.tax_rate, v.global_attribute1 categ, v.start_date, v.end_date, v.enabled_flag
  FROM ar_vat_tax_all_b v
 WHERE v.org_id = 83
   AND v.tax_code LIKE 'IIBB%'
 ORDER BY v.tax_code;

PROMPT >>> 8. Ultimas 10 excepciones por cliente (JL_ZZ_AR_TX_EXC_CUS_ALL) - como las deja el padron SF
SELECT * FROM (SELECT * FROM jl_zz_ar_tx_exc_cus_all WHERE org_id = 83 ORDER BY last_update_date DESC) WHERE ROWNUM <= 10;

PROMPT >>> 9. Excepciones por categoria
SELECT tax_category_id, COUNT(*) filas, MAX(last_update_date) ult_actualiz
  FROM jl_zz_ar_tx_exc_cus_all WHERE org_id = 83 GROUP BY tax_category_id ORDER BY 1;

PROMPT >>> 10. Tablas que usa el paquete SF (dependencias)
SELECT owner, name, type, referenced_owner, referenced_name, referenced_type
  FROM dba_dependencies
 WHERE name = 'XX_JL_AR_PADRON_IBSF_PKG'
   AND referenced_owner NOT IN ('SYS','PUBLIC')
 ORDER BY 1, 3, 5;

PROMPT ===== FIN =====
SPOOL OFF

SET HEADING OFF
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso0b_fuente_ibsf.txt
PROMPT >>> Fuente XX_JL_AR_PADRON_IBSF_PKG (BOLINF y APPS)
SELECT owner || '|' || type || '|' || LPAD(line, 5) || '| ' || RTRIM(text, CHR(10))
  FROM dba_source
 WHERE name = 'XX_JL_AR_PADRON_IBSF_PKG'
 ORDER BY owner, type, line;
PROMPT ===== FIN =====
SPOOL OFF
SET HEADING ON
