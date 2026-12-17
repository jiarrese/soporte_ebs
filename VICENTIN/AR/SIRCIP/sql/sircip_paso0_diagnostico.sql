/* =====================================================================
   SIRCIP - Vicentin (org 83) - PASO 0: Diagnostico (solo SELECT)
   Correr con F5 en TOAD. Salida:
   D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso0_diagnostico.txt
   Objetivo: ver como se perciben IIBB hoy, que DFF hay disponibles en
   JLZZ_STATE_PROVINCE y XX_AP_TIPO_DOC_VENTAS_RG3685, y como se cargan
   los padrones provinciales existentes.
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso0_diagnostico.txt

PROMPT >>> 1. Lookup JLZZ_STATE_PROVINCE (tag = cod. jurisdiccion CM) + DFF
SELECT lookup_code, meaning, tag, enabled_flag, start_date_active, end_date_active,
       attribute_category, attribute1, attribute2, attribute3, attribute4, attribute5
  FROM fnd_lookup_values
 WHERE lookup_type = 'JLZZ_STATE_PROVINCE'
   AND language = USERENV('LANG')
 ORDER BY lookup_code;

PROMPT >>> 2. Value set XX_AP_TIPO_DOC_VENTAS_RG3685 + DFF
SELECT fv.flex_value, fvt.description, fv.enabled_flag, fv.attribute_category,
       fv.attribute1, fv.attribute2, fv.attribute3, fv.attribute4, fv.attribute5
  FROM fnd_flex_value_sets fvs, fnd_flex_values fv, fnd_flex_values_tl fvt
 WHERE fvs.flex_value_set_name = 'XX_AP_TIPO_DOC_VENTAS_RG3685'
   AND fv.flex_value_set_id = fvs.flex_value_set_id
   AND fvt.flex_value_id = fv.flex_value_id
   AND fvt.language = USERENV('LANG')
 ORDER BY fv.flex_value;

PROMPT >>> 3. Segmentos DFF definidos para lookups y valores de value set
SELECT u.descriptive_flexfield_name dff, u.descriptive_flex_context_code contexto,
       u.application_column_name columna, u.end_user_column_name segmento,
       u.enabled_flag, s.flex_value_set_name value_set
  FROM fnd_descr_flex_column_usages u, fnd_flex_value_sets s
 WHERE u.descriptive_flexfield_name IN ('FND_COMMON_LOOKUPS','FND_FLEX_VALUES')
   AND u.descriptive_flex_context_code IN ('Global Data Elements','JLZZ_STATE_PROVINCE','XX_AP_TIPO_DOC_VENTAS_RG3685')
   AND s.flex_value_set_id (+) = u.flex_value_set_id
 ORDER BY 1, 2, 3;

PROMPT >>> 4. Impuestos usados en facturas AR org 83 ultimos 90 dias (lineas TAX)
SELECT v.tax_code, v.tax_type, v.global_attribute1 categ_lte, COUNT(*) lineas,
       MIN(t.trx_date) desde, MAX(t.trx_date) hasta
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all l, ar_vat_tax_all_b v
 WHERE t.org_id = 83
   AND t.trx_date >= TRUNC(SYSDATE) - 90
   AND l.customer_trx_id = t.customer_trx_id
   AND l.line_type = 'TAX'
   AND v.vat_tax_id (+) = l.vat_tax_id
 GROUP BY v.tax_code, v.tax_type, v.global_attribute1
 ORDER BY lineas DESC;

PROMPT >>> 5. Categorias Latin Tax Engine org 83
SELECT * FROM jl_zz_ar_tx_categ_all WHERE org_id = 83 ORDER BY 1;

PROMPT >>> 6. Volumen de tablas LTE por cliente / excepciones
SELECT 'JL_ZZ_AR_TX_CUS_CLS_ALL' tabla, COUNT(*) filas FROM jl_zz_ar_tx_cus_cls_all WHERE org_id = 83
UNION ALL
SELECT 'JL_ZZ_AR_TX_EXC_CUS_ALL', COUNT(*) FROM jl_zz_ar_tx_exc_cus_all WHERE org_id = 83;

PROMPT >>> 7. Objetos custom relacionados a padrones / percepciones
SELECT owner, object_name, object_type, status, last_ddl_time
  FROM dba_objects
 WHERE owner IN ('BOLINF','APPS','XBOL')
   AND (object_name LIKE '%PADRON%' OR object_name LIKE '%ARBA%' OR object_name LIKE '%AGIP%'
        OR object_name LIKE '%IIBB%' OR object_name LIKE '%PERC%' OR object_name LIKE '%SIRCIP%'
        OR object_name LIKE '%COMARB%')
 ORDER BY owner, object_name, object_type;

PROMPT >>> 8. Concurrentes de carga de padrones
SELECT a.application_short_name app, p.concurrent_program_name corto,
       p.user_concurrent_program_name nombre, e.execution_method_code metodo,
       e.execution_file_name ejecutable, p.enabled_flag
  FROM fnd_concurrent_programs_vl p, fnd_executables e, fnd_application a
 WHERE e.executable_id = p.executable_id
   AND e.application_id = p.executable_application_id
   AND a.application_id = p.application_id
   AND (UPPER(p.user_concurrent_program_name) LIKE '%PADR%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%PERCEP%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%IIBB%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%ARBA%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%AGIP%')
 ORDER BY 1, 3;

PROMPT >>> 9. Ultimas ejecuciones de esos concurrentes (con argumentos = ruta archivo)
SELECT * FROM (
SELECT r.request_id, p.user_concurrent_program_name nombre, r.actual_start_date,
       r.phase_code, r.status_code, SUBSTR(r.argument_text, 1, 300) argumentos
  FROM fnd_concurrent_requests r, fnd_concurrent_programs_vl p
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id = r.program_application_id
   AND (UPPER(p.user_concurrent_program_name) LIKE '%PADR%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%PERCEP%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%IIBB%')
 ORDER BY r.request_id DESC)
 WHERE ROWNUM <= 30;

PROMPT >>> 10. Directorios de BD disponibles
SELECT directory_name, directory_path FROM dba_directories ORDER BY 1;

PROMPT >>> 11. Esquema por defecto / tablespace de BOLINF
SELECT username, default_tablespace FROM dba_users WHERE username = 'BOLINF';

PROMPT ===== FIN =====
SPOOL OFF
