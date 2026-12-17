-- =====================================================================
-- TPR - Termino de pago vacio en OC aprobada por mail
-- Paso 3: alcance (solo lectura). Terminos cuya DESCRIPTION en US
-- esta vacia o difiere de ESA (lo que imprime XXPOCSTD en sesion AMERICAN).
-- Salida: "D:\soporte_ebs\TPR\PO\Medio pago en OC\salidas\tpr_paso3_terminos_desc_us.txt"
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\PO\Medio pago en OC\salidas\tpr_paso3_terminos_desc_us.txt"

COLUMN desc_esa FORMAT A60
COLUMN desc_us  FORMAT A60
COLUMN name_esa FORMAT A40

PROMPT >>> 1. Terminos con descripcion US vacia o distinta de ESA (y uso en OC ultimos 12 meses, todas las UO)
SELECT e.term_id, e.name name_esa, e.description desc_esa, u.description desc_us,
       CASE WHEN u.description IS NULL THEN 'VACIA' ELSE 'DISTINTA' END situacion,
       (SELECT COUNT(*) FROM po_headers_all ph
         WHERE ph.terms_id = e.term_id
           AND ph.creation_date >= ADD_MONTHS(SYSDATE,-12)) oc_12m
  FROM ap_terms_tl e, ap_terms_tl u
 WHERE e.language = 'ESA'
   AND u.language = 'US'
   AND u.term_id  = e.term_id
   AND NVL(u.description,'#') <> NVL(e.description,'#')
 ORDER BY oc_12m DESC, e.name;

PROMPT >>> 2. Impresiones XXPOCSTD de los ultimos 30 dias por idioma (cuantas salen en AMERICAN)
SELECT r.nls_language, COUNT(*) cant
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id        = r.program_application_id
   AND p.concurrent_program_name = 'XXPOCSTD'
   AND r.request_date >= SYSDATE - 30
 GROUP BY r.nls_language;

PROMPT ===== FIN =====
SPOOL OFF
