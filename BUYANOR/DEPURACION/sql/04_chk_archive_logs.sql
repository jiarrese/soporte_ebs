-- =============================================================================
-- 04_chk_archive_logs.sql
-- Verifica modo archive, destino y espacio disponible antes del shrink de FND_LOBS (solo lectura)
-- Conectado como: SYSTEM (o usuario con rol DBA)
-- Salida: D:\soporte_ebs\BUYANOR\DEPURACION\salidas\04_chk_archive_logs.txt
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
SPOOL D:\soporte_ebs\BUYANOR\DEPURACION\salidas\04_chk_archive_logs.txt

PROMPT >>> 1. Base y modo archive (si dice NOARCHIVELOG no hay nada que controlar)
SELECT name base, log_mode, force_logging FROM v$database;

PROMPT >>> 2. Destinos de archive activos
SELECT dest_id, dest_name, status, destination
FROM v$archive_dest
WHERE status <> 'INACTIVE';

PROMPT >>> 3. Fast Recovery Area: limite, usado y libre (GB)
SELECT name destino,
       ROUND(space_limit/1024/1024/1024,2) gb_limite,
       ROUND(space_used/1024/1024/1024,2) gb_usado,
       ROUND(space_reclaimable/1024/1024/1024,2) gb_reclamable,
       ROUND((space_limit - space_used + space_reclaimable)/1024/1024/1024,2) gb_disponible
FROM v$recovery_file_dest;

PROMPT >>> 4. Que ocupa la FRA (%)
SELECT file_type, percent_space_used pct_usado, percent_space_reclaimable pct_reclamable, number_of_files
FROM v$recovery_area_usage
WHERE percent_space_used > 0;

PROMPT >>> 5. Redo generado por dia, ultimos 7 dias (GB) - referencia de lo normal
SELECT TO_CHAR(TRUNC(completion_time),'DD/MM/YYYY') dia,
       COUNT(*) cant_archives,
       ROUND(SUM(blocks * block_size)/1024/1024/1024,2) gb_redo
FROM v$archived_log
WHERE completion_time >= TRUNC(SYSDATE) - 7
  AND dest_id = 1
GROUP BY TRUNC(completion_time)
ORDER BY TRUNC(completion_time);

PROMPT >>> 6. Datos reales a mover en FND_LOBS (GB) - el redo del shrink es de este orden o algo mas
SELECT ROUND(SUM(DBMS_LOB.GETLENGTH(file_data))/1024/1024/1024,2) gb_datos_reales
FROM applsys.fnd_lobs;

PROMPT ===== FIN =====
SPOOL OFF
