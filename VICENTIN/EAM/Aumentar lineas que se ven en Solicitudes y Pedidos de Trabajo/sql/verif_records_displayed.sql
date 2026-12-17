-- =====================================================================
-- Verificacion personalizacion Records Displayed EAM (TEST)
-- Solo lectura. Correr en TEST (TAAA1I) con F5 en TOAD.
-- Salida: ..\salidas\verif_records_displayed.txt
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
COLUMN att_name FORMAT A10
COLUMN att_value FORMAT A10
COLUMN user_name FORMAT A20
COLUMN description FORMAT A40
COLUMN responsabilidad FORMAT A50

SPOOL "D:\soporte_ebs\VICENTIN\EAM\Aumentar lineas que se ven en Solicitudes y Pedidos de Trabajo\salidas\verif_records_displayed.txt"

PROMPT >>> 1. Donde quedo seteado Records Displayed (atributo records) en paginas EAM
SELECT jdr_mds_internal.getdocumentname(a.att_comp_docid) documento,
       a.att_name, a.att_value
  FROM jdr_attributes a
 WHERE a.att_name = 'records'
   AND jdr_mds_internal.getdocumentname(a.att_comp_docid) LIKE '/oracle/apps/eam/%/customizations/%'
 ORDER BY 1;

PROMPT >>> 2. Personalizaciones EAM modificadas en los ultimos 3 dias
SELECT jdr_mds_internal.getdocumentname(p.path_docid) documento,
       TO_CHAR(p.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif
  FROM jdr_paths p
 WHERE p.path_type = 'DOCUMENT'
   AND p.last_update_date >= SYSDATE - 3
   AND jdr_mds_internal.getdocumentname(p.path_docid) LIKE '/oracle/apps/eam/%/customizations/%'
 ORDER BY p.last_update_date DESC;

PROMPT >>> 3. ID de la responsabilidad PSL EAM Administrativo OT
SELECT r.responsibility_id, r.application_id, rt.responsibility_name responsabilidad
  FROM fnd_responsibility r
  JOIN fnd_responsibility_tl rt
    ON rt.responsibility_id = r.responsibility_id
   AND rt.application_id    = r.application_id
 WHERE UPPER(rt.responsibility_name) LIKE '%EAM%'
   AND rt.language = USERENV('LANG')
 ORDER BY rt.responsibility_name;

PROMPT >>> 4. Usuario de Gaston y sus responsabilidades EAM activas
SELECT u.user_id, u.user_name, u.description,
       g.responsibility_id, rt.responsibility_name responsabilidad
  FROM fnd_user u
  JOIN fnd_user_resp_groups_direct g
    ON g.user_id = u.user_id
   AND SYSDATE BETWEEN g.start_date AND NVL(g.end_date, SYSDATE + 1)
  JOIN fnd_responsibility_tl rt
    ON rt.responsibility_id = g.responsibility_id
   AND rt.application_id    = g.responsibility_application_id
   AND rt.language = USERENV('LANG')
 WHERE (UPPER(u.user_name) LIKE '%GASTON%' OR UPPER(u.description) LIKE '%GASTON%')
   AND UPPER(rt.responsibility_name) LIKE '%EAM%'
 ORDER BY u.user_name, rt.responsibility_name;

PROMPT >>> 5. Personalizaciones a nivel usuario de Gaston en EAM (vistas propias)
SELECT jdr_mds_internal.getdocumentname(p.path_docid) documento,
       TO_CHAR(p.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif
  FROM jdr_paths p
 WHERE p.path_type = 'DOCUMENT'
   AND EXISTS (SELECT 1 FROM fnd_user u
                WHERE (UPPER(u.user_name) LIKE '%GASTON%' OR UPPER(u.description) LIKE '%GASTON%')
                  AND jdr_mds_internal.getdocumentname(p.path_docid)
                      LIKE '/oracle/apps/eam/%/customizations/user/' || u.user_id || '/%');

PROMPT ===== FIN =====
SPOOL OFF
