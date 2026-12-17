-- =====================================================================
-- TEST: datos de la factura que se esta pagando (invoice_id 4788443, vendor 99764)
-- Solo SELECTs. Correr en TEST con F5 en TOAD.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\factura_TEST_4788443.txt"

PROMPT >>> 1. Factura
SELECT i.invoice_id, i.invoice_num, i.org_id, v.segment1 nro_proveedor, v.vendor_name, i.invoice_type_lookup_code,
       i.invoice_date, i.gl_date, i.invoice_currency_code, i.invoice_amount, i.amount_paid, i.payment_status_flag
  FROM ap_invoices_all i
  JOIN ap_suppliers v ON v.vendor_id = i.vendor_id
 WHERE i.invoice_id = 4788443;

PROMPT >>> 2. Cuotas
SELECT payment_num, due_date, gross_amount, amount_remaining, payment_status_flag
  FROM ap_payment_schedules_all
 WHERE invoice_id = 4788443;

PROMPT ===== FIN =====
SPOOL OFF
