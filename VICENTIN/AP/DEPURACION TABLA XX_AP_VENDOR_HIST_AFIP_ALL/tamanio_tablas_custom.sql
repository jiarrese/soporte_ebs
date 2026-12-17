-- Tablas custom (schema BOLINF o nombre XX%) con su tamaño: tabla + índices + LOBs
SET LINESIZE 200
SET PAGESIZE 500
COLUMN owner      FORMAT A12
COLUMN table_name FORMAT A40

WITH seg AS (
  SELECT s.owner, s.segment_name table_name, 'T' tipo, s.bytes
    FROM dba_segments s
   WHERE s.segment_type LIKE 'TABLE%'
  UNION ALL
  SELECT i.table_owner, i.table_name, 'I', s.bytes
    FROM dba_segments s
    JOIN dba_indexes i ON i.owner = s.owner AND i.index_name = s.segment_name
   WHERE s.segment_type LIKE 'INDEX%'
  UNION ALL
  SELECT l.owner, l.table_name, 'L', s.bytes
    FROM dba_segments s
    JOIN dba_lobs l ON l.owner = s.owner AND s.segment_name IN (l.segment_name, l.index_name)
   WHERE s.segment_type LIKE 'LOB%'
)
SELECT seg.owner,
       seg.table_name,
       ROUND(SUM(CASE WHEN tipo = 'T' THEN bytes END)/1024/1024) tabla_mb,
       ROUND(SUM(CASE WHEN tipo = 'I' THEN bytes END)/1024/1024) indices_mb,
       ROUND(SUM(CASE WHEN tipo = 'L' THEN bytes END)/1024/1024) lob_mb,
       ROUND(SUM(bytes)/1024/1024)                               total_mb,
       t.num_rows,
       t.last_analyzed
  FROM seg
  JOIN dba_tables t ON t.owner = seg.owner AND t.table_name = seg.table_name
 WHERE seg.owner = 'BOLINF'
    OR seg.table_name LIKE 'XX%'
 GROUP BY seg.owner, seg.table_name, t.num_rows, t.last_analyzed
 ORDER BY total_mb DESC;
