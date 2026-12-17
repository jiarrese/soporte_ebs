BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 164);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


-- Integrator
SELECT *--integrator_code, application_short_name
FROM   bne_integrators_vl
WHERE  integrator_code LIKE '%XX_AP_ARSA_WA_INTF_XINTG%';

-- Layouts asociados
SELECT *--layout_code, application_short_name
FROM   bne_layouts_vl
WHERE  integrator_code = '&integrator_code';

-- Mappings asociados
SELECT *--mapping_code
FROM   bne_mappings_vl
WHERE  integrator_code = '&integrator_code';

-- Contents (si tu integrador tiene plantilla Excel con contenido asociado)
SELECT *--content_code
FROM   bne_contents_vl
WHERE  integrator_code = '&integrator_code';



/* bajar ldt */

FNDLOAD apps/K#_Tn5fv9t@PAAA1I 0 Y DOWNLOAD $BNE_TOP/patch/115/import/bneintegrator.lct XX_AP_ARSA_WA_INTF_XINTG.ldt BNE_INTEGRATORS INTEGRATOR_ASN="XBOL" INTEGRATOR_CODE="XX_AP_ARSA_WA_INTF_XINTG"

FNDLOAD apps/K#_Tn5fv9t@PAAA1I 0 Y DOWNLOAD $BNE_TOP/patch/115/import/bnelay.lct XXAPARSAWACARGADECOMPROBANTESC.ldt BNE_LAYOUTS LAYOUT_ASN="XBOL" LAYOUT_CODE="XXAPARSAWACARGADECOMPROBANTESC"

FNDLOAD apps/K#_Tn5fv9t@PAAA1I 0 Y DOWNLOAD $BNE_TOP/patch/115/import/bnelay.lct XXAPARSAWACARGADECOMPROBANTESP.ldt BNE_LAYOUTS LAYOUT_ASN="XBOL" LAYOUT_CODE="XXAPARSAWACARGADECOMPROBANTESP"

FNDLOAD apps/K#_Tn5fv9t@PAAA1I 0 Y DOWNLOAD $BNE_TOP/patch/115/import/bnelay.lct LAYOUT_0XVV7.ldt BNE_LAYOUTS LAYOUT_ASN="XBOL" LAYOUT_CODE="LAYOUT_0XVV7"

FNDLOAD apps/K#_Tn5fv9t@PAAA1I 0 Y DOWNLOAD $BNE_TOP/patch/115/import/bnelay.lct XXAPARSAWACARGADECOMPROBANTESU.ldt BNE_LAYOUTS LAYOUT_ASN="XBOL" LAYOUT_CODE="XXAPARSAWACARGADECOMPROBANTESU"

FNDLOAD apps/K#_Tn5fv9t@PAAA1I 0 Y DOWNLOAD $BNE_TOP/patch/115/import/bnecont.lct XX_AP_ARSA_WA_INTF_CNT1.ldt BNE_CONTENTS CONTENT_ASN="XBOL" CONTENT_CODE="XX_AP_ARSA_WA_INTF_CNT1"

/* subir ldt */

FNDLOAD apps/K#_Tn5fv9t@PAAA1I 0 Y UPLOAD $BNE_TOP/patch/115/import/bneintegrator.lct XX_AP_ARSA_WA_INTF_XINTG.ldt

FNDLOAD apps/K#_Tn5fv9t@PAAA1I 0 Y UPLOAD $BNE_TOP/patch/115/import/bnelay.lct XXAPARSAWACARGADECOMPROBANTESC.ldt

FNDLOAD apps/K#_Tn5fv9t@PAAA1I 0 Y UPLOAD $BNE_TOP/patch/115/import/bnelay.lct XXAPARSAWACARGADECOMPROBANTESP.ldt

FNDLOAD apps/K#_Tn5fv9t@PAAA1I 0 Y UPLOAD $BNE_TOP/patch/115/import/bnelay.lct LAYOUT_0XVV7.ldt

FNDLOAD apps/K#_Tn5fv9t@PAAA1I 0 Y UPLOAD $BNE_TOP/patch/115/import/bnelay.lct XXAPARSAWACARGADECOMPROBANTESU.ldt

FNDLOAD apps/K#_Tn5fv9t@PAAA1I 0 Y UPLOAD $BNE_TOP/patch/115/import/bnecont.lct XX_AP_ARSA_WA_INTF_CNT1.ldt


select *
from BNE_INTERFACE_COLS_tl
where last_update_date like sysdate