
==============================================================================
PARTY ID COLUMN IN HZ_ORIG_SYS_REFERENCES TABLE IS NULL WHEN AN OSR IS UPDATED F
==============================================================================

Update   - 9912474
Product  - Trading Community
Release  - R12
Platform - Generic Platform
Built    - JUL-19-2010 10:04:08

Instructions For Applying This Patch
==============================================================================


Preparation Tasks
==============================================================================
The tasks in this section can be completed without taking any Applications
services or users offline.


There are no tasks to be performed in this section.


Pre-install Tasks
==============================================================================
You must shut down all Application tier services before performing the
tasks in this section.


There are no tasks to be performed in this section.


Apply The Patch
==============================================================================



There are no tasks to be performed in this section.


Post-install Tasks
==============================================================================
You must complete the tasks in this section before starting up Application
tier services.


There are no tasks to be performed in this section.


Finishing Tasks
==============================================================================
You may complete the tasks in this section at any time after the update,
without taking any services or users offline.


There are no tasks to be performed in this section.


Additional Information
==============================================================================



There are no tasks to be performed in this section.
==============================================================================
Description
==============================================================================

Summary
-------
This patch provides fix for bug 9912474 (PARTY ID COLUMN IN
HZ_ORIG_SYS_REFERENCES TABLE IS NULL WHEN AN OSR IS UPDATED FROM OCO UI)

Detail
------
1. Description
   This patch provides fix for bug 9912474. After this patch party_id in
HZ_ORIG_SYS_REFERENCES table will not be NULL when it is updated from Customers
Online Source System Update UI.

2. Pre-requisite or Co-requisite, which is not included with this patch:

  This patch is applicable to following Mini-pack
  R12.HZ.A

3. Patch Applicable for versions/releases:
  Please see the previous section 2.

4. Dependent Applications:
  None.

5. Patch to be applied:
  Server. Please run driver files.

6. Patch applicable only when a particular application installed:
  N/A

7. Pre-patch application steps
 1. Make sure the following version of the files are already installed

   ar 	patch/115/sql 	ARHMOSRB.pls  (120.28 OR
                                       120.28.12000000.2 OR
                                       120.28.12000000.3)

8. Post patch application steps
   1. Make sure the following version of the files are installed

   ar 	patch/115/sql 	ARHMOSRB.pls  120.28.12000000.4
9. Successful patch installation checks:
  Patch log file should not indicate any errors.

10.Target Mini-pack/Family Pack/Release
  12.1.4

11.Related Patches
  N/A

==============================================================================
Bugs Fixed
==============================================================================
The following bugs are fixed by this patch:

9912474 - PARTY ID COLUMN IN HZ_ORIG_SYS_REFERENCES TABLE IS NULL WHEN AN OSR IS UPDATED F


