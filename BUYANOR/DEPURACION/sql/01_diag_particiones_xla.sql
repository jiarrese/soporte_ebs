-- =============================================================================
-- 01_diag_particiones_xla.sql
-- Diagnóstico de particionado de las tablas XLA a depurar (solo lectura)
-- Ejecutar con F5 en TOAD. Salida: D:\soporte_ebs\BUYANOR\DEPURACION\salidas\01_diag_particiones_xla.txt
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
SET LONG 200
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\BUYANOR\DEPURACION\salidas\01_diag_particiones_xla.txt

PROMPT >>> 1. Tablas: particionadas o no
SELECT t.table_name, t.partitioned, p.partitioning_type, p.subpartitioning_type, p.partition_count
FROM dba_tables t
LEFT JOIN dba_part_tables p ON p.owner = t.owner AND p.table_name = t.table_name
WHERE t.owner = 'XLA'
  AND t.table_name IN ('XLA_TRANSACTION_ENTITIES','XLA_EVENTS','XLA_AE_HEADERS',
                       'XLA_AE_SEGMENT_VALUES','XLA_AE_LINES','XLA_DISTRIBUTION_LINKS')
ORDER BY t.table_name;

PROMPT >>> 2. Columnas clave de particion
SELECT name table_name, column_name, column_position
FROM dba_part_key_columns
WHERE owner = 'XLA' AND object_type = 'TABLE'
  AND name IN ('XLA_TRANSACTION_ENTITIES','XLA_EVENTS','XLA_AE_HEADERS',
               'XLA_AE_SEGMENT_VALUES','XLA_AE_LINES','XLA_DISTRIBUTION_LINKS')
ORDER BY name, column_position;

PROMPT >>> 3. Particiones con valor (HIGH_VALUE) y tamano en GB
SELECT p.table_name, p.partition_position, p.partition_name, p.high_value,
       ROUND(NVL(s.gb,0),2) gb, p.num_rows
FROM dba_tab_partitions p
LEFT JOIN (SELECT segment_name, partition_name, SUM(bytes)/1024/1024/1024 gb
           FROM dba_segments WHERE owner = 'XLA' GROUP BY segment_name, partition_name) s
       ON s.segment_name = p.table_name AND s.partition_name = p.partition_name
WHERE p.table_owner = 'XLA'
  AND p.table_name IN ('XLA_TRANSACTION_ENTITIES','XLA_EVENTS','XLA_AE_HEADERS',
                       'XLA_AE_SEGMENT_VALUES','XLA_AE_LINES','XLA_DISTRIBUTION_LINKS')
ORDER BY p.table_name, p.partition_position;

PROMPT >>> 4. Indices: particionados, LOCAL o GLOBAL (los GLOBAL quedan UNUSABLE con TRUNCATE PARTITION)
SELECT i.table_name, i.index_name, i.uniqueness, i.partitioned, pi.locality, i.status
FROM dba_indexes i
LEFT JOIN dba_part_indexes pi ON pi.owner = i.owner AND pi.index_name = i.index_name
WHERE i.table_owner = 'XLA'
  AND i.table_name IN ('XLA_TRANSACTION_ENTITIES','XLA_EVENTS','XLA_AE_HEADERS',
                       'XLA_AE_SEGMENT_VALUES','XLA_AE_LINES','XLA_DISTRIBUTION_LINKS')
ORDER BY i.table_name, i.index_name;

PROMPT >>> 5. Aplicaciones (APPLICATION_ID) de referencia
SELECT application_id, application_short_name
FROM fnd_application
WHERE application_id IN (SELECT DISTINCT application_id FROM xla.xla_subledgers)
ORDER BY application_id;

PROMPT ===== FIN =====
SPOOL OFF
