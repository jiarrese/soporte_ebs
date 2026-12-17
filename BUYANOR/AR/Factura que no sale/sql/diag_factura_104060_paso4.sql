-- =====================================================================
-- Diagnostico paso 4: que proceso/sesion actualiza en bloque los usos de
-- clientes en org 824 (JDOLZANI / GZECHIN) y cruce con DIMACOL.
-- Solo lectura. F5 en TOAD.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 500
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/
ALTER SESSION SET NLS_DATE_FORMAT = 'DD/MM/YYYY HH24:MI:SS';

SPOOL "D:\soporte_ebs\BUYANOR\AR\Factura que no sale\salidas\diag_factura_104060_paso4.txt"

PROMPT >>> 1. Usos de DIMACOL: request, programa, login y version del registro
SELECT su.site_use_id, su.cust_acct_site_id, su.site_use_code, su.status, su.primary_flag,
       su.last_update_date, fu.user_name modif_por, su.last_update_login,
       su.request_id, su.program_application_id, su.program_id, su.program_update_date,
       su.object_version_number
  FROM hz_cust_site_uses_all su, fnd_user fu
 WHERE su.cust_acct_site_id IN (111630, 149202)
   AND fu.user_id (+) = su.last_updated_by
 ORDER BY su.cust_acct_site_id, su.site_use_code, su.site_use_id;

PROMPT >>> 2. Sites de DIMACOL: request, programa, login
SELECT cas.cust_acct_site_id, cas.status, cas.last_update_date, fu.user_name modif_por,
       cas.last_update_login, cas.request_id, cas.program_id, cas.program_update_date,
       cas.object_version_number
  FROM hz_cust_acct_sites_all cas, fnd_user fu
 WHERE cas.cust_acct_site_id IN (111630, 149202)
   AND fu.user_id (+) = cas.last_updated_by;

PROMPT >>> 3. Actualizaciones en bloque de usos org 824 (ultimo anio) por minuto, usuario, request y login
SELECT fu.user_name modif_por, TO_CHAR(su.last_update_date,'DD/MM/YYYY HH24:MI') minuto,
       su.status, su.site_use_code, su.request_id, su.program_id, su.last_update_login,
       COUNT(*) cant
  FROM hz_cust_site_uses_all su, fnd_user fu
 WHERE su.org_id = 824 AND su.last_update_date >= ADD_MONTHS(SYSDATE,-12)
   AND fu.user_id (+) = su.last_updated_by
   AND fu.user_name IN ('JDOLZANI','GZECHIN')
 GROUP BY fu.user_name, TO_CHAR(su.last_update_date,'DD/MM/YYYY HH24:MI'),
          su.status, su.site_use_code, su.request_id, su.program_id, su.last_update_login
 ORDER BY MIN(su.last_update_date) DESC;

PROMPT >>> 4. Programas concurrentes que aparecen en REQUEST_ID de usos y sites org 824 (ultimo anio)
SELECT r.request_id, p.concurrent_program_name, pt.user_concurrent_program_name,
       fu.user_name solicitado_por, r.actual_start_date, r.actual_completion_date,
       r.status_code, SUBSTR(r.argument_text,1,250) argumentos
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, fnd_user fu
 WHERE r.request_id IN (SELECT su.request_id FROM hz_cust_site_uses_all su
                         WHERE su.org_id = 824 AND su.request_id IS NOT NULL
                           AND su.last_update_date >= ADD_MONTHS(SYSDATE,-12)
                        UNION
                        SELECT cas.request_id FROM hz_cust_acct_sites_all cas
                         WHERE cas.org_id = 824 AND cas.request_id IS NOT NULL
                           AND cas.last_update_date >= ADD_MONTHS(SYSDATE,-12)
                        UNION
                        SELECT su.request_id FROM hz_cust_site_uses_all su
                         WHERE su.cust_acct_site_id IN (111630, 149202) AND su.request_id IS NOT NULL)
   AND p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id
   AND pt.concurrent_program_id = p.concurrent_program_id AND pt.application_id = p.application_id
   AND pt.language = USERENV('LANG')
   AND fu.user_id (+) = r.requested_by
 ORDER BY r.actual_start_date DESC;

PROMPT >>> 5. Programas de la columna PROGRAM_ID (por si el request ya fue purgado)
SELECT DISTINCT p.concurrent_program_id, p.concurrent_program_name, pt.user_concurrent_program_name
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl pt
 WHERE p.concurrent_program_id IN (SELECT su.program_id FROM hz_cust_site_uses_all su
                                    WHERE su.org_id = 824 AND su.program_id IS NOT NULL
                                      AND su.last_update_date >= ADD_MONTHS(SYSDATE,-12)
                                   UNION
                                   SELECT su.program_id FROM hz_cust_site_uses_all su
                                    WHERE su.cust_acct_site_id IN (111630, 149202) AND su.program_id IS NOT NULL)
   AND pt.concurrent_program_id = p.concurrent_program_id AND pt.application_id = p.application_id
   AND pt.language = USERENV('LANG');

PROMPT >>> 6. Sesiones (LAST_UPDATE_LOGIN) de las actualizaciones en bloque y de DIMACOL: responsabilidad y forms
SELECT l.login_id, fu.user_name, l.login_type, l.start_time, l.end_time,
       rt.responsibility_name, lr.start_time resp_inicio,
       (SELECT LISTAGG(f.form_name, ', ') WITHIN GROUP (ORDER BY f.form_name)
          FROM (SELECT DISTINCT lrf.form_id, lrf.form_appl_id FROM fnd_login_resp_forms lrf
                 WHERE lrf.login_id = l.login_id AND lrf.login_resp_id = lr.login_resp_id) x,
               fnd_form f
         WHERE f.form_id = x.form_id AND f.application_id = x.form_appl_id) forms
  FROM fnd_logins l, fnd_user fu, fnd_login_responsibilities lr, fnd_responsibility_tl rt
 WHERE l.login_id IN (SELECT su.last_update_login FROM hz_cust_site_uses_all su, fnd_user u
                       WHERE su.org_id = 824 AND su.last_update_date >= ADD_MONTHS(SYSDATE,-12)
                         AND u.user_id = su.last_updated_by AND u.user_name IN ('JDOLZANI','GZECHIN')
                      UNION
                      SELECT su.last_update_login FROM hz_cust_site_uses_all su
                       WHERE su.cust_acct_site_id IN (111630, 149202)
                      UNION
                      SELECT cas.last_update_login FROM hz_cust_acct_sites_all cas
                       WHERE cas.cust_acct_site_id IN (111630, 149202))
   AND fu.user_id (+) = l.user_id
   AND lr.login_id (+) = l.login_id
   AND rt.responsibility_id (+) = lr.responsibility_id
   AND rt.application_id (+) = lr.resp_appl_id
   AND rt.language (+) = USERENV('LANG')
 ORDER BY l.start_time DESC;

PROMPT >>> 7. Ejecuciones de JDOLZANI y GZECHIN en los dias de actualizacion en bloque (ultimo anio)
SELECT fu.user_name, r.request_id, p.concurrent_program_name, pt.user_concurrent_program_name,
       r.actual_start_date, r.actual_completion_date, r.status_code,
       SUBSTR(r.argument_text,1,250) argumentos
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, fnd_user fu
 WHERE fu.user_name IN ('JDOLZANI','GZECHIN')
   AND r.requested_by = fu.user_id
   AND p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id
   AND pt.concurrent_program_id = p.concurrent_program_id AND pt.application_id = p.application_id
   AND pt.language = USERENV('LANG')
   AND TRUNC(r.actual_start_date) IN (SELECT TRUNC(su.last_update_date)
                                        FROM hz_cust_site_uses_all su
                                       WHERE su.org_id = 824 AND su.last_update_date >= ADD_MONTHS(SYSDATE,-12)
                                         AND su.last_updated_by = fu.user_id
                                       GROUP BY TRUNC(su.last_update_date)
                                      HAVING COUNT(*) >= 5)
 ORDER BY r.actual_start_date DESC;

PROMPT >>> 8. Todas las ejecuciones distintas de JDOLZANI y GZECHIN (ultimo anio) - que programas corren
SELECT fu.user_name, p.concurrent_program_name, pt.user_concurrent_program_name, COUNT(*) veces,
       MIN(r.actual_start_date) primera, MAX(r.actual_start_date) ultima
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, fnd_user fu
 WHERE fu.user_name IN ('JDOLZANI','GZECHIN')
   AND r.requested_by = fu.user_id
   AND r.request_date >= ADD_MONTHS(SYSDATE,-12)
   AND p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id
   AND pt.concurrent_program_id = p.concurrent_program_id AND pt.application_id = p.application_id
   AND pt.language = USERENV('LANG')
 GROUP BY fu.user_name, p.concurrent_program_name, pt.user_concurrent_program_name
 ORDER BY 1, 4 DESC;

PROMPT >>> 9. Rango de historia disponible (purga de requests y logins)
SELECT 'FND_CONCURRENT_REQUESTS' tabla, MIN(request_date) desde FROM fnd_concurrent_requests
UNION ALL
SELECT 'FND_LOGINS', MIN(start_time) FROM fnd_logins;

PROMPT ===== FIN =====
SPOOL OFF
