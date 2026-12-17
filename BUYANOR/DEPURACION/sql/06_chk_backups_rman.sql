-- =============================================================================
-- 06_chk_backups_rman.sql
-- Historial de backups RMAN: tipo, destino y GB leidos vs escritos (solo lectura)
-- Correr en PRODUCCION. Conectado como: SYSTEM (o usuario con rol DBA)
-- Salida: D:\soporte_ebs\BUYANOR\DEPURACION\salidas\06_chk_backups_rman.txt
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
SPOOL D:\soporte_ebs\BUYANOR\DEPURACION\salidas\06_chk_backups_rman.txt

PROMPT >>> 1. Base
SELECT name base, log_mode, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') hora FROM v$database;

PROMPT >>> 2. Backups de los ultimos 30 dias: tipo, dispositivo, GB leidos vs escritos, duracion
SELECT session_key, input_type, status, output_device_type dispositivo,
       TO_CHAR(start_time,'DD/MM/YYYY HH24:MI') inicio,
       ROUND(elapsed_seconds/3600,2) horas,
       ROUND(input_bytes/1024/1024/1024,1) gb_leidos,
       ROUND(output_bytes/1024/1024/1024,1) gb_escritos,
       ROUND(compression_ratio,2) ratio
FROM v$rman_backup_job_details
WHERE start_time >= SYSDATE - 30
ORDER BY start_time;

PROMPT >>> 3. Tipo de backup de datafiles (BACKUP SET o IMAGE COPY) y nivel incremental
SELECT bs.backup_type, bs.incremental_level, bd.used_change_tracking chg_tracking,
       COUNT(DISTINCT bs.set_stamp) cant_sets,
       ROUND(SUM(bd.datafile_blocks * bd.block_size)/1024/1024/1024,1) gb_datafiles,
       ROUND(SUM(bd.blocks * bd.block_size)/1024/1024/1024,1) gb_bloques_copiados
FROM v$backup_set bs
JOIN v$backup_datafile bd ON bd.set_stamp = bs.set_stamp AND bd.set_count = bs.set_count
WHERE bs.completion_time >= SYSDATE - 30
GROUP BY bs.backup_type, bs.incremental_level, bd.used_change_tracking
ORDER BY bs.incremental_level;

PROMPT >>> 4. Image copies (si hay, copian el archivo completo)
SELECT COUNT(*) cant, ROUND(SUM(blocks * block_size)/1024/1024/1024,1) gb
FROM v$datafile_copy
WHERE completion_time >= SYSDATE - 30 AND deleted = 'NO';

PROMPT >>> 5. Configuracion RMAN no default (canales, compresion, destino)
SELECT name, value FROM v$rman_configuration ORDER BY conf#;

PROMPT >>> 6. Restore points garantizados (desactivan la unused block compression)
SELECT name, guarantee_flashback_database, TO_CHAR(time,'DD/MM/YYYY HH24:MI') creado
FROM v$restore_point;

PROMPT ===== FIN =====
SPOOL OFF
