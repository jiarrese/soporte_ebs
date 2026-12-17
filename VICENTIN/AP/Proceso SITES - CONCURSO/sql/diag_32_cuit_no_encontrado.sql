-- DIAG: 32 CUITs en ERROR 'CUIT no encontrado' (solo lectura). F5 en TOAD, TEST.
-- Salida: salidas\diag_32_cuit_no_encontrado.txt
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
SET HEADING ON
SET COLSEP ";"
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\salidas\diag_32_cuit_no_encontrado.txt"

PROMPT >>> 1) Cada CUIT en ERROR: donde aparece (segment1 / num_1099+ga12 / hz_parties)
SELECT x.segment1 cuit, x.new_site_code, x.vendor_name,
       (SELECT COUNT(*) FROM ap_suppliers a WHERE a.segment1 = x.segment1) por_segment1,
       (SELECT COUNT(*) FROM ap_suppliers a WHERE LTRIM(a.segment1,'0') = LTRIM(x.segment1,'0')) por_segment1_sin_ceros,
       (SELECT COUNT(*) FROM ap_suppliers a WHERE a.num_1099 || a.global_attribute12 = x.segment1) por_num1099_ga12,
       (SELECT COUNT(*) FROM ap_suppliers a WHERE a.num_1099 = x.segment1 OR a.global_attribute12 = x.segment1) por_num1099_o_ga12,
       (SELECT COUNT(*) FROM hz_parties p WHERE p.jgzz_fiscal_code = x.segment1 OR p.orig_system_reference = x.segment1) en_hz_parties,
       (SELECT MIN(a.segment1 || ' ' || SUBSTR(a.vendor_name,1,40)) FROM ap_suppliers a
         WHERE a.num_1099 || a.global_attribute12 = x.segment1 OR a.num_1099 = x.segment1 OR a.global_attribute12 = x.segment1) proveedor_hallado
  FROM bolinf.xx_concurso_vic_sites x
 WHERE x.estado = 'ERROR'
 ORDER BY x.segment1;

PROMPT >>> 2) Por nombre (primeros 25 caracteres) para los que no aparecen por CUIT
SELECT x.segment1 cuit, x.new_site_code, a.segment1 segment1_hallado, a.vendor_name, a.num_1099, a.global_attribute12, a.enabled_flag, a.end_date_active
  FROM bolinf.xx_concurso_vic_sites x, ap_suppliers a
 WHERE x.estado = 'ERROR'
   AND UPPER(REPLACE(a.vendor_name,' ','')) LIKE UPPER(REPLACE(SUBSTR(x.vendor_name,1,15),' ','')) || '%'
 ORDER BY x.segment1;

PROMPT >>> 3) Cantidad total de proveedores en ap_suppliers del clon y formato de segment1
SELECT COUNT(*) total, MIN(LENGTH(segment1)) min_len, MAX(LENGTH(segment1)) max_len FROM ap_suppliers;

PROMPT ===== FIN =====
SPOOL OFF
