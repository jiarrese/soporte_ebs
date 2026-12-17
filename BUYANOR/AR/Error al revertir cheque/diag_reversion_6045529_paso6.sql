-- Diagnostico paso 6: codigo de los triggers XX que actuan al revertir cheque con ND (org 824)
-- Ejecutar con F5 en TOAD. Salida: diag_reversion_6045529_paso6.txt
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 0
SET LONG 200000
SET LONGCHUNKSIZE 200000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\AR\Error al revertir cheque\diag_reversion_6045529_paso6.txt"

PROMPT >>> 1. XX_AR_ND_CHEQ_RECH (RA_CUSTOMER_TRX_ALL, INSERT)
SELECT 'TIPO: '||trigger_type||' | EVENTO: '||triggering_event||' | WHEN: '||when_clause FROM all_triggers
WHERE  trigger_name = 'XX_AR_ND_CHEQ_RECH';
SELECT trigger_body FROM all_triggers WHERE trigger_name = 'XX_AR_ND_CHEQ_RECH';

PROMPT >>> 2. XX_AR_CASH_RECEIPT_HISTORY_BI (AR_CASH_RECEIPT_HISTORY_ALL, INSERT)
SELECT 'TIPO: '||trigger_type||' | EVENTO: '||triggering_event||' | WHEN: '||when_clause FROM all_triggers
WHERE  trigger_name = 'XX_AR_CASH_RECEIPT_HISTORY_BI';
SELECT trigger_body FROM all_triggers WHERE trigger_name = 'XX_AR_CASH_RECEIPT_HISTORY_BI';

PROMPT >>> 3. XX_RA_CUSTOMER_TRX_BI_TRG (RA_CUSTOMER_TRX_ALL, INSERT)
SELECT 'TIPO: '||trigger_type||' | EVENTO: '||triggering_event||' | WHEN: '||when_clause FROM all_triggers
WHERE  trigger_name = 'XX_RA_CUSTOMER_TRX_BI_TRG';
SELECT trigger_body FROM all_triggers WHERE trigger_name = 'XX_RA_CUSTOMER_TRX_BI_TRG';

PROMPT >>> 4. XX_RA_CUSTOMER_TRX_ALL_BIU_TRG (RA_CUSTOMER_TRX_ALL, INSERT/UPDATE)
SELECT 'TIPO: '||trigger_type||' | EVENTO: '||triggering_event||' | WHEN: '||when_clause FROM all_triggers
WHERE  trigger_name = 'XX_RA_CUSTOMER_TRX_ALL_BIU_TRG';
SELECT trigger_body FROM all_triggers WHERE trigger_name = 'XX_RA_CUSTOMER_TRX_ALL_BIU_TRG';

PROMPT >>> 5. XX_EX_AR_CUSTOMER_TRX_LE_BIU (RA_CUSTOMER_TRX_ALL, INSERT/UPDATE)
SELECT 'TIPO: '||trigger_type||' | EVENTO: '||triggering_event||' | WHEN: '||when_clause FROM all_triggers
WHERE  trigger_name = 'XX_EX_AR_CUSTOMER_TRX_LE_BIU';
SELECT trigger_body FROM all_triggers WHERE trigger_name = 'XX_EX_AR_CUSTOMER_TRX_LE_BIU';

PROMPT >>> 6. XX_AR_CASH_RECEIPTS_ALL_BI y XX_DEPOSIT_DATE_TRG (AR_CASH_RECEIPTS_ALL)
SELECT '--- '||trigger_name||' | '||trigger_type||' | '||triggering_event||' | WHEN: '||when_clause FROM all_triggers
WHERE  trigger_name IN ('XX_AR_CASH_RECEIPTS_ALL_BI','XX_DEPOSIT_DATE_TRG');
SELECT trigger_body FROM all_triggers WHERE trigger_name IN ('XX_AR_CASH_RECEIPTS_ALL_BI','XX_DEPOSIT_DATE_TRG');

PROMPT ===== FIN =====
SPOOL OFF
