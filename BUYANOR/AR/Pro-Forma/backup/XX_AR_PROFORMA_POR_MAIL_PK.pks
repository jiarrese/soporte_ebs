CREATE OR REPLACE PACKAGE BOLINF.xx_ar_proforma_por_mail_pk AUTHID CURRENT_USER AS

/*=========================================================================+
| Public Procedure                                                         |
|    send_proforma                                                         |
| Descripcion                                                              |
|    Procedimiento que Manda Mail con ProForma  (Fit0)                     |
+=========================================================================*/
PROCEDURE send_proforma(p_header_id IN NUMBER,
                         p_mail_to IN VARCHAR2);

/*=========================================================================+
| Public Procedure                                                         |
|    send_proforma_call                                                    |
| Descripcion                                                              |
|    Procedimiento que Manda Mail con ProForma  (Fit0)                     |
+=========================================================================*/
PROCEDURE send_proforma_call  (errbuf            OUT VARCHAR2,
                               retcode           OUT VARCHAR2,
                               p_header_id       IN NUMBER,
                               p_mail_to         IN VARCHAR2);

END;
/