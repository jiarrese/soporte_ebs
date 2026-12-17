-- =====================================================================
-- fix_remitos_opcionB_seguir_numeracion_T.sql   (Vicentin - PAAA1I)
-- Opcion B: no toca la auditoria. Deja las secuencias donde estaban antes del
-- cambio (66 -> 43493, 67 -> 11062). Los remitos salen R-0033-00043493 y
-- R-0034-00011062 (con el CAI nuevo; los numeradores quedan como estan).
-- Ejecutar con F5 en TOAD.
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
SPOOL "D:\soporte_ebs\VICENTIN\INV\Oracle - Actualización de logo y letra de remitos\salidas\fix_remitos_opcionB.txt"

PROMPT >>> 1. Secuencias al proximo valor (66 -> 43493, 67 -> 11062)
DECLARE
  PROCEDURE reset_seq (p_seq IN VARCHAR2, p_next IN NUMBER) IS
    v_owner VARCHAR2(30);
    v_cur   NUMBER;
    v_delta NUMBER;
    v_dummy NUMBER;
  BEGIN
    SELECT sequence_owner INTO v_owner FROM dba_sequences WHERE sequence_name = p_seq;
    EXECUTE IMMEDIATE 'SELECT ' || v_owner || '.' || p_seq || '.NEXTVAL FROM dual' INTO v_cur;
    v_delta := (p_next - 1) - v_cur;
    IF v_delta <> 0 THEN
      EXECUTE IMMEDIATE 'ALTER SEQUENCE ' || v_owner || '.' || p_seq || ' INCREMENT BY ' || v_delta;
      EXECUTE IMMEDIATE 'SELECT ' || v_owner || '.' || p_seq || '.NEXTVAL FROM dual' INTO v_dummy;
      EXECUTE IMMEDIATE 'ALTER SEQUENCE ' || v_owner || '.' || p_seq || ' INCREMENT BY 1';
    END IF;
  END;
BEGIN
  reset_seq('FND_DOC_SEQ_66_S', 43493);
  reset_seq('FND_DOC_SEQ_67_S', 11062);
END;
/

PROMPT >>> 2. CONTROL - Secuencias (LAST_NUMBER = proximo: 43493 / 11062)
SELECT sequence_name, increment_by, cache_size, last_number
  FROM dba_sequences
 WHERE sequence_name IN ('FND_DOC_SEQ_66_S','FND_DOC_SEQ_67_S');

PROMPT >>> 3. CONTROL - Auditoria: no debe haber valores >= proximo
SELECT doc_sequence_id, MAX(doc_sequence_value) max_val
  FROM gl_doc_sequence_audit
 WHERE doc_sequence_id IN (66, 67)
 GROUP BY doc_sequence_id;

PROMPT ===== FIN =====
SPOOL OFF
