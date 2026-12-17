-- =====================================================================
-- SR 4-0004499130 - Paso 1: diagnostico del trigger custom antes de la
-- prueba que pide Oracle (pagar 4791677 con el trigger deshabilitado).
-- Solo lectura. F5 en TOAD, TEST (TAAA1I), como APPS.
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
SET LONG 100000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_trigger_paso1_diag.txt"

PROMPT >>> 0. Base
SELECT SYS_CONTEXT('USERENV','DB_NAME') db, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fecha FROM dual;

PROMPT >>> 1. Definicion del trigger
COLUMN table_owner FORMAT A10
COLUMN table_name  FORMAT A35
COLUMN trigger_type FORMAT A20
COLUMN triggering_event FORMAT A30
SELECT owner, trigger_name, table_owner, table_name, trigger_type, triggering_event, status
  FROM dba_triggers
 WHERE owner = 'BOLINF' AND trigger_name = 'XX_AP_AWT_TEMP_DIST_ALL_BIU';

PROMPT >>> 2. Otros triggers sobre la misma tabla
SELECT t2.owner, t2.trigger_name, t2.trigger_type, t2.triggering_event, t2.status
  FROM dba_triggers t1, dba_triggers t2
 WHERE t1.owner = 'BOLINF' AND t1.trigger_name = 'XX_AP_AWT_TEMP_DIST_ALL_BIU'
   AND t2.table_owner = t1.table_owner AND t2.table_name = t1.table_name;

PROMPT >>> 3. Codigo del trigger (numerado)
COLUMN line FORMAT 9999
COLUMN text FORMAT A200
SELECT line, RTRIM(text, CHR(10)) text
  FROM dba_source
 WHERE owner = 'BOLINF' AND name = 'XX_AP_AWT_TEMP_DIST_ALL_BIU' AND type = 'TRIGGER'
 ORDER BY line;

PROMPT >>> 4. Columnas de importe y nulabilidad: tabla estandar y tabla custom
COLUMN column_name FORMAT A35
SELECT owner, table_name, column_name, data_type, nullable
  FROM dba_tab_columns
 WHERE ((owner = 'AP' AND table_name = 'AP_AWT_TEMP_DISTRIBUTIONS_ALL')
     OR (owner = 'BOLINF' AND table_name = 'XX_TEMP_AP_AWT_TEMP_DIST_ALL'))
   AND (column_name LIKE '%AMOUNT%' OR column_name LIKE '%RATE%' OR nullable = 'N')
 ORDER BY owner, table_name, column_id;

PROMPT >>> 5. Quien usa la tabla custom (dependencias)
SELECT owner, name, type
  FROM dba_dependencies
 WHERE referenced_owner = 'BOLINF' AND referenced_name = 'XX_TEMP_AP_AWT_TEMP_DIST_ALL'
 ORDER BY owner, name;

PROMPT >>> 6. Estado del paquete estandar en TEST (lineas 118-125, tiene que estar SIN workaround)
SELECT line, RTRIM(text, CHR(10)) text
  FROM dba_source
 WHERE owner = 'APPS' AND name = 'AP_CUSTOM_WITHHOLDING_PKG' AND type = 'PACKAGE BODY'
   AND line BETWEEN 118 AND 125
 ORDER BY line;

PROMPT >>> 7. Factura 4791677 sigue impaga y sin retenciones
SELECT invoice_id, invoice_num, payment_status_flag, amount_paid, invoice_amount
  FROM ap_invoices_all WHERE invoice_id = 4791677;
SELECT COUNT(*) dist_awt FROM ap_invoice_distributions_all
 WHERE invoice_id = 4791677 AND line_type_lookup_code = 'AWT';

PROMPT >>> 8. Perfiles FND debug del usuario ORACLE (siguen activos?)
SELECT p.profile_option_name, v.profile_option_value
  FROM fnd_profile_options p, fnd_profile_option_values v, fnd_user u
 WHERE p.profile_option_name IN ('AFLOG_ENABLED','AFLOG_LEVEL','AFLOG_MODULE')
   AND v.profile_option_id = p.profile_option_id AND v.application_id = p.application_id
   AND v.level_id = 10004 AND v.level_value = u.user_id AND u.user_name = 'ORACLE';

PROMPT ===== FIN =====
SPOOL OFF
