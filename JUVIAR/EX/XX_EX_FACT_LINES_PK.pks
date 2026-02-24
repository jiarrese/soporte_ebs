CREATE OR REPLACE PACKAGE BOLINF.xx_ex_fact_lines_pk AUTHID CURRENT_USER AS
   FUNCTION create_fact_lines (
      p_facturacion_id              IN       NUMBER,
      p_nro_permiso_from            IN       VARCHAR2 DEFAULT NULL,
      p_nro_permiso_to              IN       VARCHAR2 DEFAULT NULL,
      p_permiso_emb_linea_from_id   IN       NUMBER DEFAULT NULL,
      p_permiso_emb_linea_to_id     IN       NUMBER DEFAULT NULL,
      p_order_number_from           IN       VARCHAR2 DEFAULT NULL,
      p_order_number_to             IN       VARCHAR2 DEFAULT NULL,
      p_line_number_from            IN       VARCHAR2 DEFAULT NULL,
      p_line_number_to              IN       VARCHAR2 DEFAULT NULL,
      p_nro_packing_list_from       IN       VARCHAR2 DEFAULT NULL,
      p_nro_packing_list_to         IN       VARCHAR2 DEFAULT NULL,
      p_packing_list_line_from_id   IN       NUMBER DEFAULT NULL,
      p_packing_list_line_to_id     IN       NUMBER DEFAULT NULL,
      p_delivery_name_from          IN       VARCHAR2 DEFAULT NULL,
      p_delivery_name_to            IN       VARCHAR2 DEFAULT NULL,
      p_waybill_number_from         IN       VARCHAR2 DEFAULT NULL,
      p_waybill_number_to           IN       VARCHAR2 DEFAULT NULL,
      p_customer_name_from          IN       VARCHAR2 DEFAULT NULL,
      p_customer_name_to            IN       VARCHAR2 DEFAULT NULL,
      p_customer_number_from        IN       VARCHAR2 DEFAULT NULL,
      p_customer_number_to          IN       VARCHAR2 DEFAULT NULL,
      p_errmsg                      OUT      VARCHAR2
   )
      RETURN BOOLEAN;

   FUNCTION check_fact_lines (
      p_facturacion_id     IN       NUMBER,
      p_modo_facturacion   IN       VARCHAR2,
      p_errmsg             OUT      VARCHAR2
   )
      RETURN BOOLEAN;
END xx_ex_fact_lines_pk;
/