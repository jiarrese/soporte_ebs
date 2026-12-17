-- Que ejecutable/RDF corre cada concurrente de remitos + UO de la org 2060
-- Correr con F5 en TOAD. Salida: salidas\diag_conc_remitos.txt
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\OM\Impresion Remito UTF\salidas\diag_conc_remitos.txt"

PROMPT >>> 1. Concurrentes de remitos y su ejecutable
SELECT DISTINCT cpt.user_concurrent_program_name, cp.concurrent_program_name short_name,
       a.application_short_name app, e.executable_name, e.execution_file_name,
       e.execution_method_code, cp.output_file_type, cp.enabled_flag
FROM   fnd_concurrent_programs cp, fnd_concurrent_programs_tl cpt,
       fnd_executables e, fnd_application a
WHERE  cpt.concurrent_program_id = cp.concurrent_program_id
AND    cpt.application_id        = cp.application_id
AND    cpt.language IN ('ESA','US')
AND    cp.executable_id             = e.executable_id
AND    cp.executable_application_id = e.application_id
AND    e.application_id             = a.application_id
AND   (UPPER(cpt.user_concurrent_program_name) LIKE '%REMITO%'
       OR UPPER(e.execution_file_name) IN ('XXOMINVRB','XXXMLREM'))
ORDER  BY 1;

PROMPT >>> 2. Ultimas ejecuciones de la Impresion Automatica BUY-PostScript
SELECT * FROM (
  SELECT r.request_id, r.actual_start_date, r.phase_code, r.status_code,
         r.argument_text, r.outfile_name
  FROM   fnd_concurrent_requests r
  WHERE  (r.concurrent_program_id, r.program_application_id) IN
         (SELECT cpt.concurrent_program_id, cpt.application_id
          FROM   fnd_concurrent_programs_tl cpt
          WHERE  UPPER(cpt.user_concurrent_program_name) LIKE '%IMPRESION AUTOMATICA DE REMITOS CLIENTES%BUY%')
  ORDER  BY r.request_id DESC
) WHERE ROWNUM <= 10;

PROMPT >>> 3. UO de la organizacion de inventario 2060
SELECT hoi.organization_id inv_org_id, hoi.org_information3 operating_unit_id
FROM   hr_organization_information hoi
WHERE  hoi.organization_id = 2060
AND    hoi.org_information_context = 'Accounting Information';

PROMPT >>> 4. UOM UTF y Un
SELECT uom_code, unit_of_measure, uom_class, base_uom_flag, disable_date, language
FROM   mtl_units_of_measure_tl
WHERE  uom_code IN ('UTF','Un')
AND    language IN ('ESA','US');

PROMPT ===== FIN =====
SPOOL OFF
