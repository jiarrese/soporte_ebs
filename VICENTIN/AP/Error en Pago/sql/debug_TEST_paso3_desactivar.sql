-- =====================================================================
-- DEBUG en TEST (TAAA1I) - PASO 3: DESACTIVAR
-- Borra a nivel USUARIO (ORACLE) los perfiles de debug seteados en el paso 1.
-- SOLO TEST. Hace COMMIT.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\debug_TEST_paso3_desactivar.txt"

PROMPT >>> 1. Limpio los perfiles de debug a nivel usuario ORACLE
DECLARE
  v_user_id NUMBER;
  PROCEDURE p(p_name VARCHAR2) IS
    v_ok BOOLEAN;
  BEGIN
    v_ok := fnd_profile.save(p_name, NULL, 'USER', v_user_id);
    dbms_output.put_line(RPAD(p_name, 25) || ' -> ' || CASE WHEN v_ok THEN 'OK' ELSE 'ERROR' END);
  END;
BEGIN
  SELECT user_id INTO v_user_id FROM fnd_user WHERE user_name = 'ORACLE';
  p('XX_DEBUG_ENABLED');
  p('XX_DEBUG_OUTPUT');
  p('XX_DEBUG_LEVEL');
  p('XX_DEBUG_MSG_LENGTH');
  p('AFLOG_ENABLED');
  p('AFLOG_LEVEL');
  p('AFLOG_MODULE');
  COMMIT;
END;
/

PROMPT >>> 2. Verificacion (no deberia quedar nada a nivel usuario)
SELECT po.profile_option_name, pv.profile_option_value
  FROM fnd_profile_options po
  JOIN fnd_profile_option_values pv ON pv.profile_option_id = po.profile_option_id
                                   AND pv.application_id = po.application_id
 WHERE po.profile_option_name IN ('XX_DEBUG_ENABLED','XX_DEBUG_OUTPUT','XX_DEBUG_LEVEL',
                                  'XX_DEBUG_MSG_LENGTH','AFLOG_ENABLED','AFLOG_LEVEL','AFLOG_MODULE')
   AND pv.level_id = 10004
   AND pv.level_value = (SELECT user_id FROM fnd_user WHERE user_name = 'ORACLE');

PROMPT ===== FIN =====
SPOOL OFF
