-- =====================================================================
-- TEST (TAAA1I) SOLAMENTE - PASO 1: INSTRUMENTAR trigger XX_AP_AWT_TEMP_DIST_ALL_BIU
-- Orden: 1) este script  2) repro_TEST_pagar_totalmente.sql  3) trg_TEST_paso2_leer_y_restaurar.sql
-- Crea tabla y procedimiento autonomo de log (BOLINF), respalda el fuente del trigger
-- y agrega al principio del trigger una linea que graba los valores de cada fila
-- que la localizacion intenta insertar en AP_AWT_TEMP_DISTRIBUTIONS_ALL.
-- El resto del trigger queda identico. NO CORRER EN PROD.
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
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\trg_TEST_paso1_instrumentar.txt"

PROMPT >>> 0. Base (tiene que ser TEST)
SELECT name, created, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') ahora FROM v$database;

PROMPT >>> 1. Respaldo del fuente original del trigger
CREATE TABLE bolinf.bkp_xx_awt_temp_biu_20261209 AS
SELECT owner, name, type, line, text FROM dba_source
 WHERE owner = 'BOLINF' AND name = 'XX_AP_AWT_TEMP_DIST_ALL_BIU';

SELECT COUNT(*) lineas_respaldadas FROM bolinf.bkp_xx_awt_temp_biu_20261209;

PROMPT >>> 2. Tabla de log temporal
CREATE TABLE bolinf.xx_tmp_awt_debug (log_date DATE, txt VARCHAR2(4000));

PROMPT >>> 3. Procedimiento de log autonomo
CREATE OR REPLACE PROCEDURE bolinf.xx_tmp_awt_log (p_txt IN VARCHAR2) IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO bolinf.xx_tmp_awt_debug (log_date, txt) VALUES (SYSDATE, SUBSTR(p_txt, 1, 4000));
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN ROLLBACK;
END;
/

PROMPT >>> 4. Trigger instrumentado (log al principio, resto identico)
CREATE OR REPLACE TRIGGER bolinf.xx_ap_awt_temp_dist_all_biu
BEFORE INSERT OR UPDATE
ON ap_awt_temp_distributions_all
REFERENCING NEW AS NEW OLD AS OLD
FOR EACH ROW
DECLARE
BEGIN
bolinf.xx_tmp_awt_log('tax='||:NEW.tax_name||' | rate_id='||:NEW.tax_rate_id||' | gross='||:NEW.gross_amount||
  ' | wh='||NVL(TO_CHAR(:NEW.withholding_amount),'NULL')||' | base_wh='||:NEW.base_withholding_amount||
  ' | acc_date='||TO_CHAR(:NEW.accounting_date,'DD/MM/YYYY')||' | period='||:NEW.period_name||
  ' | inv='||:NEW.invoice_id||' | pay_num='||:NEW.payment_num||' | inv_pay_id='||:NEW.invoice_payment_id||
  ' | org='||:NEW.org_id||' | awt_rel='||:NEW.awt_related_id||' | ga_cat='||:NEW.global_attribute_category||
  ' | ga5='||:NEW.global_attribute5||' | checkrun='||:NEW.checkrun_name||' | ccid='||:NEW.tax_code_combination_id);

INSERT INTO xx_temp_ap_awt_temp_dist_all
( invoice_id
 ,payment_num
 ,group_id
 ,tax_name
 ,tax_code_combination_id
 ,gross_amount
 ,withholding_amount
 ,base_withholding_amount
 ,accounting_date
 ,period_name
 ,checkrun_name
 ,tax_rate_id
 ,org_id
 ,invoice_payment_id
 ,global_attribute_category
 ,global_attribute1
 ,global_attribute2
 ,global_attribute3
 ,global_attribute4
 ,global_attribute5
 ,global_attribute6
 ,global_attribute7
 ,global_attribute8
 ,global_attribute9
 ,global_attribute10
 ,global_attribute11
 ,global_attribute12
 ,global_attribute13
 ,global_attribute14
 ,global_attribute15
 ,global_attribute16
 ,global_attribute17
 ,global_attribute18
 ,global_attribute19
 ,global_attribute20
 ,awt_related_id
 ,checkrun_id
)
VALUES
( :NEW.invoice_id
 ,:NEW.payment_num
 ,:NEW.group_id
 ,:NEW.tax_name
 ,:NEW.tax_code_combination_id
 ,:NEW.gross_amount
 ,:NEW.withholding_amount
 ,:NEW.base_withholding_amount
 ,:NEW.accounting_date
 ,:NEW.period_name
 ,:NEW.checkrun_name
 ,:NEW.tax_rate_id
 ,:NEW.org_id
 ,:NEW.invoice_payment_id
 ,:NEW.global_attribute_category
 ,:NEW.global_attribute1
 ,:NEW.global_attribute2
 ,:NEW.global_attribute3
 ,:NEW.global_attribute4
 ,:NEW.global_attribute5
 ,:NEW.global_attribute6
 ,:NEW.global_attribute7
 ,:NEW.global_attribute8
 ,:NEW.global_attribute9
 ,:NEW.global_attribute10
 ,:NEW.global_attribute11
 ,:NEW.global_attribute12
 ,:NEW.global_attribute13
 ,:NEW.global_attribute14
 ,:NEW.global_attribute15
 ,:NEW.global_attribute16
 ,:NEW.global_attribute17
 ,:NEW.global_attribute18
 ,:NEW.global_attribute19
 ,:NEW.global_attribute20
 ,:NEW.awt_related_id
 ,:NEW.checkrun_id
);

EXCEPTION
     WHEN OTHERS THEN
       RAISE_APPLICATION_ERROR (-20000, 'XX_AP_AWT_TEMP_DIST_ALL_BIU - Error Inesperado. '||sqlerrm);
END;
/

PROMPT >>> 5. Estado de objetos
SELECT owner, object_name, object_type, status FROM dba_objects
 WHERE owner = 'BOLINF' AND object_name IN ('XX_AP_AWT_TEMP_DIST_ALL_BIU','XX_TMP_AWT_LOG','XX_TMP_AWT_DEBUG',
                                            'BKP_XX_AWT_TEMP_BIU_20261209');
SELECT name, type, line, position, text FROM dba_errors
 WHERE owner = 'BOLINF' AND name IN ('XX_AP_AWT_TEMP_DIST_ALL_BIU','XX_TMP_AWT_LOG');

PROMPT ===== FIN =====
SPOOL OFF
