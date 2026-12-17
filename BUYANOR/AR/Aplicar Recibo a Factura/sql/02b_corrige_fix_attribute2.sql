-- =====================================================================
-- 02b - CORRECCION del 02_fix_lote_direccion.sql
--   El 02 actualizo ATTRIBUTE3 (Nro de cliente del lote, valor 111986)
--   en lugar de ATTRIBUTE2 (Direccion del lote = XX_AR_DIRECCION).
--   Este script:
--     1) vuelve ATTRIBUTE3 a 111986 en los lotes 862818 / 862819
--     2) pone ATTRIBUTE2 = 274446 (BILL_TO de la factura A-0013-00003871)
--     3) registra el ATTRIBUTE2 original en BOLINF.BKP_AR_BATCHES_DIRECCION
--   Org 824 BUYANOR UO. Ejecutar con F5 en TOAD, sin ingresar valores.
-- Salida: D:\soporte_ebs\BUYANOR\AR\Aplicar Recibo a Factura\salidas\02b_corrige_fix_attribute2.txt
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
SPOOL "D:\soporte_ebs\BUYANOR\AR\Aplicar Recibo a Factura\salidas\02b_corrige_fix_attribute2.txt"

PROMPT >>> 1. PRE (esperado: ATTRIBUTE2 = 345372/333195, ATTRIBUTE3 = 274446)
SELECT batch_id, name lote, attribute1, attribute2 direccion, attribute3 nro_cliente
  FROM ar_batches_all
 WHERE org_id = 824 AND batch_id IN (7657402, 7657403);

PROMPT >>> 2. Backup: columnas para ATTRIBUTE2
ALTER TABLE bolinf.bkp_ar_batches_direccion ADD (attribute2_old VARCHAR2(150), attribute2_new VARCHAR2(150));

UPDATE bolinf.bkp_ar_batches_direccion k
   SET k.attribute2_old = (SELECT b.attribute2 FROM ar_batches_all b WHERE b.batch_id = k.batch_id),
       k.attribute2_new = '274446'
 WHERE k.batch_id IN (7657402, 7657403)
   AND k.restaurado = 'N';

PROMPT >>> 3. Restaurar ATTRIBUTE3 (nro cliente) y setear ATTRIBUTE2 (direccion)
UPDATE ar_batches_all
   SET attribute3 = '111986',
       attribute2 = '274446'
 WHERE org_id = 824
   AND batch_id IN (7657402, 7657403)
   AND attribute1 = '3827463'
   AND attribute3 = '274446';

COMMIT;

PROMPT >>> 4. POST (esperado: ATTRIBUTE2 = 274446, ATTRIBUTE3 = 111986)
SELECT batch_id, name lote, attribute1, attribute2 direccion, attribute3 nro_cliente
  FROM ar_batches_all
 WHERE org_id = 824 AND batch_id IN (7657402, 7657403);

PROMPT >>> 5. POST - lo que trae el LOV de transacciones de XXARAPLIC
SELECT b.name lote, t.trx_number, t.bill_to_site_use_id, ps.amount_due_remaining
  FROM ar_batches_all b
  JOIN ra_customer_trx_all t ON t.bill_to_site_use_id = TO_NUMBER(b.attribute2)
                            AND t.bill_to_customer_id = TO_NUMBER(b.attribute1)
                            AND t.org_id = b.org_id
  JOIN ar_payment_schedules_all ps ON ps.customer_trx_id = t.customer_trx_id
 WHERE b.org_id = 824 AND b.batch_id IN (7657402, 7657403)
   AND NVL(ps.amount_due_remaining,0) <> 0;

PROMPT >>> 6. Backup registrado
SELECT name lote, attribute2_old, attribute2_new, attribute3_old, restaurado
  FROM bolinf.bkp_ar_batches_direccion
 WHERE batch_id IN (7657402, 7657403);

PROMPT ===== FIN =====
SPOOL OFF
