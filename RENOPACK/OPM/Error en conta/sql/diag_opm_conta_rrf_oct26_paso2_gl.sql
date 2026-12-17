-- =====================================================================
-- RENOPACK - Paso 2: estado en GL de los asientos OPM OCT-26 (group_id 2801404)
-- Correr despues de diag_opm_conta_rrf_oct26.sql. Solo lectura. F5 en TOAD.
-- Salida: D:\soporte_ebs\RENOPACK\OPM\Error en conta\salidas\diag_opm_conta_rrf_oct26_paso2_gl.txt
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
SPOOL "D:\soporte_ebs\RENOPACK\OPM\Error en conta\salidas\diag_opm_conta_rrf_oct26_paso2_gl.txt"

PROMPT >>> 1. Lineas SLA del vale 128749460 (ae_header 290443784 / 290443848)
SELECT l.ae_header_id, l.ae_line_num, l.accounting_class_code, gcc.concatenated_segments cuenta,
       l.accounted_dr, l.accounted_cr, l.gl_sl_link_id, l.gl_sl_link_table
  FROM xla_ae_lines l, gl_code_combinations_kfv gcc
 WHERE l.application_id = 555
   AND l.ae_header_id IN (290443784, 290443848)
   AND gcc.code_combination_id = l.code_combination_id
 ORDER BY l.ae_header_id, l.ae_line_num;

PROMPT >>> 2. Diarios GL que recibieron esas lineas (via GL_IMPORT_REFERENCES)
SELECT DISTINCT jb.name lote, jb.status lote_status, jh.je_header_id, jh.name diario,
       jh.ledger_id, jh.period_name, jh.je_source, jh.je_category, jh.status je_status,
       jh.actual_flag, TO_CHAR(jh.posted_date,'DD/MM/YYYY HH24:MI') posted_date
  FROM xla_ae_lines l, gl_import_references gir, gl_je_headers jh, gl_je_batches jb
 WHERE l.application_id = 555
   AND l.ae_header_id IN (290443784, 290443848)
   AND gir.gl_sl_link_id = l.gl_sl_link_id
   AND gir.gl_sl_link_table = l.gl_sl_link_table
   AND jh.je_header_id = gir.je_header_id
   AND jb.je_batch_id = jh.je_batch_id;

PROMPT >>> 3. Todos los lotes/diarios GL del group_id 2801404
SELECT jb.je_batch_id, jb.name lote, jb.status lote_status, jh.je_header_id, jh.name diario,
       jh.ledger_id, jh.period_name, jh.je_category, jh.status je_status,
       jh.running_total_accounted_dr dr, jh.running_total_accounted_cr cr,
       TO_CHAR(jh.creation_date,'DD/MM/YYYY HH24:MI') creado,
       TO_CHAR(jh.posted_date,'DD/MM/YYYY HH24:MI') posted_date
  FROM gl_je_batches jb, gl_je_headers jh
 WHERE jh.je_batch_id = jb.je_batch_id
   AND jb.group_id = 2801404
 ORDER BY jb.je_batch_id, jh.je_header_id;

PROMPT >>> 4. Remanente en GL_INTERFACE para group_id 2801404 (deberia estar vacio)
SELECT gi.status, gi.ledger_id, gi.user_je_source_name, gi.user_je_category_name,
       gi.accounting_date, COUNT(*) lineas,
       SUM(gi.accounted_dr) dr, SUM(gi.accounted_cr) cr
  FROM gl_interface gi
 WHERE gi.group_id = 2801404
 GROUP BY gi.status, gi.ledger_id, gi.user_je_source_name, gi.user_je_category_name, gi.accounting_date;

PROMPT >>> 5. Diarios OPM (origen Process Manufacturing) OCT-26 ledgers 14217/14219 por estado
SELECT jh.ledger_id, jh.je_source, jh.je_category, jh.status je_status,
       COUNT(*) diarios, SUM(jh.running_total_accounted_dr) dr
  FROM gl_je_headers jh
 WHERE jh.ledger_id IN (14217, 14219)
   AND jh.period_name = 'OCT-26'
   AND jh.je_source IN (SELECT je_source_name FROM gl_je_sources
                         WHERE UPPER(user_je_source_name) LIKE '%PROCESS%'
                            OR UPPER(user_je_source_name) LIKE '%OPM%'
                            OR UPPER(user_je_source_name) LIKE '%PROCESO%')
 GROUP BY jh.ledger_id, jh.je_source, jh.je_category, jh.status
 ORDER BY jh.ledger_id, jh.je_category, jh.status;

PROMPT >>> 6. Ledgers 14217 / 14219
SELECT ledger_id, name, ledger_category_code, currency_code
  FROM gl_ledgers
 WHERE ledger_id IN (14217, 14219);

PROMPT ===== FIN =====
SPOOL OFF
