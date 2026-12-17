-- =====================================================================
-- 33_test_ver_resultado.sql   (APPS, TAAA1I)  -- F5 en Toad. Solo lectura.
-- Prueba punta a punta (paso 3): resultado de la corrida del concurrente XX_SRC_PO_IMP
-- (la última), su salida, y el estado de la OC en la integración, en EBS y del PDF.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\33_test_ver_resultado.txt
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
SET LONG 100000
SET LONGCHUNKSIZE 100000
COLUMN programa      FORMAT A40
COLUMN argumentos    FORMAT A40
COLUMN completion    FORMAT A60
COLUMN salida        FORMAT A250
COLUMN error_message FORMAT A100
COLUMN pdf_error     FORMAT A100
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\33_test_ver_resultado.txt"

PROMPT >>> 1. Últimas corridas de XX_SRC_PO_IMP y de XXPOCSTD (PDF) de hoy
SELECT r.request_id, cp.concurrent_program_name programa, r.phase_code, r.status_code,
       TO_CHAR(r.actual_start_date, 'HH24:MI:SS') inicio, TO_CHAR(r.actual_completion_date, 'HH24:MI:SS') fin,
       SUBSTR(r.argument_text, 1, 40) argumentos, SUBSTR(r.completion_text, 1, 60) completion,
       r.outfile_node_name
  FROM fnd_concurrent_requests r, fnd_concurrent_programs cp
 WHERE cp.concurrent_program_id = r.concurrent_program_id AND cp.application_id = r.program_application_id
   AND cp.concurrent_program_name IN ('XX_SRC_PO_IMP', 'XXPOCSTD')
   AND r.request_date > TRUNC(SYSDATE)
 ORDER BY r.request_id DESC;

PROMPT >>> 2. Salida de la última corrida de XX_SRC_PO_IMP (leída por DIR_OUT)
VARIABLE salida CLOB
DECLARE
  l_file  VARCHAR2(200);
  l_bf    BFILE;
  l_dest  INTEGER := 1;
  l_src   INTEGER := 1;
  l_ctx   INTEGER := DBMS_LOB.default_lang_ctx;
  l_warn  INTEGER;
  l_c     CLOB;
BEGIN
  SELECT SUBSTR(outfile_name, INSTR(outfile_name, '/', -1) + 1) INTO l_file
    FROM (SELECT r.outfile_name
            FROM fnd_concurrent_requests r, fnd_concurrent_programs cp
           WHERE cp.concurrent_program_id = r.concurrent_program_id AND cp.application_id = r.program_application_id
             AND cp.concurrent_program_name = 'XX_SRC_PO_IMP' AND r.phase_code = 'C'
           ORDER BY r.request_id DESC)
   WHERE ROWNUM = 1;
  l_bf := BFILENAME('DIR_OUT', l_file);
  IF DBMS_LOB.fileexists(l_bf) = 1 THEN
    DBMS_LOB.createtemporary(l_c, TRUE);
    DBMS_LOB.fileopen(l_bf, DBMS_LOB.file_readonly);
    DBMS_LOB.loadclobfromfile(l_c, l_bf, DBMS_LOB.lobmaxsize, l_dest, l_src, NLS_CHARSET_ID('WE8ISO8859P1'), l_ctx, l_warn);
    DBMS_LOB.fileclose(l_bf);
    :salida := l_c;
  ELSE
    :salida := 'No se encuentra ' || l_file || ' en DIR_OUT';
  END IF;
EXCEPTION
  WHEN OTHERS THEN :salida := 'ERROR: ' || SQLERRM;
END;
/
PRINT salida

PROMPT >>> 3. OC en la integración (XX_SRC_PO_RESULT_V)
SELECT sourced_po_id, sourced_code, process_status, ebs_segment1, ebs_auth_status, accion_pendiente,
       pdf_pendiente, pdf_status, SUBSTR(pdf_error, 1, 100) pdf_error, SUBSTR(error_message, 1, 100) error_message
  FROM bolinf.xx_src_po_result_v
 ORDER BY sourced_po_id;

PROMPT >>> 4. Líneas y match con la SC
SELECT l.sourced_po_id, l.line_num, l.external_line_id, l.requisition_line_id, l.quantity, l.unit_price,
       l.process_status, SUBSTR(l.error_message, 1, 100) error_message
  FROM bolinf.xx_src_po_lines l
 ORDER BY l.sourced_po_id, l.line_num;

PROMPT >>> 5. OC creada en EBS
SELECT x.code, ph.segment1 oc, ph.authorization_status, ph.currency_code, pv.vendor_name proveedor,
       p.full_name comprador, ph.comments
  FROM bolinf.xx_src_po_headers x, po_headers_all ph, ap_suppliers pv, per_all_people_f p
 WHERE ph.po_header_id = x.ebs_po_header_id
   AND pv.vendor_id = ph.vendor_id
   AND p.person_id(+) = ph.agent_id
   AND TRUNC(SYSDATE) BETWEEN p.effective_start_date(+) AND p.effective_end_date(+);

PROMPT >>> 6. PDF (XX_SRC_PO_PDF_V)
SELECT sourced_po_id, sourced_code, ebs_segment1, pdf_file_name, pdf_bytes
  FROM bolinf.xx_src_po_pdf_v;

PROMPT ===== FIN =====
SPOOL OFF
