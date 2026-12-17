CREATE OR REPLACE PACKAGE BODY BOLINF.xx_ar_proforma_por_mail_pk AS


/*=========================================================================+
| Public Procedure                                                         |
|    send_proforma                                                         |
| Descripcion                                                              |
|    Procedimiento que Manda Mail con ProForma  (Fit0)                     |
+=========================================================================*/

PROCEDURE send_proforma(p_header_id IN NUMBER,
                        p_mail_to IN VARCHAR2)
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
  v_ord_number VARCHAR2(100);
  v_type VARCHAR2(100);
  v_set_of_book_id NUMBER(15);   -- No la usa
  v_party_name VARCHAR2(100);
  v_compania VARCHAR2(100);
  v_mail_to  VARCHAR2(150);      -- No la usa
  v_error    VARCHAR2(50);       -- no la usa
  v_count   NUMBER := 0;

BEGIN
  -- Obtener Datos (Fit0) --
  BEGIN
   SELECT OH.ORDER_NUMBER, OH.SOLD_TO, OH.ORDER_TYPE INTO v_ord_number, v_party_name, v_type
    FROM OE_ORDER_HEADERS_V OH
    WHERE oh.header_id = p_header_id;
  END;


  BEGIN
   SELECT fnd_profile.value('XX_PO_LOGO_PATH') || XX_Logo_Filename
   INTO  p_logo_file
   FROM hr_organization_information hoi, hr_organization_informatio_dfv hoid
   WHERE hoi.ROWID = hoid.row_id
   AND attribute_category = 'Operating Unit Information'
   AND organization_id = mo_global.get_current_org_id;
   --AND organization_id = fnd_profile.value('ORG_ID');
   EXCEPTION
      WHEN others THEN p_logo_file := NULL;
  END;

  BEGIN
    SELECT  Upper(NAME) INTO v_compania FROM gl_ledgers g WHERE g.ledger_id = fnd_profile.value('GL_SET_OF_BKS_ID');
  END;

  vflag1 := fnd_request.add_layout('XBOL','XXARPROF','es','AR','PDF');

  IF (vflag1) THEN
    fnd_file.put_line(fnd_file.LOG, 'El layout ha sido adjuntado');
  ELSE
    fnd_file.put_line(fnd_file.LOG, 'El layout NO ha sido adjuntado');
  END IF;

  vrequestid := fnd_request.submit_request('XBOL','XXARPROF','','', FALSE, p_header_id, fnd_profile.value('GL_SET_OF_BKS_ID'), p_logo_file, NULL, Chr(0));
  COMMIT;

  IF vrequestid = 0 THEN
    fnd_file.put_line(fnd_file.LOG,'Solicitud no enviada debido a: "' || fnd_message.get ||'".');
  ELSE
    fnd_file.put_line(fnd_file.LOG,'ID Solicitud: ' || vrequestid);
  END IF;

  vflag2 := fnd_concurrent.wait_for_request(request_id => vrequestid,interval => 10,phase => vreqphase,status => vreqstatus,dev_phase => vreqdevphase,dev_status => vreqdevstatus,MESSAGE => vreqmessage);
  COMMIT;

  IF (vreqdevphase = 'COMPLETE' AND vreqdevstatus = 'NORMAL') THEN
    BEGIN
      bolinf.XX_MAIL_PKG.SET_MAILSERVER ('localhost',25);
      bolinf.XX_MAIL_PKG.ADD_ATTACHMENT( 'DIR_OUT','XXARPROF' || '_' || vrequestid || '_1.' || 'PDF','application/pdf', 'ProForma-'||v_ord_number||'.pdf');
      bolinf.XX_MAIL_PKG.SEND( mailto => p_mail_to
                            , subject => v_compania ||' - '||v_party_name||' - '|| v_ord_number ||' - '|| v_type
                            , message => 'Se adjunta el comprobante: <b>' || 'ProForma-'||v_ord_number ||'.pdf</b><br>' || 'Tipo de Pedido: <b>'|| v_type || '</b><br>'||'Cliente: <b>'|| v_party_name || '</b>'
                            , mailfrom => 'consulta@estrella.com.ar'
                            , mimetype => 'text/html'
                            , priority => 1 );

      fnd_file.put_line(fnd_file.LOG,'Email enviado ... ' || v_ord_number);
    END;
  END IF;

  -- Grabar en la Tabla XX_OM_PROFORMA
  -- Usando MERGE

  BEGIN
    SELECT Count(1) INTO v_count FROM xx_om_proforma WHERE header_id = p_header_id;

    IF v_count > 0 then
      UPDATE xx_om_proforma
      SET last_updated_by  = fnd_profile.Value('USER_ID'),
          last_update_date = SYSDATE
      WHERE header_id = p_header_id;
      dbms_output.put_line('record exists.');
    ELSE
      INSERT INTO xx_om_proforma
      (header_id, created_by, creation_date, last_updated_by, last_update_date)
      VALUES
      (p_header_id, fnd_profile.Value('USER_ID'), SYSDATE, fnd_profile.Value('USER_ID'), SYSDATE );
      dbms_output.put_line('record does not exists.');
    END IF;
  EXCEPTION
      WHEN others THEN fnd_file.put_line(fnd_file.LOG,'Error al Insertar o Actualizar Registro en XX_OM_PROFORMA ' || SQLERRM);
  END;
  COMMIT;

END send_proforma;

/*=========================================================================+
| Public Procedure                                                         |
|    send_proforma_call                                                    |
| Descripcion                                                              |
|    Procedimiento que Manda Mail con ProForma  (Fit0)                     |
+=========================================================================*/
 PROCEDURE send_proforma_call  (errbuf            OUT VARCHAR2,
                                retcode           OUT VARCHAR2,
                                p_header_id       IN NUMBER,
                                p_mail_to         IN VARCHAR2)
 IS
 BEGIN
    send_proforma(p_header_id, p_mail_to);
 END send_proforma_call;


END  xx_ar_proforma_por_mail_pk;
/