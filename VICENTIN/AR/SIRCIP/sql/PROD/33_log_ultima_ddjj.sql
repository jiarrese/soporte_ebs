/* =====================================================================
   SIRCIP - VICENTIN - PROD 33: Log de la ultima corrida de "XX AR SIRCIP DDJJ Percepciones"
   Para ver por que termino en advertencia (errores / avisos de XX_SIRCIP_LOG).
   Solo SELECT. Correr con F5 en TOAD (en PROD).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\33_log_ultima_ddjj.txt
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
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\33_log_ultima_ddjj.txt

PROMPT >>> 1. Ultimas corridas de la DDJJ
SELECT *
  FROM (SELECT r.request_id, r.argument_text, r.actual_start_date, r.status_code, r.completion_text
          FROM fnd_concurrent_requests r, fnd_concurrent_programs p
         WHERE p.concurrent_program_id = r.concurrent_program_id
           AND p.application_id = r.program_application_id
           AND p.concurrent_program_name = 'XXARSIRCIPDDJJ'
         ORDER BY r.request_id DESC)
 WHERE ROWNUM <= 5;

PROMPT >>> 2. Resumen del log de la ultima corrida (nivel / accion)
SELECT l.request_id, l.nivel, l.accion, COUNT(*) cant
  FROM bolinf.xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(request_id) FROM bolinf.xx_sircip_log WHERE proceso = 'DDJJ')
 GROUP BY l.request_id, l.nivel, l.accion
 ORDER BY DECODE(l.nivel, 'ERROR', 1, 'WARN', 2, 3), l.accion;

PROMPT >>> 3. Errores y avisos con el comprobante
SELECT l.nivel, l.accion, t.trx_number, t.trx_date, tt.name tipo, l.tax_code, l.jurisdiccion, l.cuit, l.mensaje
  FROM bolinf.xx_sircip_log l, ra_customer_trx_all t, ra_cust_trx_types_all tt
 WHERE l.request_id = (SELECT MAX(request_id) FROM bolinf.xx_sircip_log WHERE proceso = 'DDJJ')
   AND l.nivel <> 'INFO'
   AND t.customer_trx_id (+) = l.customer_trx_id
   AND tt.cust_trx_type_id (+) = t.cust_trx_type_id AND tt.org_id (+) = t.org_id
 ORDER BY DECODE(l.nivel, 'ERROR', 1, 2), l.accion, t.trx_number;

PROMPT >>> 4. NC con origen y DFF de las NC con error (para ver que les falta)
SELECT t.trx_number, t.trx_date, tt.name tipo, t.previous_customer_trx_id, t.attribute_category,
       t.attribute5, t.attribute6, t.attribute7, t.attribute8, t.interface_header_attribute6
  FROM bolinf.xx_sircip_log l, ra_customer_trx_all t, ra_cust_trx_types_all tt
 WHERE l.request_id = (SELECT MAX(request_id) FROM bolinf.xx_sircip_log WHERE proceso = 'DDJJ')
   AND l.nivel = 'ERROR' AND l.accion LIKE 'NC%'
   AND t.customer_trx_id = l.customer_trx_id
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id
 ORDER BY t.trx_number;

PROMPT ===== FIN =====
SPOOL OFF
