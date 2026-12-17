-- =====================================================================
-- P3b_diag_conc_cierre.sql
-- EAM Vicentin - Donde esta el concurrente de cierre de OTs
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
SPOOL "D:\soporte_ebs\VICENTIN\EAM\Nuevas Funcionalidades\salidas\P3b_diag_conc_cierre.txt"

PROMPT >>> 1. Concurrentes de cierre de trabajos / pedidos de trabajo
SELECT fcp.concurrent_program_id, fcp.concurrent_program_name corto,
       fcpt.user_concurrent_program_name nombre, fa.application_short_name app,
       fcp.enabled_flag
  FROM fnd_concurrent_programs fcp, fnd_concurrent_programs_tl fcpt, fnd_application fa
 WHERE fcp.concurrent_program_id = fcpt.concurrent_program_id
   AND fcp.application_id        = fcpt.application_id
   AND fcp.application_id        = fa.application_id
   AND fcpt.language             = 'ESA'
   AND fa.application_short_name IN ('WIP','EAM')
   AND (UPPER(fcpt.user_concurrent_program_name) LIKE '%CERRAR%'
        OR UPPER(fcpt.user_concurrent_program_name) LIKE '%CIERRE%'
        OR UPPER(fcp.concurrent_program_name) LIKE '%CL%S%')
 ORDER BY 3;

PROMPT >>> 2. Grupos de solicitudes y responsabilidades que lo tienen
SELECT fcpt.user_concurrent_program_name programa, frg.request_group_name grupo,
       frt.responsibility_name responsabilidad, fr.end_date resp_fin
  FROM fnd_concurrent_programs fcp, fnd_concurrent_programs_tl fcpt,
       fnd_application fa, fnd_request_group_units frgu, fnd_request_groups frg,
       fnd_responsibility fr, fnd_responsibility_tl frt
 WHERE fcp.concurrent_program_id = fcpt.concurrent_program_id
   AND fcp.application_id        = fcpt.application_id
   AND fcp.application_id        = fa.application_id
   AND fcpt.language             = 'ESA'
   AND fa.application_short_name IN ('WIP','EAM')
   AND (UPPER(fcpt.user_concurrent_program_name) LIKE '%CERRAR%'
        OR UPPER(fcpt.user_concurrent_program_name) LIKE '%CIERRE%')
   AND frgu.request_unit_type    = 'P'
   AND frgu.request_unit_id      = fcp.concurrent_program_id
   AND frgu.unit_application_id  = fcp.application_id
   AND frg.request_group_id      = frgu.request_group_id
   AND frg.application_id        = frgu.application_id
   AND fr.request_group_id       = frg.request_group_id
   AND fr.group_application_id   = frg.application_id
   AND frt.responsibility_id     = fr.responsibility_id
   AND frt.application_id        = fr.application_id
   AND frt.language              = 'ESA'
 ORDER BY 1, 3;

PROMPT >>> 3. Responsabilidades activas del usuario ORACLE
SELECT frt.responsibility_name responsabilidad, frg.request_group_name grupo
  FROM fnd_user fu, fnd_user_resp_groups_direct furg, fnd_responsibility fr,
       fnd_responsibility_tl frt, fnd_request_groups frg
 WHERE fu.user_name            = 'ORACLE'
   AND furg.user_id            = fu.user_id
   AND NVL(furg.end_date, SYSDATE+1) > SYSDATE
   AND fr.responsibility_id    = furg.responsibility_id
   AND fr.application_id       = furg.responsibility_application_id
   AND frt.responsibility_id   = fr.responsibility_id
   AND frt.application_id      = fr.application_id
   AND frt.language            = 'ESA'
   AND frg.request_group_id(+) = fr.request_group_id
   AND frg.application_id(+)   = fr.group_application_id
   AND (UPPER(frt.responsibility_name) LIKE '%ACTIV%'
        OR UPPER(frt.responsibility_name) LIKE '%EAM%'
        OR UPPER(frt.responsibility_name) LIKE '%WIP%'
        OR UPPER(frt.responsibility_name) LIKE '%PROCESO%'
        OR UPPER(frt.responsibility_name) LIKE '%MANTEN%')
 ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
