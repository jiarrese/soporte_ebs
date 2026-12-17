-- =====================================================================
-- ROLLBACK / restauracion: vuelve ATTRIBUTE3 de los lotes 862818/862819
-- a su valor original desde bolinf.bkp_ar_batches_20261110.
-- Correr DESPUES de aplicar en XXARAPLIC (opcional, deja el lote como estaba)
-- Org: 824 BUYANOR UO
-- Salida: D:\soporte_ebs\BUYANOR\AR\Aplicar Recibo a Factura\salidas\fix_zarza_paso2_rollback.txt
-- =====================================================================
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
SPOOL "D:\soporte_ebs\BUYANOR\AR\Aplicar Recibo a Factura\salidas\fix_zarza_paso2_rollback.txt"

PROMPT >>> 1. PRE
SELECT batch_id, name, attribute3 FROM ar_batches_all
 WHERE org_id = 824 AND batch_id IN (7657402, 7657403);

PROMPT >>> 2. Restaurar desde backup
UPDATE ar_batches_all b
   SET b.attribute3 = (SELECT k.attribute3 FROM bolinf.bkp_ar_batches_20261110 k WHERE k.batch_id = b.batch_id)
 WHERE b.org_id = 824 AND b.batch_id IN (7657402, 7657403);

PROMPT >>> 3. POST (esperado 862818=345372, 862819=333195)
SELECT batch_id, name, attribute3 FROM ar_batches_all
 WHERE org_id = 824 AND batch_id IN (7657402, 7657403);

PROMPT >>> 4. Aplicaciones generadas sobre la factura
SELECT cr.receipt_number, ra.status, ra.amount_applied, ra.apply_date, ra.creation_date
  FROM ar_receivable_applications_all ra
  JOIN ar_cash_receipts_all cr ON cr.cash_receipt_id = ra.cash_receipt_id
 WHERE ra.applied_customer_trx_id = 10096073
   AND ra.display = 'Y';

COMMIT;

PROMPT ===== FIN =====
SPOOL OFF
