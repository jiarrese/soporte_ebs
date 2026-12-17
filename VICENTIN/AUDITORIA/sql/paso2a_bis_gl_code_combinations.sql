/* =====================================================================
   AUDITORIA - PASO 2a-bis: re-extraccion solo de gl_code_combinations.txt
   (tabla base GL_CODE_COMBINATIONS; la KFV no expone ACCOUNT_TYPE). F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN\gl_code_combinations.txt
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

SPOOL D:\soporte_ebs\VICENTIN\AUDITORIA\salidas\extraccion\COMUN\gl_code_combinations.txt
PROMPT CODE_COMBINATION_ID|CHART_OF_ACCOUNTS_ID|CUENTA|SEGMENT1|SEGMENT2|SEGMENT3|SEGMENT4|SEGMENT5|SEGMENT6|SEGMENT7|SEGMENT8|SEGMENT9|SEGMENT10|ACCOUNT_TYPE|ENABLED_FLAG|SUMMARY_FLAG|DETAIL_POSTING_ALLOWED|START_DATE_ACTIVE|END_DATE_ACTIVE|LAST_UPDATE_DATE|LAST_UPDATED_BY
SELECT gcc.code_combination_id
       || '|' || gcc.chart_of_accounts_id
       || '|' || gcc.segment1||'.'||gcc.segment2||'.'||gcc.segment3||'.'||gcc.segment4||'.'||gcc.segment5||'.'||gcc.segment6
       || '|' || gcc.segment1
       || '|' || gcc.segment2
       || '|' || gcc.segment3
       || '|' || gcc.segment4
       || '|' || gcc.segment5
       || '|' || gcc.segment6
       || '|' || gcc.segment7
       || '|' || gcc.segment8
       || '|' || gcc.segment9
       || '|' || gcc.segment10
       || '|' || gcc.account_type
       || '|' || gcc.enabled_flag
       || '|' || gcc.summary_flag
       || '|' || gcc.detail_posting_allowed_flag
       || '|' || TO_CHAR(gcc.start_date_active,'YYYY-MM-DD')
       || '|' || TO_CHAR(gcc.end_date_active,'YYYY-MM-DD')
       || '|' || TO_CHAR(gcc.last_update_date,'YYYY-MM-DD HH24:MI:SS')
       || '|' || gcc.last_updated_by
  FROM gl_code_combinations gcc
 WHERE gcc.chart_of_accounts_id = 50268
 ORDER BY gcc.code_combination_id;
SPOOL OFF
