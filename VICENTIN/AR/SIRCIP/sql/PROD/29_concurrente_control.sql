/* =====================================================================
   *** VERSION PROD ***
   SIRCIP - Vicentin - PROD 29: Concurrente "XX AR SIRCIP Control DDJJ (Excel)"
   Requiere 28 (procedimiento XX_SIRCIP_PKG.DDJJ_CONTROL). Correr como APPS con F5.
   Re-ejecutable (borra y recrea solo este programa).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\29_concurrente_control.txt
   Crea XXARSIRCIPCTL -> XX_SIRCIP_PKG.DDJJ_CONTROL
        P_PERIODO (AAAAMM, default mes anterior)  P_CATEGORIA (default TOPSI)
   Mismos grupos de solicitudes que "XX AR SIRCIP DDJJ Percepciones" (XXARSIRCIPDDJJ).
   Salida XML: layout Excel (XML Publisher) SIRCIP_CONTROL_DDJJ.xls, definicion de datos XXARSIRCIPCTL.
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
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\29_concurrente_control.txt

PROMPT >>> 1. Registro del ejecutable, programa y parametros
DECLARE
  PROCEDURE p (t IN VARCHAR2) IS BEGIN dbms_output.put_line(t); END;
BEGIN
  fnd_program.set_session_mode('customer_data');
  IF fnd_program.program_exists('XXARSIRCIPCTL', 'XBOL') THEN
    fnd_program.delete_program('XXARSIRCIPCTL', 'XBOL'); p('Borrado programa XXARSIRCIPCTL');
  END IF;
  IF fnd_program.executable_exists('XXARSIRCIPCTL', 'XBOL') THEN
    fnd_program.delete_executable('XXARSIRCIPCTL', 'XBOL'); p('Borrado ejecutable XXARSIRCIPCTL');
  END IF;
  fnd_program.executable(executable          => 'XX AR SIRCIP Control DDJJ (Excel)',
                         application         => 'XBOL',
                         short_name          => 'XXARSIRCIPCTL',
                         description         => 'SIRCIP: control de la DDJJ en Excel',
                         execution_method    => 'PL/SQL Stored Procedure',
                         execution_file_name => 'XX_SIRCIP_PKG.DDJJ_CONTROL');
  fnd_program.register(program                => 'XX AR SIRCIP Control DDJJ (Excel)',
                       application            => 'XBOL',
                       enabled                => 'Y',
                       short_name             => 'XXARSIRCIPCTL',
                       description            => 'SIRCIP: detalle de la DDJJ para control (Excel)',
                       executable_short_name  => 'XXARSIRCIPCTL',
                       executable_application => 'XBOL',
                       use_in_srs             => 'Y',
                       output_type            => 'XML');
  fnd_program.parameter(program_short_name => 'XXARSIRCIPCTL', application => 'XBOL', sequence => 10,
                        parameter => 'P_PERIODO', description => 'Periodo AAAAMM',
                        value_set => '100 Characters', default_type => 'SQL Statement',
                        default_value => 'SELECT TO_CHAR(ADD_MONTHS(SYSDATE,-1),''YYYYMM'') FROM DUAL',
                        required => 'Y', display_size => 6,
                        description_size => 50, concatenated_description_size => 50, prompt => 'Periodo (AAAAMM)');
  fnd_program.parameter(program_short_name => 'XXARSIRCIPCTL', application => 'XBOL', sequence => 20,
                        parameter => 'P_CATEGORIA', description => 'Categoria Latin Tax Engine',
                        value_set => '100 Characters', default_type => 'Constant', default_value => 'TOPSI',
                        required => 'Y', display_size => 10,
                        description_size => 50, concatenated_description_size => 50, prompt => 'Categoria');
  p('Programa XXARSIRCIPCTL creado');
  FOR g IN (SELECT DISTINCT rg.request_group_name, ga.application_short_name
              FROM fnd_concurrent_programs cp, fnd_application ca,
                   fnd_request_group_units u, fnd_request_groups rg, fnd_application ga
             WHERE cp.concurrent_program_name = 'XXARSIRCIPDDJJ'
               AND ca.application_id = cp.application_id
               AND ca.application_short_name = 'XBOL'
               AND u.request_unit_type = 'P'
               AND u.unit_application_id = cp.application_id
               AND u.request_unit_id = cp.concurrent_program_id
               AND rg.request_group_id = u.request_group_id
               AND rg.application_id = u.application_id
               AND ga.application_id = rg.application_id) LOOP
    BEGIN
      fnd_program.add_to_group('XXARSIRCIPCTL', 'XBOL', g.request_group_name, g.application_short_name);
      p('Agregado al grupo ' || g.request_group_name || ' (' || g.application_short_name || ')');
    EXCEPTION
      WHEN OTHERS THEN
        p('Error agregando al grupo ' || g.request_group_name || ': ' || SQLERRM);
    END;
  END LOOP;
  COMMIT;
  p('OK');
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    p('ERROR: ' || SQLERRM || ' ' || fnd_program.message);
END;
/

PROMPT >>> 2. Unidad operativa unica (MOAC)
UPDATE fnd_concurrent_programs
   SET multi_org_category = 'S'
 WHERE concurrent_program_name = 'XXARSIRCIPCTL';
COMMIT;

PROMPT >>> 3. Validacion: programa, ejecutable y parametros
SELECT p.concurrent_program_name corto, t.user_concurrent_program_name nombre, p.enabled_flag,
       p.multi_org_category, e.execution_method_code, e.execution_file_name
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl t, fnd_executables e
 WHERE p.concurrent_program_name = 'XXARSIRCIPCTL'
   AND t.concurrent_program_id = p.concurrent_program_id
   AND t.application_id = p.application_id
   AND t.language = 'US'
   AND e.executable_id = p.executable_id
   AND e.application_id = p.executable_application_id;
SELECT p.concurrent_program_name corto, u.column_seq_num, u.end_user_column_name parametro,
       u.required_flag, u.default_type, u.default_value
  FROM fnd_concurrent_programs p, fnd_descr_flex_column_usages u
 WHERE p.concurrent_program_name = 'XXARSIRCIPCTL'
   AND u.application_id = p.application_id
   AND u.descriptive_flexfield_name = '$SRS$.' || p.concurrent_program_name
 ORDER BY 2;

PROMPT >>> 4. Validacion: grupos de solicitudes (mismos que la DDJJ)
SELECT p.concurrent_program_name corto, rg.request_group_name grupo
  FROM fnd_concurrent_programs p, fnd_request_group_units u, fnd_request_groups rg
 WHERE p.concurrent_program_name IN ('XXARSIRCIPDDJJ', 'XXARSIRCIPCTL')
   AND u.request_unit_type = 'P'
   AND u.unit_application_id = p.application_id
   AND u.request_unit_id = p.concurrent_program_id
   AND rg.request_group_id = u.request_group_id
   AND rg.application_id = u.application_id
 ORDER BY 2, 1;

PROMPT ===== FIN =====
SPOOL OFF
