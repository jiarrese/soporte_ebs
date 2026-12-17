-- =====================================================================
-- Diagnostico: no se puede aplicar recibo 2100010 (lote 862819) a la
--              factura A-0013-00003871 - ZARZA RODOLFO JULIAN
-- Org: 824 BUYANOR UO  |  Solo lectura (SELECTs)
-- Ejecutar con F5 en TOAD. Salida en:
--   D:\soporte_ebs\BUYANOR\AR\Aplicar Recibo a Factura\salidas\diag_zarza_aplicacion.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 500
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\AR\Aplicar Recibo a Factura\salidas\diag_zarza_aplicacion.txt"

PROMPT >>> 1. Parties con el CUIT 20221968600 / nombre ZARZA RODOLFO
SELECT p.party_id, p.party_number, p.party_name, p.jgzz_fiscal_code, p.status
  FROM hz_parties p
 WHERE p.jgzz_fiscal_code LIKE '%22196860%'
    OR UPPER(p.party_name) LIKE 'ZARZA%RODOLFO%';

PROMPT >>> 2. Cuentas de cliente de esos parties
SELECT ca.cust_account_id, ca.account_number, ca.account_name, ca.party_id, ca.status, ca.creation_date
  FROM hz_cust_accounts ca
 WHERE ca.party_id IN (SELECT p.party_id FROM hz_parties p
                        WHERE p.jgzz_fiscal_code LIKE '%22196860%'
                           OR UPPER(p.party_name) LIKE 'ZARZA%RODOLFO%')
    OR ca.account_number = '111986';

PROMPT >>> 3. Sites / site uses en org 824 de esas cuentas
SELECT ca.account_number, cas.cust_acct_site_id, cas.org_id, cas.status site_status,
       su.site_use_id, su.site_use_code, su.location, su.status su_status, su.primary_flag
  FROM hz_cust_accounts ca
  JOIN hz_cust_acct_sites_all cas ON cas.cust_account_id = ca.cust_account_id
  JOIN hz_cust_site_uses_all su   ON su.cust_acct_site_id = cas.cust_acct_site_id
 WHERE (ca.party_id IN (SELECT p.party_id FROM hz_parties p
                         WHERE p.jgzz_fiscal_code LIKE '%22196860%'
                            OR UPPER(p.party_name) LIKE 'ZARZA%RODOLFO%')
        OR ca.account_number = '111986')
 ORDER BY ca.account_number, cas.org_id, su.site_use_code;

PROMPT >>> 4. Factura A-0013-00003871 (cabecera)
SELECT t.customer_trx_id, t.trx_number, t.org_id, tt.name tipo, tt.type clase,
       t.trx_date, t.complete_flag, t.status_trx, t.invoice_currency_code,
       t.bill_to_customer_id, cb.account_number bill_to_cta, t.bill_to_site_use_id,
       t.sold_to_customer_id, t.paying_customer_id, t.paying_site_use_id
  FROM ra_customer_trx_all t
  JOIN ra_cust_trx_types_all tt ON tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id
  LEFT JOIN hz_cust_accounts cb ON cb.cust_account_id = t.bill_to_customer_id
 WHERE t.trx_number = 'A-0013-00003871';

PROMPT >>> 5. Factura - payment schedule
SELECT ps.payment_schedule_id, ps.customer_trx_id, ps.org_id, ps.class, ps.status,
       ps.customer_id, ca.account_number, ps.customer_site_use_id,
       ps.trx_date, ps.gl_date, ps.due_date, ps.invoice_currency_code,
       ps.amount_due_original, ps.amount_due_remaining, ps.amount_in_dispute
  FROM ar_payment_schedules_all ps
  LEFT JOIN hz_cust_accounts ca ON ca.cust_account_id = ps.customer_id
 WHERE ps.trx_number = 'A-0013-00003871';

PROMPT >>> 6. Recibos del cliente (2100010 y los de los lotes 862818/862819)
SELECT cr.cash_receipt_id, cr.receipt_number, cr.org_id, cr.receipt_date, cr.status,
       cr.type, cr.amount, cr.currency_code, cr.pay_from_customer, ca.account_number,
       cr.customer_site_use_id, crh.status hist_status, crh.gl_date, b.name lote, b.status lote_status
  FROM ar_cash_receipts_all cr
  JOIN ar_cash_receipt_history_all crh ON crh.cash_receipt_id = cr.cash_receipt_id AND crh.current_record_flag = 'Y'
  LEFT JOIN ar_cash_receipt_history_all crh1 ON crh1.cash_receipt_id = cr.cash_receipt_id AND crh1.first_posted_record_flag = 'Y'
  LEFT JOIN ar_batches_all b ON b.batch_id = NVL(crh1.batch_id, crh.batch_id)
  LEFT JOIN hz_cust_accounts ca ON ca.cust_account_id = cr.pay_from_customer
 WHERE cr.org_id = 824
   AND (cr.receipt_number = '2100010'
        OR b.name IN ('862818','862819'));

PROMPT >>> 7. Recibos - payment schedule (saldo sin aplicar)
SELECT ps.payment_schedule_id, ps.cash_receipt_id, ps.trx_number, ps.status, ps.customer_id,
       ca.account_number, ps.customer_site_use_id, ps.trx_date, ps.gl_date,
       ps.amount_due_original, ps.amount_due_remaining
  FROM ar_payment_schedules_all ps
  LEFT JOIN hz_cust_accounts ca ON ca.cust_account_id = ps.customer_id
 WHERE ps.org_id = 824
   AND ps.class = 'PMT'
   AND ps.cash_receipt_id IN (SELECT cr.cash_receipt_id FROM ar_cash_receipts_all cr
                               WHERE cr.org_id = 824 AND cr.receipt_number = '2100010');

PROMPT >>> 8. Aplicaciones existentes del recibo 2100010
SELECT ra.receivable_application_id, ra.status, ra.display, ra.amount_applied,
       ra.applied_customer_trx_id, ra.applied_payment_schedule_id, ra.apply_date, ra.gl_date
  FROM ar_receivable_applications_all ra
 WHERE ra.cash_receipt_id IN (SELECT cr.cash_receipt_id FROM ar_cash_receipts_all cr
                               WHERE cr.org_id = 824 AND cr.receipt_number = '2100010')
 ORDER BY ra.receivable_application_id;

PROMPT >>> 9. Comparacion recibo vs factura (cuenta / site / moneda / fechas)
SELECT cr.receipt_number, cr.pay_from_customer rec_cust_id, car.account_number rec_cta,
       cr.customer_site_use_id rec_site_use, cr.receipt_date,
       ps.trx_number fac, ps.customer_id fac_cust_id, caf.account_number fac_cta,
       ps.customer_site_use_id fac_site_use, ps.trx_date fac_fecha, ps.status fac_status,
       DECODE(cr.pay_from_customer, ps.customer_id, 'MISMA CUENTA', '*** DISTINTA CUENTA ***') chk_cuenta,
       DECODE(cr.customer_site_use_id, ps.customer_site_use_id, 'MISMO SITE', '*** DISTINTO SITE ***') chk_site,
       DECODE(cr.currency_code, ps.invoice_currency_code, 'MISMA MONEDA', '*** DISTINTA MONEDA ***') chk_moneda,
       CASE WHEN ps.trx_date > cr.receipt_date THEN '*** FACTURA POSTERIOR AL RECIBO ***' ELSE 'OK' END chk_fecha
  FROM ar_cash_receipts_all cr
  CROSS JOIN ar_payment_schedules_all ps
  LEFT JOIN hz_cust_accounts car ON car.cust_account_id = cr.pay_from_customer
  LEFT JOIN hz_cust_accounts caf ON caf.cust_account_id = ps.customer_id
 WHERE cr.org_id = 824 AND cr.receipt_number = '2100010'
   AND ps.trx_number = 'A-0013-00003871';

PROMPT >>> 10. Relaciones entre cuentas (aplicacion cruzada)
SELECT r.cust_account_id, a1.account_number, r.related_cust_account_id, a2.account_number rel_cta,
       r.relationship_type, r.status, r.bill_to_flag, r.org_id
  FROM hz_cust_acct_relate_all r
  JOIN hz_cust_accounts a1 ON a1.cust_account_id = r.cust_account_id
  JOIN hz_cust_accounts a2 ON a2.cust_account_id = r.related_cust_account_id
 WHERE r.cust_account_id IN (SELECT ca.cust_account_id FROM hz_cust_accounts ca
                              WHERE ca.party_id IN (SELECT p.party_id FROM hz_parties p
                                                     WHERE p.jgzz_fiscal_code LIKE '%22196860%'
                                                        OR UPPER(p.party_name) LIKE 'ZARZA%RODOLFO%'))
    OR r.related_cust_account_id IN (SELECT ca.cust_account_id FROM hz_cust_accounts ca
                              WHERE ca.party_id IN (SELECT p.party_id FROM hz_parties p
                                                     WHERE p.jgzz_fiscal_code LIKE '%22196860%'
                                                        OR UPPER(p.party_name) LIKE 'ZARZA%RODOLFO%'));

PROMPT >>> 11. Form custom de aplicacion (para ubicar el LOV)
SELECT f.form_name, f.user_form_name, ff.function_name, ff.user_function_name
  FROM fnd_form_vl f
  LEFT JOIN fnd_form_functions_vl ff ON ff.form_id = f.form_id
 WHERE UPPER(f.user_form_name) LIKE '%APLIC%RECIB%'
    OR UPPER(ff.user_function_name) LIKE '%APLIC%RECIB%';

PROMPT ===== FIN =====
SPOOL OFF
