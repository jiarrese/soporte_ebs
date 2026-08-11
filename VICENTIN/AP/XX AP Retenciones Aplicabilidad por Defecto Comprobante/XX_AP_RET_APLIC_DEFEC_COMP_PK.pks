CREATE OR REPLACE PACKAGE BOLINF.xx_ap_ret_aplic_defec_comp_pk AUTHID CURRENT_USER AS


/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    process_reten_aplic_comp                                              |
|                                                                          |
| Description                                                              |
|    Proceso Retenciones Aplicabilidad por Defecto Comprobante             |
|                                                                          |
| Parameters                                                               |
|                                                                          |
+=========================================================================*/
PROCEDURE process_reten_aplic_comp(errbuf                  OUT     VARCHAR2
                                    ,retcode                 OUT     NUMBER
                                    ,p_debug_flag            IN      VARCHAR2
									,p_vendor_id             IN      NUMBER
									,p_date_from             IN      VARCHAR2
                                  );

END XX_AP_RET_APLIC_DEFEC_COMP_PK;
/