CREATE OR REPLACE PACKAGE BODY BOLINF.XX_JL_AR_PADRON_IBSF_PKG AS
/* $Header: %M% %I% %G% %U% porting ship $ */
/*=========================================================================+
|                                                                          |
| Private Procedure                                                        |
|    display_message_split                                                 |
|                                                                          |
| Description                                                              |
|    Procedimiento que despliega un mensaje en varias lineas, de acuerdo   |
|    al largo a la linea.                                                  |
|                                                                          |
| Parameters                                                               |
|    p_output  IN     VARCHAR2 Tipo de salida para desplegar.              |
|    p_message IN     VARCHAR2 Mensaje.                                    |
|                                                                          |
+=========================================================================*/
PROCEDURE display_message_split(p_output  IN      VARCHAR2
                               ,p_message IN      VARCHAR2
                               )
IS
  v_cnt             NUMBER(15);
  v_message_length  NUMBER(15);
  v_message         VARCHAR2(4000);
  v_mesg_error      VARCHAR2(32767);
BEGIN
  -- ---------------------------------------------------------------------------
  -- Obtengo la longitud del mensaje.
  -- ---------------------------------------------------------------------------
  v_message_length := g_message_length;
  IF p_output         = 'DBMS' AND
     g_message_length > 255    THEN
     v_message_length := 255;
  END IF;
  -- ---------------------------------------------------------------------------
  -- Despliego el mensaje.
  -- ---------------------------------------------------------------------------
  FOR v_cnt IN 1..40000/v_message_length LOOP
      v_message := NULL;
      IF v_cnt = 1 THEN
         IF LENGTH(p_message) >= v_cnt * v_message_length THEN
            v_message := SUBSTR(p_message ,1 ,v_cnt * v_message_length);
         ELSE
            IF LENGTH(p_message) >= 1 AND LENGTH(p_message) <  v_cnt * v_message_length THEN
               v_message := SUBSTR(p_message ,1 );
            END IF;
         END IF;
      ELSE
         IF LENGTH(p_message) >= v_cnt * v_message_length THEN
            v_message := SUBSTR(p_message,((v_cnt-1) * v_message_length) + 1 ,v_message_length);
         ELSE
            IF LENGTH(p_message) >= ((v_cnt-1) * v_message_length) AND LENGTH(p_message) < v_cnt * v_message_length THEN
               v_message := SUBSTR(p_message,((v_cnt-1) * v_message_length) + 1);
            END IF;
         END IF;
      END IF;
      v_message := LTRIM(RTRIM(v_message));
      IF v_message IS NOT NULL THEN
         IF p_output = 'DBMS' THEN
            DBMS_OUTPUT.PUT_LINE(v_message);
         ELSIF p_output = 'CONC_LOG' THEN
            fnd_file.put(fnd_file.log,v_message);
            fnd_file.new_line(fnd_file.log ,1 );
         END IF;
      END IF;
  END LOOP;
EXCEPTION
  WHEN others THEN
    NULL;
END display_message_split;

/*=========================================================================+
|                                                                          |
| Private Procedure                                                        |
|    debug                                                                 |
|                                                                          |
| Description                                                              |
|    Procedimiento privado que escribe el debug.                           |
|                                                                          |
| Parameters                                                               |
|    p_message IN      VARCHAR2 Mensaje de Debug.                          |
|    p_type    IN      VARCHAR2 Tipo de Mensaje de Debug.                  |
|                                                                          |
+=========================================================================*/
PROCEDURE debug(p_message IN      VARCHAR2
               ,p_type    IN      VARCHAR2 DEFAULT NULL
               )
IS
  v_message VARCHAR2(32767);
BEGIN
  IF g_debug_flag = 'Y' THEN
     IF p_type IS NULL THEN
        v_message := SUBSTR(p_message ,1 ,32767);
     ELSE
        v_message := SUBSTR(TO_CHAR(SYSDATE ,'DD-MM-YYYY HH24:MI:SS') || ' - ' || p_message ,1 ,32767);
     END IF;
     display_message_split(p_output  => g_debug_mode
                          ,p_message => v_message
                          );
  END IF;
EXCEPTION
  WHEN others THEN
    NULL;
END debug;

/*=========================================================================+
| Private Function insert_debug                                            |
|                                                                          |
| Description                                                              |
|    Funcion privada que inserta en las tablas de debug.                   |
| Parameters                                                               |
|    p_source     IN      VARCHAR2 Origen.                                 |
|    p_request_id IN      NUMBER   Id de concurrente.                      |
|    p_mesg_error OUT     VARCHAR2 Mensaje de error.                       |
+=========================================================================*/
FUNCTION insert_debug(p_source     IN      VARCHAR2
                     ,p_request_id IN      NUMBER
                     ,p_mesg_error OUT     VARCHAR2
                     ) RETURN BOOLEAN
IS
  -- ---------------------------------------------------------------------------
  -- Declaracion de Variables.
  -- ---------------------------------------------------------------------------
  v_calling_sequence VARCHAR2(2000);

BEGIN
  -- ---------------------------------------------------------------------------
  -- Inicializo variables Grales de Ejecucion.
  -- ---------------------------------------------------------------------------
  v_calling_sequence := 'XX_JL_AR_PADRON_IBSF_PKG.INSERT_DEBUG';
  debug(v_calling_sequence ,'1' );
  -- ---------------------------------------------------------------------------
  -- Inserto la tabla temporal de contribuyentes en la tabla de debug.
  -- ---------------------------------------------------------------------------
  debug(v_calling_sequence || '. Insertando la tabla temporal de contribuyentes en la tabla de debug.' ,'1' );
  BEGIN
    INSERT INTO xx_jl_ar_ibsf_cont_debug
    SELECT jaic.*
      FROM XX_JL_AR_IBSF_CONT_TEMP jaic
     WHERE jaic.request_id = p_request_id;
  EXCEPTION
    WHEN others THEN
      p_mesg_error := 'Error insertando la tabla temporal de contribuyentes en la tabla de debug  (xx_jl_ar_ibsf_cont_debug). ' || SQLERRM;
      RETURN (FALSE);
  END;
  debug(v_calling_sequence || '. Se insertaron: ' || NVL(SQL%ROWCOUNT,0) || ' registros en la tabla (xx_jl_ar_ibsf_cont_debug)' ,'1' );
  -- ------------------------------------------------------------------------
  -- Inserto la tabla temporal de comprobantes en la tabla de debug.
  -- ------------------------------------------------------------------------
  IF p_source = 'AP' THEN
     debug(v_calling_sequence || '. Insertando la tabla temporal de comprobantes en la tabla de debug.' ,'1' );
     BEGIN
       INSERT INTO xx_jl_ar_ibsf_inv_debug
       SELECT jaii.*
         FROM xx_jl_ar_ibsf_inv_temp jaii
        WHERE jaii.request_id = p_request_id;
     EXCEPTION
       WHEN others THEN
         p_mesg_error := 'Error insertando la tabla temporal de comprobantes en la tabla de debug (xx_jl_ar_ibsf_inv_debug). ' || SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence || '. Se insertaron: ' || NVL(SQL%ROWCOUNT,0) || ' registros ' || 'en la tabla (xx_jl_ar_ibsf_inv_debug)' ,'1' );
  END IF;
  RETURN (TRUE);
EXCEPTION
  WHEN others THEN
    p_mesg_error := v_calling_sequence || '. Error general insertando en las tablas de debug. ' || SQLERRM;
    RETURN (FALSE);
END insert_debug;

/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    vendors                                                               |
|                                                                          |
| Description                                                              |
|    Funcion private que compara y actualiza los proveedores con el padron |
|    de contribuyentes de Ingresos Brutos de Santa Fe.                     |
|                                                                          |
| Parameters                                                               |
|    p_awt_type_code      IN      VARCHAR2 Tipo de retencion.              |
|    p_tax_authority_type IN      VARCHAR2 Tipo de autoridad fiscal.       |
|    p_rate_default       IN      NUMBER   Tasa por defecto.               |
|    p_start_date         IN      DATE     Fecha de inicio del periodo.    |
|    p_end_date           IN      DATE     Fecha de fin del periodo.       |
|    p_cuit               IN      VARCHAR2 Cuit.                           |
|    p_all_orgs           IN      VARCHAR2 Flag de todas las unidades      |
|                                          operativas.                     |
|    p_draft_mode         IN      VARCHAR2 Modo borrador.                  |
|    p_territorial_flag   IN      VARCHAR2 Flag de territorial.            |
|    p_mesg_error         OUT     VARCHAR2 Mensaje de error.               |
|                                                                          |
+=========================================================================*/
FUNCTION vendors(p_awt_type_code      IN      VARCHAR2
                ,p_tax_authority_type IN      VARCHAR2
                ,p_rate_default       IN      NUMBER
                ,p_start_date         IN      DATE
                ,p_end_date           IN      DATE
                ,p_cuit               IN      VARCHAR2
                ,p_all_orgs           IN      VARCHAR2 DEFAULT 'N'
                ,p_draft_mode         IN      VARCHAR2 DEFAULT 'N'
                ,p_territorial_flag   IN      VARCHAR2
                ,p_mesg_error         OUT     VARCHAR2
                ) RETURN BOOLEAN
IS
  -- ---------------------------------------------------------------------------
  -- Declaracion de Variables.
  -- ---------------------------------------------------------------------------
  v_stmt             VARCHAR2(4000);
  v_calling_sequence VARCHAR2(2000);
  v_org_id           NUMBER(15);
BEGIN
  -- ---------------------------------------------------------------------------
  -- Inicializo variables Grales de Ejecucion.
  -- ---------------------------------------------------------------------------
  v_calling_sequence := 'XX_JL_AR_PADRON_IBSF_PKG.VENDORS';
  v_org_id           := mo_global.get_current_org_id;
  debug(v_calling_sequence ,'1' );
  -- ---------------------------------------------------------------------------
  -- Inserto los proveedores del padron de contribuyentes en la tabla temporal.
  -- ---------------------------------------------------------------------------
  debug(v_calling_sequence || '. Insertando los proveedores del padron ' || 'de contribuyentes en la tabla temporal.' ,'1' );
  BEGIN
    INSERT INTO XX_JL_AR_IBSF_CONT_TEMP
      ( publication_date
      , start_date
      , end_date
      , cuit
      , contributor_type
      , add_flag
      , update_rate_flag
      , rate_perc
      , rate_awt
      , group_perc
      , group_awt
      , source
      , vendor_id
      , org_id
      , status
      , request_id
      , program_application_id
      , program_id
      , program_update_date
      , last_update_date
      , last_updated_by
      , creation_date
      , created_by
      , last_update_login
      )
      SELECT jaic.publication_date                                                        -- publication_date
           , jaic.start_date                                                              -- start_date
           , jaic.end_date                                                                -- end_date
           , NVL(jaic.cuit, nvl(pv.individual_1099,pv.num_1099)||pv.global_attribute12)   -- cuit
           , jaic.contributor_type                                                        -- contributor_type
           , jaic.add_flag                                                                -- add_flag
           , jaic.update_rate_flag                                                        -- update_rate_flag
           , p_rate_default                                                               -- rate_perc
           , NVL(jaic.rate, p_rate_default)                                               -- rate_awt
           , NULL                                                                         -- group_perc
           , group_number                                                                 -- group_awt
           , 'AP'                                                                         -- source
           , pv.vendor_id                                                                 -- vendor_id
           , v_org_id                                                                     -- org_id
           , 'SUCCESS'                                                                    -- status
           , fnd_global.conc_request_id                                                   -- request_id
           , fnd_global.prog_appl_id                                                      -- program_application_id
           , fnd_global.conc_program_id                                                   -- program_id
           , SYSDATE                                                                      -- program_update_date
           , SYSDATE                                                                      -- last_update_date
           , fnd_global.user_id                                                           -- last_updated_by
           , SYSDATE                                                                      -- creation_date
           , fnd_global.user_id                                                           -- created_by
           , fnd_global.login_id                                                          -- last_update_login
        FROM xx_jl_ar_ibsf_cont    jaic
           , po_vendors            pv
       WHERE pv.global_attribute_category = 'JL.AR.APXVDMVD.SUPPLIERS'
         AND pv.global_attribute9         = 'DOMESTIC_ORIGIN'
         AND pv.global_attribute10        = '80'
         and nvl(pv.individual_1099,pv.num_1099)||pv.global_attribute12 IS NOT NULL
         AND nvl(pv.individual_1099,pv.num_1099)||pv.global_attribute12  =  NVL(p_cuit, nvl(pv.individual_1099,pv.num_1099)||pv.global_attribute12)
         AND nvl(pv.individual_1099,pv.num_1099)||pv.global_attribute12  = jaic.cuit(+)
         AND jaic.regime(+)                                              = 'R'
         AND (NVL(jaic.start_date, p_start_date) BETWEEN p_start_date
                                                     AND p_end_date
          OR  NVL(jaic.end_date, p_end_date) BETWEEN p_start_date
                                                 AND p_end_date);

        commit;

  EXCEPTION
    WHEN others THEN
      p_mesg_error := 'Error insertando '                             ||
                      'los proveedores del padron de contribuyentes ' ||
                      'en la tabla temporal '                         ||
                      'XX_JL_AR_IBSF_CONT_TEMP. '          ||
                      SQLERRM;
      RETURN (FALSE);
  END;
  debug(v_calling_sequence                   ||
        '. Se insertaron: '                  ||
        TO_CHAR(SQL%ROWCOUNT)                ||
        ' registros en la tabla '            ||
        'XX_JL_AR_IBSF_CONT_TEMP'
       ,'1'
       );


  -- ---------------------------------------------------------------------------
  -- Si se debe procesar todas las unidades operativas de Argentina, inserto los
  -- proveedores del padron de contribuyentes para todas las unidades operativas
  -- en la tabla temporal.
  -- ---------------------------------------------------------------------------
  IF p_all_orgs = 'Y' THEN
     debug(v_calling_sequence                           ||
           '. Insertando los proveedores del padron '   ||
           'de contribuyentes para todas las unidades ' ||
           'operativas en la tabla temporal.'
          ,'1'
          );
     BEGIN
       INSERT INTO XX_JL_AR_IBSF_CONT_TEMP
         ( publication_date
         , start_date
         , end_date
         , cuit
         , contributor_type
         , add_flag
         , update_rate_flag
         , rate_perc
         , rate_awt
         , group_perc
         , group_awt
         , source
         , vendor_id
         , org_id
         , status
         , request_id
         , program_application_id
         , program_id
         , program_update_date
         , last_update_date
         , last_updated_by
         , creation_date
         , created_by
         , last_update_login
         )
         SELECT jaic.publication_date       -- publication_date
              , jaic.start_date             -- start_date
              , jaic.end_date               -- end_date
              , jaic.cuit                   -- cuit
              , jaic.contributor_type       -- contributor_type
              , jaic.add_flag               -- add_flag
              , jaic.update_rate_flag       -- update_rate_flag
              , jaic.rate_perc              -- rate_perc
              , jaic.rate_awt               -- rate_awt
              , jaic.group_perc             -- group_perc
              , jaic.group_awt              -- group_awt
              , jaic.source                 -- source
              , jaic.vendor_id              -- vendor_id
              , hou.organization_id         -- org_id
              , jaic.status                 -- status
              , jaic.request_id             -- request_id
              , jaic.program_application_id -- program_application_id
              , jaic.program_id             -- program_id
              , jaic.program_update_date    -- program_update_date
              , jaic.last_update_date       -- last_update_date
              , jaic.last_updated_by        -- last_updated_by
              , jaic.creation_date          -- creation_date
              , jaic.created_by             -- created_by
              , jaic.last_update_login      -- last_update_login
           FROM hr_locations_all            hl
              , hr_all_organization_units   haou
              , hr_operating_units          hou
              , XX_JL_AR_IBSF_CONT_TEMP     jaic
          WHERE jaic.status          = 'SUCCESS'
            AND jaic.request_id      = fnd_global.conc_request_id
            AND jaic.org_id         != hou.organization_id
            AND hou.organization_id  = haou.organization_id
            AND haou.location_id     = hl.location_id
            AND hl.country           = 'AR';

            COMMIT;
     EXCEPTION
       WHEN others THEN
         p_mesg_error := 'Error insertando '                             ||
                         'los proveedores del padron de contribuyentes ' ||
                         'para todas las unidades operativas '           ||
                         'en la tabla temporal '                         ||
                         'XX_JL_AR_IBSF_CONT_TEMP. '          ||
                         SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence                   ||
           '. Se insertaron: '                  ||
           TO_CHAR(SQL%ROWCOUNT)                ||
           ' registros en la tabla '            ||
           'XX_JL_AR_IBSF_CONT_TEMP'
          ,'1'
          );
  END IF;
  -- ---------------------------------------------------------------------------
  -- Actualizo el estado de los proveedores que no se deben procesar por que
  -- la provincia de la retencion no es territorial, no existen en el padron y
  -- no tienen el tipo de retencion, en la tabla temporal.
  -- ---------------------------------------------------------------------------
  IF p_territorial_flag = 'N' THEN
     debug(v_calling_sequence                                                 ||
           '. Actualizando el estado de los proveedores que no se deben '     ||
           'procesar por que la provincia de la retencion no es territorial, '||
           'no existen en el padron y no tienen el tipo de retencion, '       ||
           'en la tabla temporal'
          ,'1'
          );
     BEGIN
       UPDATE XX_JL_AR_IBSF_CONT_TEMP jaic
          SET status                 = 'NOPROCESS'
        WHERE jaic.publication_date IS NULL
          AND jaic.status            = 'SUCCESS'
          AND jaic.request_id        = fnd_global.conc_request_id
          AND NOT EXISTS
              (SELECT 1
                 FROM jl_zz_ap_supp_awt_types    jzasat
                WHERE jaic.vendor_id                  = jzasat.vendor_id
                  AND jzasat.awt_type_code            = p_awt_type_code
                  AND NVL(jzasat.wh_subject_flag,'N') = 'Y');

     EXCEPTION
       WHEN others THEN
         p_mesg_error := 'Error actualizando '                            ||
                         'el estado de los proveedores que no se deben '  ||
                         'procesar por que la provincia de la retencion ' ||
                         'no es territorial, no existen en el padron y '  ||
                         'no tienen el tipo de retencion, '               ||
                         'de la tabla temporal '                          ||
                         'XX_JL_AR_IBSF_CONT_TEMP. '           ||
                         SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence                   ||
           '. Se actualizaron: '                ||
           TO_CHAR(SQL%ROWCOUNT)                ||
           ' registros en la tabla '            ||
           'XX_JL_AR_IBSF_CONT_TEMP'
          ,'1'
          );
  END IF;
  -- ---------------------------------------------------------------------------
  -- Obtengo el codigo de retencion actual.
  -- ---------------------------------------------------------------------------
  debug(v_calling_sequence                            ||
        '. Obteniendo el codigo de retencion actual.'
       ,'1'
       );
  BEGIN
    UPDATE XX_JL_AR_IBSF_CONT_TEMP jaic
       SET supp_awt_type_id                           = (SELECT jzasat.supp_awt_type_id
                                                           FROM jl_zz_ap_supp_awt_types jzasat
                                                          WHERE jaic.vendor_id          = jzasat.vendor_id
                                                            AND jzasat.awt_type_code    = p_awt_type_code)
         , (supp_awt_code_id_current, tax_id_current) = (SELECT MIN(DECODE(jzasac.primary_tax_flag,'Y',jzasac.supp_awt_code_id,NULL)) supp_awt_code_id
                                                              , MIN(DECODE(jzasac.primary_tax_flag,'Y',jzasac.tax_id,NULL))      tax_id
                                                           FROM jl_zz_ap_sup_awt_cd_all    jzasac
                                                               ,jl_zz_ap_supp_awt_types    jzasat
                                                          WHERE jaic.vendor_id                  = jzasat.vendor_id
                                                            AND jzasat.awt_type_code            = p_awt_type_code
                                                            AND NVL(jzasat.wh_subject_flag,'N') = 'Y'
                                                            AND jzasat.supp_awt_type_id         = jzasac.supp_awt_type_id(+)
                                                            AND jaic.org_id                     = NVL(jzasac.org_id,jaic.org_id)
                                                       GROUP BY jzasat.supp_awt_type_id)
     WHERE jaic.status     = 'SUCCESS'
       AND jaic.request_id = fnd_global.conc_request_id;

  EXCEPTION
    WHEN others THEN
      p_mesg_error := 'Error obteniendo '                    ||
                      'el codigo de retencion actual '       ||
                      'en la tabla temporal '                ||
                      'XX_JL_AR_IBSF_CONT_TEMP. ' ||
                      SQLERRM;
      RETURN (FALSE);
  END;
  debug(v_calling_sequence                   ||
        '. Se actualizaron: '                ||
        TO_CHAR(SQL%ROWCOUNT)                ||
        ' registros en la tabla '            ||
        'XX_JL_AR_IBSF_CONT_TEMP'
       ,'1'
       );
  -- ---------------------------------------------------------------------------
  -- Obtengo el codigo de retencion nuevo.
  -- ---------------------------------------------------------------------------
  debug(v_calling_sequence                           ||
        '. Obteniendo el codigo de retencion nuevo.'
       ,'1'
       );
  BEGIN
    UPDATE XX_JL_AR_IBSF_CONT_TEMP jaic1
       SET tax_id_new = (SELECT MIN(DECODE(NVL(a.tax_rate,-99), NVL(aatrn.tax_rate,-98), a.tax_id, atcn.tax_id))
                           FROM ap_awt_tax_rates_all       aatrn
                              , ap_tax_codes_all           atcn
                              , XX_JL_AR_IBSF_CONT_TEMP    jaic2
                              , (SELECT jaic3.ROWID            row_id
                                      , atcc.tax_id
                                      , aatrc.tax_rate
                                   FROM ap_awt_tax_rates_all     aatrc
                                      , ap_tax_codes_all         atcc
                                      , XX_JL_AR_IBSF_CONT_TEMP  jaic3
                                  WHERE jaic3.tax_id_current               = atcc.tax_id
                                    AND jaic3.org_id                       = atcc.org_id
                                    AND NVL(atcc.global_attribute_category, 'JL.AR.APXTADTC.TAX_NAMES') = 'JL.AR.APXTADTC.TAX_NAMES'
                                    AND NVL(atcc.global_attribute4, p_awt_type_code)   = p_awt_type_code
                                    AND NVL(atcc.tax_type, 'AWT')                      = 'AWT'
                                    AND NVL(atcc.enabled_flag, 'Y')                    = 'Y'                                    
                                    AND SYSDATE                                       <= NVL(atcc.inactive_date, SYSDATE + 1)
                                    AND atcc.name                                      = aatrc.tax_name(+)
                                    AND atcc.org_id                                    = aatrc.org_id(+)
                                    AND SYSDATE BETWEEN NVL(aatrc.start_date, SYSDATE - 1)
                                                    AND NVL(aatrc.end_date, SYSDATE + 1)
                                   ) a
                          WHERE jaic1.rowid                    = jaic2.rowid
                            AND jaic2.rowid                    = a.row_id(+)
                            AND atcn.global_attribute_category = 'JL.AR.APXTADTC.TAX_NAMES'
                            AND atcn.global_attribute4         = p_awt_type_code
                            AND atcn.tax_type                  = 'AWT'
                            AND atcn.enabled_flag              = 'Y'
--                            AND atcn.attribute2                = jaic2.contributor_type
                            AND SYSDATE                       <= NVL(atcn.inactive_date, SYSDATE + 1)
                            AND jaic2.org_id                   = atcn.org_id
                            AND atcn.name                      = aatrn.tax_name
                            AND jaic2.rate_awt                 = aatrn.tax_rate
                            AND SYSDATE BETWEEN NVL(aatrn.start_date, SYSDATE - 1)
                                            AND NVL(aatrn.end_date, SYSDATE + 1)
                            AND atcn.org_id                    = aatrn.org_id
                          )
     WHERE jaic1.status     = 'SUCCESS'
       AND jaic1.request_id = fnd_global.conc_request_id;

  EXCEPTION
    WHEN others THEN
      p_mesg_error := 'Error obteniendo '                    ||
                      'el codigo de retencion nuevo '        ||
                      'en la tabla temporal '                ||
                      'XX_JL_AR_IBSF_CONT_TEMP. ' ||
                      SQLERRM;
      RETURN (FALSE);
  END;
  debug(v_calling_sequence                   ||
        '. Se actualizaron: '                ||
        TO_CHAR(SQL%ROWCOUNT)                ||
        ' registros en la tabla '            ||
        'XX_JL_AR_IBSF_CONT_TEMP'
       ,'1'
       );
  debug(v_calling_sequence                               ||
        '. Obteniendo el id de asociacion al proveedor ' ||
        'del codigo de retencion nuevo.'
       ,'1'
       );
  BEGIN
    UPDATE XX_JL_AR_IBSF_CONT_TEMP jaic
       SET supp_awt_code_id_new =
           (SELECT MIN(jzasac.supp_awt_code_id)
              FROM jl_zz_ap_sup_awt_cd_all       jzasac
                  ,jl_zz_ap_supp_awt_types       jzasat
             WHERE jaic.vendor_id                = jzasat.vendor_id(+)
               AND NVL(jzasat.awt_type_code
                      ,p_awt_type_code
                      )                          = p_awt_type_code
               AND jzasat.supp_awt_type_id       = jzasac.supp_awt_type_id(+)
               AND jaic.tax_id_new               = NVL(jzasac.tax_id
                                                      ,jaic.tax_id_new
                                                      )
               AND jaic.org_id                   = NVL(jzasac.org_id
                                                      ,jaic.org_id
                                                      )
           )
     WHERE jaic.status     = 'SUCCESS'
       AND jaic.request_id = fnd_global.conc_request_id;
  EXCEPTION
    WHEN others THEN
      p_mesg_error := 'Error obteniendo '                    ||
                      'el id de asociacion al proveedor '    ||
                      'del codigo de retencion nuevo '       ||
                      'en la tabla temporal '                ||
                      'XX_JL_AR_IBSF_CONT_TEMP. ' ||
                      SQLERRM;
      RETURN (FALSE);
  END;
  debug(v_calling_sequence                   ||
        '. Se actualizaron: '                ||
        TO_CHAR(SQL%ROWCOUNT)                ||
        ' registros en la tabla '            ||
        'XX_JL_AR_IBSF_CONT_TEMP'
       ,'1'
       );
  -- ---------------------------------------------------------------------------
  -- Actualizo los mensajes y estados en la tabla temporal.
  -- ---------------------------------------------------------------------------
  debug(v_calling_sequence                                            ||
        '. Actualizando los mensajes y estados en la tabla temporal.'
       ,'1'
       );
  BEGIN
    UPDATE XX_JL_AR_IBSF_CONT_TEMP jaic
       SET messages_text =
           SUBSTR(TRIM(SUBSTR(DECODE(jaic.tax_id_new
                                    ,NULL,' - Tasa retencion ' ||
                                          'nueva inexistente'
                                    ,' '
                                    )
                             ,4
                             )
                      )
                 ,1
                 ,4000
                 )
          ,status =
           DECODE(jaic.tax_id_new
                 ,NULL,'ERROR'
                 ,DECODE(NVL(TO_CHAR(jaic.supp_awt_type_id)        ,'X') ||
                         '-'                                             ||
                         NVL(TO_CHAR(jaic.supp_awt_code_id_current),'X') ||
                         '-'                                             ||
                         NVL(TO_CHAR(jaic.tax_id_current)          ,'X')
                        ,NVL(TO_CHAR(jaic.supp_awt_type_id)    ,'Y') ||
                         '-'                                         ||
                         NVL(TO_CHAR(jaic.supp_awt_code_id_new),'Y') ||
                         '-'                                         ||
                         NVL(TO_CHAR(jaic.tax_id_new)          ,'Y'),'NOCHANGE'
                        ,jaic.status
                        )
                 )
     WHERE jaic.status     = 'SUCCESS'
       AND jaic.request_id = fnd_global.conc_request_id;
  EXCEPTION
    WHEN others THEN
      p_mesg_error := 'Error actualizando '                  ||
                      'los mensajes y estados '              ||
                      'en la tabla temporal '                ||
                      'XX_JL_AR_IBSF_CONT_TEMP. ' ||
                      SQLERRM;
      RETURN (FALSE);
  END;
  debug(v_calling_sequence                   ||
        '. Se actualizaron: '                ||
        TO_CHAR(SQL%ROWCOUNT)                ||
        ' registros en la tabla '            ||
        'XX_JL_AR_IBSF_CONT_TEMP'
       ,'1'
       );
  IF p_draft_mode = 'N' THEN
     -- ------------------------------------------------------------------------
     -- Actualizo el codigo actual de retencion de los proveedores como no
     -- primario
     -- ------------------------------------------------------------------------
     debug(v_calling_sequence                              ||
           '. Actualizando el codigo actual de retencion ' ||
           'de los proveedores como no primario.'
          ,'1'
          );
     BEGIN

       v_stmt := ' UPDATE jl_zz_ap_sup_awt_cd_all jzasac ' ||
                 ' SET attribute14       = jzasac.primary_tax_flag ' ||
                    ' ,attribute15       = fnd_global.conc_request_id ' ||
                    ' ,primary_tax_flag  = ''N'' ' ||
                    ' ,last_update_date  = SYSDATE ' ||
                    ' ,last_updated_by   = fnd_global.user_id ' ||
                    ' ,last_update_login = fnd_global.login_id ' ||
               ' WHERE EXISTS ' ||
                        ' (SELECT 1 ' ||
                        ' FROM XX_JL_AR_IBSF_CONT_TEMP jaic ' ||
                       ' WHERE jzasac.supp_awt_type_id = jaic.supp_awt_type_id ' ||
                         ' AND jzasac.supp_awt_code_id = jaic.supp_awt_code_id_current ' ||
                         ' AND jzasac.primary_tax_flag = ''Y'' ' ||
                         ' AND jzasac.org_id           = jaic.org_id ' ||
                         ' AND jaic.status             = ''SUCCESS'' ' ||
                         ' AND jaic.request_id         = fnd_global.conc_request_id ' ||
                     ' ) ' ;

        EXECUTE IMMEDIATE v_stmt;

     EXCEPTION
       WHEN others THEN
         p_mesg_error := 'Error actualizando '                             ||
                         'el codigo actual de retencion '                  ||
                         'de los proveedores como no primario '            ||
                         'en la tabla codigos de retencion del proveedor ' ||
                         'JL_ZZ_AP_SUP_AWT_CD_ALL. '                       ||
                         SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence        ||
           '. Se actualizaron: '     ||
           TO_CHAR(SQL%ROWCOUNT)     ||
           ' registros en la tabla ' ||
           'JL_ZZ_AP_SUP_AWT_CD_ALL'
          ,'1'
          );
     -- ------------------------------------------------------------------------
     -- Actualizo el codigo nuevo de retencion de los proveedores como primario.
     -- ------------------------------------------------------------------------
     debug(v_calling_sequence                            ||
           '. Actualizando el codigo nuevo de '          ||
           'retencion de los proveedores como primario.'
          ,'1'
          );
     BEGIN
       v_stmt :=
       ' UPDATE jl_zz_ap_sup_awt_cd_all jzasac ' ||
       '   SET attribute14       = jzasac.primary_tax_flag ' ||
       '      ,attribute15       = fnd_global.conc_request_id ' ||
       '      ,primary_tax_flag  = ''Y'' ' ||
       '      ,last_update_date  = SYSDATE ' ||
       '      ,last_updated_by   = fnd_global.user_id ' ||
       '      ,last_update_login = fnd_global.login_id ' ||
       ' WHERE EXISTS ' ||
       '       (SELECT 1 ' ||
       '          FROM XX_JL_AR_IBSF_CONT_TEMP jaic ' ||
       '         WHERE jzasac.supp_awt_type_id = jaic.supp_awt_type_id ' ||
       '           AND jzasac.supp_awt_code_id = jaic.supp_awt_code_id_new ' ||
       '           AND jzasac.tax_id           = jaic.tax_id_new ' ||
       '           AND jzasac.org_id           = jaic.org_id ' ||
       '           AND jaic.status             = ''SUCCESS'' ' ||
       '           AND jaic.request_id         = fnd_global.conc_request_id ' ||
       '       ) ' ;

       EXECUTE IMMEDIATE v_stmt;

     EXCEPTION
       WHEN others THEN
         p_mesg_error := 'Error actualizando '                             ||
                         'el codigo nuevo de retencion '                   ||
                         'de los proveedores como primario '               ||
                         'en la tabla codigos de retencion del proveedor ' ||
                         'JL_ZZ_AP_SUP_AWT_CD_ALL. '                       ||
                         SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence        ||
           '. Se actualizaron: '     ||
           TO_CHAR(SQL%ROWCOUNT)     ||
           ' registros en la tabla ' ||
           'JL_ZZ_AP_SUP_AWT_CD_ALL'
          ,'1'
          );
     -- ------------------------------------------------------------------------
     -- Inserto el tipo de retencion en los proveedores.
     -- ------------------------------------------------------------------------
     debug(v_calling_sequence                                      ||
           '. Insertando el tipo de retencion en los proveedores.'
          ,'1'
          );
     BEGIN
        v_stmt :=
       ' INSERT INTO jl_zz_ap_supp_awt_types ' ||
       '  (supp_awt_type_id ' ||
       '  ,vendor_id ' ||
       '  ,awt_type_code ' ||
       '  ,wh_subject_flag ' ||
       '  ,tax_authority_type ' ||
       '  ,created_by ' ||
       '  ,creation_date ' ||
       '  ,last_updated_by ' ||
       '  ,last_update_date ' ||
       '  ,exemption_start_date ' ||
       '  ,exemption_end_date ' ||
       '  ,exemption_rate ' ||
       '  ,multilat_start_date ' ||
       '  ,multilat_end_date ' ||
       '  ,multilateral_rate ' ||
       '  ,attribute_category ' ||
       '  ,attribute1 ' ||
       '  ,attribute2 ' ||
       '  ,attribute3 ' ||
       '  ,attribute4 ' ||
       '  ,attribute5 ' ||
       '  ,attribute6 ' ||
       '  ,attribute7 ' ||
       '  ,attribute8 ' ||
       '  ,attribute9 ' ||
       '  ,attribute10 ' ||
       '  ,attribute11 ' ||
       '  ,attribute12 ' ||
       '  ,attribute13 ' ||
       '  ,attribute14 ' ||
       '  ,attribute15 ' ||
       '  ,last_update_login ' ||
       '  ) ' ||
         ' SELECT jl_zz_ap_supp_awt_types_s.nextval ' || -- supp_awt_type_id
               ' ,a.vendor_id                       ' || -- vendor_id
               ' ,:p_awt_type_code                   ' || -- awt_type_code
               ' ,''Y''                               ' || -- wh_subject_flag
               ' ,:p_tax_authority_type              ' || -- tax_authority_type
               ' ,fnd_global.user_id                ' || -- created_by
               ' ,SYSDATE                           ' || -- creation_date
               ' ,fnd_global.user_id                ' || -- last_updated_by
               ' ,SYSDATE                           ' || -- last_update_date
               ' ,NULL                              ' || -- exemption_start_date
               ' ,NULL                              ' || -- exemption_end_date
               ' ,NULL                              ' || -- exemption_rate
               ' ,NULL                              ' || -- multilat_start_date
               ' ,NULL                              ' || -- multilat_end_date
               ' ,NULL                              ' || -- multilateral_rate
               ' ,NULL                              ' || -- attribute_category
               ' ,NULL                              ' || -- attribute1
               ' ,NULL                              ' || -- attribute2
               ' ,NULL                              ' || -- attribute3
               ' ,NULL                              ' || -- attribute4
               ' ,NULL                              ' || -- attribute5
               ' ,NULL                              ' || -- attribute6
               ' ,NULL                              ' || -- attribute7
               ' ,NULL                              ' || -- attribute8
               ' ,NULL                              ' || -- attribute9
               ' ,NULL                              ' || -- attribute10
               ' ,NULL                              ' || -- attribute11
               ' ,NULL                              ' || -- attribute12
               ' ,NULL                              ' || -- attribute13
               ' ,NULL                              ' || -- attribute14
               ' ,fnd_global.conc_request_id        ' || -- attribute15
               ' ,fnd_global.login_id               ' || -- last_update_login
           ' FROM (SELECT DISTINCT ' ||
           '            jaic.vendor_id ' ||
           '       FROM XX_JL_AR_IBSF_CONT_TEMP jaic ' ||
           '      WHERE jaic.supp_awt_type_id IS NULL ' ||
           '        AND jaic.status            = ''SUCCESS'' ' ||
           '        AND jaic.request_id        = fnd_global.conc_request_id ' ||
           '    ) a ';

        EXECUTE IMMEDIATE v_stmt USING p_awt_type_code, p_tax_authority_type;

     EXCEPTION
       WHEN others THEN
         p_mesg_error := 'Error insertando '                                ||
                         'el tipo de retencion en los proveedores '         ||
                         'en la tabla de tipo de retencion de proveedores ' ||
                         'JL_ZZ_AP_SUPP_AWT_TYPES. '                        ||
                         SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence        ||
           '. Se insertaron: '       ||
           TO_CHAR(SQL%ROWCOUNT)     ||
           ' registros en la tabla ' ||
           'JL_ZZ_AP_SUPP_AWT_TYPES'
          ,'1'
          );
     -- ------------------------------------------------------------------------
     -- Activo el tipo de retencion en los proveedores.
     -- ------------------------------------------------------------------------
     debug(v_calling_sequence                                      ||
           '. Activando el tipo de retencion en los proveedores.'
          ,'1'
          );
     BEGIN
        v_stmt :=
           ' UPDATE jl_zz_ap_supp_awt_types jzasat ' ||
           '    SET attribute14            = jzasat.wh_subject_flag ' ||
           '      ,attribute15            = fnd_global.conc_request_id ' ||
           '      ,jzasat.wh_subject_flag = ''Y'' ' ||
           '      ,last_update_date       = SYSDATE ' ||
           '      ,last_updated_by        = fnd_global.user_id ' ||
           '      ,last_update_login      = fnd_global.login_id ' ||
           ' WHERE EXISTS ' ||
           '       (SELECT 1 ' ||
           '          FROM XX_JL_AR_IBSF_CONT_TEMP jaic ' ||
           '         WHERE jzasat.supp_awt_type_id = jaic.supp_awt_type_id ' ||
           '           AND jzasat.vendor_id        = jaic.vendor_id ' ||
           '           AND jaic.supp_awt_type_id IS NOT NULL ' ||
           '           AND jaic.publication_date IS NOT NULL ' ||
           '           AND jaic.status             = ''SUCCESS'' ' ||
           '           AND jaic.request_id         = fnd_global.conc_request_id ' ||
           '       ) ' ||
           '   AND NVL(jzasat.wh_subject_flag,''N'') = ''N'' ';

        EXECUTE IMMEDIATE v_stmt ;

     EXCEPTION
       WHEN OTHERS THEN
         p_mesg_error := 'Error activando '                                ||
                         'el tipo de retencion en los proveedores '        ||
                         'en la tabla codigos de retencion del proveedor ' ||
                         'JL_ZZ_AP_SUPP_AWT_TYPES. '                       ||
                         SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence        ||
           '. Se actualizaron: '     ||
           TO_CHAR(SQL%ROWCOUNT)     ||
           ' registros en la tabla ' ||
           'JL_ZZ_AP_SUPP_AWT_TYPES'
          ,'1'
          );
     -- ------------------------------------------------------------------------
     -- Inserto el codigo nuevo de retencion de los proveedores como primario.
     -- ------------------------------------------------------------------------
     debug(v_calling_sequence                            ||
           '. Insertando el codigo nuevo de '            ||
           'retencion de los proveedores como primario.'
          ,'1'
          );
     BEGIN
        v_stmt :=
        ' INSERT INTO jl_zz_ap_sup_awt_cd_all ' ||
        ' (supp_awt_code_id ' ||
        ',supp_awt_type_id ' ||
        ',tax_id ' ||
        ',primary_tax_flag ' ||
        ',created_by ' ||
        ',creation_date ' ||
        ',last_updated_by ' ||
        ',last_update_date ' ||
        ',exemption_start_date ' ||
        ',exemption_end_date ' ||
        ',exemption_rate ' ||
        ',attribute_category ' ||
        ',attribute1 ' ||
        ',attribute2 ' ||
        ',attribute3 ' ||
        ',attribute4 ' ||
        ',attribute5 ' ||
        ',attribute6 ' ||
        ',attribute7 ' ||
        ',attribute8 ' ||
        ',attribute9 ' ||
        ',attribute10 ' ||
        ',attribute11 ' ||
        ',attribute12 ' ||
        ',attribute13 ' ||
        ',attribute14 ' ||
        ',attribute15 ' ||
        ',last_update_login ' ||
        ',org_id ' ||
        ') ' ||
        'SELECT jl_zz_ap_sup_awt_cd_s.nextval    ' || -- supp_awt_code_id
             ' ,jzasat.supp_awt_type_id          ' || -- supp_awt_type_id
             ' ,jaic.tax_id_new                  ' || -- tax_id
             ' ,''Y''                            ' || -- primary_tax_flag
             ' ,fnd_global.user_id               ' || -- created_by
             ' ,SYSDATE                          ' || -- creation_date
             ' ,fnd_global.user_id               ' || -- last_updated_by
             ' ,SYSDATE                          ' || -- last_update_date
             ' ,NULL                             ' || -- exemption_start_date
             ' ,NULL                             ' || -- exemption_end_date
             ' ,NULL                             ' || -- exemption_rate
             ' ,NULL                             ' || -- attribute_category
             ' ,NULL                             ' || -- attribute1
             ' ,NULL                             ' || -- attribute2
             ' ,NULL                             ' || -- attribute3
             ' ,NULL                             ' || -- attribute4
             ' ,NULL                             ' || -- attribute5
             ' ,NULL                             ' || -- attribute6
             ' ,NULL                             ' || -- attribute7
             ' ,NULL                             ' || -- attribute8
             ' ,NULL                             ' || -- attribute9
             ' ,NULL                             ' || -- attribute10
             ' ,NULL                             ' || -- attribute11
             ' ,NULL                             ' || -- attribute12
             ' ,NULL                             ' || -- attribute13
             ' ,NULL                             ' || -- attribute14
             ' ,fnd_global.conc_request_id       ' || -- attribute15
             ' ,fnd_global.login_id              ' || -- last_update_login
             ' ,jaic.org_id                      ' || -- org_id
         ' FROM jl_zz_ap_supp_awt_types            jzasat ' ||
         '     ,XX_JL_AR_IBSF_CONT_TEMP jaic ' ||
         'WHERE jaic.supp_awt_code_id_new IS NULL ' ||
         '  AND jaic.status                = ''SUCCESS'' ' ||
         '  AND jaic.request_id            = fnd_global.conc_request_id ' ||
         '  AND jaic.vendor_id             = jzasat.vendor_id ' ||
         '  AND jzasat.awt_type_code       = :p_awt_type_code ' ||
         '  AND NOT EXISTS (SELECT 1 ' ||
                          '   FROM jl_zz_ap_sup_awt_cd_all jzasac ' ||
                          '  WHERE jzasac.supp_awt_type_id =  ' ||
                          '        jzasat.supp_awt_type_id ' ||
                          '    AND jzasac.tax_id           =  ' ||
                          '        jaic.tax_id_new ' ||
                          '  )        ' ;

        EXECUTE IMMEDIATE v_stmt USING p_awt_type_code;



     EXCEPTION
       WHEN others THEN
         p_mesg_error := 'Error insertando '                               ||
                         'el codigo nuevo de retencion '                   ||
                         'de los proveedores como primario '               ||
                         'en la tabla codigos de retencion del proveedor ' ||
                         'JL_ZZ_AP_SUP_AWT_CD_ALL. '                       ||
                         SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence        ||
           '. Se Insertaron: '       ||
           TO_CHAR(SQL%ROWCOUNT)     ||
           ' registros en la tabla ' ||
           'JL_ZZ_AP_SUP_AWT_CD_ALL'
          ,'1'
          );
     -- ------------------------------------------------------------------------
     -- Actualizo los id de los tipos de retencion y id de codigos de retencion
     -- nuevo en la tabla temporal.
     -- ------------------------------------------------------------------------
     debug(v_calling_sequence                                      ||
           '. Actualizo los id de los tipos de retencion y id de ' ||
           'codigos de retencion nuevo en la tabla temporal.'
          ,'1'
          );
     BEGIN
       UPDATE XX_JL_AR_IBSF_CONT_TEMP jaic
          SET (supp_awt_type_id
              ,supp_awt_code_id_new
              )                     =
              (SELECT jzasac.supp_awt_type_id
                     ,jzasac.supp_awt_code_id
                 FROM jl_zz_ap_sup_awt_cd_all jzasac
                     ,jl_zz_ap_supp_awt_types jzasat
                WHERE jaic.vendor_id          = jzasat.vendor_id
                  AND jzasat.awt_type_code    = p_awt_type_code
                  AND jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
                  AND jaic.tax_id_new         = jzasac.tax_id
                  AND jaic.org_id             = jzasac.org_id
              )
        WHERE jaic.status                 = 'SUCCESS'
          AND jaic.request_id             = fnd_global.conc_request_id
          AND (jaic.supp_awt_type_id     IS NULL
           OR  jaic.supp_awt_code_id_new IS NULL
              );
     EXCEPTION
       WHEN others THEN
         p_mesg_error := 'Error actualizando '                  ||
                         'los id de los tipos de retencion y '  ||
                         'id de codigos de retencion nuevo'     ||
                         'en la tabla temporal '                ||
                         'XX_JL_AR_IBSF_CONT_TEMP. ' ||
                         SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence                   ||
           '. Se actualizaron: '                ||
           TO_CHAR(SQL%ROWCOUNT)                ||
           ' registros en la tabla '            ||
           'XX_JL_AR_IBSF_CONT_TEMP'
          ,'1'
          );
  END IF;
  RETURN (TRUE);
EXCEPTION
  WHEN others THEN
    p_mesg_error := v_calling_sequence                 ||
                    '. Error general '                 ||
                    'procesando '                      ||
                    'proveedores de Cuentas a Pagar. ' ||
                    SQLERRM;
    debug(v_calling_sequence ||
          '. '               ||
          p_mesg_error
         ,'1'
         );
    RETURN (FALSE);
END vendors;
/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    invoices                                                              |
|                                                                          |
| Description                                                              |
|    Funcion privada que compara y actualiza los comprobantes con el padron|
|    de contribuyentes de Ingresos Brutos de Santa Fe.                     |
|                                                                          |
| Parameters                                                               |
|    p_awt_type_code        IN      VARCHAR2 Tipo de retencion.            |
|    p_province_code        IN      VARCHAR2 Codigo de provincia.          |
|    p_territorial_flag     IN      VARCHAR2 Flag de territorial.          |
|    p_excluding_trx_letter IN      VARCHAR2 Letra de transaccion a        |
|                                            excluir.                      |
|    p_draft_mode           IN      VARCHAR2 Modo borrador.                |
|    p_mesg_error           OUT     VARCHAR2 Mensaje de error.             |
|                                                                          |
+=========================================================================*/
FUNCTION invoices(p_awt_type_code        IN      VARCHAR2
                 ,p_province_code        IN      VARCHAR2
                 ,p_territorial_flag     IN      VARCHAR2
                 ,p_excluding_trx_letter IN      VARCHAR2
                 ,p_draft_mode           IN      VARCHAR2 DEFAULT 'N'
                 ,p_mesg_error           OUT     VARCHAR2
                 ) RETURN BOOLEAN
IS
  -- ---------------------------------------------------------------------------
  -- Declaracion de Variables.
  -- ---------------------------------------------------------------------------
  v_stmt             VARCHAR2(4000);
  v_calling_sequence VARCHAR2(2000);
BEGIN
  -- ---------------------------------------------------------------------------
  -- Inicializo variables Grales de Ejecucion.
  -- ---------------------------------------------------------------------------
  v_calling_sequence := 'XX_JL_AR_PADRON_IBSF_PKG.INVOICES';
  debug(v_calling_sequence
       ,'1'
       );
  -- ---------------------------------------------------------------------------
  -- Inserto los comprobantes en la tabla temporal.
  -- ---------------------------------------------------------------------------
  debug(v_calling_sequence                                    ||
        '. Insertando los comprobantes en la tabla temporal.'
       ,'1'
       );
  BEGIN
    INSERT INTO xx_jl_ar_ibsf_inv_temp
      (vendor_id
      ,invoice_id
      ,invoice_distribution_id
      ,distribution_line_number
      ,line_type_lookup_code
      ,ship_to_province_code
      ,inv_distrib_awt_id
      ,supp_awt_type_id
      ,tax_id_current
      ,supp_awt_code_id_new
      ,tax_id_new
      ,org_id
      ,status
      ,request_id
      ,program_application_id
      ,program_id
      ,program_update_date
      ,last_update_date
      ,last_updated_by
      ,creation_date
      ,created_by
      ,last_update_login
      )
      SELECT jaic.vendor_id               -- vendor_id
            ,aid.invoice_id               -- invoice_id
            ,aid.invoice_distribution_id  -- invoice_distribution_id
            -- R12 no se utiliza mas el distribution_line_number
            ,-99                          -- distribution_line_number
            ,aid.line_type_lookup_code    -- line_type_lookup_code
            ,hl.region_2                  -- ship_to_province_code
            ,jzaidw.inv_distrib_awt_id    -- inv_distrib_awt_id
            ,jaic.supp_awt_type_id        -- supp_awt_type_id
            ,jzasac.tax_id                -- tax_id_current
            ,jaic.supp_awt_code_id_new    -- supp_awt_code_id_new
            ,jaic.tax_id_new              -- tax_id_new
            ,jaic.org_id                  -- org_id
            ,'SUCCESS'                    -- status
            ,fnd_global.conc_request_id   -- request_id
            ,fnd_global.prog_appl_id      -- program_application_id
            ,fnd_global.conc_program_id   -- program_id
            ,SYSDATE                      -- program_update_date
            ,SYSDATE                      -- last_update_date
            ,fnd_global.user_id           -- last_updated_by
            ,SYSDATE                      -- creation_date
            ,fnd_global.user_id           -- created_by
            ,fnd_global.login_id          -- last_update_login
        FROM jl_zz_ap_supp_awt_types            jzasat
            ,jl_zz_ap_sup_awt_cd_all            jzasac
            ,jl_zz_ap_inv_dis_wh_all            jzaidw
            ,hr_locations_all                   hl
            ,ap_invoice_distributions_all       aid
            ,ap_invoices_all                    ai
            ,XX_JL_AR_IBSF_CONT_TEMP jaic
       WHERE jaic.status                 != 'ERROR'
         AND jaic.request_id              = fnd_global.conc_request_id
         AND jaic.vendor_id               = ai.vendor_id
         AND jaic.org_id                  = ai.org_id
         AND EXISTS
             (SELECT 1
                FROM ap_payment_schedules_all aps
               WHERE ai.invoice_id                = aps.invoice_id
                 AND NVL(aps.amount_remaining,0) != 0
             )
         AND ai.global_attribute12       != NVL(p_excluding_trx_letter,'@')
         AND ai.invoice_id                = aid.invoice_id
         AND aid.global_attribute3        = hl.location_id(+)
         AND aid.invoice_id               = jzaidw.invoice_id
         AND aid.invoice_distribution_id  = jzaidw.invoice_distribution_id
         AND jzaidw.supp_awt_code_id      = jzasac.supp_awt_code_id
         AND jzasac.supp_awt_type_id      = jzasat.supp_awt_type_id
         AND jaic.tax_id_new             != NVL(jzasac.tax_id,-1)
         AND jzasat.awt_type_code         = p_awt_type_code
      UNION ALL
      SELECT jaic.vendor_id               -- vendor_id
            ,aid.invoice_id               -- invoice_id
            ,aid.invoice_distribution_id  -- invoice_distribution_id
            -- R12 no se utiliza mas el distribution_line_number
            ,-99                          -- distribution_line_number
            ,aid.line_type_lookup_code    -- line_type_lookup_code
            ,hl.region_2                  -- ship_to_province_code
            ,NULL                         -- inv_distrib_awt_id
            ,jaic.supp_awt_type_id        -- supp_awt_type_id
            ,NULL                         -- tax_id_current
            ,jaic.supp_awt_code_id_new    -- supp_awt_code_id_new
            ,jaic.tax_id_new              -- tax_id_new
            ,jaic.org_id                  -- org_id
            ,'SUCCESS'                    -- status
            ,fnd_global.conc_request_id   -- request_id
            ,fnd_global.prog_appl_id      -- program_application_id
            ,fnd_global.conc_program_id   -- program_id
            ,SYSDATE                      -- program_update_date
            ,SYSDATE                      -- last_update_date
            ,fnd_global.user_id           -- last_updated_by
            ,SYSDATE                      -- creation_date
            ,fnd_global.user_id           -- created_by
            ,fnd_global.login_id          -- last_update_login
        FROM hr_locations_all                   hl
            ,ap_invoice_distributions_all       aid
            ,ap_invoices_all                    ai
            ,XX_JL_AR_IBSF_CONT_TEMP jaic
       WHERE jaic.status                 != 'ERROR'
         AND jaic.request_id              = fnd_global.conc_request_id
         AND jaic.vendor_id               = ai.vendor_id
         AND jaic.org_id                  = ai.org_id
         AND EXISTS
             (SELECT 1
                FROM ap_payment_schedules_all aps
               WHERE ai.invoice_id                = aps.invoice_id
                 AND NVL(aps.amount_remaining,0) != 0
             )
         AND ai.global_attribute12       != NVL(p_excluding_trx_letter,'@')
         AND ai.invoice_id                = aid.invoice_id
         AND aid.global_attribute3        = hl.location_id(+)
         AND NOT EXISTS
             (SELECT 1
                FROM jl_zz_ap_supp_awt_types      jzasat
                    ,jl_zz_ap_sup_awt_cd_all      jzasac
                    ,jl_zz_ap_inv_dis_wh_all      jzaidw
               WHERE aid.invoice_id               = jzaidw.invoice_id
                 AND aid.invoice_distribution_id =
                     jzaidw.invoice_distribution_id
                 AND jzaidw.supp_awt_code_id      = jzasac.supp_awt_code_id
                 AND jzasac.supp_awt_type_id      = jzasat.supp_awt_type_id
                 AND jzasat.awt_type_code         = p_awt_type_code
             );
  EXCEPTION
    WHEN others THEN
      p_mesg_error := 'Error insertando '                   ||
                      'los comprobantes '                   ||
                      'en la tabla temporal '               ||
                      'xx_jl_ar_ibsf_inv_temp. ' ||
                      SQLERRM;
      RETURN (FALSE);
  END;
  debug(v_calling_sequence                  ||
        '. Se insertaron: '                 ||
        TO_CHAR(SQL%ROWCOUNT)               ||
        ' registros en la tabla '           ||
        'xx_jl_ar_ibsf_inv_temp'
       ,'1'
       );
  -- ---------------------------------------------------------------------------
  -- Actualizo el estado de los comprobantes que no se deben procesar en la
  -- tabla temporal .
  -- ---------------------------------------------------------------------------
  debug(v_calling_sequence                              ||
        '. Actualizando el estado de los comprobantes ' ||
        'que no se deben procesar en la tabla temporal'
       ,'1'
       );
  BEGIN
    UPDATE xx_jl_ar_ibsf_inv_temp jaii
       SET status                                 = 'NOPROCESS'
     WHERE jaii.status                            = 'SUCCESS'
       AND jaii.request_id                        = fnd_global.conc_request_id
       AND jaii.inv_distrib_awt_id               IS NULL
       AND ((jaii.line_type_lookup_code          != 'ITEM'
            )
        OR  (jaii.line_type_lookup_code           = 'ITEM'
       AND   ((p_territorial_flag                 = 'Y'
       AND     NVL(jaii.ship_to_province_code,'@') != p_province_code
              )
        OR    (p_territorial_flag                   = 'N'
       AND     EXISTS (SELECT '1'
                         FROM XX_JL_AR_IBSF_CONT_TEMP jaic
                        WHERE jaic.vendor_id = jaii.vendor_id
                          AND status         = 'NOPROCESS'
                        )
              )
             )
            )
           );
  EXCEPTION
    WHEN others THEN
      p_mesg_error := 'Error actualizando '                 ||
                      'estado de los comprobantes '         ||
                      'que no se deben procesar, '          ||
                      'de la tabla temporal '               ||
                      'xx_jl_ar_ibsf_inv_temp. ' ||
                      SQLERRM;
      RETURN (FALSE);
  END;
  debug(v_calling_sequence                  ||
        '. Se actualizaron: '               ||
        TO_CHAR(SQL%ROWCOUNT)               ||
        ' registros en la tabla '           ||
        'xx_jl_ar_ibsf_inv_temp'
       ,'1'
       );
  -- ---------------------------------------------------------------------------
  -- Actualizo el estado de los comprobantes que no se deben procesar porque el
  -- proveedor no tiene cambios tabla temporal.
  -- ---------------------------------------------------------------------------
  debug(v_calling_sequence                               ||
        '. Actualizando el estado de los comprobantes '  ||
        'que no se deben procesar en la tabla temporal ' ||
        'porque el proveedor no tuvo cambios.'
       ,'1'
       );
  BEGIN
    UPDATE xx_jl_ar_ibsf_inv_temp jaii
       SET status                     = 'NOCHANGE'
     WHERE jaii.status                = 'SUCCESS'
       AND jaii.request_id            = fnd_global.conc_request_id
       AND jaii.inv_distrib_awt_id   IS NULL
       AND jaii.line_type_lookup_code = 'ITEM'
       AND EXISTS (SELECT '1'
                     FROM XX_JL_AR_IBSF_CONT_TEMP jaic
                    WHERE jaic.vendor_id = jaii.vendor_id
                      AND status         = 'NOCHANGE'
                     );
  EXCEPTION
    WHEN OTHERS THEN
      p_mesg_error := 'Error actualizando '                  ||
                      'estado de los comprobantes '          ||
                      'que no se deben procesar, '           ||
                      'de la tabla temporal '                ||
                      'porque el proveedor no tuvo cambios ' ||
                      'xx_jl_ar_ibsf_inv_temp. '  ||
                      SQLERRM;
      RETURN (FALSE);
  END;
  debug(v_calling_sequence                  ||
        '. Se actualizaron: '               ||
        TO_CHAR(SQL%ROWCOUNT)               ||
        ' registros en la tabla '           ||
        'xx_jl_ar_ibsf_inv_temp'
       ,'1'
       );
  IF p_draft_mode = 'N' THEN
     -- ------------------------------------------------------------------------
     -- Actualizo el codigo nuevo de retencion en los comprobantes.
     -- ------------------------------------------------------------------------
     debug(v_calling_sequence                   ||
           '. Actualizando el codigo nuevo de ' ||
           'retencion en los comprobantes.'
          ,'1'
          );
     BEGIN

     -- EXECUTE IMMEDIATE ' create table xx_jl_ar_ibsf_inv_temp3 as select * from xx_jl_ar_ibsf_inv_temp';

        v_stmt :=
          ' UPDATE jl_zz_ap_inv_dis_wh_all jzaidw ' ||
          '   SET attribute14      = jzaidw.supp_awt_code_id ' ||
          '      ,attribute15      = fnd_global.conc_request_id ' ||
          '      ,supp_awt_code_id = ' ||
          '       (SELECT jaii1.supp_awt_code_id_new ' ||
          '          FROM xx_jl_ar_ibsf_inv_temp jaii1 ' ||
          '         WHERE jzaidw.inv_distrib_awt_id   = jaii1.inv_distrib_awt_id ' ||
          '           AND jaii1.status                = ''SUCCESS'' ' ||
          '           AND jaii1.request_id            = fnd_global.conc_request_id ' ||
          '           AND jaii1.supp_awt_code_id_new IS NOT NULL ' ||
          '       ) ' ||
          '      ,last_update_date  = SYSDATE ' ||
          '      ,last_updated_by   = fnd_global.user_id ' ||
          '      ,last_update_login = fnd_global.login_id ' ||
          ' WHERE EXISTS ' ||
          '       (SELECT 1 ' ||
          '          FROM xx_jl_ar_ibsf_inv_temp jaii2 ' ||
          '         WHERE jzaidw.inv_distrib_awt_id   = jaii2.inv_distrib_awt_id ' ||
          '           AND jaii2.status                = ''SUCCESS'' ' ||
          '           AND jaii2.request_id            = fnd_global.conc_request_id ' ||
          '           AND jaii2.supp_awt_code_id_new IS NOT NULL ' ||
          '       ) ' ;

        EXECUTE IMMEDIATE v_stmt ;

     EXCEPTION
       WHEN others THEN
         p_mesg_error := 'Error actualizando '           ||
                         'el codigo nuevo de retencion ' ||
                         'en los comprobantes '          ||
                         'en la tabla '                  ||
                         'JL_ZZ_AP_INV_DIS_WH_ALL. '     ||
                         SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence        ||
           '. Se actualizaron: '     ||
           TO_CHAR(SQL%ROWCOUNT)     ||
           ' registros en la tabla ' ||
           'JL_ZZ_AP_INV_DIS_WH_ALL'
          ,'1'
          );
     -- ------------------------------------------------------------------------
     -- Inserto el codigo nuevo de retencion en los comprobantes.
     -- ------------------------------------------------------------------------
     debug(v_calling_sequence                 ||
           '. Insertando el codigo nuevo de ' ||
           'retencion en los comprobantes.'
          ,'1'
          );
     BEGIN
        v_stmt :=
       ' INSERT INTO jl_zz_ap_inv_dis_wh_all '||
       '  (inv_distrib_awt_id '||
       '  ,invoice_id '||
       '  ,invoice_distribution_id '||
       '  ,distribution_line_number '||
       '  ,supp_awt_code_id '||
       '  ,created_by '||
       '  ,creation_date '||
       '  ,last_updated_by '||
       '  ,last_update_date '||
       '  ,last_update_login '||
       '  ,org_id '||
       '  ,attribute_category '||
       '  ,attribute1 '||
       '  ,attribute2 '||
       '  ,attribute3 '||
       '  ,attribute4 '||
       '  ,attribute5 '||
       '  ,attribute6 '||
       '  ,attribute7 '||
       '  ,attribute8 '||
       '  ,attribute9 '||
       '  ,attribute10 '||
       '  ,attribute11 '||
       '  ,attribute12 '||
       '  ,attribute13 '||
       '  ,attribute14 '||
       '  ,attribute15 '||
       '  ) '||
       '  SELECT jl_zz_ap_inv_dis_wh_s.nextval ' || -- inv_distrib_awt_id
             '  ,jaii.invoice_id               ' || -- invoice_id
             '  ,jaii.invoice_distribution_id  ' || -- invoice_distribution_id
             '  ,jaii.distribution_line_number ' || -- distribution_line_number
             '  ,jaii.supp_awt_code_id_new     ' || -- supp_awt_code_id
             '  ,fnd_global.user_id            ' || -- created_by
             '  ,SYSDATE                       ' || -- creation_date
             '  ,fnd_global.user_id            ' || -- last_updated_by
             '  ,SYSDATE                       ' || -- last_update_date
             '  ,fnd_global.login_id           ' || -- last_update_login
             '  ,jaii.org_id                   ' || -- org_id
             '  ,NULL                          ' || -- attribute_category
             '  ,NULL                          ' || -- attribute1
             '  ,NULL                          ' || -- attribute2
             '  ,NULL                          ' || -- attribute3
             '  ,NULL                          ' || -- attribute4
             '  ,NULL                          ' || -- attribute5
             '  ,NULL                          ' || -- attribute6
             '  ,NULL                          ' || -- attribute7
             '  ,NULL                          ' || -- attribute8
             '  ,NULL                          ' || -- attribute9
             '  ,NULL                          ' || -- attribute10
             '  ,NULL                          ' || -- attribute11
             '  ,NULL                          ' || -- attribute12
             '  ,NULL                          ' || -- attribute13
             '  ,NULL                          ' || -- attribute14
             '  ,fnd_global.conc_request_id    ' || -- attribute15
         '  FROM xx_jl_ar_ibsf_inv_temp jaii ' ||
         ' WHERE jaii.status                = ''SUCCESS'' ' ||
         '   AND jaii.request_id            = fnd_global.conc_request_id ' ||
         '   AND jaii.inv_distrib_awt_id   IS NULL ' ;
        EXECUTE IMMEDIATE v_stmt ;
     EXCEPTION
       WHEN others THEN
         p_mesg_error := 'Error insertando '             ||
                         'el codigo nuevo de retencion ' ||
                         'en los comprobantes '          ||
                         'en la tabla '                  ||
                         'JL_ZZ_AP_INV_DIS_WH_ALL. '     ||
                         SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence        ||
           '. Se insertaron: '       ||
           TO_CHAR(SQL%ROWCOUNT)     ||
           ' registros en la tabla ' ||
           'JL_ZZ_AP_INV_DIS_WH_ALL'
          ,'1'
          );
  END IF;
  RETURN (TRUE);
EXCEPTION
  WHEN others THEN
    p_mesg_error := v_calling_sequence                  ||
                    '. Error general '                  ||
                    'procesando '                       ||
                    'comprobantes de Cuentas a Pagar. ' ||
                    SQLERRM;
    debug(v_calling_sequence ||
          '. '               ||
          p_mesg_error
         ,'1'
         );
    RETURN (FALSE);
END invoices;


PROCEDURE validateLastDate (p_rowid         IN         VARCHAR2) IS
    v_end_date      DATE;
    v_attribute2    jl_zz_ar_tx_exc_cus_all.attribute2%TYPE;
BEGIN

    SELECT end_date_active, attribute2 INTO v_end_date, v_attribute2
    FROM   jl_zz_ar_tx_exc_cus_all
    WHERE  rowid = p_rowid;

    -- ---------------------------------------------------------------------------
    -- Si la excepcion tiene marcada "Ignora Actualizacion Padron SF" (attribute2 = 'Y')
    -- no se debe modificar su fecha de vigencia.
    -- ---------------------------------------------------------------------------
    IF NVL(v_attribute2, 'N') = 'Y' THEN
       FND_FILE.PUT_LINE(FND_FILE.LOG,'validateLastDate: Se omite actualizacion de fecha por exclusion (Attribute2 = Y - Ignora Actualizacion Padron SF). RowID: '||p_rowid);
       RETURN;
    END IF;

    IF TRUNC(v_end_date) >= TRUNC(SYSDATE) THEN

        UPDATE jl_zz_ar_tx_exc_cus_all
        SET    end_date_active = LAST_DAY(TO_DATE(start_date_active, 'DD/MM/RRRR'))
              ,base_rate       = NULL
        WHERE  rowid = p_rowid;
        COMMIT;
    END IF;

EXCEPTION
    WHEN others THEN
        FND_FILE.PUT_LINE(FND_FILE.LOG,'PROCEDURE validateLastDate: ' || DBMS_UTILITY.FORMAT_ERROR_STACK || ' - ' || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE);
END validateLastDate;


FUNCTION  f_existPercepMonth (p_address_id         IN         jl_zz_ar_tx_exc_cus_all.address_id%TYPE
                             ,p_end_date           IN         XX_JL_AR_IBSF_CONT_TEMP.end_date%TYPE
                             ,p_star_date          IN         XX_JL_AR_IBSF_CONT_TEMP.start_date%TYPE)
RETURN BOOLEAN
IS
    v_exist_record      NUMBER;
BEGIN

    SELECT COUNT (1) INTO v_exist_record
    FROM   jl_zz_ar_tx_exc_cus_all
    WHERE  address_id           = p_address_id
    AND    end_date_active      <= p_end_date
    AND    start_date_active    >= p_star_date
    AND    tax_category_id       = 55;

    IF v_exist_record != 0 THEN
        RETURN FALSE;
    ELSE
        RETURN TRUE;
    END IF;

EXCEPTION
    WHEN others THEN
        FND_FILE.PUT_LINE(FND_FILE.LOG,'PROCEDURE validateLastDate: ' || DBMS_UTILITY.FORMAT_ERROR_STACK || ' - ' || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE);
END f_existPercepMonth;

FUNCTION  f_existLastPercepRate (p_address_id         IN         jl_zz_ar_tx_exc_cus_all.address_id%TYPE
                                ,p_vat_tax_id           IN         ar_vat_tax_all_b.vat_tax_id%TYPE
                                ,p_row_id             IN OUT   VARCHAR2
                                ,p_start_date_active  IN OUT jl_zz_ar_tx_exc_cus_all.start_date_active%TYPE)
RETURN BOOLEAN
IS
    v_last_date         DATE;
    v_last_date_gral    DATE;    
BEGIN
    
    BEGIN
        SELECT max(end_date_active)
         INTO  v_last_date
        FROM   jl_zz_ar_tx_exc_cus_all exc,
               ar_vat_tax_all_b tax
        WHERE  address_id           = p_address_id
        AND    tax.vat_tax_id       = p_vat_tax_id
        AND    exc.tax_code         = tax.tax_code
        AND    tax_category_id       = 55;
    EXCEPTION 
        WHEN NO_DATA_FOUND THEN 
            v_last_date := NULL;
    END;        
     

    BEGIN
        SELECT max(end_date_active)
         INTO  v_last_date_gral
        FROM   jl_zz_ar_tx_exc_cus_all exc
        WHERE  address_id           = p_address_id
        AND    tax_category_id       = 55;
    EXCEPTION 
        WHEN NO_DATA_FOUND THEN 
            v_last_date_gral := NULL;
    END;        

    IF (v_last_date IS NOT NULL) AND (v_last_date = v_last_date_gral) THEN
        SELECT exc.rowid, exc.start_date_active
           into p_row_id, p_start_date_active
            FROM   jl_zz_ar_tx_exc_cus_all exc,
                   ar_vat_tax_all_b tax
            WHERE  address_id           = p_address_id
            AND    tax.vat_tax_id       = p_vat_tax_id
            AND    exc.tax_code         = tax.tax_code
            AND    tax_category_id       = 55
            AND    EXC.END_DATE_ACTIVE  = v_last_date;
            
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;

EXCEPTION
    WHEN others THEN
        FND_FILE.PUT_LINE(FND_FILE.LOG,'PROCEDURE validateLastDate: ' || DBMS_UTILITY.FORMAT_ERROR_STACK || ' - ' || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE);
END f_existLastPercepRate;

/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    f_existExclusionSF                                                    |
|                                                                          |
| Description                                                              |
|    Funcion privada que indica si existe una excepcion de impuesto de    |
|    la sucursal del cliente (jl_zz_ar_tx_exc_cus_all) marcada con        |
|    attribute2 = 'Y' (Ignora Actualizacion Padron SF) vigente para el    |
|    periodo que se esta procesando. Si existe, esa linea no debe ser     |
|    tocada (ni insertada ni actualizada) por el proceso de padron.       |
|                                                                          |
| Parameters                                                               |
|    p_address_id       IN      NUMBER   Id de sucursal del cliente.      |
|    p_tax_category_id  IN      NUMBER   Id de categoria de impuesto.     |
|    p_start_date       IN      DATE     Inicio del periodo procesado.    |
|    p_end_date         IN      DATE     Fin del periodo procesado.       |
|                                                                          |
+=========================================================================*/
FUNCTION  f_existExclusionSF (p_address_id         IN         jl_zz_ar_tx_exc_cus_all.address_id%TYPE
                             ,p_tax_category_id    IN         jl_zz_ar_tx_exc_cus_all.tax_category_id%TYPE
                             ,p_start_date         IN         XX_JL_AR_IBSF_CONT_TEMP.start_date%TYPE
                             ,p_end_date           IN         XX_JL_AR_IBSF_CONT_TEMP.end_date%TYPE)
RETURN BOOLEAN
IS
    v_exist_record      NUMBER;
BEGIN

    SELECT COUNT (1) INTO v_exist_record
    FROM   jl_zz_ar_tx_exc_cus_all exc
    WHERE  exc.address_id          = p_address_id
    AND    exc.tax_category_id     = p_tax_category_id
    AND    NVL(exc.attribute2, 'N') = 'Y'
    AND    exc.start_date_active  <= NVL(p_end_date  ,exc.start_date_active)
    AND    exc.end_date_active    >= NVL(p_start_date,exc.end_date_active);

    IF v_exist_record != 0 THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;

EXCEPTION
    WHEN others THEN
        FND_FILE.PUT_LINE(FND_FILE.LOG,'FUNCTION f_existExclusionSF: ' || DBMS_UTILITY.FORMAT_ERROR_STACK || ' - ' || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE);
        RETURN FALSE;
END f_existExclusionSF;

FUNCTION existsCustomerProfile (p_address_id        IN      jl_zz_ar_tx_cus_cls_all.address_id%TYPE
                               ,p_tax_category_id   IN      jl_zz_ar_tx_cus_cls_all.tax_category_id%TYPE)
RETURN BOOLEAN
IS

v_exist_profile     NUMBER;
BEGIN

  SELECT COUNT (1) INTO v_exist_profile
  FROM   jl_zz_ar_tx_cus_cls_all     jz
  WHERE  jz.address_id          = p_address_id
  AND    jz.tax_category_id     = p_tax_category_id
  AND    jz.org_id              = FND_PROFILE.VALUE('ORG_ID');

  IF v_exist_profile != 0 THEN
    RETURN FALSE;
  ELSE
    RETURN TRUE;
  END IF;

END;


/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    customers                                                             |
|                                                                          |
| Description                                                              |
|    Funcion private que compara y actualiza los proveedores con el padron |
|    de contribuyentes de Ingresos Brutos de Santa Fe.                     |
|                                                                          |
| Parameters                                                               |
|    p_tax_category_id IN      NUMBER   Id de categoria de impuesto.       |
|    p_rate_default    IN      NUMBER   Tasa por defecto.                  |
|    p_start_date      IN      DATE     Fecha de inicio del periodo.       |
|    p_end_date        IN      DATE     Fecha de fin del periodo.          |
|    p_cuit            IN      VARCHAR2 Cuit.                              |
|    p_all_orgs        IN      VARCHAR2 Flag de todas las unidades         |
|                                       operativas.                        |
|    p_draft_mode      IN      VARCHAR2 Modo borrador.                     |
|    p_mesg_error      OUT     VARCHAR2 Mensaje de error.                  |
|                                                                          |
+=========================================================================*/
FUNCTION customers(p_tax_category_id IN      NUMBER
                  ,p_rate_default    IN      NUMBER
                  ,p_start_date      IN      DATE
                  ,p_end_date        IN      DATE
                  ,p_cuit            IN      VARCHAR2
                  ,p_all_orgs        IN      VARCHAR2 DEFAULT 'N'
                  ,p_draft_mode      IN      VARCHAR2 DEFAULT 'N'
                  ,p_mesg_error      OUT     VARCHAR2
                  ) RETURN BOOLEAN
IS
  -- ---------------------------------------------------------------------------
  -- Declaracion de Variables.
  -- ---------------------------------------------------------------------------
  v_stmt             VARCHAR2(4000);
  v_calling_sequence VARCHAR2(2000);
  v_org_id           NUMBER(15);
  v_row_id           VARCHAR2(250);
  v_tax_code         ar_vat_tax_all_b.tax_code%TYPE;
  v_tax_rate         ar_vat_tax_all_b.tax_rate%TYPE;
  v_tax_row_id       VARCHAR2(250); 
  v_start_date_active  jl_zz_ar_tx_exc_cus_all.start_date_active%TYPE;
  CURSOR c_customer_exep_delete IS
  SELECT jzrteca.ROWID
  FROM   jl_zz_ar_tx_exc_cus_all   jzrteca
        ,XX_JL_AR_IBSF_CONT_TEMP xtemp
  WHERE  jzrteca.address_id      = xtemp.cust_acct_site_id
  AND    jzrteca.tax_category_id = p_tax_category_id
  AND    jzrteca.org_id          = FND_PROFILE.VALUE('ORG_ID');

  CURSOR c_customer_exep IS
  SELECT (SELECT province FROM hz_locations WHERE location_id = xtemp.location_id) pcia
        ,(SELECT hz.party_name FROM  hz_cust_accounts_all  hca,hz_parties hz WHERE hca.cust_account_id = xtemp.cust_account_id AND hz.party_id = hca.party_id) customer_name
        ,xtemp.cust_acct_site_id address_id
        ,p_tax_category_id       tax_category_id
        ,xtemp.start_date
        ,xtemp.end_date
        ,xtemp.rate_perc
        ,xtemp.tax_id_new
        ,xtemp.cust_account_id
  FROM   XX_JL_AR_IBSF_CONT_TEMP xtemp;


  CURSOR c_customer_profile IS
  SELECT xtemp.cust_acct_site_id address_id
        ,(SELECT hz.party_name
          FROM  hz_cust_accounts_all  hca
               ,hz_parties hz
          WHERE hca.cust_account_id = xtemp.cust_account_id
          AND   hz.party_id         = hca.party_id) customer_name
        ,(SELECT txn_tax_attribute FROM jl_zz_ar_tx_categ_all
          WHERE tax_category_id = p_tax_category_id AND org_id = FND_PROFILE.VALUE('ORG_ID')) tax_attribute_name
        ,(SELECT global_attribute8 FROM hz_cust_acct_sites_all
          WHERE  cust_acct_site_id = xtemp.cust_acct_site_id)  tax_attr_class_code
        ,'DEFAULT' tax_attribute_value
  FROM   XX_JL_AR_IBSF_CONT_TEMP   xtemp
  WHERE  xtemp.contributor_class NOT IN ('C-CF','C-EX');

BEGIN
  -- ---------------------------------------------------------------------------
  -- Inicializo variables Grales de Ejecucion.
  -- ---------------------------------------------------------------------------
  v_calling_sequence := 'XX_JL_AR_PADRON_IBSF_PKG.CUSTOMERS';
  v_org_id           := mo_global.get_current_org_id;
  debug(v_calling_sequence
       ,'1'
       );
  -- ---------------------------------------------------------------------------
  -- Inserto los clientes del padron de contribuyentes en la tabla temporal.
  -- ---------------------------------------------------------------------------
  debug(v_calling_sequence || '. Insertando los clientes del padron de contribuyentes en la tabla temporal.' ,'1' );
  BEGIN
    INSERT INTO XX_JL_AR_IBSF_CONT_TEMP
      (publication_date
      ,start_date
      ,end_date
      ,cuit
      ,contributor_type
      ,add_flag
      ,update_rate_flag
      ,rate_perc
      ,rate_awt
      ,group_perc
      ,group_awt
      ,source
      ,party_id
      ,cust_account_id
      ,cust_acct_site_id
      ,location_id
      ,site_use_id
      ,contributor_class
      ,use_cust_site_prof
      ,org_id
      ,status
      ,request_id
      ,program_application_id
      ,program_id
      ,program_update_date
      ,last_update_date
      ,last_updated_by
      ,creation_date
      ,created_by
      ,last_update_login
      )
      SELECT
             jaic.publication_date                                         -- publication_date
           , jaic.start_date                                               -- start_date
           , jaic.end_date                                                 -- end_date
           , NVL(jaic.cuit, hp.jgzz_fiscal_code||hca.global_attribute12)   -- cuit
           , jaic.contributor_type                                         -- contributor_type
           , jaic.add_flag                                                 -- add_flag
           , jaic.update_rate_flag                                         -- update_rate_flag
           , NVL(jaic.rate, p_rate_default)                                -- rate_perc
           , p_rate_default                                                -- rate_awt
           , jaic.group_number                                             -- group_perc
           , NULL                                                          -- group_awt
           , 'AR'                                                          -- source
           , hp.party_id                                                   -- party_id
           , hca.cust_account_id                                           -- cust_account_id
           , hcas.cust_acct_site_id                                        -- cust_acct_site_id
           , hl.location_id                                                -- location_id
           , hcsu.site_use_id                                              -- site_use_id
           , hcas.global_attribute8                                        -- contributor_class
           , NVL(hcas.global_attribute9, 'N')                              -- use_cust_site_prof
           , hcas.org_id                                                   -- org_id
           , 'SUCCESS'                                                     -- status
           , fnd_global.conc_request_id                                    -- request_id
           , fnd_global.prog_appl_id                                       -- program_application_id
           , fnd_global.conc_program_id                                    -- program_id
           , SYSDATE                                                       -- program_update_date
           , SYSDATE                                                       -- last_update_date
           , fnd_global.user_id                                            -- last_updated_by
           , SYSDATE                                                       -- creation_date
           , fnd_global.user_id                                            -- created_by
           , fnd_global.login_id                                           -- last_update_login
        FROM hz_cust_accounts_all          hca
           , hz_parties                    hp
           , xx_jl_ar_ibsf_cont            jaic
           , hz_cust_acct_sites_all        hcas
           , hz_cust_site_uses_all         hcsu
           , hz_party_sites                hps
           , hz_locations                  hl
       WHERE hca.global_attribute_category  = 'JL.AR.ARXCUDCI.CUSTOMERS'
         AND hca.global_attribute9          = 'DOMESTIC_ORIGIN'
         AND hca.global_attribute10         = '80'
         AND hca.party_id                   = hp.party_id
         AND hp.jgzz_fiscal_code            = SUBSTR(jaic.cuit,1,10)
         AND hca.global_attribute12         = SUBSTR(jaic.cuit,11)
         AND jaic.regime                    = 'P'
         AND hcsu.status                    = 'A'
         AND hcsu.site_use_code             =  'SHIP_TO'
         AND hp.jgzz_fiscal_code       IS NOT NULL
         AND hca.global_attribute12    IS NOT NULL
         AND jaic.cuit                      = NVL(p_cuit, jaic.cuit)
         AND (NVL(jaic.start_date, p_start_date ) BETWEEN p_start_date AND p_end_date
                OR NVL(jaic.end_date, p_end_date)     BETWEEN p_start_date AND p_end_date)
         AND hca.cust_account_id            = hcas.cust_account_id
         AND hcas.global_attribute_category = 'JL.AR.ARXCUDCI.Additional'
         AND hcas.global_attribute8        IS NOT NULL
         AND hcas.party_site_id             = hps.party_site_id
         AND hps.location_id                = hl.location_id
         AND hcas.cust_acct_site_id         = hcsu.cust_acct_site_id
         --AND DECODE(p_all_orgs, 'Y', hcas.org_id, v_org_id) = hcas.org_id
         AND  hcas.org_id = FND_PROFILE.VALUE('ORG_ID');

  EXCEPTION
    WHEN others THEN
      p_mesg_error := 'Error insertando los clientes del padron de contribuyentes en la tabla temporal XX_JL_AR_IBSF_CONT_TEMP. ' || SQLERRM;
      RETURN (FALSE);
  END;
  debug(v_calling_sequence || '. Se insertaron: ' || TO_CHAR(SQL%ROWCOUNT) || ' registros en la tabla XX_JL_AR_IBSF_CONT_TEMP','1' );

  -- ---------------------------------------------------------------------------
  -- Creo en el perfil del cliente la categoria IIBB BA
  -- para que el proceso tome el tax_id y luego pueda realizar las modificaciones necesarias
  -- a nivel excepcion.
  -- ---------------------------------------------------------------------------
   BEGIN
     FOR r_customer_profile IN c_customer_profile LOOP
        IF existsCustomerProfile (r_customer_profile.address_id, p_tax_category_id) THEN
            BEGIN
                     FND_FILE.PUT_LINE(FND_FILE.LOG, '- ---------------------------------------------------------- -');
                     FND_FILE.PUT_LINE(FND_FILE.LOG, '- ----------------- >>>> INSERT PERFIL <<<< ---------------- -');
                     FND_FILE.PUT_LINE(FND_FILE.LOG, '- ---------------------------------------------------------- -');

                     FND_FILE.PUT_LINE(FND_FILE.LOG,'Customer: '  ||r_customer_profile.customer_name);
                     FND_FILE.PUT_LINE(FND_FILE.LOG,'Address_id: '||r_customer_profile.address_id);

                     JL_ZZ_AR_TX_CUS_CLS_PKG.Insert_Row(X_rowid                   => v_row_id,
                                                        X_cus_class_id            => jl_zz_ar_tx_cus_cls_s.NEXTVAL,
                                                        X_address_id              => r_customer_profile.address_id,
                                                        X_tax_attr_class_code     => r_customer_profile.tax_attr_class_code, -- C-RI
                                                        X_tax_category_id         => p_tax_category_id,                      -- 55
                                                        X_tax_attribute_name      => r_customer_profile.tax_attribute_name,  -- TO BA CONT STATUS
                                                        X_tax_attribute_value     => r_customer_profile.tax_attribute_value, -- DEFAULT
                                                        X_enabled_flag            => 'Y',
                                                        X_org_id                  => FND_PROFILE.VALUE('ORG_ID'),
                                                        X_last_updated_by         => FND_GLOBAL.USER_ID,
                                                        X_last_update_date        => SYSDATE,
                                                        X_last_update_login       => FND_GLOBAL.LOGIN_ID,
                                                        X_creation_date           => SYSDATE,
                                                        X_created_by              => FND_GLOBAL.USER_ID,
                                                        X_calling_sequence        => 'XX_JL_AR_PADRON_IBSF_PKG-JL_ZZ_AR_TX_CUS_CLS_PKG.Insert_Row');

            EXCEPTION
                 WHEN others THEN
                         p_mesg_error := 'Error actualizando nivel perfil de los clientes ' || DBMS_UTILITY.FORMAT_ERROR_STACK || ' - ' || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE;
                 RETURN (FALSE);
            END;
        END IF;
     END LOOP;
     COMMIT;
   END;

  -- ---------------------------------------------------------------------------
  -- Obtengo el codigo de percepcion actual y nuevo.
  -- ---------------------------------------------------------------------------
  debug(v_calling_sequence || '. Obteniendo el codigo de percepcion actual y nuevo.' ,'1');
  BEGIN
    UPDATE XX_JL_AR_IBSF_CONT_TEMP jaic
       SET (tax_id_current
           )                     =
           (SELECT avt.vat_tax_id
              FROM ar_vat_tax_all_b      avt
                  ,hz_cust_site_uses_all hcsu
             WHERE jaic.site_use_id = hcsu.site_use_id
               AND hcsu.tax_code    = avt.tax_code(+)
               AND hcsu.org_id      = avt.org_id(+)
           )
          ,tax_id_new =
           (SELECT MIN(avt.vat_tax_id)
              FROM ar_vat_tax_all_b              avt
             WHERE jaic.rate_perc                = avt.tax_rate
               AND jaic.org_id                   = avt.org_id
               AND avt.global_attribute_category = 'JL.AR.ARXSUVAT.AR_VAT_TAX'
               AND avt.global_attribute1         = p_tax_category_id
               AND avt.enabled_flag              = 'Y'
               AND SYSDATE                 BETWEEN NVL(avt.start_date,SYSDATE - 1)
                                               AND NVL(avt.end_date,SYSDATE + 1)
           )
     WHERE jaic.status     = 'SUCCESS'
       AND jaic.request_id = fnd_global.conc_request_id;
  EXCEPTION
    WHEN others THEN
      p_mesg_error := 'Error obteniendo ' || 'el codigo de percepcion actual y nuevo ' || 'en la tabla temporal ' || 'XX_JL_AR_IBSF_CONT_TEMP. ' || SQLERRM;
      RETURN (FALSE);
  END;
  debug(v_calling_sequence || '. Se actualizaron: ' || TO_CHAR(SQL%ROWCOUNT) || ' registros en la tabla ' || 'XX_JL_AR_IBSF_CONT_TEMP' ,'1');

  -- ---------------------------------------------------------------------------
  -- Actualizo los mensajes y estados en la tabla temporal.
  -- ---------------------------------------------------------------------------
  debug(v_calling_sequence || '. Actualizando los mensajes y estados en la tabla temporal (Agrego NOPROCESS para Santa Fe).' ,'1' );
  BEGIN
    UPDATE XX_JL_AR_IBSF_CONT_TEMP jaic
       SET messages_text =  SUBSTR(TRIM(SUBSTR(DECODE(jaic.tax_id_new,NULL,' - Tasa de perc. ' || 'nueva inexistente' ,' '),4)),1,4000)
          ,status =         DECODE(jaic.tax_id_new ,NULL,'ERROR',
                                                    --DECODE(NVL(TO_CHAR(jaic.tax_id_current),'X'),NVL(TO_CHAR(jaic.tax_id_new)    ,'Y'),'NOCHANGE' ,jaic.status)                 -- Fit0 2025
                                                    DECODE(NVL(TO_CHAR(jaic.tax_id_current),'X'),NVL(TO_CHAR(jaic.tax_id_new)    ,'Y'),'NOCHANGE',                                -- Fit0 2025
                                                            Decode((SELECT province FROM hz_locations WHERE location_id = jaic.location_id),'SANTA FE','SUCCESS','NOPROCESS') -- Fit0 2025
                                                          )
                                   )
     WHERE jaic.status     = 'SUCCESS'
       AND jaic.request_id = fnd_global.conc_request_id;
  EXCEPTION
    WHEN others THEN
      p_mesg_error := 'Error actualizando ' || 'los mensajes y estados ' || 'en la tabla temporal ' || 'XX_JL_AR_IBSF_CONT_TEMP. ' || SQLERRM;
      RETURN (FALSE);
  END;
  debug(v_calling_sequence || '. Se actualizaron: ' || TO_CHAR(SQL%ROWCOUNT) || ' registros en la tabla ' || 'XX_JL_AR_IBSF_CONT_TEMP' ,'1');

  COMMIT;


  IF p_draft_mode = 'N' THEN
     -- ------------------------------------------------------------------------
     -- Actualizo el codigo de percepcion de los clientes.
     -- ------------------------------------------------------------------------
     debug(v_calling_sequence || '. Actualizando el codigo de percepcion de los clientes.' ,'1' );
     BEGIN
       v_stmt :=
         ' UPDATE hz_cust_site_uses_all hcsu ' ||
         '    SET global_attribute19 = hcsu.tax_code ' ||
         '       ,global_attribute20 = fnd_global.conc_request_id '  ||
         '       ,tax_code           = '  ||
         '        (SELECT avt1.tax_code ' ||
         '           FROM ar_vat_tax_all_b                   avt1 '  ||
         '               ,XX_JL_AR_IBSF_CONT_TEMP          jaic1 ' ||
         '          WHERE hcsu.site_use_id = jaic1.site_use_id ' ||
         '            AND jaic1.tax_id_new = avt1.vat_tax_id '   ||
         '            AND jaic1.org_id     = avt1.org_id '       ||
         '        ) ' ||
         '       ,last_update_date  = SYSDATE ' ||
         '       ,last_updated_by   = fnd_global.user_id '  ||
         '       ,last_update_login = fnd_global.login_id ' ||
         '  WHERE hcsu.site_use_id in ' ||
         '        (SELECT jaic2.site_use_id ' ||
         '           FROM hz_cust_site_uses_all     hcsu  ' ||
         '               ,ar_vat_tax_all_b          avt2  ' ||
         '               ,XX_JL_AR_IBSF_CONT_TEMP jaic2 ' ||
         '          WHERE hcsu.site_use_id = jaic2.site_use_id ' ||
         '            AND jaic2.tax_id_new = avt2.vat_tax_id '   ||
         '            AND jaic2.org_id     = avt2.org_id '       ||
         '            AND jaic2.status     = ''SUCCESS'' '       ||
         '            AND jaic2.request_id = fnd_global.conc_request_id ' ||
         '        ) ';

       -- EXECUTE IMMEDIATE v_stmt ;
     EXCEPTION
       WHEN others THEN
         p_mesg_error := 'Error actualizando el codigo de percepccion de los clientes en la tabla de propositos del cliente HZ_CUST_SITE_USES_ALL. ' || SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence || '. Se actualizaron: ' || TO_CHAR(SQL%ROWCOUNT) || ' registros en la tabla HZ_CUST_SITE_USES_ALL'  ,'1');

     -- ------------------------------------------------------------------------
     -- Actualizo el codigo de percepcion de los clientes nivel excepcion .
     -- Ticket SAS13
     -- ------------------------------------------------------------------------
     debug(v_calling_sequence || '. Actualizando el codigo de percepcion de los clientes nivel excepcion.' ,'1' );
     BEGIN
            --
            FOR r_customer_exep_delete IN c_customer_exep_delete LOOP
                FND_FILE.PUT_LINE(FND_FILE.LOG, '- ------------------------------------------------------------ -');
                FND_FILE.PUT_LINE(FND_FILE.LOG, '- ----------------- >>>> CHANGE END_DATE <<<< ---------------- -');
                FND_FILE.PUT_LINE(FND_FILE.LOG, '- ------------------------------------------------------------ -');

                validateLastDate (p_rowid  => r_customer_exep_delete.ROWID);
                -- JL_ZZ_AR_TX_EXC_CUS_PKG.Delete_Row  (X_rowid        => r_customer_exep_delete.ROWID);
            END LOOP;

            FOR r_customer_exep IN c_customer_exep LOOP

                BEGIN
                  SELECT tax_code, tax_rate
                  INTO   v_tax_code, v_tax_rate
                  FROM   ar_vat_tax_all_b
                  WHERE  vat_tax_id             =   r_customer_exep.tax_id_new
                  AND    NVL(end_date,SYSDATE) >=   SYSDATE
                  AND    validate_flag          =   'Y'
                  AND    org_id                 =   FND_PROFILE.VALUE('ORG_ID');

                EXCEPTION
                    WHEN others THEN
                         p_mesg_error := 'Error TAXCODE - Rate: ' || r_customer_exep.rate_perc||' '||r_customer_exep.customer_name||
                                             ' '||DBMS_UTILITY.FORMAT_ERROR_STACK || ' - ' || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE;
                         RETURN (FALSE);
                END;

                -- ---------------------------------------------------------------------------
                -- Si existe una excepcion vigente para el periodo procesado con
                -- attribute2 = 'Y' (Ignora Actualizacion Padron SF), no se debe
                -- insertar ni actualizar esa linea de excepcion.
                -- ---------------------------------------------------------------------------
                IF f_existExclusionSF(r_customer_exep.address_id
                                      ,r_customer_exep.tax_category_id
                                      ,r_customer_exep.start_date
                                      ,r_customer_exep.end_date) THEN
                     FND_FILE.PUT_LINE(FND_FILE.LOG, '- ------------------------------------------------------------- -');
                     FND_FILE.PUT_LINE(FND_FILE.LOG, '- ----------- >>>> EXCLUIDO ACTUALIZ. PADRON SF <<<< ---------- -');
                     FND_FILE.PUT_LINE(FND_FILE.LOG, '- ------------------------------------------------------------- -');
                     FND_FILE.PUT_LINE(FND_FILE.LOG,'Customer: '     ||r_customer_exep.customer_name);
                     FND_FILE.PUT_LINE(FND_FILE.LOG,'AddressID: '    ||r_customer_exep.address_id);
                     FND_FILE.PUT_LINE(FND_FILE.LOG,'Motivo: Excepcion con Attribute2 = Y (Ignora Actualizacion Padron SF) vigente para el periodo procesado.');
                     CONTINUE;
                END IF;

                BEGIN
                  /*EVALUO SI NO EXISTE REGISTRO PARA ESE MES EN EL CLIENTE LO CREO. */
                  
                  /* COMPARAR ADDRES_ID Y TASA VS ULTIMO REGISTRO DE EXC.
                        SI COINCIDE MODIFICAR END_DATE POR EL DEL PADRON 
                        SI NO COINCIDE HACER INSERT COMO HASTA AHORA*/
                   IF NOT f_existLastPercepRate(r_customer_exep.address_id, r_customer_exep.tax_id_new, v_tax_row_id, v_start_date_active) THEN
                      IF  f_existPercepMonth (r_customer_exep.address_id, r_customer_exep.end_date, r_customer_exep.start_date) THEN
                        IF r_customer_exep.pcia = 'SANTA FE' THEN

                         FND_FILE.PUT_LINE(FND_FILE.LOG, '- ------------------------------------------------------------- -');
                         FND_FILE.PUT_LINE(FND_FILE.LOG, '- ----------------- >>>> INSERT EXCEPTION <<<< ---------------- -');
                         FND_FILE.PUT_LINE(FND_FILE.LOG, '- ------------------------------------------------------------- -');
                         FND_FILE.PUT_LINE(FND_FILE.LOG,'Customer: '     ||r_customer_exep.customer_name);
                         FND_FILE.PUT_LINE(FND_FILE.LOG,'AddressID: '    ||r_customer_exep.address_id);
                         FND_FILE.PUT_LINE(FND_FILE.LOG,'tax_id_new: '   ||r_customer_exep.tax_id_new);
                         FND_FILE.PUT_LINE(FND_FILE.LOG,'Tax_code: '     ||v_tax_code);
                         FND_FILE.PUT_LINE(FND_FILE.LOG,'Provincia: '    ||r_customer_exep.pcia);

                         JL_ZZ_AR_TX_EXC_CUS_PKG.Insert_Row(X_rowid                            => v_row_id,
                                                            X_exc_cus_id                       => JL_ZZ_AR_TX_EXC_CUS_S.NEXTVAL,
                                                            X_address_id                       => r_customer_exep.address_id,
                                                            X_tax_category_id                  => r_customer_exep.tax_category_id,
                                                            --X_min_taxable_basis                =>,
                                                            X_end_date_active                  => r_customer_exep.end_date,
                                                            X_last_update_date                 => SYSDATE,
                                                            X_last_updated_by                  => FND_GLOBAL.USER_ID,
                                                            X_tax_code                         => v_tax_code,
                                                            X_base_rate                        => NULL, --r_customer_exep.rate_perc,
                                                            X_start_date_active                => r_customer_exep.start_date,
                                                            X_org_id                           => FND_PROFILE.VALUE('ORG_ID'),
                                                            X_last_update_login                => FND_GLOBAL.LOGIN_ID,
                                                            X_creation_date                    => SYSDATE,
                                                            X_created_by                       => FND_GLOBAL.USER_ID,
                                                            X_attribute_category               => NULL,
                                                            X_attribute1                       => NULL,
                                                            X_attribute2                       => NULL,
                                                            X_attribute3                       => NULL,
                                                            X_attribute4                       => NULL,
                                                            X_attribute5                       => NULL,
                                                            X_attribute6                       => NULL,
                                                            X_attribute7                       => NULL,
                                                            X_attribute8                       => NULL,
                                                            X_attribute9                       => NULL,
                                                            X_attribute10                      => NULL,
                                                            X_attribute11                      => NULL,
                                                            X_attribute12                      => NULL,
                                                            X_attribute13                      => NULL,
                                                            X_attribute14                      => NULL,
                                                            X_attribute15                      => NULL,
                                                            X_calling_sequence                 => 'XX_JL_AR_PADRON_IBSF_PKG.CUSTOMER' );
                        END IF;
                      END IF;
                    ELSE 
                         FND_FILE.PUT_LINE(FND_FILE.LOG, '- ------------------------------------------------------------- -');
                         FND_FILE.PUT_LINE(FND_FILE.LOG, '- ----------------- >>>> UPDATE EXCEPTION <<<< ---------------- -');
                         FND_FILE.PUT_LINE(FND_FILE.LOG, '- ------------------------------------------------------------- -');
                         FND_FILE.PUT_LINE(FND_FILE.LOG,'Customer: '     ||r_customer_exep.customer_name);
                         FND_FILE.PUT_LINE(FND_FILE.LOG,'AddressID: '    ||r_customer_exep.address_id);
                         FND_FILE.PUT_LINE(FND_FILE.LOG,'tax_id_new: '   ||r_customer_exep.tax_id_new);
                         FND_FILE.PUT_LINE(FND_FILE.LOG,'Tax_code: '     ||v_tax_code);
                         FND_FILE.PUT_LINE(FND_FILE.LOG,'Provincia: '    ||r_customer_exep.pcia);

                         JL_ZZ_AR_TX_EXC_CUS_PKG.Update_Row(X_rowid                            => v_tax_row_id,
                                                            X_exc_cus_id                       => JL_ZZ_AR_TX_EXC_CUS_S.NEXTVAL,
                                                            X_address_id                       => r_customer_exep.address_id,
                                                            X_tax_category_id                  => r_customer_exep.tax_category_id,
                                                            --X_min_taxable_basis                =>,
                                                            X_end_date_active                  => r_customer_exep.end_date,
                                                            X_last_update_date                 => SYSDATE,
                                                            X_last_updated_by                  => FND_GLOBAL.USER_ID,
                                                            X_tax_code                         => v_tax_code,
                                                            X_base_rate                        => NULL, --r_customer_exep.rate_perc,
                                                            X_start_date_active                => v_start_date_active,
                                                            --X_org_id                           => FND_PROFILE.VALUE('ORG_ID'),
                                                            X_last_update_login                => FND_GLOBAL.LOGIN_ID,
                                                            X_creation_date                    => SYSDATE,
                                                            X_created_by                       => FND_GLOBAL.USER_ID,
                                                            X_attribute_category               => NULL,
                                                            X_attribute1                       => NULL,
                                                            X_attribute2                       => NULL,
                                                            X_attribute3                       => NULL,
                                                            X_attribute4                       => NULL,
                                                            X_attribute5                       => NULL,
                                                            X_attribute6                       => NULL,
                                                            X_attribute7                       => NULL,
                                                            X_attribute8                       => NULL,
                                                            X_attribute9                       => NULL,
                                                            X_attribute10                      => NULL,
                                                            X_attribute11                      => NULL,
                                                            X_attribute12                      => NULL,
                                                            X_attribute13                      => NULL,
                                                            X_attribute14                      => NULL,
                                                            X_attribute15                      => NULL,
                                                            X_calling_sequence                 => 'XX_JL_AR_PADRON_IBSF_PKG.CUSTOMER' );
                    END IF;

                EXCEPTION
                 WHEN others THEN
                         p_mesg_error := 'Error actualizando nivel excepcion de los clientes ' || DBMS_UTILITY.FORMAT_ERROR_STACK || ' - ' || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE || ' Address ID: ' || r_customer_exep.address_id;
                     RETURN (FALSE);
                END;
            END LOOP;
     END;
  END IF;
  RETURN (TRUE);

EXCEPTION
  WHEN others THEN
    p_mesg_error := v_calling_sequence || '. Error general procesando clientes de Cuentas a Cobrar. ' || DBMS_UTILITY.FORMAT_ERROR_STACK || ' - ' || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE;
    debug(v_calling_sequence || '. ' || p_mesg_error ,'1' );
    RETURN (FALSE);
END customers;

/*===================================================================================+
| Public Function: process                                                           |
|                                                                                    |
| Description                                                                        |
|    Funcion publica que compara y actualiza los proveedores y clientes con          |
|     el padron de contribuyentes de Ingresos Brutos de Santa Fe.                    |
| Parameters                                                                         |
|    p_source               IN      VARCHAR2 Origen.                                 |
|    p_awt_type_code        IN      VARCHAR2 Tipo de retencion.                      |
|    p_tax_authority_type   IN      VARCHAR2 Tipo de autoridad fiscal.               |
|    p_excluding_trx_letter IN      VARCHAR2 Letra de transaccion a excluir.         |
|    p_tax_category_id      IN      NUMBER   Id de categoria de impuesto.            |
|    p_rate_default         IN      NUMBER   Tasa por defecto.                       |
|    p_period_name          IN      VARCHAR2 Periodo.                                |
|    p_cuit                 IN      VARCHAR2 Cuit.                                   |
|    p_all_orgs             IN      VARCHAR2 Flag de todas las unidades operativas.  |
|    p_stat_flag            IN      VARCHAR2 Flag de ejecucion de estadistica del padron. |
|    p_draft_mode           IN      VARCHAR2 Modo borrador.                          |
|    p_debug_flag           IN      VARCHAR2 Flag de debug.                          |
|    p_debug_mode           IN      VARCHAR2 Modo de debug.                          |
|    p_mesg_error           OUT     VARCHAR2 Mensaje de error.                       |
+===================================================================================*/
FUNCTION process(p_source               IN      VARCHAR2
                ,p_awt_type_code        IN      VARCHAR2
                ,p_tax_authority_type   IN      VARCHAR2
                ,p_excluding_trx_letter IN      VARCHAR2
                ,p_tax_category_id      IN      NUMBER
                ,p_rate_default         IN      NUMBER
                ,p_period_name          IN      VARCHAR2
                ,p_cuit                 IN      VARCHAR2
                ,p_all_orgs             IN      VARCHAR2 DEFAULT 'N'
                ,p_stat_flag            IN      VARCHAR2 DEFAULT 'N'
                ,p_draft_mode           IN      VARCHAR2 DEFAULT 'N'
                ,p_debug_flag           IN      VARCHAR2 DEFAULT 'N'
                ,p_debug_mode           IN      VARCHAR2 DEFAULT 'DBMS'
                ,p_mesg_error           OUT     VARCHAR2
                ) RETURN BOOLEAN
IS
  -- ---------------------------------------------------------------------------
  -- Declaracion de Variables.
  -- ---------------------------------------------------------------------------
  v_calling_sequence VARCHAR2(2000);
  v_found            VARCHAR2(1);
  v_start_date       DATE;
  v_end_date         DATE;
  v_province_code    VARCHAR2(30);
  v_territorial_flag VARCHAR2(1);
  v_retcode          VARCHAR2(30);
  v_mesg_error       VARCHAR2(32767);
  v_mesg_debug       VARCHAR2(32767);

BEGIN
  -- ---------------------------------------------------------------------------
  -- Inicializo variables Grales de Ejecucion.
  -- ---------------------------------------------------------------------------
  v_calling_sequence := 'XX_JL_AR_PADRON_IBSF_PKG.PROCESS';
  -- ---------------------------------------------------------------------------
  -- Inicializo el debug.
  -- ---------------------------------------------------------------------------
  g_debug_flag     := UPPER(NVL(p_debug_flag,'N'));
  g_debug_mode     := UPPER(NVL(p_debug_mode,'DBMS'));
  g_message_length := 4000;
  debug(v_calling_sequence,'1');
  -- ---------------------------------------------------------------------------
  -- Despliego Parametros.
  -- ---------------------------------------------------------------------------
  debug(v_calling_sequence || '. Origen: '       ||  p_source ,'1');
  debug(v_calling_sequence || '. Tipo de retencion: ' || p_awt_type_code ,'1' );
  debug(v_calling_sequence || '. Tipo de autoridad fiscal: ' || p_tax_authority_type,'1' );
  debug(v_calling_sequence || '. Letra de transaccion a excluir: ' || p_excluding_trx_letter ,'1' );
  debug(v_calling_sequence || '. Id de categoria de impuesto: ' || p_tax_category_id ,'1' );
  debug(v_calling_sequence || '. Tasa por defecto: ' || p_rate_default,'1' );
  debug(v_calling_sequence || '. Periodo: '      || p_period_name ,'1' );
  debug(v_calling_sequence || '. Cuit: '         || p_cuit ,'1' );
  debug(v_calling_sequence || '. Flag de todas las unidades operativas: ' || p_all_orgs ,'1' );
  debug(v_calling_sequence || '. Flag de ejecucion de estadistica del padron: ' || p_stat_flag ,'1' );
  debug(v_calling_sequence || '. Modo borrador: ' || p_draft_mode ,'1' );
  debug(v_calling_sequence || '. Flag de debug: ' || p_debug_flag ,'1' );
  debug(v_calling_sequence || '. Modo de debug: ' || p_debug_mode ,'1' );
  -- ---------------------------------------------------------------------------
  -- Obtengo la fecha de inicio y fin del periodo.
  -- ---------------------------------------------------------------------------
  BEGIN
    SELECT TRUNC(gps.start_date)
          ,TRUNC(gps.end_date)
      INTO v_start_date
          ,v_end_date
      FROM gl_period_statuses  gps
     WHERE gps.application_id  = 101
       AND gps.set_of_books_id = fnd_profile.value('GL_SET_OF_BKS_ID')
       AND gps.period_name     = p_period_name;

       FND_FILE.PUT_LINE(FND_FILE.LOG,'Fechas');
       FND_FILE.PUT_LINE(FND_FILE.LOG,v_start_date);
       FND_FILE.PUT_LINE(FND_FILE.LOG,v_end_date);

  EXCEPTION
    WHEN no_data_found THEN
      p_mesg_error := 'No se encontro el periodo: ' || p_period_name;
      RETURN (FALSE);
    WHEN others THEN
      p_mesg_error := 'Error buscando el periodo: ' || p_period_name || '. ' || SQLERRM;
      RETURN (FALSE);
  END;
  debug(v_calling_sequence || '. Fecha de inicio del periodo: ' || TO_CHAR(v_start_date,'DD-MON-YYYY HH24:MI:SS'),'1' );
  debug(v_calling_sequence || '. Fecha de fin del periodo: '    || TO_CHAR(v_end_date  ,'DD-MON-YYYY HH24:MI:SS'),'1' );
  -- ---------------------------------------------------------------------------
  -- Verifico que el padron de contribuyentes tenga datos.
  -- ---------------------------------------------------------------------------
  BEGIN
    SELECT 'Y'
      INTO v_found
      FROM xx_jl_ar_ibsf_cont jaic
     WHERE ROWNUM                = 1
       AND (NVL(jaic.start_date,v_start_date) BETWEEN v_start_date AND v_end_date
            OR  NVL(jaic.end_date,v_end_date) BETWEEN v_start_date AND v_end_date);
  EXCEPTION
    WHEN no_data_found THEN
      p_mesg_error := 'El padron de contribuyentes no tiene datos';
      RETURN (FALSE);
    WHEN others THEN
      p_mesg_error := 'Error verificando que el padron ' || 'de contribuyentes tenga datos. '  || SQLERRM;
      RETURN (FALSE);
  END;
  debug(v_calling_sequence || '. El padron de contribuyentes tiene datos','1');
   ---------------------------------------------------------------------------
  -- Ejecutando estadistica del padron de contribuyentes.
  -- ---------------------------------------------------------------------------
  IF p_stat_flag   = 'Y'  THEN
     debug(v_calling_sequence || '. Ejecutando estadistica del padron de contribuyentes.' ,'1');
     BEGIN
       fnd_stats.gather_table_stats
          (errbuf      => v_mesg_error
          ,retcode     => v_retcode
          ,ownname     => 'BOLINF'
          ,tabname     => 'xx_jl_ar_ibsf_cont'
          ,percent     => 10
          ,degree      => NULL
          ,partname    => NULL
          ,backup_flag => 'NOBACKUP'
          ,granularity => 'DEFAULT'
--           ,hmode       => 'LASTRUN'
--           ,invalidate  => 'Y'
          );
     EXCEPTION
       WHEN others THEN
         p_mesg_error := 'Error llamando al procedimiento ' || 'FND_STATS.GATHER_TABLE_STATS. '   || SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence || '. Resultado de estadistica: ' || v_retcode ,'1' );
  END IF;
  IF v_retcode = '2' THEN
     p_mesg_error := 'Error ejecutando estadistica '  || 'del padron de contribuyentes. ' || v_mesg_error;
     RETURN (FALSE);
  END IF;

  IF p_source = 'AP' THEN
     -- ------------------------------------------------------------------------
     -- Obtengo la provincia del tipo de retencion.
     -- ------------------------------------------------------------------------
     BEGIN
       SELECT jzaat.province_code
         INTO v_province_code
         FROM jl_zz_ap_awt_types  jzaat
        WHERE jzaat.awt_type_code = p_awt_type_code;
     EXCEPTION
       WHEN no_data_found THEN
         p_mesg_error := 'No se encontro el tipo de retencion: ' || p_awt_type_code;
         RETURN (FALSE);
       WHEN others THEN
         p_mesg_error := 'Error buscando el tipo de retencion: ' || p_awt_type_code || '. ' || SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence || '. Provincia del tipo de retencion: ' || v_province_code,'1');
     -- ------------------------------------------------------------------------
     -- Obtengo si la provincia es territorial.
     -- ------------------------------------------------------------------------
     BEGIN
       SELECT jaap.territorial_flag
         INTO v_territorial_flag
         FROM jl_ar_ap_provinces jaap
        WHERE jaap.province_code = v_province_code;
     EXCEPTION
       WHEN no_data_found THEN
         p_mesg_error := 'No se encontro la provincia: ' || v_province_code;
         RETURN (FALSE);
       WHEN others THEN
         p_mesg_error := 'Error buscando la provincia: ' || v_province_code || '. ' || SQLERRM;
         RETURN (FALSE);
     END;
     debug(v_calling_sequence || '. Provincia territorial: ' || v_territorial_flag ,'1');
     -- ------------------------------------------------------------------------
     -- Proceso los proveedores.
     -- ------------------------------------------------------------------------
     IF v_mesg_error IS NULL THEN
        debug(v_calling_sequence || '. Procesando los proveedores.' ,'1');
        BEGIN
          IF NOT vendors(p_awt_type_code      => p_awt_type_code
                        ,p_tax_authority_type => p_tax_authority_type
                        ,p_rate_default       => p_rate_default
                        ,p_start_date         => v_start_date
                        ,p_end_date           => v_end_date
                        ,p_cuit               => p_cuit
                        ,p_all_orgs           => p_all_orgs
                        ,p_draft_mode         => p_draft_mode
                        ,p_territorial_flag   => v_territorial_flag
                        ,p_mesg_error         => v_mesg_error
                        ) THEN
             NULL;
          END IF;
        EXCEPTION
          WHEN others THEN
            v_mesg_error := 'Error llamando a la funcion VENDORS. ' || SQLERRM;
        END;
     END IF;
     IF v_mesg_error IS NULL THEN
        debug(v_calling_sequence || '. Se procesaron los proveedores.','1');
     END IF;
     -- ------------------------------------------------------------------------
     -- Proceso los comprobantes.
     -- ------------------------------------------------------------------------
     IF v_mesg_error IS NULL THEN
        debug(v_calling_sequence || '. Procesando los comprobantes.','1');
        BEGIN
          IF NOT invoices(p_awt_type_code        => p_awt_type_code
                         ,p_province_code        => v_province_code
                         ,p_territorial_flag     => v_territorial_flag
                         ,p_excluding_trx_letter => p_excluding_trx_letter
                         ,p_draft_mode           => p_draft_mode
                         ,p_mesg_error           => v_mesg_error
                         ) THEN
             NULL;
          END IF;
        EXCEPTION
          WHEN others THEN
            v_mesg_error := 'Error llamando a la funcion INVOICES. ' || SQLERRM;
        END;
     END IF;
     IF v_mesg_error IS NULL THEN
        debug(v_calling_sequence || '. Se procesaron los comprobantes.','1');
     END IF;

  ELSIF p_source = 'AR' THEN
     -- ------------------------------------------------------------------------
     -- Proceso los clientes.
     -- ------------------------------------------------------------------------
     IF v_mesg_error IS NULL THEN
        debug(v_calling_sequence || '. Procesando los clientes.' ,'1' );
        BEGIN

          IF NOT customers(p_tax_category_id => p_tax_category_id
                          ,p_rate_default    => p_rate_default
                          ,p_start_date      => v_start_date
                          ,p_end_date        => v_end_date
                          ,p_cuit            => p_cuit
                          ,p_all_orgs        => p_all_orgs
                          ,p_draft_mode      => p_draft_mode
                          ,p_mesg_error      => v_mesg_error
                          ) THEN
             NULL;
          END IF;
        EXCEPTION
          WHEN others THEN
            v_mesg_error := 'Error llamando a la funcion CUSTOMERS. ' || SQLERRM;
        END;
     END IF;
     IF v_mesg_error IS NULL THEN
        debug(v_calling_sequence || '. Se procesaron los clientes.' ,'1' );
     END IF;
  END IF;
  -- ---------------------------------------------------------------------------
  -- Inserto en las tablas de debug.
  -- ---------------------------------------------------------------------------
  IF p_debug_flag = 'Y'  THEN
     BEGIN
       IF NOT insert_debug(p_source     => p_source
                          ,p_request_id => fnd_global.conc_request_id
                          ,p_mesg_error => v_mesg_debug
                          ) THEN
          NULL;
       END IF;
     EXCEPTION
       WHEN others THEN
         v_mesg_debug := 'Error llamando a la funcion INSERT_DEBUG. ' || SQLERRM;
     END;
  END IF;
  -- ---------------------------------------------------------------------------
  -- Verifico si se produjo un error.
  -- ---------------------------------------------------------------------------
  IF v_mesg_error IS NOT NULL THEN
     debug(v_calling_sequence || '. ' || v_mesg_error ,'1' );
     p_mesg_error := v_mesg_error;
     RETURN (FALSE);
  END IF;
  IF v_mesg_debug IS NOT NULL THEN
     p_mesg_error := v_mesg_debug;
     RETURN (FALSE);
  END IF;
  debug(v_calling_sequence || '. Fin proceso.' ,'1' );
  RETURN (TRUE);
EXCEPTION
  WHEN others THEN
    p_mesg_error := v_calling_sequence || '. Error general procesando el padron de contribuyentes. ' || SQLERRM;
    debug(v_calling_sequence || '. ' || p_mesg_error ,'1');
END process;

/*=========================================================================+
|                                                                          |
| Public Procedure                                                         |
|    roll_back                                                             |
|                                                                          |
| Description                                                              |
|    Procedimiento del concurrente que vuelve atras la actualizacion del   |
|    padron de contribuyentes.                                             |
|                                                                          |
| Parameters                                                               |
|    errbuf       OUT     VARCHAR2 Uso interno del concurrente.            |
|    retcode      OUT     VARCHAR2 Uso interno del concurrente.            |
|    p_source     IN      VARCHAR2 Origen.                                 |
|    p_request_id IN      VARCHAR2 Id de solicitud.                        |
|    p_draft_mode IN      VARCHAR2 Modo draft (Y/N).                       |
|    p_debug_flag IN      VARCHAR2 Flag de debug.                          |
|                                                                          |
+=========================================================================*/
PROCEDURE roll_back(errbuf       OUT     VARCHAR2
                   ,retcode      OUT     NUMBER
                   ,p_source     IN      VARCHAR2
                   ,p_request_id IN      VARCHAR2
                   ,p_draft_mode IN      VARCHAR2
                   ,p_debug_flag IN      VARCHAR2
                   )
IS
  -- ---------------------------------------------------------------------------
  -- Definicion de Variables
  -- ---------------------------------------------------------------------------
  v_calling_sequence VARCHAR2(2000);
  v_mesg_error       VARCHAR2(32000);
  v_stmt             VARCHAR2(4000);
BEGIN
  -- ---------------------------------------------------------------------------
  -- Inicializo variables Grales de Ejecucion.
  -- ---------------------------------------------------------------------------
  v_calling_sequence := 'XX_JL_AR_PADRON_IBSF_PKG.ROLL_BACK';
  -- ---------------------------------------------------------------------------
  -- Inicializo el debug.
  -- ---------------------------------------------------------------------------
  g_debug_flag     := UPPER(NVL(p_debug_flag,'N'));
  g_debug_mode     := 'CONC_LOG';
  g_message_length := 4000;
  debug(v_calling_sequence
       ,'1'
       );
  -- ---------------------------------------------------------------------------
  -- Despliego Parametros.
  -- ---------------------------------------------------------------------------
  debug(v_calling_sequence ||
        '. Origen: '       ||
        p_source
       ,'1'
       );
  debug(v_calling_sequence    ||
        '. Id de solicitud: ' ||
        p_request_id
       ,'1'
       );
  debug(v_calling_sequence  ||
        '. Modo borrador: ' ||
        p_draft_mode
       ,'1'
       );
  debug(v_calling_sequence  ||
        '. Flag de debug: ' ||
        p_debug_flag
       ,'1'
       );
  IF p_source = 'AP' THEN
     -- ------------------------------------------------------------------------
     -- Actualizo el codigo de retencion de los proveedores.
     -- ------------------------------------------------------------------------
     IF v_mesg_error IS NULL THEN
        debug(v_calling_sequence              ||
              '. Actualizando el codigo de '  ||
              'retencion de los proveedores.'
             ,'1'
             );
        BEGIN
          v_stmt :=
            ' UPDATE jl_zz_ap_sup_awt_cd_all jzasac ' ||
            '    SET primary_tax_flag    = jzasac.attribute14 ' ||
            '       ,last_update_date    = SYSDATE ' ||
            '       ,last_updated_by     = fnd_global.user_id ' ||
            '       ,last_update_login   = fnd_global.login_id  ' ||
            '  WHERE jzasac.attribute15  = :p_request_id ' ||
            '    AND jzasac.attribute14 IS NOT NULL ' ;
           EXECUTE IMMEDIATE v_stmt USING p_request_id;

        EXCEPTION
          WHEN others THEN
            v_mesg_error := 'Error actualizando '                             ||
                            'el codigo de retencion '                         ||
                            'de los proveedores '                             ||
                            'en la tabla codigos de retencion del proveedor ' ||
                            'JL_ZZ_AP_SUP_AWT_CD_ALL. '                       ||
                            SQLERRM;
        END;
     END IF;
     IF v_mesg_error IS NULL THEN
        v_mesg_error := 'Se actualizaron: '        ||
                        TO_CHAR(SQL%ROWCOUNT)      ||
                        ' registros en la tabla '  ||
                        'JL_ZZ_AP_SUP_AWT_CD_ALL';
        debug(v_calling_sequence        ||
              '. '                      ||
              v_mesg_error
             ,'1'
             );
        fnd_file.put(fnd_file.output
                    ,v_mesg_error
                    );
        fnd_file.new_line(fnd_file.output,1);
        v_mesg_error := NULL;
     END IF;
     -- ------------------------------------------------------------------------
     -- Elimino el codigo de retencion de los proveedores.
     -- ------------------------------------------------------------------------
     IF v_mesg_error IS NULL THEN
        debug(v_calling_sequence              ||
              '. Eliminando el codigo de '    ||
              'retencion de los proveedores.'
             ,'1'
             );
        BEGIN
           v_stmt :=
              ' DELETE ' ||
              '   FROM jl_zz_ap_sup_awt_cd_all jzasac ' ||
              '  WHERE jzasac.attribute15  = :p_request_id ' ||
              '    AND jzasac.attribute14 IS NULL ';
           EXECUTE IMMEDIATE v_stmt USING p_request_id;
        EXCEPTION
          WHEN others THEN
            v_mesg_error := 'Error eliminando '                               ||
                            'el codigo de retencion '                         ||
                            'de los proveedores '                             ||
                            'en la tabla codigos de retencion del proveedor ' ||
                            'JL_ZZ_AP_SUP_AWT_CD_ALL. '                       ||
                            SQLERRM;
        END;
     END IF;
     IF v_mesg_error IS NULL THEN
        v_mesg_error := 'Se eliminaron: '          ||
                        TO_CHAR(SQL%ROWCOUNT)      ||
                        ' registros en la tabla '  ||
                        'JL_ZZ_AP_SUP_AWT_CD_ALL';
        debug(v_calling_sequence        ||
              '. '                      ||
              v_mesg_error
             ,'1'
             );
        fnd_file.put(fnd_file.output
                    ,v_mesg_error
                    );
        fnd_file.new_line(fnd_file.output,1);
        v_mesg_error := NULL;
     END IF;
     -- ------------------------------------------------------------------------
     -- Elimino el tipo de retencion de los proveedores.
     -- ------------------------------------------------------------------------
     IF v_mesg_error IS NULL THEN
        debug(v_calling_sequence              ||
              '. Eliminando el tipo de '      ||
              'retencion de los proveedores.'
             ,'1'
             );
        BEGIN
           v_stmt :=
               ' DELETE ' ||
               '   FROM jl_zz_ap_supp_awt_types jzasat ' ||
               '  WHERE jzasat.attribute15  = :p_request_id ' ||
               '    AND jzasat.attribute14 IS NULL ';
          EXECUTE IMMEDIATE v_stmt USING p_request_id;
        EXCEPTION
          WHEN others THEN
            v_mesg_error := 'Error eliminando '                             ||
                            'el tipo de retencion '                         ||
                            'de los proveedores '                           ||
                            'en la tabla tipos de retencion del proveedor ' ||
                            'JL_ZZ_AP_SUPP_AWT_TYPES. '                     ||
                            SQLERRM;
        END;
     END IF;
     IF v_mesg_error IS NULL THEN
        v_mesg_error := 'Se eliminaron: '          ||
                        TO_CHAR(SQL%ROWCOUNT)      ||
                        ' registros en la tabla '  ||
                        'JL_ZZ_AP_SUPP_AWT_TYPES';
        debug(v_calling_sequence        ||
              '. '                      ||
              v_mesg_error
             ,'1'
             );
        fnd_file.put(fnd_file.output
                    ,v_mesg_error
                    );
        fnd_file.new_line(fnd_file.output,1);
        v_mesg_error := NULL;
     END IF;
     -- ------------------------------------------------------------------------
     -- Actualizo el tipo de retencion de los proveedores.
     -- ------------------------------------------------------------------------
     IF v_mesg_error IS NULL THEN
        debug(v_calling_sequence              ||
              '. Inactivando el tipo de '     ||
              'retencion de los proveedores.'
             ,'1'
             );
        BEGIN
           v_stmt :=
          ' UPDATE jl_zz_ap_supp_awt_types jzasat ' ||
          '    SET wh_subject_flag    = jzasat.attribute14 ' ||
          '       ,last_update_date   = SYSDATE ' ||
          '       ,last_updated_by    = fnd_global.user_id ' ||
          '       ,last_update_login  = fnd_global.login_id ' ||
          '  WHERE jzasat.attribute15 = :p_request_id ' ||
          '    AND jzasat.attribute14 = ''N'' ';
           EXECUTE IMMEDIATE v_stmt USING p_request_id;
        EXCEPTION
          WHEN OTHERS THEN
            v_mesg_error := 'Error inactivando '                            ||
                            'el tipo de retencion '                         ||
                            'de los proveedores '                           ||
                            'en la tabla tipos de retencion del proveedor ' ||
                            'JL_ZZ_AP_SUPP_AWT_TYPES. '                     ||
                            SQLERRM;
        END;
     END IF;
     IF v_mesg_error IS NULL THEN
        v_mesg_error := 'Se inactivaron: '         ||
                        TO_CHAR(SQL%ROWCOUNT)      ||
                        ' registros en la tabla '  ||
                        'JL_ZZ_AP_SUPP_AWT_TYPES';
        debug(v_calling_sequence        ||
              '. '                      ||
              v_mesg_error
             ,'1'
             );
        fnd_file.put(Fnd_File.output
                    ,v_mesg_error
                    );
        fnd_file.new_line(Fnd_File.output,1);
        v_mesg_error := NULL;
     END IF;
     -- ------------------------------------------------------------------------
     -- Actualizo el codigo de retencion en los comprobantes.
     -- ------------------------------------------------------------------------
     IF v_mesg_error IS NULL THEN
        debug(v_calling_sequence               ||
              '. Actualizando el codigo de '   ||
              'retencion en los comprobantes.'
             ,'1'
             );
        BEGIN
           v_stmt :=
         ' UPDATE jl_zz_ap_inv_dis_wh_all jzaidw ' ||
         '    SET supp_awt_code_id    = jzaidw.attribute14 ' ||
         '       ,last_update_date    = SYSDATE ' ||
         '       ,last_updated_by     = fnd_global.user_id ' ||
         '       ,last_update_login   = fnd_global.login_id ' ||
         '  WHERE jzaidw.attribute15  = :p_request_id ' ||
         '    AND jzaidw.attribute14 IS NOT NULL ';
           EXECUTE IMMEDIATE v_stmt USING p_request_id;
        EXCEPTION
          WHEN others THEN
            v_mesg_error := 'Error actualizando '       ||
                            'el codigo de retencion '   ||
                            'en los comprobantes '      ||
                            'en la tabla '              ||
                            'JL_ZZ_AP_INV_DIS_WH_ALL. ' ||
                            SQLERRM;
        END;
     END IF;
     IF v_mesg_error IS NULL THEN
        v_mesg_error := 'Se actualizaron: '        ||
                        TO_CHAR(SQL%ROWCOUNT)      ||
                        ' registros en la tabla '  ||
                        'JL_ZZ_AP_INV_DIS_WH_ALL';
        debug(v_calling_sequence        ||
              '. '                      ||
              v_mesg_error
             ,'1'
             );
        fnd_file.put(fnd_file.output
                    ,v_mesg_error
                    );
        fnd_file.new_line(fnd_file.output,1);
        v_mesg_error := NULL;
     END IF;
     -- ------------------------------------------------------------------------
     -- Elimino el codigo de retencion en los comprobantes.
     -- ------------------------------------------------------------------------
     IF v_mesg_error IS NULL THEN
        debug(v_calling_sequence               ||
              '. Eliminando el codigo de '     ||
              'retencion en los comprobantes.'
             ,'1'
             );
        BEGIN
           v_stmt :=
              ' DELETE ' ||
              '   FROM jl_zz_ap_inv_dis_wh_all jzaidw ' ||
              '  WHERE jzaidw.attribute15  = :p_request_id ' ||
              '    AND jzaidw.attribute14 IS NULL ';
           EXECUTE IMMEDIATE v_stmt USING p_request_id;
        EXCEPTION
          WHEN others THEN
            v_mesg_error := 'Error eliminando '         ||
                            'el codigo de retencion '   ||
                            'en los comprobantes '      ||
                            'en la tabla '              ||
                            'JL_ZZ_AP_INV_DIS_WH_ALL. ' ||
                            SQLERRM;
        END;
     END IF;
     IF v_mesg_error IS NULL THEN
        v_mesg_error := 'Se eliminaron: '          ||
                        TO_CHAR(SQL%ROWCOUNT)      ||
                        ' registros en la tabla '  ||
                        'JL_ZZ_AP_INV_DIS_WH_ALL';
        debug(v_calling_sequence        ||
              '. '                      ||
              v_mesg_error
             ,'1'
             );
        fnd_file.put(fnd_file.output
                    ,v_mesg_error
                    );
        fnd_file.new_line(fnd_file.output,1);
        v_mesg_error := NULL;
     END IF;
  ELSIF p_source = 'AR' THEN
     -- ------------------------------------------------------------------------
     -- Actualizo el codigo de percepcion de los clientes.
     -- ------------------------------------------------------------------------
     IF v_mesg_error IS NULL THEN
        debug(v_calling_sequence             ||
              '. Actualizando el codigo de ' ||
              'percepcion de los clientes.'
             ,'1'
             );
        BEGIN
           v_stmt :=
         ' UPDATE hz_cust_site_uses_all   hcsu ' ||
         '    SET tax_code                = hcsu.global_attribute19 ' ||
         '       ,last_update_date        = SYSDATE ' ||
         '       ,last_updated_by         = fnd_global.user_id ' ||
         '       ,last_update_login       = fnd_global.login_id ' ||
         '  WHERE hcsu.global_attribute20 = :p_request_id ';
           EXECUTE IMMEDIATE v_stmt USING p_request_id;
        EXCEPTION
          WHEN others THEN
            v_mesg_error := 'Error actualizando '                    ||
                            'el codigo de percepcion '               ||
                            'de los clientes '                       ||
                            'en la tabla de propositos del cliente ' ||
                            'HZ_CUST_SITE_USES_ALL. '                ||
                            SQLERRM;
        END;
     END IF;
     IF v_mesg_error IS NULL THEN
        v_mesg_error := 'Se actualizaron: '       ||
                        TO_CHAR(SQL%ROWCOUNT)     ||
                        ' registros en la tabla ' ||
                        'HZ_CUST_SITE_USES_ALL';
        debug(v_calling_sequence        ||
              '. '                      ||
              v_mesg_error
             ,'1'
             );
        fnd_file.put(fnd_file.output
                    ,v_mesg_error
                    );
        fnd_file.new_line(fnd_file.output,1);
        v_mesg_error := NULL;
     END IF;
  END IF;
  -- ---------------------------------------------------------------------------
  -- Verifico si se produjo un error.
  -- ---------------------------------------------------------------------------
  IF v_mesg_error IS NOT NULL THEN
     debug(v_calling_sequence ||
           '. '               ||
           v_mesg_error
          ,'1'
          );
     fnd_file.put(fnd_file.LOG
                 ,v_mesg_error
                 );
     fnd_file.new_line(fnd_file.LOG,1);
     retcode := '2';
     errbuf  := SUBSTR(v_mesg_error,1,2000);
     debug(v_calling_sequence      ||
           '. Realizando rollback'
          ,'1'
          );
     ROLLBACK;
  ELSE
     retcode := '0';
     IF UPPER(NVL(p_draft_mode,'N')) = 'N' THEN
        debug(v_calling_sequence    ||
              '. Realizando commit'
             ,'1'
             );
        COMMIT;
     ELSE
        debug(v_calling_sequence      ||
              '. Realizando rollback'
             ,'1'
             );
        ROLLBACK;
     END IF;
  END IF;
  -- ---------------------------------------------------------------------------
  -- Fin de proceso.
  -- ---------------------------------------------------------------------------
  debug(v_calling_sequence ||
        '. Fin de proceso'
       ,'1'
       );
EXCEPTION
  WHEN others THEN
    v_mesg_error := 'Error general '                    ||
                    'volviendo atras la actualizacion ' ||
                    'del padron de contribuyentes. '    ||
                    SQLERRM;
    debug(v_calling_sequence ||
          '. '               ||
          v_mesg_error
         ,'1'
         );
    retcode := '2';
    errbuf  := SUBSTR(v_mesg_error,1,2000);
    ROLLBACK;
END roll_back;
END XX_JL_AR_PADRON_IBSF_PKG;
/