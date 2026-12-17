-- Diagnostico paso 4: tipo de ND usado en reversiones OK vs ND CH RECH BS AS (org 824)
-- Ejecutar con F5 en TOAD. Salida: diag_reversion_6045529_paso4.txt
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
SPOOL "D:\soporte_ebs\BUYANOR\AR\Error al revertir cheque\diag_reversion_6045529_paso4.txt"

COLUMN tipo FORMAT A25
COLUMN cta  FORMAT A32

PROMPT >>> 1. Tipo de ND, origen y cuentas de las ultimas ND por reversion OK
SELECT * FROM (
SELECT ct.trx_number, ct.trx_date, t.name tipo, ct.cust_trx_type_id, bs.name origen,
       cr.receipt_number, cr.remit_bank_acct_use_id
FROM   ra_customer_trx_all ct, ra_cust_trx_types_all t, ra_batch_sources_all bs, ar_cash_receipts_all cr
WHERE  ct.org_id = 824 AND ct.reversed_cash_receipt_id IS NOT NULL
AND    t.cust_trx_type_id = ct.cust_trx_type_id AND t.org_id = ct.org_id
AND    bs.batch_source_id = ct.batch_source_id AND bs.org_id = ct.org_id
AND    cr.cash_receipt_id = ct.reversed_cash_receipt_id
ORDER  BY ct.creation_date DESC) WHERE ROWNUM <= 15;

PROMPT >>> 2. Distribuciones de una ND OK (X-9999-00002548): de donde salio cada cuenta
SELECT ct.trx_number, g.account_class, g.amount,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = g.code_combination_id) cta
FROM   ra_customer_trx_all ct, ra_cust_trx_line_gl_dist_all g
WHERE  ct.org_id = 824 AND ct.trx_number = 'X-9999-00002548'
AND    g.customer_trx_id = ct.customer_trx_id
ORDER  BY g.account_class;

PROMPT >>> 3. Configuracion completa de los tipos de ND usados en reversiones (incluye ND CH RECH BS AS)
SELECT t.cust_trx_type_id, t.name tipo, t.type, t.status, t.start_date, t.end_date,
       t.accounting_affect_flag, t.tax_calculation_flag, t.creation_sign, t.post_to_gl,
       t.default_status, t.default_term, t.credit_memo_type_id,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = t.gl_id_rec)      cta_rec,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = t.gl_id_rev)      cta_rev,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = t.gl_id_tax)      cta_tax,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = t.gl_id_freight)  cta_flete,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = t.gl_id_clearing) cta_clearing,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = t.gl_id_unbilled) cta_unbilled,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = t.gl_id_unearned) cta_unearned
FROM   ra_cust_trx_types_all t
WHERE  t.org_id = 824
AND   (t.name = 'ND CH RECH BS AS'
       OR t.cust_trx_type_id IN (SELECT ct.cust_trx_type_id FROM ra_customer_trx_all ct
                                 WHERE ct.org_id = 824 AND ct.reversed_cash_receipt_id IS NOT NULL
                                 AND ct.creation_date > SYSDATE - 60));

PROMPT >>> 4. AutoContabilidad completa (todos los tipos) org 824
SELECT d.type, s.segment_num, s.segment, s.table_name, s.constant
FROM   ra_account_defaults_all d, ra_account_default_segments s
WHERE  d.org_id = 824 AND s.gl_default_id = d.gl_default_id
ORDER  BY d.type, s.segment_num;

PROMPT ===== FIN =====
SPOOL OFF
