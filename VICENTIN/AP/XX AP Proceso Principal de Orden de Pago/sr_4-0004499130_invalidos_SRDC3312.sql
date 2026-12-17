-- =====================================================================
-- SR 4-0004499130 - Objetos invalidos segun SRDC3312 (Doc 2103490.1)
-- Query de Oracle sin cambios, con salida en CSV (separador ;)
-- para subir al SR. Solo lectura. Ejecutar con F5 en TOAD en TEST,
-- DESPUES de: recompilar APPS (adadmin), limpiar cache y bounce Apache.
-- Sin PROMPT de bloques para que el CSV quede limpio.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET HEADING OFF
SET PAGESIZE 0
SET LINESIZE 4000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_invalidos_SRDC3312.csv"

SELECT '"OBJECT_NAME"' || CHR(59) || '"TYPE"' || CHR(59) || '"File Version"' || CHR(59) || '"Error Text"' FROM dual;
SELECT '"' || x.object_name || '";"' || x.type || '";"' || x."File Version" || '";"' ||
       REPLACE(REPLACE(REPLACE(x."Error Text", '"', ''''), CHR(10), ' '), CHR(13), ' ') || '"'
  FROM (
SELECT a.object_name,
       decode(a.object_type,
              'PACKAGE', 'Package Spec',
              'PACKAGE BODY', 'Package Body',
              a.object_type) type,
       (
        SELECT ltrim(rtrim(substr(substr(c.text, instr(c.text,'Header: ')),
               instr(substr(c.text, instr(c.text,'Header: ')), ' ', 1, 1),
               instr(substr(c.text, instr(c.text,'Header: ')), ' ', 1, 2) -
               instr(substr(c.text, instr(c.text,'Header: ')), ' ', 1, 1)
               ))) || ' - ' ||
               ltrim(rtrim(substr(substr(c.text, instr(c.text,'Header: ')),
               instr(substr(c.text, instr(c.text,'Header: ')), ' ', 1, 2),
               instr(substr(c.text, instr(c.text,'Header: ')), ' ', 1, 3) -
               instr(substr(c.text, instr(c.text,'Header: ')), ' ', 1, 2)
               )))
          FROM dba_source c
         WHERE c.owner = a.owner
           AND c.name = a.object_name
           AND c.type = a.object_type
           AND c.line = 2
           AND c.text like '%$Header%'
       ) "File Version",
       b.text "Error Text"
  FROM dba_objects a,
       dba_errors b
 WHERE a.object_name = b.name(+)
   AND a.object_type = b.type(+)
   AND a.owner = 'APPS'
   AND a.status = 'INVALID'
       ) x
 ORDER BY x.object_name, x.type;

SPOOL OFF
