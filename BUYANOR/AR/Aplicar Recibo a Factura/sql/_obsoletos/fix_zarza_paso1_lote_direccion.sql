-- =====================================================================
-- FIX: lotes 862818 / 862819 (ZARZA RODOLFO JULIAN, cta 111986) -> direccion
--      del lote (ATTRIBUTE3 = XX_AR_DIRECCION) al BILL_TO de la factura
--      A-0013-00003871 (site_use_id 274446), para que el LOV de XXARAPLIC
--      la muestre.
-- Org: 824 BUYANOR UO
-- Orden: paso1 (este) -> aplicar en XXARAPLIC -> paso2 (rollback, opcional)
-- Valores originales: 862818 = 345372 | 862819 = 333195
-- Salida: D:\soporte_ebs\BUYANOR\AR\Aplicar Recibo a Factura\salidas\fix_zarza_paso1_lote_direccion.txt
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
SPOOL "D:\soporte_ebs\BUYANOR\AR\Aplicar Recibo a Factura\salidas\fix_zarza_paso1_lote_direccion.txt"

PROMPT >>> 1. Backup lotes en BOLINF
CREATE TABLE bolinf.bkp_ar_batches_20261110 AS
SELECT * FROM ar_batches_all
 WHERE org_id = 824 AND batch_id IN (7657402, 7657403);

SELECT batch_id, name, attribute3 FROM bolinf.bkp_ar_batches_20261110;

PROMPT >>> 2. PRE - estado actual
SELECT batch_id, name, attribute_category, attribute1 cliente, attribute3 direccion, last_update_date
  FROM ar_batches_all
 WHERE org_id = 824 AND batch_id IN (7657402, 7657403);

PROMPT >>> 3. UPDATE (solo si conserva el valor original esperado)
UPDATE ar_batches_all
   SET attribute3 = '274446'
 WHERE org_id = 824
   AND ( (batch_id = 7657402 AND attribute3 = '345372')
      OR (batch_id = 7657403 AND attribute3 = '333195') )
   AND attribute1 = '3827463';

SELECT 'Filas actualizadas (esperado 2): ' || COUNT(*) chk
  FROM ar_batches_all
 WHERE org_id = 824 AND batch_id IN (7657402, 7657403) AND attribute3 = '274446';

PROMPT >>> 4. POST - lo que ahora deberia traer el LOV de transacciones
SELECT b.name lote, t.trx_number, t.bill_to_site_use_id, ps.amount_due_remaining
  FROM ar_batches_all b
  JOIN ra_customer_trx_all t ON t.bill_to_site_use_id = TO_NUMBER(b.attribute3)
                            AND t.bill_to_customer_id = TO_NUMBER(b.attribute1)
                            AND t.org_id = b.org_id
  JOIN ar_payment_schedules_all ps ON ps.customer_trx_id = t.customer_trx_id
 WHERE b.org_id = 824 AND b.batch_id IN (7657402, 7657403)
   AND NVL(ps.amount_due_remaining,0) <> 0;

COMMIT;

PROMPT ===== FIN =====
SPOOL OFF
