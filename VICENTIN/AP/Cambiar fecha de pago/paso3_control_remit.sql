-- PASO 3 - Diagnostico error 'control de remito y cuenta bancaria' (form XXAPLIPA). Solo lectura. Correr con F5.
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
SET LONG 1000000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Cambiar fecha de pago\salidas\paso3_control_remit.txt"

PROMPT >>> 1. Objeto XX_AP_REMIT_BANK_VALIDAT_PK (estado)
SELECT owner, object_name, object_type, status, last_ddl_time
  FROM all_objects
 WHERE object_name = 'XX_AP_REMIT_BANK_VALIDAT_PK';

PROMPT >>> 2. Fuente
SELECT owner, type, line, text
  FROM all_source
 WHERE name = 'XX_AP_REMIT_BANK_VALIDAT_PK'
 ORDER BY owner, type, line;

PROMPT >>> 3. Largo de la lista de INVOICE_ID que arma el form (476 facturas del Excel)
SELECT COUNT(*) facturas,
       MIN(LENGTH(ai.invoice_id)) min_dig,
       MAX(LENGTH(ai.invoice_id)) max_dig,
       SUM(LENGTH(ai.invoice_id) + 1) + 1 largo_in_cond
  FROM ap_invoices_all ai, bolinf.xx_ap_cambio_vto_20261127 s
 WHERE ai.org_id = 83
   AND ai.invoice_num = s.invoice_num
   AND ai.cancelled_date IS NULL;

PROMPT ===== FIN =====
SPOOL OFF
