-- =====================================================================
-- Diagnóstico error pago Vicentin - PASO 13 (correr en TEST; despues en PROD)
-- Que es XXPAGOS (proceso que ejecutaria el calculo de "Pagar Totalmente"),
-- como se inicializa y que SQL ejecuta. Solo SELECTs.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\diag_error_pago_awt_paso13_xxpagos.txt"

PROMPT >>> 0. Base
SELECT name, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') ahora FROM v$database;

PROMPT >>> 1. Sesion(es) XXPAGOS
SELECT s.sid, s.serial#, s.username, s.status, s.program, s.module, s.action, s.client_info,
       s.client_identifier, s.process, s.machine, TO_CHAR(s.logon_time,'DD/MM/YYYY HH24:MI:SS') logon,
       s.sql_id, s.prev_sql_id
  FROM v$session s
 WHERE UPPER(s.module) LIKE '%XXPAGOS%' OR UPPER(s.program) LIKE '%XXPAGOS%';

PROMPT >>> 2. Ejecutable / programa concurrente XXPAGOS
SELECT e.executable_name, e.execution_file_name, e.execution_method_code, e.application_id, e.last_update_date
  FROM fnd_executables e
 WHERE UPPER(e.executable_name) LIKE '%PAGO%' OR UPPER(e.execution_file_name) LIKE '%XXPAGOS%';

SELECT p.concurrent_program_name, pt.user_concurrent_program_name, p.execution_method_code, p.enabled_flag
  FROM fnd_concurrent_programs p
  JOIN fnd_concurrent_programs_tl pt ON pt.concurrent_program_id = p.concurrent_program_id
                                    AND pt.application_id = p.application_id
                                    AND pt.language = USERENV('LANG')
 WHERE UPPER(p.concurrent_program_name) LIKE '%XXPAGO%' OR UPPER(pt.user_concurrent_program_name) LIKE '%PAGAR TOTAL%';

PROMPT >>> 3. Managers / transaction managers custom (XX) y su estado
SELECT q.concurrent_queue_name, qt.user_concurrent_queue_name, q.manager_type, q.running_processes,
       q.max_processes, q.enabled_flag, q.target_node, q.last_update_date
  FROM fnd_concurrent_queues q
  JOIN fnd_concurrent_queues_tl qt ON qt.concurrent_queue_id = q.concurrent_queue_id
                                  AND qt.application_id = q.application_id
                                  AND qt.language = USERENV('LANG')
 WHERE UPPER(q.concurrent_queue_name) LIKE 'XX%' OR UPPER(qt.user_concurrent_queue_name) LIKE '%PAGO%'
    OR q.manager_type IN ('3','4');

SELECT p.concurrent_queue_id, p.os_process_id, p.oracle_process_id, p.process_status_code,
       TO_CHAR(p.process_start_date,'DD/MM/YYYY HH24:MI:SS') inicio, p.node_name
  FROM fnd_concurrent_processes p
 WHERE p.concurrent_queue_id IN (SELECT concurrent_queue_id FROM fnd_concurrent_queues
                                  WHERE UPPER(concurrent_queue_name) LIKE 'XX%')
   AND p.process_status_code IN ('A','R','P')
 ORDER BY p.process_start_date DESC;

PROMPT >>> 4. SQL que tiene abiertos la sesion XXPAGOS (que ejecuta y como se inicializa)
SELECT DISTINCT oc.sql_id, SUBSTR(oc.sql_text, 1, 60) inicio_sql
  FROM v$open_cursor oc
 WHERE oc.sid IN (SELECT sid FROM v$session
                   WHERE UPPER(module) LIKE '%XXPAGOS%' OR UPPER(program) LIKE '%XXPAGOS%')
 ORDER BY 2;

SELECT DISTINCT q.sql_id, SUBSTR(q.sql_fulltext, 1, 1500) sql_texto
  FROM v$sql q
 WHERE q.sql_id IN (SELECT oc.sql_id FROM v$open_cursor oc
                     WHERE oc.sid IN (SELECT sid FROM v$session
                                       WHERE UPPER(module) LIKE '%XXPAGOS%' OR UPPER(program) LIKE '%XXPAGOS%'))
   AND (UPPER(q.sql_fulltext) LIKE '%BEGIN%' OR UPPER(q.sql_fulltext) LIKE '%XX_AP%'
        OR UPPER(q.sql_fulltext) LIKE '%MO_GLOBAL%' OR UPPER(q.sql_fulltext) LIKE '%FND_GLOBAL%'
        OR UPPER(q.sql_fulltext) LIKE '%CLIENT_INFO%' OR UPPER(q.sql_fulltext) LIKE '%DBMS_PIPE%');

PROMPT >>> 5. Codigo PL/SQL que menciona XXPAGOS, DBMS_PIPE o FND_TRANSACTION (BOLINF/APPS custom)
SELECT owner, name, type, line, TRIM(text) text
  FROM dba_source
 WHERE owner IN ('BOLINF','APPS')
   AND (UPPER(text) LIKE '%XXPAGOS%' OR UPPER(text) LIKE '%DBMS_PIPE%' OR UPPER(text) LIKE '%FND_TRANSACTION%')
   AND (name LIKE 'XX%')
 ORDER BY owner, name, line;

PROMPT >>> 6. Inicializacion de contexto dentro de XX_AP_CALC_AWT_PKG (mo_global / fnd_global / client_info)
SELECT name, type, line, TRIM(text) text
  FROM dba_source
 WHERE owner = 'BOLINF'
   AND name IN ('XX_AP_CALC_AWT_PKG','XX_AP_CH3_UTIL_PK')
   AND (UPPER(text) LIKE '%MO_GLOBAL%' OR UPPER(text) LIKE '%FND_GLOBAL.APPS_INIT%'
        OR UPPER(text) LIKE '%FND_CLIENT_INFO%' OR UPPER(text) LIKE '%DBMS_APPLICATION_INFO%'
        OR UPPER(text) LIKE '%SET_POLICY_CONTEXT%' OR UPPER(text) LIKE '%SET_ORG_CONTEXT%')
 ORDER BY name, type, line;

PROMPT ===== FIN =====
SPOOL OFF
