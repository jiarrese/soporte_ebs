-- =====================================================================
-- P3_diag_estados_OT.sql  (v2 - sin nombres de columna de la TL)
-- EAM Vicentin - Diagnostico estados de usuario de Pedidos de Trabajo
-- Solo lectura. Correr con F5 en TOAD. Salida en carpeta salidas.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\EAM\Nuevas Funcionalidades\salidas\P3_diag_estados_OT.txt"

PROMPT >>> 0. Columnas de las tablas involucradas
SELECT table_name, column_name, data_type
  FROM all_tab_columns
 WHERE owner = 'EAM'
   AND table_name IN ('EAM_WO_STATUSES_B','EAM_WO_STATUSES_TL')
 ORDER BY table_name, column_id;

SELECT column_name
  FROM all_tab_columns
 WHERE owner = 'EAM'
   AND table_name = 'EAM_WORK_ORDER_DETAILS'
   AND column_name LIKE '%STATUS%';

PROMPT >>> 1. Estados de usuario definidos (B + TL en ESA)
SELECT b.*
  FROM eam_wo_statuses_b b
 ORDER BY b.status_id;

SELECT t.*
  FROM eam_wo_statuses_tl t
 WHERE t.language = 'ESA'
 ORDER BY t.status_id;

PROMPT >>> 2. Estados de sistema (WIP_JOB_STATUS)
SELECT lookup_code, meaning
  FROM mfg_lookups
 WHERE lookup_type = 'WIP_JOB_STATUS'
 ORDER BY lookup_code;

PROMPT >>> 3. OTs por organizacion y estado de usuario (ult. 12 meses)
SELECT mp.organization_code org, wdj.status_type cod_sist,
       ewod.user_defined_status_id status_id,
       COUNT(*) total, TO_CHAR(MAX(wdj.creation_date),'DD/MM/YYYY') ultima
  FROM wip_discrete_jobs wdj, eam_work_order_details ewod, mtl_parameters mp
 WHERE wdj.wip_entity_id    = ewod.wip_entity_id
   AND wdj.organization_id  = ewod.organization_id
   AND wdj.organization_id  = mp.organization_id
   AND wdj.maintenance_object_source = 1
   AND wdj.creation_date   >= ADD_MONTHS(SYSDATE,-12)
 GROUP BY mp.organization_code, wdj.status_type, ewod.user_defined_status_id
 ORDER BY 1, 2, 3;

PROMPT >>> 4. OTs abiertas (todas las fechas, sin Cerrado/Cancelado) por org y estado de usuario
SELECT mp.organization_code org, wdj.status_type cod_sist,
       ewod.user_defined_status_id status_id, COUNT(*) total
  FROM wip_discrete_jobs wdj, eam_work_order_details ewod, mtl_parameters mp
 WHERE wdj.wip_entity_id    = ewod.wip_entity_id
   AND wdj.organization_id  = ewod.organization_id
   AND wdj.organization_id  = mp.organization_id
   AND wdj.maintenance_object_source = 1
   AND wdj.status_type NOT IN (7, 12)
 GROUP BY mp.organization_code, wdj.status_type, ewod.user_defined_status_id
 ORDER BY 1, 2, 3;

PROMPT ===== FIN =====
SPOOL OFF
