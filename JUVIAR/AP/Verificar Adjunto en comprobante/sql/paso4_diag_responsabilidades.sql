/* =====================================================================
   Reporte AP "XX AP Facturas sin Adjunto (Excel)" - JUVIAR (164) / ENAV (1285)
   PASO 4 de 5: diagnostico (solo lectura) de responsabilidades AP de JUVIAR/ENAV
   y sus grupos de solicitudes -> con esto se arma paso5 (add_to_group).
   (en paso3 el bloque 4 salio vacio: fnd_responsibility_vl filtra por idioma de sesion)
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

SPOOL "D:\soporte_ebs\JUVIAR\AP\Verificar Adjunto en comprobante\salidas\paso4_diag_responsabilidades.txt"

PROMPT >>> 1. Responsabilidades con JUVIAR/ENAV en el nombre (cualquier idioma)
SELECT DISTINCT fr.responsibility_id, frt.responsibility_name, frt.language,
       fa.application_short_name resp_app, frg.request_group_name, fag.application_short_name rg_app,
       (SELECT COUNT(*) FROM fnd_responsibility fr2
         WHERE fr2.request_group_id = fr.request_group_id
           AND fr2.group_application_id = fr.group_application_id) resp_que_comparten
  FROM fnd_responsibility fr, fnd_responsibility_tl frt, fnd_application fa,
       fnd_request_groups frg, fnd_application fag
 WHERE frt.responsibility_id = fr.responsibility_id
   AND frt.application_id = fr.application_id
   AND fa.application_id = fr.application_id
   AND frg.request_group_id (+) = fr.request_group_id
   AND frg.application_id (+) = fr.group_application_id
   AND fag.application_id (+) = frg.application_id
   AND (UPPER(frt.responsibility_name) LIKE '%JUVIAR%' OR UPPER(frt.responsibility_name) LIKE '%ENAV%')
   AND NVL(fr.end_date, SYSDATE + 1) > SYSDATE
 ORDER BY 2;

PROMPT >>> 2. Responsabilidades con MO: Perfil de Seguridad que incluye 164/1285
SELECT DISTINCT fr.responsibility_id, frt.responsibility_name, fa.application_short_name resp_app,
       psp.security_profile_name, pso.organization_id org_id,
       frg.request_group_name, fag.application_short_name rg_app,
       (SELECT COUNT(*) FROM fnd_responsibility fr2
         WHERE fr2.request_group_id = fr.request_group_id
           AND fr2.group_application_id = fr.group_application_id) resp_que_comparten
  FROM fnd_profile_options fpo, fnd_profile_option_values fpov,
       per_security_profiles psp, per_security_organizations pso,
       fnd_responsibility fr, fnd_responsibility_tl frt, fnd_application fa,
       fnd_request_groups frg, fnd_application fag
 WHERE fpo.profile_option_name = 'XLA_MO_SECURITY_PROFILE_LEVEL'
   AND fpov.profile_option_id = fpo.profile_option_id
   AND fpov.application_id = fpo.application_id
   AND fpov.level_id = 10003
   AND psp.security_profile_id = TO_NUMBER(fpov.profile_option_value)
   AND pso.security_profile_id = psp.security_profile_id
   AND pso.organization_id IN (164, 1285)
   AND fr.responsibility_id = fpov.level_value
   AND fr.application_id = fpov.level_value_application_id
   AND frt.responsibility_id = fr.responsibility_id
   AND frt.application_id = fr.application_id
   AND frt.language = 'ESA'
   AND fa.application_id = fr.application_id
   AND fa.application_short_name = 'SQLAP'
   AND frg.request_group_id (+) = fr.request_group_id
   AND frg.application_id (+) = fr.group_application_id
   AND fag.application_id (+) = frg.application_id
   AND NVL(fr.end_date, SYSDATE + 1) > SYSDATE
 ORDER BY 2;

PROMPT >>> 3. Responsabilidades AP con ORG_ID 164/1285 (cualquier nivel de perfil)
SELECT DISTINCT fr.responsibility_id, frt.responsibility_name, fpo.profile_option_name,
       fpov.profile_option_value, frg.request_group_name
  FROM fnd_profile_options fpo, fnd_profile_option_values fpov,
       fnd_responsibility fr, fnd_responsibility_tl frt, fnd_request_groups frg
 WHERE fpo.profile_option_name IN ('ORG_ID', 'DEFAULT_ORG_ID')
   AND fpov.profile_option_id = fpo.profile_option_id
   AND fpov.application_id = fpo.application_id
   AND fpov.level_id = 10003
   AND fpov.profile_option_value IN ('164', '1285')
   AND fr.responsibility_id = fpov.level_value
   AND frt.responsibility_id = fr.responsibility_id
   AND frt.application_id = fr.application_id
   AND frt.language = 'ESA'
   AND frg.request_group_id (+) = fr.request_group_id
   AND frg.application_id (+) = fr.group_application_id
 ORDER BY 2;

PROMPT >>> 4. Responsabilidades AP que usa CELIZONDO
SELECT DISTINCT fu.user_name, frt.responsibility_name, frg.request_group_name,
       furg.start_date, furg.end_date
  FROM fnd_user fu, fnd_user_resp_groups_direct furg, fnd_responsibility fr,
       fnd_responsibility_tl frt, fnd_request_groups frg
 WHERE fu.user_name IN ('CELIZONDO', 'AELIZONDO')
   AND furg.user_id = fu.user_id
   AND fr.responsibility_id = furg.responsibility_id
   AND fr.application_id = furg.responsibility_application_id
   AND frt.responsibility_id = fr.responsibility_id
   AND frt.application_id = fr.application_id
   AND frt.language = 'ESA'
   AND frg.request_group_id (+) = fr.request_group_id
   AND frg.application_id (+) = fr.group_application_id
 ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
