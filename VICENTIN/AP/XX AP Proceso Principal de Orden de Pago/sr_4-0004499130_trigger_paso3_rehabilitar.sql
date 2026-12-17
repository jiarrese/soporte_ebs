-- =====================================================================
-- SR 4-0004499130 - Paso 3 - SOLO TEST
-- 1) Vuelve a HABILITAR el trigger custom y apaga el FND debug de ORACLE
-- 2) Muestra el resultado del pago de la factura 4791677
-- 3) Extrae el FND debug de la ultima hora (filtrado, sin ruido de login)
-- F5 en TOAD, TEST (TAAA1I), como APPS. Correr apenas termine la prueba.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 3200
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_trigger_paso3_rehabilitar.txt"

PROMPT >>> 0. Base
SELECT SYS_CONTEXT('USERENV','DB_NAME') db, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fecha FROM dual;

WHENEVER SQLERROR EXIT
BEGIN
  IF SYS_CONTEXT('USERENV','DB_NAME') <> 'TAAA1I' THEN
    RAISE_APPLICATION_ERROR(-20001, 'NO ES TEST (TAAA1I) - SE CANCELA');
  END IF;
END;
/
WHENEVER SQLERROR CONTINUE

PROMPT >>> 1. Vuelvo a habilitar el trigger custom
ALTER TRIGGER bolinf.xx_ap_awt_temp_dist_all_biu ENABLE;

PROMPT >>> 2. Apago FND debug de ORACLE
DECLARE
  l_uid NUMBER;
  l_ok  BOOLEAN;
BEGIN
  SELECT user_id INTO l_uid FROM fnd_user WHERE user_name = 'ORACLE';
  l_ok := fnd_profile.save('AFLOG_ENABLED', 'N', 'USER', l_uid);
  COMMIT;
END;
/

PROMPT >>> 3. Verificacion trigger y perfil
SELECT trigger_name, status FROM dba_triggers
 WHERE owner = 'BOLINF' AND trigger_name = 'XX_AP_AWT_TEMP_DIST_ALL_BIU';
SELECT p.profile_option_name, v.profile_option_value
  FROM fnd_profile_options p, fnd_profile_option_values v, fnd_user u
 WHERE p.profile_option_name = 'AFLOG_ENABLED'
   AND v.profile_option_id = p.profile_option_id AND v.application_id = p.application_id
   AND v.level_id = 10004 AND v.level_value = u.user_id AND u.user_name = 'ORACLE';

PROMPT >>> 4. Resultado sobre la factura 4791677
COLUMN invoice_num FORMAT A20
SELECT invoice_id, invoice_num, payment_status_flag, amount_paid, invoice_amount
  FROM ap_invoices_all WHERE invoice_id = 4791677;
COLUMN description FORMAT A60
SELECT invoice_distribution_id, line_type_lookup_code, amount, awt_tax_rate_id,
       awt_invoice_payment_id, description
  FROM ap_invoice_distributions_all
 WHERE invoice_id = 4791677 AND line_type_lookup_code = 'AWT';
SELECT invoice_id, payment_num, tax_name, gross_amount, withholding_amount, base_withholding_amount
  FROM ap_awt_temp_distributions_all WHERE invoice_id = 4791677;
SELECT ac.check_id, ac.check_number, ac.amount, ac.status_lookup_code,
       TO_CHAR(ac.creation_date,'DD/MM/YYYY HH24:MI:SS') creado
  FROM ap_invoice_payments_all aip, ap_checks_all ac
 WHERE aip.invoice_id = 4791677 AND ac.check_id = aip.check_id;

PROMPT >>> 5. Errores ORA en el FND log de ORACLE (ultima hora)
COLUMN module       FORMAT A70
COLUMN message_text FORMAT A3000
SELECT m.log_sequence, TO_CHAR(m.timestamp,'DD/MM/YYYY HH24:MI:SS') ts, m.module, m.message_text
  FROM fnd_log_messages m, fnd_user u
 WHERE u.user_name = 'ORACLE' AND m.user_id = u.user_id
   AND m.timestamp >= SYSDATE - 1/24
   AND (m.message_text LIKE '%ORA-%' OR m.message_text LIKE '%APP-%')
 ORDER BY m.log_sequence;

PROMPT >>> 6. FND debug filtrado de la ultima hora (retenciones, AP, IBY, XLA)
SELECT m.log_sequence, TO_CHAR(m.timestamp,'DD/MM/YYYY HH24:MI:SS') ts, m.log_level, m.module, m.message_text
  FROM fnd_log_messages m, fnd_user u
 WHERE u.user_name = 'ORACLE' AND m.user_id = u.user_id
   AND m.timestamp >= SYSDATE - 1/24
   AND (m.module LIKE 'JL%' OR UPPER(m.module) LIKE 'AP.%' OR UPPER(m.module) LIKE 'AP_%'
        OR m.module LIKE 'iby%' OR m.module LIKE 'xla%' OR m.module LIKE 'fnd.plsql.APP_EXCEPTION%')
 ORDER BY m.log_sequence;

PROMPT ===== FIN =====
SPOOL OFF
