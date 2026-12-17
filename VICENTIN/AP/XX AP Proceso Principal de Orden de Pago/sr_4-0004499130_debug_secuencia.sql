-- =====================================================================
-- SR 4-0004499130 - Estado de la secuencia FND_LOG_MESSAGES_S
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_debug_secuencia.txt"

PROMPT >>> Base
SELECT SYS_CONTEXT('USERENV','DB_NAME') db, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fecha FROM dual;

PROMPT >>> 1. Secuencia del log
SELECT sequence_owner, sequence_name, min_value, max_value, increment_by,
       cycle_flag, cache_size, last_number
  FROM dba_sequences
 WHERE sequence_name = 'FND_LOG_MESSAGES_S';

PROMPT >>> 2. Tablas del FND log y su volumen
SELECT owner, table_name, num_rows, TO_CHAR(last_analyzed,'DD/MM/YYYY') analizada
  FROM dba_tables
 WHERE table_name IN ('FND_LOG_MESSAGES','FND_LOG_TRANSACTION_CONTEXT',
                      'FND_LOG_EXCEPTIONS','FND_LOG_UNIQUE_EXCEPTIONS',
                      'FND_LOG_METRICS','FND_LOG_ATTACHMENTS');

PROMPT >>> 3. Tamano en MB
SELECT segment_name, ROUND(SUM(bytes)/1024/1024) mb
  FROM dba_segments
 WHERE owner = 'APPLSYS'
   AND segment_name LIKE 'FND_LOG%'
 GROUP BY segment_name
 ORDER BY 2 DESC;

PROMPT ===== FIN =====
SPOOL OFF
