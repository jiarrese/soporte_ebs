-- =====================================================================
-- 27_diag_pdf_oc.sql   (APPS, TAAA1I)  -- F5 en Toad. Solo lectura.
-- Integración Sourced - PDF de la OC. Con "PO: Generar documentos de modificación" = Y,
-- la aprobación genera el PDF de la OC. Se busca si quedó guardado en la base (FND_LOBS)
-- o como salida de un concurrente, para las OC aprobadas de la prueba (227685 / 227686).
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\27_diag_pdf_oc.txt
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
COLUMN file_name    FORMAT A60
COLUMN content_type FORMAT A20
COLUMN programa     FORMAT A50
COLUMN argumentos   FORMAT A80
COLUMN outfile_name FORMAT A90
COLUMN entidad      FORMAT A20
COLUMN categoria    FORMAT A30
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\27_diag_pdf_oc.txt"

PROMPT >>> 1. PDF guardados en FND_LOBS con el número de OC en el nombre
SELECT file_id, file_name, file_content_type content_type, DBMS_LOB.getlength(file_data) bytes,
       upload_date, program_name, program_tag
  FROM fnd_lobs
 WHERE (file_name LIKE '%227685%' OR file_name LIKE '%227686%' OR file_name LIKE '%227687%')
 ORDER BY upload_date;

PROMPT >>> 2. Adjuntos de esas OC (cabecera)
SELECT ph.segment1 oc, ad.entity_name entidad, ct.user_name categoria, d.datatype_id,
       d.media_id, l.file_name, ad.creation_date
  FROM po_headers_all ph, fnd_attached_documents ad, fnd_documents d, fnd_document_categories_tl ct, fnd_lobs l
 WHERE ph.segment1 IN ('227685', '227686', '227687') AND ph.org_id = 83
   AND ad.entity_name IN ('PO_HEAD', 'PO_HEADERS')
   AND ad.pk1_value = TO_CHAR(ph.po_header_id)
   AND d.document_id = ad.document_id
   AND ct.category_id(+) = d.category_id AND ct.language(+) = 'US'
   AND l.file_id(+) = d.media_id
 ORDER BY 1;

PROMPT >>> 3. Concurrentes lanzados hoy por la aprobación de esas OC (PDF / comunicación)
SELECT r.request_id, p.user_concurrent_program_name programa, cp.concurrent_program_name,
       r.phase_code, r.status_code, r.argument_text argumentos, r.outfile_node_name, r.outfile_name,
       r.output_file_type, TO_CHAR(r.actual_completion_date, 'DD/MM HH24:MI') fin
  FROM fnd_concurrent_requests r, fnd_concurrent_programs cp, fnd_concurrent_programs_tl p
 WHERE r.request_date > TRUNC(SYSDATE) - 10
   AND cp.concurrent_program_id = r.concurrent_program_id AND cp.application_id = r.program_application_id
   AND p.concurrent_program_id = cp.concurrent_program_id AND p.application_id = cp.application_id
   AND p.language = 'US'
   AND (r.argument_text LIKE '%227685%' OR r.argument_text LIKE '%227686%' OR r.argument_text LIKE '%227687%'
        OR cp.concurrent_program_name IN ('POXPOPDF', 'POXPOFAX', 'POXPRPOP'))
 ORDER BY r.request_id;

PROMPT >>> 4. PDF de OC guardados por la aprobación en general (nombre y cantidad, últimos 30 días)
SELECT SUBSTR(file_name, 1, INSTR(file_name, '_', 1, 2)) prefijo, file_content_type content_type,
       program_name, COUNT(*) cantidad, MAX(upload_date) ultimo
  FROM fnd_lobs
 WHERE upload_date > SYSDATE - 30
   AND (file_name LIKE 'PO%.pdf' OR file_name LIKE 'PO%.PDF' OR program_name LIKE 'PO%')
 GROUP BY SUBSTR(file_name, 1, INSTR(file_name, '_', 1, 2)), file_content_type, program_name
 ORDER BY cantidad DESC;

PROMPT >>> 5. Perfiles de Compras que gobiernan la generación del PDF
SELECT o.profile_option_name, ot.user_profile_option_name, v.level_id, v.level_value, v.profile_option_value
  FROM fnd_profile_options o, fnd_profile_options_tl ot, fnd_profile_option_values v
 WHERE ot.profile_option_name = o.profile_option_name AND ot.language = 'US'
   AND (o.profile_option_name LIKE 'PO%PDF%' OR o.profile_option_name LIKE 'PO%AMEND%'
        OR o.profile_option_name LIKE 'PO%ARCHIV%' OR o.profile_option_name LIKE 'PO%COMMUNICAT%'
        OR o.profile_option_name LIKE 'PO%TERMS%' OR o.profile_option_name = 'POC_ENABLED')
   AND v.profile_option_id = o.profile_option_id AND v.application_id = o.application_id
 ORDER BY 1, 3;

PROMPT ===== FIN =====
SPOOL OFF
