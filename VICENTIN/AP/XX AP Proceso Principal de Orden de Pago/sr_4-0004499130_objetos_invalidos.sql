-- =====================================================================
-- SR 4-0004499130 - Objetos invalidos de la base (pedido de Oracle)
-- Solo lectura. Ejecutar con F5 en TOAD.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_objetos_invalidos.txt"

PROMPT >>> Base / fecha
SELECT name db_name, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fecha FROM v$database;

PROMPT >>> 1. Cantidad de objetos invalidos por owner y tipo
SELECT owner, object_type, COUNT(*) cantidad
  FROM dba_objects
 WHERE status = 'INVALID'
 GROUP BY owner, object_type
 ORDER BY owner, object_type;

PROMPT >>> 2. Detalle de objetos invalidos
COLUMN owner       FORMAT A20
COLUMN object_type FORMAT A20
COLUMN object_name FORMAT A40
SELECT owner, object_type, object_name, status,
       TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl_time
  FROM dba_objects
 WHERE status = 'INVALID'
 ORDER BY owner, object_type, object_name;

PROMPT >>> 3. Errores de compilacion de objetos invalidos (APPS / XLA / AP)
COLUMN name FORMAT A35
COLUMN text FORMAT A150
SELECT e.owner, e.name, e.type, e.line, e.position, e.text
  FROM dba_errors e
 WHERE e.owner IN ('APPS','XLA','AP')
   AND EXISTS (SELECT 1 FROM dba_objects o
                WHERE o.owner = e.owner AND o.object_name = e.name
                  AND o.status = 'INVALID')
 ORDER BY e.owner, e.name, e.type, e.sequence;

PROMPT ===== FIN =====
SPOOL OFF
