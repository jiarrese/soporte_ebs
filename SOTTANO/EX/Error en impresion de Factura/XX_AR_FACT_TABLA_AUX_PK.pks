CREATE OR REPLACE PACKAGE BOLINF.xx_ar_fact_tabla_aux_pk AUTHID CURRENT_USER AS

/*=========================================================================+
| Public Function                                                          |
|    gen_lineas_de_facturas                                                |
| Description                                                              |
|    Genera una tabla temp con la info a imprimir en las lineas de fc EX   |
| Parameters                                                               |
+=========================================================================*/
FUNCTION gen_lin_mgr_ex  (p_impresion_nd_nc  IN VARCHAR2,
                          p_invoice_num_from IN VARCHAR2,
                          p_invoice_num_to   IN VARCHAR2,
                          p_date_from        IN VARCHAR2,
                          p_date_to          IN VARCHAR2) RETURN BOOLEAN;

/*=========================================================================+
| Public Function                                                          |
|    gen_comentarios_facturas                                              |
| Description                                                              |
|    Genera una tabla temp con los comentarios a imprimir                  |
| Parameters                                                               |
+=========================================================================*/
FUNCTION gen_comentarios (p_impresion_nd_nc  IN VARCHAR2,
                          p_invoice_num_from IN VARCHAR2,
                          p_invoice_num_to   IN VARCHAR2,
                          p_date_from        IN VARCHAR2,
                          p_date_to          IN VARCHAR2) RETURN BOOLEAN;
END;
/