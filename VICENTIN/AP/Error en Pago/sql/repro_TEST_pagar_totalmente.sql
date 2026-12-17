-- =====================================================================
-- REPRODUCCION en TEST (TAAA1I) del calculo de "Pagar Totalmente" desde TOAD
-- Factura 0009-00044953 COMMODITIES S.A. (invoice_id 4788443, cuota 1, 1.555.233,62 PES)
-- Cuenta GALICIA CC $..., documento TRANSF MANUAL, fecha hoy.
-- XX_AP_CALC_AWT_PKG.get_awt_amount calcula en forma temporal y hace ROLLBACK al final;
-- este script ademas hace ROLLBACK. El unico dato que persiste es el debug (XX_DEBUG_MESSAGES).
-- SOLO TEST.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 4000
SET PAGESIZE 5000
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\repro_TEST_pagar_totalmente.txt"

PROMPT >>> 0. Base (tiene que ser TEST)
SELECT name, created, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') ahora FROM v$database;

PROMPT >>> 1. Cuentas GALICIA CC $ con documento TRANSF MANUAL (candidatas)
SELECT cba.bank_account_name, cba.bank_account_id, cpd.payment_document_name, cpd.payment_document_id,
       cpd.format_code, prof.processing_type, cbau.org_id
  FROM ce_bank_accounts cba
  JOIN ce_bank_acct_uses_all cbau ON cbau.bank_account_id = cba.bank_account_id
  JOIN ce_payment_documents cpd ON cpd.internal_bank_account_id = cba.bank_account_id
  LEFT JOIN iby_payment_profiles prof ON prof.payment_format_code = cpd.format_code
 WHERE UPPER(cba.bank_account_name) LIKE 'GALICIA CC $%'
   AND cpd.payment_document_name = 'TRANSF MANUAL'
   AND cbau.org_id = 83;

PROMPT >>> 2. Reproduccion con contexto org 83 y debug forzado (resultado en V_OUT)
VARIABLE v_out VARCHAR2(4000)
DECLARE
  v_user_id      NUMBER;
  v_bank_name    VARCHAR2(240);
  v_ok           BOOLEAN;
  v_msg          VARCHAR2(4000);
  v_awt_amount   NUMBER;
  v_sid          NUMBER;
  v_log          VARCHAR2(4000);
  PROCEDURE add_log(p VARCHAR2) IS BEGIN v_log := SUBSTR(v_log || p || ' || ', 1, 3900); END;
BEGIN
  BEGIN
    dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
    dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
    SELECT user_id INTO v_user_id FROM fnd_user WHERE user_name = 'ORACLE';
    mo_global.init('SQLAP');
    mo_global.set_policy_context('S', 83);
    fnd_global.apps_initialize(v_user_id, 50264, 7004);
    SELECT USERENV('SESSIONID') INTO v_sid FROM dual;
    add_log('Contexto user=' || v_user_id || ' org=' || mo_global.get_current_org_id ||
        ' modo=' || mo_global.get_access_mode || ' sessionid=' || v_sid);
  EXCEPTION WHEN OTHERS THEN add_log('ERROR contexto: ' || SQLERRM);
  END;

  BEGIN
    xx_debug_pk.force_on(p_output => 'TABLE', p_level => 9, p_directory => NULL, p_file => NULL,
                         p_other_statement => NULL, p_message_length => 4000);
    xx_debug_pk.debug('>>> REPRO TOAD inicio', '1');
    add_log('debug ON err=' || xx_debug_pk.get_error);
  EXCEPTION WHEN OTHERS THEN add_log('ERROR debug: ' || SQLERRM);
  END;

  BEGIN
    SELECT cba.bank_account_name INTO v_bank_name
      FROM ce_bank_accounts cba
     WHERE cba.bank_account_id = 117503;
    add_log('Cuenta=' || v_bank_name);
  EXCEPTION WHEN OTHERS THEN add_log('ERROR cuenta: ' || SQLERRM);
  END;

  BEGIN
    v_ok := xx_ap_calc_awt_pkg.erase_inv_pay(v_msg);
    v_ok := xx_ap_calc_awt_pkg.add_inv_pay(p_payment_id => 1, p_invoice_id => 4788443, p_payment_num => 1,
                                           p_gross_amount => 1555233.62, p_mesg_error => v_msg);
    add_log('add_inv_pay=' || CASE WHEN v_ok THEN 'OK' ELSE 'ERROR ' || v_msg END);
  EXCEPTION WHEN OTHERS THEN add_log('ERROR add_inv_pay: ' || SQLERRM);
  END;

  BEGIN
    v_ok := xx_ap_calc_awt_pkg.get_awt_amount(p_bank_account_name  => v_bank_name
                                             ,p_check_stock_name   => 'TRANSF MANUAL'
                                             ,p_accounting_date    => TRUNC(SYSDATE)
                                             ,p_currency_code      => 'PES'
                                             ,p_exchange_rate      => NULL
                                             ,p_exchange_date      => NULL
                                             ,p_exchange_rate_type => NULL
                                             ,p_awt_amount         => v_awt_amount
                                             ,p_mesg_error         => v_msg);
    add_log('get_awt_amount=' || CASE WHEN v_ok THEN 'TRUE' ELSE 'FALSE' END ||
        ' retencion=' || TO_CHAR(v_awt_amount) || ' msg=' || SUBSTR(v_msg, 1, 1500));
  EXCEPTION WHEN OTHERS THEN
    add_log('EXCEPCION get_awt_amount: ' || SUBSTR(SQLERRM, 1, 1500) || ' fnd_msg=' || SUBSTR(fnd_message.get, 1, 800));
    add_log(SUBSTR(dbms_utility.format_error_backtrace, 1, 800));
  END;

  BEGIN xx_debug_pk.debug('>>> REPRO TOAD fin', '1'); EXCEPTION WHEN OTHERS THEN NULL; END;
  ROLLBACK;
  :v_out := v_log;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    :v_out := SUBSTR(v_log || ' ERROR general: ' || SQLERRM, 1, 4000);
END;
/

SELECT REPLACE(:v_out, ' || ', CHR(10)) resultado FROM dual;

PROMPT >>> 3. Debug custom grabado en esta corrida (ultimos 10 minutos)
SELECT TO_CHAR(creation_date,'HH24:MI:SS') || ' | ' || session_id || ' | ' || debug_sequence || ' | ' ||
       module || ' | ' || message txt
  FROM xx_debug_messages
 WHERE creation_date >= SYSDATE - 10/1440
 ORDER BY session_id, debug_sequence;

PROMPT ===== FIN =====
SPOOL OFF
