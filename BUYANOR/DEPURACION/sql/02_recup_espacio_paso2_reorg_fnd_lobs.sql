-- =============================================================================
-- 02_recup_espacio_paso2_reorg_fnd_lobs.sql
-- Recuperacion de espacio - PASO 2: COMPACTAR EL LOB DE APPLSYS.FND_LOBS (SHRINK SPACE)
-- *** MODIFICA LA BASE - SOLO TEST ***
-- LOB BASICFILE en APPS_TS_MEDIA (ASSM AUTO). El shrink es online pero genera redo
-- del orden de lo que mueve: verificar espacio en el destino de archive logs antes de correr.
-- Despues correr paso3_resize para devolver al disco lo liberado en APPS_TS_MEDIA.
-- Conectado como: SYSTEM (o usuario con rol DBA)
-- Salida: D:\soporte_ebs\BUYANOR\DEPURACION\salidas\02_recup_espacio_paso2_reorg_fnd_lobs.txt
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
SPOOL D:\soporte_ebs\BUYANOR\DEPURACION\salidas\02_recup_espacio_paso2_reorg_fnd_lobs.txt

PROMPT >>> 0. Base y hora de inicio (confirmar que es TEST)
SELECT name base, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') inicio FROM v$database;

PROMPT >>> 1. Indices de FND_LOBS (un indice DOMAIN puede impedir el shrink)
SELECT index_name, index_type, ityp_owner, ityp_name, status, domidx_status, domidx_opstatus
FROM dba_indexes
WHERE table_owner = 'APPLSYS' AND table_name = 'FND_LOBS'
ORDER BY index_name;

PROMPT >>> 2. Row movement actual de FND_LOBS
SELECT table_name, row_movement FROM dba_tables WHERE owner = 'APPLSYS' AND table_name = 'FND_LOBS';

PROMPT >>> 3. ANTES: segmento LOB vs datos reales (GB)
SELECT ROUND(s.bytes/1024/1024/1024,2) gb_segmento_lob
FROM dba_lobs l JOIN dba_segments s ON s.owner = l.owner AND s.segment_name = l.segment_name
WHERE l.owner = 'APPLSYS' AND l.table_name = 'FND_LOBS';

SELECT COUNT(*) cant_archivos, ROUND(SUM(DBMS_LOB.GETLENGTH(file_data))/1024/1024/1024,2) gb_datos_reales
FROM applsys.fnd_lobs;

SELECT ROUND(SUM(bytes)/1024/1024/1024,2) gb_libre_apps_ts_media
FROM dba_free_space WHERE tablespace_name = 'APPS_TS_MEDIA';

PROMPT >>> 4. Habilitar row movement
ALTER TABLE applsys.fnd_lobs ENABLE ROW MOVEMENT;
SELECT TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') hora FROM dual;

PROMPT >>> 5. SHRINK SPACE COMPACT del LOB (reacomoda, no baja el HWM, la parte larga)
ALTER TABLE applsys.fnd_lobs MODIFY LOB (file_data) (SHRINK SPACE COMPACT);
SELECT TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') hora_fin_compact FROM dual;

PROMPT >>> 6. SHRINK SPACE del LOB (baja el HWM y libera el espacio al tablespace)
ALTER TABLE applsys.fnd_lobs MODIFY LOB (file_data) (SHRINK SPACE);
SELECT TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') hora_fin_shrink FROM dual;

PROMPT >>> 7. Deshabilitar row movement (valor por defecto en EBS)
ALTER TABLE applsys.fnd_lobs DISABLE ROW MOVEMENT;

PROMPT >>> 8. DESPUES: segmento LOB y libre en APPS_TS_MEDIA (GB)
SELECT ROUND(s.bytes/1024/1024/1024,2) gb_segmento_lob
FROM dba_lobs l JOIN dba_segments s ON s.owner = l.owner AND s.segment_name = l.segment_name
WHERE l.owner = 'APPLSYS' AND l.table_name = 'FND_LOBS';

SELECT ROUND(SUM(bytes)/1024/1024/1024,2) gb_libre_apps_ts_media
FROM dba_free_space WHERE tablespace_name = 'APPS_TS_MEDIA';

PROMPT >>> 9. Indices de FND_LOBS despues (deben seguir VALID)
SELECT index_name, index_type, status, domidx_status, domidx_opstatus
FROM dba_indexes
WHERE table_owner = 'APPLSYS' AND table_name = 'FND_LOBS'
ORDER BY index_name;

SELECT TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fin FROM dual;

PROMPT ===== FIN =====
SPOOL OFF
