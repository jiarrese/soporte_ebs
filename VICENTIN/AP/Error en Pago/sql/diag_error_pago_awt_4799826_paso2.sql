-- =====================================================================
-- Diagnóstico error pago Vicentin - PASO 2
-- Factura 4799826 (USD, matcheada a OC con linea ERV) / Vendor 3478318 / RG SERV RI (tax_id 10012)
-- Solo SELECTs. Correr con F5 en TOAD.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\diag_error_pago_awt_4799826_paso2.txt"

PROMPT >>> 1. Cotizaciones USD -> PES desde 26/11/2026 a hoy (todos los tipos)
SELECT conversion_type, conversion_date, conversion_rate
  FROM gl_daily_rates
 WHERE from_currency = 'USD'
   AND to_currency = 'PES'
   AND conversion_date >= TO_DATE('26/11/2026','DD/MM/YYYY')
 ORDER BY conversion_type, conversion_date;

PROMPT >>> 2. Tipos de cambio definidos (para identificar el 1083)
SELECT conversion_type, user_conversion_type, description
  FROM gl_daily_conversion_types
 WHERE conversion_type IN ('Corporate','1083','User','Spot');

PROMPT >>> 3. Pagos org 83 desde 01/11/2026 por fecha y moneda (para ver si hubo pagos USD en diciembre)
SELECT TRUNC(c.check_date) fecha, c.currency_code, c.exchange_rate_type, COUNT(*) cant
  FROM ap_checks_all c
 WHERE c.org_id = 83
   AND c.check_date >= TO_DATE('01/11/2026','DD/MM/YYYY')
   AND c.void_date IS NULL
 GROUP BY TRUNC(c.check_date), c.currency_code, c.exchange_rate_type
 ORDER BY 1, 2;

PROMPT >>> 4. Pagos y retenciones previas del proveedor 3478318 (Ganancias es acumulativa por mes)
SELECT c.check_id, c.check_number, c.check_date, c.currency_code, c.amount, c.exchange_rate,
       c.exchange_rate_type, c.status_lookup_code, i.invoice_id, i.invoice_num, ip.amount monto_aplicado
  FROM ap_checks_all c
  JOIN ap_invoice_payments_all ip ON ip.check_id = c.check_id
  JOIN ap_invoices_all i ON i.invoice_id = ip.invoice_id
 WHERE c.vendor_id = 3478318
   AND c.org_id = 83
 ORDER BY c.check_date;

SELECT d.invoice_id, d.line_type_lookup_code, d.amount, d.base_amount, d.awt_tax_rate_id,
       d.accounting_date, i.invoice_num, i.invoice_currency_code
  FROM ap_invoice_distributions_all d
  JOIN ap_invoices_all i ON i.invoice_id = d.invoice_id
 WHERE i.vendor_id = 3478318
   AND i.org_id = 83
   AND d.line_type_lookup_code = 'AWT'
 ORDER BY d.accounting_date;

PROMPT >>> 5. Facturas del proveedor 3478318 (estado)
SELECT invoice_id, invoice_num, invoice_date, gl_date, invoice_currency_code, invoice_amount,
       exchange_rate, amount_paid, payment_status_flag, cancelled_date
  FROM ap_invoices_all
 WHERE vendor_id = 3478318
   AND org_id = 83
 ORDER BY invoice_date;

PROMPT >>> 6. Facturas USD (ult. 180 dias) con linea ERV que tiene asignada RG SERV RI, y si tuvieron retencion RG SERV RI
SELECT i.invoice_id, i.invoice_num, i.invoice_date, i.payment_status_flag,
       d.amount erv_amount, d.base_amount erv_base,
       (SELECT COUNT(*) FROM ap_invoice_distributions_all a
         WHERE a.invoice_id = i.invoice_id
           AND a.line_type_lookup_code = 'AWT'
           AND a.awt_tax_rate_id = 10014) lineas_awt_rg_serv_ri
  FROM ap_invoices_all i
  JOIN ap_invoice_distributions_all d ON d.invoice_id = i.invoice_id
  JOIN jl_zz_ap_inv_dis_wh_all w ON w.invoice_distribution_id = d.invoice_distribution_id
  JOIN jl_zz_ap_sup_awt_cd_all s ON s.supp_awt_code_id = w.supp_awt_code_id
 WHERE i.org_id = 83
   AND i.invoice_currency_code = 'USD'
   AND i.creation_date >= SYSDATE - 180
   AND d.line_type_lookup_code = 'ERV'
   AND s.tax_id = 10012
 ORDER BY i.invoice_date DESC;

PROMPT >>> 7. Resumen: facturas USD pagadas con RG SERV RI, con y sin linea ERV con retencion asignada
SELECT CASE WHEN EXISTS (SELECT 1
                           FROM ap_invoice_distributions_all d
                           JOIN jl_zz_ap_inv_dis_wh_all w ON w.invoice_distribution_id = d.invoice_distribution_id
                          WHERE d.invoice_id = i.invoice_id
                            AND d.line_type_lookup_code = 'ERV')
            THEN 'CON ERV RETENIDA' ELSE 'SIN ERV RETENIDA' END tipo,
       COUNT(DISTINCT i.invoice_id) cant_facturas
  FROM ap_invoices_all i
  JOIN ap_invoice_distributions_all a ON a.invoice_id = i.invoice_id
 WHERE i.org_id = 83
   AND i.invoice_currency_code = 'USD'
   AND a.line_type_lookup_code = 'AWT'
   AND a.awt_tax_rate_id = 10014
   AND a.accounting_date >= SYSDATE - 180
 GROUP BY CASE WHEN EXISTS (SELECT 1
                              FROM ap_invoice_distributions_all d
                              JOIN jl_zz_ap_inv_dis_wh_all w ON w.invoice_distribution_id = d.invoice_distribution_id
                             WHERE d.invoice_id = i.invoice_id
                               AND d.line_type_lookup_code = 'ERV')
               THEN 'CON ERV RETENIDA' ELSE 'SIN ERV RETENIDA' END;

PROMPT ===== FIN =====
SPOOL OFF
