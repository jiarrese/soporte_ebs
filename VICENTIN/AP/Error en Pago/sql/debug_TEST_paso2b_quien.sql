-- =====================================================================
-- DEBUG en TEST - PASO 2b: el paso 2 vino vacio. Ver quien estuvo
-- conectado/probando y si se grabo debug para cualquier usuario.
-- Solo SELECTs. Correr en TEST con F5 en TOAD.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\debug_TEST_paso2b_quien.txt"

PROMPT >>> 1. Hora de la base
SELECT TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') ahora FROM dual;

PROMPT >>> 2. XX_DEBUG_MESSAGES ultimas 2 horas por usuario (cualquier usuario)
SELECT u.user_name, m.created_by, COUNT(*) cant, TO_CHAR(MIN(m.creation_date),'HH24:MI:SS') desde,
       TO_CHAR(MAX(m.creation_date),'HH24:MI:SS') hasta
  FROM xx_debug_messages m
  LEFT JOIN fnd_user u ON u.user_id = m.created_by
 WHERE m.creation_date >= SYSDATE - 2/24
 GROUP BY u.user_name, m.created_by;

PROMPT >>> 3. FND_LOG_MESSAGES ultimas 2 horas por usuario
SELECT u.user_name, l.user_id, COUNT(*) cant, TO_CHAR(MIN(l.timestamp),'HH24:MI:SS') desde,
       TO_CHAR(MAX(l.timestamp),'HH24:MI:SS') hasta
  FROM fnd_log_messages l
  LEFT JOIN fnd_user u ON u.user_id = l.user_id
 WHERE l.timestamp >= SYSDATE - 2/24
 GROUP BY u.user_name, l.user_id;

PROMPT >>> 4. Logins en formularios ultimas 2 horas (quien entro y cuando)
SELECT u.user_name, TO_CHAR(l.start_time,'DD/MM HH24:MI:SS') inicio, TO_CHAR(l.end_time,'DD/MM HH24:MI:SS') fin
  FROM fnd_logins l
  JOIN fnd_user u ON u.user_id = l.user_id
 WHERE l.start_time >= SYSDATE - 2/24
 ORDER BY l.start_time;

PROMPT >>> 5. Sesiones de forms abiertas ahora (usuario EBS, modulo, hora de login)
SELECT s.sid, s.username, s.module, s.action, s.client_identifier, TO_CHAR(s.logon_time,'DD/MM HH24:MI:SS') logon
  FROM v$session s
 WHERE s.module LIKE '%AP%' OR s.module LIKE 'XX%' OR s.client_identifier IS NOT NULL
 ORDER BY s.logon_time DESC;

PROMPT ===== FIN =====
SPOOL OFF
