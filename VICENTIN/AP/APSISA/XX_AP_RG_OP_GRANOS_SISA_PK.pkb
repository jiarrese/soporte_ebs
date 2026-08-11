CREATE OR REPLACE PACKAGE BODY BOLINF.xx_ap_rg_op_granos_sisa_pk AS


/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    Existe_inv_dis_wh                                                     |
|                                                                          |
+=========================================================================*/
FUNCTION Existe_inv_dis_wh(p_invoice_id    IN NUMBER,
                           p_invoice_distribution_id   IN NUMBER,
                           p_supp_awt_id   IN NUMBER
                          ) RETURN BOOLEAN IS
v_ok   VARCHAR2(1):='N';

BEGIN
  BEGIN
    SELECT 'Y'
      INTO v_ok
      FROM jl_zz_ap_inv_dis_wh jzaid
     WHERE jzaid.invoice_id               = p_invoice_id
       AND jzaid.invoice_distribution_id  = p_invoice_distribution_id
       AND jzaid.supp_awt_code_id         = p_supp_awt_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_ok := 'N';
    WHEN TOO_MANY_ROWS THEN
      v_ok := 'Y';
    WHEN OTHERS THEN
        xx_debug_pk.debug('Existe_inv_dis_wh: Error al buscar la linea. '||SQLERRM,1);
        FND_FILE.Put_Line( FND_FILE.OUTPUT, 'Existe_inv_dis_wh: Error al buscar la linea. '||SQLERRM);
  END;

  IF v_ok = 'Y' THEN
    RETURN TRUE;
  ELSE
    RETURN FALSE;
  END IF;
END Existe_inv_dis_wh;

/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    Inserta_inv_dis_wh                                                    |
|                                                                          |
+=========================================================================*/
FUNCTION Inserta_inv_dis_wh(p_invoice_id               IN NUMBER,
                            p_dist_line_num            IN NUMBER,
                            p_invoice_distribution_id  IN NUMBER,
                            p_supp_awt_id              IN NUMBER,
                            p_errmsg                   OUT VARCHAR2
                           ) RETURN BOOLEAN IS
BEGIN
  BEGIN
    INSERT INTO jl_zz_ap_inv_dis_wh
      (INV_DISTRIB_AWT_ID,
       INVOICE_ID,
       INVOICE_DISTRIBUTION_ID,
       DISTRIBUTION_LINE_NUMBER,
       SUPP_AWT_CODE_ID,
       CREATED_BY,
       CREATION_DATE,
       LAST_UPDATED_BY,
       LAST_UPDATE_DATE,
       LAST_UPDATE_LOGIN,
       ATTRIBUTE1)
    VALUES
      (jl_zz_ap_inv_dis_wh_s.NEXTVAL,          --INV_DISTRIB_AWT_ID
       p_invoice_id,                           --INVOICE_ID
       p_invoice_distribution_id,
       p_dist_line_num,                        --DISTRIBUTION_LINE_NUMBER
       p_supp_awt_id,                          --SUPP_AWT_CODE_ID
       fnd_global.user_id,                     --CREATED_BY
       SYSDATE,                                --CREATION_DATE
       fnd_global.user_id,                     --LAST_UPDATED_BY
       SYSDATE,                                --LAST_UPDATE_DATE
       fnd_global.login_id,                    --LAST_UPDATE_LOGIN
       'XX_AP_OP_GRANOS');                     --ATTRIBUTE1
  EXCEPTION
    WHEN OTHERS THEN
      p_errmsg := 'Inserta_inv_dis_wh: Error: '||SQLERRM;
      RETURN FALSE;
  END;
  RETURN TRUE;
END Inserta_inv_dis_wh;

/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    Delete_inv_dis_wh                                                     |
|                                                                          |
+=========================================================================*/
FUNCTION Delete_inv_dis_wh(p_invoice_id    IN NUMBER,
                           p_invoice_distribution_id   IN NUMBER,
                           p_dist_line_num IN NUMBER,
                           p_supp_awt_id   IN NUMBER,
                           p_errmsg       OUT VARCHAR2
                          ) RETURN BOOLEAN IS
BEGIN
  BEGIN
    --
    -- MGonzalez 02-01-06
    -- Se modifica para que borre todos los conceptos de retencion
    -- para ese tipo de retencion
    --
    DELETE FROM jl_zz_ap_inv_dis_wh jzaidw
     WHERE invoice_id               = p_invoice_id
       AND distribution_line_number = p_dist_line_num
       AND invoice_distribution_id  = p_invoice_distribution_id
       --AND supp_awt_code_id         = p_supp_awt_id;
       AND EXISTS (SELECT 1
                     FROM jl_zz_ap_sup_awt_cd jzasac1,
                          jl_zz_ap_sup_awt_cd jzasac2
                    WHERE jzasac1.supp_awt_code_id = p_supp_awt_id
                      AND jzasac1.supp_awt_type_id = jzasac2.supp_awt_type_id
                      AND jzasac2.supp_awt_code_id = jzaidw.supp_awt_code_id);
    -- Fin Modificacion MGonzalez 02-01-06
EXCEPTION
    WHEN OTHERS THEN
      p_errmsg := 'Delete_inv_dis_wh: Error: '||SQLERRM;
      RETURN FALSE;
  END;
  RETURN TRUE;
END Delete_inv_dis_wh;

/*=========================================================================+
|                                                                          |
| Public Procedure                                                         |
|    Principal                                                             |
|                                                                          |
| Description                                                              |
|    Actualiza los datos de Retencion de Operadores de Granos segun AFIP   |
|                                                                          |
| Parameters                                                               |
|                                                                          |
+=========================================================================*/
PROCEDURE Principal(errbuf    OUT VARCHAR2,
                    retcode   OUT VARCHAR2) IS

v_opins_awt_code_id         NUMBER;
v_opni_awt_code_id          NUMBER;
v_ivaopins_awt_code_id      NUMBER;
v_ivaopni_awt_code_id       NUMBER;
--v_num_boletin               NUMBER;            -- leo ver
--v_tipo_proveedor            VARCHAR2(100);     -- leo ver
v_tipo_proveedor            NUMBER;
v_existe                    VARCHAR2(1);
v_cbu_proveedor             VARCHAR2(30);
v_estado_cuit               VARCHAR2(10);        -- 03/12/2018
v_operacion                 VARCHAR2(200);
v_errmsg                    VARCHAR2(2000);
v_xx_ap_datanet_cbu         VARCHAR2(1000);
v_rowid                     ROWID;

CURSOR c_prov IS
SELECT asup.*
  FROM ap_suppliers asup,
       jl_zz_ap_supp_awt_types jzasat
 WHERE jzasat.vendor_id        = asup.vendor_id
   AND jzasat.wh_subject_flag  = 'Y'
   AND jzasat.awt_type_code    = 'OP_GRANOS';


CURSOR c_ret(p_vendor_id NUMBER) IS
SELECT jzasac.supp_awt_code_id,
       atcd.xx_cond_op_granos,
       atc.name
  FROM jl_zz_ap_supp_awt_types jzasat,
       jl_zz_ap_sup_awt_cd jzasac,
       ap_tax_codes atc,
       ap_tax_codes_all_dfv atcd
 WHERE atc.ROWID                 = atcd.row_id
   AND jzasac.tax_id             = atc.tax_id
   AND jzasat.supp_awt_type_id   = jzasac.supp_awt_type_id
   AND jzasat.awt_type_code      IN ('RET_IVA', 'OP_GRANOS')
   AND jzasat.vendor_id          = p_vendor_id
   AND atcd.xx_cond_op_granos IN ('OPINS','IVAOPINS','OPNI','IVAOPNI');

CURSOR c_inv(p_vendor_id NUMBER) IS
SELECT ai.invoice_id, ai.invoice_num
  FROM ap_invoices ai
 WHERE nvl(ai.payment_status_flag,'N') = 'N'
   AND ai.vendor_id                    = p_vendor_id;

BEGIN

  xx_debug_pk.force_on(p_output          => 'CONC_LOG'
                      ,p_level           => 1
                      ,p_directory       => NULL
                      ,p_file            => NULL
                      ,p_other_statement => NULL
                      ,p_message_length  => 4000
                      );

  xx_msg_pk.force_on(p_output          => 'CONC_OUT'
                    ,p_directory       => NULL
                    ,p_file            => NULL
                    ,p_other_statement => NULL
                    ,p_message_length  => 4000
                    );

  xx_debug_pk.debug('Inicio RG1394 Operadores de Granos',1);

  xx_debug_pk.debug('Recorro el cursor de Proveedores',1);

  FOR r_prov IN c_prov LOOP

IF r_prov.segment1='30501912405' THEN                                           -- 24/08/20     
    xx_debug_pk.debug('PROCESO PARA LA CUIT: '||r_prov.segment1,1);
END IF; 
    SAVEPOINT SAVE_PROVEEDOR;
    --
    -- Limpio las variables
    --
    v_errmsg                := NULL;
    v_opins_awt_code_id     := NULL;
    v_opni_awt_code_id      := NULL;
    v_ivaopins_awt_code_id  := NULL;
    v_ivaopni_awt_code_id   := NULL;
    --v_num_boletin           := NULL;   -- leo ver
    v_existe                := NULL;
    v_cbu_proveedor         := NULL;
    v_operacion             := NULL;
    v_rowid                 := NULL;

    --
    -- Verifico si el proveedor viene informado en la cinta del AFIP
    --
    BEGIN
      SELECT 'Y',
             xaogt.cbu_proveedor,
             xaogt.cod_categoria,
             xaogt.estado_cuit                        -- 03/12/2018
             --xaogt.num_boletin                      -- leo ver
             --xaogt.tipo_proveedor                   -- leo ver
        INTO v_existe,
             v_cbu_proveedor,
             v_tipo_proveedor,                        -- leo ver
             v_estado_cuit                            -- 03/12/2018
             --v_num_boletin,                         -- leo ver
             --v_tipo_proveedor                       -- leo ver
        FROM XX_AP_SISA_OPER_GRANOS_TEMP xaogt
       WHERE xaogt.cuit_proveedor     = r_prov.num_1099||r_prov.global_attribute12
             AND ROWNUM<=1    --04/12/2018
             AND xaogt.cod_categoria != 2;    -- 'CORREDOR';       -- leo ver
           --AND xaogt.tipo_proveedor    != 'C';      -- leo ver
           --AND nvl(xaogt.procesado,'N') = 'N';
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        v_existe := 'N';
      WHEN OTHERS THEN
        v_errmsg:='Error al buscar el proveedor en la tabla del AFIP XX_AP_SISA_OPER_GRANOS_TEMP'||'  CUIT : '||r_prov.num_1099|| r_prov.global_attribute12;
        xx_debug_pk.debug(v_errmsg,1);
        FND_FILE.Put_Line( FND_FILE.OUTPUT, v_errmsg);
        retcode := 1;
        ROLLBACK TO SAVEPOINT SAVE_PROVEEDOR;
    GOTO next_proveedor;
    END;

IF r_prov.segment1='30501912405' THEN                                           -- 24/08/20
    xx_debug_pk.debug('Existe proveedor '||r_prov.num_1099||r_prov.global_attribute12||' en tabla Operadores de Granos XX_AP_SISA_OPER_GRANOS_TEMP: '||v_existe,1);
END IF;

    --
    -- Obtengo los id de las aplicabilidades del proveedor para los codigos
    -- de IVA Op Granos y Operador de Granos Inscriptos y No Inscriptos
IF r_prov.segment1='30501912405' THEN                                           -- 24/08/20
    xx_debug_pk.debug('Obtengo las id de aplicabilidades para IVA Op Granos y Operador de Granos Inscriptos y No Inscriptos' ,1);
END IF;
    FOR r_ret IN c_ret(r_prov.vendor_id) LOOP

IF r_prov.segment1='30501912405' THEN                                           -- 24/08/20
    xx_debug_pk.debug('r_prov.vendor_id: '||r_prov.vendor_id||'   r_ret.xx_cond_op_granos: '||r_ret.xx_cond_op_granos ||'  r_ret.supp_awt_code_id: '||r_ret.supp_awt_code_id ,1);
END IF;

      IF r_ret.xx_cond_op_granos = 'OPINS' THEN
        v_opins_awt_code_id := r_ret.supp_awt_code_id;
      ELSIF r_ret.xx_cond_op_granos = 'OPNI' THEN
        v_opni_awt_code_id := r_ret.supp_awt_code_id;
      ELSIF r_ret.xx_cond_op_granos = 'IVAOPINS' THEN
        v_ivaopins_awt_code_id := r_ret.supp_awt_code_id;
      ELSIF r_ret.xx_cond_op_granos = 'IVAOPNI' THEN
        v_ivaopni_awt_code_id := r_ret.supp_awt_code_id;
      END IF;
IF r_prov.segment1='30501912405' THEN                                           -- 24/08/20
      xx_debug_pk.debug('Tax Name: '||r_ret.name ||' Condicion: '||r_ret.xx_cond_op_granos||'  supp_awt_code_id: '||r_ret.supp_awt_code_id,1);
END IF;
    END LOOP;

    --
    -- Si no existe alguna de las aplicabilidades del proveedor falla
    --
IF r_prov.segment1='30501912405' THEN                                           -- 24/08/20
    xx_debug_pk.debug('Opins_awt_code_id: '||v_opins_awt_code_id ||' opni_awt_code_id: '||v_opni_awt_code_id,1);
END IF;
    IF v_opins_awt_code_id IS NULL OR
       v_opni_awt_code_id  IS NULL THEN
      v_errmsg:='No existe la Aplicabilidad del Proveedor '||
                'CUIT : '||r_prov.num_1099||r_prov.global_attribute12||
                ' para Operador de Granos Inscripto o No Inscripto';
      xx_debug_pk.debug(v_errmsg,1);
      FND_FILE.Put_Line( FND_FILE.OUTPUT, v_errmsg);
      retcode := 1;
      ROLLBACK TO SAVEPOINT SAVE_PROVEEDOR;
      GOTO next_proveedor;
    END IF;

    xx_debug_pk.debug('IVAOpins_awt_code_id: '||v_ivaopins_awt_code_id ||
                      ' IVAopni_awt_code_id: '||v_ivaopni_awt_code_id,1);
    IF v_ivaopins_awt_code_id IS NULL OR
       v_ivaopni_awt_code_id  IS NULL THEN
      v_errmsg:='No existe la Aplicabilidad del Proveedor '||
                'CUIT : '||r_prov.num_1099||r_prov.global_attribute12||
                ' para IVA Operador de Granos Inscripto o No Inscripto';
      xx_debug_pk.debug(v_errmsg,1);
      FND_FILE.Put_Line( FND_FILE.OUTPUT, v_errmsg);
      retcode := 1;
      ROLLBACK TO SAVEPOINT SAVE_PROVEEDOR;
      GOTO next_proveedor;
    END IF;

    --
    -- Si el proveedor existe en la tabla del AFIP,
    -- paso como primarios a los codigos de IVA y Operador de Granos Inscriptos
    -- Si no los paso como no primarios
    --
    --xx_debug_pk.debug('Cambia estado de Operador de Granos');
    --
    -- Paso como no primario al que tenga como primario de IVA y OP
    /* Gangeluc: se elimina actualizacion de codigo primario */
    /*
    BEGIN
      UPDATE jl_zz_ap_sup_awt_cd jzasac
         SET primary_tax_flag  = 'N'
            ,last_updated_by   = fnd_global.user_id
            ,last_update_date  = sysdate
            ,last_update_login = fnd_global.login_id
       WHERE jzasac.primary_tax_flag = 'Y'
         AND EXISTS (SELECT 1
                       FROM jl_zz_ap_supp_awt_types jzasat
                      WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
                        AND jzasat.awt_type_code IN ('OP_GRANOS', 'RET_IVA')
                        AND jzasat.vendor_id        = r_prov.vendor_id );
    EXCEPTION
      WHEN OTHERS THEN
        v_errmsg:='Error pasando a no primario el primario'||
                  ' CUIT : '||r_prov.num_1099||r_prov.global_attribute12;
        xx_debug_pk.debug(v_errmsg,1);
        xx_msg_pk.error(v_errmsg);
        retcode := 1;
        ROLLBACK TO SAVEPOINT SAVE_PROVEEDOR;
        GOTO next_proveedor;
    END;
    */

    IF v_existe = 'Y' THEN
      xx_debug_pk.debug('Verifico si el proveedor no es Corredor y el CBU es nulo');
      IF v_tipo_proveedor != 2 AND  -- 'CORREDOR' AND
         v_cbu_proveedor IS NULL THEN

        v_errmsg:='El Proveedor no es Corredor y el CBU es nulo'||
                  ' CUIT : '||r_prov.num_1099||r_prov.global_attribute12;
        xx_debug_pk.debug(v_errmsg,1);
        FND_FILE.Put_Line( FND_FILE.OUTPUT, v_errmsg);
        retcode := 1;
        ROLLBACK TO SAVEPOINT SAVE_PROVEEDOR;
        GOTO next_proveedor;
      END IF;
    /* Gangeluc: se elimina actualizacion de codigo primario */
    /*
      xx_debug_pk.debug('Cambia a Inscripto +');
      BEGIN
        UPDATE jl_zz_ap_sup_awt_cd jzasac
           SET primary_tax_flag  = 'Y'
              ,last_updated_by   = fnd_global.user_id
              ,last_update_date  = sysdate
              ,last_update_login = fnd_global.login_id
         WHERE jzasac.supp_awt_code_id IN (v_opins_awt_code_id, v_ivaopins_awt_code_id);
      EXCEPTION
        WHEN OTHERS THEN
          v_errmsg:='Error pasando a Inscripto al proveedor?'||
                    ' CUIT : '||r_prov.num_1099||r_prov.global_attribute12;
          xx_debug_pk.debug(v_errmsg,1);
          xx_msg_pk.error(v_errmsg);
          retcode := 1;
--          ROLLBACK TO SAVEPOINT SAVE_PROVEEDOR;
          GOTO next_proveedor;
      END;
*/

      --
      -- Obtengo los datos de la cuenta del proveedor
      --
      xx_debug_pk.debug('Obtengo los datos de la cuenta del proveedor',1);
      BEGIN
        SELECT distinct Nvl(ieba_dfv.xx_ap_datanet_cbu,'x'),
                     ieba.ROWID
        INTO v_xx_ap_datanet_cbu,
             v_rowid
        FROM ap_suppliers                    asu,
             iby_payee_assigned_bankacct_v   abau,
             iby_ext_bank_accounts           ieba,
             iby_ext_bank_accounts_dfv       ieba_dfv
        WHERE asu.vendor_id            = r_prov.vendor_id
        AND   abau.party_id            = asu.party_id
        AND   abau.ext_bank_account_id = ieba.ext_bank_account_id
        AND   ieba.ROWID               = ieba_dfv.ROWID        
        AND   nvl(ieba_dfv.xx_ap_datanet_op_granos,'N') = 'Y'
        AND   abau.bank_name = 'TRANSFERENCIA CBU'
        AND   nvl(abau.end_date,sysdate+1)             > sysdate;
        /* SE AGREGA ORG_ID */
        --AND   abau.org_id = fnd_global.org_id;
      EXCEPTION
        WHEN OTHERS THEN
          v_errmsg:='Error obteniendo los datos de la cuenta del proveedor'||
                    ' CUIT : '||r_prov.num_1099||r_prov.global_attribute12||
                    '  (vendor_id= ' ||  r_prov.vendor_id || ')' ||
                    ' '||SQLERRM;
          xx_debug_pk.debug(v_errmsg,1);
          FND_FILE.Put_Line( FND_FILE.OUTPUT, v_errmsg);
          retcode := 1;
          -- ROLLBACK TO SAVEPOINT SAVE_PROVEEDOR;
          -- GOTO next_proveedor;
          GOTO fin_cbu;
      END;

      xx_debug_pk.debug('Actualizo el CBU de la cuenta del proveedor',1);
      --
      -- Actualizo el CBU de la cuenta del proveedor
      --
      -- 10/11/2009 Leo, valor null a la cuenta datanet para que no se transfiera si cambio el CBU y el usuario se vea forzado a cargar el dato previo a transferir
      --                 y agrego el if para que actualice la CBU solo si es diferente a la actual
      IF v_xx_ap_datanet_cbu<>Nvl(v_cbu_proveedor,'y') THEN
        BEGIN
            UPDATE iby_ext_bank_accounts_dfv abad
                   SET xx_ap_datanet_cbu = v_cbu_proveedor,
                       xx_ce_datanet_cuenta_bancaria = NULL
            WHERE abad.row_id = v_rowid;

        EXCEPTION
          WHEN OTHERS THEN
            v_errmsg:='Error actualizando el CBU de la cuenta del proveedor'||
                      ' CUIT : '||r_prov.num_1099||r_prov.global_attribute12||
                      ' '||SQLERRM;
            xx_debug_pk.debug(v_errmsg,1);
            FND_FILE.Put_Line( FND_FILE.OUTPUT, v_errmsg);
            retcode := 1;
            ROLLBACK TO SAVEPOINT SAVE_PROVEEDOR;
            GOTO next_proveedor;
        END;
      END IF;

      << fin_cbu >>
      v_operacion := 'Actualizacion CBU segun archivo SISA'; --'Cambio a Inscripto Operador Granos';
      xx_debug_pk.debug('Fin proceso cuit: '||r_prov.num_1099||r_prov.global_attribute12||'  el proveedor se encuentra informado en el archivo SISA');  --xx_debug_pk.debug('Cambia a Inscripto -');

    ELSE

      --
      -- Si el proveedor existe en la tabla del AFIP,
      -- paso como primarios a los codigos de IVA y Operador de Granos No Inscriptos
      -- Si no los paso como no primarios
      xx_debug_pk.debug('Cambia a No inscripto +');

    /* Gangeluc: se elimina actualizacion de codigo primario */
    /*
      BEGIN
        UPDATE jl_zz_ap_sup_awt_cd jzasac
           SET primary_tax_flag  = 'Y'
              ,last_updated_by   = fnd_global.user_id
              ,last_update_date  = sysdate
              ,last_update_login = fnd_global.login_id
         WHERE jzasac.supp_awt_code_id IN (v_opni_awt_code_id, v_ivaopni_awt_code_id);
      EXCEPTION
        WHEN OTHERS THEN
          v_errmsg:='Error pasando a No Inscripto al proveedor'||
                    ' CUIT : '||r_prov.num_1099||r_prov.global_attribute12;
          xx_debug_pk.debug(v_errmsg,1);
          xx_msg_pk.error(v_errmsg);
          retcode := 1;
          ROLLBACK TO SAVEPOINT SAVE_PROVEEDOR;
          GOTO next_proveedor;
      END;  */

      v_operacion := 'Proveedor no informado en archivo SISA'; --'Cambio a No Inscripto Operador Granos';
      xx_debug_pk.debug('Fin proceso cuit: '||r_prov.num_1099||r_prov.global_attribute12||'  el proveedor NO se encuentra informado en el archivo SISA');  --xx_debug_pk.debug('Cambia a No inscripto -');
    END IF;

    --
    -- Inserto en la tabla historica XX_AP_VENDOR_HIST_AFIP
    --
    xx_debug_pk.debug('Inserto en la tabla historica ',1);
    v_errmsg := XX_AP_CintaRetSustitutiva_PK.Insert_Hist_AFIP_Proveedor
                      ( r_prov.vendor_id                --> pcVendor_ID
                      , r_prov.num_1099||
                        r_prov.global_attribute12       --> pcNro_Cuit
                      , NULL                            --> pcCustomer_ID
                      , 'RG4310 - SISA'                 --> pcATTRIBUTE_CATEGORY
                      , v_operacion                     --> pcATTRIBUTE1
                      , 'Estado Cuit: '||v_estado_cuit  --> pcATTRIBUTE2        -- 03/12/2018
                      , v_cbu_proveedor                 --> pcATTRIBUTE3
                      , NULL                            --> pcATTRIBUTE4
                      , NULL                            --> pcATTRIBUTE5
                      , v_cbu_proveedor                 --> pcATTRIBUTE6
                      , NULL                            --> pcATTRIBUTE7        --, v_num_boletin             --> pcATTRIBUTE7                   -- LEO VER
                      , NULL                            --> pcATTRIBUTE8
                      , NULL                            --> pcATTRIBUTE9
                      , NULL                            --> pcATTRIBUTE10
                      , NULL                            --> pcATTRIBUTE11
                      , NULL                            --> pcATTRIBUTE12
                      , NULL                            --> pcATTRIBUTE13
                      , NULL                            --> pcATTRIBUTE14
                      , NULL                            --> pcATTRIBUTE15
                      , v_errmsg                        --> x_errmsg
                      ) ;

    IF v_errmsg IS NOT NULL THEN
      xx_debug_pk.debug('Error al insertar en la tabla historica: '||v_errmsg,1);
      FND_FILE.Put_Line( FND_FILE.OUTPUT, 'Error al insertar en la tabla historica: '||v_errmsg);
      retcode := 1;
      ROLLBACK TO SAVEPOINT SAVE_PROVEEDOR;
      GOTO next_proveedor;
    END IF;

    --
    -- Recorro las facturas del proveedor -- que tengan Contrato Registrado
    --
    FOR r_inv IN c_inv(r_prov.vendor_id) LOOP
      xx_debug_pk.debug('Factura: '||r_inv.invoice_num);
      xx_ap_redefault_awt_pk.get_awt(r_inv.invoice_id);
    END LOOP; -- INvoices

    xx_debug_pk.force_on(p_output          => 'CONC_LOG'
                        ,p_level           => 1
                        ,p_directory       => NULL
                        ,p_file            => NULL
                        ,p_other_statement => NULL
                        ,p_message_length  => 4000
                        );

    --
    -- Actualizo la tabla de Operadores de Granos
    --
/*
    xx_debug_pk.debug('Actualizo la tabla de Operadores de Granos ',1);
    BEGIN
      UPDATE xx_ap_oper_granos_temp  xaogt
         SET procesado        = 'Y',
             last_update_date = sysdate,
             last_updated_by  = fnd_global.user_id
       WHERE xaogt.cuit_proveedor     = r_prov.num_1099||
                                        r_prov.global_attribute12
         AND nvl(xaogt.procesado,'N') = 'N';
    EXCEPTION
      WHEN OTHERS THEN
        v_errmsg:='Error al Actualizar como procesado en la tabla de Operadores de Granos'||
                  '. '|| SQLERRM;
        xx_debug_pk.debug(v_errmsg,1);
        xx_msg_pk.error(v_errmsg);
        retcode := 1;
        RETURN;
    END;
*/

    COMMIT;

    <<next_proveedor>>

    NULL;

  END LOOP;

  xx_debug_pk.debug('Fin RG1394 Operadores de Granos',1);

END Principal;

END xx_ap_rg_op_granos_sisa_pk;
/