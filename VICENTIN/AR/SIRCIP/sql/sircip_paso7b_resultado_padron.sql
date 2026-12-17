/* =====================================================================
   SIRCIP - Vicentin - PASO 7b: Resultado de la ultima corrida del concurrente
   XX AR SIRCIP Proceso de Padron (carga del archivo + proceso). Solo SELECT.
   ===================================================================== */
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso7b_resultado_padron.txt

PROMPT >>> 1. Ultimas ejecuciones del concurrente
SELECT * FROM (
SELECT r.request_id, r.actual_start_date, r.actual_completion_date, r.phase_code, r.status_code,
       SUBSTR(r.argument_text, 1, 200) argumentos, SUBSTR(r.completion_text, 1, 300) resultado
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id = r.program_application_id
   AND p.concurrent_program_name = 'XXARSIRCIPPAD'
 ORDER BY r.request_id DESC) WHERE ROWNUM <= 5;

PROMPT >>> 2. Padron cargado por periodo / request
SELECT periodo, request_id, archivo, COUNT(*) registros, MIN(creation_date) cargado
  FROM bolinf.xx_sircip_padron GROUP BY periodo, request_id, archivo ORDER BY periodo, request_id;

PROMPT >>> 3. Distribucion por letra y alicuota (202610)
SELECT letra, porcentaje, COUNT(*) cuits FROM bolinf.xx_sircip_padron_v
 WHERE periodo = '202610' GROUP BY letra, porcentaje ORDER BY letra;

PROMPT >>> 4. Log de la ultima corrida: resumen por proceso / nivel / accion
SELECT l.proceso, l.nivel, l.accion, COUNT(*) cantidad
  FROM bolinf.xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(r.request_id) FROM fnd_concurrent_requests r, fnd_concurrent_programs p
                        WHERE p.concurrent_program_id = r.concurrent_program_id
                          AND p.application_id = r.program_application_id
                          AND p.concurrent_program_name = 'XXARSIRCIPPAD')
 GROUP BY l.proceso, l.nivel, l.accion ORDER BY 1, 2, 3;

PROMPT >>> 5. Log de la ultima corrida: errores y advertencias (primeros 200)
SELECT * FROM (
SELECT l.proceso, l.nivel, l.accion, l.cuit, l.address_id, l.jurisdiccion, l.tax_code, SUBSTR(l.mensaje, 1, 300) mensaje
  FROM bolinf.xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(r.request_id) FROM fnd_concurrent_requests r, fnd_concurrent_programs p
                        WHERE p.concurrent_program_id = r.concurrent_program_id
                          AND p.application_id = r.program_application_id
                          AND p.concurrent_program_name = 'XXARSIRCIPPAD')
   AND l.nivel <> 'INFO'
 ORDER BY l.log_id) WHERE ROWNUM <= 200;

PROMPT ===== FIN =====
SPOOL OFF
