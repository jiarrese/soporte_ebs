CREATE OR REPLACE PACKAGE xx_ar_imp_facturas_pk AUTHID CURRENT_USER AS

/*=========================================================================+
| BUSCAR_OC                                                                |
| Description: Busca la OC relacionados a la fc                            |
+=========================================================================*/
  FUNCTION buscar_oc(p_customer_trx_id IN NUMBER) RETURN CHAR;

/*=========================================================================+
| BUSCAR_REMITOS                                                           |
| Description                                                              |
|    Busca todos los remitos relacionados a la fc                          |
| Parameters                                                               |
+=========================================================================*/
  FUNCTION buscar_remitos(p_customer_trx_id IN NUMBER) RETURN CHAR;

/*=========================================================================+
| BUSCAR LINEAS EXENTAS                                                    |
| Description                                                              |
|    Busca todos lineas con iva exento                                     |
| Parameters                                                               |
+=========================================================================*/
  FUNCTION buscar_lineas_exentas(p_line_id IN NUMBER) RETURN number;

/*============================================================================+
| BUSCAR MODIFICADOR DE PRECIO MANUAL                                         |
| Description                                                                 |
|    Busca si existe un modificador de precio manual para una linea de pedido |
| Parameters                                                                  |
+============================================================================*/
  FUNCTION buscar_precio_lista(p_interface_line_attribute6 IN NUMBER) RETURN number;

  FUNCTION descuentos(p_line_id IN NUMBER) RETURN number;

  FUNCTION descuento4(p_customer_trx_id IN NUMBER) RETURN number;

/*=========================================================================+
| GEN_TABLA                                                                |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla ( p_invoice_num_from   IN VARCHAR,
                      p_invoice_num_to     IN VARCHAR,
                      p_date_from          IN DATE,
                      p_date_to            IN DATE,
                      p_batch_source       IN NUMBER,
                      p_cantidad_copias    IN NUMBER,
                      p_impresion_nd_nc    IN VARCHAR,
                      p_base_currency_code IN VARCHAR);

/*=========================================================================+
| GEN_TABLA_CLI                                                                |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_cli ( p_customer_id        IN NUMBER,
                          p_invoice_num_from   IN VARCHAR,
                          p_invoice_num_to     IN VARCHAR,
                          p_date_from          IN DATE,
                          p_date_to            IN DATE,
                          p_batch_source       IN NUMBER,
                          p_cantidad_copias    IN NUMBER,
                          p_impresion_nd_nc    IN VARCHAR,
                          p_base_currency_code IN VARCHAR);

/*=========================================================================+
| GEN_TABLA_OT_IMP                                                         |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_ot_imp;


/*=========================================================================+
| GEN_TABLA_BONIFICACIONES                                                 |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_bonificaciones (  p_invoice_num_from   IN VARCHAR,
                                      p_invoice_num_to     IN VARCHAR,
                                      p_date_from          IN DATE,
                                      p_date_to            IN DATE,
                                      p_batch_source       IN NUMBER,
                                      p_impresion_nd_nc    IN VARCHAR);

/*=========================================================================+
| GEN_TABLA_CON_REMITO                                                     |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_con_remito (  p_invoice_num_from   IN VARCHAR,
                                  p_invoice_num_to     IN VARCHAR,
                                  p_date_from          IN DATE,
                                  p_date_to            IN DATE,
                                  p_batch_source       IN NUMBER,
                                  p_cantidad_copias    IN NUMBER,
                                  p_impresion_nd_nc    IN VARCHAR,
                                  p_base_currency_code IN VARCHAR);

/*=========================================================================+
| GEN_TABLA_OT_IMP_REMITO                                                  |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_ot_imp_remito;

FUNCTION get_xx4540_om_value(p_interface IN  ra_customer_trx_all.interface_header_attribute6%TYPE)
RETURN VARCHAR2;

FUNCTION get_desc_trx_typy (p_attribute7  IN   ra_customer_trx_all.attribute1%TYPE
                           ,p_tipo        IN   VARCHAR2)
RETURN VARCHAR2;

END xx_ar_imp_facturas_pk;

/

