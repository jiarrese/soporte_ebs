-- =====================================================================
-- Diagnóstico error pago Vicentin - PASO 12 (correr en TEST; despues en PROD)
-- Hipotesis: AP_AWT_TAX_RATES (vista con seguridad MO) no devuelve filas en la
-- sesion del pago -> JL_ZZ_AP_WITHHOLDING_PKG.Get_Tax_Rate no encuentra tasa,
-- devuelve P_AWT_Success = NULL, el IF (<> 'SUCCESS') no corta y la retencion queda NULL.
-- Solo SELECTs + inicializacion de contexto en la propia sesion de TOAD (no modifica datos).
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\diag_error_pago_awt_paso12_tasas_MO.txt"

PROMPT >>> 0. Base
SELECT name, created, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') ahora FROM v$database;

PROMPT >>> 1. Que son AP_AWT_TAX_RATES / AP_TAX_CODES / AP_AWT_BUCKETS (tipo, owner, ultimo DDL)
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI:SS') ddl
  FROM dba_objects
 WHERE object_name IN ('AP_AWT_TAX_RATES','AP_AWT_TAX_RATES_ALL','AP_TAX_CODES','AP_TAX_CODES_ALL',
                       'AP_AWT_BUCKETS','AP_AWT_BUCKETS_ALL','AP_INVOICES','AP_INVOICE_DISTRIBUTIONS')
 ORDER BY object_name, owner;

SELECT owner, synonym_name, table_owner, table_name
  FROM dba_synonyms
 WHERE synonym_name IN ('AP_AWT_TAX_RATES','AP_TAX_CODES','AP_AWT_BUCKETS','AP_INVOICES','AP_INVOICE_DISTRIBUTIONS')
 ORDER BY synonym_name, owner;

PROMPT >>> 2. Politicas VPD (seguridad MO) sobre esos objetos
SELECT object_owner, object_name, policy_group, policy_name, pf_owner, package, function,
       sel, ins, upd, del, enable, static_policy, policy_type
  FROM dba_policies
 WHERE object_name IN ('AP_AWT_TAX_RATES','AP_AWT_TAX_RATES_ALL','AP_TAX_CODES','AP_TAX_CODES_ALL',
                       'AP_AWT_BUCKETS','AP_AWT_BUCKETS_ALL','AP_INVOICES','AP_INVOICE_DISTRIBUTIONS')
 ORDER BY object_name;

PROMPT >>> 3. Tasas de los impuestos con error en la tabla _ALL (sin seguridad)
SELECT tax_rate_id, tax_name, org_id, tax_rate, rate_type, start_date, end_date, start_amount, end_amount
  FROM ap_awt_tax_rates_all
 WHERE tax_name IN ('RG 0','RG COM RI','RG SERV RI','RG B CBIO RI')
 ORDER BY tax_name, org_id, start_amount;

PROMPT >>> 4. Conteos SIN contexto de organizacion (sesion TOAD pelada)
SELECT 'AP_AWT_TAX_RATES' obj, COUNT(*) cant FROM ap_awt_tax_rates WHERE tax_name IN ('RG 0','RG COM RI','RG SERV RI','RG B CBIO RI')
UNION ALL
SELECT 'AP_TAX_CODES', COUNT(*) FROM ap_tax_codes WHERE name IN ('RG 0','RG COM RI','RG SERV RI','RG B CBIO RI')
UNION ALL
SELECT 'AP_AWT_BUCKETS', COUNT(*) FROM ap_awt_buckets WHERE vendor_id IN (99764, 3478356, 3478434, 3478318);

PROMPT >>> 5. Inicializo contexto como la aplicacion (usuario ORACLE, resp VIC AP Super Usuario Vicentin, org 83)
DECLARE
  v_user_id NUMBER;
BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  SELECT user_id INTO v_user_id FROM fnd_user WHERE user_name = 'ORACLE';
  mo_global.init('SQLAP');
  mo_global.set_policy_context('S', 83);
  fnd_global.apps_initialize(v_user_id, 50264, 7004);
  dbms_output.put_line('Contexto OK. user_id=' || v_user_id ||
                       ' org=' || mo_global.get_current_org_id ||
                       ' access_mode=' || mo_global.get_access_mode);
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Error inicializando contexto: ' || SQLERRM);
END;
/

PROMPT >>> 6. Conteos CON contexto org 83
SELECT 'AP_AWT_TAX_RATES' obj, COUNT(*) cant FROM ap_awt_tax_rates WHERE tax_name IN ('RG 0','RG COM RI','RG SERV RI','RG B CBIO RI')
UNION ALL
SELECT 'AP_TAX_CODES', COUNT(*) FROM ap_tax_codes WHERE name IN ('RG 0','RG COM RI','RG SERV RI','RG B CBIO RI')
UNION ALL
SELECT 'AP_AWT_BUCKETS', COUNT(*) FROM ap_awt_buckets WHERE vendor_id IN (99764, 3478356, 3478434, 3478318);

PROMPT >>> 7. Cursor exacto de Get_Tax_Rate con contexto (fecha hoy) para RG 0 y RG COM RI
SELECT tax_name, tax_rate, tax_rate_id, rate_type, start_amount, end_amount, global_attribute1, global_attribute2
  FROM ap_awt_tax_rates
 WHERE tax_name IN ('RG 0','RG COM RI')
   AND rate_type = 'STANDARD'
   AND TRUNC(SYSDATE) BETWEEN NVL(start_date, TRUNC(SYSDATE) - 1) AND NVL(end_date, TRUNC(SYSDATE) + 1)
 ORDER BY tax_name, start_amount;

PROMPT >>> 8. Predicado que arma la seguridad MO en esta sesion (para AP_AWT_TAX_RATES_ALL)
SELECT mo_global.org_security('AP', 'AP_AWT_TAX_RATES_ALL') predicado FROM dual;

PROMPT >>> 9. Sesion XXPAGOS (proceso custom de pagos) y su contexto
SELECT s.sid, s.serial#, s.username, s.module, s.action, s.client_info, s.client_identifier,
       TO_CHAR(s.logon_time,'DD/MM/YYYY HH24:MI:SS') logon
  FROM v$session s
 WHERE UPPER(s.module) LIKE '%XXPAGOS%' OR UPPER(s.program) LIKE '%XXPAGOS%';

PROMPT ===== FIN =====
SPOOL OFF
