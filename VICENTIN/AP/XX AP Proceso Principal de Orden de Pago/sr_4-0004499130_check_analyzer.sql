-- =====================================================================
-- SR 4-0004499130 - Esta instalado el Payments Funds Disbursement Analyzer?
-- + datos del pago para los parametros. Solo lectura. F5 en TOAD (TEST).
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_check_analyzer.txt"

PROMPT >>> Base
SELECT SYS_CONTEXT('USERENV','DB_NAME') db, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fecha FROM dual;

PROMPT >>> 1. Concurrentes Analyzer instalados
COLUMN programa FORMAT A70
COLUMN corto    FORMAT A30
COLUMN app      FORMAT A10
SELECT pt.user_concurrent_program_name programa, p.concurrent_program_name corto,
       a.application_short_name app, p.enabled_flag,
       TO_CHAR(p.last_update_date,'DD/MM/YYYY') modif
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, fnd_application a
 WHERE pt.concurrent_program_id = p.concurrent_program_id
   AND pt.application_id        = p.application_id
   AND pt.language              = 'US'
   AND a.application_id         = p.application_id
   AND (UPPER(pt.user_concurrent_program_name) LIKE '%ANALYZER%'
        OR p.concurrent_program_name LIKE '%ANALYZER%'
        OR p.concurrent_program_name LIKE '%ANLZ%')
 ORDER BY 1;

PROMPT >>> 2. Paquetes de analyzers en la base
COLUMN object_name FORMAT A40
SELECT owner, object_name, object_type, status,
       TO_CHAR(last_ddl_time,'DD/MM/YYYY') ddl
  FROM dba_objects
 WHERE object_type IN ('PACKAGE','PACKAGE BODY')
   AND (object_name LIKE '%ANALYZER%' OR object_name LIKE '%ANLZ%')
 ORDER BY object_name;

PROMPT >>> 3. Responsabilidades con grupo de solicitudes que incluye el analyzer
COLUMN responsabilidad FORMAT A50
SELECT DISTINCT rt.responsibility_name responsabilidad, pt.user_concurrent_program_name programa
  FROM fnd_request_group_units u, fnd_responsibility r, fnd_responsibility_tl rt,
       fnd_concurrent_programs p, fnd_concurrent_programs_tl pt
 WHERE u.request_unit_type   = 'P'
   AND p.concurrent_program_id = u.request_unit_id
   AND p.application_id        = u.unit_application_id
   AND pt.concurrent_program_id = p.concurrent_program_id
   AND pt.application_id        = p.application_id
   AND pt.language              = 'US'
   AND UPPER(pt.user_concurrent_program_name) LIKE '%DISBURSEMENT%ANALYZER%'
   AND r.request_group_id       = u.request_group_id
   AND r.group_application_id   = u.application_id
   AND rt.responsibility_id     = r.responsibility_id
   AND rt.application_id        = r.application_id
   AND rt.language              = USERENV('LANG')
 ORDER BY 1;

PROMPT >>> 4. Datos para los parametros (factura del caso)
COLUMN unidad FORMAT A30
SELECT ai.invoice_id, ai.invoice_num, ai.org_id, hou.name unidad,
       pv.vendor_name, pv.segment1 nro_prov
  FROM ap_invoices_all ai, ap_suppliers pv, hr_operating_units hou
 WHERE ai.invoice_id = 4791677
   AND pv.vendor_id  = ai.vendor_id
   AND hou.organization_id = ai.org_id;

PROMPT ===== FIN =====
SPOOL OFF
