-- PASO 2B: corrige segment1 de 23 de los 32 en ERROR y los vuelve a PENDIENTE.
-- Causa: esos proveedores estan cargados con segment1 = DNI (personas) o codigo 0055... (exterior), no con el CUIT del Excel.
-- ORDEN: (hacer COMMIT del paso 2 antes) -> paso2b (este) -> paso2_crea_sites (se re-ejecuta, procesa solo PENDIENTE) -> COMMIT.
-- Salida: salidas\paso2b_corrige_segment1.txt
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\salidas\paso2b_corrige_segment1.txt"

PROMPT >>> 1) Estado antes
SELECT estado, COUNT(*) cant FROM bolinf.xx_concurso_vic_sites GROUP BY estado;

PROMPT >>> 2) Correccion de segment1 (23 filas)
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00003891991', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '20038919912' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00014336109', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '20143361099' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00016237429', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '20162374290' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00017285275', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '20172852751' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00020192217', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '20201922179' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00022125253', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '20221252536' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00030100690', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '20301006900' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00031849878', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '20318498785' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00016726062', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '23167260624' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00002991883', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '27029918835' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00005614567', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '27056145678' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00005657503', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '27056575036' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00005944895', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '27059448957' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00006242591', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '27062425917' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00010309329', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '27103093290' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00011246855', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '27112468558' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00013116242', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '27131162427' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00016613415', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '27166134159' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00032191186', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '27321911868' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00034315122', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '27343151220' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00550716225', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '30712518746' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00550718404', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '30717051269' AND estado = 'ERROR';
UPDATE bolinf.xx_concurso_vic_sites SET segment1 = '00550192775', estado = 'PENDIENTE', mensaje = NULL WHERE segment1 = '30717413098' AND estado = 'ERROR';
COMMIT;

PROMPT >>> 3) Estado despues
SELECT estado, COUNT(*) cant FROM bolinf.xx_concurso_vic_sites GROUP BY estado;

PROMPT >>> 4) Proveedores donde num_1099||global_attribute12 NO coincide con el CUIT del Excel (dato a usar en la columna CUIT del WebADI)
SELECT x.segment1 segment1_staging, x.new_site_code, a.segment1 segment1_proveedor,
       a.num_1099 || a.global_attribute12 num1099_ga12, a.vendor_name
  FROM bolinf.xx_concurso_vic_sites x, ap_suppliers a
 WHERE LTRIM(a.segment1,'0') = LTRIM(x.segment1,'0')
   AND x.estado IN ('OK','PENDIENTE','OK_PMT_ERR','OK_USO_ERR')
   AND NVL(a.num_1099 || a.global_attribute12,'-') <> x.segment1
   AND NVL(a.num_1099 || a.global_attribute12,'-') <> LTRIM(x.segment1,'0')
 ORDER BY x.segment1;

PROMPT ===== FIN =====
SPOOL OFF
