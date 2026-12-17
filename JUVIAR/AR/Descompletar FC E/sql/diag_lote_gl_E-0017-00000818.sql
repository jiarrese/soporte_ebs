-- =====================================================================
-- JUVIAR (org_id 164) - Lote GL de la FC E-0017-00000818 (customer_trx_id 10112635)
-- Solo lectura. Correr con F5 en TOAD.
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
SPOOL "D:\soporte_ebs\JUVIAR\AR\Descompletar FC E\salidas\diag_lote_gl_E-0017-00000818.txt"

PROMPT >>> 1. Lote / asiento GL vinculado (via gl_import_references)
SELECT DISTINCT b.je_batch_id, b.name batch_name, b.status batch_status,
       b.default_period_name, b.posted_date,
       h.je_header_id, h.name je_name, h.ledger_id, h.je_source, h.je_category,
       h.status je_status, h.currency_code, h.running_total_dr, h.running_total_cr,
       xh.ae_header_id, xh.group_id
  FROM xla_ae_headers xh, xla_ae_lines xl, gl_import_references gir,
       gl_je_headers h, gl_je_batches b
 WHERE xh.application_id = 222
   AND xh.event_id = 133675789
   AND xl.application_id = xh.application_id
   AND xl.ae_header_id = xh.ae_header_id
   AND gir.gl_sl_link_id = xl.gl_sl_link_id
   AND gir.gl_sl_link_table = xl.gl_sl_link_table
   AND h.je_header_id = gir.je_header_id
   AND b.je_batch_id = h.je_batch_id
 ORDER BY h.ledger_id;

PROMPT >>> 2. Si no aparece arriba: pendiente en GL_INTERFACE por group_id
SELECT gi.group_id, gi.ledger_id, gi.status, gi.user_je_source_name, gi.reference1, gi.date_created, COUNT(*) filas
  FROM gl_interface gi
 WHERE gi.group_id IN (SELECT xh.group_id FROM xla_ae_headers xh
                        WHERE xh.application_id = 222 AND xh.event_id = 133675789)
 GROUP BY gi.group_id, gi.ledger_id, gi.status, gi.user_je_source_name, gi.reference1, gi.date_created;

PROMPT ===== FIN =====
SPOOL OFF
