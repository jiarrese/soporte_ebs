-- =============================================================================
-- 07_diag_apps_ts_media.sql
-- Por que no se puede achicar APPS_TS_MEDIA despues del shrink de FND_LOBS (solo lectura)
-- Conectado como: SYSTEM (o usuario con rol DBA)
-- Salida: D:\soporte_ebs\BUYANOR\DEPURACION\salidas\07_diag_apps_ts_media.txt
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
SPOOL D:\soporte_ebs\BUYANOR\DEPURACION\salidas\07_diag_apps_ts_media.txt

PROMPT >>> 1. Distribucion del LOB de FND_LOBS por datafile (MB) - si HASTA_MB es igual al tamano del datafile, el LOB es el que traba el resize
SELECT e.file_id, COUNT(*) cant_extents, ROUND(SUM(e.bytes)/1024/1024) mb_lob,
       ROUND(MIN(e.block_id) * 8192/1024/1024) desde_mb, ROUND(MAX(e.block_id + e.blocks) * 8192/1024/1024) hasta_mb
FROM dba_extents e
JOIN dba_lobs l ON l.owner = e.owner AND l.segment_name = e.segment_name
WHERE l.owner = 'APPLSYS' AND l.table_name = 'FND_LOBS'
GROUP BY e.file_id
ORDER BY e.file_id;

PROMPT >>> 1b. Tamano de cada datafile de APPS_TS_MEDIA (para comparar con HASTA_MB)
SELECT file_id, CEIL(bytes/1024/1024) actual_mb, autoextensible auto_ext
FROM dba_data_files WHERE tablespace_name = 'APPS_TS_MEDIA' ORDER BY file_id;

PROMPT >>> 2. Segmentos en APPS_TS_MEDIA (GB)
SELECT owner, segment_name, segment_type, ROUND(SUM(bytes)/1024/1024/1024,2) gb, COUNT(*) cant_seg
FROM dba_segments
WHERE tablespace_name = 'APPS_TS_MEDIA'
GROUP BY owner, segment_name, segment_type
ORDER BY gb DESC;

PROMPT >>> 3. Por datafile: tamano, libre total y libre al final (MB) - si se traba aca, cortar: lo importante ya salio en 1 y 2
WITH fs AS (
  SELECT /*+ MATERIALIZE */ file_id, block_id, blocks
  FROM dba_free_space WHERE tablespace_name = 'APPS_TS_MEDIA'
), tot AS (
  SELECT file_id, SUM(blocks) libre_blocks, MAX(block_id) max_block FROM fs GROUP BY file_id
), ult AS (
  SELECT fs.file_id, fs.block_id, fs.blocks FROM fs JOIN tot ON tot.file_id = fs.file_id AND tot.max_block = fs.block_id
)
SELECT d.file_id, CEIL(d.bytes/1024/1024) actual_mb,
       ROUND(NVL(t.libre_blocks,0) * 8192/1024/1024) libre_total_mb,
       CASE WHEN u.block_id + u.blocks - 1 >= d.user_blocks THEN ROUND(u.blocks * 8192/1024/1024) ELSE 0 END libre_al_final_mb,
       d.autoextensible auto_ext
FROM dba_data_files d
LEFT JOIN tot t ON t.file_id = d.file_id
LEFT JOIN ult u ON u.file_id = d.file_id
WHERE d.tablespace_name = 'APPS_TS_MEDIA'
ORDER BY libre_total_mb DESC;

PROMPT ===== FIN =====
SPOOL OFF
