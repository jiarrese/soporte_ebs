/* =====================================================================
   AUDITORIA - Journal Entries Testing (NIA 240)
   PASO ADICIONAL: EXTRACCION RENOPACK_AXI - LEDGER 14220 (AXI - ajustado por inflacion)
   Los maestros (COMUN) ya estan extraidos con paso2a; este script es independiente.
   Correr con F5 en TOAD (o en SQL*Plus: @paso3_axi_renopack.sql).
   Antes de correr crear la carpeta: D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\RENOPACK_AXI
   Rango: periodos GL que se superponen con 01/11/2025 - 31/10/2026
          (incluye AJU1-25 y AJU2-26), ACTUAL_FLAG = 'A', todos los estados,
          cualquier fecha de creacion (incluye asientos posteriores al cierre).
   Salidas (texto delimitado por |, UTF-8, con encabezado):
     gl_je_headers_RENOPACK_AXI.txt / gl_je_lines_RENOPACK_AXI.txt / gl_je_batches_RENOPACK_AXI.txt
     gl_balances_RENOPACK_AXI.txt (desde el periodo que cierra el 31/10/2025)
     control_RENOPACK_AXI.txt (cantidades, totales por periodo y cuadre contra GL_BALANCES)
   Solo lectura.
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET TERMOUT OFF
SET HEADING OFF
SET PAGESIZE 0
SET NEWPAGE NONE
SET LINESIZE 32767
SET ARRAYSIZE 500
WHENEVER SQLERROR CONTINUE
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\RENOPACK_AXI\gl_je_headers_RENOPACK_AXI.txt
PROMPT JE_HEADER_ID|JE_BATCH_ID|LEDGER_ID|NAME|DESCRIPTION|JE_SOURCE|JE_CATEGORY|PERIOD_NAME|DEFAULT_EFFECTIVE_DATE|CREATION_DATE|CREATED_BY|LAST_UPDATE_DATE|LAST_UPDATED_BY|POSTED_DATE|STATUS|ACTUAL_FLAG|CURRENCY_CODE|ACCRUAL_REV_FLAG|ACCRUAL_REV_PERIOD_NAME|ACCRUAL_REV_STATUS|REVERSED_JE_HEADER_ID|DOC_SEQUENCE_VALUE|EXTERNAL_REFERENCE|RUNNING_TOTAL_ACCOUNTED_DR|RUNNING_TOTAL_ACCOUNTED_CR
SELECT h.je_header_id
       || '|' || h.je_batch_id
       || '|' || h.ledger_id
       || '|' || REPLACE(REPLACE(REPLACE(h.name,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || REPLACE(REPLACE(REPLACE(h.description,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || h.je_source
       || '|' || h.je_category
       || '|' || h.period_name
       || '|' || TO_CHAR(h.default_effective_date,'YYYY-MM-DD')
       || '|' || TO_CHAR(h.creation_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || h.created_by
       || '|' || TO_CHAR(h.last_update_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || h.last_updated_by
       || '|' || TO_CHAR(h.posted_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || h.status
       || '|' || h.actual_flag
       || '|' || h.currency_code
       || '|' || h.accrual_rev_flag
       || '|' || h.accrual_rev_period_name
       || '|' || h.accrual_rev_status
       || '|' || h.reversed_je_header_id
       || '|' || h.doc_sequence_value
       || '|' || REPLACE(REPLACE(REPLACE(h.external_reference,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || RTRIM(TO_CHAR(h.running_total_accounted_dr,'FM99999999999999999990.99999999'),'.')
       || '|' || RTRIM(TO_CHAR(h.running_total_accounted_cr,'FM99999999999999999990.99999999'),'.')
  FROM gl_je_headers h
 WHERE h.ledger_id = 14220
   AND h.actual_flag = 'A'
   AND h.period_name IN (SELECT ps.period_name FROM gl_period_statuses ps WHERE ps.application_id = 101 AND ps.ledger_id = 14220 AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY') AND ps.end_date >= TO_DATE('01/11/2025','DD/MM/YYYY'))
 ORDER BY h.je_header_id;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\RENOPACK_AXI\gl_je_lines_RENOPACK_AXI.txt
PROMPT JE_HEADER_ID|JE_LINE_NUM|LEDGER_ID|PERIOD_NAME|CODE_COMBINATION_ID|CUENTA|EFFECTIVE_DATE|ENTERED_DR|ENTERED_CR|ACCOUNTED_DR|ACCOUNTED_CR|DESCRIPTION|CREATED_BY|CREATION_DATE|LAST_UPDATED_BY|LAST_UPDATE_DATE
SELECT l.je_header_id
       || '|' || l.je_line_num
       || '|' || l.ledger_id
       || '|' || l.period_name
       || '|' || l.code_combination_id
       || '|' || cc.segment1||'.'||cc.segment2||'.'||cc.segment3||'.'||cc.segment4||'.'||cc.segment5||'.'||cc.segment6
       || '|' || TO_CHAR(l.effective_date,'YYYY-MM-DD')
       || '|' || RTRIM(TO_CHAR(l.entered_dr,'FM99999999999999999990.99999999'),'.')
       || '|' || RTRIM(TO_CHAR(l.entered_cr,'FM99999999999999999990.99999999'),'.')
       || '|' || RTRIM(TO_CHAR(l.accounted_dr,'FM99999999999999999990.99999999'),'.')
       || '|' || RTRIM(TO_CHAR(l.accounted_cr,'FM99999999999999999990.99999999'),'.')
       || '|' || REPLACE(REPLACE(REPLACE(l.description,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || l.created_by
       || '|' || TO_CHAR(l.creation_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || l.last_updated_by
       || '|' || TO_CHAR(l.last_update_date,'YYYY-MM-DD HH24:MI:SS')
  FROM gl_je_headers h, gl_je_lines l, gl_code_combinations cc
 WHERE l.je_header_id = h.je_header_id
   AND cc.code_combination_id = l.code_combination_id
   AND h.ledger_id = 14220
   AND h.actual_flag = 'A'
   AND h.period_name IN (SELECT ps.period_name FROM gl_period_statuses ps WHERE ps.application_id = 101 AND ps.ledger_id = 14220 AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY') AND ps.end_date >= TO_DATE('01/11/2025','DD/MM/YYYY'))
 ORDER BY l.je_header_id, l.je_line_num;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\RENOPACK_AXI\gl_je_batches_RENOPACK_AXI.txt
PROMPT JE_BATCH_ID|NAME|DESCRIPTION|STATUS|ACTUAL_FLAG|DEFAULT_PERIOD_NAME|APPROVAL_STATUS_CODE|APPROVER_EMPLOYEE_ID|POSTED_DATE|CREATED_BY|CREATION_DATE|LAST_UPDATED_BY|LAST_UPDATE_DATE
SELECT b.je_batch_id
       || '|' || REPLACE(REPLACE(REPLACE(b.name,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || REPLACE(REPLACE(REPLACE(b.description,'|','/'),CHR(10),' '),CHR(13),' ')
       || '|' || b.status
       || '|' || b.actual_flag
       || '|' || b.default_period_name
       || '|' || b.approval_status_code
       || '|' || b.approver_employee_id
       || '|' || TO_CHAR(b.posted_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || b.created_by
       || '|' || TO_CHAR(b.creation_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || b.last_updated_by
       || '|' || TO_CHAR(b.last_update_date,'YYYY-MM-DD HH24:MI:SS')
  FROM gl_je_batches b
 WHERE b.je_batch_id IN (SELECT h.je_batch_id FROM gl_je_headers h
                         WHERE h.ledger_id = 14220
                        AND h.actual_flag = 'A'
                        AND h.period_name IN (SELECT ps.period_name FROM gl_period_statuses ps WHERE ps.application_id = 101 AND ps.ledger_id = 14220 AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY') AND ps.end_date >= TO_DATE('01/11/2025','DD/MM/YYYY')))
 ORDER BY b.je_batch_id;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\RENOPACK_AXI\gl_balances_RENOPACK_AXI.txt
PROMPT LEDGER_ID|CODE_COMBINATION_ID|CUENTA|CURRENCY_CODE|TRANSLATED_FLAG|PERIOD_NAME|PERIOD_YEAR|PERIOD_NUM|BEGIN_BALANCE_DR|BEGIN_BALANCE_CR|PERIOD_NET_DR|PERIOD_NET_CR|SALDO_FINAL|BEGIN_BALANCE_DR_BEQ|BEGIN_BALANCE_CR_BEQ|PERIOD_NET_DR_BEQ|PERIOD_NET_CR_BEQ
SELECT b.ledger_id
       || '|' || b.code_combination_id
       || '|' || cc.segment1||'.'||cc.segment2||'.'||cc.segment3||'.'||cc.segment4||'.'||cc.segment5||'.'||cc.segment6
       || '|' || b.currency_code
       || '|' || b.translated_flag
       || '|' || b.period_name
       || '|' || b.period_year
       || '|' || b.period_num
       || '|' || RTRIM(TO_CHAR(b.begin_balance_dr,'FM99999999999999999990.99999999'),'.')
       || '|' || RTRIM(TO_CHAR(b.begin_balance_cr,'FM99999999999999999990.99999999'),'.')
       || '|' || RTRIM(TO_CHAR(b.period_net_dr,'FM99999999999999999990.99999999'),'.')
       || '|' || RTRIM(TO_CHAR(b.period_net_cr,'FM99999999999999999990.99999999'),'.')
       || '|' || RTRIM(TO_CHAR(NVL(b.begin_balance_dr,0)-NVL(b.begin_balance_cr,0)+NVL(b.period_net_dr,0)-NVL(b.period_net_cr,0),'FM99999999999999999990.99999999'),'.')
       || '|' || RTRIM(TO_CHAR(b.begin_balance_dr_beq,'FM99999999999999999990.99999999'),'.')
       || '|' || RTRIM(TO_CHAR(b.begin_balance_cr_beq,'FM99999999999999999990.99999999'),'.')
       || '|' || RTRIM(TO_CHAR(b.period_net_dr_beq,'FM99999999999999999990.99999999'),'.')
       || '|' || RTRIM(TO_CHAR(b.period_net_cr_beq,'FM99999999999999999990.99999999'),'.')
  FROM gl_balances b, gl_code_combinations cc
 WHERE cc.code_combination_id = b.code_combination_id
   AND b.ledger_id = 14220
   AND b.actual_flag = 'A'
   AND b.template_id IS NULL
   AND b.period_name IN (SELECT ps.period_name FROM gl_period_statuses ps WHERE ps.application_id = 101 AND ps.ledger_id = 14220 AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY') AND ps.end_date >= TO_DATE('31/10/2025','DD/MM/YYYY'))
   AND (NVL(b.begin_balance_dr,0) <> 0 OR NVL(b.begin_balance_cr,0) <> 0 OR NVL(b.period_net_dr,0) <> 0 OR NVL(b.period_net_cr,0) <> 0)
 ORDER BY b.period_year, b.period_num, cc.segment1, cc.segment2, cc.segment3, cc.segment4, cc.segment5, cc.segment6, b.currency_code, b.translated_flag;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\RENOPACK_AXI\control_RENOPACK_AXI.txt
PROMPT >>> CONTROL EXTRACCION RENOPACK_AXI - LEDGER 14220
SELECT 'Ledger: ' || ledger_id || ' ' || name || ' (' || currency_code || ') | Instancia: ' || (SELECT name FROM v$database)
       || ' | Fecha extraccion: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS')
  FROM gl_ledgers WHERE ledger_id = 14220;

PROMPT
PROMPT >>> 1. PERIODOS INCLUIDOS
SELECT ps.period_name || '|' || TO_CHAR(ps.start_date,'YYYY-MM-DD') || '|' || TO_CHAR(ps.end_date,'YYYY-MM-DD')
       || '|ajuste=' || ps.adjustment_period_flag || '|estado=' || ps.closing_status
  FROM gl_period_statuses ps
 WHERE ps.application_id = 101 AND ps.ledger_id = 14220
   AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY') AND ps.end_date >= TO_DATE('01/11/2025','DD/MM/YYYY')
 ORDER BY ps.effective_period_num;

PROMPT
PROMPT >>> 2. CANTIDAD DE REGISTROS POR ARCHIVO (sin la linea de encabezado)
SELECT 'gl_je_headers_RENOPACK_AXI.txt|' || COUNT(*) FROM gl_je_headers h WHERE h.ledger_id = 14220
   AND h.actual_flag = 'A'
   AND h.period_name IN (SELECT ps.period_name FROM gl_period_statuses ps WHERE ps.application_id = 101 AND ps.ledger_id = 14220 AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY') AND ps.end_date >= TO_DATE('01/11/2025','DD/MM/YYYY'));
SELECT 'gl_je_lines_RENOPACK_AXI.txt|' || COUNT(*) FROM gl_je_headers h, gl_je_lines l WHERE l.je_header_id = h.je_header_id AND h.ledger_id = 14220
   AND h.actual_flag = 'A'
   AND h.period_name IN (SELECT ps.period_name FROM gl_period_statuses ps WHERE ps.application_id = 101 AND ps.ledger_id = 14220 AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY') AND ps.end_date >= TO_DATE('01/11/2025','DD/MM/YYYY'));
SELECT 'gl_je_batches_RENOPACK_AXI.txt|' || COUNT(*) FROM gl_je_batches b WHERE b.je_batch_id IN (SELECT h.je_batch_id FROM gl_je_headers h WHERE h.ledger_id = 14220
   AND h.actual_flag = 'A'
   AND h.period_name IN (SELECT ps.period_name FROM gl_period_statuses ps WHERE ps.application_id = 101 AND ps.ledger_id = 14220 AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY') AND ps.end_date >= TO_DATE('01/11/2025','DD/MM/YYYY')));
SELECT 'gl_balances_RENOPACK_AXI.txt|' || COUNT(*) FROM gl_balances b WHERE b.ledger_id = 14220
   AND b.actual_flag = 'A'
   AND b.template_id IS NULL
   AND b.period_name IN (SELECT ps.period_name FROM gl_period_statuses ps WHERE ps.application_id = 101 AND ps.ledger_id = 14220 AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY') AND ps.end_date >= TO_DATE('31/10/2025','DD/MM/YYYY'))
   AND (NVL(b.begin_balance_dr,0) <> 0 OR NVL(b.begin_balance_cr,0) <> 0 OR NVL(b.period_net_dr,0) <> 0 OR NVL(b.period_net_cr,0) <> 0);

PROMPT
PROMPT >>> 3. TOTALES POR LEDGER Y PERIODO (todos los estados)
PROMPT LEDGER_ID|PERIOD_NAME|ASIENTOS|LINEAS|ASIENTOS_NO_CONTABILIZADOS|ACCOUNTED_DR|ACCOUNTED_CR|DIFERENCIA
SELECT h.ledger_id || '|' || h.period_name || '|' || COUNT(DISTINCT h.je_header_id) || '|' || COUNT(*)
       || '|' || COUNT(DISTINCT DECODE(h.status,'P',NULL,h.je_header_id))
       || '|' || RTRIM(TO_CHAR(SUM(NVL(l.accounted_dr,0)),'FM99999999999999999990.99999999'),'.') || '|' || RTRIM(TO_CHAR(SUM(NVL(l.accounted_cr,0)),'FM99999999999999999990.99999999'),'.')
       || '|' || RTRIM(TO_CHAR(SUM(NVL(l.accounted_dr,0)) - SUM(NVL(l.accounted_cr,0)),'FM99999999999999999990.99999999'),'.')
  FROM gl_je_headers h, gl_je_lines l, gl_period_statuses ps
 WHERE l.je_header_id = h.je_header_id
   AND ps.application_id = 101 AND ps.ledger_id = h.ledger_id AND ps.period_name = h.period_name
   AND h.ledger_id = 14220
   AND h.actual_flag = 'A'
   AND h.period_name IN (SELECT ps.period_name FROM gl_period_statuses ps WHERE ps.application_id = 101 AND ps.ledger_id = 14220 AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY') AND ps.end_date >= TO_DATE('01/11/2025','DD/MM/YYYY'))
 GROUP BY h.ledger_id, ps.effective_period_num, h.period_name
 ORDER BY ps.effective_period_num;
SELECT 'TOTAL|' || COUNT(DISTINCT h.je_header_id) || '|' || COUNT(*)
       || '|' || RTRIM(TO_CHAR(SUM(NVL(l.accounted_dr,0)),'FM99999999999999999990.99999999'),'.') || '|' || RTRIM(TO_CHAR(SUM(NVL(l.accounted_cr,0)),'FM99999999999999999990.99999999'),'.')
  FROM gl_je_headers h, gl_je_lines l
 WHERE l.je_header_id = h.je_header_id AND h.ledger_id = 14220
   AND h.actual_flag = 'A'
   AND h.period_name IN (SELECT ps.period_name FROM gl_period_statuses ps WHERE ps.application_id = 101 AND ps.ledger_id = 14220 AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY') AND ps.end_date >= TO_DATE('01/11/2025','DD/MM/YYYY'));

PROMPT
PROMPT >>> 4. ASIENTOS NO CONTABILIZADOS (STATUS <> P) POR PERIODO Y ESTADO
SELECT h.period_name || '|status=' || h.status || '|' || COUNT(*)
  FROM gl_je_headers h
 WHERE h.ledger_id = 14220
   AND h.actual_flag = 'A'
   AND h.period_name IN (SELECT ps.period_name FROM gl_period_statuses ps WHERE ps.application_id = 101 AND ps.ledger_id = 14220 AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY') AND ps.end_date >= TO_DATE('01/11/2025','DD/MM/YYYY'))
   AND h.status <> 'P'
 GROUP BY h.period_name, h.status
 ORDER BY h.period_name;

PROMPT
PROMPT >>> 5. CUADRE ASIENTOS CONTABILIZADOS vs GL_BALANCES (moneda funcional, PERIOD_NET)
PROMPT PERIOD_NAME|LINEAS_DR|LINEAS_CR|BALANCES_NET_DR|BALANCES_NET_CR|DIF_DR|DIF_CR
SELECT x.period_name || '|' || RTRIM(TO_CHAR(x.dr,'FM99999999999999999990.99999999'),'.') || '|' || RTRIM(TO_CHAR(x.cr,'FM99999999999999999990.99999999'),'.') || '|' || RTRIM(TO_CHAR(y.dr,'FM99999999999999999990.99999999'),'.') || '|' || RTRIM(TO_CHAR(y.cr,'FM99999999999999999990.99999999'),'.')
       || '|' || RTRIM(TO_CHAR(NVL(x.dr,0)-NVL(y.dr,0),'FM99999999999999999990.99999999'),'.') || '|' || RTRIM(TO_CHAR(NVL(x.cr,0)-NVL(y.cr,0),'FM99999999999999999990.99999999'),'.')
  FROM (SELECT h.period_name, SUM(NVL(l.accounted_dr,0)) dr, SUM(NVL(l.accounted_cr,0)) cr
          FROM gl_je_headers h, gl_je_lines l
         WHERE l.je_header_id = h.je_header_id AND h.status = 'P' AND h.ledger_id = 14220
   AND h.actual_flag = 'A'
   AND h.period_name IN (SELECT ps.period_name FROM gl_period_statuses ps WHERE ps.application_id = 101 AND ps.ledger_id = 14220 AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY') AND ps.end_date >= TO_DATE('01/11/2025','DD/MM/YYYY'))
         GROUP BY h.period_name) x,
       (SELECT b.period_name, SUM(NVL(b.period_net_dr,0)) dr, SUM(NVL(b.period_net_cr,0)) cr
          FROM gl_balances b, gl_ledgers g
         WHERE g.ledger_id = b.ledger_id AND b.ledger_id = 14220 AND b.actual_flag = 'A'
           AND b.template_id IS NULL AND b.currency_code = g.currency_code AND b.translated_flag IS NULL
           AND b.period_name IN (SELECT ps.period_name FROM gl_period_statuses ps WHERE ps.application_id = 101 AND ps.ledger_id = 14220 AND ps.start_date <= TO_DATE('31/10/2026','DD/MM/YYYY') AND ps.end_date >= TO_DATE('01/11/2025','DD/MM/YYYY'))
         GROUP BY b.period_name) y
 WHERE y.period_name (+) = x.period_name
 ORDER BY x.period_name;

PROMPT
PROMPT >>> 6. SALDO INICIAL AL 31/10/2025 (BEGIN_BALANCE del primer periodo del ejercicio, moneda funcional)
SELECT b.period_name || '|BEGIN_DR=' || RTRIM(TO_CHAR(SUM(NVL(b.begin_balance_dr,0)),'FM99999999999999999990.99999999'),'.') || '|BEGIN_CR=' || RTRIM(TO_CHAR(SUM(NVL(b.begin_balance_cr,0)),'FM99999999999999999990.99999999'),'.')
  FROM gl_balances b, gl_ledgers g, gl_period_statuses ps
 WHERE g.ledger_id = b.ledger_id AND b.ledger_id = 14220 AND b.actual_flag = 'A'
   AND b.template_id IS NULL AND b.currency_code = g.currency_code AND b.translated_flag IS NULL
   AND ps.application_id = 101 AND ps.ledger_id = b.ledger_id AND ps.period_name = b.period_name
   AND ps.start_date = TO_DATE('01/11/2025','DD/MM/YYYY')
 GROUP BY b.period_name;

PROMPT ===== FIN =====
SPOOL OFF
