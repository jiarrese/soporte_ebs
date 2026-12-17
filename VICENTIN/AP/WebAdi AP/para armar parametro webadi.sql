BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


SELECT 
    fa_layout.application_short_name || ':' || blb.layout_code AS parametro_bne_layout,
    fa_int.application_short_name || ':' || blb.integrator_code AS parametro_bne_integrator,
    blt.user_name AS nombre_del_layout,
    blb.layout_code AS codigo_interno_layout,
    fa_layout.application_short_name AS aplicacion_layout
FROM 
    bne_layouts_b blb
INNER JOIN 
    bne_layouts_tl blt 
    ON blb.application_id = blt.application_id 
    AND blb.layout_code = blt.layout_code
INNER JOIN 
    fnd_application fa_layout 
    ON blb.application_id = fa_layout.application_id
INNER JOIN 
    fnd_application fa_int 
    ON blb.integrator_app_id = fa_int.application_id
WHERE 
    blt.language = USERENV('LANG')       
   and fa_layout.application_short_name = 'XBOL'
    
    -- Puedes buscar por el pedazo de código que te da el error:
    AND blb.layout_code LIKE '%0XVV7%'
    -- O descomentar la línea de abajo y buscar por el nombre que le diste al layout en la pantalla:
    -- AND UPPER(blt.user_name) LIKE UPPER('%Nombre de tu Layout%');
    
XBOL:XXAPWACARGADECOMPROBANTESUSD
XBOL:XXAPWACARGADECOMPROBANTESCONLI
    
bne:page=BneCreateDoc&bne:viewer=BNE:EXCEL2016&bne:reporting=N&bne:integrator=XBOL:XX_AP_WA_INTF_XINTG&bne:layout=XBOL:LAYOUT_0XVV7&bne:content=XBOL:XX_AP_WA_INTF_CNT1&bne:noreview=Y
bne:page=BneCreateDoc&bne:viewer=BNE:EXCEL2010&bne:reporting=N&bne:integrator=XBOL:XX_AP_WA_INTF_XINTG&bne:layout=XBOL:XXAPWACARGADECOMPROBANTESUSD&bne:content=XBOL:XX_AP_WA_INTF_CNT1&bne:noreview=Y

bne:page=BneCreateDoc&bne:viewer=BNE:EXCEL2016&bne:reporting=N&bne:integrator=XBOL:XX_AP_WA_INTF_XINTG&bne:layout=XBOL:LAYOUT_0XVV7&bne:content=XBOL:XX_AP_WA_INTF_CNT1&bne:noreview=Y
bne:page=BneCreateDoc&bne:viewer=BNE:EXCEL2010&bne:reporting=N&bne:integrator=XBOL:XX_AP_WA_INTF_XINTG&bne:layout=XBOL:XXAPWACARGADECOMPROBANTESCONLI&bne:content=XBOL:XX_AP_WA_INTF_CNT1&bne:noreview=Y

bne:page=BneCreateDoc&bne:viewer=BNE:EXCEL2010&bne:reporting=N&bne:integrator=XBOL:XX_AP_WA_INTF_XINTG&bne:layout=XBOL:LAYOUT_YPEFM&bne:content=XBOL:XX_AP_WA_INTF_CNT1&bne:noreview=Y
