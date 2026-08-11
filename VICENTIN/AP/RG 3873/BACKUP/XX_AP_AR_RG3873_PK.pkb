CREATE OR REPLACE PACKAGE BODY BOLINF.xx_ap_ar_rg3873_pk AS


--Retorna el cbu del registro anterior al actual (fecha, cuit)
  FUNCTION cbu_reg_anterior (p_cuit IN  VARCHAR2, p_fecha_tope IN DATE) RETURN VARCHAR
  IS
    l_cbu_ant VARCHAR2(50);
    l_cbu_ret VARCHAR2(100);
  BEGIN
    l_cbu_ant:=NULL;
    BEGIN
      SELECT  cbu,
              cbu_ret
      INTO    l_cbu_ant,
              l_cbu_ret
      FROM
      (
          SELECT  cbu cbu,
                  cbu||'    Fecha alta: '||to_char(last_update_date,'DD/MM/RRRR  HH24:MI:SS') cbu_ret
          FROM    XX_AP_REG_HACIENDA_TEMP
          WHERE   cuit=p_cuit
                  AND last_update_date < p_fecha_tope
                  AND org_id=mo_global.get_current_org_id
          ORDER BY last_update_date DESC
      )
      WHERE ROWNUM<=1;
    EXCEPTION
     WHEN OTHERS THEN
          l_cbu_ant:=NULL;
          l_cbu_ret:=' ';
    END;
    IF l_cbu_ant IS NULL THEN
      l_cbu_ret:=' ';
    END IF;
 	  return l_cbu_ret;
  END cbu_reg_anterior;


--Retorna el cbu del registro anterior al actual (fecha, cuit)
  FUNCTION cbu_reg_anterior2 (p_cuit IN  VARCHAR2, p_fecha_tope IN DATE) RETURN VARCHAR
  IS
    l_cbu_ant VARCHAR2(50);
    l_cbu_ret VARCHAR2(100);
  BEGIN
    l_cbu_ant:=NULL;
    BEGIN
      SELECT  cbu,
              cbu_ret
      INTO    l_cbu_ant,
              l_cbu_ret
      FROM
      (
          SELECT  cbu cbu,
                  cbu cbu_ret
          FROM    XX_AP_REG_HACIENDA_TEMP
          WHERE   cuit=p_cuit
                  AND last_update_date < p_fecha_tope
                  AND org_id=mo_global.get_current_org_id
          ORDER BY last_update_date DESC
      )
      WHERE ROWNUM<=1;
    EXCEPTION
     WHEN OTHERS THEN
          l_cbu_ant:=NULL;
          l_cbu_ret:=' ';
    END;
    IF l_cbu_ant IS NULL THEN
      l_cbu_ret:=' ';
    END IF;
 	  return l_cbu_ret;
  END cbu_reg_anterior2;

--Procedimiento que elimina todos los registros de la tabla de interface antes de comenzar con el proceso
------------------------------------------------------------------------------------------------------------------------------------
PROCEDURE vaciar_interface (errbuf    OUT VARCHAR2
                           ,retcode   OUT VARCHAR2) IS
------------------------------------------------------------------------------------------------------------------------------------
  nError   NUMBER := NULL;
BEGIN
  xx_debug_pk.debug('Inicio de vaciar_interface');

  BEGIN
    DELETE FROM BOLINF.XX_AP_REG_HACIENDA_AUX;
    EXCEPTION
     WHEN eProgram_Error THEN
          nError := 1;
          xx_debug_pk.debug('Error 1 eliminando registros en el procedure vaciar_interface: '|| SQLERRM);
     WHEN OTHERS THEN
          nError := 1;
          xx_debug_pk.debug('Error 2 eliminando registros en el procedure vaciar_interface: '|| SQLERRM);
  END;

/* no borro registros, quedara esta tabla para almacenar los datos
  BEGIN
    DELETE FROM BOLINF.XX_AP_REG_HACIENDA_TEMP;
    EXCEPTION
     WHEN eProgram_Error THEN
          nError := 1;
          xx_debug_pk.debug('Error 1 eliminando registros en el procedure vaciar_interface: '|| SQLERRM);
     WHEN OTHERS THEN
          nError := 1;
          xx_debug_pk.debug('Error 2 eliminando registros en el procedure vaciar_interface: '|| SQLERRM);
  END;
*/
  xx_debug_pk.debug('Final de vaciar_interface');
END;


------------------------------------------------------------------------------------------------------------------------------------
-- Procedimiento para el control de errores
PROCEDURE Check_Error( pnError NUMBER ) IS
------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
    IF NVL( pnError, 0 ) != 0 THEN
      RAISE eProgram_Error;
    END IF;
END;

------------------------------------------------------------------------------------------------------------------------------------
-- Funcion que obtiene el customer_id de un CUIT
FUNCTION Get_Customer_ID(p_cuit           IN VARCHAR2
                         , p_customer_id  OUT NUMBER
                         , p_vendor_id    OUT NUMBER
                         ) RETURN NUMBER IS
------------------------------------------------------------------------------------------------------------------------------------
  nError NUMBER := NULL;
BEGIN
  xx_debug_pk.force_on(p_output          => 'CONC_LOG'
                      ,p_level           => 1
                      ,p_directory       => NULL
                      ,p_file            => NULL
                      ,p_other_statement => NULL
                      ,p_message_length  => 4000
                      );
  --xx_debug_pk.debug('Inicio de Get_Customer_ID');
  p_customer_id := -1;  -- no verifico cliente, solo proveedor.
/*
  BEGIN
      SELECT cli.customer_id
      INTO p_customer_id
      FROM ar_customers cli
      WHERE NVL(cli.taxpayer_id,'')||NVL(cli.global_attribute12,'')=p_cuit;
  EXCEPTION
       WHEN NO_DATA_FOUND THEN
            nError := NULL;
            p_customer_id := -1;
       WHEN TOO_MANY_ROWS THEN
            nError := 1;
            p_customer_id := -1;
       WHEN OTHERS THEN
            nError := 1;
            p_customer_id := -1;
  END;
*/
  BEGIN
      SELECT  asp.vendor_id
      INTO    p_vendor_id
      FROM    ap_suppliers asp
             ,ap_supplier_sites s
      WHERE   asp.NUM_1099||asp.GLOBAL_ATTRIBUTE12 = p_cuit
              AND asp.vendor_id = s.vendor_id
              AND s.org_id=mo_global.get_current_org_id
              AND rownum<=1;
  EXCEPTION
       WHEN NO_DATA_FOUND THEN
            nError := NULL;
            p_vendor_id := -1;
       WHEN TOO_MANY_ROWS THEN
            nError := 1;
            p_vendor_id := -1;
       WHEN OTHERS THEN
            nError := 1;
            p_vendor_id := -1;
  END;
  --xx_debug_pk.debug('Fin de Get_Customer_ID, finalizacion OK');
  RETURN nError;
EXCEPTION
     WHEN eProgram_Error THEN
          xx_debug_pk.debug('Fin de Get_Customer_ID, finalizacion error 1');
          RETURN nError;
     WHEN OTHERS THEN
          xx_debug_pk.debug('Fin de Get_Customer_ID, finalizacion error 2');
          RETURN 1;
END;


------------------------------------------------------------------------------------------------------------------------------------
PROCEDURE actualiza_archivo ( errbuf        out VARCHAR2
                              ,retcode      out VARCHAR2
                              ,p_fecha      in  VARCHAR2
                            )
------------------------------------------------------------------------------------------------------------------------------------
IS
  -- retcode    --> 0 = SUCCESS
  --            --> 1 = WARNING
  --            --> 2 = ERROR
  cCustomerID                         NUMBER;
  cVendorID                           NUMBER;
  v_aux_vendor_id                     NUMBER;
  nError                              NUMBER;
  lv_errmsg                           VARCHAR2(500);
  lv_org_id                           NUMBER;
  v_cuit                              VARCHAR2(50);  --24/02/2017

  CURSOR curRS IS --SELECT REGISTRO FROM BOLINF.XX_AP_REG_HACIENDA_AUX;
  SELECT
     substr(registro, 1, instr(registro, ';')-1) as cuit
    ,substr(registro, instr(registro, ';')+1, instr(registro, ';',1,2)-instr(registro, ';')-1) as razon_social
    ,reverse(substr(reverse(registro), instr(reverse(registro), ';', 1, 5)+1, (instr(reverse(registro), ';', 1, 6)-1- instr(reverse(registro), ';', 1, 5)))) as categoria
    ,reverse(substr(reverse(registro), instr(reverse(registro), ';', 1, 4)+1, (instr(reverse(registro), ';', 1, 5)-1- instr(reverse(registro), ';', 1, 4)))) as situacion
    ,to_date(reverse(substr(reverse(registro), instr(reverse(registro), ';', 1, 3)+1, (instr(reverse(registro), ';', 1, 4)-1- instr(reverse(registro), ';', 1, 3)))),'dd/mm/yyyy','NLS_DATE_LANGUAGE = American') as fecha_inclusion
    ,to_date(reverse(substr(reverse(registro), instr(reverse(registro), ';', 1, 2)+1, (instr(reverse(registro), ';', 1, 3)-1- instr(reverse(registro), ';', 1, 2)))),'dd/mm/yyyy','NLS_DATE_LANGUAGE = American') as fecha_baja
    ,reverse(substr(reverse(registro), instr(reverse(registro), ';')+1, (instr(reverse(registro), ';', 1, 2)-1- instr(reverse(registro), ';')))) as cbu
    ,to_date(reverse(substr(reverse(registro), 1                                    ,  instr(reverse(registro), ';')-1)), 'dd/mm/yyyy','NLS_DATE_LANGUAGE = American')                                      as fecha_actualizacion_cbu
  FROM XX_AP_REG_HACIENDA_AUX
  WHERE translate(substr(nvl(registro,'x'), 1, 1) ,'0123456789', ' ') IS NULL
  ORDER BY registro;

/* esta es la query


-- comprobantes por codigo

               SELECT
                           nvl(p.num_1099, p.individual_1099)||p.global_attribute12 cuit
                           ,p.vendor_name
                           ,ai.invoice_type_lookup_code
                           ,ai.invoice_date
                           ,ai.global_attribute11
                           ,ai.invoice_num
                           ,ai.invoice_currency_code
                           ,ai.exchange_rate
                           ,ai.invoice_amount
,ail.*
              FROM
                        ap_suppliers p,
                        ap_supplier_sites s,
                        ap_invoices ai,
                        ap_invoice_lines ail
             WHERE
               p.vendor_id = s.vendor_id
               AND s.vendor_site_id = ai.vendor_site_id
               AND ai.invoice_id = ail.invoice_id
               AND ail.line_type_lookup_code='ITEM'
               AND ail.description = 'Retencion RG 3873'
AND ai.global_attribute11 = '186'
AND TRUNC(ai.invoice_date) between to_date('01/04/2017','dd/mm/yyyy') and to_date('30/04/2017','dd/mm/yyyy')
AND ai.invoice_num='0508-00000202'
;


*/


BEGIN

  xx_debug_pk.force_on(p_output          => 'CONC_LOG'
                      ,p_level           => 1
                      ,p_directory       => NULL
                      ,p_file            => NULL
                      ,p_other_statement => NULL
                      ,p_message_length  => 4000
                      );
  xx_debug_pk.debug('Proceso Principal + ',1);
  retcode := '0';
  xx_debug_pk.debug('xx_ap_ar_rg3873_pk -> + actualiza_archivo'||' Parametros: '||' p_fecha: '|| p_fecha);

  SELECT mo_global.get_current_org_id INTO lv_org_id FROM dual;
  xx_debug_pk.debug('ORG_ID '||lv_org_id,1);
  FOR rRS IN curRS LOOP
    BEGIN
      SAVEPOINT Cinta_Retencion;
      cCustomerID := NULL;
      cVendorID := NULL;
      nError := Get_Customer_ID(rRS.cuit, cCustomerID, cVendorID);
      Check_Error(nError);

      --Verifico que el CUIT pertenezca a un proveedor de la empresa
      --IF cCustomerID<>-1 OR cVendorID<>-1 THEN
      IF cVendorID<>-1 THEN
------------------------------------------------------------------------------------------------------------
        -- esto es solo una joda, habra que ver donde se guarda la info para las retenciones
        -- ver en el pk XX_AR_RG2226_PK
        -- el insert en la tabla APPS.XX_JL_ZZ_AR_TX_EXC_CUS
        BEGIN
          SELECT CUIT
          INTO   v_cuit
          FROM   BOLINF.XX_AP_REG_HACIENDA_TEMP
          WHERE  ORG_ID                      = lv_org_id
                 AND CUIT                    = rRS.CUIT
                 AND RAZON_SOCIAL            = rRS.RAZON_SOCIAL
                 AND CATEGORIA               = rRS.CATEGORIA
                 AND SITUACION               = rRS.SITUACION
                 AND FECHA_INCLUSION         = rRS.FECHA_INCLUSION
                 AND Nvl(FECHA_BAJA,To_Date('01/01/2000','dd/mm/yyyy')) = Nvl(rRS.FECHA_BAJA,To_Date('01/01/2000','dd/mm/yyyy'))
                 AND Nvl(CBU,'x')            = Nvl(rRS.CBU,'x')
                 AND Nvl(FECHA_ACTUALIZACION_CBU,To_Date('01/01/2000','dd/mm/yyyy')) = Nvl(rRS.FECHA_ACTUALIZACION_CBU,To_Date('01/01/2000','dd/mm/yyyy'));
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            v_cuit := 'X';
          WHEN OTHERS THEN
            v_cuit := 'Y';
        END;

        IF v_cuit='X' THEN
          BEGIN
          INSERT INTO BOLINF.XX_AP_REG_HACIENDA_TEMP
          (
            ORG_ID,
            CUIT,
            RAZON_SOCIAL,
            CATEGORIA,
            SITUACION,
            FECHA_INCLUSION,
            FECHA_BAJA,
            CBU,
            FECHA_ACTUALIZACION_CBU,
            LAST_UPDATED_BY,
            LAST_UPDATE_DATE,
            CREATION_DATE,
            CREATED_BY
          )
          VALUES
          (  lv_org_id
            ,rRS.CUIT
            ,rRS.RAZON_SOCIAL
            ,rRS.CATEGORIA
            ,rRS.SITUACION
            ,rRS.FECHA_INCLUSION
            ,rRS.FECHA_BAJA
            ,rRS.CBU
            ,rRS.FECHA_ACTUALIZACION_CBU
            ,FND_GLOBAL.User_Id           -- LAST_UPDATED_BY
            ,sysdate                      -- LAST_UPDATE_DATE
            ,sysdate                      -- CREATION_DATE
            ,FND_GLOBAL.User_Id           -- CREATED_BY
          );
          EXCEPTION
           WHEN eProgram_Error THEN
              nError := 1;
              xx_debug_pk.debug('Error 1 insertando registros en BOLINF.XX_AP_REG_HACIENDA_TEMP: '|| SQLERRM);
           WHEN OTHERS THEN
              nError := 1;
              xx_debug_pk.debug('Error 2 insertando registros en BOLINF.XX_AP_REG_HACIENDA_TEMP: '|| SQLERRM);
          END;
          xx_debug_pk.debug('Registro insertado en XX_AP_REG_HACIENDA_TEMP: '||rRS.cuit||'   Categoria: '||rRS.CATEGORIA||'  Situacion: '||rRS.SITUACION||'  Fecha inclusion: '||rRS.FECHA_INCLUSION||'  Fecha baja: '||rRS.FECHA_BAJA||'  CBU: '||rRS.CBU||'  Fecha actualizacion CBU: '||rRS.fecha_actualizacion_cbu);
        ELSE
          xx_debug_pk.debug('ORG_ID: '||lv_org_id||'Existe registro previo en XX_AP_REG_HACIENDA_TEMP para cuit: '||rRS.CUIT);
        END IF;

------------------------------------------------------------------------------------------------------------

        BEGIN
          SELECT Nvl(VENDOR_ID,0)
          INTO   v_aux_vendor_id
          FROM   XX_AP_VENDOR_HIST_AFIP_ALL
          WHERE  ORG_ID                      = lv_org_id
             AND Nvl(VENDOR_ID,-1)       = cVendorID
             AND Nvl(CUSTOMER_ID,-1)     = cCustomerID
             AND NRO_CUIT                = rRS.CUIT
             AND ATTRIBUTE_CATEGORY      = 'RG3873'
	           AND ATTRIBUTE1              = rRS.CATEGORIA
	           AND ATTRIBUTE2              = rRS.SITUACION
	           AND ATTRIBUTE3              = rRS.FECHA_INCLUSION
             AND Nvl(ATTRIBUTE4,'x')     = Nvl(rRS.FECHA_BAJA, 'x')
             AND To_Char(last_update_date,'mm/yyyy') = To_Char(SYSDATE,'mm/yyyy');   -- al menos una actualizacion mensual se guarda
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            v_aux_vendor_id := 1;
          WHEN OTHERS THEN
            v_aux_vendor_id := 0;
        END;

        IF v_aux_vendor_id=1 THEN
--          xx_debug_pk.debug('ORG_ID: '||lv_org_id||'Insertando registro en XX_AP_VENDOR_HIST_AFIP para cuit: '||rRS.CUIT);
          BEGIN
          INSERT INTO XX_AP_VENDOR_HIST_AFIP
          (  ORG_ID
            ,VENDOR_ID
            ,NRO_CUIT
            ,CUSTOMER_ID
            ,ATTRIBUTE_CATEGORY
            ,ATTRIBUTE1
            ,ATTRIBUTE2
            ,ATTRIBUTE3
            ,ATTRIBUTE4
            ,ATTRIBUTE5
            ,ATTRIBUTE6
            ,ATTRIBUTE7
            ,ATTRIBUTE8
            ,ATTRIBUTE9
            ,ATTRIBUTE10
            ,ATTRIBUTE11
            ,ATTRIBUTE12
            ,ATTRIBUTE13
            ,ATTRIBUTE14
            ,ATTRIBUTE15
            ,LAST_UPDATE_DATE
            ,LAST_UPDATED_BY
            ,LAST_UPDATE_LOGIN
            ,CREATION_DATE
            ,CREATED_BY
            ,PROGRAM_APPLICATION_ID
            ,PROGRAM_ID
            ,PROGRAM_UPDATE_DATE
            ,REQUEST_ID
          )
          VALUES
          (  lv_org_id
            ,cVendorID
            ,rRS.CUIT
            ,cCustomerID
            ,'RG3873'
            ,rRS.CATEGORIA      -- attribute1
            ,rRS.SITUACION      -- attribute2
            ,rRS.FECHA_INCLUSION -- attribute3
            ,rRS.FECHA_BAJA     -- attribute4
            ,NULL               -- attribute5
            ,NULL               -- attribute6
            ,NULL               -- attribute7
            ,NULL               -- attribute8
            ,NULL               -- attribute9
            ,NULL               -- attribute10
            ,NULL               -- attribute11
            ,NULL               -- attribute12
            ,NULL               -- attribute13
            ,NULL               -- attribute14
            ,NULL               -- attribute15
            ,sysdate            -- LAST_UPDATE_DATE
            ,FND_GLOBAL.User_Id -- LAST_UPDATED_BY
            ,FND_GLOBAL.User_Id -- LAST_UPDATE_LOGIN
            ,sysdate            -- CREATION_DATE
            ,FND_GLOBAL.User_Id -- CREATED_BY
            ,NULL
            ,NULL
            ,NULL
            ,NULL
          );
          EXCEPTION
           WHEN eProgram_Error THEN
              nError := 1;
              xx_debug_pk.debug('Error 1 insertando registros en XX_AP_VENDOR_HIST_AFIP: '|| SQLERRM);
           WHEN OTHERS THEN
              nError := 1;
              xx_debug_pk.debug('Error 2 insertando registros en XX_AP_VENDOR_HIST_AFIP: '|| SQLERRM);
          END;
          xx_debug_pk.debug('Registro insertado en XX_AP_VENDOR_HIST_AFIP: '||rRS.cuit||'   Categoria: '||rRS.CATEGORIA||'  Situacion: '||rRS.SITUACION||'  Fecha inclusion: '||rRS.FECHA_INCLUSION||'  Fecha baja: '||rRS.FECHA_BAJA||'  CBU: '||rRS.CBU||'  Fecha actualizacion CBU: '||rRS.fecha_actualizacion_cbu);
        ELSE
          xx_debug_pk.debug('ORG_ID: '||lv_org_id||'Existe registro previo en XX_AP_VENDOR_HIST_AFIP para cuit: '||rRS.CUIT);
        END IF;




      END IF; -- Verifico que el CUIT pertenezca a un cliente del grupo

    EXCEPTION
        WHEN others THEN
          xx_msg_pk.error('Error insertando registro: ' || rRS.cuit || substr(SQLERRM, 1, 200));
          ROLLBACK TO SAVEPOINT Cinta_Retencion;
    END;
  END LOOP; --recorro el Recordset
  xx_debug_pk.debug('xx_ar_rg3873_pk -> + fin del proceso');

EXCEPTION
  WHEN eProgram_Error THEN
	  retcode := '2';
    xx_debug_pk.debug('Error en actualiza_archivo, error 1',1);
  WHEN OTHERS THEN
	  retcode := '2';
    xx_debug_pk.debug('Error en actualiza_archivo, error 2',1);
END actualiza_archivo;



--Procedimiento que genera el archivo para SICORE, se genera en base a los comprobantes con codigo 186, que ya sufirieron la retencion al momento de ser generados, no al momento de ser pagados
PROCEDURE Genera_Sicore
                    (errbuf                         OUT VARCHAR2,
                     retcode                        OUT VARCHAR2,
                     p_date_from                    IN  VARCHAR2,
                     p_date_to                      IN  VARCHAR2)

   IS
      v_errmsg                  VARCHAR2 (2000);
      v_date_from               DATE;
      v_date_to                 DATE;
      l_importe_retencion       char(14);
      l_monto_comprobante       char(14);

      CURSOR c_ret
      IS
          -- comprobantes RG 3873
          SELECT
                 To_Char(ai.invoice_date,'DD/MM/YYYY') as fecha_emision_comprobante
                ,RPad(REPLACE(ai.invoice_num,'-','0'),18,' ')           as nro_comprobante
                ,lpad(substr(nvl(p.global_attribute10,'0'),1,2),2,'0')                           as tipo_documento
                ,rtrim(substr(replace(p.num_1099,'-'),1,10))||substr(p.global_attribute12,1,1)   as cuit
                ,sum(ail.amount)                       as importe_retencion
          FROM
                ap_suppliers p,
                ap_supplier_sites s,
                ap_invoices ai,
                ap_invoice_lines ail
          WHERE
                p.vendor_id = s.vendor_id
                AND s.vendor_site_id = ai.vendor_site_id
                AND ai.invoice_id = ail.invoice_id
                AND ail.line_type_lookup_code='ITEM'
                AND ail.description = 'Retencion RG 3873'
                AND ai.global_attribute11 = '186'
                AND TRUNC(ai.invoice_date) BETWEEN v_date_from AND v_date_to
          GROUP BY
                 To_Char(ai.invoice_date,'DD/MM/YYYY')
                ,ai.invoice_num
                ,lpad(substr(nvl(p.global_attribute10,'0'),1,2),2,'0')
                ,rtrim(substr(replace(p.num_1099,'-'),1,10))||substr(p.global_attribute12,1,1)
        UNION ALL
          -- comprobantes RG 4131 - PORCINOS
          SELECT
                 To_Char(ai.invoice_date,'DD/MM/YYYY') as fecha_emision_comprobante
                ,RPad(ai.invoice_num,18,' ')           as nro_comprobante
                ,lpad(substr(nvl(p.global_attribute10,'0'),1,2),2,'0')                           as tipo_documento
                ,rtrim(substr(replace(p.num_1099,'-'),1,10))||substr(p.global_attribute12,1,1)   as cuit
                ,sum(ail.amount)                       as importe_retencion
          FROM
                ap_suppliers p,
                ap_supplier_sites s,
                ap_invoices ai,
                ap_invoice_lines ail,
                ap_invoice_distributions ln,
                gl_code_combinations cc
          WHERE
                p.vendor_id = s.vendor_id
                AND s.vendor_site_id = ai.vendor_site_id
                AND ai.invoice_id = ail.invoice_id
                AND ail.invoice_id = ln.invoice_id
                AND ail.line_number = ln.invoice_line_number
                AND ln.dist_code_combination_id=cc.code_combination_id(+)
                AND Nvl(cc.segment2,'0')='30301024'
                AND ail.line_type_lookup_code='ITEM'
                AND (ai.global_attribute11='657POR' OR ai.global_attribute11='657186')
                AND TRUNC(ai.invoice_date) BETWEEN v_date_from AND v_date_to
          GROUP BY
                 To_Char(ai.invoice_date,'DD/MM/YYYY')
                ,ai.invoice_num
                ,lpad(substr(nvl(p.global_attribute10,'0'),1,2),2,'0')
                ,rtrim(substr(replace(p.num_1099,'-'),1,10))||substr(p.global_attribute12,1,1);

   BEGIN
      xx_debug_pk.force_on (p_output               => 'CONC_LOG',
                            p_level                => 1,
                            p_directory            => NULL,
                            p_file                 => NULL,
                            p_other_statement      => NULL,
                            p_message_length       => 10000
                           );
      xx_debug_pk.DEBUG ('Proceso Genera_Sicore + ', 1);

      v_date_from           := To_Date(p_date_from, 'RRRR/MM/DD HH24:MI:SS');
      v_date_to             := To_Date(p_date_to, 'RRRR/MM/DD HH24:MI:SS');
      xx_debug_pk.DEBUG ('MSG 01 - Luego de convertir fechas como parametros', 1);
      xx_debug_pk.DEBUG ('v_date_from: '||v_date_from, 1);
      xx_debug_pk.DEBUG ('v_date_to: '||v_date_to, 1);

      FOR r_ret IN c_ret
      LOOP
          xx_debug_pk.DEBUG ('Generando registro detalle '||r_ret.nro_comprobante, 1);

          l_importe_retencion       := lpad(replace(ltrim(rtrim(to_char(Abs(r_ret.importe_retencion),'99999999990.00'))),',','.'),14,' ');
          l_monto_comprobante       := lpad(replace(ltrim(rtrim(to_char(Abs((r_ret.importe_retencion * 100 / 10.5)),'99999999990.00'))),',','.'),14,' ');

          fnd_file.put_line
            (fnd_file.output,
              '35'                            ||    -- 001 002  codigo de comprobante
              r_ret.fecha_emision_comprobante ||    -- 003 012  fecha emision
              r_ret.nro_comprobante           ||    -- 013 028  numero
              l_importe_retencion             ||    -- 029 044  importe
              ' 767'                           ||    -- 045 048  codigo impuesto modificado sicore 9.1
              '584'                           ||    -- 048 050  codigo regimen
              '1'                             ||    -- 051 051  codigo operacion
              l_importe_retencion             ||    -- 052 065  base calculo
              r_ret.fecha_emision_comprobante ||    -- 066 075  fecha emision retencion
              '00'                            ||    -- 076 077  codigo condicion
              '0'                             ||    -- 078 078  retencion practicada a sujetos suspendidos
              l_importe_retencion             ||    -- 079 092  importe retencion
              '  0.00'                        ||    -- 093 098  porcentaje exclusion
              '          '                    ||    -- 099 108  fecha emision boletin
              r_ret.tipo_documento            ||    -- 109 110  tipo documento del retenido
              r_ret.cuit                      ||    -- 111 130  numero documento del retenido
              '                       '             -- 131 144  numero certificado original
            );

          <<next_invoice>>
          NULL;
      END LOOP;

      xx_debug_pk.DEBUG ('Proceso Genera_Sicore - ', 1);
END Genera_Sicore;


END xx_ap_ar_rg3873_pk;
/