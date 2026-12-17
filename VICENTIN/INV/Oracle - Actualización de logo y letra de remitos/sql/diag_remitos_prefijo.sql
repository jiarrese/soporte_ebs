-- =====================================================================
-- diag_remitos_prefijo.sql   (Vicentin - PAAA1I)   SOLO LECTURA
-- Objetivo: ubicar donde se define el prefijo/punto de venta (9999, 0033,
-- 0034), la letra (T/R) y el CAI de los remitos de movimientos entre plantas.
-- Ejecutar con F5 en TOAD. Salida en ..\salidas\diag_remitos_prefijo.txt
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
SPOOL "D:\soporte_ebs\VICENTIN\INV\Oracle - Actualización de logo y letra de remitos\salidas\diag_remitos_prefijo.txt"

PROMPT >>> 1. Programas concurrentes de remitos (ejecutable / archivo)
SELECT fcp.concurrent_program_id, fcp.concurrent_program_name, fcpt.language,
       fcpt.user_concurrent_program_name, fe.executable_name, fe.execution_file_name,
       fe.execution_method_code, fcp.enabled_flag
  FROM fnd_concurrent_programs fcp, fnd_concurrent_programs_tl fcpt, fnd_executables fe
 WHERE fcpt.concurrent_program_id = fcp.concurrent_program_id
   AND fcpt.application_id = fcp.application_id
   AND fe.executable_id = fcp.executable_id
   AND fe.application_id = fcp.executable_application_id
   AND fcpt.language IN ('US','ESA')
   AND (UPPER(fcpt.user_concurrent_program_name) LIKE '%REMIT%'
        OR UPPER(fcp.concurrent_program_name) LIKE '%REMIT%'
        OR UPPER(fcpt.user_concurrent_program_name) LIKE '%WAYBILL%')
 ORDER BY fcp.concurrent_program_name, fcpt.language;

PROMPT >>> 2. Ultimas 60 ejecuciones (90 dias) de programas de remitos, con parametros
SELECT * FROM (
SELECT r.request_id, TO_CHAR(r.actual_start_date,'DD/MM/YYYY HH24:MI') inicio,
       fcp.concurrent_program_name, u.user_name, r.status_code, r.argument_text
  FROM fnd_concurrent_requests r, fnd_concurrent_programs fcp, fnd_concurrent_programs_tl fcpt, fnd_user u
 WHERE fcp.concurrent_program_id = r.concurrent_program_id
   AND fcp.application_id = r.program_application_id
   AND fcpt.concurrent_program_id = fcp.concurrent_program_id
   AND fcpt.application_id = fcp.application_id
   AND fcpt.language = 'US'
   AND u.user_id = r.requested_by
   AND r.request_date > SYSDATE - 90
   AND (UPPER(fcpt.user_concurrent_program_name) LIKE '%REMIT%'
        OR UPPER(fcp.concurrent_program_name) LIKE '%REMIT%')
 ORDER BY r.request_id DESC) WHERE ROWNUM <= 60;

PROMPT >>> 3. Mapeo DFF global de Origenes de Transaccion (JG_RA_BATCH_SOURCES)
SELECT descriptive_flex_context_code ctx, application_column_name col,
       end_user_column_name segmento, enabled_flag
  FROM fnd_descr_flex_column_usages
 WHERE descriptive_flexfield_name = 'JG_RA_BATCH_SOURCES'
 ORDER BY 1, column_seq_num;

PROMPT >>> 4. Origenes de transaccion AR con nombre remito o 9999/0033/0034 en atributos globales
SELECT org_id, batch_source_id, name, batch_source_type, status,
       TO_CHAR(start_date,'DD/MM/YYYY') desde, TO_CHAR(end_date,'DD/MM/YYYY') hasta,
       auto_trx_numbering_flag, global_attribute_category gac,
       global_attribute1 ga1, global_attribute2 ga2, global_attribute3 ga3, global_attribute4 ga4,
       global_attribute5 ga5, global_attribute6 ga6, global_attribute7 ga7, global_attribute8 ga8,
       global_attribute9 ga9, global_attribute10 ga10, global_attribute11 ga11, global_attribute12 ga12
  FROM ra_batch_sources_all
 WHERE UPPER(name) LIKE '%REMIT%'
    OR name LIKE '%9999%'
    OR INSTR('|'||global_attribute1||'|'||global_attribute2||'|'||global_attribute3||'|'||global_attribute4||'|'||
             global_attribute5||'|'||global_attribute6||'|'||global_attribute7||'|'||global_attribute8||'|'||
             global_attribute9||'|'||global_attribute10||'|'||global_attribute11||'|'||global_attribute12||'|','9999') > 0
    OR INSTR('|'||global_attribute1||'|'||global_attribute2||'|'||global_attribute3||'|'||global_attribute4||'|','|0033|') > 0
    OR INSTR('|'||global_attribute1||'|'||global_attribute2||'|'||global_attribute3||'|'||global_attribute4||'|','|0034|') > 0
 ORDER BY org_id, name;

PROMPT >>> 5. Lookups (JL/XX/remito) con codigos 9999 / 0033 / 0034
SELECT lookup_type, language, lookup_code, meaning, description, tag, enabled_flag,
       TO_CHAR(start_date_active,'DD/MM/YYYY') desde, TO_CHAR(end_date_active,'DD/MM/YYYY') hasta
  FROM fnd_lookup_values
 WHERE (lookup_type LIKE 'JL%' OR lookup_type LIKE 'XX%' OR UPPER(lookup_type) LIKE '%REMIT%')
   AND (lookup_code IN ('9999','0033','0034','33','34') OR meaning IN ('9999','0033','0034')
        OR UPPER(lookup_type) LIKE '%REMIT%')
 ORDER BY lookup_type, lookup_code, language;

PROMPT >>> 6. Juegos de valores remito / prefijo / CAI / punto de venta y sus valores
SELECT fvs.flex_value_set_name, fv.flex_value, fvt.description, fv.enabled_flag,
       TO_CHAR(fv.start_date_active,'DD/MM/YYYY') desde, TO_CHAR(fv.end_date_active,'DD/MM/YYYY') hasta,
       fv.attribute1, fv.attribute2, fv.attribute3, fv.attribute4, fv.attribute5
  FROM fnd_flex_value_sets fvs, fnd_flex_values fv, fnd_flex_values_tl fvt
 WHERE fv.flex_value_set_id = fvs.flex_value_set_id
   AND fvt.flex_value_id = fv.flex_value_id
   AND fvt.language = 'US'
   AND (UPPER(fvs.flex_value_set_name) LIKE '%REMIT%' OR UPPER(fvs.flex_value_set_name) LIKE '%PREFIJ%'
        OR UPPER(fvs.flex_value_set_name) LIKE '%CAI%' OR UPPER(fvs.flex_value_set_name) LIKE '%PUNTO%VENTA%'
        OR UPPER(fvs.flex_value_set_name) LIKE '%BRANCH%')
 ORDER BY 1, 2;

PROMPT >>> 7. Tablas/columnas custom o JL relacionadas a remito / prefijo / CAI
SELECT owner, table_name, column_name, data_type
  FROM dba_tab_columns
 WHERE owner IN ('BOLINF','XBOL','JL')
   AND table_name NOT LIKE 'BIN$%'
   AND (table_name LIKE '%REMIT%' OR column_name LIKE '%PREFIJ%' OR column_name LIKE '%CAI%'
        OR column_name LIKE '%REMIT%' OR column_name LIKE '%PTO%VTA%' OR column_name LIKE '%PUNTO%VENTA%')
 ORDER BY owner, table_name, column_id;

PROMPT >>> 8a. Objetos custom con REMIT en el nombre
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY') ult_ddl
  FROM dba_objects
 WHERE owner IN ('APPS','BOLINF')
   AND object_name LIKE '%REMIT%'
 ORDER BY owner, object_name, object_type;

PROMPT >>> 8b. Lineas de codigo custom (XX%) que mencionan 9999 o CAI
SELECT * FROM (
SELECT owner, name, type, line, SUBSTR(TRIM(text),1,200) texto
  FROM dba_source
 WHERE owner IN ('APPS','BOLINF')
   AND name LIKE 'XX%'
   AND ((INSTR(text,'9999') > 0 AND UPPER(name) LIKE '%REM%')
        OR (INSTR(UPPER(text),'CAI') > 0 AND UPPER(name) LIKE '%REM%')
        OR INSTR(text,'''9999''') > 0)
 ORDER BY owner, name, type, line) WHERE ROWNUM <= 300;

PROMPT >>> 9. Envios inter-org (RCV) ultimo ano: prefijos de numero usados
SELECT * FROM (
SELECT SUBSTR(shipment_num,1,7) prefijo, receipt_source_code, organization_id org_origen,
       ship_to_org_id org_destino, COUNT(*) cant,
       TO_CHAR(MIN(creation_date),'DD/MM/YYYY') primero, TO_CHAR(MAX(creation_date),'DD/MM/YYYY') ultimo,
       MAX(shipment_num) ej_max
  FROM rcv_shipment_headers
 WHERE creation_date > SYSDATE - 365
   AND receipt_source_code IN ('INVENTORY','INTERNAL ORDER')
 GROUP BY SUBSTR(shipment_num,1,7), receipt_source_code, organization_id, ship_to_org_id
 ORDER BY MAX(creation_date) DESC) WHERE ROWNUM <= 60;

PROMPT >>> 10. Entregas WSH ultimo ano: prefijos de nombre usados
SELECT * FROM (
SELECT SUBSTR(name,1,7) prefijo, organization_id, COUNT(*) cant,
       TO_CHAR(MIN(creation_date),'DD/MM/YYYY') primero, TO_CHAR(MAX(creation_date),'DD/MM/YYYY') ultimo,
       MAX(name) ej_max
  FROM wsh_new_deliveries
 WHERE creation_date > SYSDATE - 365
 GROUP BY SUBSTR(name,1,7), organization_id
 ORDER BY MAX(creation_date) DESC) WHERE ROWNUM <= 60;

PROMPT >>> 11. Secuencias de documento / categorias asociadas a remitos
SELECT c.application_id, c.code categoria, c.name, c.table_name,
       s.name secuencia, s.type, s.initial_value, a.set_of_books_id, a.method_code,
       TO_CHAR(a.start_date,'DD/MM/YYYY') desde, TO_CHAR(a.end_date,'DD/MM/YYYY') hasta
  FROM fnd_doc_sequence_categories c, fnd_doc_sequence_assignments a, fnd_document_sequences s
 WHERE a.category_code (+) = c.code
   AND a.application_id (+) = c.application_id
   AND s.doc_sequence_id (+) = a.doc_sequence_id
   AND (UPPER(c.name) LIKE '%REMIT%' OR UPPER(c.code) LIKE '%REMIT%' OR UPPER(s.name) LIKE '%REMIT%')
 ORDER BY c.code;

PROMPT ===== FIN =====
SPOOL OFF
