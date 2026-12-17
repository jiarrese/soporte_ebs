-- DIAG PROD: site G722 (vendor_site_id 1863731, party_site 4216514) sin uso PAY en la salida del paso 2.
-- Solo lectura. Correr en la MISMA pestana de TOAD del paso 2 (antes del COMMIT, si no se ven los datos nuevos).
-- Salida: salidas\diag_prod_g722_uso_pay.txt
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\salidas\diag_prod_g722_uso_pay.txt"

PROMPT >>> 1) Usos del party site de G722 (todos los estados)
SELECT u.party_site_use_id, u.party_site_id, u.site_use_type, u.status, u.primary_per_type, u.creation_date
  FROM hz_party_site_uses u WHERE u.party_site_id = 4216514;

PROMPT >>> 2) Sites de concurso creados SIN uso PAY activo (todos)
SELECT x.segment1, x.new_site_code, s.vendor_site_id, s.party_site_id
  FROM bolinf.xx_concurso_vic_sites x, ap_supplier_sites_all s
 WHERE s.vendor_site_id = x.vendor_site_id_creado
   AND NOT EXISTS (SELECT 1 FROM hz_party_site_uses u WHERE u.party_site_id = s.party_site_id AND u.site_use_type = 'PAY' AND u.status = 'A');

PROMPT >>> 3) Estado del staging para G722
SELECT segment1, new_site_code, estado, vendor_site_id_creado, site_primario_usado, mensaje FROM bolinf.xx_concurso_vic_sites WHERE new_site_code = 'G722';

PROMPT ===== FIN =====
SPOOL OFF
