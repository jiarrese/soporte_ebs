--Fase 1 — Diagnóstico: Estado actual de memoria

-- Parámetros clave de memoria
SELECT name, value, description
FROM   v$parameter
WHERE  name IN (
    'memory_target',
    'memory_max_target',
    'sga_target',
    'sga_max_size',
    'pga_aggregate_target',
    'pga_aggregate_limit',
    'db_cache_size',
    'shared_pool_size',
    'large_pool_size',
    'java_pool_size',
    'streams_pool_size',
    'log_buffer'
)
ORDER BY name;

SELECT component, current_size/1024/1024 AS current_mb,
       min_size/1024/1024 AS min_mb,
       max_size/1024/1024 AS max_mb,
       user_specified_size/1024/1024 AS user_spec_mb,
       granule_size/1024/1024 AS granule_mb
FROM   v$sga_dynamic_components
ORDER BY current_size DESC;

-- RAM asignada a la instancia (suma de SGA + PGA)
SELECT (
    (SELECT SUM(value) FROM v$sga) +
    (SELECT value FROM v$pgastat WHERE name = 'total PGA allocated')
) / 1024 / 1024 AS total_oracle_mb
FROM dual;

-- Versus lo que tiene el sistema operativo:
-- en bash: free -g   ó   cat /proc/meminfo

SELECT 
    ROUND(
        (1 - (phys.value / (cons.value + gets.value))) * 100, 2
    ) AS buffer_cache_hit_pct
FROM v$sysstat phys, v$sysstat cons, v$sysstat gets
WHERE phys.name = 'physical reads'
  AND cons.name = 'db block gets'
  AND gets.name = 'consistent gets';
  
  
SELECT name, value
FROM   v$pgastat
WHERE  name IN (
    'total PGA allocated',
    'total PGA inuse',
    'total PGA used for auto workareas',
    'over allocation count',        -- si > 0, PGA es insuficiente
    'cache hit percentage'          -- meta: > 90%
);


--Fase 2 — Diagnóstico: Top consultas degradadas

SELECT sql_id,
       ROUND(elapsed_time/1000000/executions, 2) AS avg_elapsed_sec,
       executions,
       buffer_gets,
       disk_reads,
       ROUND(disk_reads / NULLIF(buffer_gets,0) * 100, 2) AS disk_read_pct,
       sql_text
FROM   v$sqlstats
WHERE  executions > 0
  AND  elapsed_time/1000000/executions > 1  -- más de 1 segundo promedio
ORDER BY elapsed_time DESC
FETCH FIRST 20 ROWS ONLY;


-- Planes en caché vs historial (requiere AWR/Diagnostics Pack)
SELECT sql_id, plan_hash_value, COUNT(*) AS veces,
       case when ROUND(SUM(executions_total),2) > 0 then ROUND(SUM(elapsed_time_total)/1000000/SUM(executions_total),2)
       else 0 end AS avg_sec
FROM   dba_hist_sqlstat
WHERE  snap_id >= (SELECT MAX(snap_id)-10 FROM dba_hist_snapshot)
GROUP BY sql_id, plan_hash_value
ORDER BY avg_sec DESC
FETCH FIRST 20 ROWS ONLY;


SELECT owner, table_name, num_rows, last_analyzed,
       ROUND((SYSDATE - last_analyzed)) AS dias_sin_analizar
FROM   dba_tables
WHERE  owner IN ('APPS', 'AR', 'AP', 'INV', 'PO', 'WMS', 'BOLINF')
  AND  (last_analyzed IS NULL OR last_analyzed < SYSDATE - 14)
ORDER BY dias_sin_analizar DESC NULLS FIRST
FETCH FIRST 30 ROWS ONLY;


--Acción 1 — Diagnóstico profundo de xxood_gss.worker_task ?? URGENTE

-- Ver qué tablas toca worker_task (buscar full scans en el plan)
SELECT t.sql_id, t.plan_hash_value, t.operation, t.options, 
       t.object_owner, t.object_name, t.cardinality, t.cost,
       t.bytes, t.partition_start, t.partition_stop
FROM   v$sql_plan t
WHERE  t.sql_id IN (
    '3b1fxp6xwrddb','6j8sj15s3twtq','f9c0avapn41d8',
    '35rdcw2fbhk1b','5rw7jf5w8pk7r','fbtsk37yf5cjj',
    'g89v22fx0mtps','aa1xp388xx0nr','5d84vgy3545uu'
)
AND t.operation = 'TABLE ACCESS'
AND t.options   = 'FULL'
ORDER BY t.sql_id, t.id;

-- Ver el texto completo del package (para entender qué hace worker_task)
SELECT text FROM dba_source
WHERE  owner = 'XXOOD'   -- o el owner real
  AND  name  = 'WORKER_TASK'
  AND  type  IN ('PACKAGE BODY','PROCEDURE')
ORDER BY line
FETCH FIRST 100 ROWS ONLY;

-- sql_id: 9dcpz1cqs29mr
-- 99.7% disk reads, SELECT * sin filtro útil
SELECT *  
FROM RA_CUSTOMER_TRX_LINES_ALL  
WHERE LAST_UPDATE_DATE >= to_date('02/10/2023','dd/mm/yyyy')  
AND ORG_ID IN (824)

SELECT operation, options, object_name, cardinality, cost, bytes/1024/1024 AS mb
FROM   v$sql_plan
WHERE  sql_id = '9dcpz1cqs29mr'
ORDER BY id;

-- Verificar si ya existe
SELECT index_name, column_name, column_position
FROM   dba_ind_columns
WHERE  table_name = 'RA_CUSTOMER_TRX_LINES_ALL'
  AND  column_name IN ('ORG_ID','LAST_UPDATE_DATE')
ORDER BY index_name, column_position;


-- Ver si hay múltiples plan_hash_value para el mismo sql_id en AWR
SELECT sql_id, plan_hash_value, 
       MIN(begin_interval_time) AS primera_vez,
       MAX(begin_interval_time) AS ultima_vez,
       ROUND(AVG(elapsed_time_total/NULLIF(executions_total,0))/1000000,2) AS avg_sec
FROM   dba_hist_sqlstat s
JOIN   dba_hist_snapshot sn ON s.snap_id = sn.snap_id
WHERE  sql_id IN ('0wjj7tsfg671q','67suk15hdbwyu')
GROUP BY sql_id, plan_hash_value
ORDER BY sql_id, primera_vez;


-- sql_id: 39c3gyvun83f9 — GATHER_TABLE_STATS con 47% disk reads
-- 61.664 ejecuciones — se está recolectando estadísticas muy frecuentemente

SELECT job_name, enabled, repeat_interval, last_run_duration, state
FROM   dba_scheduler_jobs
WHERE  job_name LIKE '%STAT%' OR job_name LIKE '%GATHER%'
ORDER BY last_run_duration DESC NULLS LAST;


-- ¿Cuánto ayudaría un Buffer Cache más grande?
SELECT size_for_estimate AS cache_mb,
       estd_physical_reads,
       estd_physical_read_factor,
       ROUND((1 - estd_physical_read_factor) * 100, 1) AS mejora_pct
FROM   v$db_cache_advice
ORDER BY size_for_estimate;

-- ¿Qué recomendaría Oracle para SGA total?
SELECT sga_size, sga_size_factor,
       ROUND(estd_db_time/1000000/3600, 2) AS estd_db_time_hrs
FROM   v$sga_target_advice
ORDER BY sga_size;


-- Planes históricos de worker_task en AWR
SELECT p.sql_id, p.plan_hash_value, p.id, p.operation, p.options,
       p.object_owner, p.object_name, p.cardinality, p.cost,
       ROUND(p.bytes/1024/1024,2) AS mb
FROM   dba_hist_sql_plan p
WHERE  p.sql_id IN (
    '3b1fxp6xwrddb','6j8sj15s3twtq','f9c0avapn41d8',
    '35rdcw2fbhk1b','5rw7jf5w8pk7r','fbtsk37yf5cjj',
    'g89v22fx0mtps','aa1xp388xx0nr','5d84vgy3545uu'
)
ORDER BY p.sql_id, p.plan_hash_value, p.id;

SELECT owner, object_name, object_type, status
FROM   dba_objects
WHERE  object_name = 'XXOOD_GSS'
   OR  object_name LIKE '%WORKER_TASK%';
   
   
SELECT ic.index_name, ic.column_name, ic.column_position, i.index_type, i.status
FROM   dba_ind_columns ic
JOIN   dba_indexes i ON i.index_name = ic.index_name AND i.table_owner = ic.table_owner
WHERE  ic.table_name  = 'RA_CUSTOMER_TRX_LINES_ALL'
  AND  ic.table_owner = 'AR'
ORDER BY ic.index_name, ic.column_position;   


SELECT *--sql_fulltext
FROM   v$sqlstats
WHERE  sql_id = '9dcpz1cqs29mr';

-- Si no está en caché:
SELECT *--
FROM   dba_hist_sqltext t
JOIN   dba_hist_sqlstat s USING (sql_id)
WHERE  t.sql_id = '9dcpz1cqs29mr'
FETCH FIRST 1 ROW ONLY;

-- SQLs hijos lanzados desde xxood_gss en AWR
SELECT s.sql_id, s.plan_hash_value,
       ROUND(s.elapsed_time_total/NULLIF(s.executions_total,0)/1000000,2) AS avg_sec,
       s.executions_total,
       t.sql_text
FROM   dba_hist_sqlstat  s
JOIN   dba_hist_snapshot sn ON s.snap_id = sn.snap_id AND s.dbid = sn.dbid
JOIN   dba_hist_sqltext  t  ON t.sql_id  = s.sql_id   AND t.dbid = s.dbid
WHERE  sn.begin_interval_time >= SYSDATE - 7
  AND  s.elapsed_time_total/NULLIF(s.executions_total,0)/1000000 > 60
  AND  t.sql_text NOT LIKE '%worker_task%'
  AND  t.sql_text NOT LIKE '%DBMS_STATS%'
ORDER BY s.elapsed_time_total DESC
FETCH FIRST 30 ROWS ONLY;

SELECT line, text
FROM   dba_source
WHERE  owner       = 'APPS'
  AND  name        = 'XXOOD_GSS'
  AND  type        = 'PACKAGE BODY'
  AND  text        LIKE '%worker_task%'
ORDER BY line
FETCH FIRST 60 ROWS ONLY;

XXOOD_GSS


SELECT COUNT(*), 
       COUNT(DISTINCT org_id),
       MIN(last_update_date),
       MAX(last_update_date)
FROM   ar.ra_customer_trx_lines_all;