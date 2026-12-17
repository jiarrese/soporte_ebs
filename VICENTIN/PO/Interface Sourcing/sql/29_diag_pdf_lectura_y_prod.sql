-- =====================================================================
-- 29_diag_pdf_lectura_y_prod.sql   (APPS)  -- F5 en Toad. Solo lectura.
-- Correr en TAAA1I y después en PAAA1I (la sección 0 muestra la instancia; la segunda corrida pisa el .txt).
--   - ¿La base lee el PDF de XXPOCSTD por el directorio de salidas?
--   - Parámetros de XXPOCSTD
--   - En PROD: en qué nodos deja la salida XXPOCSTD y qué directorio apunta a las salidas
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\29_diag_pdf_lectura_y_prod.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 50000
SET DEFINE OFF
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\29_diag_pdf_lectura_y_prod.txt"
COLUMN parametro      FORMAT A30
COLUMN prompt         FORMAT A40
COLUMN directory_name FORMAT A20
COLUMN directory_path FORMAT A70
COLUMN node           FORMAT A20
COLUMN outfile_name   FORMAT A90
COLUMN resultado      FORMAT A100
WHENEVER SQLERROR CONTINUE

PROMPT >>> 0. Instancia
SELECT SYS_CONTEXT('USERENV', 'DB_NAME') instancia, SYSDATE fecha FROM dual;

BEGIN
  dbms_session.set_nls('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
END;
/

PROMPT >>> 1. Parámetros de XXPOCSTD (orden y nombre)
SELECT u.column_seq_num seq, u.application_column_name columna, u.end_user_column_name parametro,
       u.form_left_prompt prompt, u.required_flag, u.default_type, SUBSTR(u.default_value, 1, 70) default_value
  FROM fnd_descr_flex_col_usage_vl u
 WHERE u.descriptive_flexfield_name = '$SRS$.XXPOCSTD'
   AND u.enabled_flag = 'Y'
 ORDER BY u.column_seq_num;

PROMPT >>> 2. Directorios de la base que apuntan a las salidas de concurrentes
SELECT directory_name, directory_path
  FROM dba_directories
 WHERE directory_path LIKE '%/conc/out%' OR directory_name = 'DIR_OUT'
 ORDER BY 1;

PROMPT >>> 3. Nodos donde XXPOCSTD dejó la salida (últimos 90 días)
SELECT r.outfile_node_name node, COUNT(*) corridas, COUNT(DISTINCT r.requested_by) usuarios,
       TO_CHAR(MAX(r.actual_start_date), 'DD/MM/YYYY') ultima,
       MAX(SUBSTR(r.outfile_name, 1, INSTR(r.outfile_name, '/', -1))) carpeta
  FROM fnd_concurrent_requests r, fnd_concurrent_programs cp
 WHERE cp.concurrent_program_id = r.concurrent_program_id AND cp.application_id = r.program_application_id
   AND cp.concurrent_program_name = 'XXPOCSTD'
   AND r.actual_start_date > SYSDATE - 90
 GROUP BY r.outfile_node_name
 ORDER BY 2 DESC;

PROMPT >>> 4. Última salida de XXPOCSTD: ¿la base la puede leer por DIR_OUT?
VARIABLE res VARCHAR2(400)
DECLARE
  l_file VARCHAR2(200);
  l_node VARCHAR2(60);
  l_bf   BFILE;
BEGIN
  SELECT SUBSTR(outfile_name, INSTR(outfile_name, '/', -1) + 1), outfile_node_name
    INTO l_file, l_node
    FROM (SELECT r.outfile_name, r.outfile_node_name
            FROM fnd_concurrent_requests r, fnd_concurrent_programs cp
           WHERE cp.concurrent_program_id = r.concurrent_program_id AND cp.application_id = r.program_application_id
             AND cp.concurrent_program_name = 'XXPOCSTD'
             AND r.phase_code = 'C' AND r.status_code = 'C' AND r.outfile_name IS NOT NULL
           ORDER BY r.request_id DESC)
   WHERE ROWNUM = 1;
  l_bf := BFILENAME('DIR_OUT', l_file);
  IF DBMS_LOB.fileexists(l_bf) = 1 THEN
    :res := 'OK: ' || l_file || ' (nodo ' || l_node || ') se lee por DIR_OUT, ' || DBMS_LOB.getlength(l_bf) || ' bytes';
  ELSE
    :res := 'NO: ' || l_file || ' (nodo ' || l_node || ') no está en DIR_OUT';
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    :res := 'ERROR: ' || SQLERRM;
END;
/
PRINT res

PROMPT ===== FIN =====
SPOOL OFF
