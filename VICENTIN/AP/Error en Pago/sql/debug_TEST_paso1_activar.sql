-- =====================================================================
-- DEBUG en TEST (TAAA1I) - PASO 1: ACTIVAR
-- Orden: 1) este script  2) reproducir el pago en TEST con el usuario ORACLE
--        3) debug_TEST_paso2_leer.sql  4) debug_TEST_paso3_desactivar.sql
-- Setea a nivel USUARIO (ORACLE) los perfiles de debug custom (XX_DEBUG_*)
-- y de FND log (AFLOG_*). SOLO TEST. Hace COMMIT.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\debug_TEST_paso1_activar.txt"

PROMPT >>> 0. Base (tiene que ser TEST)
SELECT name, created FROM v$database;

PROMPT >>> 1. Perfiles de debug: existencia y valores actuales (todos los niveles)
SELECT po.profile_option_name, pv.level_id, pv.level_value, pv.profile_option_value
  FROM fnd_profile_options po
  LEFT JOIN fnd_profile_option_values pv ON pv.profile_option_id = po.profile_option_id
                                        AND pv.application_id = po.application_id
 WHERE po.profile_option_name IN ('XX_DEBUG_ENABLED','XX_DEBUG_OUTPUT','XX_DEBUG_LEVEL',
                                  'XX_DEBUG_MSG_LENGTH','AFLOG_ENABLED','AFLOG_LEVEL','AFLOG_MODULE')
 ORDER BY po.profile_option_name, pv.level_id;

PROMPT >>> 2. Activo los perfiles a nivel usuario ORACLE
DECLARE
  v_user_id NUMBER;
  PROCEDURE p(p_name VARCHAR2, p_value VARCHAR2) IS
    v_ok BOOLEAN;
  BEGIN
    v_ok := fnd_profile.save(p_name, p_value, 'USER', v_user_id);
    dbms_output.put_line(RPAD(p_name, 25) || ' = ' || RPAD(p_value, 10) || ' -> ' ||
                         CASE WHEN v_ok THEN 'OK' ELSE 'ERROR' END);
  END;
BEGIN
  SELECT user_id INTO v_user_id FROM fnd_user WHERE user_name = 'ORACLE';
  p('XX_DEBUG_ENABLED',    'Y');
  p('XX_DEBUG_OUTPUT',     'TABLE');
  p('XX_DEBUG_LEVEL',      '9');
  p('XX_DEBUG_MSG_LENGTH', '4000');
  p('AFLOG_ENABLED',       'Y');
  p('AFLOG_LEVEL',         '1');
  p('AFLOG_MODULE',        '%');
  COMMIT;
END;
/

PROMPT >>> 3. Valores despues del cambio (nivel usuario = 10004)
SELECT po.profile_option_name, pv.level_id, pv.level_value, pv.profile_option_value
  FROM fnd_profile_options po
  JOIN fnd_profile_option_values pv ON pv.profile_option_id = po.profile_option_id
                                   AND pv.application_id = po.application_id
 WHERE po.profile_option_name IN ('XX_DEBUG_ENABLED','XX_DEBUG_OUTPUT','XX_DEBUG_LEVEL',
                                  'XX_DEBUG_MSG_LENGTH','AFLOG_ENABLED','AFLOG_LEVEL','AFLOG_MODULE')
   AND pv.level_id = 10004
   AND pv.level_value = (SELECT user_id FROM fnd_user WHERE user_name = 'ORACLE')
 ORDER BY po.profile_option_name;

PROMPT >>> 4. Donde escribe el debug de la localizacion (JL_ZZ_AP_EXT_AWT_UTIL.Debug)
SELECT line || ': ' || RTRIM(text, CHR(10)) txt
  FROM dba_source
 WHERE owner = 'APPS'
   AND name = 'JL_ZZ_AP_EXT_AWT_UTIL'
   AND type = 'PACKAGE BODY'
   AND line BETWEEN (SELECT MIN(line) FROM dba_source
                      WHERE owner = 'APPS' AND name = 'JL_ZZ_AP_EXT_AWT_UTIL' AND type = 'PACKAGE BODY'
                        AND UPPER(text) LIKE '%PROCEDURE DEBUG%')
                AND (SELECT MIN(line) FROM dba_source
                      WHERE owner = 'APPS' AND name = 'JL_ZZ_AP_EXT_AWT_UTIL' AND type = 'PACKAGE BODY'
                        AND UPPER(text) LIKE '%PROCEDURE DEBUG%') + 40
 ORDER BY line;

PROMPT >>> 5. Marca de tiempo antes de reproducir
SELECT TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') inicio,
       (SELECT MAX(log_sequence) FROM fnd_log_messages) max_log_seq
  FROM dual;

PROMPT ===== FIN =====
SPOOL OFF
