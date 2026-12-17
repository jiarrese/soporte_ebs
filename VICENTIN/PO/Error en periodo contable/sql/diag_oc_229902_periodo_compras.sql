-- =====================================================================
-- diag_oc_229902_periodo_compras.sql
-- Vicentin PAAA1I - OC 229902 (VICENTIN UO)
-- Error aprobacion: "Fecha de Necesidad y/o Fecha Pactada no estan
-- dentro de un periodo contable de compra abierto"
-- Solo SELECTs. Ejecutar con F5 en TOAD.
-- Salida: ..\salidas\diag_oc_229902_periodo_compras.txt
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

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\diag_oc_229902_periodo_compras.txt"

PROMPT >>> 1. OC 229902 - UO y ledger (por si el numero existe en mas de una UO)
SELECT ph.po_header_id,
       ph.segment1,
       ph.org_id,
       hou.name                 uo,
       hou.set_of_books_id      ledger_id,
       gl.name                  ledger,
       gl.period_set_name,
       gl.accounted_period_type,
       ph.authorization_status,
       ph.type_lookup_code
  FROM po_headers_all     ph,
       hr_operating_units hou,
       gl_ledgers         gl
 WHERE ph.segment1          = '229902'
   AND hou.organization_id  = ph.org_id
   AND gl.ledger_id         = hou.set_of_books_id;

PROMPT >>> 2. Entregas: Fecha de Necesidad vs Fecha Pactada
SELECT ph.org_id,
       pl.line_num,
       pll.shipment_num,
       TO_CHAR(pll.need_by_date ,'DD/MM/YYYY HH24:MI:SS') need_by_date,
       TO_CHAR(pll.promised_date,'DD/MM/YYYY HH24:MI:SS') promised_date,
       pll.ship_to_organization_id,
       pll.closed_code,
       pll.cancel_flag
  FROM po_headers_all        ph,
       po_lines_all          pl,
       po_line_locations_all pll
 WHERE ph.segment1      = '229902'
   AND pl.po_header_id  = ph.po_header_id
   AND pll.po_line_id   = pl.po_line_id
 ORDER BY ph.org_id, pl.line_num, pll.shipment_num;

PROMPT >>> 3. Periodo que cubre cada fecha (101=GL, 201=Compras) en el ledger de la UO de la OC
PROMPT     (si una fecha no trae fila para 201 -> no hay periodo de compras definido para esa fecha)
SELECT x.line_num,
       x.shipment_num,
       x.tipo_fecha,
       TO_CHAR(x.fecha,'DD/MM/YYYY') fecha,
       gps.application_id,
       gps.period_name,
       gps.closing_status,
       gps.adjustment_period_flag,
       TO_CHAR(gps.start_date,'DD/MM/YYYY') desde,
       TO_CHAR(gps.end_date  ,'DD/MM/YYYY') hasta
  FROM (SELECT pl.line_num, pll.shipment_num, hou.set_of_books_id ledger_id,
               'NEED_BY' tipo_fecha, TRUNC(pll.need_by_date) fecha
          FROM po_headers_all ph, po_lines_all pl, po_line_locations_all pll, hr_operating_units hou
         WHERE ph.segment1 = '229902' AND pl.po_header_id = ph.po_header_id
           AND pll.po_line_id = pl.po_line_id AND hou.organization_id = ph.org_id
           AND pll.need_by_date IS NOT NULL
        UNION ALL
        SELECT pl.line_num, pll.shipment_num, hou.set_of_books_id,
               'PROMISED', TRUNC(pll.promised_date)
          FROM po_headers_all ph, po_lines_all pl, po_line_locations_all pll, hr_operating_units hou
         WHERE ph.segment1 = '229902' AND pl.po_header_id = ph.po_header_id
           AND pll.po_line_id = pl.po_line_id AND hou.organization_id = ph.org_id
           AND pll.promised_date IS NOT NULL) x,
       gl_period_statuses gps
 WHERE gps.ledger_id      (+) = x.ledger_id
   AND gps.application_id (+) IN (101, 201)
   AND x.fecha BETWEEN gps.start_date (+) AND gps.end_date (+)
 ORDER BY x.line_num, x.shipment_num, x.tipo_fecha, gps.application_id, gps.period_name;

PROMPT >>> 4. Periodos de Compras (201) y GL (101) oct-26 a mar-27 del ledger de la OC
SELECT gps.application_id,
       gps.period_name,
       gps.period_year,
       gps.period_num,
       gps.closing_status,
       gps.adjustment_period_flag,
       TO_CHAR(gps.start_date,'DD/MM/YYYY') desde,
       TO_CHAR(gps.end_date  ,'DD/MM/YYYY') hasta,
       TO_CHAR(gps.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif,
       gps.last_updated_by
  FROM gl_period_statuses gps
 WHERE gps.application_id IN (101, 201)
   AND gps.ledger_id IN (SELECT hou.set_of_books_id
                           FROM po_headers_all ph, hr_operating_units hou
                          WHERE ph.segment1 = '229902'
                            AND hou.organization_id = ph.org_id)
   AND gps.end_date   >= TO_DATE('01/10/2026','DD/MM/YYYY')
   AND gps.start_date <= TO_DATE('31/03/2027','DD/MM/YYYY')
 ORDER BY gps.application_id, gps.start_date, gps.adjustment_period_flag;

PROMPT >>> 5. Todos los ledgers que tienen DIC-26 en Compras (para ver cual se consulto en la pantalla)
SELECT gps.ledger_id,
       gl.name ledger,
       gps.period_name,
       gps.period_year,
       gps.period_num,
       gps.closing_status
  FROM gl_period_statuses gps,
       gl_ledgers         gl
 WHERE gps.application_id = 201
   AND gps.period_name    = 'DIC-26'
   AND gl.ledger_id       = gps.ledger_id
 ORDER BY gl.name;

PROMPT >>> 6. Control presupuestario (encumbrance) en la UO de la OC
SELECT fsp.org_id,
       fsp.purch_encumbrance_flag,
       fsp.req_encumbrance_flag,
       fsp.set_of_books_id
  FROM financials_system_params_all fsp
 WHERE fsp.org_id IN (SELECT ph.org_id FROM po_headers_all ph WHERE ph.segment1 = '229902');

PROMPT >>> 7. Periodo de inventario (org de envio) para las fechas de la OC
SELECT oap.organization_id,
       oap.period_name,
       oap.open_flag,
       TO_CHAR(oap.period_start_date,'DD/MM/YYYY') desde,
       TO_CHAR(oap.schedule_close_date,'DD/MM/YYYY') hasta
  FROM org_acct_periods oap
 WHERE oap.organization_id IN (SELECT DISTINCT pll.ship_to_organization_id
                                 FROM po_headers_all ph, po_line_locations_all pll
                                WHERE ph.segment1 = '229902'
                                  AND pll.po_header_id = ph.po_header_id)
   AND oap.schedule_close_date >= TO_DATE('01/11/2026','DD/MM/YYYY')
   AND oap.period_start_date   <= TO_DATE('31/03/2027','DD/MM/YYYY')
 ORDER BY oap.organization_id, oap.period_start_date;

PROMPT ===== FIN =====
SPOOL OFF
