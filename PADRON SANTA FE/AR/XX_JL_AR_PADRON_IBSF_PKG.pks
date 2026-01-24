CREATE OR REPLACE PACKAGE BOLINF.XX_JL_AR_PADRON_IBSF_PKG AUTHID CURRENT_USER AS
-- -----------------------------------------------------------------------------
-- Variables Globales.
-- -----------------------------------------------------------------------------
  -- Debug.
  g_debug_flag     VARCHAR2(1);
  g_debug_mode     VARCHAR2(30);
  g_message_length NUMBER(15);
/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    process                                                               |
|                                                                          |
| Description                                                              |
|    Funcion publica que compara y actualiza los proveedores y clientes con|
|     el padron de contribuyentes de Ingresos Brutos de Buenos Aires.      |
|                                                                          |
| Parameters                                                               |
|    p_source               IN      VARCHAR2 Origen.                       |
|    p_awt_type_code        IN      VARCHAR2 Tipo de retencion.            |
|    p_tax_authority_type   IN      VARCHAR2 Tipo de autoridad fiscal.     |
|    p_excluding_trx_letter IN      VARCHAR2 Letra de transaccion a        |
|                                            excluir.                      |
|    p_tax_category_id      IN      NUMBER   Id de categoria de impuesto.  |
|    p_rate_default         IN      NUMBER   Tasa por defecto.             |
|    p_period_name          IN      VARCHAR2 Periodo.                      |
|    p_cuit                 IN      VARCHAR2 Cuit.                         |
|    p_all_orgs             IN      VARCHAR2 Flag de todas las unidades    |
|                                            operativas.                   |
|    p_stat_flag            IN      VARCHAR2 Flag de ejecucion de          |
|                                            estadistica del padron.       |
|    p_draft_mode           IN      VARCHAR2 Modo borrador.                |
|    p_debug_flag           IN      VARCHAR2 Flag de debug.                |
|    p_debug_mode           IN      VARCHAR2 Modo de debug.                |
|    p_mesg_error           OUT     VARCHAR2 Mensaje de error.             |
|                                                                          |
+=========================================================================*/
FUNCTION process(p_source               IN      VARCHAR2
                ,p_awt_type_code        IN      VARCHAR2
                ,p_tax_authority_type   IN      VARCHAR2
                ,p_excluding_trx_letter IN      VARCHAR2
                ,p_tax_category_id      IN      NUMBER
                ,p_rate_default         IN      NUMBER
                ,p_period_name          IN      VARCHAR2
                ,p_cuit                 IN      VARCHAR2
                ,p_all_orgs             IN      VARCHAR2 DEFAULT 'N'
                ,p_stat_flag            IN      VARCHAR2 DEFAULT 'N'
                ,p_draft_mode           IN      VARCHAR2 DEFAULT 'N'
                ,p_debug_flag           IN      VARCHAR2 DEFAULT 'N'
                ,p_debug_mode           IN      VARCHAR2 DEFAULT 'DBMS'
                ,p_mesg_error           OUT     VARCHAR2
                ) RETURN BOOLEAN;
/*=========================================================================+
|                                                                          |
| Public Procedure                                                         |
|    roll_back                                                             |
|                                                                          |
| Description                                                              |
|    Procedimiento del concurrente que vuelve atras la actualizacion del   |
|    padron de contribuyentes.                                             |
|                                                                          |
| Parameters                                                               |
|    errbuf       OUT     VARCHAR2 Uso interno del concurrente.            |
|    retcode      OUT     VARCHAR2 Uso interno del concurrente.            |
|    p_source     IN      VARCHAR2 Origen.                                 |
|    p_request_id IN      VARCHAR2 Id de solicitud.                        |
|    p_draft_mode IN      VARCHAR2 Modo draft (Y/N).                       |
|    p_debug_flag IN      VARCHAR2 Flag de debug.                          |
|                                                                          |
+=========================================================================*/
PROCEDURE roll_back(errbuf       OUT     VARCHAR2
                   ,retcode      OUT     NUMBER
                   ,p_source     IN      VARCHAR2
                   ,p_request_id IN      VARCHAR2
                   ,p_draft_mode IN      VARCHAR2
                   ,p_debug_flag IN      VARCHAR2
                   );
END XX_JL_AR_PADRON_IBSF_PKG;
/
CREATE OR REPLACE PUBLIC SYNONYM XX_JL_AR_PADRON_IBSF_PKG FOR BOLINF.XX_JL_AR_PADRON_IBSF_PKG;
/ 
GRANT EXECUTE ON XX_JL_AR_PADRON_IBSF_PKG TO APPS;