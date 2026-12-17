CREATE OR REPLACE PACKAGE BOLINF.xx_ap_create_nc_antic_pk AUTHID CURRENT_USER AS
/*=========================================================================*
|                                                                          |
| Public procedure                                                         |
|    princial                                                              |
|                                                                          |
| Description                                                              |
|    Proceso de generacion de Notas de Debito por Diferencia de Cambio     |
|                                                                          |
| Parameters                                                               |
|    errbuf          OUT     varchar2  mandatorio para ejecutarse como     |
|                                      package concurrente                 |
|    retcode         OUT     varchar2  mandatorio para ejecutarse como     |
|                                      package concurrente                 |
|                                                                          |
+=========================================================================*/
PROCEDURE principal(errbuf           OUT VARCHAR2,
                    retcode          OUT VARCHAR2
                    );



/*=========================================================================*
|                                                                          |
| Public procedure                                                         |
|    princial sin fecha sysdate para la generacion del comprobante         |
|                                                                          |
| Description                                                              |
|    Proceso de generacion de Notas de Debito por Diferencia de Cambio     |
|                                                                          |
| Parameters                                                               |
|    errbuf          OUT     varchar2  mandatorio para ejecutarse como     |
|                                      package concurrente                 |
|    retcode         OUT     varchar2  mandatorio para ejecutarse como     |
|                                      package concurrente                 |
|                                                                          |
+=========================================================================*/
--princial sin fecha sysdate para la generacion del comprobante
PROCEDURE principal_no_usar(errbuf           OUT VARCHAR2,
                            retcode          OUT VARCHAR2
                            );




FUNCTION calcular_imp_nc_dif_cbio (p_invoice_id IN NUMBER, p_amount IN NUMBER) RETURN NUMBER;


END Xx_AP_Create_NC_ANTIC_PK;
/