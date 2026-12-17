-- ROLLBACK - Vuelve BOLINF.XX_AR_REC_A_APLIC_V a la version anterior al 15/12/2026
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\SIR COTTON\AR\Error Aplicación Recibos\salidas\rollback_vista.txt"

PROMPT >>> Restauro vista original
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

SELECT object_name, status, last_ddl_time FROM dba_objects WHERE owner = 'BOLINF' AND object_name = 'XX_AR_REC_A_APLIC_V';

PROMPT ===== FIN =====
SPOOL OFF
