-- =====================================================================
-- SR 4-0004499130 - Por que HR_OPERATING_UNITS no devuelve org 83
-- Solo lectura. F5 en TOAD (TEST, APPS).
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
SET LONG 20000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_check_ou.txt"

PROMPT >>> 1. Usuario y responsabilidad usados en el script
SELECT user_id, user_name FROM fnd_user WHERE user_name = 'ORACLE';
COLUMN responsibility_name FORMAT A60
SELECT r.responsibility_id, r.application_id, t.language, t.responsibility_name
  FROM fnd_responsibility r, fnd_responsibility_tl t
 WHERE t.responsibility_id = r.responsibility_id
   AND t.application_id    = r.application_id
   AND UPPER(t.responsibility_name) LIKE '%AP%SUPER%VICENTIN%';
SELECT USERENV('LANG') lang FROM dual;

PROMPT >>> 2. Clasificaciones de la org 83
COLUMN org_information_context FORMAT A35
COLUMN org_information1 FORMAT A25
COLUMN org_information2 FORMAT A10
COLUMN org_information3 FORMAT A15
SELECT org_information_context, org_information1, org_information2, org_information3
  FROM hr_organization_information
 WHERE organization_id = 83
 ORDER BY 1;
SELECT organization_id, business_group_id, date_from, date_to
  FROM hr_all_organization_units WHERE organization_id = 83;

PROMPT >>> 3. Definicion de HR_OPERATING_UNITS
SELECT owner, text FROM dba_views WHERE view_name = 'HR_OPERATING_UNITS' AND owner = 'APPS';

PROMPT >>> 4. Cuantas OU devuelve la vista hoy
SELECT COUNT(*) FROM hr_operating_units;

PROMPT >>> 5. Directory temporal creado (quedo, falta permiso para borrarlo)
SELECT owner, directory_name, directory_path FROM dba_directories WHERE directory_name = 'XX_SR_APPLTMP';

PROMPT ===== FIN =====
SPOOL OFF
