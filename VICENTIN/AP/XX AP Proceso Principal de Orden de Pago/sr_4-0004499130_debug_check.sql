-- =====================================================================
-- SR 4-0004499130 - Por que no hay FND Debug Log en la ventana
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_debug_check.txt"

PROMPT >>> Base / hora
SELECT SYS_CONTEXT('USERENV','DB_NAME') db, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fecha FROM dual;

PROMPT >>> 1. Usuario ORACLE
SELECT user_id, user_name, end_date FROM fnd_user WHERE user_name = 'ORACLE';

PROMPT >>> 2. Valores de los perfiles FND debug (todos los niveles)
COLUMN perfil   FORMAT A30
COLUMN nivel    FORMAT A10
COLUMN valor    FORMAT A30
COLUMN usuario  FORMAT A20
SELECT p.profile_option_name perfil,
       DECODE(v.level_id,10001,'SITE',10002,'APPL',10003,'RESP',10004,'USER',v.level_id) nivel,
       DECODE(v.level_id,10004,(SELECT user_name FROM fnd_user WHERE user_id = v.level_value),
                         TO_CHAR(v.level_value)) usuario,
       v.profile_option_value valor,
       TO_CHAR(v.last_update_date,'DD/MM/YYYY HH24:MI:SS') modif
  FROM fnd_profile_options p, fnd_profile_option_values v
 WHERE p.profile_option_name IN ('AFLOG_ENABLED','AFLOG_LEVEL','AFLOG_MODULE')
   AND v.profile_option_id = p.profile_option_id
   AND v.application_id    = p.application_id
 ORDER BY p.profile_option_name, v.level_id;

PROMPT >>> 3. Mensajes de log de hoy por usuario (cualquier usuario)
SELECT u.user_name, COUNT(*) msgs,
       TO_CHAR(MIN(m.timestamp),'HH24:MI:SS') desde,
       TO_CHAR(MAX(m.timestamp),'HH24:MI:SS') hasta
  FROM fnd_log_messages m, fnd_user u
 WHERE m.timestamp >= TRUNC(SYSDATE)
   AND u.user_id(+) = m.user_id
 GROUP BY u.user_name
 ORDER BY 2 DESC;

PROMPT >>> 4. Sesiones EBS del usuario ORACLE hoy (hora de login)
SELECT l.login_id, TO_CHAR(l.start_time,'DD/MM/YYYY HH24:MI:SS') inicio,
       TO_CHAR(l.end_time,'DD/MM/YYYY HH24:MI:SS') fin, l.login_type
  FROM fnd_logins l, fnd_user u
 WHERE u.user_name = 'ORACLE'
   AND l.user_id   = u.user_id
   AND l.start_time >= TRUNC(SYSDATE)
 ORDER BY l.start_time;

PROMPT ===== FIN =====
SPOOL OFF
