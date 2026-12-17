/* SIRCIP - VICENTIN - PASO 42c: control rapido - version del paquete compilado y ultima corrida. Solo SELECT.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso42c_check.txt */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso42c_check.txt

PROMPT >>> 1. Paquete compilado: tiene la Regla 1 y el log de SIN_CAMBIO (esperado 1 y 1)
SELECT TO_CHAR(o.last_ddl_time, 'DD/MM HH24:MI:SS') compilado,
       (SELECT COUNT(*) FROM dba_source WHERE owner = 'APPS' AND name = 'XX_SIRCIP_PKG' AND type = 'PACKAGE BODY'
         AND text LIKE '%n_fuera_adh := n_fuera_adh + 1%') regla1,
       (SELECT COUNT(*) FROM dba_source WHERE owner = 'APPS' AND name = 'XX_SIRCIP_PKG' AND type = 'PACKAGE BODY'
         AND text LIKE '%''SIN_CAMBIO'', ''Excepcion del periodo%') log_sin_cambio
  FROM dba_objects o WHERE o.owner = 'APPS' AND o.object_name = 'XX_SIRCIP_PKG' AND o.object_type = 'PACKAGE BODY';

PROMPT >>> 2. Ultimas 3 corridas del proceso
SELECT * FROM (
SELECT r.request_id, TO_CHAR(r.actual_start_date, 'DD/MM HH24:MI:SS') inicio, TO_CHAR(r.actual_completion_date, 'DD/MM HH24:MI:SS') fin,
       r.status_code, r.argument_text
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p
 WHERE p.concurrent_program_name = 'XXARSIRCIPPAD'
   AND r.concurrent_program_id = p.concurrent_program_id AND r.program_application_id = p.application_id
 ORDER BY r.request_id DESC) WHERE ROWNUM <= 3;

PROMPT >>> 3. Log por request (ultimas 3) y accion
SELECT l.request_id, l.accion, COUNT(*) filas
  FROM xx_sircip_log l
 WHERE l.request_id IN (SELECT request_id FROM (SELECT DISTINCT request_id FROM xx_sircip_log WHERE proceso = 'PADRON' ORDER BY 1 DESC) WHERE ROWNUM <= 3)
 GROUP BY l.request_id, l.accion ORDER BY 1 DESC, 2;

PROMPT ===== FIN =====
SPOOL OFF
