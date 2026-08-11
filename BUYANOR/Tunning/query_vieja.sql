BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


select *
from hr_operating_units

SELECT hou.organization_id          AS org_id,
       hou.name                     AS operating_unit,
       hoi_le.org_information3      AS legal_entity_id,
       xep.name                     AS legal_entity,
       gl.ledger_id,
       gl.name                      AS ledger
FROM   hr_organization_units        hou,
       hr_organization_information  hoi_ou,   -- clasificación OU
       hr_organization_information  hoi_le,   -- LE + ledger de la OU
       xle_entity_profiles          xep,
       gl_ledgers                   gl
WHERE  hou.organization_id          = 824
AND    hoi_ou.organization_id       = hou.organization_id
AND    hoi_ou.org_information_context = 'CLASS'
AND    hoi_ou.org_information1       = 'OPERATING_UNIT'
AND    hoi_le.organization_id        = hou.organization_id
AND    hoi_le.org_information_context = 'Operating Unit Information'
AND    xep.legal_entity_id           = TO_NUMBER(hoi_le.org_information3)
AND    gl.ledger_id                  = TO_NUMBER(hoi_le.org_information2);


SELECT organization_id, name
FROM   hr_all_organization_units
WHERE  organization_id = 824;

select *
from fnd_flex_value_sets f, fnd_flex_values_vl  v
where    f.flex_value_set_name   = 'XX_INV_UNI_NEGOCIO'
  	      and f.flex_value_set_id  = v.flex_value_set_id
order by nvl(v.description ,' ')


-- 1) Volumen real por un mes (poné el org_id y rango reales)
SELECT COUNT(*)
FROM   ra_customer_trx_all
WHERE  org_id = 824
AND    trx_date >= TO_DATE('01/05/2026','DD/MM/YYYY')
AND    trx_date <  TO_DATE('01/06/2026','DD/MM/YYYY');

-- 2) Qué indexa hoy RA_CUSTOMER_TRX_N5 y los demás candidatos
SELECT i.index_name, c.column_position, c.column_name
FROM   dba_ind_columns c, dba_indexes i
WHERE  i.table_name = 'RA_CUSTOMER_TRX_ALL'
AND    i.owner = 'AR'
AND    i.index_name = c.index_name
AND    i.owner = c.index_owner
AND    i.index_name IN ('RA_CUSTOMER_TRX_N5','XX_RA_CUSTOMER_TRX_N26','RA_CUSTOMER_TRX_N4')
ORDER  BY i.index_name, c.column_position;


-- ¿La sentencia real en cache filtra por ATTRIBUTE1?
SELECT sql_id, sql_fulltext
FROM   v$sql
WHERE  sql_id = 'axuj2u7mv3y85';


ALTER SESSION SET statistics_level = ALL;
-- ejecutar la query por mayo completo, :B1 = NULL, org 824



/* Formatted on 25/6/2026 10:14:30 (QP5 v5.318) */
  SELECT /*+ LEADING(C B A G GIC MCS MCBK)
           USE_NL(B) USE_NL(A) USE_NL(GIC) USE_NL(MCBK)
           NO_USE_MERGE_CARTESIAN(@SEL$1) */
         DISTINCT
         A.SEGMENT1 AS ITEM, MCBK.CONCATENATED_SEGMENTS AS UNIDAD_NEGOCIO
    FROM MTL_ITEM_CATEGORIES  GIC,
         MTL_CATEGORY_SETS_TL MCS,
         MTL_CATEGORIES_B_KFV MCBK,
         MTL_SYSTEM_ITEMS_FVL A,
         RA_CUSTOMER_TRX_LINES B,
         RA_CUSTOMER_TRX      C,
         RA_CUST_TRX_TYPES    F,
         HR_ORGANIZATION_UNITS G
   WHERE     1 = 1
         AND GIC.INVENTORY_ITEM_ID = A.INVENTORY_ITEM_ID
         AND MCS.CATEGORY_SET_ID = GIC.CATEGORY_SET_ID
         AND MCS.CATEGORY_SET_ID = GIC.CATEGORY_SET_ID
         AND MCS.LANGUAGE = 'ESA'
         AND GIC.CATEGORY_ID = MCBK.CATEGORY_ID(+)
         AND MCS.CATEGORY_SET_NAME = 'XX_INV_UNI_NEGOCIO'
         AND MCBK.CONCATENATED_SEGMENTS NOT IN ('N/A.N/A', 'N/A')
         AND A.ORGANIZATION_ID = 101
         AND A.INVENTORY_ITEM_ID = B.INVENTORY_ITEM_ID
         AND B.CUSTOMER_TRX_ID = C.CUSTOMER_TRX_ID
         AND C.CUST_TRX_TYPE_ID = F.CUST_TRX_TYPE_ID
         AND B.WAREHOUSE_ID = G.ORGANIZATION_ID
         AND C.TRX_DATE >= :B3
         AND C.TRX_DATE <= :B2
         AND UPPER (MCBK.CONCATENATED_SEGMENTS) =
             UPPER (NVL (:B1, MCBK.CONCATENATED_SEGMENTS))
ORDER BY A.SEGMENT1


SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

