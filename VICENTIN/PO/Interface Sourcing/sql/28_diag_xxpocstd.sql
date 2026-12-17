-- =====================================================================
-- 28_diag_xxpocstd.sql   (APPS, TAAA1I)  -- F5 en Toad. Solo lectura.
-- Integración Sourced - PDF de la OC con el concurrente propio "XX PO Impresion de Orden
-- De Compra" (XXPOCSTD). Releva sus parámetros, en qué nodos deja la salida y si la base
-- puede leer el PDF por el directorio DIR_OUT.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\28_diag_xxpocstd.txt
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
SET SERVEROUTPUT ON SIZE UNLIMITED
COLUMN parametro     FORMAT A30
COLUMN prompt        FORMAT A40
COLUMN value_set     FORMAT A30
COLUMN default_value FORMAT A60
COLUMN node          FORMAT A20
COLUMN outfile_name  FORMAT A90
COLUMN app           FORMAT A8
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\28_diag_xxpocstd.txt"

PROMPT >>> 1. Definición del concurrente XXPOCSTD
SELECT a.application_short_name app, cp.concurrent_program_name, e.executable_name, e.execution_method_code,
       e.execution_file_name, cp.output_file_type, cp.enabled_flag
  FROM fnd_concurrent_programs cp, fnd_application a, fnd_executables e
 WHERE cp.concurrent_program_name = 'XXPOCSTD'
   AND a.application_id = cp.application_id
   AND e.executable_id = cp.executable_id AND e.application_id = cp.executable_application_id;

PROMPT >>> 2. Parámetros (orden, nombre, valor por defecto)
SELECT u.column_seq_num seq, u.end_user_column_name parametro, u.form_left_prompt prompt,
       vs.flex_value_set_name value_set, u.required_flag, u.default_type, u.default_value
  FROM fnd_descr_flex_col_usage_vl u, fnd_flex_value_sets vs
 WHERE u.descriptive_flexfield_name = '$SRS$.XXPOCSTD'
   AND vs.flex_value_set_id(+) = u.flex_value_set_id
   AND u.enabled_flag = 'Y'
 ORDER BY u.column_seq_num;

PROMPT >>> 3. Corrida de prueba de la OC 227685: estado y argumentos completos
SELECT r.request_id, r.phase_code, r.status_code, r.outfile_node_name node, r.outfile_name,
       r.argument1, r.argument2, r.argument3, r.argument4, r.argument5, r.argument6, r.argument7,
       r.argument8, r.argument9, r.argument10, r.argument11, r.argument12, r.argument13,
       r.argument14, r.argument15, r.argument16
  FROM fnd_concurrent_requests r
 WHERE r.request_id = 132892919;

PROMPT >>> 4. ¿La base puede leer el PDF por DIR_OUT?
DECLARE
  l_bf  BFILE := BFILENAME('DIR_OUT', 'o132892919.pdf');
  l_len NUMBER;
BEGIN
  IF DBMS_LOB.fileexists(l_bf) = 1 THEN
    DBMS_LOB.fileopen(l_bf, DBMS_LOB.file_readonly);
    l_len := DBMS_LOB.getlength(l_bf);
    DBMS_LOB.fileclose(l_bf);
    DBMS_OUTPUT.put_line('OK: la base lee o132892919.pdf (' || l_len || ' bytes)');
  ELSE
    DBMS_OUTPUT.put_line('NO EXISTE el archivo en DIR_OUT (puede que el concurrente no haya terminado)');
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.put_line('ERROR leyendo DIR_OUT: ' || SQLERRM);
END;
/

PROMPT >>> 5. Permiso de lectura sobre DIR_OUT
SELECT grantee, privilege FROM dba_tab_privs WHERE table_name = 'DIR_OUT' ORDER BY 1;

PROMPT >>> 6. Uso histórico de XXPOCSTD (viene del clon de PROD): nodos de salida y quién lo corre
SELECT r.outfile_node_name node, COUNT(*) corridas, COUNT(DISTINCT r.requested_by) usuarios,
       TO_CHAR(MIN(r.actual_start_date), 'DD/MM/YYYY') desde, TO_CHAR(MAX(r.actual_start_date), 'DD/MM/YYYY') hasta
  FROM fnd_concurrent_requests r, fnd_concurrent_programs cp
 WHERE cp.concurrent_program_id = r.concurrent_program_id AND cp.application_id = r.program_application_id
   AND cp.concurrent_program_name = 'XXPOCSTD'
   AND r.actual_start_date > SYSDATE - 120
 GROUP BY r.outfile_node_name
 ORDER BY 2 DESC;

PROMPT >>> 7. Directorios de salida de los otros nodos (app02 / app03)
SELECT directory_name, directory_path
  FROM dba_directories
 WHERE directory_path LIKE '/u02/install/conc/out%'
 ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
