-- =====================================================================
-- 24_test_limpiar_msg_aprobacion.sql   (APPS, SOLO TAAA1I)  -- F5 en Toad
-- Borra el mensaje de error viejo ("falló inicio de aprobación") de las OC que ya
-- tienen workflow iniciado (quedó de antes del arreglo del 05). No toca las OC de EBS.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\24_test_limpiar_msg_aprobacion.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 50000
COLUMN sourced_code     FORMAT A12
COLUMN ebs_segment1     FORMAT A10
COLUMN ebs_auth_status  FORMAT A12
COLUMN accion_pendiente FORMAT A16
COLUMN error_message    FORMAT A80
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\24_test_limpiar_msg_aprobacion.txt"

PROMPT >>> 1. Limpieza del mensaje
UPDATE bolinf.xx_src_po_headers
   SET error_message = NULL, last_update_date = SYSDATE
 WHERE process_status = 'CREADO'
   AND wf_item_key IS NOT NULL
   AND error_message LIKE 'OC creada; falló inicio de aprobación%';
COMMIT;

PROMPT >>> 2. Lo que ve Cisb (XX_SRC_PO_RESULT_V)
SELECT sourced_po_id, sourced_code, process_status, ebs_segment1, ebs_auth_status, accion_pendiente,
       SUBSTR(error_message, 1, 80) error_message
  FROM bolinf.xx_src_po_result_v
 ORDER BY sourced_po_id;

PROMPT ===== FIN =====
SPOOL OFF
