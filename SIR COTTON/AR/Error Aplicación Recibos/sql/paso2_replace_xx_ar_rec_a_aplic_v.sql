-- PASO 2 de 2 - Recrea BOLINF.XX_AR_REC_A_APLIC_V (LOV XX_AR_BATCHES2 del form XXARAPLIC)
-- Cambios: lote de origen del recibo (first_posted, igual que el bloque de busqueda) + solo recibos con saldo (ps.status = 'OP')
-- Correr despues de paso1 (backup en BOLINF.BKP_XX_REC_A_APLIC_V_20261215). Rollback: rollback_xx_ar_rec_a_aplic_v.sql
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
SPOOL "D:\soporte_ebs\SIR COTTON\AR\Error Aplicación Recibos\salidas\paso2_replace_vista.txt"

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
          ar_cash_receipt_history crh_fp, -- 15/12/2026: lote de origen del recibo (igual que XX_AR_BATCHES_TO_APPLY_V)
          ar_payment_schedules ps,
           hz_parties  hp , -- ra_customers rc
           hz_cust_accounts hca -- ra_customers rc
    WHERE     rbv.batch_id = crh_fp.batch_id -- 15/12/2026: antes rbv.batch_id = crh.batch_id (traia lotes de remesa)
          AND crh_fp.cash_receipt_id = cr.cash_receipt_id
          AND crh_fp.first_posted_record_flag = 'Y'
          AND cr.cash_receipt_id = crh.cash_receipt_id
          AND hca.cust_account_id = cr.pay_from_customer
          AND ps.cash_receipt_id(+) = cr.cash_receipt_id
          AND NVL (crh.current_record_flag, 'Y') = 'Y'
          AND crh.status <> 'REVERSED'
          AND ps.status = 'OP' -- 15/12/2026: solo recibos con saldo pendiente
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

PROMPT >>> 2. Estado de la vista y dependientes
COLUMN owner FORMAT A15
COLUMN object_name FORMAT A40
SELECT owner, object_name, object_type, status, last_ddl_time
  FROM dba_objects
 WHERE (owner, object_name) IN (SELECT 'BOLINF','XX_AR_REC_A_APLIC_V' FROM dual
                                UNION SELECT owner, name FROM dba_dependencies
                                       WHERE referenced_owner = 'BOLINF' AND referenced_name = 'XX_AR_REC_A_APLIC_V')
 ORDER BY owner, object_name;

PROMPT >>> 3. Errores de compilacion (si hay)
SELECT line, position, text FROM dba_errors WHERE owner = 'BOLINF' AND name = 'XX_AR_REC_A_APLIC_V';

PROMPT >>> 4. Validacion: lote 1515 en SIR COTTON (deberia quedar solo NEOCYAVO del lote 7677799)
BEGIN mo_global.set_policy_context('S', 995); END;
/
COLUMN customer_name FORMAT A40
COLUMN batch_name FORMAT A12
SELECT batch_name, customer_name, customer_number, batch_id
  FROM bolinf.xx_ar_rec_a_aplic_v
 WHERE batch_name = '1515'
 ORDER BY batch_id, customer_name;

PROMPT ===== FIN =====
SPOOL OFF
