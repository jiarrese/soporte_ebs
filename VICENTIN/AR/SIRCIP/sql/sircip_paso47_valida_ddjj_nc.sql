/* =====================================================================
   SIRCIP - VICENTIN - PASO 47 (TEST): Validacion DDJJ con Notas de Credito
   Correr DESPUES de:
     1) paso46 (recompila el paquete; volver a correrlo si se corrio antes del 03/12 09:30)
     2) crear las NC de prueba contra A-0059-00011561
     3) correr el concurrente "XX AR SIRCIP DDJJ Percepciones" periodo 202612
   Solo SELECT. Correr con F5 en TOAD (en TEST).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso47_valida_ddjj_nc.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso47_valida_ddjj_nc.txt

PROMPT >>> 1. NC con percepcion SIRCIP en TEST (las de prueba) y como encuentra la factura original
SELECT t.customer_trx_id, t.trx_number, t.trx_date, tt.name tipo, t.complete_flag, t.previous_customer_trx_id,
       t.attribute_category, t.attribute5, t.attribute6, t.attribute7,
       v.tax_code, SUM(l.taxable_amount) base, SUM(l.extended_amount) percepcion,
       (SELECT MAX(o.trx_number) FROM ra_customer_trx_all o, ar_receivable_applications_all a
         WHERE a.customer_trx_id = t.customer_trx_id AND a.application_type = 'CM' AND a.status = 'APP'
           AND a.display = 'Y' AND o.customer_trx_id = a.applied_customer_trx_id) aplicada_a
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt, ra_customer_trx_lines_all l, ar_vat_tax_all_b v
 WHERE t.org_id = 83
   AND t.trx_date >= TO_DATE('01/10/2026', 'DD/MM/YYYY')
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id AND tt.type = 'CM'
   AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'TAX'
   AND v.vat_tax_id = l.vat_tax_id AND v.tax_code LIKE 'SIRCIP%'
 GROUP BY t.customer_trx_id, t.trx_number, t.trx_date, tt.name, t.complete_flag, t.previous_customer_trx_id,
          t.attribute_category, t.attribute5, t.attribute6, t.attribute7, v.tax_code
 ORDER BY t.trx_date, t.trx_number;

PROMPT >>> 2. Ultima corrida del DDJJ - resumen por nivel / accion
SELECT l.request_id, l.periodo, l.nivel, l.accion, COUNT(*) cant
  FROM bolinf.xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(request_id) FROM bolinf.xx_sircip_log WHERE proceso = 'DDJJ')
 GROUP BY l.request_id, l.periodo, l.nivel, l.accion
 ORDER BY DECODE(l.nivel, 'ERROR', 1, 'WARN', 2, 3), l.accion;

PROMPT >>> 3. Ultima corrida del DDJJ - errores y advertencias
SELECT l.nivel, l.accion, l.tax_code, l.jurisdiccion, l.customer_trx_id, l.mensaje
  FROM bolinf.xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(request_id) FROM bolinf.xx_sircip_log WHERE proceso = 'DDJJ')
   AND l.nivel <> 'INFO'
 ORDER BY l.log_id;

PROMPT >>> 4. Ultima corrida del DDJJ - lineas de las NC y de sus facturas (NC_ORIGINAL + LINEA)
SELECT l.accion, t.trx_number, l.mensaje
  FROM bolinf.xx_sircip_log l, ra_customer_trx_all t
 WHERE l.request_id = (SELECT MAX(request_id) FROM bolinf.xx_sircip_log WHERE proceso = 'DDJJ')
   AND l.accion IN ('NC_ORIGINAL', 'LINEA')
   AND t.customer_trx_id = l.customer_trx_id
 ORDER BY l.log_id;

PROMPT >>> 5. Control: total del archivo
SELECT l.mensaje
  FROM bolinf.xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(request_id) FROM bolinf.xx_sircip_log WHERE proceso = 'DDJJ')
   AND l.accion = 'TOTAL';

PROMPT ===== FIN =====
SPOOL OFF
