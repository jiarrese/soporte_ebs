/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 04a_concurrentes.sql ***
   SIRCIP - Vicentin - PASO 4: Registro de concurrentes (aplicacion XBOL)
   Requiere paso3. Correr con F5 en TOAD. Re-ejecutable (borra y recrea).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso4_concurrentes.txt
   Crea:
     XXARSIRCIPPAD  "XX AR SIRCIP Proceso de Padron"   -> XX_SIRCIP_PKG.PROCESO_PADRON
        P_ARCHIVO (nombre del archivo en /interface/.../incoming, opcional)
        P_PERIODO (AAAAMM, opcional si se informa archivo)
        P_CATEGORIA (default TOPSI)  P_CUIT (opcional)  P_MODO_BORRADOR (default Y)
     XXARSIRCIPDDJJ "XX AR SIRCIP DDJJ Percepciones"   -> XX_SIRCIP_PKG.DDJJ
        P_PERIODO (AAAAMM, default mes anterior)  P_CATEGORIA (default TOPSI)
   Ambos con unidad operativa unica y agregados a los mismos grupos de
   solicitudes que "XX JL AR IIBB SF Proceso de Padron" (XXARIIBBSF).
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso4_concurrentes.txt

PROMPT >>> 1. Registro de ejecutables, programas y parametros
DECLARE
  PROCEDURE p (t IN VARCHAR2) IS BEGIN dbms_output.put_line(t); END;
BEGIN
  fnd_program.set_session_mode('customer_data');

  -- limpieza (re-ejecucion)
  IF fnd_program.program_exists('XXARSIRCIPPAD', 'XBOL') THEN
    fnd_program.delete_program('XXARSIRCIPPAD', 'XBOL'); p('Borrado programa XXARSIRCIPPAD');
  END IF;
  IF fnd_program.program_exists('XXARSIRCIPDDJJ', 'XBOL') THEN
    fnd_program.delete_program('XXARSIRCIPDDJJ', 'XBOL'); p('Borrado programa XXARSIRCIPDDJJ');
  END IF;
  IF fnd_program.executable_exists('XXARSIRCIPPAD', 'XBOL') THEN
    fnd_program.delete_executable('XXARSIRCIPPAD', 'XBOL'); p('Borrado ejecutable XXARSIRCIPPAD');
  END IF;
  IF fnd_program.executable_exists('XXARSIRCIPDDJJ', 'XBOL') THEN
    fnd_program.delete_executable('XXARSIRCIPDDJJ', 'XBOL'); p('Borrado ejecutable XXARSIRCIPDDJJ');
  END IF;

  -- ejecutables
  fnd_program.executable(executable          => 'XX AR SIRCIP Proceso de Padron',
                         application         => 'XBOL',
                         short_name          => 'XXARSIRCIPPAD',
                         description         => 'SIRCIP: carga padron COMARB y genera excepciones LTE',
                         execution_method    => 'PL/SQL Stored Procedure',
                         execution_file_name => 'XX_SIRCIP_PKG.PROCESO_PADRON');
  fnd_program.executable(executable          => 'XX AR SIRCIP DDJJ Percepciones',
                         application         => 'XBOL',
                         short_name          => 'XXARSIRCIPDDJJ',
                         description         => 'SIRCIP: archivo DDJJ mensual de percepciones',
                         execution_method    => 'PL/SQL Stored Procedure',
                         execution_file_name => 'XX_SIRCIP_PKG.DDJJ');
  p('Ejecutables creados');

  -- programa padron
  fnd_program.register(program                => 'XX AR SIRCIP Proceso de Padron',
                       application            => 'XBOL',
                       enabled                => 'Y',
                       short_name             => 'XXARSIRCIPPAD',
                       description            => 'SIRCIP: carga padron COMARB y genera excepciones LTE por sitio de entrega',
                       executable_short_name  => 'XXARSIRCIPPAD',
                       executable_application => 'XBOL',
                       use_in_srs             => 'Y',
                       output_type            => 'TEXT');
  fnd_program.parameter(program_short_name => 'XXARSIRCIPPAD', application => 'XBOL', sequence => 10,
                        parameter => 'P_ARCHIVO', description => 'Nombre del archivo en el directorio de entrada (vacio = usar padron ya cargado)',
                        value_set => '100 Characters', required => 'N', display_size => 50,
                        description_size => 50, concatenated_description_size => 50, prompt => 'Archivo padron');
  fnd_program.parameter(program_short_name => 'XXARSIRCIPPAD', application => 'XBOL', sequence => 20,
                        parameter => 'P_PERIODO', description => 'Periodo AAAAMM',
                        value_set => '100 Characters', required => 'N', display_size => 6,
                        description_size => 50, concatenated_description_size => 50, prompt => 'Periodo (AAAAMM)');
  fnd_program.parameter(program_short_name => 'XXARSIRCIPPAD', application => 'XBOL', sequence => 30,
                        parameter => 'P_CATEGORIA', description => 'Categoria Latin Tax Engine',
                        value_set => '100 Characters', default_type => 'Constant', default_value => 'TOPSI',
                        required => 'Y', display_size => 10,
                        description_size => 50, concatenated_description_size => 50, prompt => 'Categoria');
  fnd_program.parameter(program_short_name => 'XXARSIRCIPPAD', application => 'XBOL', sequence => 40,
                        parameter => 'P_CUIT', description => 'CUIT (11 digitos) para procesar un solo cliente',
                        value_set => '100 Characters', required => 'N', display_size => 11,
                        description_size => 50, concatenated_description_size => 50, prompt => 'CUIT');
  fnd_program.parameter(program_short_name => 'XXARSIRCIPPAD', application => 'XBOL', sequence => 50,
                        parameter => 'P_MODO_BORRADOR', description => 'Y = solo simula y deja log',
                        value_set => '100 Characters', default_type => 'Constant', default_value => 'Y',
                        required => 'Y', display_size => 1,
                        description_size => 50, concatenated_description_size => 50, prompt => 'Modo borrador (Y/N)');
  p('Programa XXARSIRCIPPAD creado');

  -- programa DDJJ
  fnd_program.register(program                => 'XX AR SIRCIP DDJJ Percepciones',
                       application            => 'XBOL',
                       enabled                => 'Y',
                       short_name             => 'XXARSIRCIPDDJJ',
                       description            => 'SIRCIP: genera el TXT de la DDJJ mensual (17 campos COMARB)',
                       executable_short_name  => 'XXARSIRCIPDDJJ',
                       executable_application => 'XBOL',
                       use_in_srs             => 'Y',
                       output_type            => 'TEXT');
  fnd_program.parameter(program_short_name => 'XXARSIRCIPDDJJ', application => 'XBOL', sequence => 10,
                        parameter => 'P_PERIODO', description => 'Periodo AAAAMM',
                        value_set => '100 Characters', default_type => 'SQL Statement',
                        default_value => 'SELECT TO_CHAR(ADD_MONTHS(SYSDATE,-1),''YYYYMM'') FROM DUAL',
                        required => 'Y', display_size => 6,
                        description_size => 50, concatenated_description_size => 50, prompt => 'Periodo (AAAAMM)');
  fnd_program.parameter(program_short_name => 'XXARSIRCIPDDJJ', application => 'XBOL', sequence => 20,
                        parameter => 'P_CATEGORIA', description => 'Categoria Latin Tax Engine',
                        value_set => '100 Characters', default_type => 'Constant', default_value => 'TOPSI',
                        required => 'Y', display_size => 10,
                        description_size => 50, concatenated_description_size => 50, prompt => 'Categoria');
  p('Programa XXARSIRCIPDDJJ creado');

  -- grupos de solicitudes: los mismos que el padron Santa Fe
  FOR g IN (SELECT DISTINCT rg.request_group_name, ga.application_short_name
              FROM fnd_concurrent_programs cp, fnd_application ca,
                   fnd_request_group_units u, fnd_request_groups rg, fnd_application ga
             WHERE cp.concurrent_program_name = 'XXARIIBBSF'
               AND ca.application_id = cp.application_id
               AND ca.application_short_name = 'XBOL'
               AND u.request_unit_type = 'P'
               AND u.unit_application_id = cp.application_id
               AND u.request_unit_id = cp.concurrent_program_id
               AND rg.request_group_id = u.request_group_id
               AND rg.application_id = u.application_id
               AND ga.application_id = rg.application_id) LOOP
    BEGIN
      fnd_program.add_to_group('XXARSIRCIPPAD', 'XBOL', g.request_group_name, g.application_short_name);
      fnd_program.add_to_group('XXARSIRCIPDDJJ', 'XBOL', g.request_group_name, g.application_short_name);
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

PROMPT >>> 2. Unidad operativa unica (MOAC) para ambos programas
UPDATE fnd_concurrent_programs
   SET multi_org_category = 'S'
 WHERE concurrent_program_name IN ('XXARSIRCIPPAD', 'XXARSIRCIPDDJJ');
COMMIT;

PROMPT >>> 3. Validacion: programas, ejecutables y parametros
SELECT p.concurrent_program_name corto, t.user_concurrent_program_name nombre, p.enabled_flag,
       p.multi_org_category, e.execution_method_code, e.execution_file_name
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl t, fnd_executables e
 WHERE p.concurrent_program_name IN ('XXARSIRCIPPAD', 'XXARSIRCIPDDJJ')
   AND t.concurrent_program_id = p.concurrent_program_id
   AND t.application_id = p.application_id
   AND t.language = 'US'
   AND e.executable_id = p.executable_id
   AND e.application_id = p.executable_application_id;

SELECT p.concurrent_program_name corto, u.column_seq_num, u.end_user_column_name parametro,
       u.required_flag, u.default_type, u.default_value, s.flex_value_set_name
  FROM fnd_concurrent_programs p, fnd_descr_flex_column_usages u, fnd_flex_value_sets s
 WHERE p.concurrent_program_name IN ('XXARSIRCIPPAD', 'XXARSIRCIPDDJJ')
   AND u.application_id = p.application_id
   AND u.descriptive_flexfield_name = '$SRS$.' || p.concurrent_program_name
   AND s.flex_value_set_id (+) = u.flex_value_set_id
 ORDER BY 1, 2;

PROMPT >>> 4. Validacion: grupos de solicitudes
SELECT p.concurrent_program_name corto, rg.request_group_name grupo
  FROM fnd_concurrent_programs p, fnd_request_group_units u, fnd_request_groups rg
 WHERE p.concurrent_program_name IN ('XXARSIRCIPPAD', 'XXARSIRCIPDDJJ', 'XXARIIBBSF')
   AND u.request_unit_type = 'P'
   AND u.unit_application_id = p.application_id
   AND u.request_unit_id = p.concurrent_program_id
   AND rg.request_group_id = u.request_group_id
   AND rg.application_id = u.application_id
 ORDER BY 2, 1;

PROMPT ===== FIN =====
SPOOL OFF
