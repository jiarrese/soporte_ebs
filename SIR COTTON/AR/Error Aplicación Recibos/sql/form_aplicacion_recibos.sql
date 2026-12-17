-- Identifica el .fmb detras de "Aplicacion de Recibos" y "Aplicacion de Recibos - Recuperado"
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\SIR COTTON\AR\Error Aplicación Recibos\salidas\form_aplicacion_recibos.txt"

COLUMN prompt FORMAT A45
COLUMN user_function_name FORMAT A45
COLUMN function_name FORMAT A30
COLUMN form_name FORMAT A20
COLUMN app FORMAT A10
COLUMN parameters FORMAT A60

PROMPT >>> Entradas de menu y forms
SELECT DISTINCT me.prompt, f.function_name, f.user_function_name, fo.form_name, a.application_short_name app, f.parameters
  FROM fnd_menu_entries_vl me, fnd_form_functions_vl f, fnd_form fo, fnd_application a
 WHERE me.function_id = f.function_id
   AND fo.form_id (+) = f.form_id
   AND fo.application_id (+) = f.application_id
   AND a.application_id (+) = fo.application_id
   AND UPPER(me.prompt) LIKE '%APLICACION DE RECIBOS%'
 ORDER BY me.prompt;

PROMPT ===== FIN =====
SPOOL OFF
