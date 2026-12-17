/* SIRCIP - BUYANOR - PASO 23b: DESACTIVA el log de debug del usuario JARRESE (borra los valores a nivel usuario). */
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
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso23b_debug_off.txt

PROMPT >>> Desactivar
DECLARE
  v_uid NUMBER; v1 BOOLEAN; v2 BOOLEAN; v3 BOOLEAN;
BEGIN
  SELECT user_id INTO v_uid FROM fnd_user WHERE user_name = 'JARRESE';
  v1 := fnd_profile.save('AFLOG_ENABLED', NULL, 'USER', v_uid);
  v2 := fnd_profile.save('AFLOG_LEVEL', NULL, 'USER', v_uid);
  v3 := fnd_profile.save('AFLOG_MODULE', NULL, 'USER', v_uid);
  COMMIT;
END;
/

PROMPT >>> Valores a nivel usuario (JARRESE)
SELECT o.profile_option_name, t.user_profile_option_name, v.profile_option_value
  FROM fnd_profile_options o, fnd_profile_options_tl t, fnd_profile_option_values v, fnd_user u
 WHERE o.profile_option_name IN ('AFLOG_ENABLED', 'AFLOG_LEVEL', 'AFLOG_MODULE')
   AND t.profile_option_name = o.profile_option_name AND t.language = 'ESA'
   AND u.user_name = 'JARRESE'
   AND v.profile_option_id (+) = o.profile_option_id AND v.application_id (+) = o.application_id
   AND v.level_id (+) = 10004 AND v.level_value (+) = u.user_id
 ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
