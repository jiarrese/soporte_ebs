

select pov.vendor_name, exp.awt_type_code, exp.exemption_start_date, exp.exemption_end_date
from jl_zz_ap_supp_awt_types exp
join po_vendors pov on exp.vendor_id = pov.vendor_id
where awt_type_code = 'RET_IB_SF'
and exemption_rate is not null
and (exemption_start_date <= trunc(sysdate) and nvl(exemption_end_date, trunc(sysdate)) >= trunc(sysdate))
order by  1 asc


/* Formatted on 6/8/2026 15:48:23 (QP5 v5.318) */
  SELECT aps.vendor_id, aps.vendor_name, COUNT (1)
    FROM JL_ZZ_AP_SUP_AWT_CD_all jlz,
         jl_zz_ap_supp_awt_types jzasat,
         ap_suppliers           aps
   WHERE     1 = 1
         AND jzasat.supp_awt_type_id = jlz.supp_awt_type_id
         AND aps.vendor_id = jzasat.vendor_id
         AND jlz.org_id = 83
         AND jlz.primary_tax_flag = 'Y'
         AND jzasat.awt_type_code = 'RET_IB_SF'
         AND NVL (jzasat.wh_subject_flag, 'N') = 'Y'
         and aps.vendor_name = 'EL GALLO'
GROUP BY aps.vendor_id, aps.vendor_name
  HAVING COUNT (1) > 1


FROM jl_zz_ap_sup_awt_cd_all    jzasac
                                                               ,jl_zz_ap_supp_awt_types    jzasat
                                                          WHERE jaic.vendor_id                  = jzasat.vendor_id
                                                            AND jzasat.awt_type_code            = p_awt_type_code
                                                            AND NVL(jzasat.wh_subject_flag,'N') = 'Y'
                                                            AND jzasat.supp_awt_type_id         = jzasac.supp_awt_type_id(+)
                                                            AND jaic.org_id                     = NVL(jzasac.org_id,jaic.org_id)