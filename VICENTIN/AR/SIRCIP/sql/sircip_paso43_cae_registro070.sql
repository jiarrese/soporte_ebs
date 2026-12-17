/* =====================================================================
   SIRCIP - VICENTIN - PASO 43: Pedido de CAE (custom XX_INTOUT) - como se arma el registro 070
   (tributos/percepciones) para ver donde agregar SIRCIP (codigos 26 / 27 / 28 o 91 / 92 / 93).
   Solo SELECT. Correr con F5 en TOAD (en TEST).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso43_cae_registro070.txt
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
SET LONG 100000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso43_cae_registro070.txt

PROMPT >>> 1. Columnas de XX_INTOUT_HEADERS y XX_INTOUT_RECORDS (y otras tablas XX_INTOUT%)
SELECT owner, table_name, column_id, column_name, data_type, data_length
  FROM all_tab_columns WHERE table_name LIKE 'XX_INTOUT%'
 ORDER BY owner, table_name, column_id;

PROMPT >>> 2. Headers (todas las interfaces)
SELECT * FROM xx_intout_headers ORDER BY interface_id;

PROMPT >>> 3. Records de la interface 1 (pedido de CAE)
SELECT * FROM xx_intout_records WHERE interface_id = 1 ORDER BY sequence;

PROMPT >>> 4. Otras tablas XX_INTOUT% - primeras filas de la interface 1
SELECT owner, table_name, num_rows FROM all_tables WHERE table_name LIKE 'XX_INTOUT%' ORDER BY 2;

PROMPT >>> 5. Codigo PL/SQL que usa XX_INTOUT o arma el registro 070 / tributos
SELECT DISTINCT d.owner, d.name, d.type
  FROM all_dependencies d
 WHERE d.referenced_name LIKE 'XX_INTOUT%'
 ORDER BY 1, 2;

PROMPT >>> 6. Lookups / value sets que mapean categorias de percepcion a codigo de tributo (TOPSF / TOPCC / VATPERC)
SELECT lookup_type, lookup_code, meaning, description, tag, attribute1, attribute2, attribute3, enabled_flag
  FROM fnd_lookup_values
 WHERE language = 'ESA'
   AND (lookup_code IN ('TOPSF', 'TOPCC', 'TOPSI', 'VATPERC', 'TOPBA', 'TOPCO')
        OR meaning IN ('TOPSF', 'TOPCC', 'VATPERC') OR description LIKE '%TOPSF%' OR tag IN ('TOPSF', 'TOPCC'))
   AND lookup_type NOT IN ('JLZZ_AR_TX_CATEGRY')
 ORDER BY 1, 2;
SELECT s.flex_value_set_name, v.flex_value, t.description, v.attribute1, v.attribute2, v.attribute3, v.enabled_flag
  FROM fnd_flex_values v, fnd_flex_values_tl t, fnd_flex_value_sets s
 WHERE t.flex_value_id = v.flex_value_id AND t.language = 'ESA' AND s.flex_value_set_id = v.flex_value_set_id
   AND (v.flex_value IN ('TOPSF', 'TOPCC', 'VATPERC') OR v.attribute1 IN ('TOPSF', 'TOPCC', 'VATPERC')
        OR v.attribute2 IN ('TOPSF', 'TOPCC', 'VATPERC'))
 ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
