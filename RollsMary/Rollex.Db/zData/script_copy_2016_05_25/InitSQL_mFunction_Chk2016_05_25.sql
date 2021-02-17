--2015.11.25 之前的InitSQL Copy to zData/InitSQL2015_11_25
--下面加的Script(mFunction)是在這個Script的基礎上作出的修改  \zData\script_mFunction_mParam_v2db_2015_11_25.sql

UPDATE dbo.mFunction  SET wChkStaffCard = 'Y' WHERE mFunctionCd IN ('FXRATEDTL') AND wChkStaffCard = 'N' AND wActionType = 'INSERT'

UPDATE dbo.mFunction  SET wChkStaffCard = 'Y' WHERE mFunctionCd IN ('FXRATEDTL','COMPEXPSHAREDTL') AND wChkStaffCard = 'N' AND wActionType = 'UPDATE'

UPDATE dbo.mFunction  SET wChkStaffCard = 'Y' WHERE mFunctionCd IN ('FXRATEDTL','COMPEXPSHARELST') AND wChkStaffCard = 'N' AND wActionType = 'DELETE'