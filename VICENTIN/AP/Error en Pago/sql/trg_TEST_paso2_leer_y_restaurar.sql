-- =====================================================================
-- TEST (TAAA1I) SOLAMENTE - PASO 2: LEER LOG Y RESTAURAR trigger original
-- Correr despues de repro_TEST_pagar_totalmente.sql.
-- Muestra lo grabado, restaura el trigger XX_AP_AWT_TEMP_DIST_ALL_BIU exactamente como estaba,
-- verifica contra el respaldo y borra los objetos temporales. NO CORRER EN PROD.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\trg_TEST_paso2_leer_y_restaurar.txt"

PROMPT >>> 0. Base (tiene que ser TEST)
SELECT name, created, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') ahora FROM v$database;

PROMPT >>> 1. Valores que la localizacion intento insertar
SELECT TO_CHAR(log_date,'HH24:MI:SS') || ' | ' || txt txt
  FROM bolinf.xx_tmp_awt_debug
 ORDER BY log_date, ROWID;

PROMPT >>> 2. Restauro el trigger original
CREATE OR REPLACE TRIGGER bolinf.xx_ap_awt_temp_dist_all_biu
BEFORE INSERT OR UPDATE
ON ap_awt_temp_distributions_all
REFERENCING NEW AS NEW OLD AS OLD
FOR EACH ROW
DECLARE
BEGIN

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

PROMPT >>> 3. Verificacion contra el respaldo (diferencias = 0 filas)
SELECT 'ACTUAL_NO_EN_BKP' dif, line, text FROM (
  SELECT line, text FROM dba_source WHERE owner = 'BOLINF' AND name = 'XX_AP_AWT_TEMP_DIST_ALL_BIU'
  MINUS
  SELECT line, text FROM bolinf.bkp_xx_awt_temp_biu_20261209)
UNION ALL
SELECT 'BKP_NO_EN_ACTUAL', line, text FROM (
  SELECT line, text FROM bolinf.bkp_xx_awt_temp_biu_20261209
  MINUS
  SELECT line, text FROM dba_source WHERE owner = 'BOLINF' AND name = 'XX_AP_AWT_TEMP_DIST_ALL_BIU');

SELECT owner, object_name, status FROM dba_objects
 WHERE owner = 'BOLINF' AND object_name = 'XX_AP_AWT_TEMP_DIST_ALL_BIU';
SELECT owner, trigger_name, status FROM dba_triggers
 WHERE owner = 'BOLINF' AND trigger_name = 'XX_AP_AWT_TEMP_DIST_ALL_BIU';

PROMPT >>> 4. Borro objetos temporales (el respaldo del fuente queda)
DROP PROCEDURE bolinf.xx_tmp_awt_log;
DROP TABLE bolinf.xx_tmp_awt_debug PURGE;

SELECT owner, object_name, object_type FROM dba_objects
 WHERE owner = 'BOLINF' AND object_name IN ('XX_TMP_AWT_LOG','XX_TMP_AWT_DEBUG');

PROMPT ===== FIN =====
SPOOL OFF
