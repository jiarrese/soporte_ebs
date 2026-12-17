-- =====================================================================
-- SR 4-0004499130 - Reset del FND Log en TEST (TAAA1I) - SOLO TEST
-- Causa: secuencia APPLSYS.FND_LOG_MESSAGES_S agotada (max 2147483647,
-- NOCYCLE) desde 26/08/2026 -> no se escribe ningun FND debug log.
-- Accion: vacia las tablas FND_LOG_* (solo datos de debug, ~30 GB)
-- y vuelve la secuencia a 1 sin dropearla (conserva grants/sinonimos).
-- CONECTARSE COMO APPLSYS (o SYSTEM). Ejecutar con F5 en TOAD.
-- El script se corta si la base no es TAAA1I.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_reset_fnd_log_TEST.txt"

PROMPT >>> 0. Base, usuario y version
SELECT SYS_CONTEXT('USERENV','DB_NAME') db, USER usuario,
       TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fecha FROM dual;
SELECT banner FROM v$version WHERE ROWNUM = 1;

WHENEVER SQLERROR EXIT
PROMPT >>> 0b. Control de ambiente (corta si no es TAAA1I)
BEGIN
  IF SYS_CONTEXT('USERENV','DB_NAME') <> 'TAAA1I' THEN
    RAISE_APPLICATION_ERROR(-20001, 'NO ES TEST (TAAA1I) - SE CANCELA');
  END IF;
END;
/
WHENEVER SQLERROR CONTINUE

PROMPT >>> 1. Secuencia ANTES
SELECT sequence_name, max_value, increment_by, cycle_flag, cache_size, last_number
  FROM dba_sequences
 WHERE sequence_owner = 'APPLSYS' AND sequence_name = 'FND_LOG_MESSAGES_S';

PROMPT >>> 2. Vaciado de tablas del log
TRUNCATE TABLE applsys.fnd_log_attachments;
TRUNCATE TABLE applsys.fnd_log_exceptions;
TRUNCATE TABLE applsys.fnd_log_unique_exceptions;
TRUNCATE TABLE applsys.fnd_log_metrics;
TRUNCATE TABLE applsys.fnd_log_messages;
TRUNCATE TABLE applsys.fnd_log_transaction_context;

PROMPT >>> 3. Reset de la secuencia a 1 (ultimo valor usado = 2147483647)
ALTER SEQUENCE applsys.fnd_log_messages_s NOCACHE;
ALTER SEQUENCE applsys.fnd_log_messages_s INCREMENT BY -2147483646;
SELECT applsys.fnd_log_messages_s.NEXTVAL valor_reset FROM dual;
ALTER SEQUENCE applsys.fnd_log_messages_s INCREMENT BY 1;
ALTER SEQUENCE applsys.fnd_log_messages_s CACHE 1000;

PROMPT >>> 4. Secuencia DESPUES (LAST_NUMBER tiene que ser chico)
SELECT sequence_name, max_value, increment_by, cycle_flag, cache_size, last_number
  FROM dba_sequences
 WHERE sequence_owner = 'APPLSYS' AND sequence_name = 'FND_LOG_MESSAGES_S';

PROMPT >>> 5. Tablas vacias
SELECT 'FND_LOG_MESSAGES' tabla, COUNT(*) filas FROM applsys.fnd_log_messages
UNION ALL
SELECT 'FND_LOG_TRANSACTION_CONTEXT', COUNT(*) FROM applsys.fnd_log_transaction_context
UNION ALL
SELECT 'FND_LOG_EXCEPTIONS', COUNT(*) FROM applsys.fnd_log_exceptions;

PROMPT >>> 6. Objetos invalidos FND_LOG* despues del cambio
SELECT owner, object_type, object_name, status
  FROM dba_objects
 WHERE object_name LIKE 'FND_LOG%' AND status = 'INVALID';

PROMPT ===== FIN =====
SPOOL OFF
