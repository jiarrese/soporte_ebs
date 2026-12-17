-- =====================================================================
-- Vicentin - Diagnostico 2b (reemplaza bloques 04 y 10, mas lentos): pares NUEVO / USADO O REPARADO (orgs 103 PSL y 104 PAV)
-- Solo SELECT. Correr con F5 en TOAD.
-- Salida: D:\soporte_ebs\VICENTIN\INV\MIn Max\salidas\diag_reparaciones_pares_b.txt
-- Par = codigo cuya descripcion es igual a la del reparado sin el sufijo USADO O REPARADO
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

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
END;
/

SPOOL "D:\soporte_ebs\VICENTIN\INV\MIn Max\salidas\diag_reparaciones_pares_b.txt"

PROMPT >>> 04. Pares unicos - Min-Max y serie del codigo NUEVO vs REPARADO
WITH r AS (
  SELECT /*+ MATERIALIZE */ organization_id, inventory_item_id rep_id, segment1 rep_item, description rep_desc,
         serial_number_control_code rep_serie,
         TRIM(REGEXP_REPLACE(REGEXP_REPLACE(UPPER(description),'USADO O REPARADO[[:space:]]*$',''),'[[:space:]]+',' ')) base
    FROM mtl_system_items_b
   WHERE organization_id IN (103,104)
     AND UPPER(description) LIKE '%USADO O REPARADO%'),
n AS (
  SELECT /*+ MATERIALIZE */ organization_id, inventory_item_id new_id, segment1 new_item, inventory_planning_code new_plan,
         serial_number_control_code new_serie,
         TRIM(REGEXP_REPLACE(UPPER(description),'[[:space:]]+',' ')) base
    FROM mtl_system_items_b
   WHERE organization_id IN (103,104)
     AND UPPER(description) NOT LIKE '%USADO%'
     AND UPPER(description) NOT LIKE '%REPARAD%'),
u AS (
  SELECT /*+ MATERIALIZE */ organization_id, base FROM n GROUP BY organization_id, base HAVING COUNT(*) = 1),
p AS (
  SELECT /*+ MATERIALIZE USE_HASH(r n u) */ r.organization_id, r.rep_id, r.rep_item, r.rep_desc, r.rep_serie,
         n.new_id, n.new_item, n.new_plan, n.new_serie
    FROM r, n, u
   WHERE n.organization_id = r.organization_id
     AND n.base = r.base
     AND u.organization_id = n.organization_id
     AND u.base = n.base),
s AS (
  SELECT /*+ MATERIALIZE */ organization_id, inventory_item_id, COUNT(*) subs, SUM(NVL(min_minmax_quantity,0)) min_total
    FROM mtl_item_sub_inventories
   WHERE organization_id IN (103,104)
     AND inventory_planning_code = 2
   GROUP BY organization_id, inventory_item_id)
SELECT /*+ USE_HASH(p sn sr) */ p.organization_id,
       COUNT(*) pares,
       SUM(DECODE(p.new_plan,2,1,0)) nuevo_minmax_org,
       SUM(CASE WHEN sn.subs > 0 THEN 1 ELSE 0 END) nuevo_minmax_sub,
       SUM(CASE WHEN sr.subs > 0 THEN 1 ELSE 0 END) rep_minmax_sub,
       SUM(DECODE(p.new_serie,1,0,1)) nuevo_con_serie,
       SUM(DECODE(p.rep_serie,1,0,1)) rep_con_serie,
       SUM(CASE WHEN NVL(p.new_serie,1) <> NVL(p.rep_serie,1) THEN 1 ELSE 0 END) serie_distinta
  FROM p, s sn, s sr
 WHERE sn.organization_id (+) = p.organization_id
   AND sn.inventory_item_id (+) = p.new_id
   AND sr.organization_id (+) = p.organization_id
   AND sr.inventory_item_id (+) = p.rep_id
 GROUP BY p.organization_id
 ORDER BY p.organization_id;

PROMPT >>> 05. Existencias de codigos USADO O REPARADO por subinventario
SELECT moq.organization_id,
       moq.subinventory_code,
       COUNT(DISTINCT moq.inventory_item_id) items,
       SUM(moq.primary_transaction_quantity) cantidad
  FROM mtl_onhand_quantities_detail moq,
       mtl_system_items_b msib
 WHERE msib.organization_id = moq.organization_id
   AND msib.inventory_item_id = moq.inventory_item_id
   AND moq.organization_id IN (103,104)
   AND UPPER(msib.description) LIKE '%USADO O REPARADO%'
 GROUP BY moq.organization_id, moq.subinventory_code
 ORDER BY moq.organization_id, items DESC;

PROMPT >>> 06. Existencias en REPARA PTO / REPARA RIC / PROVEEDOR / DEVOLUCION por tipo de codigo
SELECT moq.organization_id,
       moq.subinventory_code,
       CASE WHEN UPPER(msib.description) LIKE '%USADO O REPARADO%' THEN 'REPARADO' ELSE 'NUEVO/OTRO' END tipo,
       COUNT(DISTINCT moq.inventory_item_id) items,
       SUM(moq.primary_transaction_quantity) cantidad,
       TO_CHAR(MIN(moq.date_received),'DD/MM/YYYY') recibido_min,
       TO_CHAR(MAX(moq.date_received),'DD/MM/YYYY') recibido_max
  FROM mtl_onhand_quantities_detail moq,
       mtl_system_items_b msib
 WHERE msib.organization_id = moq.organization_id
   AND msib.inventory_item_id = moq.inventory_item_id
   AND moq.organization_id = 103
   AND moq.subinventory_code IN ('REPARA PTO','REPARA RIC','PROVEEDOR','DEVOLUCION')
 GROUP BY moq.organization_id, moq.subinventory_code,
       CASE WHEN UPPER(msib.description) LIKE '%USADO O REPARADO%' THEN 'REPARADO' ELSE 'NUEVO/OTRO' END
 ORDER BY 2,3;

PROMPT >>> 07. Transacciones ultimos 24 meses que entran o salen de REPARA PTO / REPARA RIC / PROVEEDOR
SELECT mmt.organization_id,
       mtt.transaction_type_name,
       CASE WHEN UPPER(msib.description) LIKE '%USADO O REPARADO%' THEN 'REPARADO' ELSE 'NUEVO/OTRO' END tipo,
       mmt.subinventory_code,
       mmt.transfer_subinventory,
       COUNT(*) cant,
       SUM(mmt.primary_quantity) cantidad
  FROM mtl_material_transactions mmt,
       mtl_transaction_types mtt,
       mtl_system_items_b msib
 WHERE mtt.transaction_type_id = mmt.transaction_type_id
   AND msib.organization_id = mmt.organization_id
   AND msib.inventory_item_id = mmt.inventory_item_id
   AND mmt.organization_id = 103
   AND mmt.transaction_date > ADD_MONTHS(SYSDATE,-24)
   AND (mmt.subinventory_code IN ('REPARA PTO','REPARA RIC','PROVEEDOR')
        OR mmt.transfer_subinventory IN ('REPARA PTO','REPARA RIC','PROVEEDOR'))
 GROUP BY mmt.organization_id, mtt.transaction_type_name,
       CASE WHEN UPPER(msib.description) LIKE '%USADO O REPARADO%' THEN 'REPARADO' ELSE 'NUEVO/OTRO' END,
       mmt.subinventory_code, mmt.transfer_subinventory
 ORDER BY cant DESC;

PROMPT >>> 08. Transacciones ultimos 12 meses de codigos USADO O REPARADO por tipo
SELECT mmt.organization_id,
       mtt.transaction_type_name,
       COUNT(*) cant,
       COUNT(DISTINCT mmt.inventory_item_id) items,
       SUM(mmt.primary_quantity) cantidad,
       ROUND(SUM(mmt.primary_quantity * NVL(mmt.actual_cost,0))) valor
  FROM mtl_material_transactions mmt,
       mtl_transaction_types mtt,
       mtl_system_items_b msib
 WHERE mtt.transaction_type_id = mmt.transaction_type_id
   AND msib.organization_id = mmt.organization_id
   AND msib.inventory_item_id = mmt.inventory_item_id
   AND mmt.organization_id IN (103,104)
   AND mmt.transaction_date > ADD_MONTHS(SYSDATE,-12)
   AND UPPER(msib.description) LIKE '%USADO O REPARADO%'
 GROUP BY mmt.organization_id, mtt.transaction_type_name
 ORDER BY mmt.organization_id, cant DESC;

PROMPT >>> 09. Suministro abierto (OC sin recibir) de codigos USADO O REPARADO por subinventario destino
SELECT pda.destination_organization_id org,
       pda.destination_type_code,
       pda.destination_subinventory,
       COUNT(DISTINCT pla.item_id) items,
       COUNT(*) distribuciones,
       SUM(pda.quantity_ordered - NVL(pda.quantity_delivered,0) - NVL(pda.quantity_cancelled,0)) pendiente
  FROM po_distributions_all pda,
       po_line_locations_all pll,
       po_lines_all pla,
       mtl_system_items_b msib
 WHERE pll.line_location_id = pda.line_location_id
   AND pla.po_line_id = pll.po_line_id
   AND msib.organization_id = pda.destination_organization_id
   AND msib.inventory_item_id = pla.item_id
   AND pda.destination_organization_id IN (103,104)
   AND UPPER(msib.description) LIKE '%USADO O REPARADO%'
   AND NVL(pll.closed_code,'OPEN') NOT IN ('CLOSED','FINALLY CLOSED','CLOSED FOR RECEIVING')
   AND NVL(pll.cancel_flag,'N') = 'N'
   AND pda.quantity_ordered - NVL(pda.quantity_delivered,0) - NVL(pda.quantity_cancelled,0) > 0
 GROUP BY pda.destination_organization_id, pda.destination_type_code, pda.destination_subinventory
 ORDER BY 1, distribuciones DESC;

PROMPT >>> 10. Detalle pares unicos con solicitudes de reparacion en 12 meses (top 300)
WITH r AS (
  SELECT /*+ MATERIALIZE */ organization_id, inventory_item_id rep_id, segment1 rep_item, description rep_desc,
         serial_number_control_code rep_serie,
         TRIM(REGEXP_REPLACE(REGEXP_REPLACE(UPPER(description),'USADO O REPARADO[[:space:]]*$',''),'[[:space:]]+',' ')) base
    FROM mtl_system_items_b
   WHERE organization_id IN (103,104)
     AND UPPER(description) LIKE '%USADO O REPARADO%'),
n AS (
  SELECT /*+ MATERIALIZE */ organization_id, inventory_item_id new_id, segment1 new_item, inventory_planning_code new_plan,
         serial_number_control_code new_serie,
         TRIM(REGEXP_REPLACE(UPPER(description),'[[:space:]]+',' ')) base
    FROM mtl_system_items_b
   WHERE organization_id IN (103,104)
     AND UPPER(description) NOT LIKE '%USADO%'
     AND UPPER(description) NOT LIKE '%REPARAD%'),
u AS (
  SELECT /*+ MATERIALIZE */ organization_id, base FROM n GROUP BY organization_id, base HAVING COUNT(*) = 1),
p AS (
  SELECT /*+ MATERIALIZE USE_HASH(r n u) */ r.organization_id, r.rep_id, r.rep_item, r.rep_desc, r.rep_serie,
         n.new_id, n.new_item, n.new_plan, n.new_serie
    FROM r, n, u
   WHERE n.organization_id = r.organization_id
     AND n.base = r.base
     AND u.organization_id = n.organization_id
     AND u.base = n.base),
s AS (
  SELECT /*+ MATERIALIZE */ organization_id, inventory_item_id, COUNT(*) subs, SUM(NVL(min_minmax_quantity,0)) min_total
    FROM mtl_item_sub_inventories
   WHERE organization_id IN (103,104)
     AND inventory_planning_code = 2
   GROUP BY organization_id, inventory_item_id),
q AS (
  SELECT /*+ MATERIALIZE */ prl.destination_organization_id organization_id, prl.item_id, COUNT(*) reqs, SUM(prl.quantity) cant_req
    FROM po_requisition_lines_all prl
   WHERE prl.destination_organization_id IN (103,104)
     AND prl.creation_date > ADD_MONTHS(SYSDATE,-12)
     AND NVL(prl.cancel_flag,'N') = 'N'
     AND prl.item_id IN (SELECT rep_id FROM p UNION ALL SELECT new_id FROM p)
   GROUP BY prl.destination_organization_id, prl.item_id),
oh AS (
  SELECT /*+ MATERIALIZE */ organization_id, inventory_item_id, SUM(primary_transaction_quantity) qty
    FROM mtl_onhand_quantities_detail
   WHERE organization_id IN (103,104)
     AND inventory_item_id IN (SELECT rep_id FROM p UNION ALL SELECT new_id FROM p)
   GROUP BY organization_id, inventory_item_id)
SELECT * FROM (
SELECT /*+ USE_HASH(p q qn ohn ohr sn) */ p.organization_id org,
       p.new_item,
       p.new_plan,
       NVL(sn.subs,0) new_subs_minmax,
       NVL(sn.min_total,0) new_min_total,
       NVL(ohn.qty,0) new_stock,
       NVL(qn.reqs,0) new_reqs_12m,
       p.rep_item,
       p.rep_serie,
       NVL(ohr.qty,0) rep_stock,
       q.reqs rep_reqs_12m,
       q.cant_req rep_cant_12m,
       SUBSTR(p.rep_desc,1,90) rep_desc
  FROM p, q, q qn, oh ohn, oh ohr, s sn
 WHERE q.organization_id = p.organization_id
   AND q.item_id = p.rep_id
   AND qn.organization_id (+) = p.organization_id
   AND qn.item_id (+) = p.new_id
   AND ohn.organization_id (+) = p.organization_id
   AND ohn.inventory_item_id (+) = p.new_id
   AND ohr.organization_id (+) = p.organization_id
   AND ohr.inventory_item_id (+) = p.rep_id
   AND sn.organization_id (+) = p.organization_id
   AND sn.inventory_item_id (+) = p.new_id
 ORDER BY q.reqs DESC)
 WHERE ROWNUM <= 300;

PROMPT ===== FIN =====
SPOOL OFF
