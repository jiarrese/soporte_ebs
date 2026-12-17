-- =====================================================================
-- Diagnóstico error pago Vicentin - ORA-01400 en BOLINF.XX_AP_AWT_TEMP_DIST_ALL_BIU
-- WITHHOLDING_AMOUNT NULL al insertar en XX_TEMP_AP_AWT_TEMP_DIST_ALL
-- Invoice_id 4799826 / Vendor_id 3478318 / Impuesto RG SERV RI / CCID 1164
-- Pago USD desde cuenta PES (Compens.Ap-Ar), fecha contable 20/11/2026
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\diag_error_pago_awt_4799826.txt"

PROMPT >>> 1. Trigger XX_AP_AWT_TEMP_DIST_ALL_BIU - estado y fecha de ultimo cambio
SELECT owner, object_name, object_type, status, created, last_ddl_time
  FROM dba_objects
 WHERE object_name IN ('XX_AP_AWT_TEMP_DIST_ALL_BIU','XX_TEMP_AP_AWT_TEMP_DIST_ALL');

SELECT owner, trigger_name, trigger_type, triggering_event, table_owner, table_name, status, when_clause
  FROM dba_triggers
 WHERE trigger_name = 'XX_AP_AWT_TEMP_DIST_ALL_BIU';

PROMPT >>> 2. Codigo fuente del trigger
SELECT line, text
  FROM dba_source
 WHERE name = 'XX_AP_AWT_TEMP_DIST_ALL_BIU'
   AND type = 'TRIGGER'
 ORDER BY line;

PROMPT >>> 3. Columnas NOT NULL de BOLINF.XX_TEMP_AP_AWT_TEMP_DIST_ALL vs AP_AWT_TEMP_DISTRIBUTIONS_ALL
SELECT owner, table_name, column_name, data_type, nullable
  FROM dba_tab_columns
 WHERE table_name IN ('XX_TEMP_AP_AWT_TEMP_DIST_ALL','AP_AWT_TEMP_DISTRIBUTIONS_ALL')
   AND (nullable = 'N' OR column_name LIKE '%AMOUNT%')
 ORDER BY table_name, column_id;

PROMPT >>> 4. Cabecera factura 4799826
SELECT invoice_id, invoice_num, org_id, vendor_id, vendor_site_id, invoice_type_lookup_code,
       invoice_date, gl_date, invoice_currency_code, payment_currency_code, invoice_amount,
       base_amount, exchange_rate, exchange_rate_type, exchange_date, payment_cross_rate,
       amount_paid, payment_status_flag, awt_group_id, cancelled_date
  FROM ap_invoices_all
 WHERE invoice_id = 4799826;

PROMPT >>> 5. Cuotas de la factura
SELECT invoice_id, payment_num, due_date, gross_amount, amount_remaining, payment_status_flag, hold_flag
  FROM ap_payment_schedules_all
 WHERE invoice_id = 4799826;

PROMPT >>> 6. Distribuciones de la factura
SELECT invoice_distribution_id, distribution_line_number, line_type_lookup_code, amount, base_amount,
       awt_group_id, awt_tax_rate_id, dist_code_combination_id, accounting_date, posted_flag, reversal_flag
  FROM ap_invoice_distributions_all
 WHERE invoice_id = 4799826
 ORDER BY distribution_line_number;

PROMPT >>> 7. Retenciones asignadas a las distribuciones (localizacion JL)
SELECT *
  FROM jl_zz_ap_inv_dis_wh_all
 WHERE invoice_id = 4799826;

PROMPT >>> 8. Tipos de retencion del proveedor 3478318
SELECT *
  FROM jl_zz_ap_supp_awt_types
 WHERE vendor_id = 3478318;

PROMPT >>> 9. Codigos de retencion del proveedor 3478318
SELECT c.*
  FROM jl_zz_ap_sup_awt_cd_all c
 WHERE c.supp_awt_type_id IN (SELECT t.supp_awt_type_id
                                FROM jl_zz_ap_supp_awt_types t
                               WHERE t.vendor_id = 3478318);

PROMPT >>> 10. Codigo de impuesto RG SERV RI
SELECT *
  FROM ap_tax_codes_all
 WHERE name = 'RG SERV RI'
   AND org_id = (SELECT org_id FROM ap_invoices_all WHERE invoice_id = 4799826);

PROMPT >>> 11. Tasas de retencion RG SERV RI
SELECT *
  FROM ap_awt_tax_rates_all
 WHERE tax_name = 'RG SERV RI'
   AND org_id = (SELECT org_id FROM ap_invoices_all WHERE invoice_id = 4799826)
 ORDER BY start_date;

PROMPT >>> 12. Tipo de retencion (JL_ZZ_AP_AWT_TYPES) asociado al impuesto
SELECT *
  FROM jl_zz_ap_awt_types
 WHERE awt_type_code IN (SELECT global_attribute4
                           FROM ap_tax_codes_all
                          WHERE name = 'RG SERV RI'
                            AND org_id = (SELECT org_id FROM ap_invoices_all WHERE invoice_id = 4799826));

PROMPT >>> 13. Moneda funcional y tipo de cambio por defecto AP
SELECT org_id, base_currency_code, default_exchange_rate_type, multi_currency_flag
  FROM ap_system_parameters_all
 WHERE org_id = (SELECT org_id FROM ap_invoices_all WHERE invoice_id = 4799826);

PROMPT >>> 14. Cotizaciones USD -> moneda funcional del 15/11 al 25/11/2026
SELECT from_currency, to_currency, conversion_type, conversion_date, conversion_rate
  FROM gl_daily_rates
 WHERE from_currency = 'USD'
   AND to_currency = (SELECT base_currency_code FROM ap_system_parameters_all
                       WHERE org_id = (SELECT org_id FROM ap_invoices_all WHERE invoice_id = 4799826))
   AND conversion_date BETWEEN TO_DATE('15/11/2026','DD/MM/YYYY') AND TO_DATE('25/11/2026','DD/MM/YYYY')
 ORDER BY conversion_type, conversion_date;

PROMPT >>> 15. Registros temporales que hayan quedado para la factura
SELECT *
  FROM ap_awt_temp_distributions_all
 WHERE invoice_id = 4799826;

PROMPT >>> 16. Retenciones RG SERV RI calculadas OK ultimos 180 dias, por moneda
SELECT i.invoice_currency_code, i.payment_currency_code, COUNT(*) cant, MAX(d.accounting_date) ultima
  FROM ap_invoice_distributions_all d
  JOIN ap_invoices_all i ON i.invoice_id = d.invoice_id
 WHERE d.line_type_lookup_code = 'AWT'
   AND d.org_id = (SELECT org_id FROM ap_invoices_all WHERE invoice_id = 4799826)
   AND d.accounting_date >= SYSDATE - 180
   AND d.awt_tax_rate_id IN (SELECT r.tax_rate_id FROM ap_awt_tax_rates_all r
                              WHERE r.tax_name = 'RG SERV RI'
                                AND r.org_id = d.org_id)
 GROUP BY i.invoice_currency_code, i.payment_currency_code;

PROMPT ===== FIN =====
SPOOL OFF
