-- =====================================================================
-- RENOPACK - Diagnostico: consumos RRF de OCT-26 que no llegan a GL
-- Caso: ADHESI_01_3, 31/10/2026 06:09:11, -36 Kg, cta 30.90101003.97.00602.1698.00
-- Solo lectura. Ejecutar con F5 en TOAD.
-- Salida: D:\soporte_ebs\RENOPACK\OPM\Error en conta\salidas\diag_opm_conta_rrf_oct26.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 600
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\RENOPACK\OPM\Error en conta\salidas\diag_opm_conta_rrf_oct26.txt"

PROMPT >>> 1. Transacciones de OCT-26 del articulo ADHESI_01_3
SELECT mmt.transaction_id, mmt.organization_id, mp.organization_code,
       TO_CHAR(mmt.transaction_date,'DD/MM/YYYY HH24:MI:SS') fecha_trx,
       mmt.transaction_quantity cant, mmt.transaction_uom uom,
       mtt.transaction_type_name tipo, mmt.transaction_source_type_id src_type,
       gcc.concatenated_segments cuenta, mmt.opm_costed_flag, mmt.costed_flag,
       TO_CHAR(mmt.creation_date,'DD/MM/YYYY HH24:MI:SS') creada
  FROM mtl_material_transactions mmt, mtl_system_items_b msi, mtl_parameters mp,
       mtl_transaction_types mtt, gl_code_combinations_kfv gcc
 WHERE msi.inventory_item_id = mmt.inventory_item_id
   AND msi.organization_id   = mmt.organization_id
   AND mp.organization_id    = mmt.organization_id
   AND mtt.transaction_type_id = mmt.transaction_type_id
   AND gcc.code_combination_id(+) = mmt.distribution_account_id
   AND msi.segment1 = 'ADHESI_01_3'
   AND mmt.transaction_date >= TO_DATE('01/10/2026','DD/MM/YYYY')
   AND mmt.transaction_date <  TO_DATE('01/11/2026','DD/MM/YYYY')
 ORDER BY mmt.transaction_date;

PROMPT >>> 2. Extract del Pre-Procesador OPM (GMF_XLA_EXTRACT_HEADERS) para esas transacciones
SELECT h.*
  FROM gmf_xla_extract_headers h
 WHERE h.transaction_id IN (
       SELECT mmt.transaction_id
         FROM mtl_material_transactions mmt, mtl_system_items_b msi
        WHERE msi.inventory_item_id = mmt.inventory_item_id
          AND msi.organization_id   = mmt.organization_id
          AND msi.segment1 = 'ADHESI_01_3'
          AND mmt.transaction_date >= TO_DATE('01/10/2026','DD/MM/YYYY')
          AND mmt.transaction_date <  TO_DATE('01/11/2026','DD/MM/YYYY'));

PROMPT >>> 3. Eventos XLA (app 555) y asientos SLA
SELECT e.event_id, e.entity_id, e.event_type_code,
       TO_CHAR(e.event_date,'DD/MM/YYYY') event_date,
       e.event_status_code, e.process_status_code, e.on_hold_flag,
       ah.ae_header_id, ah.ledger_id, TO_CHAR(ah.accounting_date,'DD/MM/YYYY') acc_date,
       ah.period_name, ah.accounting_entry_status_code acc_status,
       ah.gl_transfer_status_code gl_transf, ah.group_id
  FROM xla_events e, xla_ae_headers ah
 WHERE e.application_id = 555
   AND ah.application_id(+) = 555
   AND ah.event_id(+) = e.event_id
   AND e.event_id IN (
       SELECT h.event_id FROM gmf_xla_extract_headers h
        WHERE h.transaction_id IN (
              SELECT mmt.transaction_id
                FROM mtl_material_transactions mmt, mtl_system_items_b msi
               WHERE msi.inventory_item_id = mmt.inventory_item_id
                 AND msi.organization_id   = mmt.organization_id
                 AND msi.segment1 = 'ADHESI_01_3'
                 AND mmt.transaction_date >= TO_DATE('01/10/2026','DD/MM/YYYY')
                 AND mmt.transaction_date <  TO_DATE('01/11/2026','DD/MM/YYYY')))
 ORDER BY e.event_id;

PROMPT >>> 4. Errores de contabilizacion XLA de esos eventos
SELECT ae.event_id, ae.message_number, ae.encoded_msg
  FROM xla_accounting_errors ae
 WHERE ae.application_id = 555
   AND ae.event_id IN (
       SELECT h.event_id FROM gmf_xla_extract_headers h
        WHERE h.transaction_id IN (
              SELECT mmt.transaction_id
                FROM mtl_material_transactions mmt, mtl_system_items_b msi
               WHERE msi.inventory_item_id = mmt.inventory_item_id
                 AND msi.organization_id   = mmt.organization_id
                 AND msi.segment1 = 'ADHESI_01_3'
                 AND mmt.transaction_date >= TO_DATE('01/10/2026','DD/MM/YYYY')
                 AND mmt.transaction_date <  TO_DATE('01/11/2026','DD/MM/YYYY')));

PROMPT >>> 5. Costo del articulo (GL_ITEM_CST) por periodo de costo SEP-NOV 2026
SELECT c.organization_id, ps.period_code, ps.period_status, c.cost_type_id,
       ps.legal_entity_id, c.acctg_cost
  FROM gl_item_cst c, gmf_period_statuses ps, mtl_system_items_b msi
 WHERE ps.period_id = c.period_id
   AND ps.cost_type_id = c.cost_type_id
   AND msi.inventory_item_id = c.inventory_item_id
   AND msi.organization_id   = c.organization_id
   AND msi.segment1 = 'ADHESI_01_3'
   AND ps.start_date >= TO_DATE('01/09/2026','DD/MM/YYYY')
   AND ps.start_date <  TO_DATE('01/12/2026','DD/MM/YYYY')
 ORDER BY c.organization_id, ps.start_date;

PROMPT >>> 6. Estado de periodos de costo OPM (GMF_PERIOD_STATUSES) SEP-NOV 2026
SELECT ps.legal_entity_id, ps.cost_type_id, ps.calendar_code, ps.period_code,
       TO_CHAR(ps.start_date,'DD/MM/YYYY') desde, TO_CHAR(ps.end_date,'DD/MM/YYYY HH24:MI:SS') hasta,
       ps.period_status
  FROM gmf_period_statuses ps
 WHERE ps.start_date >= TO_DATE('01/09/2026','DD/MM/YYYY')
   AND ps.start_date <  TO_DATE('01/12/2026','DD/MM/YYYY')
 ORDER BY ps.legal_entity_id, ps.cost_type_id, ps.start_date;

PROMPT >>> 7. Alcance: todas las transacciones OCT-26 de la(s) org(s) del articulo, por tipo y estado contable
SELECT mmt.organization_id, mtt.transaction_type_name tipo,
       COUNT(DISTINCT mmt.transaction_id) total,
       COUNT(DISTINCT CASE WHEN h.header_id IS NULL THEN mmt.transaction_id END) sin_preproc,
       COUNT(DISTINCT CASE WHEN h.header_id IS NOT NULL AND NVL(e.event_status_code,'X') <> 'P'
                           THEN mmt.transaction_id END) preproc_sin_final,
       COUNT(DISTINCT CASE WHEN e.event_status_code = 'P' THEN mmt.transaction_id END) contab_final
  FROM mtl_material_transactions mmt, mtl_transaction_types mtt,
       gmf_xla_extract_headers h, xla_events e
 WHERE mtt.transaction_type_id = mmt.transaction_type_id
   AND h.transaction_id(+) = mmt.transaction_id
   AND h.entity_code(+) = 'INVENTORY'
   AND e.event_id(+) = h.event_id
   AND e.application_id(+) = 555
   AND mmt.transaction_date >= TO_DATE('01/10/2026','DD/MM/YYYY')
   AND mmt.transaction_date <  TO_DATE('01/11/2026','DD/MM/YYYY')
   AND mmt.organization_id IN (
       SELECT DISTINCT mmt2.organization_id
         FROM mtl_material_transactions mmt2, mtl_system_items_b msi
        WHERE msi.inventory_item_id = mmt2.inventory_item_id
          AND msi.organization_id   = mmt2.organization_id
          AND msi.segment1 = 'ADHESI_01_3'
          AND mmt2.transaction_date >= TO_DATE('01/10/2026','DD/MM/YYYY')
          AND mmt2.transaction_date <  TO_DATE('01/11/2026','DD/MM/YYYY'))
 GROUP BY mmt.organization_id, mtt.transaction_type_name
 ORDER BY mmt.organization_id, mtt.transaction_type_name;

PROMPT >>> 8. Ejecuciones recientes (desde 25/10) de Pre-Procesador / Cost Update / Crear Contabilidad / Transferencia
SELECT r.request_id, p.user_concurrent_program_name programa,
       r.phase_code, r.status_code, u.user_name,
       TO_CHAR(r.actual_start_date,'DD/MM/YYYY HH24:MI') inicio,
       r.argument_text
  FROM fnd_concurrent_requests r, fnd_concurrent_programs_tl p, fnd_user u
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id = r.program_application_id
   AND p.language = USERENV('LANG')
   AND u.user_id = r.requested_by
   AND r.request_date >= TO_DATE('25/10/2026','DD/MM/YYYY')
   AND (   UPPER(p.user_concurrent_program_name) LIKE '%PRE-PROC%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%PREPROC%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%PRE-PROCES%'
        OR UPPER(p.user_concurrent_program_name) LIKE 'COST UPDATE%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%SUBLEDGER%'
        OR UPPER(p.user_concurrent_program_name) LIKE 'CREAR CONTABILIDAD%'
        OR UPPER(p.user_concurrent_program_name) LIKE 'PROGRAMA CONTABLE%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%TRANSFER%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%IMPORTA%DIARIO%')
   AND (r.argument_text LIKE '%Renopack%' OR r.argument_text LIKE '-r%' OR r.argument_text LIKE '555%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%PRE%PROC%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%SUBLEDGER%')
 ORDER BY r.request_id;

PROMPT ===== FIN =====
SPOOL OFF
