BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;



bolinf.xx_ar_cot_pk.xx_genera_archivo


SELECT DISTINCT re.waybill_airbill AS p_nro_remito, organization_code
    FROM     XX_INV_REMITOS_IMPRESOS_V        RE
            ,WSH.WSH_NEW_DELIVERIES           WND       -- Cabecera de entrega de Pedidos
            ,WSH.wsh_delivery_assignments     WDA
            ,WSH.WSH_DELIVERY_DETAILS         WDD       -- Detalle de entrega de Pedidos
            ,hz_parties         party
            ,hz_cust_accounts   cust
            ,hz_cust_acct_sites cas
            ,hz_cust_site_uses  csu
    WHERE 1=1
          AND re.source_table in ('WSH_NEW_DELIVERIES')  -- Origen: remitos a clientes
          AND re.attribute8           is null
          --AND re.status               = 'PRINTED'
          AND (Trunc(re.creation_date) >=Trunc(sysdate)-1)                      -- Fit0 26/09/2022
          AND re.waybill_airbill      =  wnd.waybill
          AND re.organization_id      =  wnd.organization_id
          AND wnd.delivery_id         =  wda.delivery_id
          AND wda.delivery_detail_id  =  wdd.delivery_detail_id
--
          AND party.party_id          = cust.party_id
          AND cust.cust_account_id    = cas.cust_account_id
          AND cas.cust_acct_site_id   = csu.cust_acct_site_id
          AND csu.site_use_ID         = wdd.ship_to_site_use_id
          --AND nvl(party.global_attribute9,'DOMESTIC_ORIGIN') <> 'FOREIGN_ORIGIN' -- 27/02/2018 si es exportacion no generar pedido de COT
          AND Nvl( cust.global_attribute9,'DOMESTIC_ORIGIN') <> 'FOREIGN_ORIGIN'
          
          
SELECT re.waybill_airbill, Count(items.attribute13)
--        INTO    v_lineas_con_codigo_cot
        FROM    XX_INV_REMITOS_IMPRESOS_V        RE              -- Remitos
              , WSH.WSH_NEW_DELIVERIES           WND                   -- Cabecera de entrega de Pedidos
              , WSH.wsh_delivery_assignments     WDA
              , WSH.WSH_DELIVERY_DETAILS         WDD       -- Detalle de entrega de Pedidos
              , HR_ORGANIZATION_UNITS_V          O_ORG       -- Organizacion origen
              , ORG_ORGANIZATION_DEFINITIONS     O_DEF
              , MTL_SYSTEM_ITEMS                 ITEMS       -- Items de inventario
        WHERE
              re.source_table in ('WSH_NEW_DELIVERIES')      -- Origen: remitos a clientes
              AND re.waybill_airbill       =  wnd.waybill
              AND re.organization_id       =  wnd.organization_id
              AND wnd.delivery_id          =  wda.delivery_id
              AND wda.delivery_detail_id   =  wdd.delivery_detail_id
              AND wnd.organization_id      =  o_org.organization_id
              AND o_org.organization_id    =  o_def.organization_id
              AND o_def.operating_unit     =  fnd_profile.value('ORG_ID')
              AND wdd.inventory_item_id    =  items.inventory_item_id
              AND items.organization_id    =  wdd.organization_id
              ------------------------
              AND RE.source_table   in ('WSH_NEW_DELIVERIES')
              AND RE.attribute8 is null
              --AND RE.status     = 'PRINTED'
              AND Trunc(RE.creation_date)>=Trunc(sysdate)-1                     -- Fit0 26/09/2022
              --AND Trunc(RE.creation_date)>=Trunc(sysdate)-10
              AND items.attribute13 IS NOT NULL
              AND waybill_airbill in (
              SELECT DISTINCT re.waybill_airbill
    FROM     XX_INV_REMITOS_IMPRESOS_V        RE
            ,WSH.WSH_NEW_DELIVERIES           WND       -- Cabecera de entrega de Pedidos
            ,WSH.wsh_delivery_assignments     WDA
            ,WSH.WSH_DELIVERY_DETAILS         WDD       -- Detalle de entrega de Pedidos
            ,hz_parties         party
            ,hz_cust_accounts   cust
            ,hz_cust_acct_sites cas
            ,hz_cust_site_uses  csu
    WHERE 1=1
          AND re.source_table in ('WSH_NEW_DELIVERIES')  -- Origen: remitos a clientes
          AND re.attribute8           is null
          --AND re.status               = 'PRINTED'
          AND (Trunc(re.creation_date) >=Trunc(sysdate)-1)                      -- Fit0 26/09/2022
          AND re.waybill_airbill      =  wnd.waybill
          AND re.organization_id      =  wnd.organization_id
          AND wnd.delivery_id         =  wda.delivery_id
          AND wda.delivery_detail_id  =  wdd.delivery_detail_id
--
          AND party.party_id          = cust.party_id
          AND cust.cust_account_id    = cas.cust_account_id
          AND cas.cust_acct_site_id   = csu.cust_acct_site_id
          AND csu.site_use_ID         = wdd.ship_to_site_use_id
          --AND nvl(party.global_attribute9,'DOMESTIC_ORIGIN') <> 'FOREIGN_ORIGIN' -- 27/02/2018 si es exportacion no generar pedido de COT
          AND Nvl( cust.global_attribute9,'DOMESTIC_ORIGIN') <> 'FOREIGN_ORIGIN')
         group by waybill_airbill;          