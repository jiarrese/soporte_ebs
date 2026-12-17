-- =====================================================================
-- TPR UO (ORG_ID 896) - ROLLBACK del PASO 1
-- Restaura trx_number / batch_source_id de customer_trx_id 10107328 desde BOLINF.
-- Solo usar si todavia NO se cargo la nueva A-0012-00138531 (Calzados Blanco).
-- Salida: D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\paso1_rollback_138531.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 400
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\paso1_rollback_138531.txt"

PROMPT >>> 1. Control: A-0012-00138531 no debe existir en otro comprobante
SELECT customer_trx_id, trx_number, batch_source_id FROM ra_customer_trx_all
 WHERE org_id = 896 AND trx_number = 'A-0012-00138531';

PROMPT >>> 2. Restauracion desde backup
UPDATE ra_customer_trx_all t
   SET (trx_number, batch_source_id, last_update_date) =
       (SELECT b.trx_number, b.batch_source_id, b.last_update_date
          FROM bolinf.bkp_rct_138531_20261111 b WHERE b.customer_trx_id = t.customer_trx_id)
 WHERE t.customer_trx_id = 10107328;
UPDATE ar_payment_schedules_all p
   SET (trx_number, last_update_date) =
       (SELECT b.trx_number, b.last_update_date
          FROM bolinf.bkp_aps_138531_20261111 b WHERE b.payment_schedule_id = p.payment_schedule_id)
 WHERE p.customer_trx_id = 10107328;

PROMPT >>> 3. Verificacion
SELECT customer_trx_id, trx_number, batch_source_id FROM ra_customer_trx_all WHERE customer_trx_id = 10107328;
SELECT payment_schedule_id, trx_number FROM ar_payment_schedules_all WHERE customer_trx_id = 10107328;

PROMPT *** Revisar. Si esta OK ejecutar COMMIT a mano ***
PROMPT ===== FIN =====
SPOOL OFF
