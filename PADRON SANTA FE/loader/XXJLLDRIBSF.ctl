-- +=====================================================================+   
-- |    Copyright (c) 2005 Oracle Argentina, Buenos Aires                | 
-- |                         All rights reserved.                        |   
-- +=====================================================================+   
-- |FILENAME                                                             |
-- |    XXJLLDRIBSF.ctl                                                  |
-- |                                                                     |
-- |DESCRIPTION                                                          |
-- |   Control File para cargar la tabla XX_JL_AR_IBSF_INV_TEMP          |
-- |                                                                     |
-- | SOURCE CONTROL                                                      |
-- |    Version: $Revision: 1.0 $                                        |
-- |    Fecha  : $Date: 2026/01/24 12:58:35 $                            |
-- |                                                                     |
-- |HISTORY                                                              |
-- |      Date           Name                                 Description|
-- |----------  -------------  ------------------------------------------|
-- |24/01/2026  JARRESE        Se modifica para cargar el formato nuevo  |   
-- +=====================================================================+ 
LOAD DATA
INFILE *
TRUNCATE
INTO TABLE XX_JL_AR_IBSF_CONT
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
( REGIME            CHAR
, PUBLICATION_DATE  DATE "DDMMYYYY"
, START_DATE        DATE "DDMMYYYY"
, END_DATE          DATE "DDMMYYYY"
, CUIT              CHAR
, CONTRIBUTOR_TYPE  CHAR
, ADD_FLAG          CHAR
, UPDATE_RATE_FLAG  CHAR
, RATE              INTEGER EXTERNAL "TO_NUMBER(:RATE,'9,99')/100"
, GROUP_NUMBER      CHAR
, CREATION_DATE     SYSDATE
)
