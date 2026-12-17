-- PASO 1 de 2 - LOV de lotes (Aplicacion de Recibos / Recuperado) trae lotes sin recibos pendientes
-- Prechequeo + backup del DDL de BOLINF.XX_AR_REC_A_APLIC_V
-- Orden: paso1 -> revisar salida -> paso2. Probar primero en TAAA1I.
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
SET LONG 200000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\SIR COTTON\AR\Error Aplicación Recibos\salidas\paso1_prechequeo_backup.txt"

COLUMN owner FORMAT A15
COLUMN name FORMAT A40
COLUMN type FORMAT A15
COLUMN party_name FORMAT A40
COLUMN batch_name FORMAT A12

PROMPT >>> 1. Objetos que dependen de la vista (para medir impacto)
SELECT owner, name, type
  FROM dba_dependencies
 WHERE referenced_owner = 'BOLINF'
   AND referenced_name = 'XX_AR_REC_A_APLIC_V'
 ORDER BY owner, name;

PROMPT >>> 2. Backup del DDL actual en BOLINF.BKP_XX_REC_A_APLIC_V_20261215
CREATE TABLE bolinf.bkp_xx_rec_a_aplic_v_20261215 AS
SELECT 'XX_AR_REC_A_APLIC_V' objeto, SYSDATE fecha_bkp,
       DBMS_METADATA.GET_DDL('VIEW','XX_AR_REC_A_APLIC_V','BOLINF') ddl
  FROM dual;

SELECT objeto, fecha_bkp, DBMS_LOB.GETLENGTH(ddl) largo_ddl
  FROM bolinf.bkp_xx_rec_a_aplic_v_20261215;

PROMPT >>> 3. LOV actual para lote 1515 en SIR COTTON (org 995)
SELECT DISTINCT rbv.name batch_name, hp.party_name, hca.account_number, rbv.batch_id, rbv.batch_date
  FROM ar_batches_all rbv, ar_cash_receipts_all cr, ar_cash_receipt_history_all crh,
       ar_payment_schedules_all ps, hz_parties hp, hz_cust_accounts hca
 WHERE rbv.batch_id = crh.batch_id
   AND cr.cash_receipt_id = crh.cash_receipt_id
   AND hca.cust_account_id = cr.pay_from_customer
   AND ps.cash_receipt_id(+) = cr.cash_receipt_id
   AND NVL(crh.current_record_flag,'Y') = 'Y'
   AND crh.status <> 'REVERSED'
   AND hca.party_id = hp.party_id
   AND cr.org_id = 995
   AND rbv.name = '1515'
 ORDER BY rbv.batch_id, hp.party_name;

PROMPT >>> 4. LOV con el cambio (lote de origen first_posted + ps.status = OP)
SELECT DISTINCT rbv.name batch_name, hp.party_name, hca.account_number, rbv.batch_id, rbv.batch_date
  FROM ar_batches_all rbv, ar_cash_receipts_all cr, ar_cash_receipt_history_all crh,
       ar_cash_receipt_history_all crh_fp, ar_payment_schedules_all ps, hz_parties hp, hz_cust_accounts hca
 WHERE rbv.batch_id = crh_fp.batch_id
   AND crh_fp.cash_receipt_id = cr.cash_receipt_id
   AND crh_fp.first_posted_record_flag = 'Y'
   AND cr.cash_receipt_id = crh.cash_receipt_id
   AND hca.cust_account_id = cr.pay_from_customer
   AND ps.cash_receipt_id(+) = cr.cash_receipt_id
   AND NVL(crh.current_record_flag,'Y') = 'Y'
   AND crh.status <> 'REVERSED'
   AND ps.status = 'OP'
   AND hca.party_id = hp.party_id
   AND cr.org_id = 995
   AND rbv.name = '1515'
 ORDER BY rbv.batch_id, hp.party_name;

PROMPT >>> 5. Recibos de lotes 1515 org 995: lote actual del historial vs lote de origen
SELECT cr.receipt_number, crh.status hist_status, crh.batch_id batch_actual, crh_fp.batch_id batch_origen, ps.status ps_status
  FROM ar_cash_receipts_all cr, ar_cash_receipt_history_all crh, ar_cash_receipt_history_all crh_fp,
       ar_payment_schedules_all ps, ar_batches_all rbv
 WHERE crh.cash_receipt_id = cr.cash_receipt_id AND NVL(crh.current_record_flag,'Y') = 'Y'
   AND crh_fp.cash_receipt_id = cr.cash_receipt_id AND crh_fp.first_posted_record_flag = 'Y'
   AND ps.cash_receipt_id(+) = cr.cash_receipt_id
   AND rbv.batch_id IN (crh.batch_id, crh_fp.batch_id)
   AND rbv.name = '1515' AND cr.org_id = 995
 ORDER BY crh_fp.batch_id, cr.receipt_number;

PROMPT ===== FIN =====
SPOOL OFF
