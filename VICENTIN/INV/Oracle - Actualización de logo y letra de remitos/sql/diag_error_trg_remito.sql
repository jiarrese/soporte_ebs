-- =====================================================================
-- diag_error_trg_remito.sql   (Vicentin - PAAA1I)   SOLO LECTURA
-- Error al transaccionar en PSL (PDM / transferencias):
--   ORA-20000 xx_mtl_material_transactions_trg - Error al generar el numerador
--   de remito: ORA-20001 &MSG ... APPS.XX_MTL_MATERIAL_TRANSAC_BI_TRG linea 183
-- Trae el codigo del trigger y de lo que llama, y el estado de secuencias /
-- auditoria / remitos de los numeradores 66 y 67 despues del cambio del 12/12.
-- Ejecutar con F5 en TOAD. Salida en ..\salidas\diag_error_trg_remito.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\INV\Oracle - Actualización de logo y letra de remitos\salidas\diag_error_trg_remito.txt"

PROMPT >>> 1. Codigo del trigger XX_MTL_MATERIAL_TRANSAC_BI_TRG
SELECT line, RTRIM(text, CHR(10)) texto
  FROM dba_source
 WHERE owner = 'APPS' AND name = 'XX_MTL_MATERIAL_TRANSAC_BI_TRG'
 ORDER BY line;

PROMPT >>> 2. Objetos que usa el trigger
SELECT referenced_owner, referenced_name, referenced_type
  FROM dba_dependencies
 WHERE owner = 'APPS' AND name = 'XX_MTL_MATERIAL_TRANSAC_BI_TRG'
 ORDER BY 1, 2;

PROMPT >>> 3. Codigo de los paquetes / funciones custom que usa el trigger
SELECT s.owner, s.name, s.type, s.line, RTRIM(s.text, CHR(10)) texto
  FROM dba_source s
 WHERE (s.owner, s.name) IN (SELECT d.referenced_owner, d.referenced_name
                               FROM dba_dependencies d
                              WHERE d.owner = 'APPS' AND d.name = 'XX_MTL_MATERIAL_TRANSAC_BI_TRG'
                                AND d.referenced_name LIKE 'XX%'
                                AND d.referenced_type IN ('PACKAGE','FUNCTION','PROCEDURE'))
   AND s.type IN ('PACKAGE BODY','FUNCTION','PROCEDURE')
 ORDER BY s.owner, s.name, s.type, s.line;

PROMPT >>> 4. Secuencias de documento 66 / 67
SELECT doc_sequence_id, name, type, db_sequence_name, audit_table_name, message_flag,
       initial_value, TO_CHAR(start_date,'DD/MM/YYYY') desde, TO_CHAR(end_date,'DD/MM/YYYY') hasta
  FROM fnd_document_sequences
 WHERE doc_sequence_id IN (66, 67);

SELECT sequence_owner, sequence_name, increment_by, cache_size, last_number
  FROM dba_sequences
 WHERE sequence_name IN ('FND_DOC_SEQ_66_S','FND_DOC_SEQ_67_S');

PROMPT >>> 5. Auditoria FND de las secuencias 66 / 67 (choques con valores ya usados)
SELECT doc_sequence_id, COUNT(*) filas, MIN(doc_sequence_value) min_val, MAX(doc_sequence_value) max_val,
       SUM(CASE WHEN doc_sequence_id = 66 AND doc_sequence_value >= 27593 THEN 1
                WHEN doc_sequence_id = 67 AND doc_sequence_value >= 8591 THEN 1 ELSE 0 END) ya_usados_desde_nuevo_inicio
  FROM fnd_doc_sequence_audit
 WHERE doc_sequence_id IN (66, 67)
 GROUP BY doc_sequence_id;

SELECT index_owner, index_name, column_name, column_position
  FROM dba_ind_columns
 WHERE table_name = 'FND_DOC_SEQUENCE_AUDIT'
 ORDER BY index_name, column_position;

PROMPT >>> 6. Indices de XX_INV_REMITOS_IMPRESOS (unicidad)
SELECT i.index_name, i.uniqueness, c.column_name, c.column_position
  FROM dba_indexes i, dba_ind_columns c
 WHERE c.index_owner = i.owner AND c.index_name = i.index_name
   AND i.table_owner = 'BOLINF' AND i.table_name = 'XX_INV_REMITOS_IMPRESOS'
 ORDER BY i.index_name, c.column_position;

PROMPT >>> 7. Remitos de 66 / 67 creados desde el cambio (12/12 09:00)
SELECT waybill_airbill, doc_sequence_id, status, numero_cai, TO_CHAR(creation_date,'DD/MM/YYYY HH24:MI') creado
  FROM bolinf.xx_inv_remitos_impresos
 WHERE doc_sequence_id IN (66, 67)
   AND creation_date >= TO_DATE('12/12/2026 09:00','DD/MM/YYYY HH24:MI')
 ORDER BY creation_date;

PROMPT >>> 8. Ya existen en remitos impresos los numeros que va a dar la secuencia?
SELECT waybill_airbill, doc_sequence_id, status, TO_CHAR(creation_date,'DD/MM/YYYY') creado
  FROM bolinf.xx_inv_remitos_impresos
 WHERE waybill_airbill IN ('R-0033-00027593','R-0033-00027594','R-0034-00008591','R-0034-00008592');

PROMPT ===== FIN =====
SPOOL OFF
