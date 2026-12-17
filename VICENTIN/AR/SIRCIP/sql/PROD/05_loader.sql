/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 05_loader.sql ***
   SIRCIP - Vicentin - PASO 8: Carga del padron por SQL*Loader (como padron SF)
   Orden: paso8 (este) -> paso3 (recompilar paquete) -> subir XXARSIRCIPLDR.ctl
          a $XBOL_TOP/bin -> correr "XX AR SIRCIP Carga de Padron (Loader)"
          -> correr "XX AR SIRCIP Proceso de Padron" con Archivo VACIO.
   Correr con F5 en TOAD (como APPS; el bloque 2 como BOLINF si da ORA-01929).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso8_loader.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso8_loader.txt

PROMPT >>> 1. Tabla staging (una fila por linea del archivo)
CREATE TABLE bolinf.xx_sircip_padron_stg (
    nro            NUMBER,
    linea          VARCHAR2(4000),
    creation_date  DATE DEFAULT SYSDATE
);

PROMPT >>> 2. Grants y sinonimo
GRANT ALL ON bolinf.xx_sircip_padron_stg TO apps;
CREATE OR REPLACE SYNONYM apps.xx_sircip_padron_stg FOR bolinf.xx_sircip_padron_stg;

PROMPT >>> 3. Concurrente SQL*Loader XXARSIRCIPLDR (ctl: $XBOL_TOP/bin/XXARSIRCIPLDR.ctl)
DECLARE
  PROCEDURE p (t IN VARCHAR2) IS BEGIN dbms_output.put_line(t); END;
BEGIN
  fnd_program.set_session_mode('customer_data');
  IF fnd_program.program_exists('XXARSIRCIPLDR', 'XBOL') THEN
    fnd_program.delete_program('XXARSIRCIPLDR', 'XBOL');
  END IF;
  IF fnd_program.executable_exists('XXARSIRCIPLDR', 'XBOL') THEN
    fnd_program.delete_executable('XXARSIRCIPLDR', 'XBOL');
  END IF;

  fnd_program.executable(executable          => 'XX AR SIRCIP Carga de Padron (Loader)',
                         application         => 'XBOL',
                         short_name          => 'XXARSIRCIPLDR',
                         description         => 'SIRCIP: SQL*Loader del archivo de padron COMARB a staging',
                         execution_method    => 'SQL*Loader',
                         execution_file_name => 'XXARSIRCIPLDR');

  fnd_program.register(program                => 'XX AR SIRCIP Carga de Padron (Loader)',
                       application            => 'XBOL',
                       enabled                => 'Y',
                       short_name             => 'XXARSIRCIPLDR',
                       description            => 'SIRCIP: carga el TXT del padron en XX_SIRCIP_PADRON_STG',
                       executable_short_name  => 'XXARSIRCIPLDR',
                       executable_application => 'XBOL',
                       use_in_srs             => 'Y',
                       output_type            => 'TEXT');

  fnd_program.parameter(program_short_name => 'XXARSIRCIPLDR', application => 'XBOL', sequence => 10,
                        parameter => 'P_PATH_FILE', description => 'Ruta completa del archivo de padron',
                        value_set => '100 Characters', default_type => 'Constant',
                        default_value => '/interface/j_aaaa/PAAA1I/incoming/SIRCIP_AAAAMM.txt',
                        required => 'Y', display_size => 60,
                        description_size => 50, concatenated_description_size => 50, prompt => 'Archivo (ruta completa)');

  FOR g IN (SELECT DISTINCT rg.request_group_name, ga.application_short_name
              FROM fnd_concurrent_programs cp, fnd_request_group_units u, fnd_request_groups rg, fnd_application ga
             WHERE cp.concurrent_program_name = 'XXARSIRCIPPAD'
               AND u.request_unit_type = 'P'
               AND u.unit_application_id = cp.application_id
               AND u.request_unit_id = cp.concurrent_program_id
               AND rg.request_group_id = u.request_group_id
               AND rg.application_id = u.application_id
               AND ga.application_id = rg.application_id) LOOP
    fnd_program.add_to_group('XXARSIRCIPLDR', 'XBOL', g.request_group_name, g.application_short_name);
    p('Agregado al grupo ' || g.request_group_name);
  END LOOP;
  COMMIT;
  p('OK');
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    p('ERROR: ' || SQLERRM || ' ' || fnd_program.message);
END;
/

PROMPT >>> 4. Validacion: tabla, sinonimo y concurrente
SELECT owner, object_name, object_type, status FROM dba_objects
 WHERE object_name = 'XX_SIRCIP_PADRON_STG' ORDER BY owner;
SELECT p.concurrent_program_name, e.execution_method_code, e.execution_file_name, p.enabled_flag
  FROM fnd_concurrent_programs p, fnd_executables e
 WHERE p.concurrent_program_name = 'XXARSIRCIPLDR'
   AND e.executable_id = p.executable_id AND e.application_id = p.executable_application_id;
SELECT p.concurrent_program_name, rg.request_group_name
  FROM fnd_concurrent_programs p, fnd_request_group_units u, fnd_request_groups rg
 WHERE p.concurrent_program_name = 'XXARSIRCIPLDR'
   AND u.request_unit_type = 'P' AND u.unit_application_id = p.application_id
   AND u.request_unit_id = p.concurrent_program_id
   AND rg.request_group_id = u.request_group_id AND rg.application_id = u.application_id;

PROMPT >>> 5. Ruta de XBOL_TOP (donde va el ctl: <basepath>/bin)
SELECT a.application_short_name, a.basepath FROM fnd_application a WHERE a.application_short_name = 'XBOL';

PROMPT ===== FIN =====
SPOOL OFF
