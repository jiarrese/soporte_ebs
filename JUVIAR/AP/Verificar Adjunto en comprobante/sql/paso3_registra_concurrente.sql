/* =====================================================================
   Reporte AP "XX AP Facturas sin Adjunto (Excel)" - JUVIAR (164) / ENAV (1285)
   PASO 3 de 4: registra XXAPSADJ -> XX_AP_FACT_SIN_ADJUNTO_PK.REPORTE (como APPS, F5)
   Re-ejecutable (borra y recrea solo este programa). Salida XML, Multi-Org Unica.
     P_FECHA_DESDE (FND_STANDARD_DATE, oblig.)  P_FECHA_HASTA  P_USUARIO (contiene)
   Al final lista responsabilidades JUVIAR/ENAV y su grupo -> paso4 (add_to_group).
   Manual despues: XML Publisher -> Definicion de datos XXAPSADJ (Business Online)
                   y Plantilla XXAPSADJ tipo Excel (xmlp\XXAPSADJ.xls guardado por Excel)
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\JUVIAR\AP\Verificar Adjunto en comprobante\salidas\paso3_registra_concurrente.txt"

PROMPT >>> 1. Registro del ejecutable, programa y parametros
BEGIN
  fnd_program.set_session_mode('customer_data');
  IF fnd_program.program_exists('XXAPSADJ', 'XBOL') THEN
    fnd_program.delete_program('XXAPSADJ', 'XBOL');
  END IF;
  IF fnd_program.executable_exists('XXAPSADJ', 'XBOL') THEN
    fnd_program.delete_executable('XXAPSADJ', 'XBOL');
  END IF;
  fnd_program.executable(executable          => 'XX AP Facturas sin Adjunto (Excel)',
                         application         => 'XBOL',
                         short_name          => 'XXAPSADJ',
                         description         => 'Facturas AP sin documentacion adjunta',
                         execution_method    => 'PL/SQL Stored Procedure',
                         execution_file_name => 'XX_AP_FACT_SIN_ADJUNTO_PK.REPORTE');
  fnd_program.register(program                => 'XX AP Facturas sin Adjunto (Excel)',
                       application            => 'XBOL',
                       enabled                => 'Y',
                       short_name             => 'XXAPSADJ',
                       description            => 'Facturas AP sin documentacion adjunta (Excel)',
                       executable_short_name  => 'XXAPSADJ',
                       executable_application => 'XBOL',
                       use_in_srs             => 'Y',
                       output_type            => 'XML');
  fnd_program.parameter(program_short_name => 'XXAPSADJ', application => 'XBOL', sequence => 10,
                        parameter => 'P_FECHA_DESDE', description => 'Fecha factura desde',
                        value_set => 'FND_STANDARD_DATE', required => 'Y', display_size => 11,
                        description_size => 50, concatenated_description_size => 50,
                        prompt => 'Fecha Factura Desde');
  fnd_program.parameter(program_short_name => 'XXAPSADJ', application => 'XBOL', sequence => 20,
                        parameter => 'P_FECHA_HASTA', description => 'Fecha factura hasta',
                        value_set => 'FND_STANDARD_DATE', required => 'N', display_size => 11,
                        description_size => 50, concatenated_description_size => 50,
                        prompt => 'Fecha Factura Hasta');
  fnd_program.parameter(program_short_name => 'XXAPSADJ', application => 'XBOL', sequence => 30,
                        parameter => 'P_USUARIO', description => 'Usuario que cargo (contiene)',
                        value_set => '100 Characters', required => 'N', display_size => 30,
                        description_size => 50, concatenated_description_size => 50,
                        prompt => 'Usuario (contiene)');
  UPDATE fnd_concurrent_programs
     SET multi_org_category = 'S'
   WHERE concurrent_program_name = 'XXAPSADJ';
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE_APPLICATION_ERROR(-20001, SQLERRM || ' ' || fnd_program.message);
END;
/

PROMPT >>> 2. Validacion: programa y ejecutable
SELECT p.concurrent_program_name corto, t.user_concurrent_program_name nombre, p.enabled_flag,
       p.output_file_type, p.multi_org_category, e.execution_method_code, e.execution_file_name
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl t, fnd_executables e
 WHERE p.concurrent_program_name = 'XXAPSADJ'
   AND t.concurrent_program_id = p.concurrent_program_id
   AND t.application_id = p.application_id
   AND t.language = 'US'
   AND e.executable_id = p.executable_id
   AND e.application_id = p.executable_application_id;

PROMPT >>> 3. Validacion: parametros
SELECT p.concurrent_program_name corto, u.column_seq_num, u.end_user_column_name parametro,
       u.required_flag, u.default_type, u.default_value
  FROM fnd_concurrent_programs p, fnd_descr_flex_column_usages u
 WHERE p.concurrent_program_name = 'XXAPSADJ'
   AND u.application_id = p.application_id
   AND u.descriptive_flexfield_name = '$SRS$.' || p.concurrent_program_name
 ORDER BY 2;

PROMPT >>> 4. Responsabilidades JUVIAR/ENAV y su grupo de solicitudes (para paso4)
SELECT frv.responsibility_name, fa.application_short_name resp_app,
       frg.request_group_name, fag.application_short_name rg_app,
       (SELECT COUNT(*) FROM fnd_responsibility fr2
         WHERE fr2.request_group_id = fr.request_group_id
           AND fr2.group_application_id = fr.group_application_id) resp_que_comparten
  FROM fnd_responsibility fr, fnd_responsibility_vl frv, fnd_application fa,
       fnd_request_groups frg, fnd_application fag
 WHERE frv.responsibility_id = fr.responsibility_id
   AND frv.application_id = fr.application_id
   AND fa.application_id = fr.application_id
   AND frg.request_group_id (+) = fr.request_group_id
   AND frg.application_id (+) = fr.group_application_id
   AND fag.application_id (+) = frg.application_id
   AND (UPPER(frv.responsibility_name) LIKE '%JUVIAR%' OR UPPER(frv.responsibility_name) LIKE '%ENAV%')
   AND NVL(fr.end_date, SYSDATE + 1) > SYSDATE
 ORDER BY frv.responsibility_name;

PROMPT ===== FIN =====
SPOOL OFF
