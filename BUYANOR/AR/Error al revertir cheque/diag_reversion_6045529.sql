-- Diagnostico: error "segmento Compania" al revertir recibo 6045529 con ND (BUYANOR UO, org 824)
-- Ejecutar con F5 en TOAD. Salida: diag_reversion_6045529.txt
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
SPOOL "D:\soporte_ebs\BUYANOR\AR\Error al revertir cheque\diag_reversion_6045529.txt"

PROMPT >>> 1. Recibo 6045529 (org 824)
SELECT cr.cash_receipt_id, cr.receipt_number, cr.status, cr.amount,
       ca.account_number cliente, cr.customer_site_use_id,
       rm.name metodo, cr.remit_bank_acct_use_id,
       cr.reversal_date, cr.reversal_category
FROM   ar_cash_receipts_all cr, hz_cust_accounts ca, ar_receipt_methods rm
WHERE  cr.receipt_number = '6045529' AND cr.org_id = 824
AND    ca.cust_account_id (+) = cr.pay_from_customer
AND    rm.receipt_method_id = cr.receipt_method_id;

PROMPT >>> 2. Site uses del cliente 155053 en org 824 (cuentas REC/REV y vendedor)
SELECT su.site_use_id, su.site_use_code, su.location, su.status, su.primary_flag,
       su.primary_salesrep_id,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = su.gl_id_rec) cta_rec,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = su.gl_id_rev) cta_rev
FROM   hz_cust_accounts ca, hz_cust_acct_sites_all cas, hz_cust_site_uses_all su
WHERE  ca.account_number = '155053'
AND    cas.cust_account_id = ca.cust_account_id AND cas.org_id = 824
AND    su.cust_acct_site_id = cas.cust_acct_site_id
ORDER  BY su.site_use_code, su.location;

PROMPT >>> 3. Tipo de transaccion ND CH RECH BS AS (org 824)
SELECT t.cust_trx_type_id, t.name, t.type, t.status, t.end_date,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = t.gl_id_rec) cta_rec,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = t.gl_id_rev) cta_rev
FROM   ra_cust_trx_types_all t
WHERE  t.name = 'ND CH RECH BS AS' AND t.org_id = 824;

PROMPT >>> 4. AutoContabilidad REC / REV (org 824)
SELECT d.type, s.segment, s.segment_num, s.table_name, s.constant
FROM   ra_account_defaults_all d, ra_account_default_segments s
WHERE  d.org_id = 824 AND d.type IN ('REC','REV')
AND    s.gl_default_id = d.gl_default_id
ORDER  BY d.type, s.segment_num;

PROMPT >>> 5. Vendedor primario del cliente y sus cuentas
SELECT sr.salesrep_id, sr.name, sr.status, sr.end_date_active,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = sr.gl_id_rec) cta_rec,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = sr.gl_id_rev) cta_rev
FROM   ra_salesreps_all sr
WHERE  sr.org_id = 824
AND    sr.salesrep_id IN (SELECT su.primary_salesrep_id
                          FROM hz_cust_accounts ca, hz_cust_acct_sites_all cas, hz_cust_site_uses_all su
                          WHERE ca.account_number = '155053' AND cas.cust_account_id = ca.cust_account_id
                          AND cas.org_id = 824 AND su.cust_acct_site_id = cas.cust_acct_site_id);

PROMPT >>> 6. Comparacion: ultimas ND por reversion OK en org 824 (site, vendedor, cuentas)
SELECT * FROM (
SELECT ct.trx_number, ct.trx_date, ca.account_number cliente,
       ct.bill_to_site_use_id, su.location, su.primary_salesrep_id,
       ct.primary_salesrep_id nd_salesrep,
       (SELECT concatenated_segments FROM gl_code_combinations_kfv k WHERE k.code_combination_id = su.gl_id_rec) site_cta_rec,
       (SELECT k.concatenated_segments FROM ra_cust_trx_line_gl_dist_all g, gl_code_combinations_kfv k
         WHERE g.customer_trx_id = ct.customer_trx_id AND g.account_class = 'REC' AND g.latest_rec_flag = 'Y'
         AND k.code_combination_id = g.code_combination_id) nd_cta_rec
FROM   ra_customer_trx_all ct, hz_cust_accounts ca, hz_cust_site_uses_all su
WHERE  ct.org_id = 824 AND ct.reversed_cash_receipt_id IS NOT NULL
AND    ca.cust_account_id = ct.bill_to_customer_id
AND    su.site_use_id (+) = ct.bill_to_site_use_id
ORDER  BY ct.creation_date DESC) WHERE ROWNUM <= 10;

PROMPT ===== FIN =====
SPOOL OFF
