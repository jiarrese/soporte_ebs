/* =====================================================================
   AUDITORIA - Journal Entries Testing (NIA 240)
   PASO 2a: DATOS MAESTROS Y USUARIOS (comun a Vicentin SAIC, OSL y Renopack)
   Correr primero, con F5 en TOAD (o SQL*Plus).
   Antes de correr crear la carpeta: D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN
   Ledgers: 1001,1002,1003,3001,3002,3003,14217,14219,14220 (primario, AXI y MRC USD de las 3 sociedades)
   Plan de cuentas: 50268 (compartido por todas las sociedades)
   Salidas (texto delimitado por |, UTF-8, con encabezado):
     gl_code_combinations.txt, fnd_flex_values.txt, gl_ledgers.txt,
     gl_period_statuses.txt, gl_apertura_periodos_requests.txt,
     gl_je_sources_tl.txt, gl_je_categories_tl.txt, fnd_user.txt,
     per_all_people_f.txt, per_all_assignments_f.txt,
     fnd_user_resp_groups_direct.txt, control_maestros.txt
   Solo lectura.
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET TERMOUT OFF
SET HEADING OFF
SET PAGESIZE 0
SET NEWPAGE NONE
SET LINESIZE 32767
SET ARRAYSIZE 500
WHENEVER SQLERROR CONTINUE
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN\gl_code_combinations.txt
PROMPT CODE_COMBINATION_ID|CHART_OF_ACCOUNTS_ID|CUENTA|SEGMENT1|SEGMENT2|SEGMENT3|SEGMENT4|SEGMENT5|SEGMENT6|SEGMENT7|SEGMENT8|SEGMENT9|SEGMENT10|ACCOUNT_TYPE|ENABLED_FLAG|SUMMARY_FLAG|DETAIL_POSTING_ALLOWED|START_DATE_ACTIVE|END_DATE_ACTIVE|LAST_UPDATE_DATE|LAST_UPDATED_BY
SELECT gcc.code_combination_id
       || '|' || gcc.chart_of_accounts_id
       || '|' || gcc.segment1||'.'||gcc.segment2||'.'||gcc.segment3||'.'||gcc.segment4||'.'||gcc.segment5||'.'||gcc.segment6
       || '|' || gcc.segment1
       || '|' || gcc.segment2
       || '|' || gcc.segment3
       || '|' || gcc.segment4
       || '|' || gcc.segment5
       || '|' || gcc.segment6
       || '|' || gcc.segment7
       || '|' || gcc.segment8
       || '|' || gcc.segment9
       || '|' || gcc.segment10
       || '|' || gcc.account_type
       || '|' || gcc.enabled_flag
       || '|' || gcc.summary_flag
       || '|' || gcc.detail_posting_allowed_flag
       || '|' || TO_CHAR(gcc.start_date_active,'YYYY-MM-DD')
       || '|' || TO_CHAR(gcc.end_date_active,'YYYY-MM-DD')
       || '|' || TO_CHAR(gcc.last_update_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || gcc.last_updated_by
  FROM gl_code_combinations gcc
 WHERE gcc.chart_of_accounts_id = 50268
 ORDER BY gcc.code_combination_id;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN\fnd_flex_values.txt
PROMPT SEGMENT_NUM|SEGMENT_NAME|APPLICATION_COLUMN_NAME|FLEX_VALUE_SET_ID|FLEX_VALUE_SET_NAME|FLEX_VALUE_ID|FLEX_VALUE|DESCRIPTION|PARENT_FLEX_VALUE_LOW|ENABLED_FLAG|SUMMARY_FLAG|COMPILED_VALUE_ATTRIBUTES|START_DATE_ACTIVE|END_DATE_ACTIVE|CREATION_DATE|LAST_UPDATE_DATE
SELECT s.segment_num
       || '|' || REPLACE(REPLACE(REPLACE(s.segment_name,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || s.application_column_name
       || '|' || vs.flex_value_set_id
       || '|' || vs.flex_value_set_name
       || '|' || v.flex_value_id
       || '|' || v.flex_value
       || '|' || REPLACE(REPLACE(REPLACE(vt.description,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || v.parent_flex_value_low
       || '|' || v.enabled_flag
       || '|' || v.summary_flag
       || '|' || REPLACE(REPLACE(REPLACE(v.compiled_value_attributes,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || TO_CHAR(v.start_date_active,'YYYY-MM-DD')
       || '|' || TO_CHAR(v.end_date_active,'YYYY-MM-DD')
       || '|' || TO_CHAR(v.creation_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || TO_CHAR(v.last_update_date,'YYYY-MM-DD HH24:MI:SS')
  FROM fnd_id_flex_segments s, fnd_flex_value_sets vs, fnd_flex_values v, fnd_flex_values_tl vt
 WHERE s.application_id = 101
   AND s.id_flex_code = 'GL#'
   AND s.id_flex_num = 50268
   AND vs.flex_value_set_id = s.flex_value_set_id
   AND v.flex_value_set_id = s.flex_value_set_id
   AND vt.flex_value_id = v.flex_value_id
   AND vt.language = (SELECT fl.language_code FROM fnd_languages fl WHERE fl.installed_flag = 'B')
 ORDER BY s.segment_num, v.flex_value;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN\gl_ledgers.txt
PROMPT LEDGER_ID|NAME|SHORT_NAME|DESCRIPTION|LEDGER_CATEGORY_CODE|CURRENCY_CODE|PERIOD_SET_NAME|ACCOUNTED_PERIOD_TYPE|CHART_OF_ACCOUNTS_ID|ENABLE_JE_APPROVAL_FLAG|LEGAL_ENTITY|CREATION_DATE|LAST_UPDATE_DATE
SELECT g.ledger_id
       || '|' || REPLACE(REPLACE(REPLACE(g.name,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || REPLACE(REPLACE(REPLACE(g.short_name,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || REPLACE(REPLACE(REPLACE(g.description,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || g.ledger_category_code
       || '|' || g.currency_code
       || '|' || g.period_set_name
       || '|' || g.accounted_period_type
       || '|' || g.chart_of_accounts_id
       || '|' || g.enable_je_approval_flag
       || '|' || REPLACE(REPLACE(REPLACE((SELECT MAX(xep.name || ' - ' || xep.legal_entity_identifier) FROM gl_ledger_config_details gcd, xle_entity_profiles xep WHERE gcd.configuration_id = g.configuration_id AND gcd.object_type_code = 'LEGAL_ENTITY' AND xep.legal_entity_id = gcd.object_id),'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || TO_CHAR(g.creation_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || TO_CHAR(g.last_update_date,'YYYY-MM-DD HH24:MI:SS')
  FROM gl_ledgers g
 WHERE g.ledger_id IN (1001,1002,1003,3001,3002,3003,14217,14219,14220)
 ORDER BY g.ledger_id;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN\gl_period_statuses.txt
PROMPT LEDGER_ID|PERIOD_NAME|PERIOD_YEAR|PERIOD_NUM|START_DATE|END_DATE|ADJUSTMENT_PERIOD_FLAG|CLOSING_STATUS|EFFECTIVE_PERIOD_NUM|CREATION_DATE|CREATED_BY|LAST_UPDATE_DATE|LAST_UPDATED_BY
SELECT ps.ledger_id
       || '|' || ps.period_name
       || '|' || ps.period_year
       || '|' || ps.period_num
       || '|' || TO_CHAR(ps.start_date,'YYYY-MM-DD')
       || '|' || TO_CHAR(ps.end_date,'YYYY-MM-DD')
       || '|' || ps.adjustment_period_flag
       || '|' || ps.closing_status
       || '|' || ps.effective_period_num
       || '|' || TO_CHAR(ps.creation_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || ps.created_by
       || '|' || TO_CHAR(ps.last_update_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || ps.last_updated_by
  FROM gl_period_statuses ps
 WHERE ps.application_id = 101
   AND ps.ledger_id IN (1001,1002,1003,3001,3002,3003,14217,14219,14220)
   AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY')
   AND ps.end_date >= TO_DATE('31/10/2025','DD/MM/YYYY')
 ORDER BY ps.ledger_id, ps.effective_period_num;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN\gl_apertura_periodos_requests.txt
PROMPT REQUEST_ID|PROGRAMA|REQUESTED_BY|USER_NAME|ACTUAL_START_DATE|ACTUAL_COMPLETION_DATE|STATUS_CODE|ARGUMENT_TEXT
SELECT r.request_id
       || '|' || p.concurrent_program_name
       || '|' || r.requested_by
       || '|' || u.user_name
       || '|' || TO_CHAR(r.actual_start_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || TO_CHAR(r.actual_completion_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || r.status_code
       || '|' || REPLACE(REPLACE(REPLACE(r.argument_text,'|','/'),CHR(10),' '),CHR(13),' ')
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p, fnd_user u
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id = r.program_application_id
   AND p.concurrent_program_name = 'GLOOAP'
   AND u.user_id = r.requested_by
 ORDER BY r.actual_start_date;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN\gl_je_sources_tl.txt
PROMPT JE_SOURCE_NAME|USER_JE_SOURCE_NAME|DESCRIPTION|JOURNAL_APPROVAL_FLAG|CREATION_DATE|LAST_UPDATE_DATE
SELECT s.je_source_name
       || '|' || REPLACE(REPLACE(REPLACE(s.user_je_source_name,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || REPLACE(REPLACE(REPLACE(s.description,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || s.journal_approval_flag
       || '|' || TO_CHAR(s.creation_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || TO_CHAR(s.last_update_date,'YYYY-MM-DD HH24:MI:SS')
  FROM gl_je_sources_tl s
 WHERE s.language = (SELECT fl.language_code FROM fnd_languages fl WHERE fl.installed_flag = 'B')
 ORDER BY s.je_source_name;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN\gl_je_categories_tl.txt
PROMPT JE_CATEGORY_NAME|USER_JE_CATEGORY_NAME|DESCRIPTION|CREATION_DATE|LAST_UPDATE_DATE
SELECT c.je_category_name
       || '|' || REPLACE(REPLACE(REPLACE(c.user_je_category_name,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || REPLACE(REPLACE(REPLACE(c.description,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || TO_CHAR(c.creation_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || TO_CHAR(c.last_update_date,'YYYY-MM-DD HH24:MI:SS')
  FROM gl_je_categories_tl c
 WHERE c.language = (SELECT fl.language_code FROM fnd_languages fl WHERE fl.installed_flag = 'B')
 ORDER BY c.je_category_name;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN\fnd_user.txt
PROMPT USER_ID|USER_NAME|DESCRIPTION|EMPLOYEE_ID|EMAIL_ADDRESS|START_DATE|END_DATE|LAST_LOGON_DATE|CREATION_DATE|CREATED_BY|LAST_UPDATE_DATE|LAST_UPDATED_BY
SELECT u.user_id
       || '|' || REPLACE(REPLACE(REPLACE(u.user_name,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || REPLACE(REPLACE(REPLACE(u.description,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || u.employee_id
       || '|' || REPLACE(REPLACE(REPLACE(u.email_address,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || TO_CHAR(u.start_date,'YYYY-MM-DD')
       || '|' || TO_CHAR(u.end_date,'YYYY-MM-DD')
       || '|' || TO_CHAR(u.last_logon_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || TO_CHAR(u.creation_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || u.created_by
       || '|' || TO_CHAR(u.last_update_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || u.last_updated_by
  FROM fnd_user u
 ORDER BY u.user_id;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN\per_all_people_f.txt
PROMPT PERSON_ID|EMPLOYEE_NUMBER|FULL_NAME|CURRENT_EMPLOYEE_FLAG|EFFECTIVE_START_DATE|EFFECTIVE_END_DATE
SELECT p.person_id
       || '|' || p.employee_number
       || '|' || REPLACE(REPLACE(REPLACE(p.full_name,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || p.current_employee_flag
       || '|' || TO_CHAR(p.effective_start_date,'YYYY-MM-DD')
       || '|' || TO_CHAR(p.effective_end_date,'YYYY-MM-DD')
  FROM per_all_people_f p
 WHERE p.person_id IN (SELECT fu.employee_id FROM fnd_user fu WHERE fu.employee_id IS NOT NULL)
   AND p.effective_start_date <= SYSDATE AND NVL(p.effective_end_date, SYSDATE) >= TO_DATE('01/11/2025','DD/MM/YYYY')
 ORDER BY p.person_id, p.effective_start_date;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN\per_all_assignments_f.txt
PROMPT ASSIGNMENT_ID|PERSON_ID|ASSIGNMENT_NUMBER|PRIMARY_FLAG|ASSIGNMENT_TYPE|EFFECTIVE_START_DATE|EFFECTIVE_END_DATE|JOB_ID|PUESTO|POSITION_ID|POSICION|ORGANIZATION_ID|AREA|SUPERVISOR_ID
SELECT a.assignment_id
       || '|' || a.person_id
       || '|' || a.assignment_number
       || '|' || a.primary_flag
       || '|' || a.assignment_type
       || '|' || TO_CHAR(a.effective_start_date,'YYYY-MM-DD')
       || '|' || TO_CHAR(a.effective_end_date,'YYYY-MM-DD')
       || '|' || a.job_id
       || '|' || REPLACE(REPLACE(REPLACE((SELECT j.name FROM per_jobs j WHERE j.job_id = a.job_id),'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || a.position_id
       || '|' || REPLACE(REPLACE(REPLACE((SELECT MAX(pos.name) FROM hr_all_positions_f pos WHERE pos.position_id = a.position_id),'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || a.organization_id
       || '|' || REPLACE(REPLACE(REPLACE((SELECT o.name FROM hr_all_organization_units o WHERE o.organization_id = a.organization_id),'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || a.supervisor_id
  FROM per_all_assignments_f a
 WHERE a.person_id IN (SELECT fu.employee_id FROM fnd_user fu WHERE fu.employee_id IS NOT NULL)
   AND a.effective_start_date <= SYSDATE AND NVL(a.effective_end_date, SYSDATE) >= TO_DATE('01/11/2025','DD/MM/YYYY')
 ORDER BY a.person_id, a.effective_start_date;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN\fnd_user_resp_groups_direct.txt
PROMPT USER_ID|USER_NAME|RESPONSIBILITY_APPLICATION_ID|APLICACION|RESPONSIBILITY_ID|RESPONSIBILITY_KEY|RESPONSIBILITY_NAME|START_DATE|END_DATE|CREATION_DATE|CREATED_BY|LAST_UPDATE_DATE|LAST_UPDATED_BY
SELECT urg.user_id
       || '|' || REPLACE(REPLACE(REPLACE(u.user_name,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || urg.responsibility_application_id
       || '|' || fa.application_short_name
       || '|' || urg.responsibility_id
       || '|' || r.responsibility_key
       || '|' || REPLACE(REPLACE(REPLACE(rt.responsibility_name,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || TO_CHAR(urg.start_date,'YYYY-MM-DD')
       || '|' || TO_CHAR(urg.end_date,'YYYY-MM-DD')
       || '|' || TO_CHAR(urg.creation_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || urg.created_by
       || '|' || TO_CHAR(urg.last_update_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || urg.last_updated_by
  FROM fnd_user_resp_groups_direct urg, fnd_user u, fnd_responsibility r, fnd_responsibility_tl rt, fnd_application fa
 WHERE u.user_id = urg.user_id
   AND r.responsibility_id = urg.responsibility_id
   AND r.application_id = urg.responsibility_application_id
   AND rt.responsibility_id = r.responsibility_id
   AND rt.application_id = r.application_id
   AND rt.language = (SELECT fl.language_code FROM fnd_languages fl WHERE fl.installed_flag = 'B')
   AND fa.application_id = r.application_id
   AND urg.start_date <= SYSDATE AND NVL(urg.end_date, SYSDATE) >= TO_DATE('01/11/2025','DD/MM/YYYY')
 ORDER BY u.user_name, rt.responsibility_name;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN\control_maestros.txt
PROMPT >>> CONTROL MAESTROS
SELECT 'Instancia: ' || name || ' | Fecha extraccion: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') FROM v$database;
SELECT 'EBS release: ' || release_name FROM fnd_product_groups;

PROMPT
PROMPT >>> 1. CANTIDAD DE REGISTROS POR ARCHIVO (sin la linea de encabezado)
SELECT 'gl_code_combinations.txt|' || COUNT(*) FROM gl_code_combinations gcc WHERE gcc.chart_of_accounts_id = 50268;
SELECT 'fnd_flex_values.txt|' || COUNT(*)   FROM fnd_id_flex_segments s, fnd_flex_value_sets vs, fnd_flex_values v, fnd_flex_values_tl vt
 WHERE s.application_id = 101
   AND s.id_flex_code = 'GL#'
   AND s.id_flex_num = 50268
   AND vs.flex_value_set_id = s.flex_value_set_id
   AND v.flex_value_set_id = s.flex_value_set_id
   AND vt.flex_value_id = v.flex_value_id
   AND vt.language = (SELECT fl.language_code FROM fnd_languages fl WHERE fl.installed_flag = 'B');
SELECT 'gl_ledgers.txt|' || COUNT(*) FROM gl_ledgers g WHERE g.ledger_id IN (1001,1002,1003,3001,3002,3003,14217,14219,14220);
SELECT 'gl_period_statuses.txt|' || COUNT(*)   FROM gl_period_statuses ps
 WHERE ps.application_id = 101
   AND ps.ledger_id IN (1001,1002,1003,3001,3002,3003,14217,14219,14220)
   AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY')
   AND ps.end_date >= TO_DATE('31/10/2025','DD/MM/YYYY');
SELECT 'gl_apertura_periodos_requests.txt|' || COUNT(*)   FROM fnd_concurrent_requests r, fnd_concurrent_programs p, fnd_user u
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id = r.program_application_id
   AND p.concurrent_program_name = 'GLOOAP'
   AND u.user_id = r.requested_by;
SELECT 'gl_je_sources_tl.txt|' || COUNT(*) FROM gl_je_sources_tl s WHERE s.language = (SELECT fl.language_code FROM fnd_languages fl WHERE fl.installed_flag = 'B');
SELECT 'gl_je_categories_tl.txt|' || COUNT(*) FROM gl_je_categories_tl c WHERE c.language = (SELECT fl.language_code FROM fnd_languages fl WHERE fl.installed_flag = 'B');
SELECT 'fnd_user.txt|' || COUNT(*) FROM fnd_user u;
SELECT 'per_all_people_f.txt|' || COUNT(*)   FROM per_all_people_f p
 WHERE p.person_id IN (SELECT fu.employee_id FROM fnd_user fu WHERE fu.employee_id IS NOT NULL)
   AND p.effective_start_date <= SYSDATE AND NVL(p.effective_end_date, SYSDATE) >= TO_DATE('01/11/2025','DD/MM/YYYY');
SELECT 'per_all_assignments_f.txt|' || COUNT(*)   FROM per_all_assignments_f a
 WHERE a.person_id IN (SELECT fu.employee_id FROM fnd_user fu WHERE fu.employee_id IS NOT NULL)
   AND a.effective_start_date <= SYSDATE AND NVL(a.effective_end_date, SYSDATE) >= TO_DATE('01/11/2025','DD/MM/YYYY');
SELECT 'fnd_user_resp_groups_direct.txt|' || COUNT(*)   FROM fnd_user_resp_groups_direct urg, fnd_user u, fnd_responsibility r, fnd_responsibility_tl rt, fnd_application fa
 WHERE u.user_id = urg.user_id
   AND r.responsibility_id = urg.responsibility_id
   AND r.application_id = urg.responsibility_application_id
   AND rt.responsibility_id = r.responsibility_id
   AND rt.application_id = r.application_id
   AND rt.language = (SELECT fl.language_code FROM fnd_languages fl WHERE fl.installed_flag = 'B')
   AND fa.application_id = r.application_id
   AND urg.start_date <= SYSDATE AND NVL(urg.end_date, SYSDATE) >= TO_DATE('01/11/2025','DD/MM/YYYY');

PROMPT
PROMPT >>> 2. SEGMENTOS DEL PLAN DE CUENTAS 50268
SELECT s.segment_num || '|' || s.segment_name || '|' || s.application_column_name || '|' || vs.flex_value_set_name
  FROM fnd_id_flex_segments s, fnd_flex_value_sets vs
 WHERE s.application_id = 101 AND s.id_flex_code = 'GL#' AND s.id_flex_num = 50268
   AND vs.flex_value_set_id = s.flex_value_set_id
 ORDER BY s.segment_num;

PROMPT
PROMPT >>> 3. APROBACION DE ASIENTOS (ledger y origenes)
SELECT g.ledger_id || '|' || g.name || '|ENABLE_JE_APPROVAL_FLAG=' || NVL(g.enable_je_approval_flag,'N')
  FROM gl_ledgers g WHERE g.ledger_id IN (1001,1002,1003,3001,3002,3003,14217,14219,14220) ORDER BY g.ledger_id;
SELECT 'Origenes con JOURNAL_APPROVAL_FLAG=Y: ' || COUNT(*) FROM gl_je_sources_tl WHERE language = (SELECT fl.language_code FROM fnd_languages fl WHERE fl.installed_flag = 'B') AND journal_approval_flag = 'Y';

PROMPT
PROMPT >>> 4. EJECUCIONES DE REPORTES DIARIO / LIBRO (para identificar ledger rubricado)
SELECT * FROM (
SELECT TO_CHAR(r.actual_start_date,'YYYY-MM-DD HH24:MI') || '|' || p.concurrent_program_name || '|' || pt.user_concurrent_program_name
       || '|' || u.user_name || '|' || r.argument_text
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, fnd_user u
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id = r.program_application_id
   AND pt.concurrent_program_id = p.concurrent_program_id
   AND pt.application_id = p.application_id
   AND pt.language = (SELECT fl.language_code FROM fnd_languages fl WHERE fl.installed_flag = 'B')
   AND u.user_id = r.requested_by
   AND (UPPER(p.concurrent_program_name) LIKE '%DIARIO%' OR UPPER(pt.user_concurrent_program_name) LIKE '%DIARIO%'
        OR UPPER(pt.user_concurrent_program_name) LIKE '%LIBRO%')
 ORDER BY r.actual_start_date DESC)
 WHERE ROWNUM <= 60;
SELECT 'Retencion requests: request mas antiguo = ' || TO_CHAR(MIN(request_date),'YYYY-MM-DD') FROM fnd_concurrent_requests;

PROMPT ===== FIN =====
SPOOL OFF
