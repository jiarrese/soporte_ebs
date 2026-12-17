/* =====================================================================
   Reporte AP "XX AP Facturas sin Adjunto (Excel)" - JUVIAR (164) / ENAV (1285)
   PASO 7: recrea APPS.XX_AP_FACT_SIN_ADJUNTO_PK con encoding UTF-8 (base UTF8; win1252 rompia los acentos)
   Modelo: XX_SIRCIP_PKG.DDJJ_CONTROL / XX_ARSA_OM_REP_PEDIDOS_PK
     -> XX_REPORTES_PKG.CursorToOutput (XML) + plantilla Excel de XML Publisher XXAPSADJ
   UO: la que se elige al lanzarlo (Multi-Org Unica, mo_global.get_current_org_id).
   Parametros: Fecha factura desde (oblig.), Fecha hasta, Usuario (contiene).
   Facturas no anuladas sin adjunto en FND_ATTACHED_DOCUMENTS (entity AP_INVOICES).
   Termina siempre en Normal; errores en el log.
   ===================================================================== */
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

SPOOL "D:\soporte_ebs\JUVIAR\AP\Verificar Adjunto en comprobante\salidas\paso7_paquete_utf8.txt"

PROMPT >>> 1. Spec
CREATE OR REPLACE PACKAGE apps.xx_ap_fact_sin_adjunto_pk AS
  PROCEDURE reporte (errbuf        OUT VARCHAR2,
                     retcode       OUT VARCHAR2,
                     p_fecha_desde IN  VARCHAR2,
                     p_fecha_hasta IN  VARCHAR2 DEFAULT NULL,
                     p_usuario     IN  VARCHAR2 DEFAULT NULL);
END xx_ap_fact_sin_adjunto_pk;
/

PROMPT >>> 2. Body
CREATE OR REPLACE PACKAGE BODY apps.xx_ap_fact_sin_adjunto_pk AS

  PROCEDURE logf (p_texto IN VARCHAR2) IS
  BEGIN
    fnd_file.put_line(fnd_file.log, p_texto);
  END logf;

  PROCEDURE reporte (errbuf        OUT VARCHAR2,
                     retcode       OUT VARCHAR2,
                     p_fecha_desde IN  VARCHAR2,
                     p_fecha_hasta IN  VARCHAR2 DEFAULT NULL,
                     p_usuario     IN  VARCHAR2 DEFAULT NULL) IS

    -- Excel serial (dias desde 30/12/1899) para las fechas del template Excel de XML Publisher
    c_base   DATE := TO_DATE('1900/01/01', 'YYYY/MM/DD') - 2;
    l_org_id NUMBER;
    l_desde  DATE;
    l_hasta  DATE;
    l_usr    VARCHAR2(100);
    l_cant   NUMBER;

    FUNCTION f_cursor RETURN SYS_REFCURSOR IS
      c SYS_REFCURSOR;
    BEGIN
      OPEN c FOR
        SELECT DBMS_XMLGEN.CONVERT((SELECT name FROM hr_operating_units WHERE organization_id = l_org_id)) unidad_operativa,
               l_desde - c_base fecha_desde,
               l_hasta - c_base fecha_hasta,
               DBMS_XMLGEN.CONVERT(p_usuario) usuario_filtro,
               TRUNC(SYSDATE) - c_base fecha_emision,
               fnd_global.conc_request_id solicitud,
               l_cant cantidad,
               CURSOR (SELECT fu.user_name usuario,
                              DBMS_XMLGEN.CONVERT(fu.description) nombre_usuario,
                              DBMS_XMLGEN.CONVERT(aps.vendor_name) proveedor,
                              aps.segment1 nro_proveedor,
                              DBMS_XMLGEN.CONVERT(ai.invoice_num) nro_factura,
                              ai.doc_sequence_value nro_interno,
                              TRUNC(ai.invoice_date) - c_base fecha_factura,
                              TRUNC(ai.gl_date) - c_base fecha_gl,
                              ai.invoice_currency_code moneda,
                              ai.invoice_amount importe,
                              DBMS_XMLGEN.CONVERT(ai.description) descripcion,
                              TRUNC(ai.creation_date) - c_base fecha_alta
                         FROM ap_invoices_all ai, ap_suppliers aps, fnd_user fu
                        WHERE ai.org_id = l_org_id
                          AND ai.vendor_id = aps.vendor_id
                          AND ai.created_by = fu.user_id
                          AND ai.cancelled_date IS NULL
                          AND ai.invoice_date >= l_desde
                          AND (l_hasta IS NULL OR ai.invoice_date < l_hasta + 1)
                          AND (l_usr IS NULL
                               OR UPPER(fu.user_name) LIKE '%' || l_usr || '%'
                               OR UPPER(fu.description) LIKE '%' || l_usr || '%')
                          AND NOT EXISTS (SELECT 1
                                            FROM fnd_attached_documents fad
                                           WHERE fad.entity_name = 'AP_INVOICES'
                                             AND fad.pk1_value = TO_CHAR(ai.invoice_id))
                        ORDER BY ai.invoice_date, aps.vendor_name, ai.invoice_num) AS g_lineas
          FROM dual;
      RETURN c;
    END f_cursor;

  BEGIN
    retcode  := '0';
    errbuf   := NULL;
    l_org_id := mo_global.get_current_org_id;
    l_desde  := TRUNC(fnd_date.canonical_to_date(p_fecha_desde));
    l_hasta  := TRUNC(fnd_date.canonical_to_date(p_fecha_hasta));
    l_usr    := UPPER(TRIM(p_usuario));

    SELECT COUNT(*)
      INTO l_cant
      FROM ap_invoices_all ai, fnd_user fu
     WHERE ai.org_id = l_org_id
       AND ai.created_by = fu.user_id
       AND ai.cancelled_date IS NULL
       AND ai.invoice_date >= l_desde
       AND (l_hasta IS NULL OR ai.invoice_date < l_hasta + 1)
       AND (l_usr IS NULL
            OR UPPER(fu.user_name) LIKE '%' || l_usr || '%'
            OR UPPER(fu.description) LIKE '%' || l_usr || '%')
       AND NOT EXISTS (SELECT 1
                         FROM fnd_attached_documents fad
                        WHERE fad.entity_name = 'AP_INVOICES'
                          AND fad.pk1_value = TO_CHAR(ai.invoice_id));

    logf('Org: ' || l_org_id || ' | Desde: ' || TO_CHAR(l_desde, 'DD/MM/YYYY')
         || ' | Hasta: ' || NVL(TO_CHAR(l_hasta, 'DD/MM/YYYY'), '-')
         || ' | Usuario: ' || NVL(p_usuario, '-') || ' | Facturas sin adjunto: ' || l_cant);

    xx_reportes_pkg.cursortooutput(p_cursor   => f_cursor,
                                   p_encoding => xx_reportes_pkg.xml_encoding_utf8);
  EXCEPTION
    WHEN OTHERS THEN
      logf('Error reporte: ' || DBMS_UTILITY.format_error_stack || ' - ' || DBMS_UTILITY.format_error_backtrace);
      retcode := '0';
      errbuf  := NULL;
  END reporte;

END xx_ap_fact_sin_adjunto_pk;
/

PROMPT >>> 3. Validacion: estado del objeto
SELECT owner, object_name, object_type, status, last_ddl_time
  FROM all_objects
 WHERE owner = 'APPS' AND object_name = 'XX_AP_FACT_SIN_ADJUNTO_PK';

PROMPT >>> 4. Validacion: errores de compilacion (vacio = OK)
SELECT name, type, line, position, text
  FROM all_errors
 WHERE owner = 'APPS' AND name = 'XX_AP_FACT_SIN_ADJUNTO_PK'
 ORDER BY type, sequence;

PROMPT ===== FIN =====
SPOOL OFF
