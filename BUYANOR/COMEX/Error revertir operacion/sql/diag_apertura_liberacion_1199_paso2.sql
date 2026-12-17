-- =====================================================================
-- BUYANOR (ORG_ID 824) - COMEX custom - PASO 2 (correr despues de paso 1)
-- Abrir_Liberacion (XX_IM_DATOS_LIBERACIONES_PK, step 030) falla si hay filas en
-- xx_im_emb_lib_lin_recepciones con accounted_flag='N', inventory_flag='Y'
-- y destino INVENTORY. Se revisa esa tabla y quien actualiza el flag.
-- Recepcion 35185 / OC 32674 / org inv 1302. Solo lectura. F5 en TOAD.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 1500
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
COLUMN text FORMAT A200

SPOOL "D:\soporte_ebs\BUYANOR\COMEX\Error revertir operacion\salidas\diag_apertura_liberacion_1199_paso2.txt"

PROMPT >>> 1. Filas custom de recepciones vinculadas a la recepcion 35185
SELECT cellr.*
  FROM xx_im_emb_lib_lin_recepciones cellr
 WHERE cellr.rcv_transaction_id IN (
        SELECT rt.transaction_id
          FROM rcv_transactions rt, rcv_shipment_headers rsh
         WHERE rsh.shipment_header_id = rt.shipment_header_id
           AND rsh.receipt_num = '35185'
           AND rt.organization_id = 1302);

PROMPT >>> 2. Todas las filas de recepciones de la(s) liberacion(es) involucradas + tipo RCV
SELECT cell.liberacion_id, cellr.linea_liberacion_id, cellr.rcv_transaction_id,
       rt.transaction_type, rt.destination_type_code, rt.transaction_date,
       cellr.inventory_flag, cellr.accounted_flag, cellr.cantidad_recibida
  FROM xx_im_emb_lib_lin_recepciones cellr, xx_im_emb_liberacion_lineas cell, rcv_transactions rt
 WHERE cell.linea_liberacion_id = cellr.linea_liberacion_id
   AND rt.transaction_id (+) = cellr.rcv_transaction_id
   AND cell.liberacion_id IN (
        SELECT c2.liberacion_id
          FROM xx_im_emb_liberacion_lineas c2, xx_im_emb_lib_lin_recepciones r2,
               rcv_transactions rt2, rcv_shipment_headers rsh
         WHERE c2.linea_liberacion_id = r2.linea_liberacion_id
           AND rt2.transaction_id = r2.rcv_transaction_id
           AND rsh.shipment_header_id = rt2.shipment_header_id
           AND rsh.receipt_num = '35185'
           AND rt2.organization_id = 1302)
 ORDER BY cell.liberacion_id, cellr.linea_liberacion_id, cellr.rcv_transaction_id;

PROMPT >>> 3. Cabecera de la liberacion
SELECT l.*
  FROM xx_im_embarque_liberaciones l
 WHERE l.liberacion_id IN (
        SELECT c2.liberacion_id
          FROM xx_im_emb_liberacion_lineas c2, xx_im_emb_lib_lin_recepciones r2,
               rcv_transactions rt2, rcv_shipment_headers rsh
         WHERE c2.linea_liberacion_id = r2.linea_liberacion_id
           AND rt2.transaction_id = r2.rcv_transaction_id
           AND rsh.shipment_header_id = rt2.shipment_header_id
           AND rsh.receipt_num = '35185'
           AND rt2.organization_id = 1302);

PROMPT >>> 4. Columnas de las tablas custom de recepciones / liberaciones
SELECT owner, table_name, column_id, column_name, data_type
  FROM all_tab_columns
 WHERE table_name IN (SELECT NVL(s.table_name, o.object_name)
                        FROM all_objects o, all_synonyms s
                       WHERE o.object_name IN ('XX_IM_EMB_LIB_LIN_RECEPCIONES','XX_IM_EMB_LIBERACION_LINEAS','XX_IM_EMBARQUE_LIBERACIONES')
                         AND s.synonym_name (+) = o.object_name
                         AND s.owner (+) = o.owner)
 ORDER BY owner, table_name, column_id;

PROMPT >>> 5. Codigo custom que usa ACCOUNTED_FLAG (hits)
SELECT owner, name, type, line, TRIM(text) text
  FROM all_source
 WHERE UPPER(text) LIKE '%ACCOUNTED_FLAG%'
   AND name LIKE 'XX_IM%'
 ORDER BY owner, name, type, line;

PROMPT >>> 6. Contexto de cada hit (30 antes / 15 despues)
WITH hits AS (
  SELECT owner, name, type, line FROM all_source
   WHERE UPPER(text) LIKE '%ACCOUNTED_FLAG%' AND name LIKE 'XX_IM%'
     AND name <> 'XX_IM_DATOS_LIBERACIONES_PK')
SELECT DISTINCT s.owner, s.name, s.type, s.line, RTRIM(s.text, CHR(10)) text
  FROM all_source s, hits h
 WHERE s.owner = h.owner AND s.name = h.name AND s.type = h.type
   AND s.line BETWEEN h.line - 30 AND h.line + 15
 ORDER BY s.owner, s.name, s.type, s.line;

PROMPT >>> 7. Concurrentes que ejecutan paquetes XX_IM%
SELECT fcp.concurrent_program_name, fcpt.user_concurrent_program_name,
       fe.executable_name, fe.execution_file_name, fcp.enabled_flag
  FROM fnd_concurrent_programs fcp, fnd_concurrent_programs_tl fcpt, fnd_executables fe
 WHERE fcpt.concurrent_program_id = fcp.concurrent_program_id
   AND fcpt.application_id = fcp.application_id
   AND fcpt.language = 'ESA'
   AND fe.executable_id = fcp.executable_id
   AND fe.application_id = fcp.executable_application_id
   AND UPPER(fe.execution_file_name) LIKE 'XX_IM%'
 ORDER BY 2;

PROMPT >>> 8. Ultimas ejecuciones de esos concurrentes (60 dias)
SELECT fcr.request_id, fcpt.user_concurrent_program_name, fcr.actual_start_date,
       fcr.phase_code, fcr.status_code, fcr.argument_text
  FROM fnd_concurrent_requests fcr, fnd_concurrent_programs fcp,
       fnd_concurrent_programs_tl fcpt, fnd_executables fe
 WHERE fcp.concurrent_program_id = fcr.concurrent_program_id
   AND fcp.application_id = fcr.program_application_id
   AND fcpt.concurrent_program_id = fcp.concurrent_program_id
   AND fcpt.application_id = fcp.application_id
   AND fcpt.language = 'ESA'
   AND fe.executable_id = fcp.executable_id
   AND fe.application_id = fcp.executable_application_id
   AND UPPER(fe.execution_file_name) LIKE 'XX_IM%'
   AND fcr.request_date > SYSDATE - 60
 ORDER BY fcr.request_id DESC;

PROMPT ===== FIN =====
SPOOL OFF
