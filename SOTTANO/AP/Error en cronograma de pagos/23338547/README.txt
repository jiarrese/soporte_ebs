
==============================================================================
GDF: CHANGE GDF 19380682 SEL SCRIPT TO EXCLUE INVOICES WITH 100% AWT
==============================================================================

Update   - 23338547
Product  - Oracle Payables
Release  - R12
Platform - Generic Platform
Built    - MAY-24-2016 15:30:09

==============================================================================
Description
==============================================================================

1. Description

       Old Behavior
       -------------
       Incorrect update of payment_status_flag by GDF 19380682 for migrated
       invoice which has no payment. (100% awt)

       New Behaviour
       -------------
       Select script doesn't select 100% awt invoices.

