/* ============================================================
   TUNING: Reporte saldo AP / vencimientos (bolinf query adjunta)
   Cliente: PAAA1I - Vicentin/Fraccionadora
   Fecha: 28/07/2026
   Autor: BOLINF - patch performance
   Objetivo:
     - Rama 1: eliminar filtrado post-acceso sobre 238k filas de
       AR_CASH_RECEIPTS_ALL agregando índice que soporte ATTRIBUTE6
       (join real con XX_RA_CUSTOMERS_BILL_TO.OREF_ADD)
     - Rama 2: eliminar FULL TABLE SCAN sobre AR_BATCHES_ALL (25k filas)
       agregando índice sobre ATTRIBUTE1 (join con customer_id)
   Tablespace: INTFX
   ============================================================ */

-- ==========================================================
-- 1) BACKUP de metadata de índices existentes (rollback ref)
-- ==========================================================
CREATE TABLE bolinf.bkp_idx_ddl_20260728 AS
SELECT DBMS_METADATA.GET_DDL('INDEX', index_name, owner) AS ddl_text,
       index_name,
       table_owner,
       table_name,
       SYSDATE AS fecha_backup
  FROM dba_indexes
 WHERE (table_owner = 'AR' AND table_name = 'AR_CASH_RECEIPTS_ALL')
    OR (table_owner = 'AR' AND table_name = 'AR_BATCHES_ALL');

-- Verificar backup
SELECT index_name, table_name FROM bolinf.bkp_idx_ddl_20260728;

-- ==========================================================
-- 2) PRE-VALIDACION: costo actual (correr explain plan del query
--    original ANTES de crear los índices, guardar para comparar)
-- ==========================================================
-- EXPLAIN PLAN SET STATEMENT_ID = 'PRE_TUNING_20260728' FOR
-- <pegar query original acá>
-- SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL,'PRE_TUNING_20260728','ALL'));

-- ==========================================================
-- 3) INDICE NUEVO - Rama 1: AR_CASH_RECEIPTS_ALL
--    Soporta: cheq.attribute6 = CLI.OREF_ADD (equality, alta selectividad)
--             cheq.pay_from_customer IS NULL (filtro)
--             org_id (filtro adicional heredado del contexto MOAC)
--    Orden de columnas: equality selectiva primero
-- ==========================================================
CREATE INDEX bolinf.xx_ar_cash_receipts_n17
    ON ar.ar_cash_receipts_all (attribute6, pay_from_customer, org_id)
    TABLESPACE intfx
    PARALLEL 4
    ONLINE;

ALTER INDEX bolinf.xx_ar_cash_receipts_n17 NOPARALLEL;

-- ==========================================================
-- 4) INDICE NUEVO - Rama 2: AR_BATCHES_ALL
--    Soporta: rec.attribute1 = CLI.customer_id (join, elimina FULL SCAN)
-- ==========================================================
CREATE INDEX bolinf.xx_ar_batches_attr1_n1
    ON ar.ar_batches_all (attribute1)
    TABLESPACE intfx
    PARALLEL 4
    ONLINE;

ALTER INDEX bolinf.xx_ar_batches_attr1_n1 NOPARALLEL;

-- ==========================================================
-- 5) ESTADISTICAS - obligatorio tras crear índices en tablas
--    grandes/compartidas por otros módulos
-- ==========================================================
BEGIN
  DBMS_STATS.GATHER_INDEX_STATS(ownname   => 'BOLINF', indname   => 'XX_AR_CASH_RECEIPTS_N17', estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE, degree    => 4);
  DBMS_STATS.GATHER_INDEX_STATS(ownname   => 'BOLINF',indname   => 'XX_AR_BATCHES_ATTR1_N1', estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,  degree    => 4);
END;
/

-- ==========================================================
-- 6) POST-VALIDACION: re-correr el mismo query, comparar plan
--    y tiempo de ejecución real
-- ==========================================================
-- EXPLAIN PLAN SET STATEMENT_ID = 'POST_TUNING_20260728' FOR
-- <pegar query original acá>
-- SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL,'POST_TUNING_20260728','ALL'));

-- Confirmar que N17 aparece en el plan reemplazando el filtro
-- por rowid en rama 1, y que ya no hay FULL TABLE SCAN sobre
-- AR_BATCHES_ALL en rama 2.

-- ==========================================================
-- 7) ROLLBACK (si algo sale mal o no mejora)
-- ==========================================================
-- DROP INDEX bolinf.xx_ar_cash_receipts_n17;
-- DROP INDEX bolinf.xx_ar_batches_attr1_n1;