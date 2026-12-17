-- =====================================================================
-- fix_remitos_opcionA_liberar_auditoria.sql   (Vicentin - PAAA1I)
-- Causa: la numeracion de remitos inserta cada valor en GL_DOC_SEQUENCE_AUDIT
-- (unico por doc_sequence_id + doc_sequence_value). Los valores 27593+ (seq 66)
-- y 8591+ (seq 67) ya se usaron con T-9999 -> duplicado -> el trigger
-- XX_MTL_MATERIAL_TRANSAC_BI_TRG falla y PSL no puede transaccionar.
-- Opcion A: backup + borrado de esas filas de auditoria (las del periodo T-9999)
-- y secuencia 66 de nuevo en 27593 (se consumieron valores en los intentos fallidos).
-- Mantiene R-0033 desde 00027593 y R-0034 desde 00008591.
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
SPOOL "D:\soporte_ebs\VICENTIN\INV\Oracle - Actualización de logo y letra de remitos\salidas\fix_remitos_opcionA.txt"

PROMPT >>> 1. PRE - Auditoria de las secuencias 66 / 67
SELECT doc_sequence_id, COUNT(*) filas, MIN(doc_sequence_value) min_val, MAX(doc_sequence_value) max_val,
       SUM(CASE WHEN doc_sequence_id = 66 AND doc_sequence_value >= 27593 THEN 1
                WHEN doc_sequence_id = 67 AND doc_sequence_value >= 8591 THEN 1 ELSE 0 END) a_borrar
  FROM gl_doc_sequence_audit
 WHERE doc_sequence_id IN (66, 67)
 GROUP BY doc_sequence_id;

PROMPT >>> 2. Backup de las filas a borrar
CREATE TABLE bolinf.bkp_gl_docseq_aud_20261215 AS
SELECT * FROM gl_doc_sequence_audit
 WHERE (doc_sequence_id = 66 AND doc_sequence_value >= 27593)
    OR (doc_sequence_id = 67 AND doc_sequence_value >= 8591);

SELECT doc_sequence_id, COUNT(*) filas_bkp FROM bolinf.bkp_gl_docseq_aud_20261215 GROUP BY doc_sequence_id;

PROMPT >>> 3. Borrado
DELETE FROM gl_doc_sequence_audit
 WHERE (doc_sequence_id = 66 AND doc_sequence_value >= 27593)
    OR (doc_sequence_id = 67 AND doc_sequence_value >= 8591);

PROMPT >>> 4. POST - Auditoria (a_borrar debe dar 0)
SELECT doc_sequence_id, COUNT(*) filas, MAX(doc_sequence_value) max_val,
       SUM(CASE WHEN doc_sequence_id = 66 AND doc_sequence_value >= 27593 THEN 1
                WHEN doc_sequence_id = 67 AND doc_sequence_value >= 8591 THEN 1 ELSE 0 END) a_borrar
  FROM gl_doc_sequence_audit
 WHERE doc_sequence_id IN (66, 67)
 GROUP BY doc_sequence_id;

PROMPT >>> 5. COMMIT
COMMIT;

PROMPT >>> 6. Secuencias al proximo valor (66 -> 27593, 67 -> 8591)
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
  reset_seq('FND_DOC_SEQ_66_S', 27593);
  reset_seq('FND_DOC_SEQ_67_S', 8591);
END;
/

PROMPT >>> 7. CONTROL - Secuencias (LAST_NUMBER = proximo: 27593 / 8591)
SELECT sequence_name, increment_by, cache_size, last_number
  FROM dba_sequences
 WHERE sequence_name IN ('FND_DOC_SEQ_66_S','FND_DOC_SEQ_67_S');

PROMPT ===== FIN =====
SPOOL OFF
