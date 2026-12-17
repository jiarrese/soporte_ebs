-- ============================================================================
-- Codigo estandar de AP - PASO 1 de 2
-- Lista los packages estandar de AP (y relacionados con el import de facturas), indica si el
-- codigo esta ENCRIPTADO (wrapped) y GENERA el script del paso 2 que vuelca el codigo fuente.
-- Solo lectura. Ejecutar como script (F5) en TEST. Compatible con Toad y SQL Developer.
-- Salidas: salidas\codigo_estandar_ap_listado.txt  y  sql\xx_codigo_estandar_ap_paso2.sql (generado)
-- Luego abrir y ejecutar sql\xx_codigo_estandar_ap_paso2.sql (F5).
-- Para volcar TODOS los packages AP_ cambiar el filtro marcado con "<<< FILTRO" (en los dos SELECT) por: LIKE 'AP\_%' ESCAPE '\'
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\salidas\codigo_estandar_ap_listado.txt"

PROMPT >>> 1) Packages a volcar: estado, lineas y si el codigo esta encriptado (WRAPPED = SI no se puede leer)
SELECT o.object_name, o.object_type, o.status,
       (SELECT COUNT(*) FROM all_source s WHERE s.owner = o.owner AND s.name = o.object_name AND s.type = o.object_type) lineas,
       CASE WHEN EXISTS (SELECT 1 FROM all_source s WHERE s.owner = o.owner AND s.name = o.object_name
                           AND s.type = o.object_type AND s.line = 1 AND LOWER(s.text) LIKE '%wrapped%')
            THEN 'SI' ELSE 'NO' END wrapped,
       TO_CHAR(o.last_ddl_time,'YYYY-MM-DD HH24:MI') last_ddl
  FROM all_objects o
 WHERE o.owner = 'APPS'
   AND o.object_type IN ('PACKAGE','PACKAGE BODY')
   AND ( o.object_name LIKE 'AP\_IMPORT%' ESCAPE '\'          -- <<< FILTRO
      OR o.object_name IN ('AP_UTILITIES_PKG','AP_INVOICES_PKG','AP_INVOICES_UTILITY_PKG','JG_GLOBE_FLEX_VAL') )
 ORDER BY o.object_name, o.object_type;

PROMPT ===== FIN =====
SPOOL OFF

-- ---------------------------------------------------------------------------
-- Generacion del script del paso 2 (un archivo .sql por package/body en salidas\codigo_estandar\)
-- ---------------------------------------------------------------------------
SET HEADING OFF
SET PAGESIZE 0
SET LINESIZE 1000
SET COLSEP ""
SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\sql\xx_codigo_estandar_ap_paso2.sql"

SELECT 'SET ECHO OFF' FROM dual;
SELECT 'SET FEEDBACK OFF' FROM dual;
SELECT 'SET VERIFY OFF' FROM dual;
SELECT 'SET DEFINE OFF' FROM dual;
SELECT 'SET HEADING OFF' FROM dual;
SELECT 'SET PAGESIZE 0' FROM dual;
SELECT 'SET LINESIZE 4000' FROM dual;
SELECT 'SET LONG 100000' FROM dual;
SELECT 'SET TRIMSPOOL ON' FROM dual;
SELECT 'SET TAB OFF' FROM dual;
SELECT 'SET COLSEP ""' FROM dual;
SELECT 'WHENEVER SQLERROR CONTINUE' FROM dual;

SELECT 'SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\salidas\codigo_estandar\' || o.object_name
       || CASE o.object_type WHEN 'PACKAGE' THEN '.pks' ELSE '.pkb' END || '"' || CHR(10)
       || 'SELECT CASE WHEN line = 1 THEN ''CREATE OR REPLACE '' END || RTRIM(text, CHR(10)||CHR(13)) FROM all_source'
       || ' WHERE owner = ''APPS'' AND name = ''' || o.object_name || ''' AND type = ''' || o.object_type
       || ''' ORDER BY line;' || CHR(10)
       || 'SPOOL OFF'
  FROM all_objects o
 WHERE o.owner = 'APPS'
   AND o.object_type IN ('PACKAGE','PACKAGE BODY')
   AND ( o.object_name LIKE 'AP\_IMPORT%' ESCAPE '\'          -- <<< FILTRO
      OR o.object_name IN ('AP_UTILITIES_PKG','AP_INVOICES_PKG','AP_INVOICES_UTILITY_PKG','JG_GLOBE_FLEX_VAL') )
 ORDER BY o.object_name, o.object_type;

SELECT 'PROMPT ===== FIN =====' FROM dual;

SPOOL OFF
