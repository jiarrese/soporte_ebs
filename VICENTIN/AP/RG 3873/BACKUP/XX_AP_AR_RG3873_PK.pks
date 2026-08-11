CREATE OR REPLACE PACKAGE BOLINF.xx_ap_ar_rg3873_pk AUTHID CURRENT_USER AS

   eProgram_Error                      EXCEPTION;

--Retorna el cbu del registro anterior al actual (fecha, cuit)
  FUNCTION cbu_reg_anterior (p_cuit IN  VARCHAR2, p_fecha_tope IN DATE) RETURN VARCHAR;

--Retorna el cbu del registro anterior al actual (fecha, cuit)
  FUNCTION cbu_reg_anterior2 (p_cuit IN  VARCHAR2, p_fecha_tope IN DATE) RETURN VARCHAR;

--Procedimiento que elimina todos los registros de la tabla de interface antes de comenzar con el proceso
  PROCEDURE vaciar_interface (errbuf    OUT VARCHAR2
                             ,retcode   OUT VARCHAR2);

--Procedimiento para el control de errores
  PROCEDURE Check_Error(pnError NUMBER);

--Funcion que obtiene el customer_id de un CUIT
  FUNCTION Get_Customer_ID( p_cuit         IN VARCHAR2
                          , p_customer_id  OUT NUMBER
                          , p_vendor_id    OUT NUMBER
                          ) RETURN NUMBER;

--Procedimiento principal, invocado desde el concurrente
  PROCEDURE actualiza_archivo ( errbuf       out VARCHAR2
                               ,retcode      out VARCHAR2
                               ,p_fecha      in  VARCHAR2
                              ) ;

--Procedimiento que genera el archivo para SICORE, se genera en base a los comprobantes con codigo 186, que ya sufirieron la retencion al momento de ser generados, no al momento de ser pagados
PROCEDURE Genera_Sicore
                    (errbuf                         OUT VARCHAR2,
                     retcode                        OUT VARCHAR2,
                     p_date_from                    IN  VARCHAR2,
                     p_date_to                      IN  VARCHAR2);

END;
/