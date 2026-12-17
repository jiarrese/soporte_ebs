/* =====================================================================
   SIRCIP - Vicentin - PASO 0c: Lookups donde esta TOPSF y sus atributos
   (para replicar TOPSI). Solo SELECT. Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso0c_lookups_topsf.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso0c_lookups_topsf.txt

PROMPT >>> 1. Lookups que contienen TOPSF / atributos TO SF (cualquier idioma)
SELECT v.lookup_type, t.meaning tipo, a.application_short_name app, v.language, v.lookup_code,
       v.meaning, v.description, v.tag, v.enabled_flag, v.start_date_active, v.end_date_active,
       v.view_application_id, v.security_group_id
  FROM fnd_lookup_values v, fnd_lookup_types_vl t, fnd_application a
 WHERE (v.lookup_code IN ('TOPSF', 'TO SF ORG STATUS', 'TO SF CONT STATUS', 'TO SF TRANS STATUS')
        OR v.lookup_code LIKE 'TO SF%' OR v.meaning LIKE 'TO SF%')
   AND t.lookup_type (+) = v.lookup_type
   AND t.view_application_id (+) = v.view_application_id
   AND t.security_group_id (+) = v.security_group_id
   AND a.application_id (+) = t.application_id
 ORDER BY v.lookup_type, v.lookup_code, v.language;

PROMPT >>> 2. Todos los valores de esos lookup types (para ver el patron de las demas TOP*)
SELECT v.lookup_type, v.lookup_code, v.meaning, v.description, v.tag, v.enabled_flag
  FROM fnd_lookup_values v
 WHERE v.language = 'US'
   AND v.lookup_type IN (SELECT DISTINCT lookup_type FROM fnd_lookup_values
                          WHERE lookup_code IN ('TOPSF', 'TO SF ORG STATUS', 'TO SF CONT STATUS', 'TO SF TRANS STATUS'))
   AND (v.lookup_code LIKE 'TOP%' OR v.lookup_code LIKE 'TO %')
 ORDER BY v.lookup_type, v.lookup_code;

PROMPT >>> 3. Valores de atributo usados por TOPSF (tabla de valores por atributo)
SELECT * FROM jl_zz_ar_tx_att_val_all
 WHERE org_id = 83
   AND tax_category_id = (SELECT tax_category_id FROM jl_zz_ar_tx_categ_all WHERE org_id = 83 AND tax_category = 'TOPSF');

PROMPT ===== FIN =====
SPOOL OFF
