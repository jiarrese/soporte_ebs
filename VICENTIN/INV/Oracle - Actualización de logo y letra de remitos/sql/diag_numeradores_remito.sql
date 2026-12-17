-- =====================================================================
-- diag_numeradores_remito.sql   (Vicentin - PAAA1I)   SOLO LECTURA
-- Form custom "XX Definicion de Numeradores": ubicar sus tablas, volcar
-- todos los numeradores (letra, punto de venta, CAI, vto) y su detalle
-- (org / subinv / localizador / tipo trans / motivo / activo), y el
-- estado de las secuencias de documento de las categorias de remito.
-- Ejecutar con F5 en TOAD. Salida en ..\salidas\diag_numeradores_remito.txt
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
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\INV\Oracle - Actualización de logo y letra de remitos\salidas\diag_numeradores_remito.txt"

PROMPT >>> 1. Form custom de numeradores
SELECT f.form_id, f.form_name, ft.language, ft.user_form_name, a.application_short_name
  FROM fnd_form f, fnd_form_tl ft, fnd_application a
 WHERE ft.form_id = f.form_id
   AND ft.application_id = f.application_id
   AND a.application_id = f.application_id
   AND ft.language IN ('US','ESA')
   AND UPPER(ft.user_form_name) LIKE '%NUMERADOR%';

PROMPT >>> 2. Tablas candidatas (nombre NUMERAD% o con columnas CAI / PUNTO_VENTA)
SELECT owner, table_name, COUNT(*) cols
  FROM dba_tab_columns
 WHERE owner IN ('BOLINF','XBOL','APPS')
   AND table_name NOT LIKE 'BIN$%'
   AND (table_name LIKE '%NUMERAD%'
        OR table_name IN (SELECT table_name FROM dba_tab_columns
                           WHERE owner IN ('BOLINF','XBOL')
                             AND (column_name LIKE '%CAI%' OR column_name LIKE '%PUNTO%VENTA%' OR column_name LIKE '%PTO%VTA%')))
 GROUP BY owner, table_name
 ORDER BY owner, table_name;

PROMPT >>> 3. Volcado completo de las tablas de numeradores (hasta 1000 filas c/u)
DECLARE
  CURSOR c_tab IS
    SELECT t.owner, t.table_name
      FROM dba_tables t
     WHERE t.owner IN ('BOLINF','XBOL')
       AND t.table_name NOT LIKE 'BIN$%'
       AND (t.table_name LIKE '%NUMERAD%'
            OR EXISTS (SELECT 1 FROM dba_tab_columns c
                        WHERE c.owner = t.owner AND c.table_name = t.table_name
                          AND (c.column_name LIKE '%CAI%' OR c.column_name LIKE '%PUNTO%VENTA%' OR c.column_name LIKE '%PTO%VTA%')))
     ORDER BY t.owner, t.table_name;
  v_sel  VARCHAR2(32767);
  v_hdr  VARCHAR2(32767);
  v_line VARCHAR2(32767);
  v_val  VARCHAR2(4000);
  v_cur  INTEGER;
  v_ign  INTEGER;
  v_n    INTEGER;
BEGIN
  FOR t IN c_tab LOOP
    v_sel := NULL; v_hdr := NULL; v_n := 0;
    FOR c IN (SELECT column_name, data_type FROM dba_tab_columns
               WHERE owner = t.owner AND table_name = t.table_name
                 AND data_type NOT IN ('CLOB','BLOB','NCLOB','LONG','LONG RAW','RAW','BFILE')
               ORDER BY column_id) LOOP
      v_n := v_n + 1;
      IF c.data_type = 'DATE' THEN
        v_sel := v_sel || CASE WHEN v_n > 1 THEN '||''|''||' END || 'TO_CHAR(' || c.column_name || ',''DD/MM/YYYY'')';
      ELSE
        v_sel := v_sel || CASE WHEN v_n > 1 THEN '||''|''||' END || 'TO_CHAR(' || c.column_name || ')';
      END IF;
      v_hdr := v_hdr || c.column_name || '|';
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('=== ' || t.owner || '.' || t.table_name);
    DBMS_OUTPUT.PUT_LINE(v_hdr);
    BEGIN
      v_cur := DBMS_SQL.OPEN_CURSOR;
      DBMS_SQL.PARSE(v_cur, 'SELECT SUBSTR(' || v_sel || ',1,4000) FROM ' || t.owner || '.' || t.table_name || ' WHERE ROWNUM <= 1000', DBMS_SQL.NATIVE);
      DBMS_SQL.DEFINE_COLUMN(v_cur, 1, v_val, 4000);
      v_ign := DBMS_SQL.EXECUTE(v_cur);
      WHILE DBMS_SQL.FETCH_ROWS(v_cur) > 0 LOOP
        DBMS_SQL.COLUMN_VALUE(v_cur, 1, v_val);
        DBMS_OUTPUT.PUT_LINE(v_val);
      END LOOP;
      DBMS_SQL.CLOSE_CURSOR(v_cur);
    EXCEPTION WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
      IF DBMS_SQL.IS_OPEN(v_cur) THEN DBMS_SQL.CLOSE_CURSOR(v_cur); END IF;
    END;
  END LOOP;
END;
/

PROMPT >>> 4. Categorias / secuencias de documento de remitos y ultimo valor usado
SELECT c.application_id, c.code categoria, c.table_name, s.doc_sequence_id, s.name secuencia,
       s.type, s.db_sequence_name, s.initial_value, ds.last_number db_seq_last_number,
       (SELECT MAX(au.doc_sequence_value) FROM fnd_doc_sequence_audit au
         WHERE au.doc_sequence_id = s.doc_sequence_id) max_valor_auditado,
       a.set_of_books_id, a.method_code,
       TO_CHAR(a.start_date,'DD/MM/YYYY') asig_desde, TO_CHAR(a.end_date,'DD/MM/YYYY') asig_hasta,
       TO_CHAR(s.start_date,'DD/MM/YYYY') sec_desde, TO_CHAR(s.end_date,'DD/MM/YYYY') sec_hasta
  FROM fnd_doc_sequence_categories c, fnd_doc_sequence_assignments a,
       fnd_document_sequences s, dba_sequences ds
 WHERE a.category_code (+) = c.code
   AND a.application_id (+) = c.application_id
   AND s.doc_sequence_id (+) = a.doc_sequence_id
   AND ds.sequence_name (+) = s.db_sequence_name
   AND (UPPER(c.code) LIKE '%REM%' OR UPPER(c.name) LIKE '%REM%')
 ORDER BY c.code, a.start_date;

PROMPT ===== FIN =====
SPOOL OFF
