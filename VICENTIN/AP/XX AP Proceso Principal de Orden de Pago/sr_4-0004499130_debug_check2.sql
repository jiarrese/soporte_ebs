-- =====================================================================
-- SR 4-0004499130 - Donde esta escribiendo el FND Debug Log
-- Solo lectura. Ejecutar con F5 en TOAD (en TEST).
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_debug_check2.txt"

PROMPT >>> 1. Ultimos registros de FND_LOG_MESSAGES (cualquier fecha)
SELECT COUNT(*) total,
       TO_CHAR(MIN(timestamp),'DD/MM/YYYY HH24:MI:SS') primero,
       TO_CHAR(MAX(timestamp),'DD/MM/YYYY HH24:MI:SS') ultimo
  FROM fnd_log_messages;

PROMPT >>> 2. Ultimos 10 mensajes (para ver formato de fecha y usuario)
COLUMN module FORMAT A60
SELECT *
  FROM (SELECT log_sequence, TO_CHAR(timestamp,'DD/MM/YYYY HH24:MI:SS') ts,
               user_id, log_level, module
          FROM fnd_log_messages
         ORDER BY log_sequence DESC)
 WHERE ROWNUM <= 10;

PROMPT >>> 3. Perfiles de archivo de log y otros AFLOG (todos los niveles)
COLUMN perfil  FORMAT A35
COLUMN nivel   FORMAT A6
COLUMN usuario FORMAT A15
COLUMN valor   FORMAT A80
SELECT p.profile_option_name perfil,
       DECODE(v.level_id,10001,'SITE',10002,'APPL',10003,'RESP',10004,'USER',v.level_id) nivel,
       DECODE(v.level_id,10004,(SELECT user_name FROM fnd_user WHERE user_id = v.level_value),
                         TO_CHAR(v.level_value)) usuario,
       v.profile_option_value valor
  FROM fnd_profile_options p, fnd_profile_option_values v
 WHERE (p.profile_option_name LIKE 'AFLOG%' OR p.profile_option_name LIKE 'FND_DEBUG%')
   AND p.profile_option_name NOT IN ('AFLOG_ENABLED','AFLOG_LEVEL','AFLOG_MODULE')
   AND v.profile_option_id = p.profile_option_id
   AND v.application_id    = p.application_id
 ORDER BY p.profile_option_name, v.level_id;

PROMPT >>> 4. Concurrente de purga del log (ultimas corridas)
SELECT r.request_id, p.concurrent_program_name,
       TO_CHAR(r.actual_start_date,'DD/MM/YYYY HH24:MI') inicio, r.status_code
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id        = r.program_application_id
   AND p.concurrent_program_name IN ('FNDLGPRG','FNDOAMLGPRG')
   AND r.actual_start_date >= SYSDATE - 3
 ORDER BY r.actual_start_date DESC;

PROMPT ===== FIN =====
SPOOL OFF
