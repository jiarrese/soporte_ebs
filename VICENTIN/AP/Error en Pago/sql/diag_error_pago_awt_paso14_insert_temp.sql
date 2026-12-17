-- =====================================================================
-- Diagnóstico error pago Vicentin - PASO 14 (TEST; despues PROD)
-- La fila llega con rate_id, gross y base_withholding_amount OK pero WITHHOLDING_AMOUNT NULL.
-- Ver AP_CALC_WITHHOLDING_PKG.Insert_Temp_Distribution y monedas en FND_CURRENCIES.
-- Solo SELECTs.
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
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\diag_error_pago_awt_paso14_insert_temp.txt"

PROMPT >>> 0. Base
SELECT name, created, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') ahora FROM v$database;

PROMPT >>> 1. Monedas en FND_CURRENCIES (precision, unidad minima, ultima modificacion)
SELECT currency_code, enabled_flag, currency_flag, precision, extended_precision, minimum_accountable_unit,
       start_date_active, end_date_active, TO_CHAR(last_update_date,'DD/MM/YYYY HH24:MI:SS') ult_modif,
       last_updated_by
  FROM fnd_currencies
 WHERE currency_code IN ('PES','ARS','USD','EUR')
 ORDER BY currency_code;

PROMPT >>> 2. Monedas modificadas desde 01/11/2026 (cualquiera)
SELECT currency_code, precision, extended_precision, minimum_accountable_unit,
       TO_CHAR(last_update_date,'DD/MM/YYYY HH24:MI:SS') ult_modif, last_updated_by
  FROM fnd_currencies
 WHERE last_update_date >= TO_DATE('01/11/2026','DD/MM/YYYY')
 ORDER BY last_update_date;

PROMPT >>> 3. Prueba directa de Ap_Round_Currency
SELECT 'PES' moneda, ap_utilities_pkg.ap_round_currency(1234.5678, 'PES') r1,
       ap_utilities_pkg.ap_round_currency(0, 'PES') r0 FROM dual
UNION ALL
SELECT 'USD', ap_utilities_pkg.ap_round_currency(1234.5678, 'USD'),
       ap_utilities_pkg.ap_round_currency(0, 'USD') FROM dual
UNION ALL
SELECT 'NULL', ap_utilities_pkg.ap_round_currency(1234.5678, NULL),
       ap_utilities_pkg.ap_round_currency(0, NULL) FROM dual;

PROMPT >>> 4. Fuente de AP_CALC_WITHHOLDING_PKG.Insert_Temp_Distribution (body)
SELECT line || '|' || RTRIM(RTRIM(text, CHR(10)), CHR(13)) txt
  FROM dba_source
 WHERE owner = 'APPS'
   AND name = 'AP_CALC_WITHHOLDING_PKG'
   AND type = 'PACKAGE BODY'
   AND line BETWEEN (SELECT MIN(line) FROM dba_source
                      WHERE owner = 'APPS' AND name = 'AP_CALC_WITHHOLDING_PKG' AND type = 'PACKAGE BODY'
                        AND UPPER(text) LIKE '%PROCEDURE INSERT_TEMP_DISTRIBUTION%')
                AND (SELECT MIN(line) FROM dba_source
                      WHERE owner = 'APPS' AND name = 'AP_CALC_WITHHOLDING_PKG' AND type = 'PACKAGE BODY'
                        AND UPPER(text) LIKE '%PROCEDURE INSERT_TEMP_DISTRIBUTION%') + 330
 ORDER BY line;

PROMPT ===== FIN =====
SPOOL OFF
