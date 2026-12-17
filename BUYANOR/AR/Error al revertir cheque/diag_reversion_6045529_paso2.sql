-- Diagnostico paso 2: cuentas de aplicaciones / metodo de recibo / historial del recibo 6045529 (org 824)
-- Ejecutar con F5 en TOAD. Salida: diag_reversion_6045529_paso2.txt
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
SPOOL "D:\soporte_ebs\BUYANOR\AR\Error al revertir cheque\diag_reversion_6045529_paso2.txt"

PROMPT >>> 1. Aplicaciones del recibo 18298773 y su cuenta
SELECT ra.receivable_application_id, ra.status, ra.application_type, ra.display,
       ra.amount_applied, ra.gl_date, ra.applied_customer_trx_id,
       (SELECT trx_number FROM ra_customer_trx_all t WHERE t.customer_trx_id = ra.applied_customer_trx_id) trx,
       ra.receivables_trx_id,
       ra.code_combination_id,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = ra.code_combination_id) cta
FROM   ar_receivable_applications_all ra
WHERE  ra.cash_receipt_id = 18298773
ORDER  BY ra.receivable_application_id;

PROMPT >>> 2. Actividades (receivables_trx) usadas en las aplicaciones
SELECT rt.receivables_trx_id, rt.name, rt.type, rt.status,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = rt.code_combination_id) cta
FROM   ar_receivables_trx_all rt
WHERE  rt.receivables_trx_id IN (SELECT receivables_trx_id FROM ar_receivable_applications_all WHERE cash_receipt_id = 18298773);

PROMPT >>> 3. Historial del recibo 18298773 (cuentas por fila)
SELECT h.cash_receipt_history_id, h.status, h.current_record_flag, h.gl_date, h.amount,
       h.factor_discount_amount, h.account_code_combination_id,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = h.account_code_combination_id) cta,
       h.bank_charge_account_ccid,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = h.bank_charge_account_ccid) cta_gastos
FROM   ar_cash_receipt_history_all h
WHERE  h.cash_receipt_id = 18298773
ORDER  BY h.cash_receipt_history_id;

PROMPT >>> 4. Cuentas del metodo BODEP / cuenta bancaria remesa 12258
SELECT rma.receipt_method_id, rma.remit_bank_acct_use_id, rma.start_date, rma.end_date,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = rma.cash_ccid) cash,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = rma.receipt_clearing_ccid) clearing,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = rma.remittance_ccid) remesa,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = rma.factor_ccid) factoring,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = rma.short_term_debt_ccid) deuda_cp,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = rma.bank_charges_ccid) gastos_banc,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = rma.unapplied_ccid) no_aplic,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = rma.unidentified_ccid) no_ident,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = rma.on_account_ccid) a_cuenta
FROM   ar_receipt_method_accounts_all rma, ar_receipt_methods rm
WHERE  rm.name = 'BODEP' AND rma.receipt_method_id = rm.receipt_method_id AND rma.org_id = 824;

PROMPT >>> 5. Recibos revertidos OK recientes (metodo, estado previo, cta bancaria) para comparar
SELECT * FROM (
SELECT cr.receipt_number, cr.reversal_date, rm.name metodo, cr.remit_bank_acct_use_id,
       ct.trx_number nd,
       (SELECT h.status FROM ar_cash_receipt_history_all h
         WHERE h.cash_receipt_id = cr.cash_receipt_id AND h.reversal_cash_receipt_hist_id IS NOT NULL
         AND ROWNUM = 1) estado_al_revertir
FROM   ra_customer_trx_all ct, ar_cash_receipts_all cr, ar_receipt_methods rm
WHERE  ct.org_id = 824 AND ct.reversed_cash_receipt_id = cr.cash_receipt_id
AND    rm.receipt_method_id = cr.receipt_method_id
ORDER  BY ct.creation_date DESC) WHERE ROWNUM <= 10;

PROMPT >>> 6. Intentos previos sobre este recibo (ND o historial con reversion)
SELECT ct.trx_number, ct.creation_date, ct.complete_flag
FROM   ra_customer_trx_all ct WHERE ct.reversed_cash_receipt_id = 18298773;

PROMPT ===== FIN =====
SPOOL OFF
