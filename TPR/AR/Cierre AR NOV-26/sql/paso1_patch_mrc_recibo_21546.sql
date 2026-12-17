-- =====================================================================
-- TPR (org 896) - Cierre AR NOV-26
-- PASO 1 de 2: patch MRC recibo 21546 (cash_receipt_id 18401097)
--   event_id 133660402 | header primario 206075358 (7001) | header MRC 206076681 (8001)
--   Error 95277: faltan lineas BALANCE en MRC (BIBLIA MRC).
--   1) Backups en BOLINF  2) INSERT 3 lineas BALANCE en MRC (copiadas del primario)
--   3) Valida cuadre por moneda: si da 0 -> header F / evento P / borra error / COMMIT
--      si no da 0 -> ROLLBACK (no queda nada aplicado)
-- Despues: correr "Transferir Asientos Diarios a GL" (AR) y luego PASO 2.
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
SPOOL "D:\soporte_ebs\TPR\AR\Cierre AR NOV-26\salidas\paso1_patch_mrc_recibo_21546.txt"

PROMPT >>> 0. Pre-chequeo: secuencia gl_sl_link_id y estado actual
SELECT sequence_owner, sequence_name, last_number
FROM   all_sequences
WHERE  sequence_name = 'XLA_GL_SL_LINK_ID_S';

SELECT ae_header_id, ledger_id, accounting_entry_status_code, gl_transfer_status_code,
       (SELECT COUNT(*) FROM xla_ae_lines l WHERE l.application_id = 222 AND l.ae_header_id = h.ae_header_id) lineas
FROM   xla_ae_headers h
WHERE  application_id = 222
AND    event_id = 133660402
ORDER  BY ledger_id;

PROMPT >>> 1. Backups BOLINF
CREATE TABLE bolinf.bkp_xla_ael_21546_20261201 AS
SELECT * FROM xla_ae_lines
WHERE  application_id = 222 AND ae_header_id IN (206075358, 206076681);

CREATE TABLE bolinf.bkp_xla_aeh_21546_20261201 AS
SELECT * FROM xla_ae_headers
WHERE  application_id = 222 AND event_id = 133660402;

CREATE TABLE bolinf.bkp_xla_evt_21546_20261201 AS
SELECT * FROM xla_events
WHERE  application_id = 222 AND event_id = 133660402;

CREATE TABLE bolinf.bkp_xla_err_21546_20261201 AS
SELECT * FROM xla_accounting_errors
WHERE  application_id = 222 AND event_id = 133660402;

SELECT 'AEL' tabla, COUNT(*) filas FROM bolinf.bkp_xla_ael_21546_20261201
UNION ALL SELECT 'AEH', COUNT(*) FROM bolinf.bkp_xla_aeh_21546_20261201
UNION ALL SELECT 'EVT', COUNT(*) FROM bolinf.bkp_xla_evt_21546_20261201
UNION ALL SELECT 'ERR', COUNT(*) FROM bolinf.bkp_xla_err_21546_20261201;

PROMPT >>> 2. Patch (INSERT BALANCE + validacion + COMMIT/ROLLBACK)
DECLARE
  l_lineas   NUMBER;
  l_estado   VARCHAR2(30);
  l_ins      NUMBER;
  l_dif_max  NUMBER;
  l_tot_dr   NUMBER;
  l_tot_cr   NUMBER;
BEGIN
  SELECT accounting_entry_status_code INTO l_estado
  FROM   xla_ae_headers
  WHERE  application_id = 222 AND ae_header_id = 206076681;

  SELECT COUNT(*) INTO l_lineas
  FROM   xla_ae_lines
  WHERE  application_id = 222 AND ae_header_id = 206076681;

  IF l_estado <> 'I' OR l_lineas <> 4 THEN
    DBMS_OUTPUT.put_line('NO SE APLICA: header MRC en estado '||l_estado||' con '||l_lineas||' lineas (esperado I / 4).');
    RETURN;
  END IF;

  INSERT INTO xla_ae_lines
          ( ae_header_id,
           ae_line_num,
           application_id,
           code_combination_id,
           gl_transfer_mode_code,
           gl_sl_link_id,
           accounting_class_code,
           party_id,
           party_site_id,
           party_type_code,
           entered_dr,
           entered_cr,
           accounted_dr,
           accounted_cr,
           description,
           statistical_amount,
           currency_code,
           currency_conversion_date,
           currency_conversion_rate,
           currency_conversion_type,
           ussgl_transaction_code,
           jgzz_recon_ref,
           control_balance_flag,
           analytical_balance_flag,
           attribute_category,
           attribute1,
           attribute2,
           attribute3,
           attribute4,
           attribute5,
           attribute6,
           attribute7,
           attribute8,
           attribute9,
           attribute10,
           attribute11,
           attribute12,
           attribute13,
           attribute14,
           attribute15,
           gl_sl_link_table,
           displayed_line_number,
           creation_date,
           created_by,
           last_update_date,
           last_updated_by,
           last_update_login,
           program_update_date,
           program_application_id,
           program_id,
           request_id,
           upg_batch_id,
           upg_tax_reference_id1,
           upg_tax_reference_id2,
           upg_tax_reference_id3,
           unrounded_accounted_dr,
           unrounded_accounted_cr,
           gain_or_loss_flag,
           unrounded_entered_dr,
           unrounded_entered_cr,
           substituted_ccid,
           business_class_code,
           mpa_accrual_entry_flag,
           encumbrance_type_id,
           funds_status_code,
           merge_code_combination_id,
           merge_party_id,
           merge_party_site_id,
           accounting_date,
           ledger_id,
           source_table,
           source_id,
           account_overlay_source_id
          )
    SELECT 206076681,
           p.ae_line_num,
           p.application_id,
           p.code_combination_id,
           p.gl_transfer_mode_code,
           xla_gl_sl_link_id_s.NEXTVAL,
           p.accounting_class_code,
           p.party_id,
           p.party_site_id,
           p.party_type_code,
           p.entered_dr,
           p.entered_cr,
           CASE p.ae_line_num WHEN 5 THEN 42.03 WHEN 7 THEN 0.01 END,
           CASE p.ae_line_num WHEN 6 THEN 42.04 END,
           p.description,
           p.statistical_amount,
           p.currency_code,
           CASE WHEN p.currency_code = 'PES' THEN m.currency_conversion_date END,
           CASE WHEN p.currency_code = 'PES' THEN m.currency_conversion_rate END,
           CASE WHEN p.currency_code = 'PES' THEN m.currency_conversion_type END,
           p.ussgl_transaction_code,
           p.jgzz_recon_ref,
           p.control_balance_flag,
           p.analytical_balance_flag,
           p.attribute_category,
           p.attribute1,
           p.attribute2,
           p.attribute3,
           p.attribute4,
           p.attribute5,
           p.attribute6,
           p.attribute7,
           p.attribute8,
           p.attribute9,
           p.attribute10,
           p.attribute11,
           p.attribute12,
           p.attribute13,
           p.attribute14,
           p.attribute15,
           p.gl_sl_link_table,
           p.displayed_line_number,
           SYSDATE,
           p.created_by,
           SYSDATE,
           p.last_updated_by,
           p.last_update_login,
           p.program_update_date,
           p.program_application_id,
           p.program_id,
           p.request_id,
           p.upg_batch_id,
           p.upg_tax_reference_id1,
           p.upg_tax_reference_id2,
           p.upg_tax_reference_id3,
           CASE p.ae_line_num WHEN 5 THEN 42.03 WHEN 7 THEN 0.005 END,
           CASE p.ae_line_num WHEN 6 THEN 42.035 END,
           p.gain_or_loss_flag,
           p.unrounded_entered_dr,
           p.unrounded_entered_cr,
           p.substituted_ccid,
           p.business_class_code,
           p.mpa_accrual_entry_flag,
           p.encumbrance_type_id,
           p.funds_status_code,
           p.merge_code_combination_id,
           p.merge_party_id,
           p.merge_party_site_id,
           p.accounting_date,
           8001,
           p.source_table,
           p.source_id,
           p.account_overlay_source_id
    FROM   xla_ae_lines p,
           xla_ae_lines m
    WHERE  p.application_id = 222
    AND    p.ae_header_id   = 206075358
    AND    p.ae_line_num IN (5, 6, 7)
    AND    p.accounting_class_code = 'BALANCE'
    AND    m.application_id = 222
    AND    m.ae_header_id   = 206076681
    AND    m.ae_line_num    = 1;
  l_ins := SQL%ROWCOUNT;
  DBMS_OUTPUT.put_line('Lineas insertadas: '||l_ins);

  SELECT MAX(ABS(dif)) INTO l_dif_max
  FROM  (SELECT currency_code,
                SUM(NVL(accounted_dr,0)) - SUM(NVL(accounted_cr,0)) dif
         FROM   xla_ae_lines
         WHERE  application_id = 222 AND ae_header_id = 206076681
         GROUP  BY currency_code);

  SELECT SUM(NVL(accounted_dr,0)), SUM(NVL(accounted_cr,0)) INTO l_tot_dr, l_tot_cr
  FROM   xla_ae_lines
  WHERE  application_id = 222 AND ae_header_id = 206076681;

  DBMS_OUTPUT.put_line('Max diferencia por moneda: '||l_dif_max||' | Total DR '||l_tot_dr||' CR '||l_tot_cr);

  IF l_ins = 3 AND l_dif_max = 0 AND l_tot_dr = l_tot_cr THEN
    UPDATE xla_ae_headers
    SET    accounting_entry_status_code = 'F',
           completed_date   = SYSDATE,
           last_update_date = SYSDATE
    WHERE  application_id = 222
    AND    event_id = 133660402
    AND    ae_header_id IN (206075358, 206076681)
    AND    accounting_entry_status_code IN ('I','R');
    DBMS_OUTPUT.put_line('Headers a F: '||SQL%ROWCOUNT);

    UPDATE xla_events
    SET    event_status_code   = 'P',
           process_status_code = 'P',
           last_update_date    = SYSDATE
    WHERE  application_id = 222
    AND    event_id = 133660402
    AND    event_status_code = 'U';
    DBMS_OUTPUT.put_line('Evento a P: '||SQL%ROWCOUNT);

    DELETE FROM xla_accounting_errors
    WHERE  application_id = 222
    AND    event_id = 133660402;
    DBMS_OUTPUT.put_line('Errores borrados: '||SQL%ROWCOUNT);

    COMMIT;
    DBMS_OUTPUT.put_line('OK - COMMIT realizado.');
  ELSE
    ROLLBACK;
    DBMS_OUTPUT.put_line('NO CUADRA - ROLLBACK, no se aplico nada.');
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.put_line('ERROR - ROLLBACK: '||SQLERRM);
END;
/

PROMPT >>> 3. Post: lineas MRC
SELECT ae_line_num, displayed_line_number, accounting_class_code, code_combination_id, currency_code,
       entered_dr, entered_cr, accounted_dr, accounted_cr,
       unrounded_accounted_dr, unrounded_accounted_cr,
       currency_conversion_rate, currency_conversion_type, gl_sl_link_id, gl_transfer_mode_code
FROM   xla_ae_lines
WHERE  application_id = 222 AND ae_header_id = 206076681
ORDER  BY ae_line_num;

PROMPT >>> 4. Post: cuadre por moneda (todo en 0)
SELECT ae_header_id, currency_code,
       SUM(NVL(accounted_dr,0)) acc_dr, SUM(NVL(accounted_cr,0)) acc_cr,
       SUM(NVL(accounted_dr,0)) - SUM(NVL(accounted_cr,0)) dif
FROM   xla_ae_lines
WHERE  application_id = 222 AND ae_header_id IN (206075358, 206076681)
GROUP  BY ae_header_id, currency_code
ORDER  BY ae_header_id, currency_code;

PROMPT >>> 5. Post: headers / evento / errores
SELECT ae_header_id, ledger_id, accounting_entry_status_code, gl_transfer_status_code
FROM   xla_ae_headers
WHERE  application_id = 222 AND event_id = 133660402
ORDER  BY ledger_id;

SELECT event_id, event_status_code, process_status_code
FROM   xla_events
WHERE  application_id = 222 AND event_id = 133660402;

SELECT COUNT(*) errores_pendientes
FROM   xla_accounting_errors
WHERE  application_id = 222 AND event_id = 133660402;

PROMPT ===== FIN =====
SPOOL OFF
