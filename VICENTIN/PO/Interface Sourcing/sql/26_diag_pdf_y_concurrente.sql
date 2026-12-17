-- =====================================================================
-- 26_diag_pdf_y_concurrente.sql   (APPS, TAAA1I)  -- F5 en Toad. Solo lectura.
-- Integración Sourced: relevamiento para
--   A) registrar y programar el concurrente XX_SRC_PO_IMP
--   B) generar el PDF de la OC aprobada y dejarlo disponible para el conector
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\26_diag_pdf_y_concurrente.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 50000
COLUMN programa        FORMAT A55
COLUMN short_name      FORMAT A25
COLUMN app             FORMAT A8
COLUMN responsabilidad FORMAT A50
COLUMN grupo           FORMAT A35
COLUMN outfile_name    FORMAT A90
COLUMN node            FORMAT A20
COLUMN template_code   FORMAT A30
COLUMN template_name   FORMAT A50
COLUMN directory_path  FORMAT A70
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\26_diag_pdf_y_concurrente.txt"

PROMPT >>> A1. ¿Ya existe el concurrente XX_SRC_PO_IMP?
SELECT p.concurrent_program_name short_name, a.application_short_name app, p.enabled_flag,
       e.executable_name, e.execution_file_name
  FROM fnd_concurrent_programs p, fnd_application a, fnd_executables e
 WHERE p.concurrent_program_name LIKE 'XX_SRC%'
   AND a.application_id = p.application_id
   AND e.executable_id(+) = p.executable_id
   AND e.application_id(+) = p.executable_application_id;

PROMPT >>> A2. Grupo de solicitudes de las responsabilidades de Compras con MO = 83
SELECT r.responsibility_id, rt.responsibility_name responsabilidad, g.request_group_name grupo,
       ga.application_short_name app
  FROM fnd_responsibility r, fnd_responsibility_tl rt, fnd_request_groups g, fnd_application ga,
       fnd_profile_options o, fnd_profile_option_values v
 WHERE r.application_id = 201
   AND NVL(r.end_date, SYSDATE + 1) > SYSDATE
   AND rt.responsibility_id = r.responsibility_id AND rt.application_id = r.application_id
   AND rt.language = 'US'
   AND g.request_group_id(+) = r.request_group_id AND g.application_id(+) = r.group_application_id
   AND ga.application_id(+) = r.group_application_id
   AND o.profile_option_name = 'ORG_ID'
   AND v.profile_option_id = o.profile_option_id AND v.application_id = o.application_id
   AND v.level_id = 10003 AND v.level_value = r.responsibility_id
   AND v.profile_option_value = '83'
   AND (UPPER(rt.responsibility_name) LIKE '%SUPER%' OR UPPER(rt.responsibility_name) LIKE '%CONCURRENTES%'
        OR UPPER(rt.responsibility_name) LIKE '%JEFE DE COMPRAS%')
 ORDER BY 2;

PROMPT >>> A3. Concurrentes programados hoy en Compras OU 83 (cómo programan otros procesos)
SELECT p.user_concurrent_program_name programa, r.requested_by, r.responsibility_id,
       TO_CHAR(r.requested_start_date, 'DD/MM HH24:MI') proxima, c.class_type, c.resubmit_interval,
       c.resubmit_interval_unit_code unidad
  FROM fnd_concurrent_requests r, fnd_concurrent_programs_tl p, fnd_conc_release_classes c
 WHERE r.phase_code = 'P'
   AND r.responsibility_application_id = 201
   AND p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id
   AND p.language = 'US'
   AND c.release_class_id(+) = r.release_class_id AND c.application_id(+) = r.release_class_app_id
   AND ROWNUM <= 20;

PROMPT >>> B1. Programas de impresión de OC usados en los últimos 60 días (Compras)
SELECT p.user_concurrent_program_name programa, cp.concurrent_program_name short_name,
       a.application_short_name app, cp.output_file_type, COUNT(*) corridas,
       TO_CHAR(MAX(r.actual_start_date), 'DD/MM/YYYY') ultima
  FROM fnd_concurrent_requests r, fnd_concurrent_programs cp, fnd_concurrent_programs_tl p, fnd_application a
 WHERE r.actual_start_date > SYSDATE - 60
   AND r.responsibility_application_id = 201
   AND cp.concurrent_program_id = r.concurrent_program_id AND cp.application_id = r.program_application_id
   AND p.concurrent_program_id = cp.concurrent_program_id AND p.application_id = cp.application_id
   AND p.language = 'US'
   AND a.application_id = cp.application_id
   AND (cp.concurrent_program_name LIKE 'POXPO%' OR cp.concurrent_program_name LIKE '%PDF%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%PRINT%' OR UPPER(p.user_concurrent_program_name) LIKE '%IMPR%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%OUTPUT%' OR UPPER(p.user_concurrent_program_name) LIKE '%ORDEN%')
 GROUP BY p.user_concurrent_program_name, cp.concurrent_program_name, a.application_short_name, cp.output_file_type
 ORDER BY corridas DESC;

PROMPT >>> B2. Formato (layout) asignado al tipo de documento OC estándar en la OU 83
SELECT org_id, document_template_code, contract_template_code
  FROM po_document_types_all_b
 WHERE document_type_code = 'PO' AND document_subtype = 'STANDARD' AND org_id = 83;

PROMPT >>> B3. Plantillas XML Publisher de OC (estándar y propias)
SELECT t.application_short_name app, t.template_code, tt.template_name, t.data_source_code,
       t.template_type_code, t.default_output_type, t.end_date
  FROM xdo_templates_b t, xdo_templates_tl tt
 WHERE tt.application_short_name = t.application_short_name AND tt.template_code = t.template_code
   AND tt.language = 'US'
   AND (t.data_source_code LIKE 'PO%' OR t.template_code LIKE 'PO%' OR t.template_code LIKE 'XX%PO%'
        OR t.template_code LIKE 'XX%OC%' OR UPPER(tt.template_name) LIKE '%ORDEN%')
 ORDER BY 1, 2;

PROMPT >>> B4. Últimas salidas de impresión de OC: dónde quedan los archivos y en qué servidor
SELECT *
  FROM (SELECT r.request_id, cp.concurrent_program_name short_name, r.outfile_node_name node,
               r.outfile_name, r.output_file_type, TO_CHAR(r.actual_completion_date, 'DD/MM HH24:MI') fin
          FROM fnd_concurrent_requests r, fnd_concurrent_programs cp
         WHERE cp.concurrent_program_id = r.concurrent_program_id AND cp.application_id = r.program_application_id
           AND cp.concurrent_program_name LIKE 'POXPO%'
           AND r.phase_code = 'C'
         ORDER BY r.request_id DESC)
 WHERE ROWNUM <= 5;

PROMPT >>> B5. Servidores: base de datos y nodos del concurrent manager
SELECT 'DB' tipo, host_name node FROM v$instance
UNION ALL
SELECT 'NODO EBS cp=' || support_cp || ' web=' || support_web || ' db=' || support_db, node_name
  FROM fnd_nodes WHERE node_name <> 'AUTHENTICATION';

PROMPT >>> B6. Directorios Oracle definidos (para leer el PDF desde la base)
SELECT directory_name, directory_path
  FROM dba_directories
 WHERE UPPER(directory_path) LIKE '%OUT%' OR UPPER(directory_path) LIKE '%APPLCSF%'
    OR UPPER(directory_name) LIKE 'XX%'
 ORDER BY 1;

PROMPT >>> B7. Perfiles relevantes de Compras (comunicación / PDF)
SELECT o.profile_option_name, v.level_id, v.profile_option_value
  FROM fnd_profile_options o, fnd_profile_option_values v
 WHERE o.profile_option_name IN ('PO_GENERATE_AMENDMENT_DOCS', 'PO_CREATE_PDF_ON_APPROVE',
                                 'PO_PDF_ON_APPROVAL', 'PO_EMAIL_PDF', 'PO_COMMUNICATION_METHOD')
   AND v.profile_option_id(+) = o.profile_option_id AND v.application_id(+) = o.application_id
 ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
