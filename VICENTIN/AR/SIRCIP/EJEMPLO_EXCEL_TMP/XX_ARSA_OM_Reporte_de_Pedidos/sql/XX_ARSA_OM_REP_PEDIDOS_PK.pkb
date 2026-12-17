CREATE OR REPLACE PACKAGE BODY BOLINF.XX_ARSA_OM_REP_PEDIDOS_PK
AS
    PROCEDURE Output (p_cadena IN VARCHAR2 DEFAULT NULL)
    IS
    BEGIN
        FND_FILE.PUT_LINE (FND_FILE.OUTPUT, p_cadena);
    END;


    PROCEDURE LOG (p_cadena IN VARCHAR2 DEFAULT NULL)
    IS
    BEGIN
        FND_FILE.PUT_LINE (FND_FILE.LOG, p_cadena);
    END;


    PROCEDURE reporte (x_errbuf              OUT VARCHAR2,
                       x_retcode             OUT NUMBER,
                       P_FECHA_DESDE      IN     VARCHAR2,
                       P_FECHA_HASTA      IN     VARCHAR2,
                       P_UNIDAD_NEGOCIO   IN     VARCHAR2)
    IS
        FUNCTION FXXOMARSAREPERTO
            RETURN SYS_REFCURSOR
        IS
            c_cursor   SYS_REFCURSOR;
        BEGIN
            OPEN c_cursor FOR
                SELECT (CASE
                            WHEN P_FECHA_DESDE IS NOT NULL
                            THEN
                                  TO_DATE (P_FECHA_DESDE,
                                           'yyyy/mm/dd hh24:mi:ss')
                                - TO_DATE ('1900/01/01', 'yyyy/mm/dd')
                                + 2
                            ELSE
                                NULL
                        END)
                           FECHA_DESDE,
                       (CASE
                            WHEN P_FECHA_HASTA IS NOT NULL
                            THEN
                                  TO_DATE (P_FECHA_HASTA,
                                           'yyyy/mm/dd hh24:mi:ss')
                                - TO_DATE ('1900/01/01', 'yyyy/mm/dd')
                                + 2
                            ELSE
                                NULL
                        END)
                           FECHA_HASTA,
                       CURSOR (
                             SELECT DISTINCT order_number,
                                    ('   ' || oc_cliente)
                                        oc_cliente,
                                      ordered_date
                                    - TO_DATE ('1900/01/01', 'yyyy/mm/dd')
                                    + 2
                                        ordered_date,
                                    CASE
                                        WHEN etapas_date IS NOT NULL
                                        THEN
                                              etapas_date
                                            - TO_DATE ('1900/01/01',
                                                       'yyyy/mm/dd')
                                            + 2
                                        ELSE
                                            NULL
                                    END
                                        etapas_date,
                                    estado,
                                    ordered_item,
                                    DBMS_XMLGEN.CONVERT (description)
                                        description,
                                    negocio,
                                    udm,
                                    importe,
                                    DBMS_XMLGEN.CONVERT (VENDEDOR)
                                        VENDEDOR,
                                    DBMS_XMLGEN.CONVERT (VENDEDOR_DESC)
                                        VENDEDOR_DESC,
                                    ESTADO_CABECERA_PEDIDO,
                                    ESTADO_LINEA_PEDIDO,
                                    SITE_USE_ID_FACTURA,
                                    DBMS_XMLGEN.CONVERT (PARTY_NAME_FACTURA)
                                        PARTY_NAME_FACTURA,
                                    DBMS_XMLGEN.CONVERT (LOCATION_FACTURA)
                                        LOCATION_FACTURA,
                                    DBMS_XMLGEN.CONVERT (PROVINCE_FACTURA)
                                        PROVINCE_FACTURA,
                                    DBMS_XMLGEN.CONVERT (CITY_FACTURA)
                                        CITY_FACTURA,
                                    DBMS_XMLGEN.CONVERT (ADDRESS1_FACTURA)
                                        ADDRESS1_FACTURA,
                                    SITE_USE_ID_ENVIO,
                                    DBMS_XMLGEN.CONVERT (PARTY_NAME_ENVIO)
                                        PARTY_NAME_ENVIO,
                                    DBMS_XMLGEN.CONVERT (LOCATION_ENVIO)
                                        LOCATION_ENVIO,
                                    DBMS_XMLGEN.CONVERT (PROVINCE_ENVIO)
                                        PROVINCE_ENVIO,
                                    DBMS_XMLGEN.CONVERT (CITY_ENVIO)
                                        CITY_ENVIO,
                                    DBMS_XMLGEN.CONVERT (ADDRESS1_ENVIO)
                                        ADDRESS1_ENVIO,
                                    ORGANIZATION_CODE,
                                    ORGANIZATION_NAME,
                                    SHIPPING_INSTRUCTIONS,
                                    LISTA,
                                    CANT_SEC,
                                    CANT_SEC_CANC,
                                    DECODE(NRO_FACTURA, NULL, NULL, REMITO) REMITO,
                                    CANAL,
                                    TRANSPORTE,
                                    CHOFER,
                                    NRO_VIAJE,
                                    NRO_FACTURA
                               FROM (SELECT ooh.order_number,
                                            ooh.header_id,
                                            ooh.cust_po_number
                                                AS oc_cliente,
                                            ooh.ordered_date,
                                            (SELECT MAX (
                                                        TRUNC (
                                                            xx.creation_Date))
                                               FROM XX_OM_PV_LINES_GEN_FILE xx
                                              WHERE xx.header_id =
                                                    ooh.header_id)
                                                etapas_date,
                                            DECODE (
                                                ooh.flow_status_code,
                                                'ENTERED', ' ',
                                                DECODE (
                                                    bolinf.xx_om_reportes_pk.estado_credito_pedidos (
                                                        ooh.header_id),
                                                    'Y', 'LIBERADO',
                                                    'RETENIDO'))
                                                estado,
                                            ool.ordered_item,
                                            msi.description,
                                            mcbk.segment1
                                                negocio,
                                            ool.order_quantity_uom
                                                udm,
                                            --                 ROUND (
                                            --                       (  NVL (ool.ordered_quantity, 0)
                                            --                        - NVL (ool.shipped_quantity, 0)
                                            --                        - NVL (ool.cancelled_quantity, 0))
                                            --                     * NVL (ool.unit_selling_price, 0),
                                            --                     2)
                                            ROUND (
                                                  (  NVL (shipped_quantity,
                                                          ordered_quantity)
                                                   * unit_selling_price)
                                                + (  cancelled_quantity
                                                   * unit_selling_price),
                                                2)
                                                importe,
                                            vend.salesrep_number
                                                AS vendedor,
                                            vend.name
                                                AS vendedor_desc,
                                            ooh.flow_status_code
                                                estado_cabecera_pedido,
                                            ool.flow_status_code
                                                estado_linea_pedido,
                                            hcsu_i.site_use_id
                                                site_use_id_factura,
                                            hzp_i.party_name
                                                party_name_factura,
                                            hcsu_i.location
                                                location_factura,
                                            hzl_i.province
                                                province_factura,
                                            hzl_i.city
                                                city_factura,
                                            hzl_i.address1
                                                address1_factura,
                                            hcsu_s.site_use_id
                                                site_use_id_envio,
                                            hzp_s.party_name
                                                party_name_envio,
                                            hcsu_s.location
                                                location_envio,
                                            hzl_s.province
                                                province_envio,
                                            hzl_s.city
                                                city_envio,
                                            hzl_s.address1
                                                address1_envio,
                                            ood.organization_code,
                                            ood.organization_name,
                                            REPLACE (ooh.shipping_instructions,
                                                     '',
                                                     ' ')
                                                AS shipping_instructions,
                                            opl.name
                                                lista,
                                            NVL (ool.ordered_quantity2, 0)
                                                cant_sec,
                                            NVL (ool.cancelled_quantity2, 0)
                                                cant_sec_canc,
                                            wdl.waybill
                                                remito,
                                            (SELECT canal_1
                                               FROM BOLINF.XX_ARSA_CANALES2
                                              WHERE canal = hcas_s.attribute15)
                                                canal,
                                            rmt.freight_code
                                                transporte,
                                            rmt.attribute3
                                                chofer,
                                            (SELECT name
                                               FROM WSH_DELIVERABLE_TRIPS_V
                                              WHERE     delivery_detail_id =
                                                        wdl.delivery_detail_id
                                                    AND ROWNUM = 1)
                                                Nro_Viaje,
                                            (SELECT TRX.TRX_NUMBER
                                               FROM RA_CUSTOMER_TRX      TRX,
                                                    RA_CUSTOMER_TRX_LINES TRL
                                              WHERE     TRX.CUSTOMER_TRX_ID =
                                                        TRL.CUSTOMER_TRX_ID
                                                    AND TRX.ORG_ID = TRL.ORG_ID
                                                    AND TRX.ORG_ID = ooh.ORG_ID
                                                    AND TRL.INTERFACE_LINE_ATTRIBUTE1 =
                                                        TO_CHAR (
                                                            ooh.order_number)
                                                    AND TRL.INTERFACE_LINE_ATTRIBUTE6 =
                                                        TO_CHAR (ool.line_id)
                                                    AND TRL.INVENTORY_ITEM_ID =
                                                        msi.inventory_item_id
                                                    AND ROWNUM = 1)
                                                Nro_Factura
                                       FROM oe_order_headers    ooh
                                            LEFT OUTER JOIN oe_price_lists opl
                                                ON ooh.price_list_id =
                                                   opl.price_list_id,
                                            oe_order_lines      ool
                                            LEFT OUTER JOIN
                                            wsh_delivery_details_oe_v wdl
                                                ON     wdl.source_header_id =
                                                       ool.header_id
--                                                   AND wdl.source_line_id =
--                                                       ool.line_id
                                            LEFT OUTER JOIN
                                            xx_inv_remitos_impresos rmt
                                                ON rmt.waybill_airbill =
                                                   wdl.waybill
                                            LEFT OUTER JOIN
                                            ra_salesreps_all vend
                                                ON ool.salesrep_id =
                                                   vend.salesrep_id
                                            LEFT OUTER JOIN
                                            org_organization_definitions ood
                                                ON ool.ship_from_org_id =
                                                   ood.organization_id,
                                            oe_sold_to_orgs_v   osto,
                                            mtl_system_items_fvl msi
                                            LEFT OUTER JOIN ic_item_mst_b iimb
                                                ON msi.segment1 = iimb.item_no
                                            LEFT OUTER JOIN
                                            mtl_uom_class_conversions conv
                                                ON     msi.inventory_item_id =
                                                       conv.inventory_item_id
                                                   AND conv.from_uom_code =
                                                       'Un'
                                                   AND conv.to_uom_code = 'M3'
                                            LEFT OUTER JOIN
                                            MTL_ITEM_CATEGORIES gic
                                                ON     msi.inventory_item_id =
                                                       gic.inventory_item_id
                                                   AND msi.organization_id =
                                                       gic.organization_id
                                                   AND gic.organization_id =
                                                       101
                                            INNER JOIN mtl_category_sets_tl mcs
                                                ON     mcs.category_set_name =
                                                       'XX_INV_UNI_NEGOCIO'
                                                   AND mcs.category_set_id =
                                                       gic.category_set_id
                                                   AND mcs.language = 'ESA'
                                            LEFT OUTER JOIN
                                            mtl_categories_b_kfv mcbk
                                                ON     gic.category_id =
                                                       mcbk.category_id
                                                   AND concatenated_segments NOT IN
                                                           ('N/A.N/A', 'N/A'),
                                            hz_cust_accounts    hca_i,
                                            hz_cust_acct_sites  hcas_i,
                                            hz_cust_site_uses   hcsu_i,
                                            hz_party_sites      hzps_i,
                                            hz_parties          hzp_i,
                                            hz_locations        hzl_i,
                                            hz_cust_accounts    hca_s,
                                            hz_cust_acct_sites  hcas_s,
                                            hz_cust_site_uses   hcsu_s,
                                            hz_party_sites      hzps_s,
                                            hz_parties          hzp_s,
                                            hz_locations        hzl_s
                                      WHERE     1 = 1
                                            AND ooh.header_id = ool.header_id
                                            AND ooh.sold_to_org_id =
                                                osto.organization_id
                                            AND msi.inventory_item_id =
                                                ool.inventory_item_id
                                            AND msi.organization_id = 101
                                            AND NOT EXISTS
                                                    (SELECT 1
                                                       FROM oe_order_holds_all
                                                            ooha
                                                      WHERE     ooha.line_id =
                                                                ool.line_id
                                                            AND released_flag =
                                                                'N')
                                            AND ool.invoice_to_org_id =
                                                hcsu_i.site_use_id
                                            AND hcsu_i.cust_acct_site_id =
                                                hcas_i.cust_acct_site_id
                                            AND hcas_i.cust_account_id =
                                                hca_i.cust_account_id
                                            AND hca_i.party_id = hzp_i.party_id
                                            AND hcas_i.party_site_id =
                                                hzps_i.party_site_id
                                            AND hzps_i.location_id =
                                                hzl_i.location_id
                                            AND ool.ship_to_org_id =
                                                hcsu_s.site_use_id
                                            AND hcsu_s.cust_acct_site_id =
                                                hcas_s.cust_acct_site_id
                                            AND hcas_s.cust_account_id =
                                                hca_s.cust_account_id
                                            AND hca_s.party_id = hzp_s.party_id
                                            AND hcas_s.party_site_id =
                                                hzps_s.party_site_id
                                            AND hzps_s.location_id =
                                                hzl_s.location_id
                                            AND ooh.ORG_ID = fnd_global.org_id
                                            AND opl.name != 'ARSA PROVEEDURIA'
                                            AND TRUNC (ooh.ordered_date) BETWEEN TRUNC (
                                                                                     TO_DATE (
                                                                                         P_FECHA_DESDE,
                                                                                         'YYYY/MM/DD HH24:MI:SS'))
                                                                             AND TRUNC (
                                                                                     TO_DATE (
                                                                                         P_FECHA_HASTA,
                                                                                         'YYYY/MM/DD HH24:MI:SS'))
                                            AND LTRIM (
                                                    RTRIM (
                                                        NVL (mcbk.segment1,
                                                             'Sin Asignar'))) =
                                                NVL (
                                                    P_UNIDAD_NEGOCIO,
                                                    LTRIM (
                                                        RTRIM (
                                                            NVL (mcbk.segment1,
                                                                 'Sin Asignar')))))
                                    x
                           ORDER BY 1,
                                    3,
                                    5,
                                    7)
                           AS G_LINEAS
                  FROM DUAL;

            RETURN c_cursor;
        END FXXOMARSAREPERTO;
    BEGIN
        FND_FILE.PUT_LINE (FND_FILE.LOG, 'Proceso de reporte OM Pedidos');

        BEGIN
            mo_global.set_policy_context ('S', fnd_global.org_id);
            FND_GLOBAL.APPS_INITIALIZE (fnd_global.user_id,
                                        fnd_global.resp_id,
                                        fnd_global.RESP_APPL_ID);        -- AR
        END;

        XX_REPORTES_PKG.CursorToOutput (
            p_cursor     => FXXOMARSAREPERTO,
            p_encoding   => XX_REPORTES_PKG.xml_encoding_win1252);
    EXCEPTION
        WHEN OTHERS
        THEN
            LOG (
                   'Error reporte: '
                || DBMS_UTILITY.FORMAT_ERROR_STACK
                || ' - '
                || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE);
    END reporte;
END XX_ARSA_OM_REP_PEDIDOS_PK;
/