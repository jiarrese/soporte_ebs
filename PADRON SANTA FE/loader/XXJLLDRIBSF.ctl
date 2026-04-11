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
-- |    Version: $Revision: 1.4 $                                        |
-- |    Fecha  : $Date: 2026/04/01 00:00:00 $                            |
-- |                                                                     |
-- |HISTORY                                                              |
-- |      Date           Name                                 Description|
-- |----------  -------------  ------------------------------------------|
-- |24/01/2026  JARRESE        Se modifica para cargar el formato nuevo  |
-- |24/02/2026  NACHO          Fix compat SQL*Loader 10.1, WHEN clause   |
-- |01/04/2026  JARRESE        Cambio formato posicional a delimitado ;  |
-- |01/04/2026  JARRESE        Fix reset pos R: POSITION(*) TERMINATED   |
-- +=====================================================================+
OPTIONS (SKIP=1)
LOAD DATA
INFILE *
TRUNCATE

-- ==========================================================
-- PERCEPCIONES (P)  -> campo 8 (RATE) y campo 10 (GROUP_NUMBER)
-- Uso POSITION(1)/POSITION(*) + TERMINATED BY para forzar
-- reset al inicio del registro en cada INTO TABLE
-- ==========================================================
INTO TABLE XX_JL_AR_IBSF_CONT
TRAILING NULLCOLS
(
  REGIME            CONSTANT 'P',

  PUBLICATION_DATE  POSITION(1)   CHAR TERMINATED BY ';'  "TO_DATE(:PUBLICATION_DATE,'DDMMYYYY')",
  START_DATE        POSITION(*)   CHAR TERMINATED BY ';'  "TO_DATE(:START_DATE,'DDMMYYYY')",
  END_DATE          POSITION(*)   CHAR TERMINATED BY ';'  "TO_DATE(:END_DATE,'DDMMYYYY')",
  CUIT              POSITION(*)   CHAR TERMINATED BY ';',
  CONTRIBUTOR_TYPE  POSITION(*)   CHAR TERMINATED BY ';',
  ADD_FLAG          POSITION(*)   CHAR TERMINATED BY ';',
  UPDATE_RATE_FLAG  POSITION(*)   CHAR TERMINATED BY ';',

  RATE              POSITION(*)   CHAR TERMINATED BY ';'
                    "to_number(replace(trim(:RATE),',','.'),'999999D999','NLS_NUMERIC_CHARACTERS=.,')",

  X_RATE_R          FILLER POSITION(*) CHAR TERMINATED BY ';',

  GROUP_NUMBER      POSITION(*)   CHAR TERMINATED BY ';',

  X_GROUP_R         FILLER POSITION(*) CHAR TERMINATED BY ';',
  X_NAME            FILLER POSITION(*) CHAR TERMINATED BY ';',

  CREATION_DATE     SYSDATE
)
-- ==========================================================
-- RETENCIONES (R)  -> campo 9 (RATE) y campo 11 (GROUP_NUMBER)
-- POSITION(1) resetea al byte 1 del registro para esta seccion
-- ==========================================================
INTO TABLE XX_JL_AR_IBSF_CONT APPEND
TRAILING NULLCOLS
(
  REGIME            CONSTANT 'R',

  PUBLICATION_DATE  POSITION(1)   CHAR TERMINATED BY ';'  "TO_DATE(:PUBLICATION_DATE,'DDMMYYYY')",
  START_DATE        POSITION(*)   CHAR TERMINATED BY ';'  "TO_DATE(:START_DATE,'DDMMYYYY')",
  END_DATE          POSITION(*)   CHAR TERMINATED BY ';'  "TO_DATE(:END_DATE,'DDMMYYYY')",
  CUIT              POSITION(*)   CHAR TERMINATED BY ';',
  CONTRIBUTOR_TYPE  POSITION(*)   CHAR TERMINATED BY ';',
  ADD_FLAG          POSITION(*)   CHAR TERMINATED BY ';',
  UPDATE_RATE_FLAG  POSITION(*)   CHAR TERMINATED BY ';',

  X_RATE_P          FILLER POSITION(*) CHAR TERMINATED BY ';',

  RATE              POSITION(*)   CHAR TERMINATED BY ';'
                    "to_number(replace(trim(:RATE),',','.'),'999999D999','NLS_NUMERIC_CHARACTERS=.,')",

  X_GROUP_P         FILLER POSITION(*) CHAR TERMINATED BY ';',

  GROUP_NUMBER      POSITION(*)   CHAR TERMINATED BY ';',

  X_NAME            FILLER POSITION(*) CHAR TERMINATED BY ';',

  CREATION_DATE     SYSDATE
)