-- =====================================================================
-- PASO 1 de 3 - DIAGNOSTICO (solo lectura)
-- Origenes de transaccion manuales RIOARRIBA UO (ORG_ID 1749)
-- Objetivo: ver flags de numeracion automatica de lotes / transacciones
-- Orden: paso1 (diagnostico) -> paso2 (update) -> [paso3 rollback si hace falta]
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 250
SET PAGESIZE 500
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\AR\ND 0002 manual update\salidas\paso1_diagnostico_origenes_ND_LRA.txt"

PROMPT >>> 1. Todos los origenes MANUALES de ORG_ID 1749 (RIOARRIBA UO)
COLUMN name FORMAT A30
COLUMN description FORMAT A35
SELECT bs.batch_source_id,
       bs.name,
       bs.description,
       bs.status,
       bs.auto_batch_numbering_flag  auto_lote,
       bs.auto_trx_numbering_flag    auto_trx,
       bs.copy_doc_number_flag       copia_doc,
       bs.last_batch_num,
       TO_CHAR(bs.start_date,'DD/MM/YYYY') desde,
       TO_CHAR(bs.end_date,'DD/MM/YYYY')   hasta
  FROM ra_batch_sources_all bs
 WHERE bs.org_id = 1749
   AND bs.batch_source_type = 'INV'
 ORDER BY bs.name;

PROMPT >>> 2. Origenes a modificar (ND ...0002... MAN con algun flag en Y)
SELECT bs.batch_source_id,
       bs.name,
       bs.auto_batch_numbering_flag  auto_lote,
       bs.auto_trx_numbering_flag    auto_trx
  FROM ra_batch_sources_all bs
 WHERE bs.org_id = 1749
   AND bs.batch_source_type = 'INV'
   AND bs.name LIKE 'ND%0002%MAN%'
   AND (bs.auto_batch_numbering_flag = 'Y' OR bs.auto_trx_numbering_flag = 'Y')
 ORDER BY bs.name;

PROMPT >>> 3. Transacciones ya existentes con esos origenes
COLUMN trx_number FORMAT A20
SELECT bs.name,
       t.customer_trx_id,
       t.trx_number,
       TO_CHAR(t.trx_date,'DD/MM/YYYY') trx_date,
       t.complete_flag
  FROM ra_customer_trx_all  t,
       ra_batch_sources_all bs
 WHERE bs.batch_source_id = t.batch_source_id
   AND bs.org_id = t.org_id
   AND bs.org_id = 1749
   AND bs.batch_source_type = 'INV'
   AND bs.name LIKE 'ND%0002%MAN%'
 ORDER BY bs.name, t.trx_number;

PROMPT >>> 4. Secuencias de numeracion automatica asociadas (RA_TRX_NUMBER_<id>_1749_S)
COLUMN sequence_name FORMAT A40
SELECT s.sequence_owner, s.sequence_name, s.last_number
  FROM all_sequences s
 WHERE s.sequence_name IN (SELECT 'RA_TRX_NUMBER_' || bs.batch_source_id || '_1749_S'
                             FROM ra_batch_sources_all bs
                            WHERE bs.org_id = 1749
                              AND bs.batch_source_type = 'INV'
                              AND bs.name LIKE 'ND%0002%MAN%');

PROMPT ===== FIN =====
SPOOL OFF
