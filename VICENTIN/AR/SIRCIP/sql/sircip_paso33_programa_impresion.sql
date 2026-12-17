/* =====================================================================
   SIRCIP - VICENTIN (org 83) - PASO 33: Programa "XX AR Impresion de Comprobantes - Modif Precios - XML":
   ejecutable, parametros, plantilla/data template y paquete que arma la leyenda. Solo SELECT.
   Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso33_programa_impresion.txt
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
SET LONG 200000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso33_programa_impresion.txt

PROMPT >>> 1. Programa y ejecutable
SELECT p.concurrent_program_id, p.concurrent_program_name programa, a.application_short_name app, pt.user_concurrent_program_name nombre,
       e.executable_name, e.execution_file_name, e.execution_method_code, p.output_file_type,
       (SELECT MAX(r.actual_start_date) FROM fnd_concurrent_requests r
         WHERE r.concurrent_program_id = p.concurrent_program_id AND r.program_application_id = p.application_id) ultima_ejecucion
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, fnd_executables e, fnd_application a
 WHERE pt.concurrent_program_id = p.concurrent_program_id AND pt.application_id = p.application_id
   AND UPPER(pt.user_concurrent_program_name) LIKE '%MODIF PRECIOS%'
   AND e.executable_id = p.executable_id AND e.application_id = p.executable_application_id
   AND a.application_id = p.application_id
 ORDER BY 4;

PROMPT >>> 2. Ultimas 5 ejecuciones del programa
SELECT * FROM (
SELECT r.request_id, TO_CHAR(r.actual_start_date, 'DD/MM/YY HH24:MI') inicio, r.status_code, SUBSTR(r.argument_text, 1, 300) argumentos
  FROM fnd_concurrent_requests r, fnd_concurrent_programs_tl pt
 WHERE pt.concurrent_program_id = r.concurrent_program_id AND pt.application_id = r.program_application_id
   AND UPPER(pt.user_concurrent_program_name) LIKE '%MODIF PRECIOS%'
 ORDER BY r.request_id DESC) WHERE ROWNUM <= 5;

PROMPT >>> 3. Definicion de datos y plantillas XML Publisher del programa
SELECT d.application_short_name, d.data_source_code, t.template_code, t.template_type_code, t.default_language,
       l.lob_type, l.file_name, l.language, l.last_update_date
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, xdo_ds_definitions_b d, xdo_templates_b t, xdo_lobs l
 WHERE pt.concurrent_program_id = p.concurrent_program_id AND pt.application_id = p.application_id
   AND UPPER(pt.user_concurrent_program_name) LIKE '%MODIF PRECIOS%'
   AND d.data_source_code = p.concurrent_program_name
   AND t.data_source_code (+) = d.data_source_code
   AND l.lob_code (+) = NVL(t.template_code, d.data_source_code)
 ORDER BY l.lob_type;

PROMPT >>> 4. Objetos PL/SQL que referencian el ejecutable o la tabla de leyendas (XX_AR_AUX_OTROS_IMP)
SELECT DISTINCT d.owner, d.name, d.type
  FROM dba_dependencies d
 WHERE d.referenced_name = 'XX_AR_AUX_OTROS_IMP'
 ORDER BY 1, 2;

PROMPT >>> 5. Paquetes custom con nombre parecido al programa (PRECIO / MODIF)
SELECT owner, object_name, object_type, status, last_ddl_time
  FROM dba_objects
 WHERE owner IN ('APPS', 'BOLINF')
   AND object_type IN ('PACKAGE', 'PACKAGE BODY')
   AND (object_name LIKE 'XX%PREC%' OR object_name LIKE 'XX%MODIF%' OR object_name LIKE 'XX%IMP%FAC%')
 ORDER BY 1, 2, 3;

PROMPT >>> 6. Data template del programa (XML de la definicion de datos)
SELECT l.file_name, DBMS_LOB.SUBSTR(l.file_data, 4000, 1) inicio_data_template
  FROM xdo_lobs l
 WHERE l.lob_type = 'DATA_TEMPLATE'
   AND l.lob_code IN (SELECT p.concurrent_program_name
                        FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl pt
                       WHERE pt.concurrent_program_id = p.concurrent_program_id AND pt.application_id = p.application_id
                         AND UPPER(pt.user_concurrent_program_name) LIKE '%MODIF PRECIOS%');

PROMPT ===== FIN =====
SPOOL OFF
