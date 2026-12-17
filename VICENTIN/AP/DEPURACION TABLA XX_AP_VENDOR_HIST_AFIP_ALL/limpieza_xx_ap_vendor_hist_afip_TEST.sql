-- =====================================================================
-- Limpieza + compactación BOLINF.XX_AP_VENDOR_HIST_AFIP_ALL  (TEST)
-- Fecha: 06/10/2026
--
-- Se ELIMINA:
--   * ORG_ID = 83 con ATTRIBUTE_CATEGORY = 'RG1394'     (42.924.639)
--   * ORG_ID no en (83, 162, 1839, 2164)                 (12.888.499)
-- Se CONSERVA: 18.987.890 filas
--
-- Método: CTAS de lo que queda + TRUNCATE + INSERT APPEND
-- (reemplaza delete + shrink; el segmento queda compacto)
--
-- Mide tamaño de base / tablespace / tabla ANTES y DESPUÉS y deja
-- todo en un log (spool) en el directorio desde donde se corre.
--
-- ATENCIÓN: sin carga concurrente durante la ejecución.
-- =====================================================================

SET SERVEROUTPUT ON SIZE UNLIMITED
SET TIMING ON
SET LINESIZE 200
SET PAGESIZE 100
COLUMN v_ts NEW_VALUE v_ts NOPRINT
SELECT TO_CHAR(SYSDATE, 'YYYYMMDD_HH24MISS') v_ts FROM dual;
SPOOL depuracion_afip_hist_&v_ts..log
SET SERVEROUTPUT ON

WHENEVER SQLERROR EXIT FAILURE ROLLBACK

-- ---------------------------------------------------------------------
-- PRE) Chequeos con el owner correcto (BOLINF)
-- ---------------------------------------------------------------------
DECLARE
  l_fk   NUMBER;
  l_trg  NUMBER;
BEGIN
  SELECT COUNT(*) INTO l_fk
    FROM dba_constraints c
   WHERE c.constraint_type = 'R'
     AND (c.r_owner, c.r_constraint_name) IN
         (SELECT owner, constraint_name FROM dba_constraints
           WHERE owner = 'BOLINF'
             AND table_name = 'XX_AP_VENDOR_HIST_AFIP_ALL'
             AND constraint_type IN ('P','U'));

  SELECT COUNT(*) INTO l_trg
    FROM dba_triggers
   WHERE table_owner = 'BOLINF'
     AND table_name  = 'XX_AP_VENDOR_HIST_AFIP_ALL'
     AND status      = 'ENABLED';

  DBMS_OUTPUT.put_line('FKs que referencian la tabla: ' || l_fk);
  DBMS_OUTPUT.put_line('Triggers habilitados:        ' || l_trg);

  IF l_fk > 0 THEN
    RAISE_APPLICATION_ERROR(-20000, 'Hay FKs apuntando a la tabla: el TRUNCATE va a fallar.');
  END IF;
  IF l_trg > 0 THEN
    RAISE_APPLICATION_ERROR(-20000, 'Hay triggers habilitados: revisarlos/deshabilitarlos antes.');
  END IF;
END;
/

-- ---------------------------------------------------------------------
-- 0) TAMAÑOS ANTES
-- ---------------------------------------------------------------------
VARIABLE b_db_alloc  NUMBER
VARIABLE b_db_used   NUMBER
VARIABLE b_ts_used   NUMBER
VARIABLE b_seg       NUMBER
VARIABLE v_tbs       VARCHAR2(30)

BEGIN
  SELECT tablespace_name INTO :v_tbs
    FROM dba_tables
   WHERE owner = 'BOLINF' AND table_name = 'XX_AP_VENDOR_HIST_AFIP_ALL';

  SELECT ROUND(SUM(bytes)/1024/1024) INTO :b_db_alloc FROM dba_data_files;
  SELECT ROUND(SUM(bytes)/1024/1024) INTO :b_db_used  FROM dba_segments;
  SELECT ROUND(SUM(bytes)/1024/1024) INTO :b_ts_used
    FROM dba_segments WHERE tablespace_name = :v_tbs;
  SELECT ROUND(SUM(bytes)/1024/1024) INTO :b_seg
    FROM dba_segments
   WHERE owner = 'BOLINF'
     AND segment_name IN ('XX_AP_VENDOR_HIST_AFIP_ALL', 'XX_AP_VENDOR_HIST_AFIP_N1');
END;
/

PROMPT ===== ANTES: base de datos (MB) =====
SELECT ROUND(SUM(bytes)/1024/1024)                     datafiles_mb,
       :b_db_used                                       usado_mb,
       ROUND(SUM(bytes)/1024/1024) - :b_db_used         libre_mb
  FROM dba_data_files;

PROMPT ===== ANTES: tablespace de la tabla (MB) =====
SELECT df.tablespace_name,
       ROUND(df.bytes/1024/1024)                        asignado_mb,
       ROUND(NVL(fs.bytes,0)/1024/1024)                 libre_mb,
       ROUND((df.bytes - NVL(fs.bytes,0))/1024/1024)    usado_mb
  FROM (SELECT tablespace_name, SUM(bytes) bytes FROM dba_data_files  GROUP BY tablespace_name) df
  LEFT JOIN
       (SELECT tablespace_name, SUM(bytes) bytes FROM dba_free_space GROUP BY tablespace_name) fs
    ON fs.tablespace_name = df.tablespace_name
 WHERE df.tablespace_name = :v_tbs;

PROMPT ===== ANTES: segmentos tabla + índice (MB) =====
SELECT segment_name, segment_type, ROUND(bytes/1024/1024) mb
  FROM dba_segments
 WHERE owner = 'BOLINF'
   AND segment_name IN ('XX_AP_VENDOR_HIST_AFIP_ALL', 'XX_AP_VENDOR_HIST_AFIP_N1');

-- Marca de tiempo de inicio (control de inserts concurrentes)
VARIABLE v_inicio VARCHAR2(20)
EXEC :v_inicio := TO_CHAR(SYSDATE, 'DD/MM/YYYY HH24:MI:SS');
PRINT v_inicio

-- ---------------------------------------------------------------------
-- 1) Backup de lo que se conserva
-- ---------------------------------------------------------------------
CREATE TABLE BOLINF.XX_AP_VEND_HIST_KEEP NOLOGGING PARALLEL 8 AS
SELECT /*+ PARALLEL(8) */ *
  FROM BOLINF.XX_AP_VENDOR_HIST_AFIP_ALL
 WHERE (org_id IN (162, 1839, 2164))
    OR (org_id = 83 AND NVL(attribute_category, '#') <> 'RG1394')
    OR  org_id IS NULL;

-- ---------------------------------------------------------------------
-- 2) Validaciones antes del TRUNCATE (aborta si algo no cierra)
-- ---------------------------------------------------------------------
DECLARE
  l_keep  NUMBER;
  l_nuevo NUMBER;
BEGIN
  SELECT COUNT(*) INTO l_keep FROM BOLINF.XX_AP_VEND_HIST_KEEP;
  DBMS_OUTPUT.put_line('Filas en KEEP: ' || l_keep);

  IF l_keep <> 18987890 THEN
    RAISE_APPLICATION_ERROR(-20001, 'KEEP no coincide con lo esperado (18987890): ' || l_keep);
  END IF;

  SELECT COUNT(*) INTO l_nuevo
    FROM BOLINF.XX_AP_VENDOR_HIST_AFIP_ALL
   WHERE creation_date >= TO_DATE(:v_inicio, 'DD/MM/YYYY HH24:MI:SS');

  IF l_nuevo > 0 THEN
    RAISE_APPLICATION_ERROR(-20002, 'Entraron ' || l_nuevo || ' filas nuevas durante el CTAS. NO truncar.');
  END IF;

  DBMS_OUTPUT.put_line('Validaciones OK.');
END;
/

-- ---------------------------------------------------------------------
-- 3) Truncate + carga
-- ---------------------------------------------------------------------
TRUNCATE TABLE BOLINF.XX_AP_VENDOR_HIST_AFIP_ALL;

ALTER INDEX BOLINF.XX_AP_VENDOR_HIST_AFIP_N1 UNUSABLE;
ALTER SESSION SET skip_unusable_indexes = TRUE;
ALTER SESSION ENABLE PARALLEL DML;

INSERT /*+ APPEND PARALLEL(8) */ INTO BOLINF.XX_AP_VENDOR_HIST_AFIP_ALL
SELECT * FROM BOLINF.XX_AP_VEND_HIST_KEEP;
COMMIT;

ALTER INDEX BOLINF.XX_AP_VENDOR_HIST_AFIP_N1 REBUILD PARALLEL 8 NOLOGGING;
ALTER INDEX BOLINF.XX_AP_VENDOR_HIST_AFIP_N1 NOPARALLEL LOGGING;

-- ---------------------------------------------------------------------
-- 4) Validación final
-- ---------------------------------------------------------------------
DECLARE
  l_cnt NUMBER;
BEGIN
  SELECT COUNT(*) INTO l_cnt FROM BOLINF.XX_AP_VENDOR_HIST_AFIP_ALL;
  DBMS_OUTPUT.put_line('Filas finales: ' || l_cnt);
  IF l_cnt <> 18987890 THEN
    RAISE_APPLICATION_ERROR(-20003, 'Conteo final no coincide. KEEP NO se borra.');
  END IF;
END;
/

SELECT index_name, status FROM dba_indexes
 WHERE owner = 'BOLINF' AND index_name = 'XX_AP_VENDOR_HIST_AFIP_N1';   -- VALID

-- ---------------------------------------------------------------------
-- 5) Estadísticas y limpieza
-- ---------------------------------------------------------------------
EXEC FND_STATS.GATHER_TABLE_STATS('BOLINF', 'XX_AP_VENDOR_HIST_AFIP_ALL');

DROP TABLE BOLINF.XX_AP_VEND_HIST_KEEP PURGE;

-- ---------------------------------------------------------------------
-- 6) TAMAÑOS DESPUÉS + RESUMEN
-- ---------------------------------------------------------------------
PROMPT ===== DESPUÉS: segmentos tabla + índice (MB) =====
SELECT segment_name, segment_type, ROUND(bytes/1024/1024) mb
  FROM dba_segments
 WHERE owner = 'BOLINF'
   AND segment_name IN ('XX_AP_VENDOR_HIST_AFIP_ALL', 'XX_AP_VENDOR_HIST_AFIP_N1');

PROMPT ===== RESUMEN ANTES / DESPUÉS (MB) =====
SELECT 'Base - datafiles (asignado)' concepto,
       :b_db_alloc antes,
       (SELECT ROUND(SUM(bytes)/1024/1024) FROM dba_data_files) despues
  FROM dual
UNION ALL
SELECT 'Base - usado (segmentos)', :b_db_used,
       (SELECT ROUND(SUM(bytes)/1024/1024) FROM dba_segments)
  FROM dual
UNION ALL
SELECT 'Tablespace ' || :v_tbs || ' - usado', :b_ts_used,
       (SELECT ROUND(SUM(bytes)/1024/1024) FROM dba_segments WHERE tablespace_name = :v_tbs)
  FROM dual
UNION ALL
SELECT 'Tabla + índice', :b_seg,
       (SELECT ROUND(SUM(bytes)/1024/1024) FROM dba_segments
         WHERE owner = 'BOLINF'
           AND segment_name IN ('XX_AP_VENDOR_HIST_AFIP_ALL', 'XX_AP_VENDOR_HIST_AFIP_N1'))
  FROM dual;

SPOOL OFF

-- =====================================================================
-- 7) OPCIONAL - achicar los datafiles (NO se ejecuta, solo genera)
--
-- El TRUNCATE libera espacio DENTRO del tablespace, pero los datafiles
-- no se achican solos: "Base - datafiles" va a dar igual antes y
-- después. Si se quiere devolver el espacio al disco, este query arma
-- los RESIZE hasta el high water mark de cada datafile del tablespace.
-- Revisar y correr a mano (con el DBA).
-- =====================================================================
/*
SELECT 'ALTER DATABASE DATAFILE ''' || f.file_name || ''' RESIZE '
       || CEIL(NVL(e.hwm, 1) * b.blksize / 1024 / 1024) || 'M;'   cmd,
       ROUND(f.bytes/1024/1024)                                      actual_mb,
       CEIL(NVL(e.hwm, 1) * b.blksize / 1024 / 1024)                 nuevo_mb
  FROM dba_data_files f
  LEFT JOIN (SELECT file_id, MAX(block_id + blocks - 1) hwm
               FROM dba_extents
              WHERE tablespace_name = '&&tablespace'
              GROUP BY file_id) e
    ON e.file_id = f.file_id
 CROSS JOIN (SELECT TO_NUMBER(value) blksize FROM v$parameter WHERE name = 'db_block_size') b
 WHERE f.tablespace_name = '&&tablespace'
   AND CEIL(NVL(e.hwm, 1) * b.blksize / 1024 / 1024) < CEIL(f.bytes / 1024 / 1024);
*/
