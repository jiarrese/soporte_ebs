-- =====================================================================
-- TPR UO (ORG_ID 896) - PASO 3 (pre-chequeo, solo SELECTs)
-- La A-9912-00138531 (customer_trx_id 10107328) sigue saliendo en IVA Ventas.
-- Objetivo: ver que atributo del Tipo de transaccion (y/o del reporte) define la
-- inclusion en el libro, y elegir un tipo INV no fiscal para cambiarle.
-- Salida: D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\paso3_precheck_tipo.txt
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
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\paso3_precheck_tipo.txt"

PROMPT >>> 1. Tipo actual de la FC 9912 y de su NC no fiscal
SELECT t.customer_trx_id, t.trx_number, tt.cust_trx_type_id, tt.name tipo, tt.type clase
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt
 WHERE t.customer_trx_id IN (10107328, 10109239)
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id;

PROMPT >>> 2. Tipos INV / CM / DM de TPR con atributos globales y DFF (comparar FC CNT vs MIGRA / internos)
SELECT tt.cust_trx_type_id id, tt.name, tt.type, tt.status, tt.post_to_gl, tt.accounting_affect_flag aff,
       tt.creation_sign sign, tt.natural_application_only_flag nat, tt.allow_overapplication_flag ovr,
       tt.credit_memo_type_id cm_type, TO_CHAR(tt.end_date,'DD/MM/YYYY') fin,
       tt.global_attribute_category ga_cat,
       tt.global_attribute1||'|'||tt.global_attribute2||'|'||tt.global_attribute3||'|'||tt.global_attribute4||'|'||
       tt.global_attribute5||'|'||tt.global_attribute6||'|'||tt.global_attribute7||'|'||tt.global_attribute8||'|'||
       tt.global_attribute9||'|'||tt.global_attribute10 ga_1_10,
       tt.attribute_category||': '||tt.attribute1||'|'||tt.attribute2||'|'||tt.attribute3||'|'||tt.attribute4||'|'||
       tt.attribute5||'|'||tt.attribute6||'|'||tt.attribute7||'|'||tt.attribute8||'|'||tt.attribute9||'|'||tt.attribute10 dff
  FROM ra_cust_trx_types_all tt
 WHERE tt.org_id = 896 AND tt.type IN ('INV','CM','DM')
 ORDER BY tt.type, tt.name;

PROMPT >>> 3. Tipos usados historicamente en los origenes 9912 MIGRA (172237/172238)
SELECT bs.name origen, tt.cust_trx_type_id, tt.name tipo, tt.type, COUNT(*) cant, MAX(t.trx_date) ult_fecha
  FROM ra_customer_trx_all t, ra_batch_sources_all bs, ra_cust_trx_types_all tt
 WHERE t.org_id = 896 AND t.batch_source_id IN (172237,172238)
   AND bs.batch_source_id = t.batch_source_id AND bs.org_id = t.org_id
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id
 GROUP BY bs.name, tt.cust_trx_type_id, tt.name, tt.type
 ORDER BY bs.name, cant DESC;

PROMPT >>> 4. Programas concurrentes de IVA Ventas / Libro IVA / CITI
SELECT cp.concurrent_program_id, cp.concurrent_program_name corto, cp.user_concurrent_program_name nombre,
       a.application_short_name app, e.executable_name, e.execution_file_name, e.execution_method_code metodo
  FROM fnd_concurrent_programs_vl cp, fnd_executables e, fnd_application a
 WHERE e.executable_id = cp.executable_id AND e.application_id = cp.executable_application_id
   AND a.application_id = cp.application_id
   AND cp.enabled_flag = 'Y'
   AND (UPPER(cp.user_concurrent_program_name) LIKE '%IVA%VENTA%'
        OR UPPER(cp.user_concurrent_program_name) LIKE '%LIBRO%IVA%'
        OR UPPER(cp.user_concurrent_program_name) LIKE '%CITI%')
 ORDER BY cp.user_concurrent_program_name;

PROMPT >>> 5. Ejecuciones de esos programas desde el 01/11/2026 (parametros)
SELECT r.request_id, TO_CHAR(r.actual_start_date,'DD/MM/YYYY HH24:MI') inicio, cp.user_concurrent_program_name nombre,
       r.phase_code, r.status_code, u.user_name, SUBSTR(r.argument_text,1,250) parametros
  FROM fnd_concurrent_requests r, fnd_concurrent_programs_vl cp, fnd_user u
 WHERE cp.concurrent_program_id = r.concurrent_program_id AND cp.application_id = r.program_application_id
   AND u.user_id = r.requested_by
   AND r.request_date >= TO_DATE('01/11/2026','DD/MM/YYYY')
   AND (UPPER(cp.user_concurrent_program_name) LIKE '%IVA%VENTA%'
        OR UPPER(cp.user_concurrent_program_name) LIKE '%LIBRO%IVA%'
        OR UPPER(cp.user_concurrent_program_name) LIKE '%CITI%')
 ORDER BY r.request_id DESC;

PROMPT ===== FIN =====
SPOOL OFF
