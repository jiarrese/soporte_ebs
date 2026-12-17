-- =====================================================================
-- P1b_diag_estados_tipos_ST.sql
-- EAM Vicentin - Diagnostico estados y tipos de Solicitud de Trabajo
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
SPOOL "D:\soporte_ebs\VICENTIN\EAM\Nuevas Funcionalidades\salidas\P1b_diag_estados_tipos_ST.txt"

PROMPT >>> 1. Valores de los lookups (seeded vs agregados)
SELECT flv.lookup_type, flv.lookup_code, flv.meaning, flv.enabled_flag,
       TO_CHAR(flv.start_date_active,'DD/MM/YYYY') desde,
       TO_CHAR(flv.end_date_active,'DD/MM/YYYY') hasta,
       flv.created_by, flv.last_updated_by,
       TO_CHAR(flv.last_update_date,'DD/MM/YYYY') ult_act
  FROM fnd_lookup_values flv
 WHERE flv.lookup_type IN ('WIP_EAM_WORK_REQ_STATUS','WIP_EAM_WORK_REQ_TYPE')
   AND flv.language = USERENV('LANG')
 ORDER BY flv.lookup_type, TO_NUMBER(flv.lookup_code);

PROMPT >>> 2. Solicitudes por organizacion y estado (todas)
SELECT mp.organization_code org, wr.work_request_status_id cod_estado,
       NVL(flv.meaning,'??') estado, COUNT(*) total,
       SUM(CASE WHEN wr.wip_entity_id IS NULL THEN 1 ELSE 0 END) sin_ot,
       TO_CHAR(MIN(wr.creation_date),'DD/MM/YYYY') primera,
       TO_CHAR(MAX(wr.creation_date),'DD/MM/YYYY') ultima
  FROM wip_eam_work_requests wr, mtl_parameters mp, fnd_lookup_values flv
 WHERE wr.organization_id = mp.organization_id
   AND flv.lookup_type(+) = 'WIP_EAM_WORK_REQ_STATUS'
   AND flv.lookup_code(+) = TO_CHAR(wr.work_request_status_id)
   AND flv.language(+)    = USERENV('LANG')
 GROUP BY mp.organization_code, wr.work_request_status_id, flv.meaning
 ORDER BY 1, 2;

PROMPT >>> 3. Solicitudes por organizacion y tipo (ultimos 12 meses)
SELECT mp.organization_code org, wr.work_request_type_id cod_tipo,
       NVL(flv.meaning,'(sin tipo)') tipo, COUNT(*) total,
       TO_CHAR(MAX(wr.creation_date),'DD/MM/YYYY') ultima
  FROM wip_eam_work_requests wr, mtl_parameters mp, fnd_lookup_values flv
 WHERE wr.organization_id = mp.organization_id
   AND wr.creation_date  >= ADD_MONTHS(SYSDATE,-12)
   AND flv.lookup_type(+) = 'WIP_EAM_WORK_REQ_TYPE'
   AND flv.lookup_code(+) = TO_CHAR(wr.work_request_type_id)
   AND flv.language(+)    = USERENV('LANG')
 GROUP BY mp.organization_code, wr.work_request_type_id, flv.meaning
 ORDER BY 1, 2;

PROMPT >>> 4. Parametros eAM de solicitudes por organizacion
SELECT mp.organization_code org, ep.work_request_auto_approve auto_aprob,
       ep.material_issue_by_mo solic_emision_mat
  FROM wip_eam_parameters ep, mtl_parameters mp
 WHERE ep.organization_id = mp.organization_id
 ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
