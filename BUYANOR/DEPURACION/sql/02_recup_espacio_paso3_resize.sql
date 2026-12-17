-- =============================================================================
-- 02_recup_espacio_paso3_resize.sql
-- Recuperacion de espacio post depuracion - PASO 3: RESIZE DE DATAFILES
-- Requiere haber corrido antes paso1_diag y paso2_reorg (el resize recupera lo que el reorg deja libre)
-- Conectado como: SYSTEM (o usuario con rol DBA)
--
-- MODO DE USO:
--   Bloque 1 siempre lista los datafiles a achicar, el ALTER y lo que libera (simulacion).
--   Bloque 2 ejecuta los RESIZE solo si v_ejecutar = 'Y' (default 'N': no hace nada).
--   Bloque 3 muestra el tamano real despues; si algun datafile no bajo, su resize fallo (ORA-03297).
-- (No usa DBMS_OUTPUT: TOAD no lo vuelca al SPOOL)
-- HWM calculado por espacio libre al final de cada datafile (DBA_FREE_SPACE, sin DBA_EXTENTS).
-- Cada datafile se achica al HWM + 512 MB (redondeado a 100 MB) y solo si libera 1024 MB o mas.
-- Si un resize falla (ORA-03297) sigue con el resto.
-- Despues volver a correr el paso1 para ver el resultado.
-- Salida: D:\soporte_ebs\BUYANOR\DEPURACION\salidas\02_recup_espacio_paso3_resize.txt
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
SPOOL D:\soporte_ebs\BUYANOR\DEPURACION\salidas\02_recup_espacio_paso3_resize.txt

PROMPT >>> 1. Datafiles a achicar (simulacion)
SELECT x.tablespace_name, x.file_name, x.actual_mb,
       CEIL((x.hwm_mb + 512) / 100) * 100 nuevo_mb,
       x.actual_mb - CEIL((x.hwm_mb + 512) / 100) * 100 libera_mb,
       'ALTER DATABASE DATAFILE ''' || x.file_name || ''' RESIZE ' || (CEIL((x.hwm_mb + 512) / 100) * 100) || 'M' comando
FROM (
  WITH ts AS (
    SELECT DISTINCT s.tablespace_name
    FROM dba_segments s
    WHERE (s.owner = 'XLA' AND s.segment_name LIKE 'XLA%')
       OR  s.owner = 'BOLINF'
       OR  s.segment_name LIKE 'XLA\_GLT%' ESCAPE '\'
       OR (s.owner = 'APPLSYS' AND s.segment_name IN (
             SELECT table_name FROM dba_tables WHERE owner = 'APPLSYS'
              AND table_name IN ('FND_LOBS','FND_CONCURRENT_REQUESTS','FND_CONCURRENT_PROCESSES',
                                 'FND_RUN_REQUESTS','FND_CONC_REQUEST_ARGUMENTS')
             UNION SELECT segment_name FROM dba_lobs WHERE owner = 'APPLSYS' AND table_name = 'FND_LOBS'
             UNION SELECT index_name   FROM dba_lobs WHERE owner = 'APPLSYS' AND table_name = 'FND_LOBS'
             UNION SELECT index_name   FROM dba_indexes WHERE table_owner = 'APPLSYS'
              AND table_name IN ('FND_LOBS','FND_CONCURRENT_REQUESTS','FND_CONCURRENT_PROCESSES',
                                 'FND_RUN_REQUESTS','FND_CONC_REQUEST_ARGUMENTS')))
    UNION SELECT ts_name FROM dba_recyclebin
          WHERE owner IN ('XLA','BOLINF','GL','APPS') OR original_name LIKE 'XLA\_GLT%' ESCAPE '\'
    UNION SELECT 'INTFD' FROM dual
    UNION SELECT 'INTFX' FROM dual
  ), tsp AS (
    SELECT t.tablespace_name FROM dba_tablespaces t
    WHERE t.contents = 'PERMANENT' AND t.tablespace_name IN (SELECT tablespace_name FROM ts)
  )
  , ult AS (
    SELECT fs.file_id, fs.block_id, fs.blocks,
           ROW_NUMBER() OVER (PARTITION BY fs.file_id ORDER BY fs.block_id DESC) rn
    FROM dba_free_space fs
    WHERE fs.tablespace_name IN (SELECT tablespace_name FROM tsp)
  )
  SELECT d.tablespace_name, d.file_name,
         CEIL(d.bytes/1024/1024) actual_mb,
         CASE WHEN u.block_id + u.blocks - 1 >= d.user_blocks
              THEN CEIL((u.block_id - 1) * t.block_size/1024/1024)
              ELSE CEIL(d.bytes/1024/1024) END hwm_mb
  FROM dba_data_files d
  JOIN dba_tablespaces t ON t.tablespace_name = d.tablespace_name
  LEFT JOIN ult u ON u.file_id = d.file_id AND u.rn = 1
  WHERE d.tablespace_name IN (SELECT tablespace_name FROM tsp)
) x
WHERE x.actual_mb - CEIL((x.hwm_mb + 512) / 100) * 100 >= 1024
ORDER BY x.tablespace_name, libera_mb DESC;

PROMPT >>> 1b. Total a liberar por tablespace (GB)
SELECT y.tablespace_name, COUNT(*) cant_datafiles, ROUND(SUM(y.libera_mb)/1024,2) gb_a_liberar
FROM (
  SELECT x.tablespace_name, x.file_name, x.actual_mb,
         CEIL((x.hwm_mb + 512) / 100) * 100 nuevo_mb,
         x.actual_mb - CEIL((x.hwm_mb + 512) / 100) * 100 libera_mb,
         'ALTER DATABASE DATAFILE ''' || x.file_name || ''' RESIZE ' || (CEIL((x.hwm_mb + 512) / 100) * 100) || 'M' comando
  FROM (
    WITH ts AS (
      SELECT DISTINCT s.tablespace_name
      FROM dba_segments s
      WHERE (s.owner = 'XLA' AND s.segment_name LIKE 'XLA%')
         OR  s.owner = 'BOLINF'
         OR  s.segment_name LIKE 'XLA\_GLT%' ESCAPE '\'
         OR (s.owner = 'APPLSYS' AND s.segment_name IN (
               SELECT table_name FROM dba_tables WHERE owner = 'APPLSYS'
                AND table_name IN ('FND_LOBS','FND_CONCURRENT_REQUESTS','FND_CONCURRENT_PROCESSES',
                                   'FND_RUN_REQUESTS','FND_CONC_REQUEST_ARGUMENTS')
               UNION SELECT segment_name FROM dba_lobs WHERE owner = 'APPLSYS' AND table_name = 'FND_LOBS'
               UNION SELECT index_name   FROM dba_lobs WHERE owner = 'APPLSYS' AND table_name = 'FND_LOBS'
               UNION SELECT index_name   FROM dba_indexes WHERE table_owner = 'APPLSYS'
                AND table_name IN ('FND_LOBS','FND_CONCURRENT_REQUESTS','FND_CONCURRENT_PROCESSES',
                                   'FND_RUN_REQUESTS','FND_CONC_REQUEST_ARGUMENTS')))
      UNION SELECT ts_name FROM dba_recyclebin
            WHERE owner IN ('XLA','BOLINF','GL','APPS') OR original_name LIKE 'XLA\_GLT%' ESCAPE '\'
      UNION SELECT 'INTFD' FROM dual
      UNION SELECT 'INTFX' FROM dual
    ), tsp AS (
      SELECT t.tablespace_name FROM dba_tablespaces t
      WHERE t.contents = 'PERMANENT' AND t.tablespace_name IN (SELECT tablespace_name FROM ts)
    )
    , ult AS (
      SELECT fs.file_id, fs.block_id, fs.blocks,
             ROW_NUMBER() OVER (PARTITION BY fs.file_id ORDER BY fs.block_id DESC) rn
      FROM dba_free_space fs
      WHERE fs.tablespace_name IN (SELECT tablespace_name FROM tsp)
    )
    SELECT d.tablespace_name, d.file_name,
           CEIL(d.bytes/1024/1024) actual_mb,
           CASE WHEN u.block_id + u.blocks - 1 >= d.user_blocks
                THEN CEIL((u.block_id - 1) * t.block_size/1024/1024)
                ELSE CEIL(d.bytes/1024/1024) END hwm_mb
    FROM dba_data_files d
    JOIN dba_tablespaces t ON t.tablespace_name = d.tablespace_name
    LEFT JOIN ult u ON u.file_id = d.file_id AND u.rn = 1
    WHERE d.tablespace_name IN (SELECT tablespace_name FROM tsp)
  ) x
  WHERE x.actual_mb - CEIL((x.hwm_mb + 512) / 100) * 100 >= 1024
) y
GROUP BY ROLLUP(y.tablespace_name)
ORDER BY y.tablespace_name;

PROMPT >>> 2. Ejecucion (solo si v_ejecutar = 'Y')
DECLARE
  v_ejecutar VARCHAR2(1) := 'Y';   -- <<< cambiar a 'Y' para ejecutar
BEGIN
  IF v_ejecutar = 'Y' THEN
    FOR r IN (
      SELECT x.tablespace_name, x.file_name, x.actual_mb,
             CEIL((x.hwm_mb + 512) / 100) * 100 nuevo_mb,
             x.actual_mb - CEIL((x.hwm_mb + 512) / 100) * 100 libera_mb,
             'ALTER DATABASE DATAFILE ''' || x.file_name || ''' RESIZE ' || (CEIL((x.hwm_mb + 512) / 100) * 100) || 'M' comando
      FROM (
        WITH ts AS (
          SELECT DISTINCT s.tablespace_name
          FROM dba_segments s
          WHERE (s.owner = 'XLA' AND s.segment_name LIKE 'XLA%')
             OR  s.owner = 'BOLINF'
             OR  s.segment_name LIKE 'XLA\_GLT%' ESCAPE '\'
             OR (s.owner = 'APPLSYS' AND s.segment_name IN (
                   SELECT table_name FROM dba_tables WHERE owner = 'APPLSYS'
                    AND table_name IN ('FND_LOBS','FND_CONCURRENT_REQUESTS','FND_CONCURRENT_PROCESSES',
                                       'FND_RUN_REQUESTS','FND_CONC_REQUEST_ARGUMENTS')
                   UNION SELECT segment_name FROM dba_lobs WHERE owner = 'APPLSYS' AND table_name = 'FND_LOBS'
                   UNION SELECT index_name   FROM dba_lobs WHERE owner = 'APPLSYS' AND table_name = 'FND_LOBS'
                   UNION SELECT index_name   FROM dba_indexes WHERE table_owner = 'APPLSYS'
                    AND table_name IN ('FND_LOBS','FND_CONCURRENT_REQUESTS','FND_CONCURRENT_PROCESSES',
                                       'FND_RUN_REQUESTS','FND_CONC_REQUEST_ARGUMENTS')))
          UNION SELECT ts_name FROM dba_recyclebin
                WHERE owner IN ('XLA','BOLINF','GL','APPS') OR original_name LIKE 'XLA\_GLT%' ESCAPE '\'
          UNION SELECT 'INTFD' FROM dual
          UNION SELECT 'INTFX' FROM dual
        ), tsp AS (
          SELECT t.tablespace_name FROM dba_tablespaces t
          WHERE t.contents = 'PERMANENT' AND t.tablespace_name IN (SELECT tablespace_name FROM ts)
        )
        , ult AS (
          SELECT fs.file_id, fs.block_id, fs.blocks,
                 ROW_NUMBER() OVER (PARTITION BY fs.file_id ORDER BY fs.block_id DESC) rn
          FROM dba_free_space fs
          WHERE fs.tablespace_name IN (SELECT tablespace_name FROM tsp)
        )
        SELECT d.tablespace_name, d.file_name,
               CEIL(d.bytes/1024/1024) actual_mb,
               CASE WHEN u.block_id + u.blocks - 1 >= d.user_blocks
                    THEN CEIL((u.block_id - 1) * t.block_size/1024/1024)
                    ELSE CEIL(d.bytes/1024/1024) END hwm_mb
        FROM dba_data_files d
        JOIN dba_tablespaces t ON t.tablespace_name = d.tablespace_name
        LEFT JOIN ult u ON u.file_id = d.file_id AND u.rn = 1
        WHERE d.tablespace_name IN (SELECT tablespace_name FROM tsp)
      ) x
      WHERE x.actual_mb - CEIL((x.hwm_mb + 512) / 100) * 100 >= 1024
    ) LOOP
      BEGIN
        EXECUTE IMMEDIATE r.comando;
      EXCEPTION WHEN OTHERS THEN NULL;  -- ORA-03297 u otro: se ve en el bloque 3
      END;
    END LOOP;
  END IF;
END;
/

PROMPT >>> 3. Tamano actual por tablespace despues de la ejecucion (GB)
SELECT tablespace_name, COUNT(*) cant_datafiles, ROUND(SUM(bytes)/1024/1024/1024,2) gb_asignado
FROM dba_data_files
WHERE tablespace_name IN ('APPS_TS_TX_DATA','APPS_TS_TX_IDX','APPS_TS_MEDIA','INTFD','APPS_TS_INTERFACE',
                          'INTFX','APPS_TS_SUMMARY','APPS_TS_NOLOGGING','APPS_TS_SEED')
GROUP BY ROLLUP(tablespace_name)
ORDER BY tablespace_name;

PROMPT ===== FIN =====
SPOOL OFF
