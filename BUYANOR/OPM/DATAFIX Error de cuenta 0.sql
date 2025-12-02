/* CURSOR CON LOS QUE HAY QUE ARREGLAR */ 

update (
SELECT x.*,
       x.ROWID,
       (SELECT DISTINCT TRANSACTION_ACCOUNT_ID
          FROM apps.gmf_xla_extract_lines y
         WHERE y.header_id = x.header_id AND y.TRANSACTION_ACCOUNT_ID != 0)
           ccid
  FROM apps.gmf_xla_extract_lines x
 WHERE     x.TRANSACTION_ACCOUNT_ID = 0
       AND header_id IN
               (SELECT header_id
                  FROM apps.gmf_xla_extract_headers geh
                 WHERE geh.transaction_id IN
                           (SELECT TRANSACTION_ID
                              FROM MTL_MATERIAL_TRANSACTIONS
                             WHERE TRANSACTION_ID IN
                                       (SELECT SOURCE_ID_INT_1
                                          FROM XLA.XLA_TRANSACTION_ENTITIES
                                         WHERE     ENTITY_ID IN
                                                       (SELECT ENTITY_ID
                                                          FROM XLA_ACCOUNTING_ERRORS
                                                         WHERE     APPLICATION_ID =
                                                                   555
                                                               AND message_number =
                                                                   95318
                                                               AND request_id =
                                                                   215512182) -- REEMPLAZAR CON EL REQUEST_ID DEL ULTIMO Programa Contable EJECUTADO
                                               AND APPLICATION_ID = 555)))
) set TRANSACTION_ACCOUNT_ID = ccid;


SELECT x.*,
       x.ROWID       
  FROM apps.gmf_xla_extract_lines x
 WHERE 1=1
       AND header_id IN
               (SELECT header_id
                  FROM apps.gmf_xla_extract_headers geh
                 WHERE geh.transaction_id IN
                           (SELECT TRANSACTION_ID
                              FROM MTL_MATERIAL_TRANSACTIONS
                             WHERE TRANSACTION_ID IN
                                       (SELECT SOURCE_ID_INT_1
                                          FROM XLA.XLA_TRANSACTION_ENTITIES
                                         WHERE     ENTITY_ID IN
                                                       (SELECT ENTITY_ID
                                                          FROM XLA_ACCOUNTING_ERRORS
                                                         WHERE     APPLICATION_ID =
                                                                   555
                                                               AND message_number =
                                                                   95318
                                                               AND request_id =
                                                                   215512182) -- REEMPLAZAR CON EL REQUEST_ID DEL ULTIMO Programa Contable EJECUTADO
                                               AND APPLICATION_ID = 555)));