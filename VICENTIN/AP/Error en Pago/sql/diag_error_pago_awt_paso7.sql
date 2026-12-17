-- =====================================================================
-- Diagnóstico error pago Vicentin - PASO 7
-- Varios pagos fallan con WITHHOLDING_AMOUNT NULL en impuestos de Ganancias
-- Casos: 4799826 (RG SERV RI), 4802928 (RG B CBIO RI), 4802933 (RG COM.. RI), Emprendimiento Camato FC74/NC75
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\diag_error_pago_awt_paso7.txt"

PROMPT >>> 1. Cabecera de las facturas con error (+ Camato)
SELECT i.invoice_id, i.invoice_num, i.vendor_id, v.vendor_name, i.invoice_type_lookup_code, i.invoice_date,
       i.gl_date, i.invoice_currency_code, i.payment_currency_code, i.invoice_amount, i.exchange_rate,
       i.amount_paid, i.payment_status_flag, i.creation_date
  FROM ap_invoices_all i
  JOIN ap_suppliers v ON v.vendor_id = i.vendor_id
 WHERE i.org_id = 83
   AND (i.invoice_id IN (4799826, 4802928, 4802933)
        OR (UPPER(v.vendor_name) LIKE '%CAMATO%' AND i.creation_date >= SYSDATE - 60))
 ORDER BY i.vendor_id, i.invoice_id;

PROMPT >>> 2. Distribuciones (no AWT) con AMOUNT NULL o GLOBAL_ATTRIBUTE4 cargado
SELECT d.invoice_id, d.invoice_distribution_id, d.distribution_line_number, d.line_type_lookup_code,
       d.amount, d.base_amount, d.reversal_flag, d.global_attribute4, d.global_attribute5
  FROM ap_invoice_distributions_all d
 WHERE d.invoice_id IN (SELECT i.invoice_id FROM ap_invoices_all i JOIN ap_suppliers v ON v.vendor_id = i.vendor_id
                         WHERE i.org_id = 83
                           AND (i.invoice_id IN (4799826, 4802928, 4802933)
                                OR (UPPER(v.vendor_name) LIKE '%CAMATO%' AND i.creation_date >= SYSDATE - 60)))
   AND d.line_type_lookup_code <> 'AWT'
 ORDER BY d.invoice_id, d.distribution_line_number;

PROMPT >>> 3. Impuestos de Ganancias involucrados: atributos que usa la localizacion (GA12 min base, GA13 min ret, GA14 ajusta min, GA15 acumulativo)
SELECT tax_id, name, awt_period_type, inactive_date, enabled_flag, last_update_date,
       global_attribute4, global_attribute12, global_attribute13, global_attribute14,
       global_attribute15, global_attribute16
  FROM ap_tax_codes_all
 WHERE org_id = 83
   AND tax_type = 'AWT'
   AND global_attribute4 = 'RET_GCIAS'
 ORDER BY name;

PROMPT >>> 4. Tasas de los impuestos de Ganancias (todas)
SELECT r.tax_rate_id, r.tax_name, r.tax_rate, r.rate_type, r.start_date, r.end_date, r.start_amount, r.end_amount,
       r.global_attribute1, r.global_attribute2, r.last_update_date
  FROM ap_awt_tax_rates_all r
 WHERE r.org_id = 83
   AND r.tax_name IN (SELECT name FROM ap_tax_codes_all WHERE org_id = 83 AND tax_type = 'AWT' AND global_attribute4 = 'RET_GCIAS')
 ORDER BY r.tax_name, r.start_amount;

PROMPT >>> 5. Retenciones de Ganancias por dia de pago desde 25/11 (via pagos, check_id >= 4024553 = pago del 11/11)
SELECT TRUNC(c.check_date) dia, COUNT(*) lineas, COUNT(DISTINCT d.invoice_id) facturas,
       SUM(CASE WHEN d.amount <> 0 THEN 1 ELSE 0 END) lineas_con_importe
  FROM ap_checks_all c
  JOIN ap_invoice_payments_all ip ON ip.check_id = c.check_id
  JOIN ap_invoice_distributions_all d ON d.invoice_id = ip.invoice_id
                                     AND d.awt_invoice_payment_id = ip.invoice_payment_id
 WHERE c.check_id >= 4024553
   AND c.org_id = 83
   AND c.check_date >= TO_DATE('25/11/2026','DD/MM/YYYY')
   AND d.line_type_lookup_code = 'AWT'
   AND d.awt_tax_rate_id IN (SELECT r.tax_rate_id FROM ap_awt_tax_rates_all r
                              WHERE r.org_id = 83
                                AND r.tax_name IN (SELECT name FROM ap_tax_codes_all
                                                    WHERE org_id = 83 AND tax_type = 'AWT'
                                                      AND global_attribute4 = 'RET_GCIAS'))
 GROUP BY TRUNC(c.check_date)
 ORDER BY 1;

PROMPT >>> 6. Retenciones de Ganancias en pagos de hoy con importe distinto de 0
SELECT c.check_id, c.checkrun_name, c.currency_code, d.invoice_id, i.invoice_num, i.vendor_id,
       d.amount, d.awt_tax_rate_id, d.creation_date
  FROM ap_checks_all c
  JOIN ap_invoice_payments_all ip ON ip.check_id = c.check_id
  JOIN ap_invoice_distributions_all d ON d.invoice_id = ip.invoice_id
                                     AND d.awt_invoice_payment_id = ip.invoice_payment_id
  JOIN ap_invoices_all i ON i.invoice_id = d.invoice_id
 WHERE c.check_id >= 4024553
   AND c.org_id = 83
   AND c.check_date >= TRUNC(SYSDATE)
   AND d.line_type_lookup_code = 'AWT'
   AND d.amount <> 0
   AND d.awt_tax_rate_id IN (SELECT r.tax_rate_id FROM ap_awt_tax_rates_all r
                              WHERE r.org_id = 83
                                AND r.tax_name IN (SELECT name FROM ap_tax_codes_all
                                                    WHERE org_id = 83 AND tax_type = 'AWT'
                                                      AND global_attribute4 = 'RET_GCIAS'))
 ORDER BY d.creation_date;

PROMPT >>> 7. Codigos de Ganancias asignados a los proveedores con error (vigencia / exencion)
SELECT t.vendor_id, t.awt_type_code, t.wh_subject_flag, c.supp_awt_code_id, c.tax_id, tc.name, c.primary_tax_flag,
       c.effective_start_date, c.effective_end_date, c.exemption_start_date, c.exemption_end_date, c.exemption_rate,
       c.last_update_date, c.last_updated_by
  FROM jl_zz_ap_supp_awt_types t
  JOIN jl_zz_ap_sup_awt_cd_all c ON c.supp_awt_type_id = t.supp_awt_type_id
  JOIN ap_tax_codes_all tc ON tc.tax_id = c.tax_id
 WHERE t.vendor_id IN (3478318, 3478356, 3478434)
   AND t.awt_type_code = 'RET_GCIAS'
   AND c.org_id = 83
 ORDER BY t.vendor_id, tc.name;

PROMPT >>> 8. Acumulados DIC-26 / NOV-26 de los proveedores con error
SELECT period_name, tax_name, vendor_id, gross_amount_to_date, withheld_amount_to_date, last_update_date
  FROM ap_awt_buckets_all
 WHERE vendor_id IN (3478318, 3478356, 3478434)
   AND period_name IN ('NOV-26','DIC-26')
 ORDER BY vendor_id, period_name, tax_name;

PROMPT >>> 9. Pagos "Pagar Totalmente" de hoy (checkrun por prefijo) - cuantos salieron
SELECT SUBSTR(c.checkrun_name, 1, 10) prefijo, c.currency_code, COUNT(*) cant
  FROM ap_checks_all c
 WHERE c.check_id >= 4024553
   AND c.org_id = 83
   AND c.creation_date >= TRUNC(SYSDATE)
 GROUP BY SUBSTR(c.checkrun_name, 1, 10), c.currency_code
 ORDER BY 1, 2;

PROMPT >>> 10. Paquete de debug custom XX_DEBUG_PK (como se activa y donde escribe)
SELECT type || ':' || line || ': ' || RTRIM(text, CHR(10)) txt
  FROM dba_source
 WHERE name = 'XX_DEBUG_PK'
 ORDER BY type, line;

PROMPT ===== FIN =====
SPOOL OFF
