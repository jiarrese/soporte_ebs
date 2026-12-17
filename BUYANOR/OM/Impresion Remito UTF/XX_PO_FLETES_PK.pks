CREATE OR REPLACE PACKAGE BOLINF.xx_po_fletes_pk AUTHID CURRENT_USER IS

PROCEDURE update_po_lines(p_po_header_id IN NUMBER, p_contract_id IN NUMBER);
PROCEDURE gen_txt_mendocina(errbuf OUT VARCHAR2,retcode OUT VARCHAR2, p_org IN NUMBER, p_remito_desde IN VARCHAR2, p_remito_hasta IN VARCHAR2, p_fecha_desde IN VARCHAR2, p_fecha_hasta IN VARCHAR2, p_reason IN VARCHAR2, p_zona IN NUMBER);
PROCEDURE gen_txt_vfa(p_org IN NUMBER, p_fecha_desde IN VARCHAR2, p_fecha_hasta IN VARCHAR2);
PROCEDURE gen_txt_vfa_call(errbuf OUT VARCHAR2,retcode OUT VARCHAR2, p_org IN NUMBER, p_fecha_desde IN VARCHAR2, p_fecha_hasta IN VARCHAR2);
PROCEDURE send_mail_remito(p_org IN NUMBER, p_remito IN VARCHAR2,p_mail_from IN VARCHAR2, p_mail_to IN VARCHAR2);
PROCEDURE send_mail_remito_call(errbuf OUT VARCHAR2,retcode OUT VARCHAR2,p_org IN NUMBER, p_remito IN VARCHAR2,p_mail_from IN VARCHAR2, p_mail_to IN VARCHAR2);
PROCEDURE update_status_remito(p_org IN NUMBER, p_remito IN VARCHAR2, p_user_id IN NUMBER);
PROCEDURE gen_txt_reclamos (p_org IN NUMBER);   --- Eli: agregado para org_id 04/09/2015
PROCEDURE gen_txt_reclamos_call(errbuf OUT VARCHAR2,retcode OUT VARCHAR2,p_org IN NUMBER);
PROCEDURE gen_txt_art_reclamos_all;
PROCEDURE gen_txt_claims_all;
PROCEDURE gen_txt_claims_all_call(errbuf OUT VARCHAR2,retcode OUT VARCHAR2);
PROCEDURE gen_pdf_claims;
PROCEDURE gen_pdf_claims_call(errbuf OUT VARCHAR2,retcode OUT VARCHAR2);
FUNCTION habilitar_descarga_reparto (p_viaje in number) RETURN VARCHAR2 ;
FUNCTION usa_tarifario (p_viaje in number) RETURN VARCHAR2;

END;
/