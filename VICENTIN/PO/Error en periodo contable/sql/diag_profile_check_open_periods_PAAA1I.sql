-- =====================================================================
-- diag_profile_check_open_periods_PAAA1I.sql
-- Vicentin PAAA1I - Historia del profile PO: Check Open Periods
-- Solo SELECTs. Ejecutar con F5 en TOAD.
-- =====================================================================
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

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\diag_profile_check_open_periods_PAAA1I.txt"

PROMPT >>> 0. Base conectada (verificar que sea PAAA1I)
SELECT SYS_CONTEXT('USERPAAA1I','DB_NAME') db_name, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') fecha FROM dual;

PROMPT >>> 1. Definicion del profile
SELECT po.profile_option_id, po.profile_option_name, pot.user_profile_option_name,
       TO_CHAR(po.creation_date,'DD/MM/YYYY HH24:MI')    creado,
       TO_CHAR(po.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif_def,
       po.last_updated_by
  FROM fnd_profile_options po, fnd_profile_options_tl pot
 WHERE po.profile_option_name = 'PO_CHECK_OPEN_PERIODS'
   AND pot.profile_option_name = po.profile_option_name
   AND pot.language = 'ESA';

PROMPT >>> 2. Valores por nivel con fecha y usuario de alta / ultima modificacion
SELECT DECODE(pov.level_id,10001,'SITE',10002,'APLIC',10003,'RESP',10004,'USUARIO',10005,'SERVER',10006,'ORG',pov.level_id) nivel,
       pov.level_value,
       pov.profile_option_value valor,
       TO_CHAR(pov.creation_date,'DD/MM/YYYY HH24:MI')    alta,
       pov.created_by,
       cu.user_name creado_por,
       TO_CHAR(pov.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif,
       pov.last_updated_by,
       uu.user_name modificado_por
  FROM fnd_profile_options po, fnd_profile_option_values pov, fnd_user cu, fnd_user uu
 WHERE po.profile_option_name = 'PO_CHECK_OPEN_PERIODS'
   AND pov.application_id    = po.application_id
   AND pov.profile_option_id = po.profile_option_id
   AND cu.user_id (+) = pov.created_by
   AND uu.user_id (+) = pov.last_updated_by;

PROMPT >>> 3. Otros profiles PO% modificados en los ultimos 90 dias
SELECT po.profile_option_name,
       DECODE(pov.level_id,10001,'SITE',10002,'APLIC',10003,'RESP',10004,'USUARIO',10005,'SERVER',10006,'ORG',pov.level_id) nivel,
       pov.level_value,
       SUBSTR(pov.profile_option_value,1,60) valor,
       TO_CHAR(pov.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif,
       uu.user_name modificado_por
  FROM fnd_profile_options po, fnd_profile_option_values pov, fnd_user uu
 WHERE pov.application_id    = po.application_id
   AND pov.profile_option_id = po.profile_option_id
   AND po.application_id     = 201
   AND pov.last_update_date >= SYSDATE - 90
   AND uu.user_id (+) = pov.last_updated_by
 ORDER BY pov.last_update_date DESC;

PROMPT ===== FIN =====
SPOOL OFF
