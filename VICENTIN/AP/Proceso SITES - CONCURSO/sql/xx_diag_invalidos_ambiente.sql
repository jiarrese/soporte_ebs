-- ============================================================================
-- Diagnostico 5: objetos INVALID / parches recientes que puedan afectar APXIIMPT (import de facturas)
-- Solo lectura. Ejecutar como script (F5) en TEST. Compatible con Toad y SQL Developer.
-- Salida: salidas\diag_invalidos_ambiente.txt
-- ============================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
SET HEADING ON
SET COLSEP ";"
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\salidas\diag_invalidos_ambiente.txt"

PROMPT >>> 1) Cantidad de objetos INVALID por owner y tipo
SELECT owner, object_type, COUNT(*) cant
  FROM all_objects
 WHERE status = 'INVALID'
 GROUP BY owner, object_type
 ORDER BY owner, object_type;

PROMPT >>> 2) INVALID relacionados con Payables / import de facturas / localizacion AR / custom XX
SELECT owner, object_name, object_type, TO_CHAR(last_ddl_time,'YYYY-MM-DD HH24:MI') last_ddl
  FROM all_objects
 WHERE status = 'INVALID'
   AND ( object_name LIKE 'AP\_%' ESCAPE '\'
      OR object_name LIKE 'XX\_AP%' ESCAPE '\'
      OR object_name LIKE 'XXAP%'
      OR object_name LIKE 'JL\_AR%' ESCAPE '\'
      OR object_name LIKE 'JL\_ZZ%' ESCAPE '\'
      OR object_name LIKE 'ZX\_%' ESCAPE '\'
      OR object_name LIKE 'IBY\_%' ESCAPE '\'
      OR object_name LIKE 'HZ\_%' ESCAPE '\'
      OR object_name LIKE 'FND\_%' ESCAPE '\' )
 ORDER BY owner, object_type, object_name;

PROMPT >>> 3) Objetos modificados (DDL) en los ultimos 10 dias en APPS/AP/XX/JL/ZX/IBY
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'YYYY-MM-DD HH24:MI') last_ddl
  FROM all_objects
 WHERE last_ddl_time > SYSDATE - 10
   AND object_type IN ('PACKAGE','PACKAGE BODY','PROCEDURE','FUNCTION','TRIGGER','VIEW','SYNONYM','TYPE','TYPE BODY')
   AND ( object_name LIKE 'AP\_%' ESCAPE '\'
      OR object_name LIKE 'XX%'
      OR object_name LIKE 'JL\_%' ESCAPE '\'
      OR object_name LIKE 'ZX\_%' ESCAPE '\'
      OR object_name LIKE 'IBY\_%' ESCAPE '\' )
 ORDER BY last_ddl_time DESC;

PROMPT >>> 4) Errores de compilacion de los INVALID del punto 2
SELECT e.owner, e.name, e.type, e.line, SUBSTR(e.text,1,200) error
  FROM all_errors e
 WHERE e.attribute = 'ERROR'
   AND (e.owner, e.name, e.type) IN (
        SELECT owner, object_name, object_type FROM all_objects
         WHERE status = 'INVALID'
           AND ( object_name LIKE 'AP\_%' ESCAPE '\'
              OR object_name LIKE 'XX\_AP%' ESCAPE '\'
              OR object_name LIKE 'XXAP%'
              OR object_name LIKE 'JL\_AR%' ESCAPE '\'
              OR object_name LIKE 'ZX\_%' ESCAPE '\'
              OR object_name LIKE 'IBY\_%' ESCAPE '\' ))
 ORDER BY e.owner, e.name, e.type, e.sequence;

PROMPT ===== FIN =====
SPOOL OFF
