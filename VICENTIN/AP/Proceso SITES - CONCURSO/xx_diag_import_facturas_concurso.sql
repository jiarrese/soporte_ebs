-- Diagnostico de la importacion de facturas de concurso (lote 101 sites)
-- Solo lectura. Ejecutar como script (F5) en TEST y pasar la salida.
SET LINESIZE 250
SET PAGESIZE 200
SET FEEDBACK ON
SET SERVEROUTPUT ON SIZE UNLIMITED

PROMPT === 1) Facturas en interface por estado ===
SELECT i.status, COUNT(*) cant
  FROM ap_invoices_interface i
 WHERE i.invoice_num BETWEEN '9998-70005628' AND '9998-70005728'
 GROUP BY i.status
 ORDER BY 2 DESC;

PROMPT === 2) Rechazos por codigo (cabecera y lineas) ===
SELECT r.parent_table, r.reject_lookup_code, COUNT(*) cant
  FROM ap_interface_rejections r
 WHERE (r.parent_table = 'AP_INVOICES_INTERFACE'
        AND r.parent_id IN (SELECT i.invoice_id FROM ap_invoices_interface i
                             WHERE i.invoice_num BETWEEN '9998-70005628' AND '9998-70005728'))
    OR (r.parent_table = 'AP_INVOICE_LINES_INTERFACE'
        AND r.parent_id IN (SELECT l.invoice_line_id FROM ap_invoice_lines_interface l, ap_invoices_interface i
                             WHERE l.invoice_id = i.invoice_id
                               AND i.invoice_num BETWEEN '9998-70005628' AND '9998-70005728'))
 GROUP BY r.parent_table, r.reject_lookup_code
 ORDER BY 3 DESC;

PROMPT === 3) Detalle: primeras 15 facturas rechazadas ===
SELECT * FROM (
  SELECT i.invoice_num, i.vendor_site_code, i.vendor_site_id, i.status, r.reject_lookup_code
    FROM ap_invoices_interface i, ap_interface_rejections r
   WHERE i.invoice_num BETWEEN '9998-70005628' AND '9998-70005728'
     AND r.parent_table = 'AP_INVOICES_INTERFACE' AND r.parent_id = i.invoice_id
   ORDER BY i.invoice_num)
 WHERE ROWNUM <= 15;

PROMPT === 4) Facturas ya importadas en AP (ap_invoices_all) del lote ===
SELECT COUNT(*) importadas
  FROM ap_invoices_all
 WHERE invoice_num BETWEEN '9998-70005628' AND '9998-70005728';
