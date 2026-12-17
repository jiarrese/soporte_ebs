-- =====================================================================
-- Diagnostico paso 7: bloques de codigo custom que hacen UPDATE sobre
-- HZ_CUST_SITE_USES_ALL (que columnas tocan, si actualizan STATUS y WHO).
-- Solo lectura. F5 en TOAD.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 0
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\BUYANOR\AR\Factura que no sale\salidas\diag_factura_104060_paso7.txt"

PROMPT >>> 1. Objetos custom con UPDATE sobre HZ_CUST_SITE_USES_ALL
SELECT DISTINCT s.owner||'.'||s.name||' ('||s.type||')'
  FROM all_source s
 WHERE s.name LIKE 'XX%'
   AND UPPER(s.text) LIKE '%UPDATE%HZ_CUST_SITE_USES%';

PROMPT >>> 2. Codigo: 40 lineas desde cada UPDATE sobre HZ_CUST_SITE_USES_ALL
SELECT s.owner||'.'||s.name||' '||s.type||' L'||LPAD(s.line,5)||' | '||RTRIM(s.text, CHR(10))
  FROM all_source s,
       (SELECT owner, name, type, line FROM all_source
         WHERE name LIKE 'XX%' AND UPPER(text) LIKE '%UPDATE%HZ_CUST_SITE_USES%') u
 WHERE s.owner = u.owner AND s.name = u.name AND s.type = u.type
   AND s.line BETWEEN u.line - 5 AND u.line + 40
 ORDER BY s.owner, s.name, s.type, s.line;

PROMPT >>> 3. Programas concurrentes y ejecutables que llaman a esos paquetes
SELECT p.concurrent_program_name||' | '||pt.user_concurrent_program_name||' | '||e.execution_file_name
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, fnd_executables e
 WHERE e.executable_id = p.executable_id AND e.application_id = p.executable_application_id
   AND pt.concurrent_program_id = p.concurrent_program_id AND pt.application_id = p.application_id
   AND pt.language = 'ESA'
   AND UPPER(e.execution_file_name) IN (
        SELECT DISTINCT UPPER(s.name)||'.'||'X' FROM all_source s WHERE 1=0)
 UNION ALL
SELECT p.concurrent_program_name||' | '||pt.user_concurrent_program_name||' | '||e.execution_file_name
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, fnd_executables e
 WHERE e.executable_id = p.executable_id AND e.application_id = p.executable_application_id
   AND pt.concurrent_program_id = p.concurrent_program_id AND pt.application_id = p.application_id
   AND pt.language IN ('ESA','US')
   AND UPPER(SUBSTR(e.execution_file_name,1,INSTR(e.execution_file_name||'.','.')-1)) IN (
        SELECT DISTINCT s.name FROM all_source s
         WHERE s.name LIKE 'XX%' AND UPPER(s.text) LIKE '%UPDATE%HZ_CUST_SITE_USES%');

PROMPT ===== FIN =====
SPOOL OFF
