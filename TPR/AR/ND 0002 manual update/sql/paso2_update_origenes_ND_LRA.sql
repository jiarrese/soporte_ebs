-- =====================================================================
-- PASO 2 de 3 - UPDATE
-- Destilda "Numeracion Automatica Lotes" y "Numeracion Automatica
-- Transacciones" en los origenes manuales ND punto de venta 0002
-- (A y B) de RIOARRIBA UO (ORG_ID 1749). Pedido TPR / OK Nora.
-- Correr DESPUES de revisar la salida del paso1.
-- Backup: BOLINF.BKP_RA_BATCH_SRC_20261203
-- Control: si no actualiza exactamente 2 filas hace ROLLBACK.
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
SET SERVEROUTPUT ON
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\AR\ND 0002 manual update\salidas\paso2_update_origenes_ND_LRA.txt"

PROMPT >>> 1. Backup en BOLINF
CREATE TABLE bolinf.bkp_ra_batch_src_20261203 AS
SELECT *
  FROM ra_batch_sources_all bs
 WHERE bs.org_id = 1749
   AND bs.batch_source_type = 'INV'
   AND bs.name LIKE 'ND%0002%MAN%';

SELECT COUNT(*) filas_backup FROM bolinf.bkp_ra_batch_src_20261203;

PROMPT >>> 2. PRE - estado actual
COLUMN name FORMAT A30
SELECT bs.batch_source_id, bs.name,
       bs.auto_batch_numbering_flag auto_lote,
       bs.auto_trx_numbering_flag   auto_trx,
       TO_CHAR(bs.last_update_date,'DD/MM/YYYY HH24:MI') last_upd
  FROM ra_batch_sources_all bs
 WHERE bs.org_id = 1749
   AND bs.batch_source_type = 'INV'
   AND bs.name LIKE 'ND%0002%MAN%'
 ORDER BY bs.name;

PROMPT >>> 3. UPDATE (commit solo si son 2 filas)
DECLARE
  l_rows NUMBER;
BEGIN
  UPDATE ra_batch_sources_all bs
     SET bs.auto_batch_numbering_flag = 'N',
         bs.auto_trx_numbering_flag   = 'N',
         bs.last_update_date          = SYSDATE
   WHERE bs.org_id = 1749
     AND bs.batch_source_type = 'INV'
     AND bs.name LIKE 'ND%0002%MAN%'
     AND (bs.auto_batch_numbering_flag = 'Y' OR bs.auto_trx_numbering_flag = 'Y');

  l_rows := SQL%ROWCOUNT;

  IF l_rows = 2 THEN
    COMMIT;
    DBMS_OUTPUT.put_line('OK - filas actualizadas: ' || l_rows || ' - COMMIT');
  ELSE
    ROLLBACK;
    DBMS_OUTPUT.put_line('ATENCION - filas: ' || l_rows || ' (se esperaban 2) - ROLLBACK, no se modifico nada');
  END IF;
END;
/

PROMPT >>> 4. POST - estado final (esperado auto_lote = N y auto_trx = N)
SELECT bs.batch_source_id, bs.name,
       bs.auto_batch_numbering_flag auto_lote,
       bs.auto_trx_numbering_flag   auto_trx,
       TO_CHAR(bs.last_update_date,'DD/MM/YYYY HH24:MI') last_upd
  FROM ra_batch_sources_all bs
 WHERE bs.org_id = 1749
   AND bs.batch_source_type = 'INV'
   AND bs.name LIKE 'ND%0002%MAN%'
 ORDER BY bs.name;

PROMPT ===== FIN =====
SPOOL OFF
