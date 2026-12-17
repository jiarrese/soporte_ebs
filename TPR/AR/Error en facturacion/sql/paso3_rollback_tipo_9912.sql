-- =====================================================================
-- TPR UO (ORG_ID 896) - ROLLBACK del PASO 3: vuelve el tipo de 10107328 a lo respaldado (3129 FC CNT)
-- Salida: D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\paso3_rollback_tipo.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\paso3_rollback_tipo.txt"

PROMPT >>> 1. Restauracion desde backup
UPDATE ra_customer_trx_all t
   SET (cust_trx_type_id, last_update_date) =
       (SELECT b.cust_trx_type_id, b.last_update_date FROM bolinf.bkp_rct_9912_tipo_20261116 b
         WHERE b.customer_trx_id = t.customer_trx_id)
 WHERE t.customer_trx_id = 10107328;
UPDATE ar_payment_schedules_all p
   SET (cust_trx_type_id, last_update_date) =
       (SELECT b.cust_trx_type_id, b.last_update_date FROM bolinf.bkp_aps_9912_tipo_20261116 b
         WHERE b.payment_schedule_id = p.payment_schedule_id)
 WHERE p.customer_trx_id = 10107328;

PROMPT >>> 2. Verificacion
SELECT t.customer_trx_id, t.trx_number, t.cust_trx_type_id rct_type, ps.cust_trx_type_id aps_type
  FROM ra_customer_trx_all t, ar_payment_schedules_all ps
 WHERE t.customer_trx_id = 10107328 AND ps.customer_trx_id = t.customer_trx_id;

PROMPT *** Revisar. Si esta OK ejecutar COMMIT a mano ***
PROMPT ===== FIN =====
SPOOL OFF
