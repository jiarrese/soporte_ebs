/* =====================================================================
   SIRCIP - VICENTIN (org 83) - PASO 32: Codigo de los paquetes de impresion de facturas que arman
   la leyenda de percepcion (lookup JLZZ_AR_TX_CATEGRY) y concurrentes que los usan. Solo SELECT.
   Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso32_fuente_leyenda.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso32_fuente_leyenda.txt

PROMPT >>> 1. Concurrentes cuyo ejecutable usa los paquetes de impresion (y su ultima ejecucion en org 83)
SELECT p.concurrent_program_name programa, pt.user_concurrent_program_name nombre, e.executable_name,
       e.execution_file_name, e.execution_method_code,
       (SELECT MAX(r.actual_start_date) FROM fnd_concurrent_requests r
         WHERE r.concurrent_program_id = p.concurrent_program_id AND r.program_application_id = p.application_id) ultima_ejecucion
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, fnd_executables e
 WHERE pt.concurrent_program_id = p.concurrent_program_id AND pt.application_id = p.application_id
   AND pt.language = USERENV('LANG')
   AND e.executable_id = p.executable_id AND e.application_id = p.executable_application_id
   AND (UPPER(e.execution_file_name) LIKE '%IMP_FACCAEA%' OR UPPER(e.execution_file_name) LIKE '%IMP_FACTURAS%'
        OR UPPER(e.execution_file_name) LIKE '%REPRIMP_FACCAEA%' OR UPPER(p.concurrent_program_name) LIKE '%FACCAEA%'
        OR UPPER(p.concurrent_program_name) LIKE '%IMP_FAC%')
 ORDER BY 6 DESC NULLS LAST;

PROMPT >>> 2. Plantillas XML Publisher de esos programas
SELECT t.template_code, t.data_source_code, t.default_language, t.template_type_code, t.end_date
  FROM xdo_templates_b t
 WHERE UPPER(t.data_source_code) LIKE '%FAC%' OR UPPER(t.template_code) LIKE '%FAC%'
 ORDER BY 1;

PROMPT >>> 3. Ultimas 20 ejecuciones de cualquier programa XX con 'FAC' en el nombre
SELECT * FROM (
SELECT r.request_id, TO_CHAR(r.actual_start_date, 'DD/MM/YY HH24:MI') inicio, p.concurrent_program_name programa,
       SUBSTR(r.argument_text, 1, 200) argumentos
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p
 WHERE p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id
   AND (p.concurrent_program_name LIKE 'XX%FAC%' OR p.concurrent_program_name LIKE 'XX%IMP%')
   AND r.actual_start_date >= SYSDATE - 3
 ORDER BY r.request_id DESC) WHERE ROWNUM <= 20;

PROMPT >>> 4. BOLINF.XX_AR_IMP_FACCAEA_PK lineas 660-780 y 1270-1390
SELECT line, text FROM dba_source
 WHERE owner = 'BOLINF' AND name = 'XX_AR_IMP_FACCAEA_PK' AND type = 'PACKAGE BODY'
   AND (line BETWEEN 660 AND 780 OR line BETWEEN 1270 AND 1390)
 ORDER BY line;

PROMPT >>> 5. BOLINF.XX_AR_IMP_FACTURAS_PK lineas 1030-1150
SELECT line, text FROM dba_source
 WHERE owner = 'BOLINF' AND name = 'XX_AR_IMP_FACTURAS_PK' AND type = 'PACKAGE BODY'
   AND line BETWEEN 1030 AND 1150
 ORDER BY line;

PROMPT ===== FIN =====
SPOOL OFF
