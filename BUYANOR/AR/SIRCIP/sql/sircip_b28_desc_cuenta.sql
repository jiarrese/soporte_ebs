/* SIRCIP - Buyanor - B28: descripcion y atributos del valor de cuenta 30303027. Solo SELECT.
   Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_b28_desc_cuenta.txt */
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
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_b28_desc_cuenta.txt

PROMPT >>> 1. Valor 30303027 en los value sets de cuenta (descripcion, calificadores, vigencia)
SELECT s.flex_value_set_name value_set, v.flex_value, t.description, v.enabled_flag, v.summary_flag,
       v.compiled_value_attributes calificadores, v.start_date_active, v.end_date_active, t.language
  FROM fnd_flex_values v, fnd_flex_values_tl t, fnd_flex_value_sets s
 WHERE v.flex_value IN ('30303027', '30303026')
   AND t.flex_value_id = v.flex_value_id
   AND s.flex_value_set_id = v.flex_value_set_id
 ORDER BY 1, 2, t.language;

PROMPT >>> 2. Combinaciones con 30303027
SELECT code_combination_id, concatenated_segments, enabled_flag, detail_posting_allowed, account_type
  FROM gl_code_combinations_kfv
 WHERE concatenated_segments LIKE '%.30303027.%';

PROMPT ===== FIN =====
SPOOL OFF
