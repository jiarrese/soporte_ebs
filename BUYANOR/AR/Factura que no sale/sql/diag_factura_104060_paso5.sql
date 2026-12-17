-- =====================================================================
-- Diagnostico paso 5: codigo del proceso de padron IIBB que activa/inactiva
-- usos de clientes (XXJLARARPIBCF y similares). Solo lectura. F5 en TOAD.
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

SPOOL "D:\soporte_ebs\BUYANOR\AR\Factura que no sale\salidas\diag_factura_104060_paso5.txt"

PROMPT >>> 1. Ejecutables de los procesos de padron IIBB
SELECT p.concurrent_program_name, pt.user_concurrent_program_name, e.executable_name,
       e.execution_method_code, e.execution_file_name
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, fnd_executables e
 WHERE (p.concurrent_program_name LIKE 'XX%IB%' OR pt.user_concurrent_program_name LIKE '%Padron%')
   AND pt.concurrent_program_id = p.concurrent_program_id AND pt.application_id = p.application_id
   AND pt.language = USERENV('LANG')
   AND e.executable_id = p.executable_id AND e.application_id = p.executable_application_id
 ORDER BY 1;

PROMPT >>> 2. Objetos que actualizan HZ_CUST_SITE_USES_ALL / HZ_CUST_ACCT_SITES_ALL (lineas)
SELECT s.owner, s.name, s.type, s.line, RTRIM(s.text, CHR(10)) text
  FROM all_source s
 WHERE (s.owner, s.name) IN (SELECT d.owner, d.name FROM all_dependencies d
                              WHERE d.referenced_name IN ('HZ_CUST_SITE_USES_ALL','HZ_CUST_SITE_USES','HZ_CUST_ACCT_SITES_ALL',
                                                          'HZ_CUST_ACCOUNT_SITE_V2PUB','RA_CUSTOMERS_INTERFACE_ALL')
                                AND d.name LIKE 'XX%')
   AND (UPPER(s.text) LIKE '%SITE_USES%' OR UPPER(s.text) LIKE '%ACCT_SITES%' OR UPPER(s.text) LIKE '%CUSTOMERS_INTERFACE%'
        OR UPPER(s.text) LIKE '%STATUS%')
 ORDER BY s.owner, s.name, s.type, s.line;

PROMPT >>> 3. Fuente completo de los paquetes de los ejecutables de padron IIBB CF y BA
SELECT s.owner, s.name, s.type, s.line, RTRIM(s.text, CHR(10)) text
  FROM all_source s
 WHERE s.name IN (SELECT UPPER(SUBSTR(e.execution_file_name, 1, INSTR(e.execution_file_name||'.', '.') - 1))
                    FROM fnd_concurrent_programs p, fnd_executables e
                   WHERE p.concurrent_program_name IN ('XXJLARARPIBCF','XXARARSAPRCIBBA','XXARIIBBSF','XXJLAPPRCIBBA')
                     AND e.executable_id = p.executable_id AND e.application_id = p.executable_application_id)
   AND s.type IN ('PACKAGE BODY','PROCEDURE')
 ORDER BY s.owner, s.name, s.type, s.line;

PROMPT ===== FIN =====
SPOOL OFF
