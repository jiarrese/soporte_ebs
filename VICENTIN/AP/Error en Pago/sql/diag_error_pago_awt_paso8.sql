-- =====================================================================
-- Diagnóstico error pago Vicentin - PASO 8
-- Desde el 05/12/2026 Ganancias no calcula (0 en lotes, NULL -> error en pago rapido).
-- Qué se hizo el 05/12: parches, requests, objetos modificados, alcance por tipo de retencion.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\diag_error_pago_awt_paso8.txt"

PROMPT >>> 1. Parches aplicados desde 01/11/2026
SELECT p.patch_name, p.patch_type, p.creation_date, p.last_update_date
  FROM ad_applied_patches p
 WHERE p.creation_date >= TO_DATE('01/11/2026','DD/MM/YYYY')
 ORDER BY p.creation_date;

SELECT b.bug_number, b.creation_date, b.application_short_name
  FROM ad_bugs b
 WHERE b.creation_date >= TO_DATE('01/11/2026','DD/MM/YYYY')
 ORDER BY b.creation_date;

PROMPT >>> 2. Todos los objetos con DDL el 05/12/2026 (resumen por owner/tipo)
SELECT owner, object_type, COUNT(*) cant, MIN(last_ddl_time) desde, MAX(last_ddl_time) hasta
  FROM dba_objects
 WHERE last_ddl_time >= TO_DATE('05/12/2026','DD/MM/YYYY')
   AND last_ddl_time <  TO_DATE('06/12/2026','DD/MM/YYYY')
 GROUP BY owner, object_type
 ORDER BY 3 DESC;

PROMPT >>> 3. Objetos con DDL el 05/12/2026 (detalle con hora, max 300)
SELECT * FROM (
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI:SS') ddl
  FROM dba_objects
 WHERE last_ddl_time >= TO_DATE('05/12/2026','DD/MM/YYYY')
   AND last_ddl_time <  TO_DATE('06/12/2026','DD/MM/YYYY')
 ORDER BY last_ddl_time
) WHERE ROWNUM <= 300;

PROMPT >>> 4. Concurrentes ejecutados el 05/12/2026 (por programa)
SELECT p.concurrent_program_name, pt.user_concurrent_program_name, u.user_name,
       COUNT(*) cant, MIN(r.actual_start_date) desde, MAX(r.actual_completion_date) hasta
  FROM fnd_concurrent_requests r
  JOIN fnd_concurrent_programs p ON p.concurrent_program_id = r.concurrent_program_id
                                AND p.application_id = r.program_application_id
  JOIN fnd_concurrent_programs_tl pt ON pt.concurrent_program_id = p.concurrent_program_id
                                    AND pt.application_id = p.application_id
                                    AND pt.language = USERENV('LANG')
  JOIN fnd_user u ON u.user_id = r.requested_by
 WHERE r.actual_start_date >= TO_DATE('05/12/2026','DD/MM/YYYY')
   AND r.actual_start_date <  TO_DATE('06/12/2026','DD/MM/YYYY')
 GROUP BY p.concurrent_program_name, pt.user_concurrent_program_name, u.user_name
 ORDER BY 5;

PROMPT >>> 5. Flexfields descriptivos de retenciones/impuestos modificados desde 01/12
SELECT application_table_name, descriptive_flexfield_name, last_update_date, last_updated_by
  FROM fnd_descriptive_flexs
 WHERE last_update_date >= TO_DATE('01/12/2026','DD/MM/YYYY');

SELECT descriptive_flexfield_name, descriptive_flex_context_code, enabled_flag, last_update_date, last_updated_by
  FROM fnd_descr_flex_contexts
 WHERE last_update_date >= TO_DATE('01/12/2026','DD/MM/YYYY');

SELECT descriptive_flexfield_name, descriptive_flex_context_code, application_column_name,
       end_user_column_name, enabled_flag, last_update_date, last_updated_by
  FROM fnd_descr_flex_column_usages
 WHERE last_update_date >= TO_DATE('01/12/2026','DD/MM/YYYY');

PROMPT >>> 6. Perfiles modificados desde 01/12 (nivel, valor)
SELECT po.profile_option_name, pot.user_profile_option_name, pv.level_id, pv.level_value,
       pv.profile_option_value, pv.last_update_date, pv.last_updated_by
  FROM fnd_profile_option_values pv
  JOIN fnd_profile_options po ON po.profile_option_id = pv.profile_option_id
                             AND po.application_id = pv.application_id
  JOIN fnd_profile_options_tl pot ON pot.profile_option_name = po.profile_option_name
                                 AND pot.language = USERENV('LANG')
 WHERE pv.last_update_date >= TO_DATE('01/12/2026','DD/MM/YYYY')
 ORDER BY pv.last_update_date;

PROMPT >>> 7. Alcance: retenciones por tipo (GA4 del impuesto) y dia de pago, con y sin importe
SELECT TRUNC(c.check_date) dia, tc.global_attribute4 tipo_ret, COUNT(*) lineas,
       SUM(CASE WHEN d.amount <> 0 THEN 1 ELSE 0 END) con_importe
  FROM ap_checks_all c
  JOIN ap_invoice_payments_all ip ON ip.check_id = c.check_id
  JOIN ap_invoice_distributions_all d ON d.invoice_id = ip.invoice_id
                                     AND d.awt_invoice_payment_id = ip.invoice_payment_id
  JOIN ap_awt_tax_rates_all r ON r.tax_rate_id = d.awt_tax_rate_id
  JOIN ap_tax_codes_all tc ON tc.name = r.tax_name AND tc.org_id = r.org_id
 WHERE c.check_id >= 4024553
   AND c.org_id = 83
   AND c.check_date >= TO_DATE('01/12/2026','DD/MM/YYYY')
   AND d.line_type_lookup_code = 'AWT'
 GROUP BY TRUNC(c.check_date), tc.global_attribute4
 ORDER BY 1, 2;

PROMPT >>> 8. Hoy: lineas de Ganancias en 0 con base relevante (deberian haber retenido)
SELECT * FROM (
SELECT c.checkrun_name, c.check_number, i.invoice_num, v.vendor_name, r.tax_name,
       d.amount, d.awt_gross_amount, d.creation_date
  FROM ap_checks_all c
  JOIN ap_invoice_payments_all ip ON ip.check_id = c.check_id
  JOIN ap_invoice_distributions_all d ON d.invoice_id = ip.invoice_id
                                     AND d.awt_invoice_payment_id = ip.invoice_payment_id
  JOIN ap_awt_tax_rates_all r ON r.tax_rate_id = d.awt_tax_rate_id
  JOIN ap_tax_codes_all tc ON tc.name = r.tax_name AND tc.org_id = r.org_id
  JOIN ap_invoices_all i ON i.invoice_id = d.invoice_id
  JOIN ap_suppliers v ON v.vendor_id = i.vendor_id
 WHERE c.check_id >= 4024553
   AND c.org_id = 83
   AND c.check_date >= TRUNC(SYSDATE)
   AND d.line_type_lookup_code = 'AWT'
   AND tc.global_attribute4 = 'RET_GCIAS'
 ORDER BY d.awt_gross_amount DESC NULLS LAST
) WHERE ROWNUM <= 40;

PROMPT ===== FIN =====
SPOOL OFF
