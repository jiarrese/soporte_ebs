-- Excluye remesas de la LOV de lotes (record group XX_AR_BATCHES2 del form XXARAPLIC)
-- Recrea BOLINF.XX_AR_REC_A_APLIC_V con un solo cambio: AND rbv.type NOT IN ('REMITTANCE','CLEARANCE')
-- Backup del DDL original: BOLINF.BKP_XX_REC_A_APLIC_V_20261215. Rollback: rollback_xx_ar_rec_a_aplic_v.sql
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\SIR COTTON\AR\Error Aplicación Recibos\salidas\excluye_remesas_vista.txt"

PROMPT >>> 1. Recreo la vista
CREATE OR REPLACE FORCE EDITIONABLE VIEW "BOLINF"."XX_AR_REC_A_APLIC_V" ("BATCH_NAME", "CUSTOMER_NAME", "CUSTOMER_NUMBER", "CUSTOMER_ID", "BATCH_ID") AS
  SELECT DISTINCT rbv.name batch_name,
                  hp.party_name, --rc.customer_name   ,
                  hca.account_number, --rc.customer_number   ,
                   hca.cust_account_id, --rc.customer_id   ,
                   rbv.batch_id
     FROM ar_batches_all rbv,
          ar_Cash_receipts cr,
          ar_cash_receipt_history crh,
          ar_payment_schedules ps,
           hz_parties  hp , -- ra_customers rc
           hz_cust_accounts hca -- ra_customers rc
    WHERE     rbv.batch_id = crh.batch_id
          AND cr.cash_receipt_id = crh.cash_receipt_id
          AND hca.cust_account_id = cr.pay_from_customer
          AND ps.cash_receipt_id(+) = cr.cash_receipt_id
          AND NVL (crh.current_record_flag, 'Y') = 'Y'
          AND crh.status <> 'REVERSED'
          AND rbv.type NOT IN ('REMITTANCE','CLEARANCE') -- 15/12/2026: excluye remesas/compensaciones de la LOV (pedido Nora)
          AND hca.party_id = hp.party_id
   UNION ALL
   SELECT DISTINCT rbv.name batch_name,
                   hp.party_name, --rc.customer_name   ,
                  hca.account_number, --rc.customer_number   ,
                   hca.cust_account_id, --rc.customer_id   ,
                   rbv.batch_id
     FROM    hz_parties  hp , -- ra_customers rc
                 hz_cust_accounts hca, -- ra_customers rc,
                 ar_batches_all rbv
    WHERE hca.cust_account_id = rbv.attribute1
        AND hca.party_id = hp.party_id
        AND batch_applied_status LIKE 'POSTBATCH_WAITING';

PROMPT >>> 2. Estado de la vista y sinonimo
COLUMN owner FORMAT A15
COLUMN object_name FORMAT A40
SELECT owner, object_name, object_type, status, last_ddl_time
  FROM dba_objects
 WHERE object_name = 'XX_AR_REC_A_APLIC_V'
 ORDER BY owner;

PROMPT >>> 3. Errores de compilacion (si hay)
SELECT line, position, text FROM dba_errors WHERE owner = 'BOLINF' AND name = 'XX_AR_REC_A_APLIC_V';

PROMPT >>> 4. Como queda la LOV del lote 1515 en SIR COTTON (misma logica sobre tablas _ALL, org 995)
COLUMN party_name FORMAT A40
COLUMN batch_name FORMAT A12
SELECT DISTINCT rbv.name batch_name, hp.party_name, hca.account_number, rbv.batch_id, rbv.type, rbv.batch_date
  FROM ar_batches_all rbv, ar_cash_receipts_all cr, ar_cash_receipt_history_all crh,
       ar_payment_schedules_all ps, hz_parties hp, hz_cust_accounts hca
 WHERE rbv.batch_id = crh.batch_id
   AND cr.cash_receipt_id = crh.cash_receipt_id
   AND hca.cust_account_id = cr.pay_from_customer
   AND ps.cash_receipt_id(+) = cr.cash_receipt_id
   AND NVL(crh.current_record_flag,'Y') = 'Y'
   AND crh.status <> 'REVERSED'
   AND rbv.type NOT IN ('REMITTANCE','CLEARANCE')
   AND hca.party_id = hp.party_id
   AND cr.org_id = 995
   AND rbv.name = '1515'
 ORDER BY rbv.batch_id, hp.party_name;

PROMPT ===== FIN =====
SPOOL OFF
