-- =====================================================================
-- SR 4-0004499130 - FND Debug Log de formulario (KB563562 seccion A)
-- Pago Rapido con retencion - ORA-01400 - reproducido en TEST
-- Solo lectura. Ejecutar con F5 en TOAD.
-- ANTES DE CORRER reemplazar:
--   USUARIO_EBS           -> usuario con el que reprodujiste (mayusculas)
--   10/12/2026 09:00:00   -> hora justo ANTES de reproducir
--   10/12/2026 09:30:00   -> hora justo DESPUES de reproducir
-- (cada valor aparece en los bloques 1 y 2)
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 4000
SET LONG 100000
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_fnd_debug_log.txt"

PROMPT >>> Base / fecha
SELECT name db_name, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fecha FROM v$database;

PROMPT >>> 1. Cantidad de mensajes por modulo en la ventana
SELECT m.module, COUNT(*) cantidad
  FROM fnd_log_messages m, fnd_user u
 WHERE u.user_name = 'ORACLE'
   AND m.user_id   = u.user_id
   AND m.timestamp BETWEEN TO_DATE('10/12/2026 12:24:03','DD/MM/YYYY HH24:MI:SS')
                       AND TO_DATE('10/12/2026 12:50:50','DD/MM/YYYY HH24:MI:SS')
 GROUP BY m.module
 ORDER BY 2 DESC;

PROMPT >>> 2. FND Debug Log completo de la ventana
COLUMN module       FORMAT A80
COLUMN message_text FORMAT A3000
SELECT m.log_sequence,
       TO_CHAR(m.timestamp,'DD/MM/YYYY HH24:MI:SS') ts,
       m.log_level,
       m.module,
       m.message_text
  FROM fnd_log_messages m, fnd_user u
 WHERE u.user_name = 'ORACLE'
   AND m.user_id   = u.user_id
   AND m.timestamp BETWEEN TO_DATE('10/12/2026 12:24:03','DD/MM/YYYY HH24:MI:SS')
                       AND TO_DATE('10/12/2026 12:50:50','DD/MM/YYYY HH24:MI:SS')
 ORDER BY m.log_sequence;

PROMPT ===== FIN =====
SPOOL OFF
