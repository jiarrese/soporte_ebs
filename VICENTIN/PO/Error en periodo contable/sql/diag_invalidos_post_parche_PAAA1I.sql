-- =====================================================================
-- diag_invalidos_post_parche_PAAA1I.sql
-- Vicentin PAAA1I - Objetos invalidos de APPS/BOLINF despues de los parches
-- Separar: rotos por el parche (llaman a algo seeded con codigo nuevo)
--          vs ya muertos de antes (dependen de objetos que no existen, etc.)
-- Solo SELECTs. Ejecutar con F5 en TOAD.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 500
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\diag_invalidos_post_parche_PAAA1I.txt"

PROMPT >>> 0. Base conectada (verificar que sea PAAA1I)
SELECT SYS_CONTEXT('USERPAAA1I','DB_NAME') db_name, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') fecha FROM dual;

PROMPT >>> 1. Invalidos con su primer error de compilacion (excluye "Statement ignored")
SELECT o.owner, o.object_name, o.object_type,
       TO_CHAR(o.created,'DD/MM/YYYY')               creado,
       TO_CHAR(o.last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl,
       e.line, e.position,
       SUBSTR(e.text,1,200) error
  FROM all_objects o,
       (SELECT owner, name, type, line, position, text,
               ROW_NUMBER() OVER (PARTITION BY owner, name, type ORDER BY sequence) rn
          FROM all_errors
         WHERE owner IN ('APPS','BOLINF')
           AND text NOT LIKE '%Statement ignored%'
           AND text NOT LIKE '%Declaration ignored%'
           AND text NOT LIKE '%SQL Statement ignored%') e
 WHERE o.owner IN ('APPS','BOLINF')
   AND o.status = 'INVALID'
   AND e.owner (+) = o.owner
   AND e.name  (+) = o.object_name
   AND e.type  (+) = o.object_type
   AND e.rn    (+) = 1
 ORDER BY o.owner, o.object_name, o.object_type;

PROMPT >>> 2. Todos los errores (detalle) de los invalidos custom
SELECT e.owner, e.name, e.type, e.line, e.position, SUBSTR(e.text,1,250) error
  FROM all_errors e, all_objects o
 WHERE o.owner IN ('APPS','BOLINF')
   AND o.status = 'INVALID'
   AND (o.object_name LIKE 'XX%' OR o.owner = 'BOLINF')
   AND e.owner = o.owner AND e.name = o.object_name AND e.type = o.object_type
   AND e.text NOT LIKE '%Statement ignored%'
 ORDER BY e.owner, e.name, e.type, e.sequence;

PROMPT >>> 3. Linea de codigo donde falla cada invalido (primer error)
SELECT s.owner, s.name, s.type, s.line, SUBSTR(TRIM(s.text),1,220) codigo
  FROM all_source s,
       (SELECT owner, name, type, MIN(line) line
          FROM all_errors
         WHERE owner IN ('APPS','BOLINF')
           AND text NOT LIKE '%Statement ignored%'
           AND text NOT LIKE '%Declaration ignored%'
         GROUP BY owner, name, type) e,
       all_objects o
 WHERE o.owner IN ('APPS','BOLINF')
   AND o.status = 'INVALID'
   AND e.owner = o.owner AND e.name = o.object_name AND e.type = o.object_type
   AND s.owner = e.owner AND s.name = e.name AND s.type = e.type
   AND s.line BETWEEN e.line - 1 AND e.line + 1
 ORDER BY s.owner, s.name, s.type, s.line;

PROMPT >>> 4. Objetos seeded de los que dependen los invalidos y que cambiaron con los parches
PROMPT     (LAST_DDL en la ventana de parches + $Header nuevo = el parche trajo codigo nuevo)
SELECT d.owner inv_owner, d.name invalido, d.type inv_type,
       r.owner ref_owner, r.object_name referenciado, r.object_type ref_type, r.status ref_status,
       TO_CHAR(r.last_ddl_time,'DD/MM/YYYY HH24:MI') ref_last_ddl,
       (SELECT SUBSTR(TRIM(s.text),1,140)
          FROM all_source s
         WHERE s.owner = r.owner AND s.name = r.object_name AND s.type = r.object_type
           AND s.text LIKE '%$Header%' AND ROWNUM = 1) ref_header
  FROM all_dependencies d, all_objects o, all_objects r
 WHERE o.owner IN ('APPS','BOLINF')
   AND o.status = 'INVALID'
   AND d.owner = o.owner AND d.name = o.object_name AND d.type = o.object_type
   AND r.owner = d.referenced_owner AND r.object_name = d.referenced_name AND r.object_type = d.referenced_type
   AND r.object_type IN ('PACKAGE','TYPE','TABLE','VIEW','FUNCTION','PROCEDURE')
   AND r.object_name NOT LIKE 'XX%'
   AND r.owner NOT IN ('SYS','PUBLIC','BOLINF')
   AND r.last_ddl_time >= TO_DATE('15/11/2026','DD/MM/YYYY')
 ORDER BY d.owner, d.name, r.object_name;

PROMPT >>> 5. Referencias a objetos que no existen (ya muertos de antes)
SELECT d.owner, d.name, d.type, d.referenced_owner, d.referenced_name, d.referenced_type
  FROM all_dependencies d, all_objects o
 WHERE o.owner IN ('APPS','BOLINF')
   AND o.status = 'INVALID'
   AND d.owner = o.owner AND d.name = o.object_name AND d.type = o.object_type
   AND d.referenced_owner NOT IN ('SYS','PUBLIC')
   AND NOT EXISTS (SELECT 1 FROM all_objects x
                    WHERE x.owner = d.referenced_owner
                      AND x.object_name = d.referenced_name
                      AND x.object_type = d.referenced_type)
 ORDER BY d.owner, d.name;

PROMPT >>> 6. Concurrentes que ejecutan los invalidos custom (sin historial de corridas, para que no tarde)
SELECT o.owner, o.object_name, efv.execution_file_name, fcp.concurrent_program_name,
       fcpt.user_concurrent_program_name, fcp.enabled_flag
  FROM all_objects o, fnd_executables efv, fnd_concurrent_programs fcp, fnd_concurrent_programs_tl fcpt
 WHERE o.owner IN ('APPS','BOLINF')
   AND o.status = 'INVALID'
   AND o.object_type IN ('PACKAGE BODY','PROCEDURE')
   AND efv.execution_method_code IN ('I','P')
   AND UPPER(SUBSTR(efv.execution_file_name,1,INSTR(efv.execution_file_name||'.','.')-1)) = o.object_name
   AND fcp.executable_id = efv.executable_id
   AND fcp.executable_application_id = efv.application_id
   AND fcpt.concurrent_program_id = fcp.concurrent_program_id
   AND fcpt.application_id = fcp.application_id
   AND fcpt.language = 'ESA'
 ORDER BY o.object_name, fcp.concurrent_program_name;

PROMPT ===== FIN =====
SPOOL OFF
