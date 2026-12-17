-- =====================================================================
-- diag_oc_229902_periodos_ledger1001.sql
-- Vicentin PAAA1I - OC 229902 (org 83 / ledger 1001 Vicentin SAIC)
-- Re-corrida de los bloques 3 y 4 sin HR_OPERATING_UNITS (vino vacia sin contexto)
-- Solo SELECTs. Ejecutar con F5 en TOAD.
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

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\diag_oc_229902_periodos_ledger1001.txt"

PROMPT >>> 1. Periodos GL (101), Compras (201) e INV (401) ledger 1001 oct-26 a mar-27
SELECT gps.application_id,
       gps.period_name,
       gps.period_year,
       gps.period_num,
       gps.period_type,
       gps.closing_status,
       gps.adjustment_period_flag,
       TO_CHAR(gps.start_date,'DD/MM/YYYY') desde,
       TO_CHAR(gps.end_date  ,'DD/MM/YYYY') hasta,
       TO_CHAR(gps.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif,
       gps.last_updated_by
  FROM gl_period_statuses gps
 WHERE gps.ledger_id = 1001
   AND gps.application_id IN (101, 201, 401)
   AND gps.end_date   >= TO_DATE('01/10/2026','DD/MM/YYYY')
   AND gps.start_date <= TO_DATE('31/03/2027','DD/MM/YYYY')
 ORDER BY gps.application_id, gps.start_date, gps.adjustment_period_flag;

PROMPT >>> 2. Filas que cubren el 18/12/2026 (aplicaciones 101 y 201)
SELECT gps.application_id,
       gps.period_name,
       gps.period_type,
       gps.closing_status,
       gps.adjustment_period_flag
  FROM gl_period_statuses gps
 WHERE gps.ledger_id = 1001
   AND gps.application_id IN (101, 201)
   AND TO_DATE('18/12/2026','DD/MM/YYYY') BETWEEN gps.start_date AND gps.end_date;

PROMPT >>> 3. Ledger 1001: calendario y tipo de periodo
SELECT gl.ledger_id, gl.name, gl.period_set_name, gl.accounted_period_type
  FROM gl_ledgers gl
 WHERE gl.ledger_id = 1001;

PROMPT >>> 4. Profile PO: Check Open Periods (PO_CHECK_OPEN_PERIODS) - valores por nivel
SELECT po.profile_option_name,
       DECODE(pov.level_id,10001,'SITE',10002,'APLIC',10003,'RESP',10004,'USUARIO',pov.level_id) nivel,
       pov.level_value,
       pov.profile_option_value
  FROM fnd_profile_options po,
       fnd_profile_option_values pov
 WHERE po.profile_option_name = 'PO_CHECK_OPEN_PERIODS'
   AND pov.application_id = po.application_id
   AND pov.profile_option_id = po.profile_option_id;

PROMPT ===== FIN =====
SPOOL OFF
