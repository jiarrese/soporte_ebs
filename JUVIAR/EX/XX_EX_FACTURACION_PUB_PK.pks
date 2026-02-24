CREATE OR REPLACE PACKAGE BOLINF.xx_ex_facturacion_pub_pk AUTHID CURRENT_USER AS

/* $Header: XX_EX_FACTURACION_PUS_PK.sql $ */


FUNCTION getItemGlobals (
                p_organization_id                       IN      NUMBER,
                p_inventory_item_id                     IN      NUMBER,
                p_cust_trx_type_id                      IN      NUMBER,
                p_global_attribute_category OUT VARCHAR2,
                p_global_attribute2             OUT VARCHAR2,
                p_global_attribute3             OUT VARCHAR2,
                p_vat_tax_code                          OUT VARCHAR2,
                p_errmsg                                OUT VARCHAR2)
                RETURN BOOLEAN;

FUNCTION getItemGlobals (
        p_memo_line_id              IN  NUMBER,
        p_cust_trx_type_id          IN  NUMBER,
        p_global_attribute_category OUT VARCHAR2,
        p_global_attribute2         OUT VARCHAR2,
        p_global_attribute3         OUT VARCHAR2,
        p_vat_tax_code              OUT VARCHAR2,
        p_errmsg                    OUT VARCHAR2)
        RETURN BOOLEAN;

FUNCTION Tipo_Pedido_Expo (
                p_order_type        in  varchar2) RETURN VARCHAR2;

FUNCTION genInterLinesFromFac (
                p_facturacion_id    IN  NUMBER,
                p_modo_facturacion  IN  VARCHAR2,
                p_errmsg            OUT VARCHAR2)
            RETURN BOOLEAN ;

FUNCTION genTrx (
                p_facturacion_id    IN  NUMBER,
                p_errmsg            OUT VARCHAR2)
          RETURN BOOLEAN;

FUNCTION delGroupLines (
                p_facturacion_id    IN  NUMBER,
                p_errmsg            OUT VARCHAR2)
          RETURN BOOLEAN;

FUNCTION getBatchSource (
    p_cust_trx_type_id      IN  NUMBER,
    p_batch_source_type     IN  VARCHAR2, -- valores posibles FOREIGN o INV
    p_bill_address_id       IN  NUMBER,
    p_ship_address_id       IN  NUMBER,
    p_date                  IN  DATE,
    p_batch_source_id       OUT NUMBER,
    p_batch_source_name     OUT VARCHAR,
    p_errmsg                OUT VARCHAR2)
RETURN BOOLEAN;

end XX_EX_FACTURACION_PUB_PK;
/