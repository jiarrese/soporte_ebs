-- =====================================================================
-- Diagnostico AAD "Accrual Basis" / SLAM XX_STD_ACCRUAL (Payables)
-- Error XXAPPROP check_id 4027583: "La definicion contable de aplicacion
-- Accrual Basis de propiedad de Oracle no se ha validado"
-- Solo lectura. Ejecutar con F5 en TOAD.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\diag_aad_xx_std_accrual.txt"

PROMPT >>> 1. AADs asignadas al SLAM XX_STD_ACCRUAL y su estado de compilacion
SELECT amr.accounting_method_code,
       amr.application_id,
       amr.product_rule_type_code,
       amr.product_rule_code,
       prt.name                      aad_name,
       prb.compile_status_code,      -- Y = valida
       prb.enabled_flag,
       prb.locking_status_flag,
       prb.version_num,
       TO_CHAR(prb.last_update_date,'DD/MM/YYYY HH24:MI') last_upd,
       fu.user_name                  last_upd_by,
       amr.start_date_active,
       amr.end_date_active
  FROM xla_acctg_method_rules amr,
       xla_product_rules_b    prb,
       xla_product_rules_tl   prt,
       fnd_user               fu
 WHERE amr.accounting_method_code = 'XX_STD_ACCRUAL'
   AND prb.application_id         = amr.application_id
   AND prb.amb_context_code       = amr.amb_context_code
   AND prb.product_rule_type_code = amr.product_rule_type_code
   AND prb.product_rule_code      = amr.product_rule_code
   AND prt.application_id         = prb.application_id
   AND prt.amb_context_code       = prb.amb_context_code
   AND prt.product_rule_type_code = prb.product_rule_type_code
   AND prt.product_rule_code      = prb.product_rule_code
   AND prt.language               = USERENV('LANG')
   AND fu.user_id(+)              = prb.last_updated_by
 ORDER BY amr.application_id;

PROMPT >>> 2. Definiciones de lineas (JLD) de Payables NO validas
SELECT ldb.amb_context_code, ldb.event_class_code, ldb.event_type_code,
       ldb.line_definition_owner_code, ldb.line_definition_code,
       ldb.validation_status_code, ldb.enabled_flag,
       TO_CHAR(ldb.last_update_date,'DD/MM/YYYY HH24:MI') last_upd,
       fu.user_name last_upd_by
  FROM xla_line_definitions_b ldb, fnd_user fu
 WHERE ldb.application_id = 200
   AND NVL(ldb.validation_status_code,'N') <> 'Y'
   AND fu.user_id(+) = ldb.last_updated_by
 ORDER BY ldb.last_update_date DESC;

PROMPT >>> 3. Componentes AMB de Payables modificados en los ultimos 60 dias
SELECT 'JLD' tipo, line_definition_code codigo, event_class_code extra,
       TO_CHAR(last_update_date,'DD/MM/YYYY HH24:MI') last_upd, last_updated_by
  FROM xla_line_definitions_b
 WHERE application_id = 200 AND last_update_date > SYSDATE - 60
UNION ALL
SELECT 'JLT', accounting_line_code, event_class_code,
       TO_CHAR(last_update_date,'DD/MM/YYYY HH24:MI'), last_updated_by
  FROM xla_acct_line_types_b
 WHERE application_id = 200 AND last_update_date > SYSDATE - 60
UNION ALL
SELECT 'ADR', segment_rule_code, amb_context_code,
       TO_CHAR(last_update_date,'DD/MM/YYYY HH24:MI'), last_updated_by
  FROM xla_seg_rules_b
 WHERE application_id = 200 AND last_update_date > SYSDATE - 60
UNION ALL
SELECT 'AAD', product_rule_code, compile_status_code,
       TO_CHAR(last_update_date,'DD/MM/YYYY HH24:MI'), last_updated_by
  FROM xla_product_rules_b
 WHERE application_id = 200 AND last_update_date > SYSDATE - 60
 ORDER BY 4 DESC;

PROMPT >>> 4. Parches aplicados en los ultimos 60 dias
SELECT patch_name, patch_type,
       TO_CHAR(creation_date,'DD/MM/YYYY HH24:MI') aplicado
  FROM ad_applied_patches
 WHERE creation_date > SYSDATE - 60
 ORDER BY creation_date DESC;

PROMPT >>> 5. Estado contable de la factura 4799764 y del pago 4027583
SELECT xte.entity_code, xte.source_id_int_1, xe.event_id, xe.event_type_code,
       xe.event_status_code, xe.process_status_code,
       TO_CHAR(xe.event_date,'DD/MM/YYYY') event_date
  FROM xla.xla_transaction_entities xte, xla_events xe
 WHERE xte.application_id = 200
   AND xe.application_id  = 200
   AND xe.entity_id       = xte.entity_id
   AND ( (xte.entity_code = 'AP_INVOICES' AND xte.source_id_int_1 = 4799764)
      OR (xte.entity_code = 'AP_PAYMENTS' AND xte.source_id_int_1 = 4027583) )
 ORDER BY xte.entity_code, xe.event_id;

PROMPT ===== FIN =====
SPOOL OFF
