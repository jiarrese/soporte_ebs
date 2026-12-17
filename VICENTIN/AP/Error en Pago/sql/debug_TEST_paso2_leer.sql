-- =====================================================================
-- DEBUG en TEST (TAAA1I) - PASO 2: LEER (correr despues de reproducir el error)
-- Lee lo que grabaron el debug custom (XX_DEBUG_MESSAGES) y FND log
-- en la ultima hora para el usuario ORACLE. Solo SELECTs.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 4000
SET PAGESIZE 0
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\debug_TEST_paso2_leer.txt"

PROMPT >>> 1. Debug custom (XX_DEBUG_MESSAGES) ultima hora, usuario ORACLE
SELECT TO_CHAR(creation_date,'HH24:MI:SS') || ' | ' || session_id || ' | ' || debug_sequence || ' | ' ||
       module || ' | ' || message
  FROM xx_debug_messages
 WHERE creation_date >= SYSDATE - 1/24
   AND created_by = (SELECT user_id FROM fnd_user WHERE user_name = 'ORACLE')
 ORDER BY session_id, debug_sequence;

PROMPT >>> 2. FND log ultima hora, usuario ORACLE, modulos de retenciones/pagos
SELECT TO_CHAR(timestamp,'HH24:MI:SS') || ' | ' || log_sequence || ' | ' || module || ' | ' ||
       SUBSTR(message_text, 1, 3500)
  FROM fnd_log_messages
 WHERE timestamp >= SYSDATE - 1/24
   AND user_id = (SELECT user_id FROM fnd_user WHERE user_name = 'ORACLE')
   AND (LOWER(module) LIKE '%jl%' OR LOWER(module) LIKE '%awt%' OR LOWER(module) LIKE '%withhold%'
        OR LOWER(module) LIKE 'xx%' OR LOWER(module) LIKE '%ap_utilities%'
        OR LOWER(message_text) LIKE '%withh%' OR LOWER(message_text) LIKE '%amount%')
 ORDER BY log_sequence;

PROMPT >>> 3. FND log ultima hora, usuario ORACLE - conteo por modulo (por si el filtro deja algo afuera)
SELECT module || ' | ' || COUNT(*)
  FROM fnd_log_messages
 WHERE timestamp >= SYSDATE - 1/24
   AND user_id = (SELECT user_id FROM fnd_user WHERE user_name = 'ORACLE')
 GROUP BY module
 ORDER BY COUNT(*) DESC;

PROMPT ===== FIN =====
SPOOL OFF
