-- =====================================================================
-- SR 4-0004499130 - Paso 2 (prueba pedida por Oracle) - SOLO TEST
-- 1) Deshabilita el trigger custom BOLINF.XX_AP_AWT_TEMP_DIST_ALL_BIU
-- 2) Activa FND debug (Statement, %) para el usuario ORACLE
-- Despues: cerrar sesion EBS, volver a entrar y pagar la factura
-- 0003-00033045 (id 4791677) con pago rapido. Luego correr el paso 3,
-- que vuelve a habilitar el trigger y apaga el debug.
-- F5 en TOAD, TEST (TAAA1I), como APPS. Se corta si no es TAAA1I.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_trigger_paso2_deshabilitar.txt"

PROMPT >>> 0. Base y hora de inicio (anotar)
SELECT SYS_CONTEXT('USERENV','DB_NAME') db, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') inicio FROM dual;

WHENEVER SQLERROR EXIT
PROMPT >>> 0b. Control de ambiente
BEGIN
  IF SYS_CONTEXT('USERENV','DB_NAME') <> 'TAAA1I' THEN
    RAISE_APPLICATION_ERROR(-20001, 'NO ES TEST (TAAA1I) - SE CANCELA');
  END IF;
END;
/
WHENEVER SQLERROR CONTINUE

PROMPT >>> 1. Deshabilito el trigger custom
ALTER TRIGGER bolinf.xx_ap_awt_temp_dist_all_biu DISABLE;

PROMPT >>> 2. Activo FND debug para ORACLE
DECLARE
  l_uid NUMBER;
  l_ok  BOOLEAN;
BEGIN
  SELECT user_id INTO l_uid FROM fnd_user WHERE user_name = 'ORACLE';
  l_ok := fnd_profile.save('AFLOG_ENABLED', 'Y', 'USER', l_uid);
  l_ok := fnd_profile.save('AFLOG_LEVEL',   '1', 'USER', l_uid);
  l_ok := fnd_profile.save('AFLOG_MODULE',  '%', 'USER', l_uid);
  COMMIT;
END;
/

PROMPT >>> 3. Verificacion
SELECT trigger_name, status FROM dba_triggers
 WHERE owner = 'BOLINF' AND trigger_name = 'XX_AP_AWT_TEMP_DIST_ALL_BIU';
SELECT p.profile_option_name, v.profile_option_value
  FROM fnd_profile_options p, fnd_profile_option_values v, fnd_user u
 WHERE p.profile_option_name IN ('AFLOG_ENABLED','AFLOG_LEVEL','AFLOG_MODULE')
   AND v.profile_option_id = p.profile_option_id AND v.application_id = p.application_id
   AND v.level_id = 10004 AND v.level_value = u.user_id AND u.user_name = 'ORACLE';

PROMPT ===== FIN =====
SPOOL OFF
