-- =====================================================================
-- PASO 3 - ROLLBACK (solo si hay que volver atras)
-- Restaura los flags desde BOLINF.BKP_RA_BATCH_SRC_20261203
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
SPOOL "D:\soporte_ebs\TPR\AR\ND 0002 manual update\salidas\paso3_rollback_origenes_ND_LRA.txt"

PROMPT >>> 1. Restauracion de flags desde backup
UPDATE ra_batch_sources_all bs
   SET (bs.auto_batch_numbering_flag,
        bs.auto_trx_numbering_flag,
        bs.last_update_date) =
       (SELECT b.auto_batch_numbering_flag,
               b.auto_trx_numbering_flag,
               b.last_update_date
          FROM bolinf.bkp_ra_batch_src_20261203 b
         WHERE b.batch_source_id = bs.batch_source_id
           AND b.org_id = bs.org_id)
 WHERE (bs.batch_source_id, bs.org_id) IN
       (SELECT b.batch_source_id, b.org_id FROM bolinf.bkp_ra_batch_src_20261203 b);

COMMIT;

PROMPT >>> 2. Verificacion
COLUMN name FORMAT A30
SELECT bs.batch_source_id, bs.name,
       bs.auto_batch_numbering_flag auto_lote,
       bs.auto_trx_numbering_flag   auto_trx
  FROM ra_batch_sources_all bs
 WHERE (bs.batch_source_id, bs.org_id) IN
       (SELECT b.batch_source_id, b.org_id FROM bolinf.bkp_ra_batch_src_20261203 b)
 ORDER BY bs.name;

PROMPT ===== FIN =====
SPOOL OFF
