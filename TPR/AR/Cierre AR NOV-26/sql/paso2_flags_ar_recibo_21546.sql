-- =====================================================================
-- TPR (org 896) - Cierre AR NOV-26
-- PASO 2 de 2: flags AR recibo 21546 (cash_receipt_id 18401097)
--   Correr DESPUES del paso 1 y de "Transferir Asientos Diarios a GL" (AR).
--   Solo actualiza si los dos headers del evento 133660402 estan F / Y.
--   posting_control_id = 2098843 (misma corrida del cierre NOV-26), gl_posted_date = hoy.
-- Ejecutar con F5 en TOAD (PAAA1I).
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
SET SERVEROUTPUT ON SIZE 1000000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\AR\Cierre AR NOV-26\salidas\paso2_flags_ar_recibo_21546.txt"

PROMPT >>> 0. Pre-chequeo headers (deben estar F / Y)
SELECT ae_header_id, ledger_id, accounting_entry_status_code, gl_transfer_status_code
FROM   xla_ae_headers
WHERE  application_id = 222 AND event_id = 133660402
ORDER  BY ledger_id;

PROMPT >>> 1. Backups BOLINF
CREATE TABLE bolinf.bkp_ar_crh_21546_20261201 AS
SELECT * FROM ar_cash_receipt_history_all WHERE cash_receipt_id = 18401097;

CREATE TABLE bolinf.bkp_ar_ra_21546_20261201 AS
SELECT * FROM ar_receivable_applications_all WHERE cash_receipt_id = 18401097;

SELECT 'CRH' tabla, COUNT(*) filas FROM bolinf.bkp_ar_crh_21546_20261201
UNION ALL SELECT 'RA', COUNT(*) FROM bolinf.bkp_ar_ra_21546_20261201;

PROMPT >>> 2. Update flags
DECLARE
  l_ok   NUMBER;
  l_crh  NUMBER;
  l_ra   NUMBER;
BEGIN
  SELECT COUNT(*) INTO l_ok
  FROM   xla_ae_headers
  WHERE  application_id = 222
  AND    event_id = 133660402
  AND    accounting_entry_status_code = 'F'
  AND    gl_transfer_status_code = 'Y';

  IF l_ok <> 2 THEN
    DBMS_OUTPUT.put_line('NO SE APLICA: headers F/Y = '||l_ok||' (esperado 2). Correr antes la transferencia a GL.');
    RETURN;
  END IF;

  UPDATE ar_cash_receipt_history_all
  SET    posting_control_id = 2098843,
         gl_posted_date     = TRUNC(SYSDATE),
         last_update_date   = SYSDATE
  WHERE  cash_receipt_id = 18401097
  AND    cash_receipt_history_id = 20812058
  AND    posting_control_id = -3;
  l_crh := SQL%ROWCOUNT;

  UPDATE ar_receivable_applications_all
  SET    posting_control_id = 2098843,
         gl_posted_date     = TRUNC(SYSDATE),
         last_update_date   = SYSDATE
  WHERE  cash_receipt_id = 18401097
  AND    receivable_application_id IN (18148216, 18148333, 18148334)
  AND    posting_control_id = -3;
  l_ra := SQL%ROWCOUNT;

  DBMS_OUTPUT.put_line('CRH actualizadas: '||l_crh||' (esperado 1) | RA actualizadas: '||l_ra||' (esperado 3)');

  IF l_crh = 1 AND l_ra = 3 THEN
    COMMIT;
    DBMS_OUTPUT.put_line('OK - COMMIT realizado.');
  ELSE
    ROLLBACK;
    DBMS_OUTPUT.put_line('Cantidades distintas a las esperadas - ROLLBACK.');
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.put_line('ERROR - ROLLBACK: '||SQLERRM);
END;
/

PROMPT >>> 3. Post: flags
SELECT 'CRH' origen, cash_receipt_history_id id, status, posting_control_id, gl_posted_date
FROM   ar_cash_receipt_history_all WHERE cash_receipt_id = 18401097
UNION ALL
SELECT 'RA', receivable_application_id, status, posting_control_id, gl_posted_date
FROM   ar_receivable_applications_all WHERE cash_receipt_id = 18401097
ORDER  BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
