CREATE OR REPLACE PACKAGE BODY APPS.XX_APINV_IFACE_PKG
IS
    PROCEDURE XX_APINV_IFACE_LOAD_PRC (
        P_SOURCE                        VARCHAR2,
        P_ORGANIZATON                   VARCHAR2,
        P_INVOICE_TYPE                  VARCHAR2,
        P_SUPPLIER_NAME                 VARCHAR2,
        P_SUPPLIER_NUM                  VARCHAR2,
        P_SUPPLIER_SITE                 VARCHAR2,
        P_INVOICE_DATE                  DATE,
        P_INVOICE_NUMBER                VARCHAR2,
        P_INVOICE_AMOUNT                NUMBER,
        P_TERMS                         VARCHAR2,
        P_INVOICE_CURRENCY              VARCHAR2,
        P_GL_DATE                       DATE,
        P_PAYMENT_CURRENCY              VARCHAR2,
        P_PAYMENT_METHOD                VARCHAR2,
        P_LINE_NUM                      NUMBER,
        P_LINE_TYPE                     VARCHAR2,
        P_LINE_AMOUNT                   NUMBER,
        P_SEGMENT1                      VARCHAR2,
        P_SEGMENT2                      VARCHAR2,
        P_SEGMENT3                      VARCHAR2,
        P_SEGMENT4                      VARCHAR2,
        P_SEGMENT5                      VARCHAR2,
        P_TERMS_DATE                    DATE,
        P_TAX_INVOICE_RECORDING_DATE    DATE,
        P_USER_DEF_FISC_CLASS_NAME      VARCHAR2,
        P_GLOBAL_ATTRIBUTE11            VARCHAR2,
        P_GLOBAL_ATTRIBUTE19            VARCHAR2,
        P_GLOBAL_ATTRIBUTE20            DATE,
        P_GLOBAL_ATTRIBUTE12            VARCHAR2,
        P_DESCRIPTION                   VARCHAR2,
        P_EXCHANGE_RATE                 NUMBER,
        P_EXCHANGE_RATE_TYPE            VARCHAR2,
        P_EXCHANGE_DATE                 DATE,
        P_L_ATTRIBUTE2                  VARCHAR2, -- CODIGO PCIA (Provincia Percepcion IIBB)
        P_L_TAX_CLASSIFICATION_CODE     VARCHAR2, -- Código Clasificación Impuesto
        P_L_DISTRIBUTION_SET            VARCHAR2,        -- Juego Distribucion
        P_L_DEFAULT_DIST                VARCHAR2, -- Cuenta de Distribución por Defecto
        P_L_SHIP_TO_LOCATION            VARCHAR2,                     -- Envio
        P_GLOBAL_ATTRIBUTE2             VARCHAR2) -- Nro Interno - VOUCHER_NUM
    IS
        L_ERROR_MESSAGE         VARCHAR2 (3000);
        L_ERROR_CODE            VARCHAR (2);
        L_ORG_ID                NUMBER;
        L_INVOICE_NUM           VARCHAR2 (60);
        L_VENDOR_ID             NUMBER;
        L_VENDOR_SITE_ID        NUMBER;
        L_TERM_ID               NUMBER;
        L_CODE_COMBINATION_ID   NUMBER;
        L_PAYMENT_METHOD_CODE   VARCHAR2 (50);
        L_GLOBAL_ATTRIBUTE13    VARCHAR2 (50);
        v_classification_code   VARCHAR2 (50);
        v_distribution_set_name VARCHAR2 (100);
        v_concatenated_segments VARCHAR2 (100);
        L_CONVERSION_TYPE       VARCHAR2 (30);
    BEGIN
        L_ERROR_MESSAGE := '';
        L_ERROR_CODE := '';
        L_ORG_ID := fnd_global.org_id;


        --> Organization Validation
        /*BEGIN
        l_org_id := NULL;
        select organization_id
        into l_org_id
        from hr_organization_units hou
        where hou.organization_id = P_ORGANIZATON;
        EXCEPTION
        when no_data_found then
        l_error_message :=l_error_message ||','|| 'Organización no encontrada ';
        l_error_code := 'E';
        when too_many_rows then
        l_error_message :=l_error_message ||','|| 'Mas de una fila encontrada para la organización ';
        l_error_code := 'E';
        when others then
        l_error_message :=l_error_message ||','|| 'Otros errores con la organización '|| SQLCODE || sqlerrm;
        l_error_code := 'E';
        END;*/



        --> Verificacion del proveedor
        BEGIN
            L_VENDOR_ID := NULL;

            SELECT VENDOR_ID
              INTO L_VENDOR_ID
              FROM AP_SUPPLIERS APS
             WHERE (APS.NUM_1099 || APS.GLOBAL_ATTRIBUTE12) = P_SUPPLIER_NAME;
        EXCEPTION
            WHEN NO_DATA_FOUND
            THEN
                L_ERROR_MESSAGE :=
                    L_ERROR_MESSAGE || ',' || 'Proveedor no encontrado ';
                L_ERROR_CODE := 'E';
            WHEN TOO_MANY_ROWS
            THEN
                L_ERROR_MESSAGE :=
                       L_ERROR_MESSAGE
                    || ','
                    || 'Mas de una fila encontrada para el proveedor ';
                L_ERROR_CODE := 'E';
            WHEN OTHERS
            THEN
                L_ERROR_MESSAGE :=
                       L_ERROR_MESSAGE
                    || ','
                    || 'Otros errores con el proveedor '
                    || SQLCODE
                    || SQLERRM;
                L_ERROR_CODE := 'E';
        END;

        --> Obtengo Site ID
        IF NVL (P_SUPPLIER_SITE, '-1') != '-1' THEN
            BEGIN
                L_VENDOR_SITE_ID := NULL;

                SELECT VENDOR_SITE_ID
                  INTO L_VENDOR_SITE_ID
                  FROM AP_SUPPLIER_SITES_ALL ASS
                 WHERE     ASS.VENDOR_ID = L_VENDOR_ID
                       AND ASS.ORG_ID = L_ORG_ID
                       AND VENDOR_SITE_CODE = P_SUPPLIER_SITE;
            EXCEPTION
                WHEN NO_DATA_FOUND
                THEN
                    L_ERROR_MESSAGE :=
                           L_ERROR_MESSAGE
                        || ','
                        || 'Sitio del proveedor no encontrada ';
                    L_ERROR_CODE := 'E';
                WHEN OTHERS
                THEN
                    L_ERROR_MESSAGE :=
                           L_ERROR_MESSAGE
                        || ','
                        || 'Otros errores con el site del proveedor '
                        || SQLCODE
                        || SQLERRM;
                    L_ERROR_CODE := 'E';
            END;
        
        ELSE
            BEGIN
                L_VENDOR_SITE_ID := NULL;

                SELECT VENDOR_SITE_ID
                  INTO L_VENDOR_SITE_ID
                  FROM AP_SUPPLIER_SITES_ALL ASS
                 WHERE     ASS.VENDOR_ID = L_VENDOR_ID
                       AND ASS.ORG_ID = L_ORG_ID
                       AND ASS.INACTIVE_DATE IS NULL
                       AND ROWNUM = 1;
            EXCEPTION
                WHEN NO_DATA_FOUND
                THEN
                    L_ERROR_MESSAGE :=
                           L_ERROR_MESSAGE
                        || ','
                        || 'Sitio del proveedor no encontrada ';
                    L_ERROR_CODE := 'E';
                WHEN OTHERS
                THEN
                    L_ERROR_MESSAGE :=
                           L_ERROR_MESSAGE
                        || ','
                        || 'Otros errores con el site del proveedor '
                        || SQLCODE
                        || SQLERRM;
                    L_ERROR_CODE := 'E';
            END;
        END IF;

        IF (P_PAYMENT_METHOD IS NULL)
        THEN
            L_ERROR_MESSAGE :=
                L_ERROR_MESSAGE || ',' || 'El campo Método de Pago es Nulo';
            L_ERROR_CODE := 'E';
        END IF;

        BEGIN
            --            l_payment_method_code := 'Electronico';
            --> Obtengo Payment Method
            SELECT DISTINCT EPPM.PAYMENT_METHOD_CODE
              INTO L_PAYMENT_METHOD_CODE
              FROM PO_VENDORS               POV,
                   PO_VENDOR_SITES_ALL      POVS,
                   IBY_EXT_PARTY_PMT_MTHDS  EPPM,
                   IBY_EXTERNAL_PAYEES_ALL  IEP
             WHERE     POV.VENDOR_ID = POVS.VENDOR_ID
                   AND POVS.ORG_ID = fnd_global.org_id
                   AND EPPM.PRIMARY_FLAG(+) = 'Y'
                   AND EPPM.EXT_PMT_PARTY_ID(+) = IEP.EXT_PAYEE_ID
                   AND IEP.PARTY_SITE_ID(+) = POVS.PARTY_SITE_ID
                   AND IEP.SUPPLIER_SITE_ID(+) = POVS.VENDOR_SITE_ID
                   AND IEP.ORG_ID(+) = POVS.ORG_ID
                   AND NVL(POVS.PAY_SITE_FLAG, 'N') = 'Y'
                   AND IEP.ORG_TYPE = 'OPERATING_UNIT'
                   AND (   POVS.STATUS = 'A'
                        OR NVL (POVS.INACTIVE_DATE, SYSDATE) >= SYSDATE)
                   AND POV.NUM_1099 || POV.GLOBAL_ATTRIBUTE12 =
                       P_SUPPLIER_NAME
                   AND (   NVL (P_SUPPLIER_SITE, '-1') = '-1'
                        OR POVS.VENDOR_SITE_ID = L_VENDOR_SITE_ID) -- si se informa site, valida el metodo de ESE site
                   AND EPPM.PAYMENT_METHOD_CODE = P_PAYMENT_METHOD;
             /*SELECT DISTINCT EPPM.PAYMENT_METHOD_CODE
              INTO L_PAYMENT_METHOD_CODE
              FROM IBY_EXT_PARTY_PMT_MTHDS  EPPM
             WHERE EPPM.PAYMENT_METHOD_CODE = P_PAYMENT_METHOD;*/      
        EXCEPTION
            WHEN NO_DATA_FOUND
            THEN
                L_ERROR_MESSAGE :=
                    L_ERROR_MESSAGE || ',' || 'Metodo de pago no encontrado ';
                L_ERROR_CODE := 'E';
            WHEN OTHERS
            THEN
                L_ERROR_MESSAGE :=
                       L_ERROR_MESSAGE
                    || ','
                    || 'Metodo de pago no encontrado OTHERS';
                L_ERROR_CODE := 'E';
        END;

        --> Validamos Global Attribute 12

        IF (P_GLOBAL_ATTRIBUTE12 IS NULL)
        THEN
            L_ERROR_MESSAGE :=
                L_ERROR_MESSAGE || ',' || 'El Global Attribute 12 es Nulo';
            L_ERROR_CODE := 'E';
        END IF;


        --> Validamos Global Attribute 11

        IF (P_GLOBAL_ATTRIBUTE11 IS NULL)
        THEN
            L_ERROR_MESSAGE :=
                L_ERROR_MESSAGE || ',' || 'El Global Attribute 11 es Nulo';
            L_ERROR_CODE := 'E';
        END IF;


        --> Calculo Global Attribute 13
        BEGIN
            SELECT DGI_CODE                              -- global_attribute13
              INTO L_GLOBAL_ATTRIBUTE13
              FROM JL_AR_AP_TRX_DGI_CODES
             WHERE     TRX_CATEGORY = P_GLOBAL_ATTRIBUTE11
                   AND TRX_LETTER = P_GLOBAL_ATTRIBUTE12;
        EXCEPTION
            WHEN NO_DATA_FOUND
            THEN
                L_ERROR_MESSAGE :=
                    L_ERROR_MESSAGE || ',' || 'Atributo 13 no encontrado ';
                L_ERROR_CODE := 'E';
            WHEN TOO_MANY_ROWS
            THEN
                L_ERROR_MESSAGE :=
                       L_ERROR_MESSAGE
                    || ','
                    || 'Mas de una fila encontrada para el Atributo 13 ';
                L_ERROR_CODE := 'E';
            WHEN OTHERS
            THEN
                L_ERROR_MESSAGE :=
                       L_ERROR_MESSAGE
                    || ','
                    || 'Otros errores con el Atributo 13 '
                    || SQLCODE
                    || SQLERRM;
                L_ERROR_CODE := 'E';
        END;


        --> Invoice Number Validation
        BEGIN
            L_INVOICE_NUM := NULL;

            SELECT COUNT (API.INVOICE_NUM)
              INTO L_INVOICE_NUM
              FROM AP_INVOICES_ALL API
             WHERE     UPPER (API.INVOICE_NUM) = UPPER (P_INVOICE_NUMBER)
                   AND API.VENDOR_ID = L_VENDOR_ID;



            IF L_INVOICE_NUM > 0
            THEN
                L_ERROR_MESSAGE :=
                       L_ERROR_MESSAGE
                    || ','
                    || 'Ya existe una factura con el mismo numero para este proveedor';
                L_ERROR_CODE := 'E';
            END IF;
        EXCEPTION
            WHEN NO_DATA_FOUND
            THEN
                L_ERROR_MESSAGE := NULL;
                L_ERROR_CODE := 'E';
            WHEN OTHERS
            THEN
                L_ERROR_MESSAGE :=
                       L_ERROR_MESSAGE
                    || ','
                    || 'Ocurrieron otros errores con el número de factura '
                    || SQLCODE
                    || SQLERRM;
                L_ERROR_CODE := 'E';
        END;



        --> Obtengo Term_ID

        IF (P_TERMS IS NULL OR P_TERMS = '-1') THEN 
            BEGIN
                L_TERM_ID := NULL;

                SELECT TERM_ID
                  INTO L_TERM_ID
                  FROM AP_TERMS APT, AP_SUPPLIER_SITES_ALL ASS
                 WHERE     APT.TERM_ID = ASS.TERMS_ID
                       AND ASS.VENDOR_SITE_ID = L_VENDOR_SITE_ID;
            EXCEPTION
                WHEN NO_DATA_FOUND
                THEN
                    L_ERROR_MESSAGE :=
                        L_ERROR_MESSAGE || ',' || 'Término no encontrado ';
                    L_ERROR_CODE := 'E';
                WHEN TOO_MANY_ROWS
                THEN
                    L_ERROR_MESSAGE :=
                           L_ERROR_MESSAGE
                        || ','
                        || 'Mas de una fila encontrada para el término ';
                    L_ERROR_CODE := 'E';
                WHEN OTHERS
                THEN
                    L_ERROR_MESSAGE :=
                           L_ERROR_MESSAGE
                        || ','
                        || 'Otros errores con el término '
                        || SQLCODE
                        || SQLERRM;
                    L_ERROR_CODE := 'E';
            END;
        END IF;

        IF (P_TERMS IS NOT NULL OR P_TERMS != '-1') THEN 
            BEGIN
                L_TERM_ID := NULL;

                SELECT TERM_ID
                  INTO L_TERM_ID
                  FROM AP_TERMS_TL APT
                 WHERE     APT.NAME = P_TERMS
                   AND APT.LANGUAGE = 'ESA';
                   
            EXCEPTION
                WHEN NO_DATA_FOUND
                THEN
                    L_ERROR_MESSAGE :=
                        L_ERROR_MESSAGE || ',' || 'Término no encontrado ';
                    L_ERROR_CODE := 'E';
                WHEN TOO_MANY_ROWS
                THEN
                    L_ERROR_MESSAGE :=
                           L_ERROR_MESSAGE
                        || ','
                        || 'Mas de una fila encontrada para el término ';
                    L_ERROR_CODE := 'E';
                WHEN OTHERS
                THEN
                    L_ERROR_MESSAGE :=
                           L_ERROR_MESSAGE
                        || ','
                        || 'Otros errores con el término '
                        || SQLCODE
                        || SQLERRM;
                    L_ERROR_CODE := 'E';
            END;
        END IF;

        IF (P_INVOICE_CURRENCY != 'PES' AND P_EXCHANGE_RATE_TYPE IS NULL)
        THEN
            L_ERROR_MESSAGE :=
                   L_ERROR_MESSAGE
                || ','
                || 'Para moneda distinta de PES debe ingresar Clase Tipo de Cambio '
                || SQLCODE
                || SQLERRM;
            L_ERROR_CODE := 'E';
        END IF;
        
        IF (P_INVOICE_CURRENCY != 'PES' AND P_EXCHANGE_RATE_TYPE IS NOT NULL)
        THEN
            BEGIN
                SELECT conversion_type
                  INTO L_CONVERSION_TYPE
                FROM gl_daily_conversion_types
                WHERE UPPER(user_conversion_type) = upper(P_EXCHANGE_RATE_TYPE);
            EXCEPTION
                WHEN OTHERS
                THEN
                    L_ERROR_MESSAGE :=
                           L_ERROR_MESSAGE
                        || ','
                        || 'Error al obtener tipo de cambio '
                        || SQLCODE
                        || SQLERRM;
                    L_ERROR_CODE := 'E';
            END;
        END IF;
        
        IF (P_INVOICE_CURRENCY != 'PES' AND P_EXCHANGE_DATE IS NULL)
        THEN
            L_ERROR_MESSAGE :=
                   L_ERROR_MESSAGE
                || ','
                || 'Para moneda distinta de PES debe ingresar Fecha Tipo de Cambio '
                || SQLCODE
                || SQLERRM;
            L_ERROR_CODE := 'E';
        END IF;

        IF (P_INVOICE_CURRENCY != 'PES' AND P_EXCHANGE_RATE IS NULL)
        THEN
            L_ERROR_MESSAGE :=
                   L_ERROR_MESSAGE
                || ','
                || 'Para moneda distinta de PES debe ingresar el tipo de cambio '
                || SQLCODE
                || SQLERRM;
            L_ERROR_CODE := 'E';
        END IF;

        IF (P_LINE_NUM IS NULL) THEN
            L_ERROR_MESSAGE :=
                   L_ERROR_MESSAGE
                || ','
                || 'Si ingresa líneas de comprobante, el número de línea es obligatorio '
                || SQLCODE
                || SQLERRM;
            L_ERROR_CODE := 'E';
        END IF;

        IF (P_LINE_NUM IS NOT NULL AND P_LINE_NUM != -1 AND P_L_TAX_CLASSIFICATION_CODE IS NOT NULL) THEN
            BEGIN
                SELECT CLASSIFICATION_CODE CODE
                 INTO v_classification_code
                FROM ZX_FC_USER_DEFINED_V
                WHERE COUNTRY_CODE = 'AR' 
                  AND CLASSIFICATION_CODE = P_L_TAX_CLASSIFICATION_CODE;    
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    L_ERROR_MESSAGE :=
                           L_ERROR_MESSAGE
                        || ','
                        || 'El valor ingresado COD CLASIFICACION IMPUESTO de linea es incorrecto '
                        || SQLCODE
                        || SQLERRM;
                    L_ERROR_CODE := 'E';                
            END;
        END IF;
        
        IF (P_LINE_NUM IS NOT NULL AND P_LINE_NUM != -1) THEN
            IF (P_L_DISTRIBUTION_SET IS NULL AND P_L_DEFAULT_DIST IS NULL) THEN 
                L_ERROR_MESSAGE :=
                       L_ERROR_MESSAGE
                    || ','
                    || 'Para lineas debe ingresar juego de distribución o cuenta default '
                    || SQLCODE
                    || SQLERRM;
                L_ERROR_CODE := 'E';
            END IF;
        END IF;
        
        IF (P_LINE_NUM IS NOT NULL AND P_LINE_NUM != -1 AND P_L_SHIP_TO_LOCATION IS NULL) THEN 
            L_ERROR_MESSAGE :=
                   L_ERROR_MESSAGE
                || ','
                || 'Para lineas debe ingresar el envio  '
                || SQLCODE
                || SQLERRM;
            L_ERROR_CODE := 'E';
        END IF;

        -- El envio ingresado debe existir y estar activo como ubicacion de envio
        IF (P_LINE_NUM IS NOT NULL AND P_LINE_NUM != -1 AND P_L_SHIP_TO_LOCATION IS NOT NULL) THEN
            DECLARE
                v_ship_to_cnt NUMBER;
            BEGIN
                SELECT COUNT (*)
                  INTO v_ship_to_cnt
                  FROM HR_LOCATIONS_ALL
                 WHERE LOCATION_CODE = P_L_SHIP_TO_LOCATION
                   AND NVL (SHIP_TO_SITE_FLAG, 'N') = 'Y'
                   AND (INACTIVE_DATE IS NULL OR INACTIVE_DATE > SYSDATE);

                IF v_ship_to_cnt = 0 THEN
                    L_ERROR_MESSAGE :=
                           L_ERROR_MESSAGE
                        || ','
                        || 'El envio ingresado '
                        || P_L_SHIP_TO_LOCATION
                        || ' no existe en oracle o no esta activo como ubicacion de envio';
                    L_ERROR_CODE := 'E';
                END IF;
            END;
        END IF;

        IF (P_LINE_NUM IS NOT NULL AND P_LINE_NUM != -1 AND P_L_DISTRIBUTION_SET IS NOT NULL) THEN
            BEGIN
                SELECT DISTRIBUTION_SET_NAME
                 INTO v_distribution_set_name
                FROM AP_DISTRIBUTION_SETS_ALL
                WHERE ORG_ID = fnd_global.org_id
                  AND DISTRIBUTION_SET_NAME = P_L_DISTRIBUTION_SET;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    L_ERROR_MESSAGE :=
                           L_ERROR_MESSAGE
                        || ','
                        || 'El juego de distribución ingresado '
                        || P_L_DISTRIBUTION_SET
                        || ' no existe en oracle  '
                        || SQLCODE
                        || SQLERRM;
                    L_ERROR_CODE := 'E';                
            END;
        END IF;


        IF (P_LINE_NUM IS NOT NULL AND P_LINE_NUM != -1 AND P_L_DEFAULT_DIST IS NOT NULL) THEN
            BEGIN
                SELECT CONCATENATED_SEGMENTS
                 INTO v_concatenated_segments
                FROM GL_CODE_COMBINATIONS_KFV
                WHERE CONCATENATED_SEGMENTS = P_L_DEFAULT_DIST;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    L_ERROR_MESSAGE :=
                           L_ERROR_MESSAGE
                        || ','
                        || 'La cuenta contable default ingresada ' 
                        || P_L_DEFAULT_DIST
                        || ' no existe en oracle  '
                        || SQLCODE
                        || SQLERRM;
                    L_ERROR_CODE := 'E';                
            END;
        END IF;
        
        IF (P_SEGMENT1 IS NULL)
        THEN
            L_ERROR_MESSAGE :=
                   L_ERROR_MESSAGE
                || ','
                || 'Debe especificar el grupo de pago. '
                || SQLCODE
                || SQLERRM;
            L_ERROR_CODE := 'E';
        END IF;
        
        /*IF (P_GLOBAL_ATTRIBUTE2 IS NULL)
        THEN
            L_ERROR_MESSAGE :=
                   L_ERROR_MESSAGE
                || ','
                || 'Debe especificar si el comprobante es POS Concursal o no. '
                || SQLCODE
                || SQLERRM;
            L_ERROR_CODE := 'E';
        END IF;
        */

        --> Obtengo Segment Contable
        /*BEGIN
        select code_combination_id
        into l_code_combination_id
        from gl_code_combinations
        where
        segment1 = P_SEGMENT1
        and segment2 = P_SEGMENT2
        and segment3 = P_SEGMENT3
        and segment4 = P_SEGMENT4
        and segment5 = P_SEGMENT5;
        EXCEPTION
        when no_data_found then
        l_error_message :=l_error_message ||','|| 'Combinacion Flexfield no encontrada ';
        l_error_code := 'E';
        when too_many_rows then
        l_error_message :=l_error_message ||','|| 'Mas de una fila encontrada para la combinacion contable ';
        l_error_code := 'E';
        when others then
        l_error_message :=l_error_message ||','|| 'Otros errores con la combinacion contable '|| SQLCODE || sqlerrm;
        l_error_code := 'E';
        END;*/



        IF (L_ERROR_CODE = 'E')
        THEN
            RAISE_APPLICATION_ERROR (-20101, SUBSTR (L_ERROR_MESSAGE, 2));
        END IF;



        INSERT INTO XX_APINV_IFACE_TBL (SOURCE,
                                             ORGANIZATON,
                                             INVOICE_TYPE,
                                             SUPPLIER_NAME,
                                             SUPPLIER_NUM,
                                             SUPPLIER_SITE,
                                             INVOICE_DATE,
                                             INVOICE_NUMBER,
                                             INVOICE_AMOUNT,
                                             TERMS,
                                             INVOICE_CURRENCY,
                                             GL_DATE,
                                             PAYMENT_CURRENCY,
                                             PAYMENT_METHOD,
                                             LINE_NUM,
                                             LINE_TYPE,
                                             LINE_AMOUNT,
                                             SEGMENT1,
                                             SEGMENT2,
                                             SEGMENT3,
                                             SEGMENT4,
                                             SEGMENT5,
                                             ORG_ID,
                                             VENDOR_ID,
                                             VENDOR_SITE_ID,
                                             TERM_ID,
                                             CODE_COMBINATION_ID,
                                             LAST_UPDATE_DATE,
                                             LAST_UPDATED_BY,
                                             CREATION_DATE,
                                             CREATED_BY,
                                             LAST_UPDATE_LOGIN,
                                             STATUS,
                                             ERROR_CODE,
                                             ERROR_MESSAGE,
                                             TERMS_DATE,
                                             TAX_INVOICE_RECORDING_DATE,
                                             USER_DEF_FISC_CLASS_NAME,
                                             GLOBAL_ATTRIBUTE11,
                                             GLOBAL_ATTRIBUTE19,
                                             GLOBAL_ATTRIBUTE20,
                                             GLOBAL_ATTRIBUTE12,
                                             GLOBAL_ATTRIBUTE13,
                                             DESCRIPTION,
                                             EXCHANGE_RATE,
                                             EXCHANGE_RATE_TYPE,
                                             EXCHANGE_DATE,
                                             L_ATTRIBUTE2, -- CODIGO PCIA (Provincia Percepcion IIBB)
                                             L_TAX_CLASSIFICATION_CODE, -- Código Clasificación Impuesto
                                             L_DISTRIBUTION_SET, -- Juego Distribucion
                                             L_DEFAULT_DIST, -- Cuenta de Distribución por Defecto
                                             L_SHIP_TO_LOCATION,
                                             GLOBAL_ATTRIBUTE2)
                 VALUES (
                            UPPER (P_SOURCE),
                            P_ORGANIZATON,
                            UPPER (P_INVOICE_TYPE),
                            P_SUPPLIER_NAME,
                            P_SUPPLIER_NUM,
                            P_SUPPLIER_SITE,
                            P_INVOICE_DATE,
                            P_INVOICE_NUMBER,
                            P_INVOICE_AMOUNT,
                            P_TERMS,
                            P_INVOICE_CURRENCY,
                            P_GL_DATE,
                            P_PAYMENT_CURRENCY,
                            P_PAYMENT_METHOD,
                            P_LINE_NUM,
                            P_LINE_TYPE,
                            P_LINE_AMOUNT,
                            P_SEGMENT1,
                            P_SEGMENT2,
                            P_SEGMENT3,
                            P_SEGMENT4,
                            P_SEGMENT5,
                            L_ORG_ID,
                            L_VENDOR_ID,
                            L_VENDOR_SITE_ID,
                            L_TERM_ID,
                            L_CODE_COMBINATION_ID,
                            SYSDATE,
                            FND_GLOBAL.USER_ID,
                            SYSDATE,
                            FND_GLOBAL.USER_ID,
                            FND_GLOBAL.LOGIN_ID,
                            'NEW',
                            L_ERROR_CODE,
                            SUBSTR (L_ERROR_MESSAGE, 2),
                            P_TERMS_DATE,
                            P_TAX_INVOICE_RECORDING_DATE,
                            P_USER_DEF_FISC_CLASS_NAME,
                            P_GLOBAL_ATTRIBUTE11,
                            P_GLOBAL_ATTRIBUTE19,
                            P_GLOBAL_ATTRIBUTE20,
                            P_GLOBAL_ATTRIBUTE12,
                            L_GLOBAL_ATTRIBUTE13,
                            P_DESCRIPTION,
                            CASE
                                WHEN P_INVOICE_CURRENCY != 'PES'
                                THEN
                                    P_EXCHANGE_RATE
                                ELSE
                                    NULL
                            END,
                            CASE
                                WHEN P_INVOICE_CURRENCY != 'PES'
                                THEN
                                    L_CONVERSION_TYPE
                                ELSE
                                    NULL
                            END,
                            NULL, --                     CASE WHEN P_INVOICE_CURRENCY != 'PES'
                            --                            THEN P_EXCHANGE_DATE
                            --                          ELSE NULL
                            --                     END
                            P_L_ATTRIBUTE2, -- CODIGO PCIA (Provincia Percepcion IIBB)
                            P_L_TAX_CLASSIFICATION_CODE, -- Código Clasificación Impuesto
                            P_L_DISTRIBUTION_SET,        -- Juego Distribucion
                            P_L_DEFAULT_DIST, -- Cuenta de Distribución por Defecto
                            P_L_SHIP_TO_LOCATION,
                            P_GLOBAL_ATTRIBUTE2);
    EXCEPTION
        WHEN OTHERS
        THEN
            RAISE_APPLICATION_ERROR (-20102,
                                     'Error -' || SQLCODE || '-' || SQLERRM);
    END XX_APINV_IFACE_LOAD_PRC;


    FUNCTION FXXAPREPINT (P_REQUEST_ID NUMBER)
        RETURN SYS_REFCURSOR
    IS
        C_CURSOR   SYS_REFCURSOR;
    BEGIN
        OPEN C_CURSOR FOR
            SELECT (  TRUNC (SYSDATE)
                    - TO_DATE ('01/01/1900', 'dd/mm/yyyy')
                    + 2)
                       FECHA_EJECUCION,
                   CURSOR (
                         SELECT DISTINCT INT.INVOICE_TYPE_LOOKUP_CODE,
                                DBMS_XMLGEN.CONVERT (POV.VENDOR_NAME)
                                    VENDOR_NAME,
                                XXAPI.INVOICE_NUMBER,
                                (  TRUNC (XXAPI.INVOICE_DATE)
                                 - TO_DATE ('1900/01/01', 'yyyy/mm/dd')
                                 + 2)
                                    INVOICE_DATE,
                                INT.INVOICE_AMOUNT,
                                INT.INVOICE_CURRENCY_CODE,
                                DBMS_XMLGEN.CONVERT (INT.DESCRIPTION)
                                    DESCRIPTION,
                                INT.STATUS
                           FROM AP_INVOICES_INTERFACE  INT,
                                XX_APINV_IFACE_TBL XXAPI,
                                PO_VENDORS             POV
                          WHERE     XXAPI.REQUEST_ID = INT.REQUEST_ID
                                AND INT.INVOICE_NUM = XXAPI.INVOICE_NUMBER
                                AND INT.VENDOR_ID = XXAPI.VENDOR_ID
                                AND INT.VENDOR_ID = POV.VENDOR_ID
                                AND INT.REQUEST_ID = P_REQUEST_ID
                       ORDER BY 2, 3)
                       AS G_LINEAS
              FROM DUAL;

        RETURN C_CURSOR;
    END FXXAPREPINT;

    PROCEDURE REPORTE_CARGA_AP (X_ERRBUF           OUT VARCHAR2,
                                X_RETCODE          OUT NUMBER,
                                P_CONCURRENTE   IN     NUMBER)
    IS
    BEGIN

        XX_REPORTES_PKG.CURSORTOOUTPUT (
            P_CURSOR     => FXXAPREPINT (P_CONCURRENTE),
            P_ENCODING   => XX_REPORTES_PKG.XML_ENCODING_WIN1252);
    END;


    PROCEDURE XX_APINV_IFACE_IMPORT_PRC (P_REQUEST_ID   IN     NUMBER,
                                              X_MESG_ERROR      OUT VARCHAR2)
    IS
        CURSOR C_INV
        IS
              SELECT API.ORG_ID,
                     API.INVOICE_TYPE,
                     API.VENDOR_ID,
                     API.VENDOR_SITE_ID,
                     API.INVOICE_DATE,
                     API.INVOICE_NUMBER,
                     API.INVOICE_AMOUNT,
                     API.TERM_ID,
                     API.TERMS_DATE,
                     API.GL_DATE,
                     API.INVOICE_CURRENCY,
                     API.PAYMENT_METHOD,
                     API.GLOBAL_ATTRIBUTE11,
                     API.GLOBAL_ATTRIBUTE19,
                     API.GLOBAL_ATTRIBUTE20,
                     API.GLOBAL_ATTRIBUTE13,
                     API.GLOBAL_ATTRIBUTE12,
                     API.DESCRIPTION,
                     API.EXCHANGE_RATE,
                     API.EXCHANGE_RATE_TYPE,
                     API.EXCHANGE_DATE,
                     API.TAX_INVOICE_RECORDING_DATE,
                     API.GLOBAL_ATTRIBUTE2, -- NRO INTERNO
                     API.SEGMENT1 AS PAY_GROUP_LOOKUP_CODE -- GRUPO DE PAGO
                FROM XX_APINV_IFACE_TBL API
               WHERE API.STATUS = 'NEW' AND API.CREATED_BY = FND_GLOBAL.USER_ID
            GROUP BY API.ORG_ID,
                     API.INVOICE_TYPE,
                     API.VENDOR_ID,
                     API.VENDOR_SITE_ID,
                     API.INVOICE_DATE,
                     API.INVOICE_NUMBER,
                     API.INVOICE_AMOUNT,
                     API.TERM_ID,
                     API.TERMS_DATE,
                     API.GL_DATE,
                     API.INVOICE_CURRENCY,
                     API.PAYMENT_METHOD,
                     API.GLOBAL_ATTRIBUTE11,
                     API.GLOBAL_ATTRIBUTE19,
                     API.GLOBAL_ATTRIBUTE20,
                     API.GLOBAL_ATTRIBUTE13,
                     API.GLOBAL_ATTRIBUTE12,
                     API.DESCRIPTION,
                     API.EXCHANGE_RATE,
                     API.EXCHANGE_RATE_TYPE,
                     API.EXCHANGE_DATE,
                     API.TAX_INVOICE_RECORDING_DATE,
                     API.GLOBAL_ATTRIBUTE2,
                     API.SEGMENT1;

        --    SELECT API.*
        --              FROM XX_APINV_IFACE_TBL API
        --             WHERE API.STATUS = 'NEW' AND API.CREATED_BY = FND_GLOBAL.USER_ID;

        CURSOR C_INV_LINEA (
            P_INVOICE_TYPE      VARCHAR2,
            P_VENDOR_ID         NUMBER,
            P_VENDOR_SITE_ID    NUMBER,
            P_INVOICE_DATE      DATE,
            P_INVOICE_NUMBER    VARCHAR2)
        IS
            SELECT API.LINE_NUM,
                   API.LINE_AMOUNT,
                   API.VENDOR_ID,
                   API.VENDOR_SITE_ID,
                   API.L_ATTRIBUTE2,
                   NVL (API.L_TAX_CLASSIFICATION_CODE,
                        API.USER_DEF_FISC_CLASS_NAME)
                       TAX_CLASSIFICATION_CODE,
                   API.L_DISTRIBUTION_SET,
                   API.L_DEFAULT_DIST,
                   API.L_SHIP_TO_LOCATION
              FROM XX_APINV_IFACE_TBL API
             WHERE     API.STATUS = 'NEW'
                   AND API.CREATED_BY = FND_GLOBAL.USER_ID
                   AND INVOICE_TYPE = P_INVOICE_TYPE
                   AND VENDOR_ID = P_VENDOR_ID
                   AND VENDOR_SITE_ID = P_VENDOR_SITE_ID
                   AND INVOICE_DATE = P_INVOICE_DATE
                   AND INVOICE_NUMBER = P_INVOICE_NUMBER;



        CURSOR C_INTER (P_REQUEST_ID NUMBER, P_GROUP NUMBER)
        IS
            SELECT *
              FROM AP_INVOICES_INTERFACE
             WHERE REQUEST_ID = P_REQUEST_ID AND GROUP_ID = P_GROUP;

        CURSOR C_PRC (
            P_REQUEST_ID    NUMBER,
            P_GROUP         NUMBER)
        IS
            SELECT APH.INVOICE_ID,
                   XX.USER_DEF_FISC_CLASS_NAME,
                   API.INVOICE_NUM,
                   API.VENDOR_ID,
                   XX.LINE_NUM
              FROM AP_INVOICES_INTERFACE    API,
                   AP_INVOICES_ALL          APH,
                   XX_APINV_IFACE_TBL  XX
             WHERE     API.INVOICE_NUM = APH.INVOICE_NUM
                   AND API.VENDOR_ID = APH.VENDOR_ID
                   AND XX.INVOICE_NUMBER = APH.INVOICE_NUM
                   AND XX.VENDOR_ID = APH.VENDOR_ID
                   AND XX.STATUS = 'NEW'
                   AND API.STATUS = 'PROCESSED'
                   AND API.REQUEST_ID = P_REQUEST_ID
                   AND API.GROUP_ID = P_GROUP;

        L_CONC_REQUEST_ID       NUMBER;
        L_BATCH_NAME            VARCHAR2 (100)
            := FND_GLOBAL.USER_NAME || '-' || TO_CHAR (SYSDATE, 'DDMMYYYYHH24MISS');
        L_REQUEST_STATUS        BOOLEAN;
        L_PHASE                 VARCHAR2 (50);
        L_STATUS                VARCHAR2 (50);
        L_DEV_PHASE             VARCHAR2 (50);
        L_DEV_STATUS            VARCHAR2 (50);
        L_MESSAGE               VARCHAR2 (500);
        L_INV_SEQ               NUMBER;
        V_LEGAL_ENTITY          NUMBER;
        L_GROUP                 NUMBER;
        L_SHIP_TO_LOCATION_ID   NUMBER;
        V_REQUESTID             NUMBER;
        L_OPTION_RETURN         BOOLEAN;
        L_DISTRIBUTION_ID       NUMBER;
        l_prv_code              VARCHAR2 (20);
        ln_holds_cnt            NUMBER;
        l_invoice_id            NUMBER;
        L_LEGAL_ENTITY_ID       NUMBER;
    BEGIN
        L_GROUP := TO_NUMBER (TO_CHAR (SYSDATE, 'yyyymmddhh24miss')); -- group_id para que procese solo las FC de esta corrida

        FOR R_INV IN C_INV
        LOOP
            BEGIN
                SELECT SHIP_TO_LOCATION_ID                --GLOBAL_ATTRIBUTE18
                  INTO L_SHIP_TO_LOCATION_ID
                  FROM AP_SUPPLIER_SITES_ALL
                 WHERE VENDOR_SITE_ID = R_INV.VENDOR_SITE_ID;
            EXCEPTION
                WHEN OTHERS
                THEN
                    L_SHIP_TO_LOCATION_ID := NULL;
            END;
            
            BEGIN
                SELECT DEFAULT_LEGAL_CONTEXT_ID
                  INTO L_LEGAL_ENTITY_ID
                FROM HR_OPERATING_UNITS
                WHERE ORGANIZATION_ID = fnd_global.org_id;
            EXCEPTION
                WHEN OTHERS
                THEN
                    L_LEGAL_ENTITY_ID := NULL;
            END;   

            SELECT AP_INVOICES_INTERFACE_S.NEXTVAL INTO L_INV_SEQ FROM DUAL;

            INSERT INTO AP_INVOICES_INTERFACE (SOURCE,
                                               GROUP_ID,
                                               INVOICE_ID,
                                               ORG_ID,
                                               INVOICE_TYPE_LOOKUP_CODE,
                                               VENDOR_ID,
                                               VENDOR_SITE_ID,
                                               INVOICE_DATE,
                                               INVOICE_NUM,
                                               INVOICE_AMOUNT,
                                               TERMS_ID,
                                               TERMS_DATE,
                                               INVOICE_CURRENCY_CODE,
                                               GL_DATE,
                                               PAYMENT_CURRENCY_CODE,
                                               PAYMENT_METHOD_LOOKUP_CODE,
                                               GLOBAL_ATTRIBUTE11,
                                               GLOBAL_ATTRIBUTE18,
                                               GLOBAL_ATTRIBUTE19,
                                               GLOBAL_ATTRIBUTE20,
                                               ATTRIBUTE13,
                                               GLOBAL_ATTRIBUTE17,
                                               GLOBAL_ATTRIBUTE13,
                                               GLOBAL_ATTRIBUTE12,
                                               LEGAL_ENTITY_ID,
                                               GLOBAL_ATTRIBUTE_CATEGORY,
                                               DESCRIPTION,
                                               EXCHANGE_RATE,
                                               EXCHANGE_RATE_TYPE,
                                               EXCHANGE_DATE,
                                               TAX_INVOICE_RECORDING_DATE,
                                               VOUCHER_NUM,
                                               PAY_GROUP_LOOKUP_CODE)
                     VALUES (
                                'MANUAL INVOICE ENTRY',
                                L_GROUP,
                                L_INV_SEQ,
                                R_INV.ORG_ID,
                                R_INV.INVOICE_TYPE,
                                R_INV.VENDOR_ID,
                                R_INV.VENDOR_SITE_ID,
                                R_INV.INVOICE_DATE,
                                R_INV.INVOICE_NUMBER,
                                R_INV.INVOICE_AMOUNT,
                                R_INV.TERM_ID,
                                R_INV.TERMS_DATE,
                                R_INV.INVOICE_CURRENCY,
                                R_INV.GL_DATE,
                                R_INV.INVOICE_CURRENCY,
                                R_INV.PAYMENT_METHOD,
                                R_INV.GLOBAL_ATTRIBUTE11,
                                L_SHIP_TO_LOCATION_ID,
                                R_INV.GLOBAL_ATTRIBUTE19,
                                TO_CHAR (R_INV.GLOBAL_ATTRIBUTE20,
                                         'YYYY/MM/DD HH24:MI:SS'),
                                '01',
                                'N',
                                R_INV.GLOBAL_ATTRIBUTE13,
                                R_INV.GLOBAL_ATTRIBUTE12,
                                L_LEGAL_ENTITY_ID,
                                'JL.AR.APXIISIM.INVOICES_FOLDER',
                                R_INV.DESCRIPTION,
                                R_INV.EXCHANGE_RATE,
                                R_INV.EXCHANGE_RATE_TYPE,
                                R_INV.EXCHANGE_DATE,
                                R_INV.TAX_INVOICE_RECORDING_DATE,
                                R_INV.GLOBAL_ATTRIBUTE2,
                                R_INV.PAY_GROUP_LOOKUP_CODE);

            /* RECORRO LAS LINEAS, SI NO ESTAN CARGADAS INSERTO UNA DEFAULT */
            FOR R_INV_LINEA IN C_INV_LINEA (R_INV.INVOICE_TYPE,
                                            R_INV.VENDOR_ID,
                                            R_INV.VENDOR_SITE_ID,
                                            R_INV.INVOICE_DATE,
                                            R_INV.INVOICE_NUMBER)
            LOOP
                IF (R_INV_LINEA.LINE_AMOUNT != -1)
                THEN                                     -- SE CARGARON LINEAS
                    BEGIN
                        SELECT lookup_code
                          INTO l_prv_code
                          FROM FND_LOOKUPS
                         WHERE     lookup_type = 'JLZZ_STATE_PROVINCE'
                               AND NVL (start_date_active, SYSDATE) <=
                                   SYSDATE
                               AND NVL (end_date_active, SYSDATE) >= SYSDATE
                               AND enabled_flag = 'Y'
                               AND meaning = R_INV_LINEA.L_ATTRIBUTE2;
                    EXCEPTION
                        WHEN NO_DATA_FOUND
                        THEN
                            l_prv_code := NULL;
                    END;

                    INSERT INTO AP_INVOICE_LINES_INTERFACE (
                                    INVOICE_ID,
                                    ORG_ID,
                                    LINE_NUMBER,
                                    AMOUNT,
                                    LINE_TYPE_LOOKUP_CODE,
                                    SHIP_TO_LOCATION_CODE,
                                    DISTRIBUTION_SET_NAME,
                                    DIST_CODE_CONCATENATED,
                                    TAX_CLASSIFICATION_CODE,
                                    ATTRIBUTE2,
                                    DESCRIPTION)
                         VALUES (L_INV_SEQ,
                                 R_INV.ORG_ID,
                                 R_INV_LINEA.LINE_NUM,
                                 R_INV_LINEA.LINE_AMOUNT,
                                 'ITEM',
                                 R_INV_LINEA.L_SHIP_TO_LOCATION,
                                 R_INV_LINEA.L_DISTRIBUTION_SET,
                                 R_INV_LINEA.L_DEFAULT_DIST,
                                 R_INV_LINEA.TAX_CLASSIFICATION_CODE,
                                 l_prv_code,
                                 CASE WHEN R_INV_LINEA.L_ATTRIBUTE2 IS NULL THEN R_INV.DESCRIPTION
                                      ELSE NULL
                                 END);
                ELSE
                    INSERT INTO AP_INVOICE_LINES_INTERFACE (
                                    INVOICE_ID,
                                    ORG_ID,
                                    AMOUNT,
                                    LINE_TYPE_LOOKUP_CODE)
                         VALUES (L_INV_SEQ,
                                 R_INV.ORG_ID,
                                 R_INV.INVOICE_AMOUNT,
                                 'ITEM');
                END IF;
            END LOOP;                                                -- LINEAS
        END LOOP;                                                  -- CABECERA

        COMMIT;


        L_CONC_REQUEST_ID :=
            FND_REQUEST.SUBMIT_REQUEST (
                APPLICATION   => 'SQLAP',
                PROGRAM       => 'APXIIMPT',
                ARGUMENT1     => fnd_global.org_id,
                ARGUMENT2     => 'MANUAL INVOICE ENTRY',
                ARGUMENT3     => L_GROUP,
                ARGUMENT4     => L_BATCH_NAME);

        COMMIT;

        L_REQUEST_STATUS :=
            FND_CONCURRENT.WAIT_FOR_REQUEST (L_CONC_REQUEST_ID,
                                             5,
                                             0,
                                             L_PHASE,
                                             L_STATUS,
                                             L_DEV_PHASE,
                                             L_DEV_STATUS,
                                             L_MESSAGE);

        COMMIT;

        FOR R_INTER IN C_INTER (L_CONC_REQUEST_ID, L_GROUP)
        LOOP
            IF (R_INTER.STATUS = 'REJECTED')
            THEN
                UPDATE (SELECT *
                          FROM XX_APINV_IFACE_TBL
                         WHERE     INVOICE_NUMBER = R_INTER.INVOICE_NUM
                               AND VENDOR_ID = R_INTER.VENDOR_ID
                               AND STATUS = 'NEW'
                               AND CREATED_BY = FND_GLOBAL.USER_ID)
                   SET STATUS = 'ERROR', REQUEST_ID = L_CONC_REQUEST_ID;
            /*            ELSE
                            UPDATE (SELECT *
                                      FROM XX_APINV_IFACE_TBL
                                     WHERE     invoice_number = r_inter.invoice_num
                                           AND vendor_id = r_inter.vendor_id
                                           AND status = 'NEW'
                                           AND created_by = fnd_global.user_id)
                               SET status = 'PROCESADO';
            */
            END IF;
        END LOOP;

        COMMIT;

        /* RECORRO LOS COMPROBANTES GENERADOS PARA ACTUALIZAR VALORES Y BORRAR LINEAS */
        l_invoice_id := -1;
        FOR R_PRC IN C_PRC (L_CONC_REQUEST_ID, L_GROUP)
        LOOP            
            UPDATE (SELECT *
                      FROM AP_INVOICES_ALL
                     WHERE INVOICE_ID = R_PRC.INVOICE_ID)
               SET USER_DEFINED_FISC_CLASS = R_PRC.USER_DEF_FISC_CLASS_NAME;

            IF (R_PRC.LINE_NUM = -1) THEN -- BORRO LAS LINEAS            
                DELETE FROM AP_INVOICE_LINES_ALL
                      WHERE INVOICE_ID = R_PRC.INVOICE_ID;
            END IF;

            UPDATE (SELECT *
                      FROM XX_APINV_IFACE_TBL
                     WHERE     INVOICE_NUMBER = R_PRC.INVOICE_NUM
                           AND VENDOR_ID = R_PRC.VENDOR_ID
                           AND STATUS = 'NEW'
                           AND CREATED_BY = FND_GLOBAL.USER_ID)
               SET STATUS = 'PROCESADO', REQUEST_ID = L_CONC_REQUEST_ID;
               
            IF (R_PRC.LINE_NUM != -1) THEN -- PARA NO VALIDAR LAS QUE NO TIENEN LINEAS            
            /* LLAMO AL VALIDAR FC */
                IF l_invoice_id != R_PRC.INVOICE_ID THEN
                    V_REQUESTID := FND_REQUEST.submit_request(
                             'SQLAP', --application =>
                            'APPRVL', -- Program
                             null,--Description =>
                             SYSDATE,--Start_time =>
                             FALSE,--Sub_request =>
                             fnd_global.org_id, -- Operating Unit (optional)
                             'All', -- Match Option
                            null,-- lv_tec_batch_name, -- Batch Name (required)
                            null, -- Invoice Start Date (optional)
                            null, -- Invoice End Date (optional)
                            null, -- Vendor ID(optional)
                            null, -- Pay group(Optional)
                            R_PRC.INVOICE_ID, -- Invoice Id (optional)
                            null, -- User Id (Optional)
                            'No', -- Trace Option (required)
                            1000, -- Commitsize (optional)
                            null -- Num of Trx (optional)
                            );
                    l_invoice_id := R_PRC.INVOICE_ID;
                END IF;
            END IF;
        END LOOP;

        COMMIT;

        /* LLAMO AL REPORTE DE SALIDA */

        /* GENERO SALIDA XML PARA REPORTE */

        L_OPTION_RETURN :=
            FND_REQUEST.ADD_LAYOUT (
                TEMPLATE_APPL_NAME   => 'XBOL',       --Application Short Name
                TEMPLATE_CODE        => 'XXAPREPINVIFACE', --Template Code
                TEMPLATE_LANGUAGE    => 'es',
                TEMPLATE_TERRITORY   => 'AR',
                OUTPUT_FORMAT        => 'EXCEL');

        V_REQUESTID :=
            FND_REQUEST.SUBMIT_REQUEST ('XBOL',
                                        'XXAPREPINVIFACE',
                                        NULL,
                                        NULL,
                                        FALSE,
                                        L_CONC_REQUEST_ID);
    EXCEPTION
        WHEN OTHERS
        THEN
            RAISE_APPLICATION_ERROR (-20103,
                                     'Error -' || SQLCODE || '-' || SQLERRM);
    END XX_APINV_IFACE_IMPORT_PRC;
END XX_APINV_IFACE_PKG;
/