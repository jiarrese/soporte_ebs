-- diag_lentitud_detalle_aplic.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Diagnostico de la consulta lenta de XX_AR_TRX_RECEIPTS_TO_APPLY_V al marcar una transaccion. Correr MIENTRAS el form esta esperando.
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
SET LONG 200000
SET LONGCHUNKSIZE 200000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\diag_lentitud_detalle_aplic.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Sesiones con SQL sobre XX_AR_TRX_RECEIPTS_TO_APPLY_V en curso
SELECT s.inst_id, s.sid, s.serial#, s.username, s.module, s.action, s.status, s.sql_id, s.last_call_et seg_en_llamada, s.event
FROM   gv$session s, gv$sql q
WHERE  q.inst_id = s.inst_id AND q.sql_id = s.sql_id AND q.child_number = s.sql_child_number
AND    UPPER(q.sql_text) LIKE '%XX_AR_TRX_RECEIPTS_TO_APPLY_V%';

PROMPT >>> 2. Texto completo de los SQL sobre la vista (incluye WHERE con binds) y tiempos
SELECT q.inst_id, q.sql_id, q.child_number, q.plan_hash_value, q.executions, ROUND(q.elapsed_time/1e6,1) seg_total,
       q.buffer_gets, TO_CHAR(q.last_active_time,'DD/MM HH24:MI:SS') ultimo, q.sql_fulltext
FROM   gv$sql q
WHERE  UPPER(q.sql_text) LIKE '%XX_AR_TRX_RECEIPTS_TO_APPLY_V%'
AND    UPPER(q.sql_text) NOT LIKE '%GV$SQL%';

PROMPT >>> 3. Valores de binds capturados
SELECT b.inst_id, b.sql_id, b.name, b.position, b.value_string
FROM   gv$sql_bind_capture b
WHERE  b.sql_id IN (SELECT q.sql_id FROM gv$sql q
                    WHERE UPPER(q.sql_text) LIKE '%XX_AR_TRX_RECEIPTS_TO_APPLY_V%'
                    AND   UPPER(q.sql_text) NOT LIKE '%GV$SQL%')
ORDER  BY b.sql_id, b.position;

PROMPT >>> 4. Texto de la vista XX_AR_TRX_RECEIPTS_TO_APPLY_V
SELECT owner, view_name, text FROM dba_views WHERE view_name = 'XX_AR_TRX_RECEIPTS_TO_APPLY_V';

PROMPT >>> 5. Estadisticas de las tablas principales
SELECT owner, table_name, num_rows, TO_CHAR(last_analyzed,'DD/MM/YYYY') last_analyzed, stale_stats
FROM   dba_tab_statistics
WHERE  table_name IN ('AR_RECEIVABLE_APPLICATIONS_ALL','AR_CASH_RECEIPTS_ALL','AR_CASH_RECEIPT_HISTORY_ALL','AR_BATCHES_ALL','AR_PAYMENT_SCHEDULES_ALL')
AND    partition_name IS NULL;

PROMPT >>> 6. Indices de AR_RECEIVABLE_APPLICATIONS_ALL
SELECT index_owner, index_name, column_position, column_name
FROM   dba_ind_columns
WHERE  table_name = 'AR_RECEIVABLE_APPLICATIONS_ALL'
ORDER  BY index_name, column_position;

PROMPT ===== FIN =====
SPOOL OFF
