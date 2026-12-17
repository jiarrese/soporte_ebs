BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


SELECT ja.att_comp_seq,
       ja.att_name,
       ja.att_value
FROM   jdr_attributes ja
JOIN   jdr_paths      jp ON jp.path_docid = ja.att_comp_docid
WHERE  jp.path_name = 'WOSearchCtrlVO'
AND    ja.att_name IN ('viewAttr','name','SelectList')
ORDER  BY ja.att_comp_seq
FETCH FIRST 30 ROWS ONLY;

SELECT *
FROM   fnd_descr_flex_col_usage_vl
WHERE  application_id    = 706
AND    descriptive_flexfield_name = 'WIP_DISCRETE_JOBS'
AND    column_seq_num   <= 5
ORDER  BY column_seq_num;


-- Ver el ID del campo Departamento en la búsqueda simple
SELECT ja.att_name,
       ja.att_value
FROM   jdr_attributes ja
JOIN   jdr_paths      jp ON jp.path_docid = ja.att_comp_docid
WHERE  jp.path_name = 'EAM_WO_SEARCH_RG'
AND    ja.att_value LIKE '%ept%'
AND    ja.att_name IN ('id','viewAttr','criteriaFrom','returnItem')
ORDER  BY ja.att_comp_seq;

SELECT ja.att_name,
       ja.att_value
FROM   jdr_attributes ja
JOIN   jdr_paths      jp ON jp.path_docid = ja.att_comp_docid
WHERE  jp.path_name = 'EAM_WO_SEARCH_RG'
AND    ja.att_value IN ('WODeptAS','AssignedDeptSS','DeptWoOpAS')
ORDER  BY ja.att_comp_seq, ja.att_seq;

SELECT ja.att_name,
       ja.att_value
FROM   jdr_attributes ja
JOIN   jdr_paths      jp ON jp.path_docid = ja.att_comp_docid
WHERE  jp.path_name  = 'EAM_WO_SEARCH_RG'
AND    ja.att_comp_docid IN (
    SELECT ja2.att_comp_docid
    FROM   jdr_attributes ja2
    WHERE  ja2.att_value = 'WODeptAS'
    AND    ja2.att_name  = 'id'
)
ORDER  BY ja.att_name;

SELECT ja.att_comp_docid,
       ja.att_comp_seq,
       ja.att_name,
       ja.att_value
FROM   jdr_attributes ja
WHERE  ja.att_value = 'WODeptAS'
ORDER  BY ja.att_comp_docid, ja.att_comp_seq;

SELECT ja.att_comp_seq,
       ja.att_name,
       ja.att_value
FROM   jdr_attributes ja
WHERE  ja.att_comp_docid = 26532
AND    ja.att_comp_seq IN (25,26,27,28,317,318,319,320,321,322)
ORDER  BY ja.att_comp_seq, ja.att_seq;

SELECT ja.att_comp_seq,
       ja.att_name,
       ja.att_value
FROM   jdr_attributes ja
WHERE  ja.att_comp_docid = 26532
AND    ja.att_value LIKE '%ttribute%'
ORDER  BY ja.att_comp_seq, ja.att_seq;


SELECT ja.att_comp_seq,
       ja.att_name,
       ja.att_value
FROM   jdr_attributes ja
JOIN   jdr_paths      jp ON jp.path_docid = ja.att_comp_docid
WHERE  jp.path_name = 'XxWorkOrderResultsVOEx'
AND    ja.att_value LIKE '%ttribute3%'
ORDER  BY ja.att_comp_seq;

SELECT ja.att_name,
       ja.att_value
FROM   jdr_attributes ja
WHERE  ja.att_comp_docid = (
    SELECT path_docid 
    FROM   jdr_paths 
    WHERE  path_name = 'EAM_WO_SEARCH_RG'
    AND    path_type = 'DOCUMENT'
    AND    rownum    = 1)
AND    ja.att_name = 'viewInstanceName'
ORDER  BY ja.att_comp_seq;


SELECT ja.att_name,
       ja.att_value
FROM   jdr_attributes ja
WHERE  ja.att_comp_docid IN (
    SELECT path_docid FROM jdr_paths WHERE path_name = 'EAM_WO_SEARCH_RG')
AND    ja.att_value LIKE '%WorkOrder%'
AND    ja.att_name IN ('viewName','voName','viewInstanceName')
ORDER  BY ja.att_comp_seq;

Pedido de Trabajo		ARE-23241


SELECT wdj.wip_entity_id, we.wip_entity_name, wdj.attribute3
FROM wip_discrete_jobs wdj
JOIN wip_entities we ON we.wip_entity_id = wdj.wip_entity_id
WHERE wdj.attribute3 IS NOT NULL
