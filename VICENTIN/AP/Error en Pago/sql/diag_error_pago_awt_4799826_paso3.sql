-- =====================================================================
-- Diagnóstico error pago Vicentin - PASO 3
-- Vuelca el fuente de los paquetes de retenciones de la localización (JL)
-- para ver dónde puede calcularse WITHHOLDING_AMOUNT en NULL.
-- Solo SELECTs. Correr con F5 en TOAD.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET HEADING OFF
SET LINESIZE 4000
SET PAGESIZE 0
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\diag_error_pago_awt_4799826_paso3.txt"

PROMPT >>> 1. Versiones de los paquetes
SELECT name || ' | ' || type || ' | ' || TRIM(SUBSTR(text, INSTR(text, '$Header'), 120))
  FROM dba_source
 WHERE name IN ('JL_ZZ_AP_WITHHOLDING_PKG','JL_AR_AP_WITHHOLDING_PKG','AP_CALC_WITHHOLDING_PKG')
   AND text LIKE '%$Header%';

PROMPT >>> 2. Fuente JL_ZZ_AP_WITHHOLDING_PKG body
SELECT 'ZZ:' || line || ': ' || RTRIM(text, CHR(10))
  FROM dba_source
 WHERE name = 'JL_ZZ_AP_WITHHOLDING_PKG'
   AND type = 'PACKAGE BODY'
 ORDER BY line;

PROMPT >>> 3. Fuente JL_AR_AP_WITHHOLDING_PKG body
SELECT 'AR:' || line || ': ' || RTRIM(text, CHR(10))
  FROM dba_source
 WHERE name = 'JL_AR_AP_WITHHOLDING_PKG'
   AND type = 'PACKAGE BODY'
 ORDER BY line;

PROMPT ===== FIN =====
SPOOL OFF
