-- =====================================================================
-- rollback_remitos_R0033_R0034.sql   (Vicentin - PAAA1I)
-- Revierte upd_remitos_R0033_R0034.sql: restaura los numeradores 66 y 67
-- desde el backup y deja las secuencias en el proximo valor indicado.
-- AJUSTAR v_next_66 / v_next_67 antes de correr si ya se emitieron remitos R.
-- (por defecto: vuelven a donde estaban antes del cambio, 43493 / 11062 - ver bkp_seq_rem_psl_20261212)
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
SPOOL "D:\soporte_ebs\VICENTIN\INV\Oracle - Actualización de logo y letra de remitos\salidas\rollback_remitos_R0033_R0034.txt"

PROMPT >>> 1. Restaurar numeradores desde backup
UPDATE bolinf.xx_inv_document_assigns a
   SET (letter, branch_code, numero_cai, fecha_vto_cai, last_update_date, last_updated_by) =
       (SELECT b.letter, b.branch_code, b.numero_cai, b.fecha_vto_cai, SYSDATE, (SELECT user_id FROM fnd_user WHERE user_name = 'ORACLE')
          FROM bolinf.bkp_xx_inv_docasg_20261212 b
         WHERE b.doc_sequence_id = a.doc_sequence_id)
 WHERE a.doc_sequence_id IN (66, 67);

SELECT doc_sequence_id, category_code, letter, branch_code, numero_cai, TO_CHAR(fecha_vto_cai,'DD/MM/YYYY') vto_cai
  FROM bolinf.xx_inv_document_assigns
 WHERE doc_sequence_id IN (66, 67);

COMMIT;

PROMPT >>> 2. Secuencias al proximo valor indicado
DECLARE
  v_next_66 NUMBER := 43493;
  v_next_67 NUMBER := 11062;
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
  reset_seq('FND_DOC_SEQ_66_S', v_next_66);
  reset_seq('FND_DOC_SEQ_67_S', v_next_67);
END;
/

SELECT sequence_owner, sequence_name, increment_by, cache_size, last_number
  FROM dba_sequences
 WHERE sequence_name IN ('FND_DOC_SEQ_66_S','FND_DOC_SEQ_67_S');

PROMPT ===== FIN =====
SPOOL OFF
