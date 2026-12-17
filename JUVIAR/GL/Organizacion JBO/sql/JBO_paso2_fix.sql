-- =====================================================================
-- JUVIAR - Org JBO (1804) - Fix cuenta Inspeccion de Recepcion 09 -> 05
-- PASO 2: BACKUP + UPDATE + VERIFICACION.  (Paso 1 = diagnostico ya corrido)
-- CCID origen 1790197 = 09.10501002.38.00000.0000.00
-- CCID destino 1784574 = 05.10501002.38.00000.0000.00
-- Alcance: recepciones 286-289 (8 rcv_transactions / 8 accounting events)
-- NO HACE COMMIT. Revisar la salida y luego ejecutar COMMIT (o ROLLBACK).
-- Despues del COMMIT: Crear Contabilidad - Administracion de Costos (Final).
-- Rollback posterior al commit: JBO_paso3_rollback.sql
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 500
SET SERVEROUTPUT ON
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\JUVIAR\GL\Organizacion JBO\salidas\JBO_paso2_fix.txt"

PROMPT >>> 1. Backup RCV_RECEIVING_SUB_LEDGER
CREATE TABLE bolinf.bkp_rrsl_jbo_20261105 AS
SELECT * FROM rcv_receiving_sub_ledger
WHERE  rcv_transaction_id IN (13442265,13442266,13442269,13442270,13442279,13442284,13442295,13442296);

PROMPT >>> 2. Backup RCV_ACCOUNTING_EVENTS
CREATE TABLE bolinf.bkp_rae_jbo_20261105 AS
SELECT * FROM rcv_accounting_events
WHERE  accounting_event_id IN (10884918,10884919,10884922,10884923,10884931,10884934,10884940,10884941);

PROMPT >>> 3. Conteo de backups (esperado: RRSL 16 / RAE 8)
SELECT 'RRSL' tabla, COUNT(*) filas FROM bolinf.bkp_rrsl_jbo_20261105
UNION ALL
SELECT 'RAE', COUNT(*) FROM bolinf.bkp_rae_jbo_20261105;

PROMPT >>> 4. UPDATE (valida backups y cantidades; si algo no da, hace ROLLBACK)
DECLARE
  v_bk_rrsl NUMBER; v_bk_rae NUMBER;
  v_rrsl NUMBER; v_rae_dr NUMBER; v_rae_cr NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_bk_rrsl FROM bolinf.bkp_rrsl_jbo_20261105;
  SELECT COUNT(*) INTO v_bk_rae  FROM bolinf.bkp_rae_jbo_20261105;
  IF v_bk_rrsl <> 16 OR v_bk_rae <> 8 THEN
    RAISE_APPLICATION_ERROR(-20001,'Backups incompletos: RRSL='||v_bk_rrsl||' RAE='||v_bk_rae);
  END IF;

  UPDATE rcv_receiving_sub_ledger
  SET    code_combination_id = 1784574,
         last_update_date    = SYSDATE
  WHERE  rcv_transaction_id IN (13442265,13442266,13442269,13442270,13442279,13442284,13442295,13442296)
  AND    accounting_line_type = 'Receiving Inspection'
  AND    code_combination_id  = 1790197;
  v_rrsl := SQL%ROWCOUNT;

  UPDATE rcv_accounting_events
  SET    debit_account_id = 1784574,
         last_update_date = SYSDATE
  WHERE  accounting_event_id IN (10884918,10884919,10884922,10884923,10884931,10884934,10884940,10884941)
  AND    debit_account_id = 1790197;
  v_rae_dr := SQL%ROWCOUNT;

  UPDATE rcv_accounting_events
  SET    credit_account_id = 1784574,
         last_update_date  = SYSDATE
  WHERE  accounting_event_id IN (10884918,10884919,10884922,10884923,10884931,10884934,10884940,10884941)
  AND    credit_account_id = 1790197;
  v_rae_cr := SQL%ROWCOUNT;

  DBMS_OUTPUT.PUT_LINE('RRSL actualizadas : '||v_rrsl  ||' (esperado 8)');
  DBMS_OUTPUT.PUT_LINE('RAE debit         : '||v_rae_dr||' (esperado 4)');
  DBMS_OUTPUT.PUT_LINE('RAE credit        : '||v_rae_cr||' (esperado 4)');

  IF v_rrsl <> 8 OR v_rae_dr <> 4 OR v_rae_cr <> 4 THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('*** CANTIDADES NO COINCIDEN - SE HIZO ROLLBACK ***');
  ELSE
    DBMS_OUTPUT.PUT_LINE('OK - pendiente de COMMIT');
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('*** ERROR: '||SQLERRM||' - SE HIZO ROLLBACK ***');
END;
/

PROMPT >>> 5. Verificacion RRSL (no debe quedar ninguna 09)
SELECT rrsl.rcv_transaction_id, rrsl.accounting_event_id, rrsl.accounting_line_type,
       rrsl.code_combination_id, g.concatenated_segments cuenta,
       rrsl.entered_dr, rrsl.entered_cr
FROM   rcv_receiving_sub_ledger rrsl, gl_code_combinations_kfv g
WHERE  rrsl.rcv_transaction_id IN (13442265,13442266,13442269,13442270,13442279,13442284,13442295,13442296)
AND    g.code_combination_id = rrsl.code_combination_id
ORDER  BY rrsl.rcv_transaction_id, rrsl.rcv_sub_ledger_id;

PROMPT >>> 6. Verificacion RAE
SELECT rae.accounting_event_id, rae.rcv_transaction_id, rae.event_type_id,
       gd.concatenated_segments debit_account, gc.concatenated_segments credit_account
FROM   rcv_accounting_events rae, gl_code_combinations_kfv gd, gl_code_combinations_kfv gc
WHERE  rae.accounting_event_id IN (10884918,10884919,10884922,10884923,10884931,10884934,10884940,10884941)
AND    gd.code_combination_id = rae.debit_account_id
AND    gc.code_combination_id = rae.credit_account_id
ORDER  BY rae.accounting_event_id;

PROMPT >>> 7. Control: lineas con compania 09 restantes en JBO (esperado 0)
SELECT COUNT(*) lineas_09
FROM   rcv_receiving_sub_ledger rrsl, rcv_transactions rt, gl_code_combinations_kfv g
WHERE  rt.organization_id = 1804
AND    rrsl.rcv_transaction_id = rt.transaction_id
AND    g.code_combination_id = rrsl.code_combination_id
AND    g.segment1 = '09';

PROMPT
PROMPT *** SI TODO OK: ejecutar COMMIT;   SI NO: ejecutar ROLLBACK; ***
PROMPT ===== FIN =====
SPOOL OFF
