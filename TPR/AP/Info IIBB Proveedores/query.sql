BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 896);
END;

select *
from hr_operating_units
where name = 'TPR UO'

SELECT
    s.vendor_name                                   AS proveedor,
    s.segment1                                      AS numero_proveedor,
    s.global_attribute2                             AS cuit,
    hou.name                                        AS unidad_operativa,
    -- Tab en pantalla
    awt.awt_type_code                               AS tipo_retencion,
    awt.wh_subject_flag                             AS sujeto_retencion,
    awt.tax_authority_type                          AS tipo_autoridad,
    -- Detalle del código (JL_ZZ_AP_SUP_AWT_CD)
    tc.name                                         AS codigo_impuesto,
    tc.description                                  AS descripcion_impuesto,
    cd.primary_tax_flag                             AS es_primario,
    cd.exemption_start_date                         AS exencion_desde,
    cd.exemption_end_date                           AS exencion_hasta,
    cd.exemption_rate                               AS tasa_exencion,
    cd.effective_start_date                         AS vigencia_desde,
    cd.effective_end_date                           AS vigencia_hasta
FROM
    jl_zz_ap_supp_awt_types     awt
    JOIN ap_suppliers            s    ON s.vendor_id      = awt.vendor_id
    JOIN jl_zz_ap_sup_awt_cd     cd   ON cd.supp_awt_type_id = awt.supp_awt_type_id
    JOIN ap_tax_codes_all        tc   ON tc.tax_id        = cd.tax_id
    JOIN hr_operating_units      hou  ON hou.organization_id = cd.org_id
WHERE 1=1
--    (
--        UPPER(awt.awt_type_code) LIKE '%MI%'   -- Misiones: RET_IB_MI
--        OR UPPER(awt.awt_type_code) LIKE '%ME%' -- Mendoza:  RET_IB_ME
--    )
    AND cd.primary_tax_flag = 'Y'
ORDER BY
    s.vendor_name,
    awt.awt_type_code,
    tc.name;