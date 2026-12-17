-- Diagnostico: LOV de lotes trae dos NEOCYAVO para el lote 1515 (SIR COTTON UO, org 995)
-- Ejecutar con F5 en TOAD (PAAA1I). Salida en salidas\diag_lote_1515_neocyavo.txt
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
SPOOL "D:\soporte_ebs\SIR COTTON\AR\Error Aplicación Recibos\salidas\diag_lote_1515_neocyavo.txt"

COLUMN party_name FORMAT A40
COLUMN uo FORMAT A25
COLUMN batch_name FORMAT A12
COLUMN receipt_number FORMAT A25
COLUMN account_number FORMAT A15
COLUMN location FORMAT A25

PROMPT >>> 1. Lotes llamados 1515 en TODAS las UO (sin filtro de org)
SELECT b.org_id, hou.name uo, b.batch_id, b.name batch_name, b.status, b.batch_date,
       b.control_count, b.control_amount, b.type
  FROM ar_batches_all b, hr_operating_units hou
 WHERE b.name = '1515'
   AND hou.organization_id (+) = b.org_id
 ORDER BY b.org_id;

PROMPT >>> 2. Recibos de NEOCYAVO en lotes 1515 (todas las UO) con estado y saldo
SELECT cr.org_id, hou.name uo, b.batch_id, b.name batch_name, cr.cash_receipt_id,
       cr.receipt_number, cr.receipt_date, cr.amount, cr.status cr_status,
       crh.status hist_status, ps.status ps_status, ps.amount_due_remaining,
       cr.pay_from_customer, ca.account_number, p.party_name,
       cr.customer_site_use_id, su.location, su.org_id site_org_id
  FROM ar_cash_receipts_all cr,
       ar_cash_receipt_history_all crh,
       ar_batches_all b,
       ar_payment_schedules_all ps,
       hz_cust_accounts ca,
       hz_parties p,
       hz_cust_site_uses_all su,
       hr_operating_units hou
 WHERE crh.cash_receipt_id = cr.cash_receipt_id
   AND crh.current_record_flag = 'Y'
   AND b.batch_id = NVL(crh.batch_id, (SELECT h2.batch_id FROM ar_cash_receipt_history_all h2
                                         WHERE h2.cash_receipt_id = cr.cash_receipt_id
                                           AND h2.first_posted_record_flag = 'Y' AND ROWNUM = 1))
   AND b.name = '1515'
   AND ps.cash_receipt_id (+) = cr.cash_receipt_id
   AND ca.cust_account_id (+) = cr.pay_from_customer
   AND p.party_id (+) = ca.party_id
   AND su.site_use_id (+) = cr.customer_site_use_id
   AND hou.organization_id (+) = cr.org_id
   AND UPPER(p.party_name) LIKE '%NEOCYAVO%'
 ORDER BY cr.org_id, cr.cash_receipt_id;

PROMPT >>> 3. Todos los recibos de lotes 1515 por UO y cliente (lo que deberia mostrar la LOV)
SELECT cr.org_id, b.batch_id, p.party_name, ca.account_number, cr.status cr_status,
       COUNT(*) cant, SUM(cr.amount) importe
  FROM ar_cash_receipts_all cr,
       ar_cash_receipt_history_all crh,
       ar_batches_all b,
       hz_cust_accounts ca,
       hz_parties p
 WHERE crh.cash_receipt_id = cr.cash_receipt_id
   AND crh.first_posted_record_flag = 'Y'
   AND b.batch_id = crh.batch_id
   AND b.name = '1515'
   AND ca.cust_account_id (+) = cr.pay_from_customer
   AND p.party_id (+) = ca.party_id
 GROUP BY cr.org_id, b.batch_id, p.party_name, ca.account_number, cr.status
 ORDER BY p.party_name, cr.org_id;

PROMPT >>> 4. Cuentas cliente NEOCYAVO (puede haber mas de una cuenta para la misma party)
SELECT p.party_id, p.party_name, ca.cust_account_id, ca.account_number, ca.status,
       su.org_id, su.site_use_id, su.site_use_code, su.location, su.status su_status
  FROM hz_parties p, hz_cust_accounts ca, hz_cust_acct_sites_all cas, hz_cust_site_uses_all su
 WHERE UPPER(p.party_name) LIKE '%NEOCYAVO%'
   AND ca.party_id = p.party_id
   AND cas.cust_account_id (+) = ca.cust_account_id
   AND su.cust_acct_site_id (+) = cas.cust_acct_site_id
   AND su.site_use_code (+) = 'BILL_TO'
 ORDER BY ca.account_number, su.org_id;

PROMPT >>> 5. Objetos custom candidatos a fuente de la LOV (vistas/paquetes de aplicacion de recibos por lote)
COLUMN object_name FORMAT A40
SELECT owner, object_name, object_type, status, last_ddl_time
  FROM all_objects
 WHERE object_name LIKE 'XX%'
   AND (object_name LIKE '%RECIB%' OR object_name LIKE '%LOTE%' OR object_name LIKE '%APLIC%' OR object_name LIKE '%RCPT%' OR object_name LIKE '%BATCH%')
   AND object_type IN ('VIEW','PACKAGE','PACKAGE BODY','FUNCTION','SYNONYM')
 ORDER BY object_name, object_type;

PROMPT ===== FIN =====
SPOOL OFF
