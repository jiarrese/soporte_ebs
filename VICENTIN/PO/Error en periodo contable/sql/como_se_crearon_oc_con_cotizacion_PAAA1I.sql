-- =====================================================================
-- como_se_crearon_oc_con_cotizacion_PAAA1I.sql
-- Vicentin PAAA1I - org 83
-- Como se crearon/modificaron las OC que quedaron vinculadas a cotizacion
-- (formulario, AutoCreate, Buyer Work Center/HTML, copia) vs el resto del dia.
-- Solo SELECTs. Ejecutar con F5 en TOAD conectado a PAAA1I.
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

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\como_se_crearon_oc_con_cotizacion_PAAA1I.txt"

PROMPT >>> 1. OC con linea vinculada a cotizacion desde 01/12: metodo de creacion y usuarios
SELECT ph.segment1 oc, ph.document_creation_method metodo_cab, pl.line_num,
       bh.segment1 cotiz, pl.unit_price, bl.unit_price precio_cotiz,
       cu.user_name creo, uu.user_name modifico,
       TO_CHAR(pl.creation_date,'DD/MM HH24:MI') linea_creada,
       TO_CHAR(pl.last_update_date,'DD/MM HH24:MI') linea_modif,
       pl.manual_price_change_flag manual_precio,
       pl.from_line_id
  FROM po_headers_all ph, po_lines_all pl, po_headers_all bh, po_lines_all bl, fnd_user cu, fnd_user uu
 WHERE ph.org_id = 83
   AND ph.type_lookup_code = 'STANDARD'
   AND pl.po_header_id = ph.po_header_id
   AND pl.from_header_id IS NOT NULL
   AND pl.creation_date >= TO_DATE('01/12/2026','DD/MM/YYYY')
   AND bh.po_header_id = pl.from_header_id
   AND bl.po_line_id (+) = pl.from_line_id
   AND cu.user_id (+) = pl.created_by
   AND uu.user_id (+) = pl.last_updated_by
 ORDER BY pl.creation_date;

PROMPT >>> 2. Metodos de creacion de OC org 83 por dia (01/12 en adelante)
SELECT TO_CHAR(TRUNC(ph.creation_date),'DD/MM/YYYY') dia, ph.document_creation_method metodo, COUNT(*) oc
  FROM po_headers_all ph
 WHERE ph.org_id = 83
   AND ph.type_lookup_code = 'STANDARD'
   AND ph.creation_date >= TO_DATE('01/12/2026','DD/MM/YYYY')
 GROUP BY TRUNC(ph.creation_date), ph.document_creation_method
 ORDER BY TRUNC(ph.creation_date), 2;

PROMPT >>> 3. Usuarios que crean OC con cada metodo desde 01/11 (para saber quien usa Buyer Work Center)
SELECT ph.document_creation_method metodo, u.user_name, COUNT(*) oc,
       TO_CHAR(MIN(ph.creation_date),'DD/MM/YYYY') desde, TO_CHAR(MAX(ph.creation_date),'DD/MM/YYYY') hasta
  FROM po_headers_all ph, fnd_user u
 WHERE ph.org_id = 83
   AND ph.type_lookup_code = 'STANDARD'
   AND ph.creation_date >= TO_DATE('01/11/2026','DD/MM/YYYY')
   AND u.user_id = ph.created_by
 GROUP BY ph.document_creation_method, u.user_name
 ORDER BY 1, 3 DESC;

PROMPT >>> 4. Lineas de la 229976: historia de la linea y entrega (fechas y usuarios)
SELECT pl.line_num, pl.unit_price, pl.from_header_id, pl.manual_price_change_flag,
       TO_CHAR(pll.need_by_date,'DD/MM/YYYY') need_by, TO_CHAR(pll.promised_date,'DD/MM/YYYY') promised,
       pll.price_override,
       TO_CHAR(pl.last_update_date,'DD/MM HH24:MI') linea_modif, lu.user_name linea_modifico,
       TO_CHAR(pll.last_update_date,'DD/MM HH24:MI') entrega_modif, su.user_name entrega_modifico,
       pl.last_update_login
  FROM po_headers_all ph, po_lines_all pl, po_line_locations_all pll, fnd_user lu, fnd_user su
 WHERE ph.segment1 = '229976' AND ph.org_id = 83
   AND pl.po_header_id = ph.po_header_id
   AND pll.po_line_id = pl.po_line_id
   AND lu.user_id (+) = pl.last_updated_by
   AND su.user_id (+) = pll.last_updated_by;

PROMPT >>> 5. Sesion (login) de la ultima modificacion de la 229976: responsabilidad/funcion usada
SELECT l.login_id, u.user_name, TO_CHAR(l.start_time,'DD/MM HH24:MI') inicio,
       r.responsibility_name, f.user_form_name, f.form_name
  FROM po_headers_all ph, po_lines_all pl, fnd_logins l, fnd_user u,
       fnd_login_responsibilities lr, fnd_responsibility_vl r,
       fnd_login_resp_forms lrf, fnd_form_vl f
 WHERE ph.segment1 = '229976' AND ph.org_id = 83
   AND pl.po_header_id = ph.po_header_id
   AND l.login_id = pl.last_update_login
   AND u.user_id = l.user_id
   AND lr.login_id (+) = l.login_id
   AND r.responsibility_id (+) = lr.responsibility_id
   AND r.application_id (+) = lr.resp_appl_id
   AND lrf.login_id (+) = lr.login_id
   AND lrf.login_resp_id (+) = lr.login_resp_id
   AND f.form_id (+) = lrf.form_id
   AND f.application_id (+) = lrf.form_appl_id;

PROMPT ===== FIN =====
SPOOL OFF
