-- =====================================================================
-- Restaura la Direccion (ATTRIBUTE2) de los lotes 862818 y 862819
-- (ZARZA RODOLFO JULIAN - cta 111986 - BUYANOR UO, org 824)
-- a los valores que tenian antes del ajuste:
--     862818 -> 345372
--     862819 -> 333195
-- Ejecutar DESPUES de aplicar los recibos a la factura A-0013-00003871.
-- Las aplicaciones ya realizadas no se ven afectadas.
-- Ejecutar con F5 en TOAD. No requiere ingresar valores.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET LINESIZE 200
SET PAGESIZE 100
WHENEVER SQLERROR CONTINUE

PROMPT >>> 1. PRE - Direccion actual de los lotes (esperado 274446)
SELECT batch_id, name lote, attribute2 direccion
  FROM ar_batches_all
 WHERE org_id = 824 AND batch_id IN (7657402, 7657403);

PROMPT >>> 2. Restaurar Direccion original
UPDATE ar_batches_all
   SET attribute2 = '345372'
 WHERE org_id = 824 AND batch_id = 7657402 AND name = '862818' AND attribute2 = '274446';

UPDATE ar_batches_all
   SET attribute2 = '333195'
 WHERE org_id = 824 AND batch_id = 7657403 AND name = '862819' AND attribute2 = '274446';

COMMIT;

PROMPT >>> 3. POST - Direccion restaurada (esperado 862818=345372 / 862819=333195)
SELECT batch_id, name lote, attribute2 direccion
  FROM ar_batches_all
 WHERE org_id = 824 AND batch_id IN (7657402, 7657403);

PROMPT ===== FIN =====
