/* =====================================================================
   AUDITORIA VICENTIN - Journal Entries Testing (NIA 240)
   PASO 1 de 2: RELEVAMIENTO (solo lectura)
   - Version EBS / instancia
   - Ledgers, relaciones (secundarios / ALC MRC), entidades legales y UOs
   - Journal Approval: flag por ledger, origenes con aprobacion, historia
   - Periodos 01/11/2025 - 31/10/2026 y volumen + totales por ledger/periodo
   - Ejecuciones del reporte Diario (para identificar ledger rubricado)
   Correr con F5 en TOAD. Salida: ..\salidas\paso1_relevamiento_auditoria.txt
   PASO 2 (extraccion pipe por tabla y sociedad) se arma con este resultado.
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 1000
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\paso1_relevamiento_auditoria.txt

PROMPT >>> 1. VERSION EBS / BASE
SELECT 'EBS release: ' || release_name || ' | instancia: ' || applications_system_name AS info
  FROM fnd_product_groups;
SELECT banner FROM v$version;
SELECT 'DB name: ' || name || ' | fecha: ' || TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') AS info FROM v$database;

PROMPT >>> 2. LEDGERS (GL_LEDGERS)
SELECT ledger_id || ' | ' || name || ' | ' || short_name || ' | cat=' || ledger_category_code
       || ' | mon=' || currency_code || ' | cal=' || period_set_name || ' | coa=' || chart_of_accounts_id
       || ' | JE_APPROVAL=' || NVL(enable_je_approval_flag,'N')
       || ' | config_id=' || configuration_id
       || ' | creado=' || TO_CHAR(creation_date,'DD/MM/YYYY')
       || ' | ult_upd=' || TO_CHAR(last_update_date,'DD/MM/YYYY HH24:MI:SS') AS ledger
  FROM gl_ledgers
 ORDER BY ledger_id;

PROMPT >>> 3. RELACIONES ENTRE LEDGERS (secundarios / reporting currency)
SELECT source_ledger_id || ' -> ' || target_ledger_id || ' | ' || target_ledger_name
       || ' | cat=' || target_ledger_category_code || ' | tipo=' || relationship_type_code
       || ' | mon=' || target_currency_code || ' | habilitada=' || relationship_enabled_flag
       || ' | appl=' || application_id AS relacion
  FROM gl_ledger_relationships
 WHERE application_id = 101
 ORDER BY source_ledger_id, target_ledger_id;

PROMPT >>> 4. ENTIDADES LEGALES POR LEDGER (CUIT)
SELECT gl.ledger_id || ' | ' || gl.name || ' | LE ' || xep.legal_entity_id || ' | ' || xep.name
       || ' | id=' || xep.legal_entity_identifier AS le
  FROM gl_ledgers gl, gl_ledger_config_details gcd, xle_entity_profiles xep
 WHERE gcd.configuration_id = gl.configuration_id
   AND gcd.object_type_code = 'LEGAL_ENTITY'
   AND gcd.object_id        = xep.legal_entity_id
 ORDER BY gl.ledger_id;

PROMPT >>> 5. UNIDADES OPERATIVAS -> LEDGER
SELECT organization_id || ' | ' || name || ' | ledger=' || set_of_books_id
       || ' | LE=' || default_legal_context_id || ' | hasta=' || TO_CHAR(date_to,'DD/MM/YYYY') AS uo
  FROM hr_operating_units
 ORDER BY set_of_books_id, organization_id;

PROMPT >>> 6. ORIGENES CON APROBACION DE ASIENTOS (GL_JE_SOURCES_TL.JOURNAL_APPROVAL_FLAG = Y)
SELECT je_source_name || ' | ' || user_je_source_name || ' | ult_upd=' || TO_CHAR(last_update_date,'DD/MM/YYYY') AS origen
  FROM gl_je_sources_tl
 WHERE language = USERENV('LANG')
   AND journal_approval_flag = 'Y'
 ORDER BY je_source_name;

PROMPT >>> 7. HISTORIA DE APROBACION DE LOTES POR LEDGER (estado, cantidad, primera/ultima fecha)
PROMPT     (A=Aprobado I=En proceso J=Rechazado R=Requerido V=Fallo validacion Z=N/A)
SELECT h.ledger_id || ' | aprob=' || NVL(b.approval_status_code,'-')
       || ' | lotes=' || COUNT(DISTINCT b.je_batch_id)
       || ' | primero=' || TO_CHAR(MIN(b.creation_date),'DD/MM/YYYY')
       || ' | ultimo=' || TO_CHAR(MAX(b.creation_date),'DD/MM/YYYY') AS aprobacion
  FROM gl_je_batches b, gl_je_headers h
 WHERE h.je_batch_id = b.je_batch_id
   AND h.actual_flag = 'A'
 GROUP BY h.ledger_id, b.approval_status_code
 ORDER BY h.ledger_id, b.approval_status_code;

PROMPT >>> 8. PERIODOS GL EN RANGO 01/11/2025 - 31/10/2026 (incluye ajuste)
SELECT ps.ledger_id || ' | ' || ps.period_name || ' | ' || TO_CHAR(ps.start_date,'DD/MM/YYYY')
       || ' - ' || TO_CHAR(ps.end_date,'DD/MM/YYYY') || ' | ajuste=' || ps.adjustment_period_flag
       || ' | estado=' || ps.closing_status || ' | eff_num=' || ps.effective_period_num AS periodo
  FROM gl_period_statuses ps
 WHERE ps.application_id = 101
   AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY')
   AND ps.end_date   >= TO_DATE('01/11/2025','DD/MM/YYYY')
 ORDER BY ps.ledger_id, ps.effective_period_num;

PROMPT >>> 9. VOLUMEN Y TOTALES POR LEDGER / PERIODO (ACTUAL_FLAG=A, todos los estados)
SELECT h.ledger_id || ' | ' || h.period_name
       || ' | asientos=' || COUNT(DISTINCT h.je_header_id)
       || ' | lineas=' || COUNT(*)
       || ' | no_contab=' || COUNT(DISTINCT DECODE(h.status,'P',NULL,h.je_header_id))
       || ' | acc_dr=' || TO_CHAR(SUM(NVL(l.accounted_dr,0)),'FM999999999999999990.00')
       || ' | acc_cr=' || TO_CHAR(SUM(NVL(l.accounted_cr,0)),'FM999999999999999990.00') AS volumen
  FROM gl_je_headers h, gl_je_lines l, gl_period_statuses ps
 WHERE l.je_header_id   = h.je_header_id
   AND h.actual_flag    = 'A'
   AND ps.application_id = 101
   AND ps.ledger_id     = h.ledger_id
   AND ps.period_name   = h.period_name
   AND ps.start_date   <= TO_DATE('31/10/2026','DD/MM/YYYY')
   AND ps.end_date     >= TO_DATE('01/11/2025','DD/MM/YYYY')
 GROUP BY h.ledger_id, ps.effective_period_num, h.period_name
 ORDER BY h.ledger_id, ps.effective_period_num;

PROMPT >>> 10. EJECUCIONES DE REPORTES "DIARIO" (ultimos 400 dias) - para ver ledger rubricado
SELECT * FROM (
SELECT TO_CHAR(r.actual_start_date,'DD/MM/YYYY HH24:MI') || ' | ' || p.concurrent_program_name
       || ' | ' || pt.user_concurrent_program_name || ' | user=' || u.user_name
       || ' | args=' || r.argument_text AS ejecucion
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, fnd_user u
 WHERE p.concurrent_program_id  = r.concurrent_program_id
   AND p.application_id         = r.program_application_id
   AND pt.concurrent_program_id = p.concurrent_program_id
   AND pt.application_id        = p.application_id
   AND pt.language              = USERENV('LANG')
   AND u.user_id                = r.requested_by
   AND (UPPER(pt.user_concurrent_program_name) LIKE '%DIARIO%' OR p.concurrent_program_name LIKE '%DIARIO%')
   AND r.request_date > SYSDATE - 400
 ORDER BY r.actual_start_date DESC)
 WHERE ROWNUM <= 60;

PROMPT ===== FIN =====
SPOOL OFF
