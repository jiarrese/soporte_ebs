/* =====================================================================
   SIRCIP - VICENTIN - PROD 25: de donde valida el value set JLZZ_AR_TURNOVER_JURISDICTION_CODE
   (para dar de alta 26 / 27 / 28 y que el form de Codigos de Impuesto no rechace el GDF).
   Solo SELECT. Correr con F5 en TOAD (en PROD).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\25_diag_valueset_jurisdiccion.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\25_diag_valueset_jurisdiccion.txt

PROMPT >>> 1. Definicion del value set y su tabla
DECLARE
  v_whr VARCHAR2(32000);
BEGIN
  FOR r IN (SELECT s.flex_value_set_id, s.flex_value_set_name, s.validation_type, t.application_table_name,
                   t.value_column_name, t.id_column_name, t.meaning_column_name, t.table_application_id
              FROM fnd_flex_value_sets s, fnd_flex_validation_tables t
             WHERE s.flex_value_set_name = 'JLZZ_AR_TURNOVER_JURISDICTION_CODE'
               AND t.flex_value_set_id(+) = s.flex_value_set_id) LOOP
    SELECT additional_where_clause INTO v_whr FROM fnd_flex_validation_tables WHERE flex_value_set_id = r.flex_value_set_id;
    DBMS_OUTPUT.PUT_LINE('VALUE SET : ' || r.flex_value_set_name || ' (id ' || r.flex_value_set_id || ', tipo ' || r.validation_type || ')');
    DBMS_OUTPUT.PUT_LINE('TABLA     : ' || r.application_table_name || ' (appl ' || r.table_application_id || ')');
    DBMS_OUTPUT.PUT_LINE('VALOR     : ' || r.value_column_name);
    DBMS_OUTPUT.PUT_LINE('ID        : ' || r.id_column_name);
    DBMS_OUTPUT.PUT_LINE('MEANING   : ' || r.meaning_column_name);
    DBMS_OUTPUT.PUT_LINE('WHERE     : ' || REPLACE(REPLACE(v_whr, CHR(10), ' '), CHR(13), ' '));
  END LOOP;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

PROMPT >>> 2. Lookups candidatos (tipos con codigos de jurisdiccion IIBB)
SELECT t.lookup_type, t.application_id, t.customization_level, t.meaning
  FROM fnd_lookup_types_vl t
 WHERE t.lookup_type LIKE 'JL%TURNOVER%' OR t.lookup_type LIKE 'JL%JUR%'
 ORDER BY 1;

PROMPT >>> 3. Valores de esos lookups
SELECT v.lookup_type, v.lookup_code, v.meaning, v.description, v.enabled_flag, v.start_date_active, v.end_date_active, v.tag
  FROM fnd_lookup_values v
 WHERE v.language = 'ESA'
   AND (v.lookup_type LIKE 'JL%TURNOVER%' OR v.lookup_type LIKE 'JL%JUR%')
 ORDER BY v.lookup_type, v.lookup_code;

PROMPT ===== FIN =====
SPOOL OFF
