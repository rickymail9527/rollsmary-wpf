--2015.07.20 之前的InitSQL Copy to zData/InitSQL2015_07_20
--下面加的Script(mFunction)是在這個Script的基礎上作出的修改  \zData\script_mFunction2015_07_20_v2db.sql

UPDATE mFunction SET wChkStaffCard = 'Y' WHERE wActionType = 'UPDATE' AND wChkStaffCard = 'N' AND wFunctionCd IN ('FOREIGNTOUR','FOREIGNTOURDTL','BONUSPOINTSDTL','PROFILE','PRINTOUTBASE')

UPDATE mFunction SET wChkStaffCard = 'Y' WHERE wActionType = 'DELETE' AND wChkStaffCard = 'N' AND wFunctionCd IN ('FOREIGNTOURDTL')

UPDATE mFunction SET wChkStaffCard = 'Y' WHERE wActionType = 'INSERT' AND wChkStaffCard = 'N' AND wFunctionCd IN ('IOUWARNLST','IOUWARNLST_Y','IOUWARNLST_F')

UPDATE mFunction SET wChkStaffCard = 'Y' WHERE wActionType = 'SEARCH' AND wChkStaffCard = 'N' AND wFunctionCd IN ('COUNTERBAL','OPERATIONCOUNTERBAL')

UPDATE mfunction SET wChkStaffCard = 'Y' WHERE wActionType = 'PRINT' AND wChkStaffCard = 'N' AND wFunctionCd IN ('PRINTOUTBASE')