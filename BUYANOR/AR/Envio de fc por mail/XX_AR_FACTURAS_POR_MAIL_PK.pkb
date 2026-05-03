CREATE OR REPLACE PACKAGE BODY BOLINF.xx_ar_facturas_por_mail_pk AS

/*=========================================================================+
| Public Procedure                                                         |
|    send_mail_fact_dia                                                    |
|                                                                          |
| Descripcion                                                              |
|    Procedimiento que Manda Mail con Facturas del dia a los Vendedores    |
+=========================================================================*/
PROCEDURE send_mail_fact_dia (errbuf     OUT VARCHAR2,
                              retcode    OUT VARCHAR2,
                              pvendedor  IN  VARCHAR2,
                              pfecha     IN  VARCHAR2)
IS
  v_compania VARCHAR2(100);
  v_logo_file VARCHAR2(500);
  vrequestid NUMBER(20);
  vflag1 BOOLEAN;
  vflag2 BOOLEAN;
  vreqphase VARCHAR2(50);
  vreqstatus VARCHAR2(50);
  vreqdevphase VARCHAR2(50);
  vreqdevstatus VARCHAR2(50);
  vreqmessage VARCHAR2(50);
  v_vend_ant VARCHAR2(240) := NULL ;
  v_email_ant VARCHAR2(240) := NULL;
  v_attach VARCHAR2(4000);
  v_archivo VARCHAR2(50);
  v_fecha DATE;
  v_vendedor VARCHAR2(240);

  CURSOR c_fact IS
    SELECT  C.TRX_NUMBER                  AS trx_number,
            CT.TYPE                       AS type,
            C.SET_OF_BOOKS_ID             AS set_of_books_id,
            Decode(CT.attribute11, NULL,'XXARXNDX', 'XXARXNDC','XXARXNDX', 'XXARXNPR','XXARXNPX', 'XXARCAEA','XXARXNARSA', 'XXARFMEX','XXARFMEXX') AS type_layout,
            LTrim(RTrim(hzp.party_name))  AS party_name,
            s.name                        AS vendedor,
            r.attribute11                 AS emailv
    FROM  RA_CUSTOMER_TRX C,
          RA_CUST_TRX_TYPES CT,
          hz_cust_accounts hca,
          hz_cust_acct_sites_all hcas,
          hz_cust_site_uses_all hcsu,
          hz_locations hzl,
          hz_parties hzp,
          hz_party_sites hzps,
          ra_salesreps_all s,
          jtf_rs_defresources_v r
    WHERE C.CUST_TRX_TYPE_ID = CT.CUST_TRX_TYPE_ID
      AND c.bill_to_site_use_id = hcsu.site_use_id
      AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
      AND hcas.cust_account_id = hca.cust_account_id
      AND hca.party_id = hzp.party_id
      AND hcas.party_site_id = hzps.party_site_id
      AND hzps.location_id = hzl.location_id
      AND c.primary_salesrep_id = Abs(s.salesrep_id)                            -- Elimino -3 (No Sales Credit)
      AND s.org_id = fnd_profile.Value('ORG_ID')                                -- Duplicaba las lineas
      AND s.resource_id=r.resource_id
      AND c.trx_date BETWEEN to_date(to_char(v_fecha,'DD/MM/RRRR') || ' 00:00:00', 'DD/MM/YYYY HH24:MI:SS')
                         AND to_date(to_char(v_fecha,'DD/MM/RRRR') || ' 23:59:59', 'DD/MM/YYYY HH24:MI:SS')
      AND s.name = Nvl(pvendedor,s.name)
      AND r.attribute11 IS NOT NULL                                             -- Que tenga cargado el Email
      AND SubStr(c.trx_number,3,4) IN ('0033','0041','0021')                    -- Puntos de Ventas determinados
      AND c.global_attribute17 IS NOT NULL                                      -- que tenga cae-cai asignado
      AND c.global_attribute18 IS NOT NULL                                      -- que tenga cae-cai asignado
    ORDER BY s.name;
    -- Ordenado por Vendedor

BEGIN

  fnd_file.put_line (fnd_file.log, 'Inicio Procedimiento xx_ar_facturas_por_mail_pk.send_mail_fact_dia.');

  v_fecha := To_Date(pfecha, 'RRRR/MM/DD HH24:MI:SS');

  IF pvendedor IS NULL THEN
     v_vendedor := 'Todos los Vendedores';
  ELSE
     v_vendedor := pvendedor;
  END IF;

  BEGIN  -- Obtengo el Logo
      SELECT fnd_profile.value('XX_PO_LOGO_PATH') || XX_Logo_Filename
      INTO v_logo_file
      FROM hr_organization_information hoi, hr_organization_informatio_dfv hoid
      WHERE hoi.ROWID = hoid.row_id
        AND attribute_category = 'Operating Unit Information'
        AND organization_id = mo_global.get_current_org_id;

  EXCEPTION
        WHEN others THEN v_logo_file := NULL;
  END;

  BEGIN  -- Obtengo Compañia
      SELECT  Upper(NAME)
      INTO    v_compania
      FROM    gl_ledgers g
      WHERE   g.ledger_id = fnd_profile.value('GL_SET_OF_BKS_ID');

  EXCEPTION
      WHEN OTHERS THEN v_compania := ' ';
  END;

  bolinf.XX_MAIL_PKG.SET_MAILSERVER ('localhost',25);

  FOR r_fact IN c_fact() LOOP

    IF v_vend_ant IS NULL THEN
       v_vend_ant := r_fact.vendedor;
       v_email_ant := r_fact.emailv;
    END IF;
    IF (v_vend_ant <> r_fact.vendedor) THEN
       bolinf.XX_MAIL_PKG.SEND( mailto => v_email_ant                           --'ghauswirth@vicentin.com.ar'
                                   , subject => 'Facturas del dia de: ' || v_compania
                                   , message => 'Se adjunta archivos correspondientes al dia: <b>' || To_Char(v_fecha,'DD/MM/YYYY') || '<br></b>' || 'Para el Vendedor: <b>' || pvendedor || '<br><br>' ||v_attach ||'</b>'
                                   , mailfrom => 'oracle@cisb.com.ar'
                                   , mimetype => 'text/html'
                                   , priority => 1 );

       fnd_file.put_line (fnd_file.log, ' - TRX_NUMBER: '|| v_attach ||' fue enviado a: ' || v_email_ant );
       v_vend_ant := r_fact.vendedor;
       v_email_ant := r_fact.emailv;
       v_attach := NULL;
    END IF;

    fnd_file.put_line (fnd_file.log, '- Vendedor: ' || r_fact.vendedor || ' --> Comprobante: TRX_NUMBER: '||r_fact.TRX_NUMBER );

    -- Ver si Existe ya Generado el Archivo
    BEGIN
      SELECT v.PROGRAM_SHORT_NAME || '_' ||	v.request_id ||	'_1.PDF' INTO v_archivo
        FROM FND_CONC_REQ_SUMMARY_V v
       WHERE program_short_name = r_fact.type_layout                            --'XXARXNPX'
         AND Trim(bolinf.xx_split(v.argument_text,',',6)) = r_fact.trx_number   --'A-0033-00034437' --C.TRX_NUMBER
         AND Trim(bolinf.xx_split(v.argument_text,',',3)) = r_fact.type;        --'INV' ;

    EXCEPTION
      WHEN OTHERS THEN v_archivo := NULL;
    END;

    IF v_archivo IS NULL THEN
      -- Si no Existe el concurrente
      vflag1 := fnd_request.add_layout('XBOL',r_fact.type_layout,'es','AR','PDF');

      vrequestid := fnd_request.submit_request('XBOL',r_fact.type_layout,'','',FALSE,'','',r_fact.type,'',r_fact.TRX_NUMBER,r_fact.TRX_NUMBER,r_fact.set_of_books_id,1,v_logo_file,NULL,Chr(0));
      COMMIT;

      IF vrequestid = 0 THEN
         fnd_file.put_line(fnd_file.LOG,'Request Not Submitted due to "' || fnd_message.get ||'".');
      ELSE
         fnd_file.put_line(fnd_file.LOG,'The Concurrent Request Id is: ' || vrequestid);
      END IF;

      vflag2 := fnd_concurrent.wait_for_request(request_id => vrequestid,interval => 10,phase => vreqphase,status => vreqstatus,dev_phase => vreqdevphase,dev_status => vreqdevstatus,MESSAGE => vreqmessage);
      COMMIT;

      IF (vreqdevphase = 'COMPLETE' AND vreqdevstatus = 'NORMAL') THEN
          bolinf.XX_MAIL_PKG.ADD_ATTACHMENT( 'DIR_OUT',r_fact.type_layout || '_' || vrequestid || '_1.' || 'PDF','application/pdf',r_fact.trx_number ||'.pdf');
      END IF;

      v_attach := v_attach || r_fact.TRX_NUMBER || '<br>';
      fnd_file.put_line (fnd_file.log, ' - TRX_NUMBER: '|| r_fact.TRX_NUMBER ||' fue atachado' );
    ELSE
      -- Si ya lo ejecutaron
      bolinf.XX_MAIL_PKG.ADD_ATTACHMENT( 'DIR_OUT',v_archivo,'application/pdf',r_fact.trx_number ||'.pdf');
      v_attach := v_attach || r_fact.TRX_NUMBER || '<br>';
    END IF;

  END LOOP;

  bolinf.XX_MAIL_PKG.SEND( mailto => v_email_ant                                --'ghauswirth@vicentin.com.ar'
                                   , subject => 'Facturas del dia de: ' || v_compania
                                   , message => 'Se adjunta archivos correspondientes al dia: <b>' || To_Char(v_fecha,'DD/MM/YYYY') || '<br></b>' || 'Para el Vendedor: <b>' || pvendedor || '<br><br>' || v_attach ||'</b>'
                                   , mailfrom => 'oracle@vicentin.com.ar'
                                   , mimetype => 'text/html'
                                   , priority => 1 );

  fnd_file.put_line (fnd_file.log, ' - TRX_NUMBER: '|| v_attach ||' fue enviado a: ' || v_email_ant );
  fnd_file.put_line (fnd_file.log, 'FIN Procedimiento xx_ar_facturas_por_mail_pk.send_mail_fact_dia - ' );

END send_mail_fact_dia;



PROCEDURE send_mail_fact(pcustomer_trx_id IN NUMBER,
                         pmail_from IN VARCHAR2,
                         pmail_to IN VARCHAR2,
                         pmail_to1 IN VARCHAR2)
IS

  vrequestid NUMBER(20);
  vflag1 BOOLEAN;
  vflag2 BOOLEAN;
  vreqphase VARCHAR2(50);
  vreqstatus VARCHAR2(50);
  vreqdevphase VARCHAR2(50);
  vreqdevstatus VARCHAR2(50);
  vreqmessage VARCHAR2(50);
  p_logo_file VARCHAR2(500);
  v_trx_number VARCHAR2(100);
  v_trx_date VARCHAR2(100);
  v_org_id NUMBER(15);
  v_type VARCHAR2(20);
  v_set_of_book_id NUMBER(15);
  v_type_layout VARCHAR2(150);
  v_party_name VARCHAR2(1000);
  v_compania VARCHAR2(100);
  v_mail_to  VARCHAR2(150);
  v_error    VARCHAR2(50);

BEGIN
  --------------------------
  -- Obtener Datos (Fit0) --
  --------------------------
  BEGIN
   SELECT C.TRX_NUMBER,
          To_Char(C.TRX_DATE,'yyyy/mm/dd')||' 00:00:00',
          C.ORG_ID,
          CT.TYPE,
          C.SET_OF_BOOKS_ID,
          Decode(CT.attribute11, NULL,'XXARXNDX', 'XXARXNDC','XXARXNDX', 'XXARXNPR','XXARXNPX', 'XXARCAEA','XXARXNARSA', 'XXARFMEX','XXARFMEXX'),
          LTrim(RTrim(hzp.party_name))
    INTO v_trx_number, v_trx_date, v_org_id, v_type, v_set_of_book_id, v_type_layout, v_party_name
    FROM RA_CUSTOMER_TRX C, RA_CUST_TRX_TYPES CT, hz_cust_accounts hca, hz_cust_acct_sites_all hcas, hz_cust_site_uses_all hcsu, hz_locations hzl, hz_parties hzp, hz_party_sites hzps
    WHERE C.CUST_TRX_TYPE_ID = CT.CUST_TRX_TYPE_ID
                AND c.bill_to_site_use_id = hcsu.site_use_id
                AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
                AND hcas.cust_account_id = hca.cust_account_id
                AND hca.party_id = hzp.party_id
                AND hcas.party_site_id = hzps.party_site_id
                AND hzps.location_id = hzl.location_id
                AND C.CUSTOMER_TRX_ID = pcustomer_trx_id;
  END;

  BEGIN
   IF pmail_to1 IS NOT NULL THEN
      v_mail_to := pmail_to1;            -- Envio con el mail de R12
   ELSE
      IF pmail_to IS NOT NULL THEN
         v_mail_to := pmail_to;          -- Envio con el mail de R11
      ELSE
         v_mail_to := pmail_from;        -- Envio con el mail del Usuario con el Error
         v_error := 'ERROR - Falto el mail de Destino';
      END IF;
   END IF;
  END;

  BEGIN
   SELECT fnd_profile.value('XX_PO_LOGO_PATH') || XX_Logo_Filename
   INTO  p_logo_file
   FROM hr_organization_information hoi, hr_organization_informatio_dfv hoid
   WHERE hoi.ROWID = hoid.row_id
   AND attribute_category = 'Operating Unit Information'
   --AND organization_id = fnd_profile.value('ORG_ID');
   AND organization_id = mo_global.get_current_org_id;
   EXCEPTION
      WHEN others THEN p_logo_file := NULL;
  END;

  BEGIN
    /*SELECT  Upper(NAME)    --R12
    INTO    v_compania
    FROM    gl_sets_of_books g
    WHERE   g.set_of_books_id = fnd_profile.value('GL_SET_OF_BKS_ID');*/ -- R12

    SELECT  Upper(NAME)
    INTO    v_compania
    FROM    gl_ledgers g
    WHERE   g.ledger_id = fnd_profile.value('GL_SET_OF_BKS_ID');

  END;

  --vflag1 := fnd_request.add_layout('XBOL',v_type_layout,'en','US','PDF');
  vflag1 := fnd_request.add_layout('XBOL',v_type_layout,'es','AR','PDF');

  IF (vflag1) THEN
    fnd_file.put_line(fnd_file.LOG, 'The layout has been submitted');
  ELSE
    fnd_file.put_line(fnd_file.LOG, 'The layout has not been submitted');
  END IF;

  -- 21/08/2020 agregar par?tro fecha, porque los comprobantes X (Notas de d?to y credito repiten la numeracion)
  --vrequestid := fnd_request.submit_request('XBOL',v_type_layout,'','',FALSE,'','',v_type,'',v_trx_number,v_trx_number,v_set_of_book_id,1,p_logo_file,NULL,Chr(0));
  vrequestid := fnd_request.submit_request('XBOL',v_type_layout,'','',FALSE,v_trx_date,v_trx_date,v_type,'',v_trx_number,v_trx_number,v_set_of_book_id,1,p_logo_file,NULL,Chr(0));
  COMMIT;

  IF vrequestid = 0 THEN
    fnd_file.put_line(fnd_file.LOG,'Request Not Submitted due to "' || fnd_message.get ||'".');
  ELSE
    fnd_file.put_line(fnd_file.LOG,'The Concurrent Request Id is: ' || vrequestid);
  END IF;

  vflag2 := fnd_concurrent.wait_for_request(request_id => vrequestid,interval => 10,phase => vreqphase,status => vreqstatus,dev_phase => vreqdevphase,dev_status => vreqdevstatus,MESSAGE => vreqmessage);
  COMMIT;

  -- Check for the report completion
  IF (vreqdevphase = 'COMPLETE' AND vreqdevstatus = 'NORMAL') THEN
    BEGIN
    -- Begin to email the report
      bolinf.XX_MAIL_PKG.SET_MAILSERVER ('localhost',25);
      bolinf.XX_MAIL_PKG.ADD_ATTACHMENT( 'DIR_OUT',v_type_layout || '_' || vrequestid || '_1.' || 'PDF','application/pdf',v_type ||' - ' || v_trx_number ||'.pdf');
      bolinf.XX_MAIL_PKG.SEND( mailto => v_mail_to
                            , subject => v_compania ||'  -  '||v_party_name||' - '|| v_type ||' - '|| v_trx_number ||'  '|| v_error   --04/07/2014   , subject => v_compania ||'  '|| v_trx_number ||'  '|| v_error
                            , message => 'Se adjunta el comprobante: <b>' || v_type ||' - '|| v_trx_number ||'.pdf</b>'
--                            , subject => v_compania ||'  -  '||v_party_name||' - '|| v_trx_number ||'  '|| v_error   --04/07/2014   , subject => v_compania ||'  '|| v_trx_number ||'  '|| v_error
--                            , message => 'Se adjunta el comprobante: <b>' || v_trx_number ||'.pdf</b>'
                            , mailfrom => pmail_from
                            , mimetype => 'text/html'
                            , priority => 1 );
    END;
  END IF;
END send_mail_fact;



/*=========================================================================+
| Public Procedure                                                         |
|    send_mail_fact_call                                                   |
|                                                                          |
| Descripcion                                                              |
|    Procedimiento que Manda Mail con Factura  (Fit0)                      |
+=========================================================================*/
PROCEDURE send_mail_fact_call  (errbuf            OUT VARCHAR2,
                                retcode           OUT VARCHAR2,
                                pcustomer_trx_id  IN NUMBER,
                                pmail_from        IN VARCHAR2,
                                pmail_to          IN VARCHAR2,
                                pmail_to1         IN VARCHAR2)
IS
BEGIN
   send_mail_fact(pcustomer_trx_id, pmail_from, pmail_to, pmail_to1);
END send_mail_fact_call;


/*=========================================================================+
| Public Procedure                                                         |
|    send_mail_fact_cae_multiorg                                           |
|                                                                          |
| Descripcion                                                              |
|    Procedimiento que Manda Mail con Factura luego de actualizar cae      |
+=========================================================================*/
PROCEDURE send_mail_fact_cae_multiorg (errbuf     OUT VARCHAR2,
                                       retcode    OUT VARCHAR2)
IS
  --v_request_id NUMBER;
  v_org_id NUMBER;
  --v_result BOOLEAN;
  v_mail_from VARCHAR2(500);
  v_mail_to VARCHAR2(500);
  v_trx_number VARCHAR2(100);
  v_type VARCHAR2(20);
  v_set_of_book_id NUMBER(15);
  v_compania VARCHAR2(100);
  v_type_layout VARCHAR2(150);
  v_party_name VARCHAR2(1000);
  v_logo_file VARCHAR2(500);
  vrequestid NUMBER(20);
  vflag1 BOOLEAN;
  vflag2 BOOLEAN;
  vreqphase VARCHAR2(50);
  vreqstatus VARCHAR2(50);
  vreqdevphase VARCHAR2(50);
  vreqdevstatus VARCHAR2(50);
  vreqmessage VARCHAR2(50);
  v_error VARCHAR2(50);

  v_type2 VARCHAR2(50);
  v_name2 VARCHAR2(250);

  CURSOR c_pend
    IS
      -- tabla XX_AR_FE_TRX_MAIL se carga con un trigger sobre la tabla XX_AR_FE_TRX al momento de actualizar el cae en los comprobantes
      SELECT CUSTOMER_TRX_ID
      FROM   BOLINF.XX_AR_FE_TRX_MAIL
      WHERE  Nvl(ENVIADO,'X') = 'X';

BEGIN
  DBMS_SESSION.set_sql_trace (TRUE);                             --remover
  xx_debug_pk.force_on (p_output            => 'CONC_LOG',
                            p_level             => 1,
                            p_directory         => NULL,
                            p_file              => NULL,
                            p_other_statement   => NULL,
                            p_message_length    => 4000);

  xx_debug_pk.debug ('Proceso xx_ar_facturas_por_mail_pk.send_mail_fact_cae_multiorg +++ ', 1);

--xx_debug_pk.DEBUG ('MSG - Previo al for', 1);
  FOR r_pend IN c_pend() LOOP

    BEGIN
        SELECT  CT.TYPE,
                CT.NAME --FC FRAC
        INTO    v_type2,
                v_name2
        FROM    RA_CUSTOMER_TRX_ALL C,
                RA_CUST_TRX_TYPES_ALL CT,
                BOLINF.XX_AR_FE_TRX_MAIL M
        WHERE   C.CUST_TRX_TYPE_ID=CT.CUST_TRX_TYPE_ID
                AND M.CUSTOMER_TRX_ID=C.CUSTOMER_TRX_ID
                AND M.CUSTOMER_TRX_ID=r_pend.customer_trx_id;
    EXCEPTION
        WHEN OTHERS THEN
          v_type2:='x';
          v_name2:='x';
    END;
--xx_debug_pk.DEBUG ('MSG - Procesando CUSTOMER_TRX_ID: '||r_pend.customer_trx_id||'  '||v_name2, 1);

    IF v_name2='FC FRAC' THEN
--xx_debug_pk.DEBUG ('MSG - En el FOR r_pend.customer_trx_id: '||r_pend.customer_trx_id, 1);
        -- seteo la organizacion segun el comprobante a enviar
        SELECT org_id
        INTO v_org_id
        FROM ra_customer_trx_all
        WHERE customer_trx_id = r_pend.customer_trx_id;
        fnd_request.set_org_id(v_org_id);

--xx_debug_pk.DEBUG ('MSG - Previo query TRX_NUMBER', 1);
        SELECT  C.TRX_NUMBER,
                CT.TYPE,
                C.SET_OF_BOOKS_ID,
                Decode(CT.attribute11, NULL, 'XXARXNDX', 'XXARXNDC','XXARXNDX', 'XXARXNPR','XXARXNPX', 'XXARCAEA','XXARXNARSA','XXARFMEX','XXARFMEXX'),
                LTrim(RTrim(hzp.party_name))
        INTO    v_trx_number,
                v_type,
                v_set_of_book_id,
                v_type_layout,
                v_party_name
        FROM    RA_CUSTOMER_TRX_ALL C,
                RA_CUST_TRX_TYPES_ALL CT,
                hz_cust_accounts hca,
                hz_cust_acct_sites_all hcas,
                hz_cust_site_uses_all hcsu,
                hz_locations hzl,
                hz_parties hzp,
                hz_party_sites hzps
        WHERE   C.CUST_TRX_TYPE_ID = CT.CUST_TRX_TYPE_ID
                AND c.bill_to_site_use_id = hcsu.site_use_id
                AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
                AND hcas.cust_account_id = hca.cust_account_id
                AND hca.party_id = hzp.party_id
                AND hcas.party_site_id = hzps.party_site_id
                AND hzps.location_id = hzl.location_id
                AND C.CUSTOMER_TRX_ID = r_pend.customer_trx_id;
--xx_debug_pk.DEBUG ('MSG - TRX_NUMBER: '||v_trx_number, 1);

        -- mail de origen, se toma del usuario que creo el comprobante
        BEGIN
          SELECT nvl(substr(u.email_address,1,100),'consultas@vicentin.com.ar')
          INTO   v_mail_from
          FROM   fnd_user u
                ,ra_customer_trx_all t
          WHERE t.customer_trx_id=r_pend.customer_trx_id
                AND u.user_id=t.created_by;
        EXCEPTION
          WHEN OTHERS THEN v_mail_from:='consultas@vicentin.com.ar';
        END;
        -- mail destino
        v_mail_to:='elovisa@vicentin.com.ar';
--xx_debug_pk.DEBUG ('MSG - V_MAIL_FROM: '||v_mail_from, 1);
--xx_debug_pk.DEBUG ('MSG - V_MAIL_TO: '||v_mail_to, 1);

        BEGIN
          SELECT fnd_profile.value('XX_PO_LOGO_PATH') || XX_Logo_Filename
          INTO  v_logo_file
          FROM  hr_organization_information hoi, hr_organization_informatio_dfv hoid
          WHERE hoi.ROWID = hoid.row_id
                AND attribute_category = 'Operating Unit Information'
                AND organization_id = v_org_id;
        EXCEPTION
            WHEN others THEN v_logo_file := NULL;
        END;
--xx_debug_pk.DEBUG ('MSG - v_logo_file: '||v_logo_file, 1);

        BEGIN
          SELECT  Upper(NAME)
          INTO    v_compania
          FROM    gl_ledgers g
          WHERE   g.ledger_id = v_set_of_book_id;
        EXCEPTION
            WHEN others THEN v_compania:=' ';
        END;
--xx_debug_pk.DEBUG ('MSG - v_compania: '||v_logo_file, 1);


        vflag1 := fnd_request.add_layout('XBOL',v_type_layout,'es','AR','PDF');
        IF (vflag1) THEN
          fnd_file.put_line(fnd_file.LOG, 'The layout has been submitted');
        ELSE
          fnd_file.put_line(fnd_file.LOG, 'The layout has not been submitted');
        END IF;
--xx_debug_pk.DEBUG ('MSG - vflag1', 1);

        vrequestid := fnd_request.submit_request('XBOL',v_type_layout,'','',FALSE,'','',v_type,'',v_trx_number,v_trx_number,v_set_of_book_id,1,v_logo_file,NULL,Chr(0));
        COMMIT;
--xx_debug_pk.DEBUG ('MSG - vrequestid: '||vrequestid, 1);

        IF vrequestid = 0 THEN
          fnd_file.put_line(fnd_file.LOG,'Request Not Submitted due to "' || fnd_message.get ||'".');
        ELSE
          fnd_file.put_line(fnd_file.LOG,'The Concurrent Request Id is: ' || vrequestid);
        END IF;
--xx_debug_pk.DEBUG ('MSG - fnd_file.put_line', 1);

        vflag2 := fnd_concurrent.wait_for_request(request_id => vrequestid,interval => 10,phase => vreqphase,status => vreqstatus,dev_phase => vreqdevphase,dev_status => vreqdevstatus,MESSAGE => vreqmessage);
        COMMIT;
--xx_debug_pk.DEBUG ('MSG - vflag2', 1);

        -- Check for the report completion
        IF (vreqdevphase = 'COMPLETE' AND vreqdevstatus = 'NORMAL') THEN
          BEGIN
            bolinf.XX_MAIL_PKG.SET_MAILSERVER ('localhost',25);
            bolinf.XX_MAIL_PKG.ADD_ATTACHMENT( 'DIR_OUT',v_type_layout || '_' || vrequestid || '_1.' || 'PDF','application/pdf',v_trx_number ||'.pdf');
            bolinf.XX_MAIL_PKG.SEND( mailto => v_mail_to
                                   , subject => v_compania ||'  -  '||v_party_name||' - '|| v_trx_number ||'  '|| v_error
                                   , message => 'Se adjunta el comprobante: <b>' || v_trx_number ||'.pdf</b>'
                                   , mailfrom => v_mail_from
                                   , mimetype => 'text/html'
                                   , priority => 1 );
          END;
        END IF;
--xx_debug_pk.DEBUG ('MSG - luego del envio de mail', 1);

        UPDATE BOLINF.XX_AR_FE_TRX_MAIL
        SET    ENVIADO='S'
              ,TRX_NUMBER=v_trx_number
              ,MAIL_FROM=v_mail_from
              ,MAIL_TO=v_mail_to
              ,LAST_UPDATED_BY=fnd_profile.value('USER_ID')
              ,LAST_UPDATE_DATE=SYSDATE
              ,ORG_ID=v_org_id
        WHERE  CUSTOMER_TRX_ID=r_pend.customer_trx_id;
        COMMIT;
        xx_debug_pk.DEBUG ('MSG - xx_ar_facturas_por_mail_pk.send_mail_fact_cae_multiorg CUSTOMER_TRX_ID: '||r_pend.customer_trx_id||' fue enviado', 1);

    ELSE
        UPDATE BOLINF.XX_AR_FE_TRX_MAIL
        SET    ENVIADO='N'
              ,LAST_UPDATED_BY=fnd_profile.value('USER_ID')
              ,LAST_UPDATE_DATE=SYSDATE
        WHERE  CUSTOMER_TRX_ID=r_pend.customer_trx_id;
        COMMIT;
        xx_debug_pk.DEBUG ('MSG - xx_ar_facturas_por_mail_pk.send_mail_fact_cae_multiorg CUSTOMER_TRX_ID: '||r_pend.customer_trx_id||' no sera enviado', 1);

    END IF;

  END LOOP;
  xx_debug_pk.debug ('Proceso xx_ar_facturas_por_mail_pk.send_mail_fact_cae_multiorg - ', 1);

END send_mail_fact_cae_multiorg;


-- 03/12/2018 Env?automatico de facturas, basado en los registros de la tabla XX_AR_COMP_MAIL_ALL con el campo ENVIAR_AUTOMATICO='Y',
--            los registros se cargan llamando a xx_ar_facturas_por_mail_pk.cargar_tabla_comp_cae desde un trigger en la tabla "XX_AR_FE_TRX" (cae)
/*=========================================================================+
| Public Procedure                                                         |
|    send_mail_fact_cae_auto                                               |
|                                                                          |
| Descripcion                                                              |
|    Procedimiento que Manda Mail con Factura luego de actualizar cae      |
+=========================================================================*/
PROCEDURE send_mail_fact_cae_auto (errbuf     OUT VARCHAR2,
                                   retcode    OUT VARCHAR2)
IS
  v_mail_from VARCHAR2(500);
  v_mail_to VARCHAR2(500);
  v_trx_number VARCHAR2(100);
  v_type VARCHAR2(20);
  v_set_of_book_id NUMBER(15);
  v_compania VARCHAR2(100);
  v_type_layout VARCHAR2(150);
  v_logo_file VARCHAR2(500);
  vrequestid NUMBER(20);
  vflag1 BOOLEAN;
  vflag2 BOOLEAN;
  vreqphase VARCHAR2(50);
  vreqstatus VARCHAR2(50);
  vreqdevphase VARCHAR2(50);
  vreqdevstatus VARCHAR2(50);
  vreqmessage VARCHAR2(50);
  v_error VARCHAR2(50);

  v_type2 VARCHAR2(50);
  v_name2 VARCHAR2(250);

  CURSOR c_pend
    IS
      -- tabla XX_AR_FE_TRX_MAIL se carga con un trigger sobre la tabla XX_AR_FE_TRX al momento de actualizar el cae en los comprobantes
      SELECT M.ID,
             M.CUSTOMER_TRX_ID,
             M.ORG_ID,
             M.CUSTOMER_NAME,
             M.TRX_NUMBER,
             M.TIPO,
             M.EMAIL_ADDRESS,
             M.MAIL_FROM,
             M.SUBJECT,
             M.TEXTO
      FROM   XX_AR_COMP_MAIL_ALL M,
             RA_CUSTOMER_TRX_ALL T
      WHERE  Nvl(M.enviar_automatico,'x')='Y'
             AND M.fecha_enviado IS NULL
             AND M.CUSTOMER_TRX_ID=T.CUSTOMER_TRX_ID
             AND T.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
             AND T.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
      ORDER BY M.trx_date, M.trx_number;

BEGIN
  --DBMS_SESSION.set_sql_trace (TRUE);                             --remover
  xx_debug_pk.force_on (p_output            => 'CONC_LOG',
                        p_level             => 1,
                        p_directory         => NULL,
                        p_file              => NULL,
                        p_other_statement   => NULL,
                        p_message_length    => 4000);
  xx_debug_pk.debug ('Proceso xx_ar_facturas_por_mail_pk.send_mail_fact_cae_auto +++ ', 1);

  FOR r_pend IN c_pend() LOOP
    xx_debug_pk.DEBUG ('MSG - Procesando comprobante: TRX_NUMBER: '||r_pend.TRX_NUMBER||'  CUSTOMER_TRX_ID: '||r_pend.customer_trx_id, 1);
    BEGIN
        SELECT  CT.TYPE, -- INV
                CT.NAME  --FC FRAC
        INTO    v_type2,
                v_name2
        FROM    RA_CUSTOMER_TRX_ALL C,
                RA_CUST_TRX_TYPES_ALL CT,
                BOLINF.XX_AR_COMP_MAIL_ALL M  --BOLINF.XX_AR_FE_TRX_MAIL M
        WHERE   C.CUST_TRX_TYPE_ID=CT.CUST_TRX_TYPE_ID
                AND M.CUSTOMER_TRX_ID=C.CUSTOMER_TRX_ID
                AND M.CUSTOMER_TRX_ID=r_pend.customer_trx_id;
    EXCEPTION
        WHEN OTHERS THEN
            v_type2:='x';
            v_name2:='x';
    END;
--xx_debug_pk.DEBUG ('MSG - Procesando comprobante: TRX_NUMBER: '||r_pend.TRX_NUMBER||'  CUSTOMER_TRX_ID: '||r_pend.customer_trx_id||'  '||v_name2, 1);

    -- seteo la organizacion segun el comprobante a enviar
    fnd_request.set_org_id(r_pend.org_id);

--xx_debug_pk.DEBUG ('MSG - Previo query TRX_NUMBER', 1);
    SELECT  C.TRX_NUMBER,
            CT.TYPE,
            C.SET_OF_BOOKS_ID,
            Decode(CT.attribute11, NULL, 'XXARXNDX', 'XXARXNDC','XXARXNDX', 'XXARXNPR','XXARXNPX', 'XXARCAEA','XXARXNARSA', 'XXARFMEX','XXARFMEXX')
            --LTrim(RTrim(hzp.party_name))
    INTO    v_trx_number,
            v_type,
            v_set_of_book_id,
            v_type_layout
            --v_party_name
    FROM    RA_CUSTOMER_TRX_ALL C,
            RA_CUST_TRX_TYPES_ALL CT
            --hz_cust_accounts hca,
            --hz_cust_acct_sites_all hcas,
            --hz_cust_site_uses_all hcsu,
            --hz_locations hzl,
            --hz_parties hzp,
            --hz_party_sites hzps
    WHERE   C.CUST_TRX_TYPE_ID = CT.CUST_TRX_TYPE_ID
            --AND c.bill_to_site_use_id = hcsu.site_use_id
            --AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
            --AND hcas.cust_account_id = hca.cust_account_id
            --AND hca.party_id = hzp.party_id
            --AND hcas.party_site_id = hzps.party_site_id
            --AND hzps.location_id = hzl.location_id
            AND C.CUSTOMER_TRX_ID = r_pend.customer_trx_id;
--xx_debug_pk.DEBUG ('MSG - TRX_NUMBER: '||v_trx_number, 1);


    BEGIN
          SELECT fnd_profile.value('XX_PO_LOGO_PATH') || XX_Logo_Filename
          INTO  v_logo_file
          FROM  hr_organization_information hoi, hr_organization_informatio_dfv hoid
          WHERE hoi.ROWID = hoid.row_id
                AND attribute_category = 'Operating Unit Information'
                AND organization_id = r_pend.org_id; --v_org_id;
    EXCEPTION
          WHEN others THEN v_logo_file := NULL;
    END;
--xx_debug_pk.DEBUG ('MSG - v_logo_file: '||v_logo_file, 1);

    BEGIN
          SELECT  Upper(NAME)
          INTO    v_compania
          FROM    gl_ledgers g
          WHERE   g.ledger_id = v_set_of_book_id;
    EXCEPTION
            WHEN others THEN v_compania:=' ';
    END;
--xx_debug_pk.DEBUG ('MSG - v_compania: '||v_logo_file, 1);

    vflag1 := fnd_request.add_layout('XBOL',v_type_layout,'es','AR','PDF');
    IF (vflag1) THEN
          fnd_file.put_line(fnd_file.LOG, 'The layout has been submitted');
    ELSE
          fnd_file.put_line(fnd_file.LOG, 'The layout has not been submitted');
    END IF;
--xx_debug_pk.DEBUG ('MSG - vflag1', 1);




    --vrequestid := fnd_request.submit_request('XBOL',v_type_layout,'','',FALSE,'','',v_type,'',v_trx_number,v_trx_number,v_set_of_book_id,1,v_logo_file,NULL,Chr(0));                       -- 25/06/2019 Cambio la forma de fijar ORG_ID porque cuando se hace el env?masivo desde otra organizacion mo_global.get_current_org_id no trae el valor correcto para org_id en el report
    vrequestid := fnd_request.submit_request('XBOL',v_type_layout,'','',FALSE,'','',v_type,'',v_trx_number,v_trx_number,v_set_of_book_id,1,v_logo_file,'','',r_pend.org_id,NULL,Chr(0));
    COMMIT;
--xx_debug_pk.DEBUG ('MSG - vrequestid: '||vrequestid, 1);

    IF vrequestid = 0 THEN
          fnd_file.put_line(fnd_file.LOG,'Request Not Submitted due to "' || fnd_message.get ||'".');
    ELSE
          fnd_file.put_line(fnd_file.LOG,'The Concurrent Request Id is: ' || vrequestid);
    END IF;
--xx_debug_pk.DEBUG ('MSG - fnd_file.put_line', 1);

    vflag2 := fnd_concurrent.wait_for_request(request_id => vrequestid,interval => 10,phase => vreqphase,status => vreqstatus,dev_phase => vreqdevphase,dev_status => vreqdevstatus,MESSAGE => vreqmessage);
    COMMIT;
--xx_debug_pk.DEBUG ('MSG - vflag2', 1);

    -- Check for the report completion
    IF (vreqdevphase = 'COMPLETE' AND vreqdevstatus = 'NORMAL') THEN
          BEGIN
            bolinf.XX_MAIL_PKG.SET_MAILSERVER ('localhost',25);
            bolinf.XX_MAIL_PKG.ADD_ATTACHMENT( 'DIR_OUT',v_type_layout || '_' || vrequestid || '_1.' || 'PDF','application/pdf',v_trx_number ||'.pdf');
            bolinf.XX_MAIL_PKG.SEND( mailto => r_pend.email_address             -- v_mail_to
                                   , subject => r_pend.subject                  --v_compania ||'  -  '||v_party_name||' - '|| v_trx_number ||'  '|| v_error
                                   , message => 'Se adjunta archivo correspondiente al comprobante: <b>' || v_trx_number ||'</b>'
                                   , mailfrom => r_pend.mail_from               --v_mail_from
                                   , mimetype => 'text/html'
                                   , priority => 1 );
          END;
    END IF;
--xx_debug_pk.DEBUG ('MSG - luego del envio de mail', 1);

    UPDATE  BOLINF.XX_AR_COMP_MAIL_ALL
    SET     FECHA_ENVIADO=SYSDATE
           ,LAST_UPDATED_BY=fnd_profile.value('USER_ID')
           ,LAST_UPDATE_DATE=SYSDATE
    WHERE   ID=r_pend.id;
    COMMIT;
    xx_debug_pk.DEBUG ('MSG - xx_ar_facturas_por_mail_pk.send_mail_fact_cae_auto CUSTOMER_TRX_ID: '||r_pend.customer_trx_id||' fue enviado', 1);


  END LOOP;
  xx_debug_pk.debug ('Proceso xx_ar_facturas_por_mail_pk.send_mail_fact_cae_auto - ', 1);

END send_mail_fact_cae_auto;


/*=========================================================================*
| Public procedure                                                         |
|    cargar_tabla_comprobantes                                             |
|                                                                          |
| Description                                                              |
|                                                                          |
+=========================================================================*/
PROCEDURE cargar_tabla_comprobantes (p_fecha_desde      IN  VARCHAR2,
                                     p_fecha_hasta      IN  VARCHAR2,
                                     p_comprobante_like IN  VARCHAR2)
IS
  v_errmsg          VARCHAR2(2000);
  v_mail_from       VARCHAR2(100);
  v_compania        VARCHAR2(100);

  CURSOR c_dev(p_fecha_desde DATE, p_fecha_hasta DATE, p_comprobante_like VARCHAR2) IS
-- clientes que tienen cargado el correo con las tablas de R11
  SELECT
     f.bill_to_customer_id
    ,f.org_id
    ,cust.CUST_ACCOUNT_ID
    ,cust.ORIG_SYSTEM_REFERENCE
    ,SubStr(party.party_name,1,99) party_name
    ,cas.cust_acct_site_id
    ,CSU.SITE_USE_ID
    ,CSU.LOCATION
    ,F.CUSTOMER_TRX_ID
    ,F.TRX_NUMBER
    ,Trunc(F.TRX_DATE) TRX_DATE
    ,TY.NAME TIPO
    ,TY.DESCRIPTION DESC_TIPO
    ,SubStr(REPLACE(CONT.EMAIL_ADDRESS||Decode(Nvl(r.source_number,'x'),'x','',','||r.source_number),' ','') ,1 , 100)  EMAIL_ADDRESS
    --,CONT.EMAIL_ADDRESS||Decode(Nvl(r.source_number,'x'),'x','',','||r.source_number) EMAIL_ADDRESS
  FROM  RA_CUSTOMER_TRX F left OUTER JOIN ra_salesreps_all s ON f.primary_salesrep_id=s.salesrep_id left OUTER JOIN jtf_rs_defresources_v r ON s.resource_id=r.resource_id
       ,RA_CUST_TRX_TYPES TY
       ,hz_parties party
       ,hz_cust_accounts cust
       ,hz_cust_acct_sites cas
       ,hz_cust_site_uses csu
       ,hz_party_sites p_site
       ,hz_contact_points cont
  WHERE 1=1
--        AND TRUNC(F.TRX_DATE)>=Trunc(P_FECHA_DESDE)
--	      AND TRUNC(F.TRX_DATE)<=Trunc(P_FECHA_HASTA)
        AND (F.TRX_DATE)>=TO_DATE( TO_CHAR( Nvl(P_FECHA_DESDE, F.TRX_DATE), 'dd/mm/yyyy')||' 00:00:00', 'dd/mm/yyyy hh24:mi:ss')
        AND (F.TRX_DATE)<=TO_DATE( TO_CHAR( Nvl(P_FECHA_HASTA, F.TRX_DATE), 'dd/mm/yyyy')||' 23:59:59', 'dd/mm/yyyy hh24:mi:ss')
        AND F.TRX_NUMBER LIKE Nvl(p_comprobante_like,F.TRX_NUMBER)||'%'
        AND F.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
        AND F.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
        AND cust.party_id = party.party_id
        AND CUST.cust_account_id = CAS.cust_account_id
        AND CAS.party_site_id = P_SITE.party_site_id
        AND CAS.cust_acct_site_id = CSU.cust_acct_site_id
        AND CSU.site_use_code = 'BILL_TO'
        AND CSU.site_use_id=f.bill_to_site_use_id
        AND CONT.owner_table_name = 'HZ_PARTY_SITES'
        AND P_SITE.party_site_id=CONT.owner_table_id
        AND nvl(CONT.primary_flag,'N')='Y'
        AND nvl(CONT.CONTact_point_type,'x')='EMAIL'
        AND nvl(CONT.CONTact_point_purpose,'x')='COMP_MAIL'
        AND CONT.EMAIL_ADDRESS IS NOT NULL
        AND F.CUSTOMER_TRX_ID NOT IN (SELECT CUSTOMER_TRX_ID FROM BOLINF.XX_AR_COMP_MAIL_ALL)
        AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
        --AND Nvl(TY.attribute13,'N')='Y'                      --que el tipo de comprobante tenga la marca para ser enviado por mail
        AND (Nvl(TY.attribute13,'N')='SMSI' OR Nvl(TY.attribute13,'N')='SMNI')  -- 14/08/2018 Cambio los valores S/N por otros 4 que permiten manejar el envio de mail y la impresion automatica -- que el tipo de comprobante tenga la marca para ser enviado por mail
        AND Nvl(cas.customer_category_code,'x') <> 'VINOS'   -- los comprobantes de vinos se enviaran al vendedor, en consecuencia se verifica el correo del vendedor y no del cliente
        AND Nvl(cas.customer_category_code,'x') <> 'HIDROFILO'-- los comprobantes de HIDROFILO (Buyanor), el mail no se toma de la cuenta del cliente sino del deposito desde donde se envia la mercaderia
  UNION ALL
-- clientes que tienen cargado el correo con las tablas de R12
  SELECT
     f.bill_to_customer_id
    ,f.org_id
    ,hca.cust_account_id
    ,hca.orig_system_reference
    ,SubStr(hzp.party_name,1,99) party_name
    --,hzp.party_name
    ,hcas.cust_acct_site_id
    ,hcsu.site_use_id
    ,hcsu.location
    ,f.customer_trx_id
    ,f.trx_number
    ,Trunc(f.trx_date) trx_date
    ,ty.name tipo
    ,ty.description desc_tipo
    ,SubStr(REPLACE(hzps.mailstop,' ','') ,1 , 100)  EMAIL_ADDRESS
--    ,hzps.mailstop email_address
from
         ra_customer_trx_partial_v f,
         RA_CUST_TRX_TYPES TY,
         -- cuenta de correo para el envio de facturas
         hz_cust_account_roles hcar,
         hz_parties hzp,
         hz_party_sites hzps,
         --datos del cliente
         hz_cust_accounts hca,
         hz_cust_acct_sites hcas,
         hz_cust_site_uses hcsu
 where 1=1
--        AND TRUNC(F.TRX_DATE)>=Trunc(P_FECHA_DESDE)
--        AND TRUNC(F.TRX_DATE)<=Trunc(P_FECHA_HASTA)
        AND (F.TRX_DATE)>=TO_DATE( TO_CHAR( Nvl(P_FECHA_DESDE, F.TRX_DATE), 'dd/mm/yyyy')||' 00:00:00', 'dd/mm/yyyy hh24:mi:ss')
        AND (F.TRX_DATE)<=TO_DATE( TO_CHAR( Nvl(P_FECHA_HASTA, F.TRX_DATE), 'dd/mm/yyyy')||' 23:59:59', 'dd/mm/yyyy hh24:mi:ss')
        AND F.TRX_NUMBER LIKE Nvl(p_comprobante_like,F.TRX_NUMBER)||'%'
        AND F.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
        AND F.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
        AND F.CUSTOMER_TRX_ID NOT IN (SELECT CUSTOMER_TRX_ID FROM BOLINF.XX_AR_COMP_MAIL_ALL)
        AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
        --AND Nvl(TY.attribute13,'N')='Y'                      --que el tipo de comprobante tenga la marca para ser enviado por mail
        AND (Nvl(TY.attribute13,'N')='SMSI' OR Nvl(TY.attribute13,'N')='SMNI')  -- 14/08/2018 Cambio los valores S/N por otros 4 que permiten manejar el envio de mail y la impresion automatica -- que el tipo de comprobante tenga la marca para ser enviado por mail
        -- cuenta de correo para el envio de facturas
        and f.raa_bill_to_address_id = hcar.cust_acct_site_id
        and hcar.party_id = hzp.party_id
        and substr(hzp.party_name,1,7) = 'FACTURA'
        and hzps.mailstop is not null
        and hzp.party_id = hzps.party_id
        -- datos del cliente
        and f.bill_to_site_use_id = hcsu.site_use_id
        and hcsu.cust_acct_site_id = hcas.cust_acct_site_id
        and hcas.cust_account_id = hca.cust_account_id
        and Nvl(hcas.customer_category_code,'x') <> 'VINOS'   -- los comprobantes de vinos se enviaran al vendedor
        and Nvl(hcas.customer_category_code,'x') <> 'HIDROFILO'-- los comprobantes de HIDROFILO (Buyanor), el mail no se toma de la cuenta del cliente sino del deposito desde donde se envia la mercaderia
  UNION ALL
-- comprobantes de clientes VINOS, el mail no es destinado al cliente sino al vendedor asignado al mismo
  SELECT
     f.bill_to_customer_id
    ,f.org_id
    ,cust.CUST_ACCOUNT_ID
    ,cust.ORIG_SYSTEM_REFERENCE
    ,SubStr(party.party_name,1,99) party_name
    --,party.party_name
    ,cas.cust_acct_site_id
    ,CSU.SITE_USE_ID
    ,CSU.LOCATION
    ,F.CUSTOMER_TRX_ID
    ,F.TRX_NUMBER
    ,Trunc(F.TRX_DATE) TRX_DATE
    ,TY.NAME TIPO
    ,TY.DESCRIPTION DESC_TIPO
    ,SubStr(REPLACE(r.attribute11,' ','') ,1 , 100)  EMAIL_ADDRESS
    --,r.attribute11 EMAIL_ADDRESS
  FROM  RA_CUSTOMER_TRX F
       ,ra_salesreps_all s
       ,bolinf.jtf_rs_defresources_v r
       ,RA_CUST_TRX_TYPES TY
       ,hz_parties party
       ,hz_cust_accounts cust
       ,hz_cust_acct_sites cas
       ,hz_cust_site_uses csu
       ,hz_party_sites p_site
  WHERE 1=1
--        AND TRUNC(F.TRX_DATE)>=Trunc(P_FECHA_DESDE)
--        AND TRUNC(F.TRX_DATE)<=Trunc(P_FECHA_HASTA)
        AND (F.TRX_DATE)>=TO_DATE( TO_CHAR( Nvl(P_FECHA_DESDE, F.TRX_DATE), 'dd/mm/yyyy')||' 00:00:00', 'dd/mm/yyyy hh24:mi:ss')
        AND (F.TRX_DATE)<=TO_DATE( TO_CHAR( Nvl(P_FECHA_HASTA, F.TRX_DATE), 'dd/mm/yyyy')||' 23:59:59', 'dd/mm/yyyy hh24:mi:ss')
        AND F.TRX_NUMBER LIKE Nvl(p_comprobante_like,F.TRX_NUMBER)||'%'
        AND F.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
        AND F.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
        AND cust.party_id = party.party_id
        AND CUST.cust_account_id = CAS.cust_account_id
        AND CAS.party_site_id = P_SITE.party_site_id
        AND CAS.cust_acct_site_id = CSU.cust_acct_site_id
        AND CSU.site_use_code = 'BILL_TO'
        AND CSU.site_use_id=f.bill_to_site_use_id
        AND F.CUSTOMER_TRX_ID NOT IN (SELECT CUSTOMER_TRX_ID FROM BOLINF.XX_AR_COMP_MAIL_ALL)
        AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
        --AND Nvl(TY.attribute13,'N')='Y'                      --que el tipo de comprobante tenga la marca para ser enviado por mail
        AND (Nvl(TY.attribute13,'N')='SMSI' OR Nvl(TY.attribute13,'N')='SMNI')  -- 14/08/2018 Cambio los valores S/N por otros 4 que permiten manejar el envio de mail y la impresion automatica -- que el tipo de comprobante tenga la marca para ser enviado por mail
        AND Nvl(cas.customer_category_code,'x') = 'VINOS'   -- los comprobantes de vinos se enviaran al vendedor
        AND f.primary_salesrep_id=s.salesrep_id
        AND s.resource_id=r.resource_id
        AND r.attribute11 is not NULL
  UNION ALL
-- comprobantes de clientes VINOS, el mail no es destinado al cliente sino al vendedor asignado al mismo
-- se agrega este select para que: si el VENDEDOR no tiene mail se envie el comprobante de VINOS al cliente
  SELECT
     f.bill_to_customer_id
    ,f.org_id
    ,cust.CUST_ACCOUNT_ID
    ,cust.ORIG_SYSTEM_REFERENCE
    ,SubStr(hzp.party_name,1,99) party_name
    --,hzp.party_name
    ,cas.cust_acct_site_id
    ,CSU.SITE_USE_ID
    ,CSU.LOCATION
    ,F.CUSTOMER_TRX_ID
    ,F.TRX_NUMBER
    ,Trunc(F.TRX_DATE) TRX_DATE
    ,TY.NAME TIPO
    ,TY.DESCRIPTION DESC_TIPO
    ,SubStr(REPLACE(hzps.mailstop,' ','') ,1 , 100)  EMAIL_ADDRESS
  FROM
        ra_customer_trx_partial_v f
       ,ra_salesreps_all s
       ,bolinf.jtf_rs_defresources_v r
       ,RA_CUST_TRX_TYPES TY
       -- cuenta de correo para el envio de facturas
       ,hz_parties hzp
       ,hz_party_sites hzps
       ,hz_cust_account_roles hcar
       --
       ,hz_cust_accounts cust
       ,hz_cust_acct_sites cas
       ,hz_cust_site_uses csu
       ,hz_party_sites p_site
  WHERE 1=1
        AND (F.TRX_DATE)>= TO_DATE( TO_CHAR( Nvl(P_FECHA_DESDE, F.TRX_DATE), 'dd/mm/yyyy')||' 00:00:00', 'dd/mm/yyyy hh24:mi:ss')
        AND (F.TRX_DATE)<= TO_DATE( TO_CHAR( Nvl(P_FECHA_HASTA, F.TRX_DATE), 'dd/mm/yyyy')||' 23:59:59', 'dd/mm/yyyy hh24:mi:ss')
        AND F.TRX_NUMBER LIKE Nvl(p_comprobante_like,F.TRX_NUMBER)||'%'
        AND F.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
        AND F.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
        AND CUST.cust_account_id = CAS.cust_account_id
        AND CAS.party_site_id = P_SITE.party_site_id
        AND CAS.cust_acct_site_id = CSU.cust_acct_site_id
        AND CSU.site_use_code = 'BILL_TO'
        AND CSU.site_use_id=f.bill_to_site_use_id
        AND F.CUSTOMER_TRX_ID NOT IN (SELECT CUSTOMER_TRX_ID FROM BOLINF.XX_AR_COMP_MAIL_ALL)
        AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
        --AND Nvl(TY.attribute13,'N')='Y'                     -- que el tipo de comprobante tenga la marca para ser enviado por mail
        AND (Nvl(TY.attribute13,'N')='SMSI' OR Nvl(TY.attribute13,'N')='SMNI')  -- 14/08/2018 Cambio los valores S/N por otros 4 que permiten manejar el envio de mail y la impresion automatica -- que el tipo de comprobante tenga la marca para ser enviado por mail
        AND Nvl(cas.customer_category_code,'x') = 'VINOS'   -- los comprobantes de vinos se enviaran al vendedor
        AND s.resource_id=r.resource_id
        AND f.primary_salesrep_id=s.salesrep_id
        AND r.attribute11 is NULL                           -- los comprobantes de VINOS cuyo vendedor no tiene mail se envian al cliente, si este tiene mail
        -- cuenta de correo para el envio de facturas
        and f.raa_bill_to_address_id = hcar.cust_acct_site_id
        and hcar.party_id = hzp.party_id
        and substr(hzp.party_name,1,7) = 'FACTURA'
        and hzps.mailstop is not null
        and hzp.party_id = hzps.party_id
  UNION ALL
-- comprobantes de clientes HIDROFILO (Buyanor), el mail no se toma de la cuenta del cliente sino del deposito desde donde se envia la mercaderia
  SELECT
     f.bill_to_customer_id
    ,f.org_id
    ,cust.CUST_ACCOUNT_ID
    ,cust.ORIG_SYSTEM_REFERENCE
    ,SubStr(party.party_name,1,99) party_name
    --,party.party_name
    ,cas.cust_acct_site_id
    ,CSU.SITE_USE_ID
    ,CSU.LOCATION
    ,F.CUSTOMER_TRX_ID
    ,F.TRX_NUMBER
    ,Trunc(F.TRX_DATE) TRX_DATE
    ,TY.NAME TIPO
    ,TY.DESCRIPTION DESC_TIPO
    ,SubStr(REPLACE(dep.attribute5,' ','') ,1 , 100)  EMAIL_ADDRESS
    --,dep.attribute5 EMAIL_ADDRESS
  FROM  RA_CUSTOMER_TRX F
       ,RA_CUST_TRX_TYPES TY
       ,hz_parties party
       ,hz_cust_accounts cust
       ,hz_cust_acct_sites cas
       ,hz_cust_site_uses csu
       ,hz_party_sites p_site
       ,hr_all_organization_units dep
  WHERE 1=1
        --AND TRUNC(F.TRX_DATE)>=Trunc(P_FECHA_DESDE)
        --AND TRUNC(F.TRX_DATE)<=Trunc(P_FECHA_HASTA)
        AND (F.TRX_DATE)>=TO_DATE( TO_CHAR( Nvl(P_FECHA_DESDE, F.TRX_DATE), 'dd/mm/yyyy')||' 00:00:00', 'dd/mm/yyyy hh24:mi:ss')
        AND (F.TRX_DATE)<=TO_DATE( TO_CHAR( Nvl(P_FECHA_HASTA, F.TRX_DATE), 'dd/mm/yyyy')||' 23:59:59', 'dd/mm/yyyy hh24:mi:ss')
        AND F.TRX_NUMBER LIKE Nvl(p_comprobante_like,F.TRX_NUMBER)||'%'
        AND F.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
        AND F.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
        AND cust.party_id = party.party_id
        AND CUST.cust_account_id = CAS.cust_account_id
        AND CAS.party_site_id = P_SITE.party_site_id
        AND CAS.cust_acct_site_id = CSU.cust_acct_site_id
        AND CSU.site_use_code = 'BILL_TO'
        AND CSU.site_use_id=f.bill_to_site_use_id
        AND F.CUSTOMER_TRX_ID NOT IN (SELECT CUSTOMER_TRX_ID FROM BOLINF.XX_AR_COMP_MAIL_ALL)
        AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
        --AND Nvl(TY.attribute13,'N')='Y'                         --que el tipo de comprobante tenga la marca para ser enviado por mail
        AND (Nvl(TY.attribute13,'N')='SMSI' OR Nvl(TY.attribute13,'N')='SMNI')  -- 14/08/2018 Cambio los valores S/N por otros 4 que permiten manejar el envio de mail y la impresion automatica -- que el tipo de comprobante tenga la marca para ser enviado por mail
        AND Nvl(cas.customer_category_code,'x') = 'HIDROFILO'   -- los comprobantes de HIDROFILO (buyanor) sen envian al mail cargado en el deposito
        AND f.interface_header_attribute10 = dep.organization_id
        AND dep.attribute5 is not NULL;   -- que el deposito tenga mail cargado en el attribute5

/*
  CURSOR c_comprobantes(p_fecha_desde DATE, p_fecha_hasta DATE) IS
  SELECT
     cust.CUST_ACCOUNT_ID
    ,cust.ORIG_SYSTEM_REFERENCE
    ,party.party_name
    ,cas.cust_acct_site_id
    ,CSU.SITE_USE_ID
    ,CSU.LOCATION
    ,F.CUSTOMER_TRX_ID
    ,F.TRX_NUMBER
    ,F.TRX_DATE
    ,TY.NAME TIPO
    ,TY.DESCRIPTION DESC_TIPO
    ,CONT.EMAIL_ADDRESS
  FROM  RA_CUSTOMER_TRX F
     	 ,RA_CUST_TRX_TYPES TY
       ,   hz_parties party
       ,   hz_cust_accounts cust
       ,   hz_cust_acct_sites cas
       ,   hz_cust_site_uses csu
       ,   hz_party_sites p_site
       ,   hz_contact_points cont
  WHERE 1=1
	  AND TRUNC(F.TRX_DATE)>=P_FECHA_DESDE
	  AND TRUNC(F.TRX_DATE)<=P_FECHA_HASTA
	  --AND F.CUSTOMER_TRX_ID NOT IN (SELECT CUSTOMER_TRX_ID FROM BOLINF.XX_AR_COMP_MAIL_ALL)
    AND F.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
    AND F.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
    AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
	  AND F.BILL_TO_SITE_USE_ID = csu.site_use_id
	  --AND CLI.CUSTOMER_ID = DOMIC.CUSTOMER_ID
    --AND DOMIC.ADDRESS_ID = SITE.ADDRESS_ID
	  AND cas.party_site_id =	p_site.party_site_id
	  --AND site.site_use_code='BILL_TO'
	  AND cont.owner_table_name = 'HZ_PARTY_SITES' AND p_site.party_site_id = cont.owner_table_id
	  AND nvl(cont.primary_flag,'N')='Y'
	  AND nvl(cont.contact_point_type,'x')='EMAIL'
	  AND nvl(cont.email_format,'x')='MAILTEXT'
	  AND nvl(cont.contact_point_purpose,'x')='COMP_MAIL'
	  AND CONT.EMAIL_ADDRESS IS NOT NULL
  ORDER BY
     F.TRX_DATE,F.TRX_NUMBER;*/

BEGIN

  IF (p_fecha_desde IS NOT NULL AND p_fecha_hasta IS NOT NULL) OR p_comprobante_like IS NOT NULL THEN

    SELECT email_address
    INTO  v_mail_from
    FROM  fnd_user
    WHERE user_id=fnd_profile.value('USER_ID');

    SELECT  Upper(NAME)
    INTO    v_compania
    FROM    gl_sets_of_books g
    WHERE   g.set_of_books_id=fnd_profile.value('GL_SET_OF_BKS_ID');

    FOR p_comp IN c_dev(p_fecha_desde, p_fecha_hasta, p_comprobante_like) LOOP
      BEGIN
        INSERT INTO BOLINF.XX_AR_COMP_MAIL_ALL
        (
          CUSTOMER_ID,
          ORG_ID,
          ORIG_SYSTEM_REFERENCE,
          CUSTOMER_NAME,
          ADDRESS_ID,              --08/04/2014
          SITE_USE_ID,
          LOCATION,
          CUSTOMER_TRX_ID,
          TRX_NUMBER,
          TRX_DATE,
          TIPO,
          DESC_TIPO,
          EMAIL_ADDRESS,
          MAIL_FROM,
          SUBJECT,
          TEXTO,
          ENVIAR_AUTOMATICO
        )
        VALUES
        (
          P_COMP.BILL_TO_CUSTOMER_ID,  --C_COMP.CUSTOMER_ID,     08/04/2014
          P_COMP.ORG_ID,
          P_COMP.ORIG_SYSTEM_REFERENCE,
          P_COMP.PARTY_NAME,--C_COMP.CUSTOMER_NAME,   08/04/2014
          1, --C_COMP.ADDRESS_ID,      08/04/2014
          P_COMP.SITE_USE_ID,
          P_COMP.LOCATION,
          P_COMP.CUSTOMER_TRX_ID,
          P_COMP.TRX_NUMBER,
          P_COMP.TRX_DATE,
          P_COMP.TIPO,
          P_COMP.DESC_TIPO,
          P_COMP.EMAIL_ADDRESS,
          SubStr(nvl(v_mail_from,'consultas@vicentin.com.ar'),1,40),
          v_compania||' '||P_COMP.TRX_NUMBER,
          'Se adjunta archivo correspondiente al comprobante.',
          'N'
        );
      EXCEPTION
        WHEN OTHERS THEN
          v_errmsg:='Error insertando datos en tabla '||SQLERRM;
          xx_debug_pk.debug(v_errmsg,1);
          xx_msg_pk.error(v_errmsg);
        RETURN;
      END;
      COMMIT;
    END LOOP;
  END IF;
END cargar_tabla_comprobantes;


-- 25/07/2018  Agregar boton para incorporar comprobantes destinados al mail de vendedor en lugar del mail del cliente
/*=========================================================================*
| Public procedure                                                         |
|    cargar_tabla_comprobantes_vend                                        |
|                                                                          |
| Description                                                              |
|    en lugar de tomar el correo del cliente lo toma del vendedor asociado |
+=========================================================================*/
PROCEDURE cargar_tabla_comprobantes_vend (p_fecha_desde      IN  VARCHAR2,
                                          p_fecha_hasta      IN  VARCHAR2,
                                          p_comprobante_like IN  VARCHAR2)
IS
  v_errmsg          VARCHAR2(2000);
  v_mail_from       VARCHAR2(100);
  v_compania        VARCHAR2(100);

  CURSOR c_dev(p_fecha_desde DATE, p_fecha_hasta DATE, p_comprobante_like VARCHAR2) IS
  SELECT
     f.bill_to_customer_id
    ,f.org_id
    ,cust.CUST_ACCOUNT_ID
    ,cust.ORIG_SYSTEM_REFERENCE
    ,SubStr(party.party_name,1,99) party_name
    --,party.party_name
    ,cas.cust_acct_site_id
    ,CSU.SITE_USE_ID
    ,CSU.LOCATION
    ,F.CUSTOMER_TRX_ID
    ,F.TRX_NUMBER
    ,Trunc(F.TRX_DATE) TRX_DATE
    ,TY.NAME TIPO
    ,TY.DESCRIPTION DESC_TIPO
    ,SubStr(REPLACE(r.attribute11,' ','') ,1 , 100)  EMAIL_ADDRESS
  FROM  RA_CUSTOMER_TRX F
       ,ra_salesreps_all s
       ,jtf_rs_defresources_v r
       ,RA_CUST_TRX_TYPES TY
       ,hz_parties party
       ,hz_cust_accounts cust
       ,hz_cust_acct_sites cas
       ,hz_cust_site_uses csu
       ,hz_party_sites p_site
  WHERE 1=1
        AND (F.TRX_DATE)>=TO_DATE( TO_CHAR( Nvl(P_FECHA_DESDE, F.TRX_DATE), 'dd/mm/yyyy')||' 00:00:00', 'dd/mm/yyyy hh24:mi:ss')
        AND (F.TRX_DATE)<=TO_DATE( TO_CHAR( Nvl(P_FECHA_HASTA, F.TRX_DATE), 'dd/mm/yyyy')||' 23:59:59', 'dd/mm/yyyy hh24:mi:ss')
        AND F.TRX_NUMBER LIKE Nvl(p_comprobante_like,F.TRX_NUMBER)||'%'
        AND F.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
        AND F.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
        AND cust.party_id = party.party_id
        AND CUST.cust_account_id = CAS.cust_account_id
        AND CAS.party_site_id = P_SITE.party_site_id
        AND CAS.cust_acct_site_id = CSU.cust_acct_site_id
        AND CSU.site_use_code = 'BILL_TO'
        AND CSU.site_use_id=f.bill_to_site_use_id
        AND F.CUSTOMER_TRX_ID NOT IN (SELECT CUSTOMER_TRX_ID FROM BOLINF.XX_AR_COMP_MAIL_ALL)
        AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
        --AND Nvl(TY.attribute13,'N')='Y'                      --que el tipo de comprobante tenga la marca para ser enviado por mail
        AND (Nvl(TY.attribute13,'N')='SMSI' OR Nvl(TY.attribute13,'N')='SMNI')  -- 14/08/2018 Cambio los valores S/N por otros 4 que permiten manejar el envio de mail y la impresion automatica -- que el tipo de comprobante tenga la marca para ser enviado por mail
        AND f.primary_salesrep_id=s.salesrep_id
        AND s.resource_id=r.resource_id
        AND r.attribute11 is not NULL;

BEGIN

  IF (p_fecha_desde IS NOT NULL AND p_fecha_hasta IS NOT NULL) OR p_comprobante_like IS NOT NULL THEN

    SELECT email_address
    INTO  v_mail_from
    FROM  fnd_user
    WHERE user_id=fnd_profile.value('USER_ID');

    SELECT  Upper(NAME)
    INTO    v_compania
    FROM    gl_sets_of_books g
    WHERE   g.set_of_books_id=fnd_profile.value('GL_SET_OF_BKS_ID');

    FOR p_comp IN c_dev(p_fecha_desde, p_fecha_hasta, p_comprobante_like) LOOP
      BEGIN
        INSERT INTO BOLINF.XX_AR_COMP_MAIL_ALL
        (
          CUSTOMER_ID,
          ORG_ID,
          ORIG_SYSTEM_REFERENCE,
          CUSTOMER_NAME,
          ADDRESS_ID,              --08/04/2014
          SITE_USE_ID,
          LOCATION,
          CUSTOMER_TRX_ID,
          TRX_NUMBER,
          TRX_DATE,
          TIPO,
          DESC_TIPO,
          EMAIL_ADDRESS,
          MAIL_FROM,
          SUBJECT,
          TEXTO,
          ENVIAR_AUTOMATICO
        )
        VALUES
        (
          P_COMP.BILL_TO_CUSTOMER_ID,  --C_COMP.CUSTOMER_ID,     08/04/2014
          P_COMP.ORG_ID,
          P_COMP.ORIG_SYSTEM_REFERENCE,
          P_COMP.PARTY_NAME,--C_COMP.CUSTOMER_NAME,   08/04/2014
          1, --C_COMP.ADDRESS_ID,      08/04/2014
          P_COMP.SITE_USE_ID,
          P_COMP.LOCATION,
          P_COMP.CUSTOMER_TRX_ID,
          P_COMP.TRX_NUMBER,
          P_COMP.TRX_DATE,
          P_COMP.TIPO,
          P_COMP.DESC_TIPO,
          P_COMP.EMAIL_ADDRESS,
          SubStr(nvl(v_mail_from,'consultas@vicentin.com.ar'),1,40),
          v_compania||' '||P_COMP.TRX_NUMBER,
          'Se adjunta archivo correspondiente al comprobante.',
          'N'
        );
      EXCEPTION
        WHEN OTHERS THEN
          v_errmsg:='Error insertando datos en tabla '||SQLERRM;
          xx_debug_pk.debug(v_errmsg,1);
          xx_msg_pk.error(v_errmsg);
        RETURN;
      END;
      COMMIT;
    END LOOP;
  END IF;
END cargar_tabla_comprobantes_vend;


--------------------------------------------------------------------------------------------------------
-- 03/12/2018 Incluido en el trigger XX_AR_FE_TRX_AU_TRG para env?por mail automatico al actualizar CAE
/*=========================================================================*
| Public procedure                                                         |
|    cargar_tabla_comp_cae                                                 |
|                                                                          |
| Description                                                              |
|                                                                          |
+=========================================================================*/
PROCEDURE cargar_tabla_comp_cae (p_customer_trx_id  IN NUMBER)
IS
  v_errmsg          VARCHAR2(2000);
  v_mail_to         VARCHAR2(500);
  v_compania        VARCHAR2(100);

  CURSOR c_dev(p_customer_trx_id number) IS
  ------------------------------------------------------------------------------
  -- Comprobantes cuyo tipo tenga configurado que se envian por mail
  ------------------------------------------------------------------------------
  SELECT
     f.bill_to_customer_id
    ,f.org_id
    ,cust.CUST_ACCOUNT_ID
    ,cust.ORIG_SYSTEM_REFERENCE
    ,SubStr(P.PARTY_NAME,1,99) party_name
    ,cas.cust_acct_site_id
    ,CSU.SITE_USE_ID
    ,CSU.LOCATION
    ,F.CUSTOMER_TRX_ID
    ,F.TRX_NUMBER
    ,Trunc(F.TRX_DATE) TRX_DATE
    ,TY.NAME TIPO
    ,TY.DESCRIPTION DESC_TIPO
    ,SubStr(Nvl(u.email_address,'consultas@vicentin.com.ar'), 1, 100) EMAIL_ADDRESS_FROM
    ,SubStr(REPLACE(hzps.mailstop,' ','') ,1 , 100)  EMAIL_ADDRESS_CLI
    ,SubStr(REPLACE(r.attribute11,' ','') ,1 , 100)  EMAIL_ADDRESS_REP
  FROM  ra_customer_trx_ALL f   left OUTER JOIN fnd_user u ON f.created_by=u.user_id
                                left OUTER JOIN ra_salesreps_all s  ON f.primary_salesrep_id=s.salesrep_id
                                                left OUTER JOIN JTF_RS_RESOURCE_EXTNS_VL R on s.resource_id=r.resource_id --bolinf.jtf_rs_defresources_v r on s.resource_id=r.resource_id
                                left OUTER JOIN hz_cust_account_roles hcar ON f.bill_to_address_id=hcar.cust_acct_site_id
                                                left OUTER JOIN hz_parties hzp  ON hcar.party_id=hzp.party_id AND substr(upper(hzp.party_name),1,7)='FACTURA'
                                                                left OUTER JOIN hz_party_sites hzps ON hzp.party_id=hzps.party_id
       ,RA_CUST_TRX_TYPES_ALL TY
       ,hz_cust_site_uses_ALL csu
       ,hz_cust_acct_sites_ALL cas
       ,hz_cust_accounts_ALL cust
       ,hz_party_sites p_site
       ,hz_parties p
  WHERE 1=1
        AND F.CUSTOMER_TRX_ID = p_customer_trx_id
        --AND F.global_attribute17 IS NOT NULL   -- que tenga cae-cai asignado
        --AND F.global_attribute18 IS NOT NULL   -- que tenga cae-cai asignado
        AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
        AND (Nvl(TY.attribute13,'N')='SMSI' OR Nvl(TY.attribute13,'N')='SMNI')  -- 14/08/2018 Cambio los valores S/N por otros 4 que permiten manejar el envio de mail y la impresion automatica -- que el tipo de comprobante tenga la marca para ser enviado por mail
        AND CSU.site_use_id=f.bill_to_site_use_id
        AND CSU.site_use_code = 'BILL_TO'
        AND CAS.cust_acct_site_id = CSU.cust_acct_site_id
        --AND cas.customer_category_code = 'FRACCIONADOS'    -PP - Para que tome ok los comprobantes de Buyanor
        AND CUST.cust_account_id = CAS.cust_account_id
        AND CAS.party_site_id = P_SITE.party_site_id
        AND P_SITE.PARTY_ID=P.PARTY_ID

  UNION ALL
  ----------------------------------------------------------------------------------------------------------
  -- 29/05/2019 comprobantes por diferencia de cambio de TPR, se envian por mail a un correo interno de TPR
  ----------------------------------------------------------------------------------------------------------
  SELECT
         f.bill_to_customer_id
        ,f.org_id
        ,cust.CUST_ACCOUNT_ID
        ,cust.ORIG_SYSTEM_REFERENCE
        ,SubStr(P.PARTY_NAME,1,99) party_name
        ,cas.cust_acct_site_id
        ,CSU.SITE_USE_ID
        ,CSU.LOCATION
        ,F.CUSTOMER_TRX_ID
        ,F.TRX_NUMBER
        ,Trunc(F.TRX_DATE) TRX_DATE
        ,TY.NAME TIPO
        ,TY.DESCRIPTION DESC_TIPO
        ,SubStr(Nvl(u.email_address,'consultas@vicentin.com.ar'), 1, 100) EMAIL_ADDRESS_FROM
        --,'cobranzas@tpr.com.ar'  EMAIL_ADDRESS_CLI                                                          -- Fit0 02/11/2022
        ,SubStr(Nvl(REPLACE(email.mail_destino,' ',''),'cobranzas@tpr.com.ar') ,1 , 100)  EMAIL_ADDRESS_CLI   -- Fit0 02/11/2022
        ,''  EMAIL_ADDRESS_REP
  FROM  ra_customer_trx_ALL     f     left OUTER JOIN fnd_user u ON f.created_by = u.user_id
       ,RA_CUST_TRX_TYPES_ALL   TY
       ,hz_cust_site_uses_ALL   csu
       ,hz_cust_acct_sites_ALL  cas
       ,hz_cust_accounts_ALL    cust  left OUTER JOIN bolinf.xx_ar_cta_cte_mail_all email ON cust.cust_account_id = email.customer_id AND email.org_id = 896 -- Fit0 02/11/2022
       ,hz_party_sites          p_site
       ,hz_parties              p
  WHERE 1=1
    AND F.CUSTOMER_TRX_ID       = p_customer_trx_id
    AND F.CUST_TRX_TYPE_ID      = TY.CUST_TRX_TYPE_ID
    AND Nvl(ty.attribute1,'x')  = 'DIFCAM'                  -- Diferencias de cambio de TPR, se envia a cobranzas@tpr.com.ar
    AND f.org_id                = 896                       -- Diferencias de cambio de TPR, se envia a cobranzas@tpr.com.ar
    AND CSU.site_use_id         = f.bill_to_site_use_id
    AND CSU.site_use_code       = 'BILL_TO'
    AND CAS.cust_acct_site_id   = CSU.cust_acct_site_id
    AND CUST.cust_account_id    = CAS.cust_account_id
    AND CAS.party_site_id       = P_SITE.party_site_id
    AND P_SITE.PARTY_ID         = P.PARTY_ID

  UNION ALL
  ------------------------------------------------------------------------------
  -- 29/07/2019 pedido por Yanina Boschi y autorizado por Nora, es para enviar comprobantes al cliente BIOGAS AVELLANEDA S.A., hay que estudiar una solucion a futuro
  ------------------------------------------------------------------------------
  SELECT
     f.bill_to_customer_id
    ,f.org_id
    ,cust.CUST_ACCOUNT_ID
    ,cust.ORIG_SYSTEM_REFERENCE
    ,SubStr(P.PARTY_NAME,1,99) party_name
    ,cas.cust_acct_site_id
    ,CSU.SITE_USE_ID
    ,CSU.LOCATION
    ,F.CUSTOMER_TRX_ID
    ,F.TRX_NUMBER
    ,Trunc(F.TRX_DATE) TRX_DATE
    ,TY.NAME TIPO
    ,TY.DESCRIPTION DESC_TIPO
    ,SubStr(Nvl(u.email_address,'consultas@vicentin.com.ar'), 1, 100) EMAIL_ADDRESS_FROM
    ,SubStr(REPLACE(hzps.mailstop,' ','') ,1 , 100)  EMAIL_ADDRESS_CLI
    ,null EMAIL_ADDRESS_REP--,SubStr(REPLACE(r.attribute11,' ','') ,1 , 100)  EMAIL_ADDRESS_REP
  FROM  ra_customer_trx_ALL f     left OUTER JOIN fnd_user u ON f.created_by=u.user_id
                                                --left outer join ra_salesreps_all s on f.primary_salesrep_id=s.salesrep_id left outer join JTF_RS_RESOURCE_EXTNS_VL R on s.resource_id=r.resource_id --bolinf.jtf_rs_defresources_v r on s.resource_id=r.resource_id
                                  left OUTER JOIN hz_cust_account_roles hcar ON f.bill_to_address_id=hcar.cust_acct_site_id
                                                  left OUTER JOIN hz_parties hzp ON hcar.party_id=hzp.party_id AND substr(upper(hzp.party_name),1,7)='FACTURA'
                                                                  left OUTER JOIN hz_party_sites hzps ON hzp.party_id=hzps.party_id
       ,RA_CUST_TRX_TYPES_ALL TY
       ,hz_cust_site_uses_ALL csu
       ,hz_cust_acct_sites_ALL cas
       ,hz_cust_accounts_ALL cust
       ,hz_party_sites p_site
       ,hz_parties p
  WHERE 1=1
        AND F.CUSTOMER_TRX_ID =p_customer_trx_id
        AND f.sold_to_customer_id=3832060                                       -- 29/07/2019 pedido por Yanina Boschi y autorizado por Nora, es para enviar comprobantes al cliente BIOGAS AVELLANEDA S.A., hay que estudiar una solucion a futuro
        AND F.CUST_TRX_TYPE_ID = TY.CUST_TRX_TYPE_ID
        AND CSU.site_use_id=f.bill_to_site_use_id
        AND CSU.site_use_code = 'BILL_TO'
        AND CAS.cust_acct_site_id = CSU.cust_acct_site_id
        AND CUST.cust_account_id = CAS.cust_account_id
        AND CAS.party_site_id = P_SITE.party_site_id
        AND P_SITE.PARTY_ID=P.PARTY_ID;

BEGIN
/*      xx_debug_pk.force_on
                  (p_output          => 'DB_TABLE'
                  ,p_level           => 1
                  ,p_directory       => NULL
                  ,p_file            => NULL
                  ,p_other_statement => NULL
                  ,p_message_length  => 4000
                  ); */
xx_debug_pk.debug('XX_AR_FACTURAS_POR_MAIL_PK.CARGAR_TABLA_COMP_CAE ++');

xx_debug_pk.debug('Previo a determinar V_COMPANIA');
    SELECT  Upper(hlv.global_attribute8)
    INTO    v_compania
    FROM    hr_locations_v           hlv
           ,hr_organization_units_v  houv
           ,ra_customer_trx_all      rct
    WHERE   hlv.location_id = houv.location_id
            AND houv.organization_id = rct.org_id
            AND rct.customer_trx_id = p_customer_trx_id;
xx_debug_pk.debug('V_COMPANIA: '||v_compania);

xx_debug_pk.debug('Previo al for');
  FOR p_comp IN c_dev(p_customer_trx_id) LOOP
    IF P_COMP.EMAIL_ADDRESS_CLI IS NOT NULL OR P_COMP.EMAIL_ADDRESS_REP IS NOT NULL THEN

      IF P_COMP.EMAIL_ADDRESS_CLI IS NOT NULL THEN
        IF P_COMP.EMAIL_ADDRESS_REP IS NOT NULL THEN
          v_mail_to:=P_COMP.EMAIL_ADDRESS_CLI||','||P_COMP.EMAIL_ADDRESS_REP;
        ELSE
          v_mail_to:=P_COMP.EMAIL_ADDRESS_CLI;
        END IF;
      ELSE
        v_mail_to:=P_COMP.EMAIL_ADDRESS_REP;
      END IF;
      BEGIN
        INSERT INTO BOLINF.XX_AR_COMP_MAIL_ALL
        (
          CUSTOMER_ID,
          ORG_ID,
          ORIG_SYSTEM_REFERENCE,
          CUSTOMER_NAME,
          ADDRESS_ID,
          SITE_USE_ID,
          LOCATION,
          CUSTOMER_TRX_ID,
          TRX_NUMBER,
          TRX_DATE,
          TIPO,
          DESC_TIPO,
          EMAIL_ADDRESS,
          MAIL_FROM,
          SUBJECT,
          TEXTO,
          ENVIAR_AUTOMATICO
        )
        VALUES
        (
          P_COMP.BILL_TO_CUSTOMER_ID,
          P_COMP.ORG_ID,
          P_COMP.ORIG_SYSTEM_REFERENCE,
          P_COMP.PARTY_NAME,
          1,
          P_COMP.SITE_USE_ID,
          P_COMP.LOCATION,
          P_COMP.CUSTOMER_TRX_ID,
          P_COMP.TRX_NUMBER,
          P_COMP.TRX_DATE,
          P_COMP.TIPO,
          P_COMP.DESC_TIPO,
          SubStr(v_mail_to,1,100),
          P_COMP.EMAIL_ADDRESS_FROM,
          v_compania||' '||P_COMP.TRX_NUMBER,
          'Se adjunta archivo correspondiente al comprobante.',
          'Y'                                                                   -- LINEA PARA ENVIO AUTOMATICO, SIN CONTROL POR FORM
        );
      EXCEPTION
        WHEN OTHERS THEN
xx_debug_pk.debug('Error insertando datos en tabla '||SQLERRM);
          v_errmsg:='Error insertando datos en tabla '||SQLERRM;
          xx_debug_pk.debug(v_errmsg,1);
          xx_msg_pk.error(v_errmsg);
        RETURN;
      END;
xx_debug_pk.debug('OK al insertar en BOLINF.XX_AR_COMP_MAIL_ALL');

      --COMMIT;
    END IF;
  END LOOP;
  xx_debug_pk.debug('XX_AR_FACTURAS_POR_MAIL_PK.CARGAR_TABLA_COMP_CAE --');
END cargar_tabla_comp_cae;


/*=========================================================================*
| Public procedure                                                         |
|    enviar_mail                                                           |
|                                                                          |
| Description                                                              |
|                                                                          |
+=========================================================================*/
PROCEDURE enviar_mail(p_user_id IN NUMBER,
                      p_org_id IN NUMBER,
                      p_fecha_desde IN VARCHAR,
                      p_fecha_hasta IN VARCHAR,
                      p_customer_id IN NUMBER,
                      p_tipo in VARCHAR2,
                      p_orig_reenvio IN varchar2)  --07/03/2016
/*                      errbuf OUT VARCHAR2,
                      retcode OUT VARCHAR2)*/

IS
  v_errmsg  VARCHAR2(2000);
 	v_request_id  NUMBER := -1;
  v_fecha_desde date;
  v_fecha_hasta date;

  CURSOR c_enviar IS
  SELECT
    ID,
    ORG_ID,
    CUSTOMER_ID,
    ORIG_SYSTEM_REFERENCE,
    CUSTOMER_NAME,
    ADDRESS_ID,
    SITE_USE_ID,
    LOCATION,
    CUSTOMER_TRX_ID,
    TRX_NUMBER,
    TRX_DATE,
    TIPO,
    DESC_TIPO,
    EMAIL_ADDRESS,
    MAIL_FROM,
    SUBJECT,
    TEXTO,
    ENVIAR,
    ANULAR_ENVIO,
    FECHA_ENVIADO,
    CREATED_BY,
    CREATION_DATE,
    LAST_UPDATED_BY,
    LAST_UPDATE_DATE
  FROM  BOLINF.XX_AR_COMP_MAIL_ALL M
  WHERE
    M.EMAIL_ADDRESS IS NOT NULL
    AND M.MAIL_FROM IS NOT NULL
    AND M.SUBJECT IS NOT NULL
    AND NVL(M.ENVIAR,'X') = 'P'
    AND NVL(M.ANULAR_ENVIO,'S') <> 'S'
    AND M.FECHA_ENVIADO IS NULL
    AND M.ORG_ID = NVL(P_ORG_ID, fnd_profile.value('ORG_ID'))
    AND M.CREATED_BY= NVL(P_USER_ID, fnd_profile.value('USER_ID'))
	  AND TRUNC(M.TRX_DATE)>=NVL(TRUNC(V_FECHA_DESDE),TRUNC(M.TRX_DATE))
	  AND TRUNC(M.TRX_DATE)<=NVL(TRUNC(V_FECHA_HASTA),TRUNC(M.TRX_DATE))
	  AND M.CUSTOMER_ID=NVL(P_CUSTOMER_ID,M.CUSTOMER_ID)
	  AND M.TIPO=NVL(P_TIPO, M.TIPO)
  ORDER BY M.TRX_DATE,M.TRX_NUMBER;

  --07/03/2016
  CURSOR c_reenviar IS
  SELECT
    ID,
    ORG_ID,
    CUSTOMER_ID,
    ORIG_SYSTEM_REFERENCE,
    CUSTOMER_NAME,
    ADDRESS_ID,
    SITE_USE_ID,
    LOCATION,
    CUSTOMER_TRX_ID,
    TRX_NUMBER,
    TRX_DATE,
    TIPO,
    DESC_TIPO,
    EMAIL_ADDRESS,
    MAIL_FROM,
    SUBJECT,
    TEXTO,
    ENVIAR,
    ANULAR_ENVIO,
    FECHA_ENVIADO,
    CREATED_BY,
    CREATION_DATE,
    LAST_UPDATED_BY,
    LAST_UPDATE_DATE
  FROM  BOLINF.XX_AR_COMP_MAIL_ALL M
  WHERE
    M.EMAIL_ADDRESS IS NOT NULL
    AND M.MAIL_FROM IS NOT NULL
    AND M.SUBJECT IS NOT NULL
    AND NVL(M.REENVIAR,'X') = 'P'
    AND NVL(M.ANULAR_ENVIO,'S') <> 'S'
    --AND M.FECHA_ENVIADO IS NULL
    AND M.ORG_ID = NVL(P_ORG_ID, fnd_profile.value('ORG_ID'))
    --AND M.CREATED_BY= NVL(P_USER_ID, fnd_profile.value('USER_ID'))
    AND M.CREATED_BY= NVL(P_USER_ID, M.CREATED_BY)   -- 25/08/2017 el re-enviar puede efectuarse por un usuario que no creo el registro
	  AND TRUNC(M.TRX_DATE)>=NVL(TRUNC(V_FECHA_DESDE),TRUNC(M.TRX_DATE))
	  AND TRUNC(M.TRX_DATE)<=NVL(TRUNC(V_FECHA_HASTA),TRUNC(M.TRX_DATE))
	  AND M.CUSTOMER_ID=NVL(P_CUSTOMER_ID,M.CUSTOMER_ID)
	  AND M.TIPO=NVL(P_TIPO, M.TIPO)
  ORDER BY M.TRX_DATE,M.TRX_NUMBER;




BEGIN
  v_fecha_desde := To_Date(p_fecha_desde, 'dd/mm/rrrr');
  v_fecha_hasta := To_Date(p_fecha_hasta, 'dd/mm/rrrr');

  IF Nvl(p_orig_reenvio,'O') = 'O' THEN
    --Valores para ENVIAR: P: pendiente,  E: enviado, N: no seleccionado para envio aun
    --Valores para ANULAR_ENVIO: N:no anulado,  S: anulado
    FOR r_enviar IN c_enviar LOOP

      send_mail_fact(R_ENVIAR.CUSTOMER_TRX_ID,R_ENVIAR.MAIL_FROM,R_ENVIAR.EMAIL_ADDRESS,null);          --08/04/2014
      --send_mail_fact(R_ENVIAR.CUSTOMER_TRX_ID,R_ENVIAR.MAIL_FROM,'leonardo.lorenzon@vicentin.com.ar,elian.lovisa@vicentin.com.ar',null);          --08/04/2014

      -- Marco el comprobante como enviado
      UPDATE BOLINF.XX_AR_COMP_MAIL_ALL
			SET   FECHA_ENVIADO = SYSDATE,
            ENVIAR = 'E',
            LAST_UPDATED_BY = fnd_profile.value('USER_ID'),
      	    LAST_UPDATE_DATE = SYSDATE
		  WHERE  ID = R_ENVIAR.ID;
		  COMMIT;
    END LOOP;

  ELSE --IF Nvl(p_reenviar,'O') = 'O' THEN

    FOR r_enviar IN c_reenviar LOOP

      send_mail_fact(R_ENVIAR.CUSTOMER_TRX_ID,R_ENVIAR.MAIL_FROM,R_ENVIAR.EMAIL_ADDRESS,null);          --08/04/2014
      --send_mail_fact(R_ENVIAR.CUSTOMER_TRX_ID,R_ENVIAR.MAIL_FROM,'leonardo.lorenzon@vicentin.com.ar,elian.lovisa@vicentin.com.ar',null);          --08/04/2014

      -- Elimino la marca de reenvio
      UPDATE BOLINF.XX_AR_COMP_MAIL_ALL
			SET   --FECHA_ENVIADO = SYSDATE,
            REENVIAR = 'N',
            LAST_UPDATED_BY = fnd_profile.value('USER_ID'),
      	    LAST_UPDATE_DATE = SYSDATE
		  WHERE  ID = R_ENVIAR.ID;
		  COMMIT;
    END LOOP;
  END IF;

END enviar_mail;

END  xx_ar_facturas_por_mail_pk;
/