-- =====================================================================
-- diag_numeradores_paso2.sql   (Vicentin - PAAA1I)   SOLO LECTURA
-- Paso 2: el remito entre plantas lo imprime XXINVRTO (XX INV Reimpresion
-- de Remitos), org 103, hoy con T-9999-000434xx. El form "XX Definicion de
-- Numeradores" guarda en BOLINF.XX_INV_DOCUMENT_ASSIGNS.
-- Vuelca numeradores, remitos emitidos por prefijo/CAI y sus secuencias.
-- Ejecutar con F5 en TOAD. Salida en ..\salidas\diag_numeradores_paso2.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 1000
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\INV\Oracle - Actualización de logo y letra de remitos\salidas\diag_numeradores_paso2.txt"

PROMPT >>> 1. Columnas de XX_INV_DOCUMENT_ASSIGNS
SELECT column_id, column_name, data_type, data_length
  FROM dba_tab_columns
 WHERE owner = 'BOLINF' AND table_name = 'XX_INV_DOCUMENT_ASSIGNS'
 ORDER BY column_id;

PROMPT >>> 2. Contenido completo de XX_INV_DOCUMENT_ASSIGNS (numeradores y su detalle)
SELECT * FROM bolinf.xx_inv_document_assigns;

PROMPT >>> 3. Remitos impresos desde 2019 por org / prefijo / secuencia / CAI
SELECT r.organization_id, ood.organization_code, ood.organization_name,
       SUBSTR(r.waybill_airbill,1,6) prefijo, r.doc_sequence_id, r.numero_cai,
       TO_CHAR(r.fecha_vto_cai,'DD/MM/YYYY') vto_cai, r.secondary_inventory_name subinv,
       COUNT(*) cant, TO_CHAR(MIN(r.creation_date),'DD/MM/YYYY') primero,
       TO_CHAR(MAX(r.creation_date),'DD/MM/YYYY') ultimo,
       MIN(r.waybill_airbill) nro_min, MAX(r.waybill_airbill) nro_max
  FROM bolinf.xx_inv_remitos_impresos r, org_organization_definitions ood
 WHERE ood.organization_id (+) = r.organization_id
   AND r.creation_date >= TO_DATE('01/01/2019','DD/MM/YYYY')
 GROUP BY r.organization_id, ood.organization_code, ood.organization_name,
          SUBSTR(r.waybill_airbill,1,6), r.doc_sequence_id, r.numero_cai, r.fecha_vto_cai,
          r.secondary_inventory_name
 ORDER BY MAX(r.creation_date) DESC;

PROMPT >>> 4. Secuencias usadas por esos remitos: categoria, asignacion y ultimo valor
SELECT s.doc_sequence_id, s.name secuencia, s.type, s.db_sequence_name,
       ds.last_number db_seq_last_number,
       (SELECT MAX(au.doc_sequence_value) FROM fnd_doc_sequence_audit au
         WHERE au.doc_sequence_id = s.doc_sequence_id) max_valor_auditado,
       a.application_id, a.category_code, a.set_of_books_id, a.method_code,
       TO_CHAR(a.start_date,'DD/MM/YYYY') asig_desde, TO_CHAR(a.end_date,'DD/MM/YYYY') asig_hasta,
       TO_CHAR(s.start_date,'DD/MM/YYYY') sec_desde, TO_CHAR(s.end_date,'DD/MM/YYYY') sec_hasta
  FROM fnd_document_sequences s, fnd_doc_sequence_assignments a, dba_sequences ds
 WHERE a.doc_sequence_id (+) = s.doc_sequence_id
   AND ds.sequence_name (+) = s.db_sequence_name
   AND s.doc_sequence_id IN (SELECT DISTINCT doc_sequence_id FROM bolinf.xx_inv_remitos_impresos
                              WHERE creation_date >= TO_DATE('01/01/2019','DD/MM/YYYY'))
 ORDER BY s.doc_sequence_id;

PROMPT >>> 5. Secuencias / categorias con 9999, 0033 o 0034 en el nombre
SELECT s.doc_sequence_id, s.name secuencia, s.type, s.db_sequence_name, ds.last_number,
       a.application_id, a.category_code, a.method_code,
       TO_CHAR(a.start_date,'DD/MM/YYYY') asig_desde, TO_CHAR(a.end_date,'DD/MM/YYYY') asig_hasta
  FROM fnd_document_sequences s, fnd_doc_sequence_assignments a, dba_sequences ds
 WHERE a.doc_sequence_id (+) = s.doc_sequence_id
   AND ds.sequence_name (+) = s.db_sequence_name
   AND (s.name LIKE '%9999%' OR s.name LIKE '%0033%' OR s.name LIKE '%0034%' OR s.name LIKE '%\_033%' ESCAPE '\' OR s.name LIKE '%\_034%' ESCAPE '\'
        OR a.category_code LIKE '%9999%' OR a.category_code LIKE '%0033%' OR a.category_code LIKE '%0034%'
        OR a.category_code LIKE '%\_033%' ESCAPE '\' OR a.category_code LIKE '%\_034%' ESCAPE '\')
 ORDER BY s.doc_sequence_id;

PROMPT >>> 6. Ultimos 40 remitos impresos de la org 103
SELECT * FROM (
SELECT r.waybill_airbill, r.organization_id, r.secondary_inventory_name, r.doc_sequence_id,
       r.numero_cai, TO_CHAR(r.fecha_vto_cai,'DD/MM/YYYY') vto_cai, r.source_table, r.status,
       r.request_id, TO_CHAR(r.creation_date,'DD/MM/YYYY HH24:MI') creado
  FROM bolinf.xx_inv_remitos_impresos r
 WHERE r.organization_id = 103
 ORDER BY r.creation_date DESC) WHERE ROWNUM <= 40;

PROMPT >>> 7. Historial de numeros de remito (ultimos 40)
SELECT * FROM (SELECT * FROM bolinf.xx_inv_historial_nro_remito ORDER BY creation_date DESC) WHERE ROWNUM <= 40;

PROMPT >>> 8. XX_INV_FIX_REMIT_NUMBER (primeras 50 filas)
SELECT * FROM bolinf.xx_inv_fix_remit_number WHERE ROWNUM <= 50;

PROMPT ===== FIN =====
SPOOL OFF
