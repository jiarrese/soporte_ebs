CREATE OR REPLACE PACKAGE BOLINF.xx_wms_intergrations_pk AS

/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    asn_file_gen_oc                                                       |
|                                                                          |
| Description                                                              |
|    Proceso para cargar generar archivo de interfaz de ASN desde OC       |
|                                                                          |
|                                                                          |
+=========================================================================*/
PROCEDURE asn_file_gen_oc(errbuf                  OUT     VARCHAR2
                         ,retcode                 OUT     NUMBER
                         ,p_po_header_id          IN      NUMBER
                         ,p_debug_flag            IN      VARCHAR2
                         );

/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    asn_file_gen_tm                                                       |
|                                                                          |
| Description                                                              |
|    Proceso para cargar generar archivo de interfaz de ASN desde          |
|    transacciones de material                                             |
|                                                                          |
+=========================================================================*/
PROCEDURE asn_file_gen_tm(errbuf                  OUT     VARCHAR2
                         ,retcode                 OUT     NUMBER
                         ,p_transaction_id        IN      NUMBER
                         ,p_debug_flag            IN      VARCHAR2
                         );

/*=========================================================================+
|                                                                          |
| Public Procedure                                                         |
|    asn_file_gen_pv                                                       |
|                                                                          |
| Description                                                              |
|    Proceso para cargar generar archivo de interfaz de Pedido de Venta    |
|    hacia WMS                                                             |
|                                                                          |
|                                                                          |
+=========================================================================*/
PROCEDURE asn_file_gen_pv (errbuf                  OUT     VARCHAR2
                          ,retcode                 OUT     NUMBER
                          ,p_source_header_number  IN    VARCHAR2
                          ,p_debug_flag            IN    VARCHAR2
                          );

/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    recep_oc_desde_asn                                                    |
|                                                                          |
| Description                                                              |
|    Proceso para recepcionar OC desde archivo de interfaz de ASN          |
|                                                                          |
+=========================================================================*/
FUNCTION recep_oc_desde_asn(p_procesar_desde_fecha  IN      DATE
                            ,p_procesar_hasta_fecha  IN      DATE
                            ,p_nro_recepcion         IN      VARCHAR2
                            ,p_dir_envio             IN      VARCHAR2
                            ,p_debug_flag            IN      VARCHAR2
                            ,p_request_id            IN      NUMBER
                            ,p_mesg_error            OUT     VARCHAR2
                            ) RETURN BOOLEAN;

/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    delete_processed                                                      |
|                                                                          |
| Description                                                              |
|    Elimina registros procesados recepcion OC.                            |
|                                                                          |
| Parameters                                                               |
| P_DEBUG_FLAG          IN     VARCHAR2                                    |
| P_REQUEST_ID           IN     NUMBER                                     |
| P_MESG_ERROR          OUT    varchar2                                    |
+=========================================================================*/
FUNCTION delete_processed( p_debug_flag          IN     VARCHAR2,
                           p_request_id          IN     NUMBER,
                           p_mesg_error          OUT    VARCHAR2
                         ) RETURN BOOLEAN;

/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    parent_lot_number_update                                              |
|                                                                          |
| Description                                                              |
|    Proceso para actualizar los parent_lot_number del maestro de lote     |
|    y transacciones por lote                                              |
|                                                                          |
|                                                                          |
+=========================================================================*/
PROCEDURE parent_lot_number_update(errbuf                  OUT     VARCHAR2
                                  ,retcode                 OUT     NUMBER
                                  ,p_lot_number            IN      VARCHAR2
                                  ,p_organization_code     IN      VARCHAR2
                                  ,p_debug_flag            IN      VARCHAR2
                                  );



/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    update_status_subinv_transf                                           |
|                                                                          |
| Description                                                              |
|    Funcion privada que actualiza el error en tabla de loader             |
|                                                                          |
| Parameters                                                               |
|    p_subinv_transfer_wms_id  IN      NUMBER   ID de registro             |
|    p_status                  IN      VARCHAR2 estado a grabar            |
|    p_error                   IN      VARCHAR2 Mensaje de error a grabar  |
|    p_request_id              IN      NUMBER   ID de concurrente          |
|    p_mesg_error              OUT     VARCHAR2 Mensaje de error.          |
|                                                                          |
+=========================================================================*/
FUNCTION update_status_subinv_transf(p_subinv_transfer_wms_id   IN      NUMBER,
                                     p_error                    IN      VARCHAR2,
                                     p_status                   IN      VARCHAR2,
                                     p_request_id               IN      NUMBER,
                                     p_mesg_error               OUT     VARCHAR2
                                    ) RETURN VARCHAR2;



/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    subinv_transfer                                                       |
|                                                                          |
| Description                                                              |
|    Proceso para realizar transferencias entre subinventarios desde WMS   |
|                                                                          |
+=========================================================================*/
FUNCTION subinv_transfer(p_debug_flag            IN      VARCHAR2
                        ,p_request_id            IN      NUMBER
                        ,p_mesg_error            OUT     VARCHAR2
                        ) RETURN BOOLEAN;




/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    delete_processed_subinftransf                                         |
|                                                                          |
| Description                                                              |
|    Elimina registros procesados transferencias subinventario.            |
|                                                                          |
| Parameters                                                               |
| P_DEBUG_FLAG          IN     VARCHAR2                                    |
| P_REQUEST_ID          IN     NUMBER                                      |
| P_MESG_ERROR          OUT    varchar2                                    |
+=========================================================================*/
FUNCTION delete_processed_subinftransf(p_debug_flag          IN     VARCHAR2
                                      ,p_request_id          IN     NUMBER
                                      ,p_mesg_error          OUT    VARCHAR2
                                      ) RETURN BOOLEAN;


/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    transf_organizaciones                                                 |
|                                                                          |
| Description                                                              |
|    Transferencia entre organizaciones (Se invoca desde asn_file_gen_tm). |
|                                                                          |
| Parameters                                                               |
| P_MESG_ERROR          OUT    varchar2                                    |
+=========================================================================*/
FUNCTION transf_organizaciones(p_organization_id_orig        IN   NUMBER
                              ,p_subinv_orig                 IN   VARCHAR2
							  ,p_inventory_item_id           IN   NUMBER
							  ,p_primary_qty                 IN   NUMBER
							  ,p_secondary_qty               IN   NUMBER
							  ,p_primary_uom_code            IN   VARCHAR2
							  ,p_secondary_uom_code          IN   VARCHAR2
							  ,p_lot_control_code            IN   VARCHAR2
							  ,p_lot_number                  IN   VARCHAR2
							  ,p_parent_lot_number           IN   VARCHAR2
							  ,p_transaction_source_type_id  IN   NUMBER
                              ,p_mesg_error                  OUT  VARCHAR2
                              ) RETURN VARCHAR2;



/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    procesa_transferencias                                                |
|                                                                          |
| Description                                                              |
|    Proceso para procesar las transferencias desde tablas de interfaz     |
|                                                                          |
|                                                                          |
+=========================================================================*/
PROCEDURE procesa_transferencias(errbuf                  OUT     VARCHAR2
                                ,retcode                 OUT     NUMBER
                                ,p_source_code           IN      VARCHAR2
                                );

END xx_wms_intergrations_pk;
/