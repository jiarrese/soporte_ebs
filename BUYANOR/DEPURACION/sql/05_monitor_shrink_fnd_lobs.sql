-- =============================================================================
-- 05_monitor_shrink_fnd_lobs.sql
-- Monitoreo del SHRINK de FND_LOBS mientras corre (solo lectura). Correr en OTRA sesion de TOAD.
-- Se puede correr varias veces: comparar entre corridas que avancen los contadores.
-- Conectado como: SYSTEM (o usuario con rol DBA)
-- Salida: D:\soporte_ebs\BUYANOR\DEPURACION\salidas\05_monitor_shrink_fnd_lobs.txt
-- =============================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 250
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\BUYANOR\DEPURACION\salidas\05_monitor_shrink_fnd_lobs.txt

PROMPT >>> 0. Hora
SELECT TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') hora FROM dual;

PROMPT >>> 1. Sesion que ejecuta el shrink: estado, evento de espera y tiempo
SELECT s.sid, s.serial#, s.username, s.status, s.event, s.state, s.seconds_in_wait,
       ROUND(s.last_call_et/60,1) min_ejecutando, s.blocking_session
FROM v$session s
JOIN v$sql q ON q.sql_id = s.sql_id AND q.child_number = s.sql_child_number
WHERE UPPER(q.sql_text) LIKE '%FND_LOBS%SHRINK%'
  AND s.sid <> SYS_CONTEXT('USERENV','SID');

PROMPT >>> 2. Trabajo realizado por esa sesion (debe crecer entre corridas)
SELECT n.name, st.value valor,
       CASE WHEN n.name = 'redo size' THEN ROUND(st.value/1024/1024,1) END redo_mb
FROM v$sesstat st
JOIN v$statname n ON n.statistic# = st.statistic#
JOIN v$session s ON s.sid = st.sid
JOIN v$sql q ON q.sql_id = s.sql_id AND q.child_number = s.sql_child_number
WHERE UPPER(q.sql_text) LIKE '%FND_LOBS%SHRINK%'
  AND s.sid <> SYS_CONTEXT('USERENV','SID')
  AND n.name IN ('redo size','physical reads','db block changes')
ORDER BY n.name;

PROMPT >>> 3. Archives generados en la ultima hora (GB)
SELECT COUNT(*) cant, ROUND(NVL(SUM(blocks*block_size),0)/1024/1024/1024,2) gb
FROM v$archived_log
WHERE completion_time >= SYSDATE - 1/24 AND dest_id = 1;

PROMPT >>> 4. Libre en la FRA (GB)
SELECT ROUND((space_limit - space_used + space_reclaimable)/1024/1024/1024,2) gb_disponible
FROM v$recovery_file_dest;

PROMPT ===== FIN =====
SPOOL OFF
