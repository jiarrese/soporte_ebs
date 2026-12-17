-- =====================================================================
-- JUVIAR (164) / ENAV (1285) - Facturas AP sin documentacion adjunta
-- Pedido: Valeria Grigolo (via Nora) - comprobantes de uva cargados por
--         Claudio Elizondo
-- Ejecutar con F5 en TOAD. Solo lectura.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\JUVIAR\AP\Verificar Adjunto en comprobante\salidas\juviar_enav_facturas_sin_adjunto.txt"

PROMPT >>> 1. Usuarios que coinciden con ELIZONDO
SELECT fu.user_id, fu.user_name, fu.description, ppf.full_name empleado,
       fu.end_date
  FROM fnd_user fu, per_all_people_f ppf
 WHERE fu.employee_id = ppf.person_id (+)
   AND SYSDATE BETWEEN NVL(ppf.effective_start_date, SYSDATE) AND NVL(ppf.effective_end_date, SYSDATE)
   AND (UPPER(fu.user_name) LIKE '%ELIZONDO%'
        OR UPPER(fu.description) LIKE '%ELIZONDO%'
        OR UPPER(ppf.full_name) LIKE '%ELIZONDO%');

PROMPT >>> 2. Entidades de adjuntos usadas en facturas AP de 164/1285 (confirma entity_name)
SELECT fad.entity_name, ai.org_id, COUNT(*) cant
  FROM fnd_attached_documents fad, ap_invoices_all ai
 WHERE fad.entity_name LIKE 'AP%'
   AND fad.pk1_value = TO_CHAR(ai.invoice_id)
   AND ai.org_id IN (164, 1285)
 GROUP BY fad.entity_name, ai.org_id
 ORDER BY 1, 2;

PROMPT >>> 3. Resumen por UO / anio / usuario: total vs sin adjunto (facturas no anuladas)
SELECT ai.org_id,
       hou.name unidad_operativa,
       TO_CHAR(ai.invoice_date, 'YYYY') anio,
       fu.user_name creado_por,
       COUNT(*) total_facturas,
       SUM(CASE WHEN NOT EXISTS (SELECT 1 FROM fnd_attached_documents fad
                                  WHERE fad.entity_name = 'AP_INVOICES'
                                    AND fad.pk1_value = TO_CHAR(ai.invoice_id))
                THEN 1 ELSE 0 END) sin_adjunto,
       SUM(CASE WHEN UPPER(ai.description) LIKE '%UVA%' THEN 1 ELSE 0 END) desc_uva
  FROM ap_invoices_all ai, fnd_user fu, hr_operating_units hou
 WHERE ai.created_by = fu.user_id
   AND ai.org_id = hou.organization_id
   AND ai.org_id IN (164, 1285)
   AND ai.cancelled_date IS NULL
   AND fu.user_id IN (SELECT fu2.user_id
                        FROM fnd_user fu2, per_all_people_f p
                       WHERE fu2.employee_id = p.person_id (+)
                         AND SYSDATE BETWEEN NVL(p.effective_start_date, SYSDATE) AND NVL(p.effective_end_date, SYSDATE)
                         AND (UPPER(fu2.user_name) LIKE '%ELIZONDO%'
                              OR UPPER(fu2.description) LIKE '%ELIZONDO%'
                              OR UPPER(p.full_name) LIKE '%ELIZONDO%'))
 GROUP BY ai.org_id, hou.name, TO_CHAR(ai.invoice_date, 'YYYY'), fu.user_name
 ORDER BY ai.org_id, anio, fu.user_name;

PROMPT >>> 4. Detalle de facturas SIN adjunto (cargadas por usuarios ELIZONDO, no anuladas)
SELECT hou.name unidad_operativa,
       fu.user_name creado_por,
       aps.vendor_name proveedor,
       aps.segment1 nro_proveedor,
       ai.invoice_num nro_factura,
       ai.doc_sequence_value nro_interno,
       TO_CHAR(ai.invoice_date, 'DD/MM/YYYY') fecha_factura,
       ai.invoice_currency_code moneda,
       ai.invoice_amount importe,
       CASE WHEN UPPER(ai.description) LIKE '%UVA%' THEN 'S' ELSE 'N' END es_uva,
       SUBSTR(ai.description, 1, 80) descripcion,
       ai.invoice_id
  FROM ap_invoices_all ai, ap_suppliers aps, fnd_user fu, hr_operating_units hou
 WHERE ai.vendor_id = aps.vendor_id
   AND ai.created_by = fu.user_id
   AND ai.org_id = hou.organization_id
   AND ai.org_id IN (164, 1285)
   AND ai.cancelled_date IS NULL
   AND fu.user_id IN (SELECT fu2.user_id
                        FROM fnd_user fu2, per_all_people_f p
                       WHERE fu2.employee_id = p.person_id (+)
                         AND SYSDATE BETWEEN NVL(p.effective_start_date, SYSDATE) AND NVL(p.effective_end_date, SYSDATE)
                         AND (UPPER(fu2.user_name) LIKE '%ELIZONDO%'
                              OR UPPER(fu2.description) LIKE '%ELIZONDO%'
                              OR UPPER(p.full_name) LIKE '%ELIZONDO%'))
   AND NOT EXISTS (SELECT 1 FROM fnd_attached_documents fad
                    WHERE fad.entity_name = 'AP_INVOICES'
                      AND fad.pk1_value = TO_CHAR(ai.invoice_id))
 ORDER BY hou.name, ai.invoice_date, aps.vendor_name, ai.invoice_num;

PROMPT ===== FIN =====
SPOOL OFF
