-- =====================================================================
-- diag_custom_po_rota_por_parche_PAAA1I.sql
-- Vicentin PAAA1I - Hay algo custom en el circuito de OC/precio que los
-- parches hayan pisado, invalidado o desactivado?
-- Fecha de parches: PAAA1I 05/12/2026 - TAAA1I 19/11/2026 y 08/12/2026
-- Solo SELECTs. Ejecutar con F5 en TOAD.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 500
SET PAGESIZE 50000
SET LONG 4000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\diag_custom_po_rota_por_parche_PAAA1I.txt"

PROMPT >>> 0. Base conectada (verificar que sea PAAA1I)
SELECT SYS_CONTEXT('USERPAAA1I','DB_NAME') db_name, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') fecha FROM dual;

PROMPT >>> 1. Archivos de PO / QP / CUSTOM que los parches de los ultimos 60 dias copiaron o generaron
SELECT f.app_short_name, f.subdir, f.filename,
       prba.action_code, prba.executed_flag,
       TO_CHAR(pr.start_date,'DD/MM/YYYY HH24:MI') corrida
  FROM ad_patch_runs pr, ad_patch_run_bugs prb, ad_patch_run_bug_actions prba,
       ad_patch_common_actions pca, ad_files f
 WHERE pr.start_date >= SYSDATE - 60
   AND prb.patch_run_id = pr.patch_run_id
   AND prba.patch_run_bug_id = prb.patch_run_bug_id
   AND pca.common_action_id = prba.common_action_id
   AND f.file_id = prba.file_id
   AND prba.executed_flag = 'Y'
   AND (f.app_short_name IN ('PO','QP','ICX')
        OR UPPER(f.filename) LIKE 'CUSTOM%'
        OR UPPER(f.filename) LIKE 'POX%')
 GROUP BY f.app_short_name, f.subdir, f.filename, prba.action_code, prba.executed_flag,
          TO_CHAR(pr.start_date,'DD/MM/YYYY HH24:MI')
 ORDER BY f.app_short_name, f.filename;

PROMPT >>> 2. Personalizaciones de formularios de Compras (siguen activas?)
SELECT r.form_name, r.function_name, r.sequence, r.description,
       r.enabled, r.trigger_event, r.trigger_object,
       TO_CHAR(r.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif
  FROM fnd_form_custom_rules r
 WHERE r.form_name LIKE 'POX%'
    OR r.function_name LIKE 'PO_%'
 ORDER BY r.form_name, r.function_name, r.sequence;

PROMPT >>> 3. Triggers custom sobre lineas/entregas/cabeceras de OC: estado y fecha
SELECT t.owner, t.trigger_name, t.table_name, t.triggering_event, t.status,
       o.status estado_obj,
       TO_CHAR(o.last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
  FROM all_triggers t, all_objects o
 WHERE t.table_name IN ('PO_HEADERS_ALL','PO_LINES_ALL','PO_LINE_LOCATIONS_ALL',
                        'PO_DISTRIBUTIONS_ALL','PO_REQUISITION_LINES_ALL')
   AND o.owner = t.owner AND o.object_name = t.trigger_name AND o.object_type = 'TRIGGER'
   AND (t.owner = 'BOLINF' OR t.trigger_name LIKE 'XX%')
 ORDER BY t.table_name, t.trigger_name;

PROMPT >>> 4. Lineas de los triggers custom de PO_LINES_ALL / PO_LINE_LOCATIONS_ALL que tocan precio o fechas
SELECT s.owner, s.name, s.line, RTRIM(s.text, CHR(10)) text
  FROM all_source s
 WHERE s.type = 'TRIGGER'
   AND (s.owner, s.name) IN (SELECT t.owner, t.trigger_name FROM all_triggers t
                              WHERE t.table_name IN ('PO_LINES_ALL','PO_LINE_LOCATIONS_ALL')
                                AND (t.owner = 'BOLINF' OR t.trigger_name LIKE 'XX%'))
   AND (UPPER(s.text) LIKE '%PRICE%' OR UPPER(s.text) LIKE '%NEED_BY%' OR UPPER(s.text) LIKE '%PROMISED%'
     OR UPPER(s.text) LIKE '%FROM_HEADER%' OR UPPER(s.text) LIKE '%FROM_LINE%')
 ORDER BY s.owner, s.name, s.line;

PROMPT >>> 5. Todos los objetos invalidos de APPS y BOLINF (con fecha)
SELECT o.owner, o.object_name, o.object_type,
       TO_CHAR(o.last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
  FROM all_objects o
 WHERE o.owner IN ('APPS','BOLINF')
   AND o.status = 'INVALID'
 ORDER BY o.owner, o.object_name, o.object_type;

PROMPT >>> 6. Objetos custom (BOLINF / XX%) que referencian paquetes o tablas de precio/sourcing de PO
SELECT d.owner, d.name, d.type, d.referenced_owner, d.referenced_name, d.referenced_type, o.status
  FROM all_dependencies d, all_objects o
 WHERE d.referenced_name IN ('PO_CUSTOM_PRICE_PUB','PO_PRICE_HELPER','PO_SOURCING2_SV','PO_SOURCING_SV',
                             'PO_AUTOSOURCE_SV','PO_PRICE_BREAK_GRP','PO_ADVANCED_PRICE_PVT',
                             'PO_LINES_SV4','PO_SHIPMENTS_SV8','PO_LINES_ALL','PO_LINE_LOCATIONS_ALL')
   AND (d.owner = 'BOLINF' OR d.name LIKE 'XX%')
   AND o.owner = d.owner AND o.object_name = d.name AND o.object_type = d.type
 ORDER BY o.status, d.owner, d.name;

PROMPT >>> 7. Alertas activas sobre tablas de OC
SELECT a.alert_name, a.enabled_flag, a.alert_condition_type, t.table_name,
       TO_CHAR(a.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif
  FROM alr_alerts a, fnd_tables t
 WHERE t.table_id (+) = a.table_id
   AND t.application_id (+) = a.table_application_id
   AND a.enabled_flag = 'Y'
   AND (t.table_name LIKE 'PO_%' OR UPPER(a.alert_name) LIKE '%PO%' OR UPPER(a.alert_name) LIKE '%OC%')
 ORDER BY a.alert_name;

PROMPT ===== FIN =====
SPOOL OFF
