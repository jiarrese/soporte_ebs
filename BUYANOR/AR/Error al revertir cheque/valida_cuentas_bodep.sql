-- Validacion: cuentas contables del metodo BODEP por cuenta bancaria (BUYANOR UO, org 824)
-- Una fila por cuenta bancaria x tipo de cuenta; marca las vacias.
-- Ejecutar con F5 en TOAD. Salida: valida_cuentas_bodep.txt
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 1000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\AR\Error al revertir cheque\valida_cuentas_bodep.txt"

COLUMN cuenta_bancaria FORMAT A40
COLUMN tipo_cuenta     FORMAT A22
COLUMN cuenta_contable FORMAT A40

PROMPT >>> 1. Cuentas del metodo BODEP por cuenta bancaria (org 824)
SELECT x.remit_bank_acct_use_id, ba.bank_account_name cuenta_bancaria, x.end_date,
       x.tipo_cuenta,
       NVL((SELECT k.concatenated_segments FROM gl_code_combinations_kfv k
             WHERE k.code_combination_id = x.ccid), '*** VACIA ***') cuenta_contable
FROM ( SELECT * FROM (
         SELECT rma.remit_bank_acct_use_id, rma.end_date,
                rma.cash_ccid, rma.receipt_clearing_ccid, rma.remittance_ccid, rma.factor_ccid,
                rma.short_term_debt_ccid, rma.bank_charges_ccid, rma.unapplied_ccid,
                rma.unidentified_ccid, rma.on_account_ccid, rma.earned_ccid, rma.unearned_ccid
         FROM   ar_receipt_method_accounts_all rma, ar_receipt_methods rm
         WHERE  rm.name = 'BODEP' AND rma.receipt_method_id = rm.receipt_method_id AND rma.org_id = 824)
       UNPIVOT INCLUDE NULLS (ccid FOR tipo_cuenta IN (
          cash_ccid             AS '01 EFECTIVO',
          receipt_clearing_ccid AS '02 COMPENSACION',
          remittance_ccid       AS '03 REMESA',
          factor_ccid           AS '04 FACTORING',
          short_term_debt_ccid  AS '05 DEUDA CORTO PLAZO',
          bank_charges_ccid     AS '06 GASTOS BANCARIOS',
          unapplied_ccid        AS '07 NO APLICADO',
          unidentified_ccid     AS '08 NO IDENTIFICADO',
          on_account_ccid       AS '09 A CUENTA',
          earned_ccid           AS '10 DTO DEVENGADO',
          unearned_ccid         AS '11 DTO NO DEVENGADO'))
     ) x,
     ce_bank_acct_uses_all bau, ce_bank_accounts ba
WHERE bau.bank_acct_use_id (+) = x.remit_bank_acct_use_id
AND   ba.bank_account_id (+)   = bau.bank_account_id
ORDER BY x.remit_bank_acct_use_id, x.tipo_cuenta;

PROMPT >>> 2. Resumen: cuentas VACIAS en la cuenta bancaria del recibo (12258)
SELECT tipo_cuenta
FROM ( SELECT rma.cash_ccid, rma.receipt_clearing_ccid, rma.remittance_ccid, rma.factor_ccid,
              rma.short_term_debt_ccid, rma.bank_charges_ccid, rma.unapplied_ccid,
              rma.unidentified_ccid, rma.on_account_ccid, rma.earned_ccid, rma.unearned_ccid
       FROM   ar_receipt_method_accounts_all rma, ar_receipt_methods rm
       WHERE  rm.name = 'BODEP' AND rma.receipt_method_id = rm.receipt_method_id
       AND    rma.org_id = 824 AND rma.remit_bank_acct_use_id = 12258)
UNPIVOT INCLUDE NULLS (ccid FOR tipo_cuenta IN (
          cash_ccid             AS 'EFECTIVO',
          receipt_clearing_ccid AS 'COMPENSACION',
          remittance_ccid       AS 'REMESA',
          factor_ccid           AS 'FACTORING',
          short_term_debt_ccid  AS 'DEUDA CORTO PLAZO',
          bank_charges_ccid     AS 'GASTOS BANCARIOS',
          unapplied_ccid        AS 'NO APLICADO',
          unidentified_ccid     AS 'NO IDENTIFICADO',
          on_account_ccid       AS 'A CUENTA',
          earned_ccid           AS 'DTO DEVENGADO',
          unearned_ccid         AS 'DTO NO DEVENGADO'))
WHERE ccid IS NULL;

PROMPT >>> 3. Confirmacion: recibos COMPENSADOS revertidos alguna vez en org 824
SELECT * FROM (
SELECT cr.receipt_number, cr.reversal_date, rm.name metodo, cr.remit_bank_acct_use_id
FROM   ar_cash_receipts_all cr, ar_receipt_methods rm
WHERE  cr.org_id = 824 AND cr.reversal_date IS NOT NULL
AND    rm.receipt_method_id = cr.receipt_method_id
AND    EXISTS (SELECT 1 FROM ar_cash_receipt_history_all h
               WHERE h.cash_receipt_id = cr.cash_receipt_id AND h.status = 'CLEARED')
ORDER  BY cr.reversal_date DESC) WHERE ROWNUM <= 20;

PROMPT ===== FIN =====
SPOOL OFF
