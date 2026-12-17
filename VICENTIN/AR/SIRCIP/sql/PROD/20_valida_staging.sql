/* SIRCIP - PASO 8b: Validacion del staging cargado por el loader (antes del proceso). Solo SELECT. */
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso8b_valida_staging.txt

PROMPT >>> 0. Paquete con soporte de staging (esperado > 0) y grants del staging a APPS
SELECT COUNT(*) lineas_con_staging FROM dba_source
 WHERE owner = 'APPS' AND name = 'XX_SIRCIP_PKG' AND type = 'PACKAGE BODY' AND UPPER(text) LIKE '%XX_SIRCIP_PADRON_STG%';
SELECT object_type, status, last_ddl_time FROM dba_objects WHERE owner = 'APPS' AND object_name = 'XX_SIRCIP_PKG';
SELECT grantee, privilege FROM dba_tab_privs WHERE owner = 'BOLINF' AND table_name = 'XX_SIRCIP_PADRON_STG' ORDER BY 2;

PROMPT >>> 1. Ultima ejecucion del loader
SELECT * FROM (
SELECT r.request_id, r.actual_start_date, r.phase_code, r.status_code,
       SUBSTR(r.argument_text, 1, 200) argumentos, SUBSTR(r.completion_text, 1, 300) resultado
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p
 WHERE p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id
   AND p.concurrent_program_name = 'XXARSIRCIPLDR'
 ORDER BY r.request_id DESC) WHERE ROWNUM <= 3;

PROMPT >>> 2. Lineas en staging (esperado 943 = cabecera + 942)
SELECT COUNT(*) lineas, MIN(nro) desde, MAX(nro) hasta, MAX(LENGTH(linea)) largo_max,
       SUM(CASE WHEN INSTR(linea, CHR(13)) > 0 THEN 1 ELSE 0 END) con_cr
  FROM xx_sircip_padron_stg;

PROMPT >>> 3. Primeras y ultimas lineas
SELECT nro, linea FROM xx_sircip_padron_stg WHERE nro <= 3 OR nro >= (SELECT MAX(nro) - 1 FROM xx_sircip_padron_stg) ORDER BY nro;

PROMPT >>> 4. Lineas con formato invalido (mismo criterio del proceso, sin cabecera) - esperado 0 filas
SELECT nro, linea FROM (
  SELECT nro, linea,
         SUBSTR(linea, 1, INSTR(linea, ',', 1, 1) - 1) f1,
         SUBSTR(linea, INSTR(linea, ',', 1, 1) + 1, INSTR(linea, ',', 1, 2) - INSTR(linea, ',', 1, 1) - 1) f2,
         SUBSTR(linea, INSTR(linea, ',', -1, 3) + 1, INSTR(linea, ',', -1, 2) - INSTR(linea, ',', -1, 3) - 1) f5,
         SUBSTR(linea, INSTR(linea, ',', -1, 2) + 1, INSTR(linea, ',', -1, 1) - INSTR(linea, ',', -1, 2) - 1) f6,
         SUBSTR(linea, INSTR(linea, ',', -1, 1) + 1) f7
    FROM xx_sircip_padron_stg WHERE nro > 1)
 WHERE NOT REGEXP_LIKE(f1, '^[0-9]{6}$') OR NOT REGEXP_LIKE(f2, '^[0-9]{11}$') OR NOT REGEXP_LIKE(f5, '^[0-9]{2}$')
    OR NOT REGEXP_LIKE(UPPER(f6), '^[A-X]$') OR NOT REGEXP_LIKE(f7, '^[1-5]{24}0$');

PROMPT >>> 5. Periodos y CUITs duplicados en el archivo (esperado 1 periodo, 0 duplicados)
SELECT SUBSTR(linea, 1, 6) periodo, COUNT(*) lineas, COUNT(DISTINCT SUBSTR(linea, 8, 11)) cuits
  FROM xx_sircip_padron_stg WHERE nro > 1 GROUP BY SUBSTR(linea, 1, 6);

PROMPT ===== FIN =====
SPOOL OFF
