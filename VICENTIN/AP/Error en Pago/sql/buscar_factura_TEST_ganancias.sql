-- =====================================================================
-- TEST: facturas impagas (PES, org 83) con Ganancias con tasa > 0 asignada
-- (RG SERV RI / RG COM RI / RG B CBIO RI / RG HON RI) para probar "Pagar Totalmente".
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\buscar_factura_TEST_ganancias.txt"

PROMPT >>> 1. Candidatas (primeras 20, ordenadas por importe)
SELECT * FROM (
SELECT DISTINCT i.invoice_id, i.invoice_num, v.segment1 nro_proveedor, v.vendor_name, i.invoice_date,
       i.invoice_currency_code, i.invoice_amount, ps.payment_num, ps.amount_remaining, tc.name impuesto
  FROM ap_invoices_all i
  JOIN ap_suppliers v ON v.vendor_id = i.vendor_id
  JOIN ap_payment_schedules_all ps ON ps.invoice_id = i.invoice_id
  JOIN jl_zz_ap_inv_dis_wh_all w ON w.invoice_id = i.invoice_id
  JOIN jl_zz_ap_sup_awt_cd_all c ON c.supp_awt_code_id = w.supp_awt_code_id
  JOIN ap_tax_codes_all tc ON tc.tax_id = c.tax_id
 WHERE i.org_id = 83
   AND i.invoice_currency_code = 'PES'
   AND i.invoice_type_lookup_code = 'STANDARD'
   AND i.cancelled_date IS NULL
   AND i.payment_status_flag = 'N'
   AND ps.amount_remaining > 500000
   AND NVL(ps.hold_flag,'N') = 'N'
   AND tc.name IN ('RG SERV RI','RG COM RI','RG B CBIO RI','RG HON RI')
   AND i.invoice_date >= TO_DATE('01/09/2026','DD/MM/YYYY')
   AND ap_invoices_pkg.get_approval_status(i.invoice_id, i.invoice_amount, i.payment_status_flag,
                                           i.invoice_type_lookup_code) = 'APPROVED'
 ORDER BY ps.amount_remaining DESC
) WHERE ROWNUM <= 20;

PROMPT ===== FIN =====
SPOOL OFF
