/* =====================================================================
   Reporte AP "XX AP Facturas sin Adjunto (Excel)" - JUVIAR (164) / ENAV (1285)
   PASO 5 de 5: agrega XXAPSADJ a los grupos de solicitudes (como APPS, F5)
     XX_AP_DEVENGAMIENTO (XBOL): JUVIAR AP Devengamiento Juviar, ENAV AP Devengamiento,
                                 ENAV AP Devengamiento y Proveedores (+ otras empresas)
     JLAR + AP Reports (JL)    : JUVIAR AP Super Usuario Juviar, ENAV AP Super Usuario Enav (+ otras)
   Re-ejecutable. Las responsabilidades usan perfil ORG_ID (164 / 1285).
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

SPOOL "D:\soporte_ebs\JUVIAR\AP\Verificar Adjunto en comprobante\salidas\paso5_agrega_grupos.txt"

PROMPT >>> 1. Alta en grupos de solicitudes
BEGIN
  fnd_program.set_session_mode('customer_data');
  IF NOT fnd_program.program_in_group('XXAPSADJ', 'XBOL', 'XX_AP_DEVENGAMIENTO', 'XBOL') THEN
    fnd_program.add_to_group('XXAPSADJ', 'XBOL', 'XX_AP_DEVENGAMIENTO', 'XBOL');
  END IF;
  IF NOT fnd_program.program_in_group('XXAPSADJ', 'XBOL', 'JLAR + AP Reports', 'JL') THEN
    fnd_program.add_to_group('XXAPSADJ', 'XBOL', 'JLAR + AP Reports', 'JL');
  END IF;
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE_APPLICATION_ERROR(-20001, SQLERRM || ' ' || fnd_program.message);
END;
/

PROMPT >>> 2. Validacion: grupos donde quedo XXAPSADJ
SELECT p.concurrent_program_name corto, rg.request_group_name grupo, ga.application_short_name rg_app
  FROM fnd_concurrent_programs p, fnd_request_group_units u, fnd_request_groups rg, fnd_application ga
 WHERE p.concurrent_program_name = 'XXAPSADJ'
   AND u.request_unit_type = 'P'
   AND u.unit_application_id = p.application_id
   AND u.request_unit_id = p.concurrent_program_id
   AND rg.request_group_id = u.request_group_id
   AND rg.application_id = u.application_id
   AND ga.application_id = rg.application_id
 ORDER BY 2;

PROMPT >>> 3. Responsabilidades JUVIAR/ENAV desde las que se puede lanzar
SELECT DISTINCT frt.responsibility_name, rg.request_group_name
  FROM fnd_concurrent_programs p, fnd_request_group_units u, fnd_request_groups rg,
       fnd_responsibility fr, fnd_responsibility_tl frt
 WHERE p.concurrent_program_name = 'XXAPSADJ'
   AND u.request_unit_type = 'P'
   AND u.unit_application_id = p.application_id
   AND u.request_unit_id = p.concurrent_program_id
   AND rg.request_group_id = u.request_group_id
   AND rg.application_id = u.application_id
   AND fr.request_group_id = rg.request_group_id
   AND fr.group_application_id = rg.application_id
   AND frt.responsibility_id = fr.responsibility_id
   AND frt.application_id = fr.application_id
   AND frt.language = 'ESA'
   AND (UPPER(frt.responsibility_name) LIKE '%JUVIAR%' OR UPPER(frt.responsibility_name) LIKE '%ENAV%')
 ORDER BY 1;

PROMPT >>> 4. Usuario de Valeria Grigolo y sus responsabilidades AP JUVIAR/ENAV
SELECT fu.user_name, fu.description, frt.responsibility_name, furg.end_date
  FROM fnd_user fu, fnd_user_resp_groups_direct furg, fnd_responsibility_tl frt
 WHERE (UPPER(fu.user_name) LIKE '%GRIGOLO%' OR UPPER(fu.description) LIKE '%GRIGOLO%')
   AND furg.user_id (+) = fu.user_id
   AND frt.responsibility_id (+) = furg.responsibility_id
   AND frt.application_id (+) = furg.responsibility_application_id
   AND frt.language (+) = 'ESA'
 ORDER BY 1, 3;

PROMPT ===== FIN =====
SPOOL OFF
