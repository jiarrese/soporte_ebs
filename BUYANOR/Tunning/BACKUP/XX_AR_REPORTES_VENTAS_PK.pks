CREATE OR REPLACE PACKAGE BOLINF.xx_ar_reportes_ventas_pk AUTHID CURRENT_USER AS

/*=========================================================================+
| CALCULAR_KG                                                              |
| Description                                                              |
| Parameters                                                               |
+=========================================================================*/
Function calcular_Kg (p_inventory_item_id in VARCHAR2, p_organization_id IN VARCHAR2, p_linea IN VARCHAR2, p_tipo IN VARCHAR2) RETURN NUMBER;


/*=========================================================================+
| CALCULAR_OTRA_UNIDAD                                                     |
| Description                                                              |
| Parameters                                                               |
+=========================================================================*/
Function calcular_otra_unidad (p_inventory_item_id in VARCHAR2, p_from_uom_code IN VARCHAR2, p_to_uom_code IN VARCHAR2) RETURN NUMBER;


/*=========================================================================+
| CALCULAR_NE                                                              |
| Description                                                              |
| Parameters                                                               |
+=========================================================================*/
FUNCTION calcular_NE (p_item_id IN  VARCHAR2) RETURN NUMBER;

/*=========================================================================+
| CALCULAR_NE_R12                                                          |
| Description                                                              |
| Parameters                                                               |
+=========================================================================*/
Function calcular_NE_R12(p_inventory_item_id in VARCHAR2, p_organization_id IN varchar2) RETURN NUMBER;

/*=========================================================================+
| GEN_TABLA_REP_VENTAS                                                     |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_rep_ventas (P_FECHA_DESDE       IN DATE,
                                P_FECHA_HASTA       IN DATE,
                                P_UNIDAD_DE_NEGOCIO IN VARCHAR);

/*=========================================================================+
| GEN_TABLA_REP_VENTAS_SEG                                                 |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_rep_ventas_seg (P_FECHA_DESDE       IN DATE,
                                    P_FECHA_HASTA       IN DATE,
                                    P_UNIDAD_DE_NEGOCIO IN VARCHAR,
                                    P_ARTICULO_DESDE    IN VARCHAR,
                                    P_ARTICULO_HASTA    IN VARCHAR,
                                    P_CLIENTE           IN NUMBER);

/*=========================================================================+
| GEN_TABLA_LINEAS_DETALLE                                                 |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_lineas_detalle (P_FECHA_DESDE       IN DATE,
                                    P_FECHA_HASTA       IN DATE,
                                    P_UNIDAD_DE_NEGOCIO IN VARCHAR);

/*=========================================================================+
| GEN_TABLA_LINEAS_CANAL                                                   |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_lineas_canal   (P_FECHA_DESDE       IN DATE,
                                    P_FECHA_HASTA       IN DATE,
                                    P_UNIDAD_DE_NEGOCIO IN VARCHAR);

/*=========================================================================+
| GEN_TABLA_LINEAS_CATEGORIA                                               |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_lineas_categoria (P_FECHA_DESDE       IN DATE,
                                      P_FECHA_HASTA       IN DATE,
                                      P_UNIDAD_DE_NEGOCIO IN VARCHAR,
                                      P_ORDEN             IN VARCHAR,
                                      P_ARTICULO_DESDE    IN VARCHAR,
                                      P_ARTICULO_HASTA    IN VARCHAR,
                                      P_CLIENTE           IN NUMBER);

/*=========================================================================+
| GEN_TABLA_ITEM_NEGOCIO                                                   |
| Description                                                              |
|    Genera una tabla temp                                                 |
| Parameters                                                               |
+=========================================================================*/
PROCEDURE gen_tabla_item_negocio (P_FECHA_DESDE    IN DATE,
                                  P_FECHA_HASTA    IN DATE,
                                  P_UNIDAD_NEGOCIO IN VARCHAR);

END xx_ar_reportes_ventas_pk;
/