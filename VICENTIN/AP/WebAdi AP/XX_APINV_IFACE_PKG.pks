CREATE OR REPLACE PACKAGE APPS.XX_APINV_IFACE_PKG
IS
    PROCEDURE XX_APINV_IFACE_LOAD_PRC (
        P_SOURCE                        VARCHAR2,
        P_ORGANIZATON                   VARCHAR2,
        P_INVOICE_TYPE                  VARCHAR2,
        P_SUPPLIER_NAME                 VARCHAR2,
        P_SUPPLIER_NUM                  VARCHAR2,
        P_SUPPLIER_SITE                 VARCHAR2,
        P_INVOICE_DATE                  DATE,
        P_INVOICE_NUMBER                VARCHAR2,
        P_INVOICE_AMOUNT                NUMBER,
        P_TERMS                         VARCHAR2,
        P_INVOICE_CURRENCY              VARCHAR2,
        P_GL_DATE                       DATE,
        P_PAYMENT_CURRENCY              VARCHAR2,
        P_PAYMENT_METHOD                VARCHAR2,
        P_LINE_NUM                      NUMBER,
        P_LINE_TYPE                     VARCHAR2,
        P_LINE_AMOUNT                   NUMBER,
        P_SEGMENT1                      VARCHAR2,
        P_SEGMENT2                      VARCHAR2,
        P_SEGMENT3                      VARCHAR2,
        P_SEGMENT4                      VARCHAR2,
        P_SEGMENT5                      VARCHAR2,
        P_TERMS_DATE                    DATE,
        P_TAX_INVOICE_RECORDING_DATE    DATE,
        P_USER_DEF_FISC_CLASS_NAME      VARCHAR2,
        P_GLOBAL_ATTRIBUTE11            VARCHAR2,
        P_GLOBAL_ATTRIBUTE19            VARCHAR2,
        P_GLOBAL_ATTRIBUTE20            DATE,
        P_GLOBAL_ATTRIBUTE12            VARCHAR2,
        P_DESCRIPTION                   VARCHAR2,
        P_EXCHANGE_RATE                 NUMBER,
        P_EXCHANGE_RATE_TYPE            VARCHAR2,
        P_EXCHANGE_DATE                 DATE,
        P_L_ATTRIBUTE2                  VARCHAR2, -- CODIGO PCIA (Provincia Percepcion IIBB)
        P_L_TAX_CLASSIFICATION_CODE     VARCHAR2, -- Código Clasificación Impuesto
        P_L_DISTRIBUTION_SET            VARCHAR2,   -- Juego Distribucion
        P_L_DEFAULT_DIST                VARCHAR2,   -- Cuenta de Distribución por Defecto
        P_L_SHIP_TO_LOCATION            VARCHAR2,   -- Envio
        P_GLOBAL_ATTRIBUTE2             VARCHAR2); -- Comprobante Pos-Concursal Y/N

    PROCEDURE XX_APINV_IFACE_IMPORT_PRC (P_REQUEST_ID   IN     NUMBER,
                                              X_MESG_ERROR      OUT VARCHAR2);

    PROCEDURE REPORTE_CARGA_AP (X_ERRBUF           OUT VARCHAR2,
                                X_RETCODE          OUT NUMBER,
                                P_CONCURRENTE   IN     NUMBER);
END XX_APINV_IFACE_PKG;
/