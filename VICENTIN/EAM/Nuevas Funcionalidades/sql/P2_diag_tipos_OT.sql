-- =====================================================================
-- P2_diag_tipos_OT.sql
-- EAM Vicentin - Diagnostico Tipos de Pedido de Trabajo (OT)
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
SPOOL "D:\soporte_ebs\VICENTIN\EAM\Nuevas Funcionalidades\salidas\P2_diag_tipos_OT.txt"

PROMPT >>> 1. Lookups de tipo de OT existentes
SELECT flt.lookup_type, flt.customization_level, fa.application_short_name app
  FROM fnd_lookup_types flt, fnd_application fa
 WHERE flt.application_id = fa.application_id
   AND flt.lookup_type LIKE '%WORK_ORDER_TYPE%';

PROMPT >>> 2. Valores del lookup (ESA)
SELECT flv.lookup_type, flv.lookup_code, flv.meaning, flv.enabled_flag,
       TO_CHAR(flv.start_date_active,'DD/MM/YYYY') desde,
       TO_CHAR(flv.end_date_active,'DD/MM/YYYY') hasta,
       flv.created_by
  FROM fnd_lookup_values flv
 WHERE flv.lookup_type LIKE '%WORK_ORDER_TYPE%'
   AND flv.language = 'ESA'
 ORDER BY flv.lookup_type, flv.meaning;

PROMPT >>> 3. OTs por organizacion y tipo (ultimos 12 meses)
SELECT mp.organization_code org, wdj.work_order_type cod_tipo,
       NVL(flv.meaning,'(sin tipo)') tipo, COUNT(*) total,
       SUM(CASE WHEN wdj.pm_schedule_id IS NOT NULL THEN 1 ELSE 0 END) de_pm,
       TO_CHAR(MAX(wdj.creation_date),'DD/MM/YYYY') ultima
  FROM wip_discrete_jobs wdj, mtl_parameters mp, fnd_lookup_values flv
 WHERE wdj.organization_id = mp.organization_id
   AND wdj.maintenance_object_source = 1
   AND wdj.creation_date >= ADD_MONTHS(SYSDATE,-12)
   AND flv.lookup_type(+) = 'WIP_EAM_WORK_ORDER_TYPE'
   AND flv.lookup_code(+) = wdj.work_order_type
   AND flv.language(+)    = 'ESA'
 GROUP BY mp.organization_code, wdj.work_order_type, flv.meaning
 ORDER BY 1, 4 DESC;

PROMPT >>> 4. Actividades con tipo de OT por defecto (asociaciones activas)
SELECT mp.organization_code org, meaa.work_order_type cod_tipo,
       NVL(flv.meaning,'(sin tipo)') tipo, COUNT(*) asociaciones
  FROM mtl_eam_asset_activities meaa, mtl_parameters mp, fnd_lookup_values flv
 WHERE meaa.organization_id = mp.organization_id
   AND NVL(meaa.end_date_active, SYSDATE+1) > SYSDATE
   AND flv.lookup_type(+) = 'WIP_EAM_WORK_ORDER_TYPE'
   AND flv.lookup_code(+) = meaa.work_order_type
   AND flv.language(+)    = 'ESA'
 GROUP BY mp.organization_code, meaa.work_order_type, flv.meaning
 ORDER BY 1, 4 DESC;

PROMPT ===== FIN =====
SPOOL OFF
