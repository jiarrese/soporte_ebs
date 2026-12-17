-- =====================================================================
-- verif_remitos_desde_cambio.sql   (Vicentin - PAAA1I)   SOLO LECTURA
-- Verifica que no se haya emitido ningun remito R-0033 / R-0034 (ni T-9999 de
-- las secuencias 66/67) entre el cambio (12/12 09:37) y el fix (15/12 09:09).
-- Muestra tambien lo emitido despues del fix (esperado: desde 27593 / 8591).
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
SPOOL "D:\soporte_ebs\VICENTIN\INV\Oracle - Actualización de logo y letra de remitos\salidas\verif_remitos_desde_cambio.txt"

PROMPT >>> 1. Remitos impresos desde el 12/12 (por secuencia o por prefijo)
SELECT waybill_airbill, doc_sequence_id, organization_id, status, numero_cai,
       TO_CHAR(creation_date,'DD/MM/YYYY HH24:MI') creado
  FROM bolinf.xx_inv_remitos_impresos
 WHERE creation_date >= TO_DATE('12/12/2026 09:00','DD/MM/YYYY HH24:MI')
   AND (doc_sequence_id IN (66, 67)
        OR waybill_airbill LIKE 'R-0033-%' OR waybill_airbill LIKE 'R-0034-%')
 ORDER BY creation_date;

PROMPT >>> 2. Transacciones de material con numero de remito R-0033 / R-0034 o secuencia 66/67 desde el 12/12
SELECT waybill_airbill, attribute8 doc_seq, organization_id, transaction_type_id, transaction_id,
       TO_CHAR(creation_date,'DD/MM/YYYY HH24:MI') creado
  FROM mtl_material_transactions
 WHERE transaction_date >= TO_DATE('12/12/2026','DD/MM/YYYY')
   AND (waybill_airbill LIKE 'R-0033-%' OR waybill_airbill LIKE 'R-0034-%' OR attribute8 IN ('66','67'))
 ORDER BY creation_date;

PROMPT >>> 3. Entregas WSH con waybill R-0033 / R-0034 desde el 12/12
SELECT delivery_id, name, waybill, organization_id, TO_CHAR(last_update_date,'DD/MM/YYYY HH24:MI') actualizado
  FROM wsh_new_deliveries
 WHERE last_update_date >= TO_DATE('12/12/2026','DD/MM/YYYY')
   AND (waybill LIKE 'R-0033-%' OR waybill LIKE 'R-0034-%');

PROMPT >>> 4. Auditoria GL de secuencias 66 / 67 creada desde el 12/12
SELECT doc_sequence_id, doc_sequence_value, TO_CHAR(creation_date,'DD/MM/YYYY HH24:MI') creado
  FROM gl_doc_sequence_audit
 WHERE doc_sequence_id IN (66, 67)
   AND creation_date >= TO_DATE('12/12/2026','DD/MM/YYYY')
 ORDER BY creation_date;

PROMPT >>> 5. Secuencias hoy
SELECT sequence_name, last_number FROM dba_sequences
 WHERE sequence_name IN ('FND_DOC_SEQ_66_S','FND_DOC_SEQ_67_S');

PROMPT ===== FIN =====
SPOOL OFF
