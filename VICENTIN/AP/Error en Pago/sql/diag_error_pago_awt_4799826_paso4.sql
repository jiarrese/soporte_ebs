-- =====================================================================
-- Diagnóstico error pago Vicentin - PASO 4
-- Varios pagos fallan con WITHHOLDING_AMOUNT NULL: cambios recientes de setup
-- de retenciones, objetos JL modificados y estado de períodos AP.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\diag_error_pago_awt_4799826_paso4.txt"

PROMPT >>> 1. Objetos de retenciones (JL / AP_AWT / AP_CALC_WITHHOLDING) modificados en los ultimos 60 dias
SELECT owner, object_name, object_type, status, last_ddl_time
  FROM dba_objects
 WHERE (object_name LIKE 'JL_ZZ_AP%' OR object_name LIKE 'JL_AR_AP%'
        OR object_name LIKE 'AP_AWT%' OR object_name LIKE 'AP_CALC_WITHHOLDING%'
        OR object_name LIKE 'XX%AWT%' OR object_name LIKE 'XX%WITHHOLD%' OR object_name LIKE 'XX%RETEN%')
   AND last_ddl_time >= SYSDATE - 60
 ORDER BY last_ddl_time DESC;

PROMPT >>> 2. Objetos JL/AP de retenciones INVALIDOS
SELECT owner, object_name, object_type, status, last_ddl_time
  FROM dba_objects
 WHERE (object_name LIKE 'JL_ZZ_AP%' OR object_name LIKE 'JL_AR_AP%'
        OR object_name LIKE 'AP_AWT%' OR object_name LIKE 'AP_CALC_WITHHOLDING%')
   AND status <> 'VALID';

PROMPT >>> 3. Triggers activos sobre tablas de retenciones
SELECT owner, trigger_name, table_name, status
  FROM dba_triggers
 WHERE table_name IN ('AP_AWT_TEMP_DISTRIBUTIONS_ALL','AP_INVOICE_DISTRIBUTIONS_ALL','JL_ZZ_AP_INV_DIS_WH_ALL',
                      'AP_AWT_TAX_RATES_ALL','AP_TAX_CODES_ALL','JL_ZZ_AP_SUP_AWT_CD_ALL');

PROMPT >>> 4. Codigos de impuesto AWT org 83 modificados desde 15/11/2026
SELECT tax_id, name, tax_rate, inactive_date, enabled_flag, last_update_date, last_updated_by
  FROM ap_tax_codes_all
 WHERE org_id = 83
   AND tax_type = 'AWT'
   AND last_update_date >= TO_DATE('15/11/2026','DD/MM/YYYY')
 ORDER BY last_update_date;

PROMPT >>> 5. Tasas de retencion org 83 creadas/modificadas desde 15/11/2026
SELECT tax_rate_id, tax_name, tax_rate, rate_type, start_date, end_date, start_amount, end_amount,
       vendor_id, creation_date, last_update_date, last_updated_by
  FROM ap_awt_tax_rates_all
 WHERE org_id = 83
   AND (last_update_date >= TO_DATE('15/11/2026','DD/MM/YYYY')
        OR creation_date >= TO_DATE('15/11/2026','DD/MM/YYYY'))
 ORDER BY last_update_date;

PROMPT >>> 6. Tipos de retencion modificados desde 15/11/2026
SELECT awt_type_code, description, last_update_date, last_updated_by, start_date_active, end_date_active
  FROM jl_zz_ap_awt_types
 WHERE last_update_date >= TO_DATE('15/11/2026','DD/MM/YYYY');

PROMPT >>> 7. Codigos de retencion de proveedores modificados desde 15/11/2026 (por usuario y dia)
SELECT TRUNC(c.last_update_date) dia, c.last_updated_by, u.user_name, COUNT(*) cant,
       COUNT(c.exemption_rate) con_exencion
  FROM jl_zz_ap_sup_awt_cd_all c
  LEFT JOIN fnd_user u ON u.user_id = c.last_updated_by
 WHERE c.org_id = 83
   AND c.last_update_date >= TO_DATE('15/11/2026','DD/MM/YYYY')
 GROUP BY TRUNC(c.last_update_date), c.last_updated_by, u.user_name
 ORDER BY 1;

PROMPT >>> 8. Estado de periodos AP nov/dic 2026 (ledger de org 83)
SELECT ps.period_name, ps.closing_status, ps.start_date, ps.end_date
  FROM gl_period_statuses ps
 WHERE ps.application_id = 200
   AND ps.set_of_books_id = (SELECT set_of_books_id FROM ap_system_parameters_all WHERE org_id = 83)
   AND ps.start_date >= TO_DATE('01/10/2026','DD/MM/YYYY')
   AND ps.start_date <  TO_DATE('01/02/2027','DD/MM/YYYY')
 ORDER BY ps.start_date;

PROMPT >>> 9. Pagos de hoy org 83: fecha contable vs fecha de pago, por moneda
SELECT TRUNC(c.check_date) fecha_pago, TRUNC(ph.accounting_date) fecha_contable, c.currency_code,
       COUNT(DISTINCT c.check_id) cant
  FROM ap_checks_all c
  JOIN ap_payment_history_all ph ON ph.check_id = c.check_id
                                AND ph.transaction_type = 'PAYMENT CREATED'
 WHERE c.org_id = 83
   AND c.check_date >= TRUNC(SYSDATE) - 7
 GROUP BY TRUNC(c.check_date), TRUNC(ph.accounting_date), c.currency_code
 ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
