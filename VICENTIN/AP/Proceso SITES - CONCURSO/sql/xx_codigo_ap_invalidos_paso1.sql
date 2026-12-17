-- ============================================================================
-- Codigo fuente de los packages AP_ INVALIDOS - PASO 1 de 2
-- Lista los packages AP_ con algun objeto INVALID y GENERA el script del paso 2,
-- que vuelca el codigo en archivos de a 4000 lineas (evita "Out of memory").
-- Solo lectura. Ejecutar como script (F5) en TEST. Compatible con Toad y SQL Developer.
-- Salidas: salidas\ap_invalidos_listado.txt  y  sql\xx_codigo_ap_invalidos_paso2.sql (generado)
-- Luego abrir y ejecutar sql\xx_codigo_ap_invalidos_paso2.sql (F5). Codigo en salidas\ap_invalidos\
-- ============================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
SET HEADING ON
SET COLSEP ";"
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\salidas\ap_invalidos_listado.txt"

PROMPT >>> 1) Packages AP_ con algun objeto INVALID (spec y body), estado y lineas
SELECT o.object_name, o.object_type, o.status,
       (SELECT COUNT(*) FROM all_source s WHERE s.owner = o.owner AND s.name = o.object_name AND s.type = o.object_type) lineas,
       TO_CHAR(o.last_ddl_time,'YYYY-MM-DD HH24:MI') last_ddl
  FROM all_objects o
 WHERE o.owner = 'APPS'
   AND o.object_type IN ('PACKAGE','PACKAGE BODY')
   AND o.object_name IN (SELECT i.object_name FROM all_objects i
                          WHERE i.owner = 'APPS' AND i.status = 'INVALID'
                            AND i.object_type IN ('PACKAGE','PACKAGE BODY')
                            AND i.object_name LIKE 'AP\_%' ESCAPE '\')
 ORDER BY o.object_name, o.object_type;

PROMPT ===== FIN =====
SPOOL OFF

-- ---------------------------------------------------------------------------
-- Generacion del paso 2 (un archivo por package/body y por tramo de 4000 lineas)
-- ---------------------------------------------------------------------------
SET HEADING OFF
SET PAGESIZE 0
SET LINESIZE 1000
SET COLSEP ""
SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\sql\xx_codigo_ap_invalidos_paso2.sql"

SELECT 'SET ECHO OFF' FROM dual;
SELECT 'SET FEEDBACK OFF' FROM dual;
SELECT 'SET VERIFY OFF' FROM dual;
SELECT 'SET DEFINE OFF' FROM dual;
SELECT 'SET HEADING OFF' FROM dual;
SELECT 'SET PAGESIZE 0' FROM dual;
SELECT 'SET LINESIZE 4000' FROM dual;
SELECT 'SET TRIMSPOOL ON' FROM dual;
SELECT 'SET TAB OFF' FROM dual;
SELECT 'SET COLSEP ""' FROM dual;
SELECT 'SET TERMOUT OFF' FROM dual;
SELECT 'WHENEVER SQLERROR CONTINUE' FROM dual;

SELECT 'SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\salidas\ap_invalidos\' || x.name
       || CASE x.type WHEN 'PACKAGE' THEN '_spec' ELSE '_body' END
       || '_p' || LPAD(l.n,2,'0') || '.sql"' || CHR(10)
       || 'SELECT CASE WHEN line = 1 THEN ''CREATE OR REPLACE '' END || RTRIM(text, CHR(10)||CHR(13)) FROM all_source'
       || ' WHERE owner = ''APPS'' AND name = ''' || x.name || ''' AND type = ''' || x.type
       || ''' AND line BETWEEN ' || ((l.n-1)*4000+1) || ' AND ' || (l.n*4000) || ' ORDER BY line;' || CHR(10)
       || 'SPOOL OFF'
  FROM (SELECT s.name, s.type, MAX(s.line) ml
          FROM all_source s
         WHERE s.owner = 'APPS' AND s.type IN ('PACKAGE','PACKAGE BODY')
           AND s.name IN (SELECT i.object_name FROM all_objects i
                           WHERE i.owner = 'APPS' AND i.status = 'INVALID'
                             AND i.object_type IN ('PACKAGE','PACKAGE BODY')
                             AND i.object_name LIKE 'AP\_%' ESCAPE '\')
         GROUP BY s.name, s.type) x,
       (SELECT LEVEL n FROM dual CONNECT BY LEVEL <= 60) l
 WHERE l.n <= CEIL(x.ml / 4000)
 ORDER BY x.name, x.type, l.n;

SELECT 'SET TERMOUT ON' FROM dual;
SELECT 'PROMPT ===== FIN =====' FROM dual;

SPOOL OFF
