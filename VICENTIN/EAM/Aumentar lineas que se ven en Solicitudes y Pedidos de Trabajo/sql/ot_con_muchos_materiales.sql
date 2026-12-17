-- =====================================================================
-- OTs EAM con muchas lineas de materiales (para probar Records Displayed)
-- Solo lectura. Correr en TEST (TAAA1I) con F5 en TOAD.
-- Salida: ..\salidas\ot_con_muchos_materiales.txt
-- INV = articulos de inventario (stockeables) / DIR = articulos directos
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
COLUMN org FORMAT A6
COLUMN ot FORMAT A20
COLUMN estado FORMAT A25

SPOOL "D:\soporte_ebs\VICENTIN\EAM\Aumentar lineas que se ven en Solicitudes y Pedidos de Trabajo\salidas\ot_con_muchos_materiales.txt"

PROMPT >>> 1. Top 15 OTs por cantidad de articulos de INVENTARIO
SELECT * FROM (
  SELECT mp.organization_code org, we.wip_entity_name ot, ml.meaning estado,
         TO_CHAR(wdj.creation_date,'DD/MM/YYYY') creada,
         SUM(DECODE(l.tipo,'INV',1,0)) inv,
         SUM(DECODE(l.tipo,'DIR',1,0)) dir
    FROM (SELECT wro.wip_entity_id, wro.organization_id,
                 DECODE(msi.stock_enabled_flag,'Y','INV','DIR') tipo
            FROM wip_requirement_operations wro
            JOIN mtl_system_items_b msi
              ON msi.inventory_item_id = wro.inventory_item_id
             AND msi.organization_id   = wro.organization_id
          UNION ALL
          SELECT wedi.wip_entity_id, wedi.organization_id, 'DIR'
            FROM wip_eam_direct_items wedi) l
    JOIN wip_entities we      ON we.wip_entity_id = l.wip_entity_id
    JOIN wip_discrete_jobs wdj ON wdj.wip_entity_id = l.wip_entity_id
    JOIN mtl_parameters mp    ON mp.organization_id = l.organization_id
    LEFT JOIN mfg_lookups ml  ON ml.lookup_type = 'WIP_JOB_STATUS'
                             AND ml.lookup_code = wdj.status_type
   WHERE we.entity_type IN (6,7)
     AND mp.eam_enabled_flag = 'Y'
   GROUP BY mp.organization_code, we.wip_entity_name, ml.meaning, wdj.creation_date
   ORDER BY inv DESC, wdj.creation_date DESC)
 WHERE ROWNUM <= 15;

PROMPT >>> 2. Top 15 OTs por cantidad de articulos DIRECTOS
SELECT * FROM (
  SELECT mp.organization_code org, we.wip_entity_name ot, ml.meaning estado,
         TO_CHAR(wdj.creation_date,'DD/MM/YYYY') creada,
         SUM(DECODE(l.tipo,'INV',1,0)) inv,
         SUM(DECODE(l.tipo,'DIR',1,0)) dir
    FROM (SELECT wro.wip_entity_id, wro.organization_id,
                 DECODE(msi.stock_enabled_flag,'Y','INV','DIR') tipo
            FROM wip_requirement_operations wro
            JOIN mtl_system_items_b msi
              ON msi.inventory_item_id = wro.inventory_item_id
             AND msi.organization_id   = wro.organization_id
          UNION ALL
          SELECT wedi.wip_entity_id, wedi.organization_id, 'DIR'
            FROM wip_eam_direct_items wedi) l
    JOIN wip_entities we      ON we.wip_entity_id = l.wip_entity_id
    JOIN wip_discrete_jobs wdj ON wdj.wip_entity_id = l.wip_entity_id
    JOIN mtl_parameters mp    ON mp.organization_id = l.organization_id
    LEFT JOIN mfg_lookups ml  ON ml.lookup_type = 'WIP_JOB_STATUS'
                             AND ml.lookup_code = wdj.status_type
   WHERE we.entity_type IN (6,7)
     AND mp.eam_enabled_flag = 'Y'
   GROUP BY mp.organization_code, we.wip_entity_name, ml.meaning, wdj.creation_date
   ORDER BY dir DESC, wdj.creation_date DESC)
 WHERE ROWNUM <= 15;

PROMPT ===== FIN =====
SPOOL OFF
