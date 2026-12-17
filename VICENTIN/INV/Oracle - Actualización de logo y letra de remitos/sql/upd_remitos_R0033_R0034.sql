-- =====================================================================
-- upd_remitos_R0033_R0034.sql   (Vicentin - PAAA1I)
-- Vuelve los remitos entre plantas de PSL (org 103) de T-9999 a R-0033/R-0034
-- con el CAI nuevo y continua la numeracion desde el ultimo R emitido.
--   CAI 52509221753178  vto 09/06/2027  (constancia RG 100 del 11/12/2026)
--   RIC_NUM_REM (doc_seq 66) -> R-0033, proximo 00027593
--   PTO_NUM_REM (doc_seq 67) -> R-0034, proximo 00008591
-- Pasos: 1) backup  2) pre-chequeo  3) update numeradores  4) post-chequeo
--        5) COMMIT  6) reseteo de secuencias FND_DOC_SEQ_66_S / 67_S  7) control final
-- Correr cuando no se esten emitiendo remitos en PSL. Ejecutar con F5 en TOAD.
-- Rollback: rollback_remitos_R0033_R0034.sql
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
SPOOL "D:\soporte_ebs\VICENTIN\INV\Oracle - Actualización de logo y letra de remitos\salidas\upd_remitos_R0033_R0034.txt"

PROMPT >>> 1. Backup de numeradores y estado de secuencias
CREATE TABLE bolinf.bkp_xx_inv_docasg_20261212 AS
SELECT * FROM bolinf.xx_inv_document_assigns WHERE doc_sequence_id IN (66, 67);

CREATE TABLE bolinf.bkp_seq_rem_psl_20261212 AS
SELECT sequence_owner, sequence_name, min_value, increment_by, cache_size, last_number, SYSDATE fecha_bkp
  FROM dba_sequences
 WHERE sequence_name IN ('FND_DOC_SEQ_66_S','FND_DOC_SEQ_67_S');

SELECT COUNT(*) filas_bkp_numeradores FROM bolinf.bkp_xx_inv_docasg_20261212;
SELECT * FROM bolinf.bkp_seq_rem_psl_20261212;

PROMPT >>> 2a. PRE - Numeradores antes del cambio
SELECT doc_sequence_id, category_code, letter, branch_code, numero_cai,
       TO_CHAR(fecha_vto_cai,'DD/MM/YYYY') vto_cai, inactive_date
  FROM bolinf.xx_inv_document_assigns
 WHERE doc_sequence_id IN (66, 67);

PROMPT >>> 2b. PRE - Ultimo numero emitido por secuencia y prefijo (debe ser R-0033-00027592 / R-0034-00008590)
SELECT doc_sequence_id, SUBSTR(waybill_airbill,1,6) prefijo, COUNT(*) cant, MAX(waybill_airbill) ultimo
  FROM bolinf.xx_inv_remitos_impresos
 WHERE doc_sequence_id IN (66, 67)
 GROUP BY doc_sequence_id, SUBSTR(waybill_airbill,1,6)
 ORDER BY 1, 2;

PROMPT >>> 2c. PRE - Remitos con numero asignado pendientes de impresion (quedan con T-9999)
SELECT doc_sequence_id, waybill_airbill, status, TO_CHAR(creation_date,'DD/MM/YYYY HH24:MI') creado
  FROM bolinf.xx_inv_remitos_impresos
 WHERE doc_sequence_id IN (66, 67)
   AND NVL(status,'X') <> 'PRINTED'
   AND creation_date > SYSDATE - 60
 ORDER BY 2;

PROMPT >>> 3. Update de numeradores
UPDATE bolinf.xx_inv_document_assigns
   SET letter            = 'R',
       branch_code       = DECODE(doc_sequence_id, 66, '0033', 67, '0034'),
       numero_cai        = '52509221753178',
       fecha_vto_cai     = TO_DATE('09/06/2027','DD/MM/YYYY'),
       last_update_date  = SYSDATE,
       last_updated_by   = (SELECT user_id FROM fnd_user WHERE user_name = 'ORACLE')
 WHERE doc_sequence_id IN (66, 67)
   AND letter = 'T'
   AND branch_code = '9999';

PROMPT >>> 4. POST - Numeradores despues del cambio (esperado: 2 filas, R / 0033 y 0034 / CAI nuevo)
SELECT doc_sequence_id, category_code, letter, branch_code, numero_cai,
       TO_CHAR(fecha_vto_cai,'DD/MM/YYYY') vto_cai, TO_CHAR(last_update_date,'DD/MM/YYYY HH24:MI') actualizado
  FROM bolinf.xx_inv_document_assigns
 WHERE doc_sequence_id IN (66, 67);

PROMPT >>> 5. COMMIT
COMMIT;

PROMPT >>> 6. Reseteo de secuencias (proximo valor: 66 -> 27593, 67 -> 8591)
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

PROMPT >>> 7a. CONTROL - Secuencias (INCREMENT_BY = 1 - con CACHE_SIZE 0, LAST_NUMBER = proximo numero: 27593 / 8591)
SELECT sequence_owner, sequence_name, min_value, increment_by, cache_size, last_number
  FROM dba_sequences
 WHERE sequence_name IN ('FND_DOC_SEQ_66_S','FND_DOC_SEQ_67_S');

PROMPT >>> 7b. CONTROL - Remitos R-0033 / R-0034 emitidos en la ultima hora (esperado: ninguno)
SELECT waybill_airbill, status, TO_CHAR(creation_date,'DD/MM/YYYY HH24:MI') creado
  FROM bolinf.xx_inv_remitos_impresos
 WHERE doc_sequence_id IN (66, 67)
   AND creation_date > SYSDATE - 1/24
 ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
