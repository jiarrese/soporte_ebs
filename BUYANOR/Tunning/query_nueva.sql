BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;



WITH items_vendidos AS (
    SELECT /*+ MATERIALIZE */ DISTINCT B.INVENTORY_ITEM_ID
    FROM   RA_CUSTOMER_TRX_LINES B,
           RA_CUSTOMER_TRX       C,
           RA_CUST_TRX_TYPES     F,
           HR_ORGANIZATION_UNITS G
    WHERE  B.CUSTOMER_TRX_ID   = C.CUSTOMER_TRX_ID
    AND    C.CUST_TRX_TYPE_ID  = F.CUST_TRX_TYPE_ID
    AND    B.WAREHOUSE_ID      = G.ORGANIZATION_ID
    AND    C.TRX_DATE         >= :B3
    AND    C.TRX_DATE         <= :B2
    AND    B.INVENTORY_ITEM_ID IS NOT NULL
)
SELECT DISTINCT
       A.SEGMENT1                  AS ITEM,
       MCBK.CONCATENATED_SEGMENTS  AS UNIDAD_NEGOCIO
FROM   items_vendidos        IV,
       MTL_SYSTEM_ITEMS_FVL  A,
       MTL_ITEM_CATEGORIES   GIC,
       MTL_CATEGORY_SETS_TL  MCS,
       MTL_CATEGORIES_B_KFV  MCBK
WHERE  A.INVENTORY_ITEM_ID   = IV.INVENTORY_ITEM_ID
AND    A.ORGANIZATION_ID     = 101
AND    GIC.INVENTORY_ITEM_ID = A.INVENTORY_ITEM_ID
AND    MCS.CATEGORY_SET_ID   = GIC.CATEGORY_SET_ID
AND    MCS.LANGUAGE          = 'ESA'
AND    MCS.CATEGORY_SET_NAME = 'XX_INV_UNI_NEGOCIO'
AND    GIC.CATEGORY_ID       = MCBK.CATEGORY_ID(+)
AND    MCBK.CONCATENATED_SEGMENTS NOT IN ('N/A.N/A','N/A')
AND    UPPER(MCBK.CONCATENATED_SEGMENTS) =
       UPPER(NVL(:B1, MCBK.CONCATENATED_SEGMENTS))
ORDER  BY A.SEGMENT1;


xx_ar_reportes_ventas_pk


with items_vendidos as (
        select /*+ materialize */ distinct b.inventory_item_id, b.warehouse_id
        from   ra_customer_trx_lines    b
              ,ra_customer_trx          c
              ,ra_cust_trx_types        f
        where  b.customer_trx_id   = c.customer_trx_id
        and    c.cust_trx_type_id  = f.cust_trx_type_id
        and    c.trx_date         >= :P_FECHA_DESDE
        and    c.trx_date         <= :P_FECHA_HASTA
        and    b.inventory_item_id is not null
        and    b.warehouse_id      is not null
    )
    select distinct a.segment1               as item
                   ,cat.category_concat_segs as unidad_negocio
    from   items_vendidos        iv
          ,mtl_system_items_fvl  a
          ,mtl_item_categories_v cat
          ,hr_organization_units g
    where  a.inventory_item_id        = iv.inventory_item_id
    and    a.organization_id          = 101
    and    iv.warehouse_id            = g.organization_id
    and    a.inventory_item_id        = cat.inventory_item_id
    and    a.organization_id          = cat.organization_id
    and    cat.category_set_name      = 'XX_INV_UNI_NEGOCIO'
    and    cat.category_concat_segs   not in ('N/A.N/A','N/A')
    and    Upper(cat.category_concat_segs) = Upper(Nvl(:P_UNIDAD_NEGOCIO, cat.category_concat_segs))
    order by a.segment1;
    
SELECT i.index_name, c.column_position, c.column_name
FROM   dba_ind_columns c, dba_indexes i
WHERE  i.table_name  = 'WSH_NEW_DELIVERIES'
AND    i.owner       = 'WSH'
AND    i.index_name  = c.index_name
--AND    i.index_owner = c.index_owner
AND    c.column_name = 'WAYBILL'
ORDER  BY i.index_name, c.column_position;


SELECT COUNT(*)                                  total_filas,
       COUNT(DISTINCT waybill)                   waybills_distintos,
       COUNT(waybill)                            con_waybill
FROM   wsh.wsh_new_deliveries;


CREATE INDEX WSH.XX_WSH_NEW_DELIVERIES_WAYBILL
   ON WSH.WSH_NEW_DELIVERIES (WAYBILL);
   