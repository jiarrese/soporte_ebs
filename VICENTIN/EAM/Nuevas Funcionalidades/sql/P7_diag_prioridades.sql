-- =====================================================================
-- P7_diag_prioridades.sql
-- EAM Vicentin - Diagnostico de prioridades (OT y ST)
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
SPOOL "D:\soporte_ebs\VICENTIN\EAM\Nuevas Funcionalidades\salidas\P7_diag_prioridades.txt"

PROMPT >>> 1. Lookups de prioridad EAM
SELECT flt.lookup_type, flt.customization_level, fa.application_short_name app
  FROM fnd_lookup_types flt, fnd_application fa
 WHERE flt.application_id = fa.application_id
   AND flt.lookup_type LIKE '%EAM%PRIORITY%';

PROMPT >>> 2. Valores (ESA)
SELECT flv.lookup_type, flv.lookup_code, flv.meaning, flv.enabled_flag,
       TO_CHAR(flv.start_date_active,'DD/MM/YYYY') desde,
       TO_CHAR(flv.end_date_active,'DD/MM/YYYY') hasta, flv.created_by
  FROM fnd_lookup_values flv
 WHERE flv.lookup_type LIKE '%EAM%PRIORITY%'
   AND flv.language = 'ESA'
 ORDER BY flv.lookup_type, flv.lookup_code;

PROMPT >>> 3. OTs por organizacion y prioridad (ult. 12 meses)
SELECT mp.organization_code org, wdj.priority cod_prioridad, COUNT(*) total,
       TO_CHAR(MAX(wdj.creation_date),'DD/MM/YYYY') ultima
  FROM wip_discrete_jobs wdj, mtl_parameters mp
 WHERE wdj.organization_id = mp.organization_id
   AND wdj.maintenance_object_source = 1
   AND wdj.creation_date >= ADD_MONTHS(SYSDATE,-12)
 GROUP BY mp.organization_code, wdj.priority
 ORDER BY 1, 2;

PROMPT >>> 4. Solicitudes por organizacion y prioridad (ult. 12 meses)
SELECT mp.organization_code org, wr.work_request_priority_id cod_prioridad, COUNT(*) total,
       TO_CHAR(MAX(wr.creation_date),'DD/MM/YYYY') ultima
  FROM wip_eam_work_requests wr, mtl_parameters mp
 WHERE wr.organization_id = mp.organization_id
   AND wr.creation_date >= ADD_MONTHS(SYSDATE,-12)
 GROUP BY mp.organization_code, wr.work_request_priority_id
 ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
