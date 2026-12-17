-- PASO 2C: excluye 8 filas que no van y corrige A2 (Alal Emilio Miguel, DNI 10560640).
-- ORDEN: (COMMIT del paso 2 previo) -> paso2c (este) -> paso2_crea_sites (se re-ejecuta, procesa solo PENDIENTE) -> COMMIT.
-- Salida: salidas\paso2c_excluye_y_corrige_a2.txt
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\salidas\paso2c_excluye_y_corrige_a2.txt"

PROMPT >>> 1) Estado antes
SELECT estado, COUNT(*) cant FROM bolinf.xx_concurso_vic_sites GROUP BY estado;

PROMPT >>> 2) Excluir las 8 filas que no van
UPDATE bolinf.xx_concurso_vic_sites SET estado = 'EXCLUIDO', mensaje = 'No va (indicado por usuario 27/10)'
 WHERE estado = 'ERROR' AND segment1 IN ('20144391463','20148038474','20202981160','20322951761','27107299373','30715013548','30716368544','30999295742');

PROMPT >>> 3) A2 -> proveedor con segment1/orig_system_reference 00010560640
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00010560640', vendor_name = 'ALAL EMILIO MIGUEL', estado = 'PENDIENTE', mensaje = NULL
 WHERE estado = 'ERROR' AND segment1 = '20105606401' AND new_site_code = 'A2';
COMMIT;

PROMPT >>> 4) Estado despues
SELECT estado, COUNT(*) cant FROM bolinf.xx_concurso_vic_sites GROUP BY estado;

PROMPT >>> 5) Proveedor de A2 en el sistema (segment1 u orig_system_reference) y dato para el WebADI
SELECT a.vendor_id, a.segment1, a.vendor_name, a.num_1099, a.global_attribute12, a.num_1099 || a.global_attribute12 num1099_ga12,
       p.orig_system_reference
  FROM ap_suppliers a, hz_parties p
 WHERE p.party_id = a.party_id
   AND (LTRIM(a.segment1,'0') = '10560640' OR p.orig_system_reference IN ('00010560640','10560640'));

PROMPT ===== FIN =====
SPOOL OFF
