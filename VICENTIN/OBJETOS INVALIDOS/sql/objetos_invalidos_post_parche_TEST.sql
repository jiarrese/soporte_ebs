-- =====================================================================
-- Vicentin TEST (TAAA1I) - Validacion de objetos invalidos post parche
-- Solo lectura. Ejecutar con F5 en TOAD.
-- Salida: D:\soporte_ebs\VICENTIN\OBJETOS INVALIDOS\salidas\objetos_invalidos_post_parche_TEST.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\VICENTIN\OBJETOS INVALIDOS\salidas\objetos_invalidos_post_parche_TEST.txt"

COLUMN owner          FORMAT A15
COLUMN object_name    FORMAT A40
COLUMN object_type    FORMAT A20
COLUMN status         FORMAT A8
COLUMN patch_name     FORMAT A15
COLUMN patch_type     FORMAT A12
COLUMN driver_file    FORMAT A20
COLUMN text           FORMAT A120
COLUMN index_name     FORMAT A35
COLUMN table_name     FORMAT A35
COLUMN trigger_name   FORMAT A40
COLUMN comando        FORMAT A120

PROMPT >>> 1. Instancia y fecha de ejecucion
SELECT name base, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fecha_ejecucion FROM v$database;

PROMPT
PROMPT >>> 2. Ultimos 10 parches aplicados (ad_patch_runs)
SELECT * FROM (
  SELECT ap.patch_name, ap.patch_type, pd.driver_file_name driver_file,
         TO_CHAR(pr.start_date,'DD/MM/YYYY HH24:MI') inicio,
         TO_CHAR(pr.end_date,'DD/MM/YYYY HH24:MI')   fin,
         pr.success_flag
    FROM ad_applied_patches ap, ad_patch_drivers pd, ad_patch_runs pr
   WHERE pd.applied_patch_id = ap.applied_patch_id
     AND pr.patch_driver_id  = pd.patch_driver_id
   ORDER BY pr.start_date DESC)
 WHERE ROWNUM <= 10;

PROMPT
PROMPT >>> 3. Resumen de invalidos por owner / tipo
SELECT owner, object_type, COUNT(*) cantidad
  FROM dba_objects
 WHERE status = 'INVALID'
 GROUP BY owner, object_type
 ORDER BY owner, object_type;

PROMPT
PROMPT >>> 4. Total de invalidos
SELECT COUNT(*) total_invalidos FROM dba_objects WHERE status = 'INVALID';

PROMPT
PROMPT >>> 5. Invalidos tocados desde el inicio del ultimo parche (probables por el parche)
SELECT o.owner, o.object_name, o.object_type,
       TO_CHAR(o.created,'DD/MM/YYYY HH24:MI')       creado,
       TO_CHAR(o.last_ddl_time,'DD/MM/YYYY HH24:MI') ultimo_ddl
  FROM dba_objects o
 WHERE o.status = 'INVALID'
   AND o.last_ddl_time >= (SELECT MAX(start_date) FROM ad_patch_runs)
 ORDER BY o.last_ddl_time DESC, o.owner, o.object_name;

PROMPT
PROMPT >>> 6. Invalidos anteriores al ultimo parche (preexistentes)
SELECT o.owner, o.object_name, o.object_type,
       TO_CHAR(o.last_ddl_time,'DD/MM/YYYY HH24:MI') ultimo_ddl
  FROM dba_objects o
 WHERE o.status = 'INVALID'
   AND o.last_ddl_time < (SELECT MAX(start_date) FROM ad_patch_runs)
 ORDER BY o.owner, o.object_type, o.object_name;

PROMPT
PROMPT >>> 7. Invalidos custom (BOLINF / XX%)
SELECT o.owner, o.object_name, o.object_type,
       TO_CHAR(o.last_ddl_time,'DD/MM/YYYY HH24:MI') ultimo_ddl
  FROM dba_objects o
 WHERE o.status = 'INVALID'
   AND (o.owner = 'BOLINF' OR o.object_name LIKE 'XX%')
 ORDER BY o.owner, o.object_type, o.object_name;

PROMPT
PROMPT >>> 8. Errores de compilacion de los invalidos (dba_errors, primeras 5 lineas por objeto)
SELECT owner, name object_name, type object_type, line, position,
       SUBSTR(REPLACE(text, CHR(10), ' '), 1, 120) text
  FROM (SELECT e.*, ROW_NUMBER() OVER (PARTITION BY e.owner, e.name, e.type ORDER BY e.sequence) rn
          FROM dba_errors e
         WHERE EXISTS (SELECT 1 FROM dba_objects o
                        WHERE o.owner = e.owner AND o.object_name = e.name
                          AND o.object_type = e.type AND o.status = 'INVALID'))
 WHERE rn <= 5
 ORDER BY owner, name, type, rn;

PROMPT
PROMPT >>> 9. Dependencias rotas: objetos referenciados por los invalidos que no existen o estan invalidos
SELECT d.owner, d.name object_name, d.type object_type,
       d.referenced_owner ref_owner, d.referenced_name ref_name, d.referenced_type ref_type,
       NVL(r.status,'NO EXISTE') ref_status
  FROM dba_dependencies d, dba_objects r
 WHERE r.owner(+)       = d.referenced_owner
   AND r.object_name(+) = d.referenced_name
   AND r.object_type(+) = d.referenced_type
   AND (r.status IS NULL OR r.status = 'INVALID')
   AND d.referenced_owner NOT IN ('PUBLIC')
   AND EXISTS (SELECT 1 FROM dba_objects o
                WHERE o.owner = d.owner AND o.object_name = d.name
                  AND o.object_type = d.type AND o.status = 'INVALID')
 ORDER BY d.owner, d.name, d.referenced_name;

PROMPT
PROMPT >>> 10. Indices UNUSABLE
SELECT owner, index_name, table_owner, table_name, status
  FROM dba_indexes
 WHERE status = 'UNUSABLE'
UNION ALL
SELECT i.index_owner, i.index_name || ' (P:' || i.partition_name || ')', NULL, NULL, i.status
  FROM dba_ind_partitions i
 WHERE i.status = 'UNUSABLE'
 ORDER BY 1, 2;

PROMPT
PROMPT >>> 11. Triggers deshabilitados con DDL desde el ultimo parche
SELECT t.owner, t.trigger_name, t.table_owner, t.table_name, t.status
  FROM dba_triggers t, dba_objects o
 WHERE o.owner = t.owner AND o.object_name = t.trigger_name AND o.object_type = 'TRIGGER'
   AND t.status = 'DISABLED'
   AND o.last_ddl_time >= (SELECT MAX(start_date) FROM ad_patch_runs)
 ORDER BY t.owner, t.trigger_name;

PROMPT
PROMPT >>> 12. Comandos de recompilacion sugeridos (NO se ejecutan - alternativa: adadmin o utlrp.sql)
SELECT CASE
         WHEN object_type = 'PACKAGE BODY' THEN 'ALTER PACKAGE '   || owner || '.' || object_name || ' COMPILE BODY;'
         WHEN object_type = 'TYPE BODY'    THEN 'ALTER TYPE '      || owner || '.' || object_name || ' COMPILE BODY;'
         WHEN object_type = 'SYNONYM' AND owner = 'PUBLIC'
                                           THEN 'ALTER PUBLIC SYNONYM ' || object_name || ' COMPILE;'
         WHEN object_type = 'JAVA CLASS'   THEN 'ALTER JAVA CLASS ' || owner || '."' || object_name || '" RESOLVE;'
         ELSE 'ALTER ' || object_type || ' ' || owner || '.' || object_name || ' COMPILE;'
       END comando
  FROM dba_objects
 WHERE status = 'INVALID'
   AND object_type IN ('PACKAGE','PACKAGE BODY','PROCEDURE','FUNCTION','TRIGGER','VIEW',
                       'SYNONYM','TYPE','TYPE BODY','MATERIALIZED VIEW','JAVA CLASS')
 ORDER BY DECODE(object_type,'TYPE',1,'PACKAGE',2,'VIEW',3,'SYNONYM',4,'FUNCTION',5,'PROCEDURE',6,
                 'TYPE BODY',7,'PACKAGE BODY',8,'TRIGGER',9,10), owner, object_name;

PROMPT
PROMPT ===== FIN =====
SPOOL OFF
