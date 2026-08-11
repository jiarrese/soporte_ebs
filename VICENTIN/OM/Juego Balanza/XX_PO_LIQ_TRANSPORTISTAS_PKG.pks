CREATE OR REPLACE PACKAGE BOLINF.xx_po_liq_transportistas_pkg AUTHID CURRENT_USER IS

PROCEDURE main_po(errbuf OUT VARCHAR2,retcode OUT VARCHAR2,p_org_id IN NUMBER, p_trip_id IN NUMBER, p_monto IN NUMBER);

PROCEDURE main_rec(errbuf OUT VARCHAR2, retcode OUT VARCHAR2);

PROCEDURE check_balanza(errbuf OUT VARCHAR2, retcode OUT VARCHAR2);

FUNCTION get_importe_liquidacion(p_po_header_id IN NUMBER) RETURN NUMBER;

FUNCTION get_kilos_viaje(p_trip_id IN NUMBER) RETURN NUMBER;

FUNCTION get_factura_prov_flete(p_po_header_id IN NUMBER) RETURN VARCHAR2;

END;
/