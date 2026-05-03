CREATE OR REPLACE PACKAGE BOLINF.xx_ap_rg_op_granos_sisa_pk AUTHID CURRENT_USER AS

/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    Principal                                                             |
|                                                                          |
| Description                                                              |
|    Actualiza los datos de Retencion de Operadores de Granos segun AFIP   |
|                                                                          |
| Parameters                                                               |
|                                                                          |
+=========================================================================*/
PROCEDURE Principal(errbuf    OUT VARCHAR2,
                    retcode   OUT VARCHAR2);
END xx_ap_rg_op_granos_sisa_pk;
/