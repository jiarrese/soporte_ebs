-- =====================================================================
-- P2b_diag_origen_tipo_OT_PM.sql
-- EAM Vicentin - De donde toman el Tipo de OT las OTs generadas por PM
-- Solo lectura. Correr con F5 en TOAD. Salida en carpeta salidas.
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
SPOOL "D:\soporte_ebs\VICENTIN\EAM\Nuevas Funcionalidades\salidas\P2b_diag_origen_tipo_OT_PM.txt"

PROMPT >>> 1. Tablas EAM/WIP/INV con columna de tipo de OT
SELECT owner, table_name, column_name
  FROM all_tab_columns
 WHERE owner IN ('EAM','WIP','INV')
   AND column_name LIKE '%WORK_ORDER_TYPE%'
   AND table_name NOT LIKE '%INTERFACE%'
 ORDER BY 1, 2;

PROMPT >>> 2. OTs de PM (ult. 12 meses) por organizacion, actividad y tipo
SELECT mp.organization_code org, msi.segment1 actividad, wdj.work_order_type cod_tipo,
       COUNT(*) total, TO_CHAR(MAX(wdj.creation_date),'DD/MM/YYYY') ultima
  FROM wip_discrete_jobs wdj, mtl_parameters mp, mtl_system_items_b msi
 WHERE wdj.organization_id   = mp.organization_id
   AND wdj.pm_schedule_id    IS NOT NULL
   AND wdj.maintenance_object_source = 1
   AND wdj.creation_date    >= ADD_MONTHS(SYSDATE,-12)
   AND msi.inventory_item_id(+) = wdj.primary_item_id
   AND msi.organization_id(+)   = wdj.organization_id
 GROUP BY mp.organization_code, msi.segment1, wdj.work_order_type
 ORDER BY 1, 3, 4 DESC;

PROMPT ===== FIN =====
SPOOL OFF
