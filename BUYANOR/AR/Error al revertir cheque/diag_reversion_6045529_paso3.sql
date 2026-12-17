-- Diagnostico paso 3: comparar recibo con error (6045529 / 12258) vs recibo revertido OK (55248131 / 12259), org 824
-- Ejecutar con F5 en TOAD. Salida: diag_reversion_6045529_paso3.txt
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 500
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\AR\Error al revertir cheque\diag_reversion_6045529_paso3.txt"

COLUMN cta FORMAT A32
COLUMN cta_gastos FORMAT A32

PROMPT >>> 1. Cabecera de ambos recibos
SELECT cr.cash_receipt_id, cr.receipt_number, cr.type, cr.status, cr.amount, cr.currency_code,
       cr.exchange_rate_type, cr.receipt_date, cr.deposit_date, cr.reversal_date,
       cr.remit_bank_acct_use_id, cr.customer_site_use_id, cr.receivables_trx_id,
       cr.override_remit_account_flag, cr.selected_for_factoring_flag, cr.selected_remittance_batch_id
FROM   ar_cash_receipts_all cr
WHERE  cr.org_id = 824 AND cr.receipt_number IN ('6045529','55248131')
ORDER  BY cr.receipt_number, cr.cash_receipt_id;

PROMPT >>> 2. Historial de ambos (cuentas por fila)
SELECT cr.receipt_number, h.cash_receipt_history_id, h.status, h.current_record_flag, h.gl_date, h.amount,
       h.factor_flag, h.factor_discount_amount, h.batch_id, h.posting_control_id,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = h.account_code_combination_id) cta,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = h.bank_charge_account_ccid) cta_gastos
FROM   ar_cash_receipts_all cr, ar_cash_receipt_history_all h
WHERE  cr.org_id = 824 AND cr.receipt_number IN ('6045529','55248131')
AND    h.cash_receipt_id = cr.cash_receipt_id
ORDER  BY cr.receipt_number, h.cash_receipt_history_id;

PROMPT >>> 3. Distribuciones (AR_DISTRIBUTIONS) de ambos: buscar cuentas nulas o incompletas
SELECT cr.receipt_number, d.source_table, d.source_type, d.line_id, d.amount_dr, d.amount_cr,
       d.code_combination_id,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = d.code_combination_id) cta
FROM   ar_cash_receipts_all cr, ar_cash_receipt_history_all h, ar_distributions_all d
WHERE  cr.org_id = 824 AND cr.receipt_number IN ('6045529','55248131')
AND    h.cash_receipt_id = cr.cash_receipt_id
AND    d.source_table = 'CRH' AND d.source_id = h.cash_receipt_history_id
UNION ALL
SELECT cr.receipt_number, d.source_table, d.source_type, d.line_id, d.amount_dr, d.amount_cr,
       d.code_combination_id,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = d.code_combination_id)
FROM   ar_cash_receipts_all cr, ar_receivable_applications_all ra, ar_distributions_all d
WHERE  cr.org_id = 824 AND cr.receipt_number IN ('6045529','55248131')
AND    ra.cash_receipt_id = cr.cash_receipt_id
AND    d.source_table = 'RA' AND d.source_id = ra.receivable_application_id
UNION ALL
SELECT cr.receipt_number, d.source_table, d.source_type, d.line_id, d.amount_dr, d.amount_cr,
       d.code_combination_id,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = d.code_combination_id)
FROM   ar_cash_receipts_all cr, ar_misc_cash_distributions_all m, ar_distributions_all d
WHERE  cr.org_id = 824 AND cr.receipt_number IN ('6045529','55248131')
AND    m.cash_receipt_id = cr.cash_receipt_id
AND    d.source_table = 'MCD' AND d.source_id = m.misc_cash_distribution_id
ORDER  BY 1, 2, 4;

PROMPT >>> 4. Conciliacion en Cash Management de ambos recibos (y del recibo Conciliacion -6500)
SELECT cr.receipt_number, cr.cash_receipt_id, cr.amount, r.statement_line_id, r.reference_type,
       r.status_flag, r.current_record_flag, r.creation_date,
       sl.line_number, sl.trx_type, sl.amount sl_amount, sl.status sl_status, sh.statement_number
FROM   ar_cash_receipts_all cr, ar_cash_receipt_history_all h,
       ce_statement_reconcils_all r, ce_statement_lines sl, ce_statement_headers sh
WHERE  cr.org_id = 824 AND cr.receipt_number IN ('6045529','55248131')
AND    h.cash_receipt_id = cr.cash_receipt_id
AND    r.reference_id = h.cash_receipt_history_id AND r.reference_type = 'RECEIPT'
AND    sl.statement_line_id = r.statement_line_id
AND    sh.statement_header_id = sl.statement_header_id
ORDER  BY cr.receipt_number, r.creation_date;

PROMPT ===== FIN =====
SPOOL OFF
