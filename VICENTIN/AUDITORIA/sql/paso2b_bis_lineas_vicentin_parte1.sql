/* =====================================================================
   AUDITORIA - PASO 2b-bis parte 1 de 4: lineas de asientos VICENTIN (ledger 1001)
   Periodos: AJU1-25,NOV-25,DIC-25,ENE-26
   La extraccion completa en una sola corrida agota la memoria de TOAD (Out of memory),
   por eso las lineas se extraen en 4 partes. Cerrar y reabrir TOAD entre partes.
   Mismo SELECT que paso2b, filtrando por periodo. Las 4 partes se unen despues en
   gl_je_lines_VICENTIN.txt. Tambien corre en SQL*Plus.
   Salida: ..\salidas\extraccion\VICENTIN\gl_je_lines_VICENTIN_parte1.txt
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


SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\VICENTIN\gl_je_lines_VICENTIN_parte1.txt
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
   AND h.ledger_id = 1001
   AND h.actual_flag = 'A'
   AND h.period_name IN ('AJU1-25','NOV-25','DIC-25','ENE-26')
 ORDER BY l.je_header_id, l.je_line_num;
SPOOL OFF
