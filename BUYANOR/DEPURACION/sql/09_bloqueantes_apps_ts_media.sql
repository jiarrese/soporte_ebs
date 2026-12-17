-- =============================================================================
-- 09_bloqueantes_apps_ts_media.sql
-- Que segmentos ocupan cada datafile de APPS_TS_MEDIA y hasta donde llegan (solo lectura)
-- Correr DESPUES de 08_gather_fixed_dict_stats.sql (sin esas estadisticas DBA_EXTENTS es muy lenta)
-- Conectado como: SYSTEM (o usuario con rol DBA)
-- Salida: D:\soporte_ebs\BUYANOR\DEPURACION\salidas\09_bloqueantes_apps_ts_media.txt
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
SPOOL D:\soporte_ebs\BUYANOR\DEPURACION\salidas\09_bloqueantes_apps_ts_media.txt

PROMPT >>> 1. Segmentos por datafile, ordenados por hasta donde llegan (el primero de cada archivo es el que traba)
SELECT e.file_id, e.owner, e.segment_name, e.partition_name, e.segment_type,
       COUNT(*) cant_ext, ROUND(SUM(e.bytes)/1024/1024,1) mb,
       ROUND(MAX(e.block_id + e.blocks) * 8192/1024/1024) hasta_mb
FROM dba_extents e
WHERE e.tablespace_name = 'APPS_TS_MEDIA'
GROUP BY e.file_id, e.owner, e.segment_name, e.partition_name, e.segment_type
ORDER BY e.file_id, hasta_mb DESC;

PROMPT >>> 2. Tablas duenias de los LOB e indices de LOB que aparecen arriba
SELECT l.owner, l.table_name, l.column_name, l.segment_name, l.index_name, l.securefile
FROM dba_lobs l
WHERE l.tablespace_name = 'APPS_TS_MEDIA'
ORDER BY l.owner, l.table_name;

PROMPT >>> 3. Indices de dominio sobre tablas de APPS_TS_MEDIA (un MOVE los invalida)
SELECT i.owner, i.index_name, i.table_name, i.ityp_owner, i.ityp_name, i.status, i.domidx_status
FROM dba_indexes i
WHERE i.index_type = 'DOMAIN'
  AND (i.table_owner, i.table_name) IN (SELECT owner, segment_name FROM dba_segments
                                        WHERE tablespace_name = 'APPS_TS_MEDIA' AND segment_type = 'TABLE');

PROMPT ===== FIN =====
SPOOL OFF
