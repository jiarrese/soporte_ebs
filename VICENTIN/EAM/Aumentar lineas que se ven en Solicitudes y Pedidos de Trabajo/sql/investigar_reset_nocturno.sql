-- =====================================================================
-- Investigar si algo borra/pisa personalizaciones OAF por la noche (TEST)
-- Solo lectura. Correr en TEST (TAAA1I) con F5 en TOAD.
-- Ventana analizada: 26/11/2026 12:00 a 27/11/2026 08:30
-- Salida: ..\salidas\investigar_reset_nocturno.txt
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
COLUMN documento FORMAT A110
COLUMN programa FORMAT A70
COLUMN argumentos FORMAT A80
COLUMN job_name FORMAT A35
COLUMN owner FORMAT A12
COLUMN what FORMAT A80
COLUMN trigger_name FORMAT A35
COLUMN table_name FORMAT A25
COLUMN user_name FORMAT A20
COLUMN valor FORMAT A10

SPOOL "D:\soporte_ebs\VICENTIN\EAM\Aumentar lineas que se ven en Solicitudes y Pedidos de Trabajo\salidas\investigar_reset_nocturno.txt"

PROMPT >>> 1. Base: nombre, creacion, resetlogs (clon/refresh) y arranque de la instancia
SELECT d.name, TO_CHAR(d.created,'DD/MM/YYYY HH24:MI') creada,
       TO_CHAR(d.resetlogs_time,'DD/MM/YYYY HH24:MI') resetlogs,
       TO_CHAR(i.startup_time,'DD/MM/YYYY HH24:MI') startup
  FROM v$database d, v$instance i;

PROMPT >>> 2. Perfil Personalizar Definicion Autoservicio (sin TL) - si sigue con fecha de ayer, no hubo refresh
SELECT o.profile_option_name,
       DECODE(v.level_id,10001,'SITIO',10002,'APLIC',10003,'RESP',10004,'USUARIO') nivel,
       NVL(u.user_name, TO_CHAR(v.level_value)) user_name,
       v.profile_option_value valor,
       TO_CHAR(v.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif
  FROM fnd_profile_options o
  JOIN fnd_profile_option_values v
    ON v.profile_option_id = o.profile_option_id
   AND v.application_id    = o.application_id
  LEFT JOIN fnd_user u ON v.level_id = 10004 AND u.user_id = v.level_value
 WHERE o.profile_option_name IN ('FND_CUSTOM_OA_DEFINTION','FND_DISABLE_OA_CUSTOMIZATIONS')
 ORDER BY 1, 2;

PROMPT >>> 3. Personalizaciones EAM creadas/modificadas desde el 26/11 (incluye las de hoy)
SELECT jdr_mds_internal.getdocumentname(p.path_docid) documento,
       TO_CHAR(p.creation_date,'DD/MM/YYYY HH24:MI') creada,
       TO_CHAR(p.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif
  FROM jdr_paths p
 WHERE p.path_type = 'DOCUMENT'
   AND p.last_update_date >= TO_DATE('26/11/2026 00:00','DD/MM/YYYY HH24:MI')
   AND jdr_mds_internal.getdocumentname(p.path_docid) LIKE '/oracle/apps/eam/%/customizations/%'
 ORDER BY p.last_update_date;

PROMPT >>> 4. Cualquier personalizacion OAF (todas las apps) tocada en la ventana nocturna
SELECT jdr_mds_internal.getdocumentname(p.path_docid) documento,
       TO_CHAR(p.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif,
       p.last_updated_by
  FROM jdr_paths p
 WHERE p.path_type = 'DOCUMENT'
   AND p.last_update_date BETWEEN TO_DATE('26/11/2026 12:00','DD/MM/YYYY HH24:MI')
                              AND TO_DATE('27/11/2026 08:30','DD/MM/YYYY HH24:MI')
 ORDER BY p.last_update_date;

PROMPT >>> 5. Concurrentes ejecutados en la ventana nocturna
SELECT r.request_id,
       TO_CHAR(r.actual_start_date,'DD/MM/YYYY HH24:MI') inicio,
       TO_CHAR(r.actual_completion_date,'DD/MM/YYYY HH24:MI') fin,
       p.concurrent_program_name || ' - ' || pt.user_concurrent_program_name programa,
       u.user_name, r.phase_code, r.status_code,
       SUBSTR(r.argument_text,1,80) argumentos
  FROM fnd_concurrent_requests r
  JOIN fnd_concurrent_programs p
    ON p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id        = r.program_application_id
  JOIN fnd_concurrent_programs_tl pt
    ON pt.concurrent_program_id = p.concurrent_program_id
   AND pt.application_id        = p.application_id
   AND pt.language = USERENV('LANG')
  JOIN fnd_user u ON u.user_id = r.requested_by
 WHERE r.actual_start_date BETWEEN TO_DATE('26/11/2026 12:00','DD/MM/YYYY HH24:MI')
                               AND TO_DATE('27/11/2026 08:30','DD/MM/YYYY HH24:MI')
 ORDER BY r.actual_start_date;

PROMPT >>> 6. Jobs de scheduler ejecutados en la ventana nocturna
SELECT owner, job_name, status,
       TO_CHAR(actual_start_date,'DD/MM/YYYY HH24:MI') inicio
  FROM dba_scheduler_job_run_details
 WHERE actual_start_date BETWEEN TO_TIMESTAMP('26/11/2026 12:00','DD/MM/YYYY HH24:MI')
                             AND TO_TIMESTAMP('27/11/2026 08:30','DD/MM/YYYY HH24:MI')
   AND owner NOT IN ('SYS','EXFSYS','ORACLE_OCM')
 ORDER BY actual_start_date;

PROMPT >>> 7. Jobs DBMS_JOB que tocan JDR / personalizaciones
SELECT job, log_user, TO_CHAR(last_date,'DD/MM/YYYY HH24:MI') ultima, interval, SUBSTR(what,1,80) what
  FROM dba_jobs
 WHERE UPPER(what) LIKE '%JDR%' OR UPPER(what) LIKE '%MDS%' OR UPPER(what) LIKE '%PERSONALIZ%';

PROMPT >>> 8. Triggers sobre tablas JDR
SELECT owner, trigger_name, table_name, status
  FROM dba_triggers
 WHERE table_name LIKE 'JDR%';

PROMPT >>> 9. Objetos de BD (custom) que referencian JDR_UTILS / tablas JDR
SELECT owner, name, type, referenced_name
  FROM dba_dependencies
 WHERE referenced_name IN ('JDR_UTILS','JDR_PATHS','JDR_COMPONENTS','JDR_ATTRIBUTES')
   AND owner NOT IN ('SYS','APPS_NE')
   AND name NOT LIKE 'JDR%'
 ORDER BY owner, name;

PROMPT ===== FIN =====
SPOOL OFF
