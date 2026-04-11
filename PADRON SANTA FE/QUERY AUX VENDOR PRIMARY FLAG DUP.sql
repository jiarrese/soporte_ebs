BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 1839);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;




update (
select *--count(1)
from fnd_concurrent_requests
where concurrent_program_id = 89358
--and request_id = 132082723
and phase_code = 'P' and status_code = 'I'
) set hold_flag = 'Y'


select distinct parent_request_id, concurrent_program_id
from fnd_concurrent_requests
where concurrent_program_id = 89358
--and request_id = 132082723
and phase_code = 'P' and status_code = 'I'

select *
from fnd_concurrent_requests
where request_id in (
132078911,
132078906,
132078905,
132078897,
132078901,
132078910,
132078895,
132078919,
132078914,
132078908,
132078913,
132078912,
132078894,
132078902,
132075302,
132078899,
132078918,
132078903,
132078898,
132078904,
132078917,
132078896,
132078900,
132078916,
132078915,
132078907,
132078909
)

select x.*, x.rowid
from fnd_concurrent_requests x
where request_id = 132079815


select sysdate from dual


select *
from xx_jl_ap_ibsf_in

select *
from hr_operating_units

select supp_awt_type_id, tax_id
from JL_ZZ_AP_SUP_AWT_CD_ALL
where org_id = 84

JL_ZZ_AP_SUP_AWT_CD_U2


nuevo de retencion

select *
from JL_ZZ_AP_SUP_AWT_CD_ALL
where org_id = 1839

select jzasat.vendor_id, awtcd.SUPP_AWT_TYPE_ID, count(1)
from jl_zz_ap_sup_awt_cd_all awtcd,
jl_zz_ap_supp_awt_types            jzasat
where awtcd.SUPP_AWT_TYPE_ID = jzasat.SUPP_AWT_TYPE_ID
and PRIMARY_TAX_FLAG = 'Y'
and awtcd.org_id = 1839
--and jzasat.vendor_id = 1210
--jaic.supp_awt_code_id_new IS NULL 
--          AND jaic.status                = 'SUCCESS'
--          AND jaic.request_id            = fnd_global.conc_request_id 
--          AND jaic.vendor_id             = jzasat.vendor_id 
          AND jzasat.awt_type_code       = :p_awt_type_code 
group by jzasat.vendor_id, awtcd.SUPP_AWT_TYPE_ID
having count(1) > 1

select *
from hr_operating_units

select *
from ap_tax_codes_all
where tax_id in (
1067293,
1749282,
365494,
3374809,
2891580,
3249687,
3374844
)     

select *
from po_vendors
where vendor_id in (
122146,
767823,
3447342
)

121798
,281103
,109640
,537820
,107983
,3488
,1507037
,3208
,280528
,1121004
)
 

DE GREFF EDUARDO FRANCISCO
HILADOS ESPERANZA DE H.BRUSA
ENCOMIENDAS MICRONORTE -Enrique Villalba
BAILIN BERNARDO
SANTIANO DANILO IDELBERTO
CECILIA M.DE LOS ANGELES VICENTIN
IMHOFF MELISA MARTA
WETTSTEIN GABRIELA LIDIA
LDC ARGENTINA S.A.
QUICK FASHION S.A.
FILO COLOR S.A.
J. LLORENTE Y CIA. S.A.

          
          
          AND NOT EXISTS (SELECT 1 
                            FROM jl_zz_ap_sup_awt_cd_all jzasac 
                           WHERE jzasac.supp_awt_type_id =  
                                 jzasat.supp_awt_type_id 
                             AND jzasac.tax_id           =  
                                 jaic.tax_id_new 
                           )
                           
                           
                           
select *
from hr_operating_units                           


select x.*, x.rowid
from fnd_concurrent_requests x
where request_id = 132083079


SELECT SYSDATE FROM DUAL


select *
from xx_jl_ap_ibsf_cont_debug


select COUNT(1)
from XX_JL_AR_IBSF_CONT
WHERE 1=1--PUBLICATION_DATE >= TRUNC(SYSDATE)-10
and regime = 'R'
