-- =====================================================================
-- TPR UO (ORG_ID 896) - PASO 1 de 2 (backend)
-- Pasa la FC de CARLOS BOERO (customer_trx_id 10107328, hoy A-0012-00138531,
-- origen 4766 FC A-0012 MAN) al origen no fiscal 172238 MI A-9912 MIGRA MAN
-- y la renumera a A-9912-00138531. Libera el numero A-0012-00138531 para
-- cargar la factura correcta a CALZADOS BLANCO.
-- NO toca distribuciones ni SLA (la contabilizacion de octubre queda igual).
-- Orden: correr primero en TAAA1I. Revisar salida. COMMIT manual al final.
-- Rollback: paso1_rollback_138531.sql
-- Salida: D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\paso1_mover_138531.txt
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
SPOOL "D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\paso1_mover_138531.txt"

PROMPT >>> 1. Estado de periodos OCT-26 / NOV-26 (AR 222 y GL 101) - ledgers 7001 y 8001
SELECT DECODE(ps.application_id,222,'AR',101,'GL') modulo, ps.ledger_id, l.name ledger,
       ps.period_name, ps.closing_status
  FROM gl_period_statuses ps, gl_ledgers l
 WHERE ps.ledger_id IN (7001,8001)
   AND l.ledger_id = ps.ledger_id
   AND ps.application_id IN (222,101)
   AND ps.period_name IN ('OCT-26','NOV-26')
 ORDER BY ps.application_id, ps.ledger_id, ps.period_name;

PROMPT >>> 2. Numeros ya usados en los origenes 9912 (A) - el nuevo numero no debe existir
SELECT bs.name origen, COUNT(*) cant, MIN(t.trx_number) min_nro, MAX(t.trx_number) max_nro,
       MAX(t.trx_date) ult_fecha
  FROM ra_customer_trx_all t, ra_batch_sources_all bs
 WHERE t.org_id = 896 AND t.batch_source_id IN (172237,172238)
   AND bs.batch_source_id = t.batch_source_id AND bs.org_id = t.org_id
 GROUP BY bs.name;

SELECT 'A-9912-00138531 existe en org 896: '||COUNT(*) chk
  FROM ra_customer_trx_all WHERE org_id = 896 AND trx_number = 'A-9912-00138531';

PROMPT >>> 3. Tipos de NC disponibles en TPR (para la NC no fiscal de octubre)
SELECT tt.cust_trx_type_id, tt.name, tt.description, tt.type, tt.status, tt.post_to_gl, tt.accounting_affect_flag
  FROM ra_cust_trx_types_all tt
 WHERE tt.org_id = 896 AND tt.type = 'CM'
   AND NVL(tt.end_date, SYSDATE+1) > SYSDATE
 ORDER BY tt.name;

PROMPT >>> 4. ANTES - cabecera y payment schedule
SELECT t.customer_trx_id, t.trx_number, t.batch_source_id, t.bill_to_customer_id, t.complete_flag,
       TO_CHAR(t.last_update_date,'DD/MM/YYYY HH24:MI') last_upd
  FROM ra_customer_trx_all t WHERE t.customer_trx_id = 10107328;
SELECT ps.payment_schedule_id, ps.trx_number, ps.status, ps.amount_due_original, ps.amount_due_remaining
  FROM ar_payment_schedules_all ps WHERE ps.customer_trx_id = 10107328;

PROMPT >>> 5. Backup en BOLINF
CREATE TABLE bolinf.bkp_rct_138531_20261111 AS
  SELECT * FROM ra_customer_trx_all WHERE customer_trx_id = 10107328;
CREATE TABLE bolinf.bkp_aps_138531_20261111 AS
  SELECT * FROM ar_payment_schedules_all WHERE customer_trx_id = 10107328;
SELECT 'bkp_rct: '||COUNT(*) FROM bolinf.bkp_rct_138531_20261111;
SELECT 'bkp_aps: '||COUNT(*) FROM bolinf.bkp_aps_138531_20261111;

PROMPT >>> 6. UPDATE (con controles: backup ok, numero libre, sin aplicaciones)
DECLARE
  l_bkp1  NUMBER; l_bkp2 NUMBER; l_dup NUMBER; l_app NUMBER; l_n1 NUMBER; l_n2 NUMBER;
BEGIN
  SELECT COUNT(*) INTO l_bkp1 FROM bolinf.bkp_rct_138531_20261111;
  SELECT COUNT(*) INTO l_bkp2 FROM bolinf.bkp_aps_138531_20261111;
  SELECT COUNT(*) INTO l_dup  FROM ra_customer_trx_all WHERE org_id = 896 AND trx_number = 'A-9912-00138531';
  SELECT COUNT(*) INTO l_app  FROM ar_receivable_applications_all WHERE applied_customer_trx_id = 10107328;
  IF l_bkp1 <> 1 OR l_bkp2 <> 1 THEN RAISE_APPLICATION_ERROR(-20001,'Backup incompleto - no se actualiza'); END IF;
  IF l_dup  <> 0 THEN RAISE_APPLICATION_ERROR(-20002,'A-9912-00138531 ya existe - no se actualiza'); END IF;
  IF l_app  <> 0 THEN RAISE_APPLICATION_ERROR(-20003,'La FC tiene aplicaciones - no se actualiza'); END IF;

  UPDATE ra_customer_trx_all
     SET trx_number       = 'A-9912-00138531',
         batch_source_id  = 172238,
         last_update_date = SYSDATE
   WHERE customer_trx_id  = 10107328
     AND org_id           = 896
     AND trx_number       = 'A-0012-00138531'
     AND batch_source_id  = 4766;
  l_n1 := SQL%ROWCOUNT;

  UPDATE ar_payment_schedules_all
     SET trx_number       = 'A-9912-00138531',
         last_update_date = SYSDATE
   WHERE customer_trx_id  = 10107328
     AND trx_number       = 'A-0012-00138531';
  l_n2 := SQL%ROWCOUNT;

  DBMS_OUTPUT.PUT_LINE('ra_customer_trx_all actualizadas: '||l_n1||' (esperado 1)');
  DBMS_OUTPUT.PUT_LINE('ar_payment_schedules_all actualizadas: '||l_n2||' (esperado 1)');
  IF l_n1 <> 1 OR l_n2 <> 1 THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('*** Cantidad distinta a la esperada: ROLLBACK aplicado ***');
  END IF;
END;
/

PROMPT >>> 7. DESPUES - cabecera, payment schedule y distribuciones (deben seguir igual)
SELECT t.customer_trx_id, t.trx_number, t.batch_source_id, bs.name origen, t.bill_to_customer_id, t.complete_flag
  FROM ra_customer_trx_all t, ra_batch_sources_all bs
 WHERE t.customer_trx_id = 10107328 AND bs.batch_source_id = t.batch_source_id AND bs.org_id = t.org_id;
SELECT ps.payment_schedule_id, ps.trx_number, ps.status, ps.amount_due_original, ps.amount_due_remaining
  FROM ar_payment_schedules_all ps WHERE ps.customer_trx_id = 10107328;
SELECT d.account_class, SUM(d.amount) amount, SUM(d.acctd_amount) acctd, MAX(d.posting_control_id) pci
  FROM ra_cust_trx_line_gl_dist_all d
 WHERE d.customer_trx_id = 10107328 AND d.account_set_flag = 'N'
 GROUP BY d.account_class ORDER BY d.account_class;
SELECT 'A-0012-00138531 libre en origen 4766: '||DECODE(COUNT(*),0,'SI','NO') chk
  FROM ra_customer_trx_all WHERE org_id = 896 AND batch_source_id = 4766 AND trx_number = 'A-0012-00138531';

PROMPT
PROMPT *** Revisar la salida. Si esta OK ejecutar COMMIT o ROLLBACK a mano ***
PROMPT ===== FIN =====
SPOOL OFF
