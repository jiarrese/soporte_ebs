-- =====================================================================
-- 06_registro_concurrente.sql   (APPS, TAAA1I / PAAA1I)  -- F5 en Toad
-- Registra el concurrente "XX Sourced - Importar OC desde SIC" (XX_SRC_PO_IMP, app XBOL)
-- y lo agrega al grupo de solicitudes "All Reports" (PO), que usan las responsabilidades
-- de Compras de la OU 83, entre ellas "VIC PO Concurrentes Programados" (desde donde se
-- programa). Re-ejecutable: si ya existe no lo vuelve a crear.
-- Programación sugerida (desde "VIC PO Concurrentes Programados"): cada 15 minutos,
-- "a partir del fin de la anterior", parámetros por defecto.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\06_registro_concurrente.txt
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
COLUMN resultado       FORMAT A150
COLUMN programa        FORMAT A45
COLUMN execution_file  FORMAT A30
COLUMN parametro       FORMAT A22
COLUMN prompt          FORMAT A22
COLUMN grupo           FORMAT A20
COLUMN responsabilidad FORMAT A45
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\06_registro_concurrente.txt"

-- Idioma base (US): FND_PROGRAM crea las traducciones a partir del idioma de sesión
ALTER SESSION SET NLS_LANGUAGE = 'AMERICAN';

PROMPT >>> 1. Registro
VARIABLE res VARCHAR2(4000)
DECLARE
  PROCEDURE add (p VARCHAR2) IS BEGIN :res := SUBSTR(:res || p || ' | ', 1, 4000); END;
BEGIN
  :res := NULL;
  IF fnd_program.executable_exists('XX_SRC_PO_IMP', 'XBOL') THEN
    add('Ejecutable ya existe');
  ELSE
    fnd_program.executable(
        executable          => 'XX Sourced - Importar OC desde SIC',
        application         => 'XBOL',
        short_name          => 'XX_SRC_PO_IMP',
        description         => 'Importa OC adjudicadas en Sourced creando la OC desde la SIC (Autocreate)',
        execution_method    => 'PL/SQL Stored Procedure',
        execution_file_name => 'XX_SRC_PO_IMP_PKG.MAIN');
    add('Ejecutable creado');
  END IF;

  IF fnd_program.program_exists('XX_SRC_PO_IMP', 'XBOL') THEN
    add('Programa ya existe');
  ELSE
    fnd_program.register(
        program                  => 'XX Sourced - Importar OC desde SIC',
        application              => 'XBOL',
        enabled                  => 'Y',
        short_name               => 'XX_SRC_PO_IMP',
        description              => 'Importa OC adjudicadas en Sourced creando la OC desde la SIC (Autocreate)',
        executable_short_name    => 'XX_SRC_PO_IMP',
        executable_application   => 'XBOL',
        use_in_srs               => 'Y',
        run_alone                => 'N',
        output_type              => 'TEXT',
        save_output              => 'Y',
        print                    => 'N');
    -- no correr dos veces en paralelo (incompatible consigo mismo)
    BEGIN
      fnd_program.incompatibility(
          program_short_name  => 'XX_SRC_PO_IMP', application => 'XBOL',
          inc_prog_short_name => 'XX_SRC_PO_IMP', inc_prog_application => 'XBOL');
      add('Incompatible consigo mismo');
    EXCEPTION
      WHEN OTHERS THEN add('Aviso incompatibilidad: ' || SQLERRM);
    END;

    fnd_program.parameter(
        program_short_name => 'XX_SRC_PO_IMP', application => 'XBOL', sequence => 10,
        parameter => 'P_SOURCED_PO_ID', description => 'Id de OC en Sourced (vacío = todas las pendientes)',
        value_set => 'FND_NUMBER', required => 'N',
        display_size => 15, description_size => 50, concatenated_description_size => 25,
        prompt => 'Id OC Sourced', token => NULL);
    fnd_program.parameter(
        program_short_name => 'XX_SRC_PO_IMP', application => 'XBOL', sequence => 20,
        parameter => 'P_REPROCESAR_ERRORES', description => 'Vuelve a procesar las OC en ERROR',
        value_set => 'Yes_No', default_type => 'Constant', default_value => 'No', required => 'Y',
        display_size => 3, description_size => 50, concatenated_description_size => 25,
        prompt => 'Reprocesar errores', token => NULL);
    fnd_program.parameter(
        program_short_name => 'XX_SRC_PO_IMP', application => 'XBOL', sequence => 30,
        parameter => 'P_APROBAR', description => 'Vacío = APROBAR de la lookup XX_SRC_PARAMETROS',
        value_set => 'Yes_No', required => 'N',
        display_size => 3, description_size => 50, concatenated_description_size => 25,
        prompt => 'Iniciar aprobación', token => NULL);
    add('Programa y parámetros creados');
  END IF;

  IF fnd_program.program_in_group('XX_SRC_PO_IMP', 'XBOL', 'All Reports', 'PO') THEN
    add('Ya está en el grupo All Reports (PO)');
  ELSE
    fnd_program.add_to_group(
        program_short_name  => 'XX_SRC_PO_IMP',
        program_application => 'XBOL',
        request_group       => 'All Reports',
        group_application   => 'PO');
    add('Agregado al grupo All Reports (PO)');
  END IF;

  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    add('ERROR: ' || SQLERRM || ' / ' || fnd_program.message);
END;
/
PRINT res

PROMPT >>> 2. Programa y ejecutable
SELECT p.concurrent_program_name, pt.user_concurrent_program_name programa, e.executable_name,
       e.execution_file_name execution_file, p.enabled_flag, p.output_file_type
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, fnd_executables e
 WHERE p.concurrent_program_name = 'XX_SRC_PO_IMP'
   AND pt.concurrent_program_id = p.concurrent_program_id
   AND pt.application_id = p.application_id
   AND pt.language = 'US'
   AND e.executable_id = p.executable_id
   AND e.application_id = p.executable_application_id;

PROMPT >>> 3. Parámetros (deben ser 3)
SELECT u.column_seq_num seq, u.end_user_column_name parametro, t.form_left_prompt prompt,
       u.required_flag, u.default_value
  FROM fnd_descr_flex_col_usage_tl t, fnd_descr_flex_column_usages u
 WHERE u.descriptive_flexfield_name = '$SRS$.XX_SRC_PO_IMP'
   AND t.descriptive_flexfield_name = u.descriptive_flexfield_name
   AND t.application_id = u.application_id
   AND t.descriptive_flex_context_code = u.descriptive_flex_context_code
   AND t.application_column_name = u.application_column_name
   AND t.language = 'US'
 ORDER BY u.column_seq_num;

PROMPT >>> 4. Responsabilidades de Compras OU 83 que lo pueden lanzar
SELECT rt.responsibility_name responsabilidad, g.request_group_name grupo
  FROM fnd_request_group_units gu, fnd_request_groups g, fnd_concurrent_programs p,
       fnd_responsibility r, fnd_responsibility_tl rt
 WHERE p.concurrent_program_name = 'XX_SRC_PO_IMP'
   AND gu.request_unit_type = 'P'
   AND gu.request_unit_id = p.concurrent_program_id
   AND gu.unit_application_id = p.application_id
   AND g.request_group_id = gu.request_group_id AND g.application_id = gu.application_id
   AND r.request_group_id = g.request_group_id AND r.group_application_id = g.application_id
   AND rt.responsibility_id = r.responsibility_id AND rt.application_id = r.application_id
   AND rt.language = 'US'
   AND rt.responsibility_name IN ('VIC PO Concurrentes Programados', 'VIC PO Super Usuario Vicentin')
 ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF

/* Migración: este mismo script corre en PAAA1I (no hace falta FNDLOAD). */
