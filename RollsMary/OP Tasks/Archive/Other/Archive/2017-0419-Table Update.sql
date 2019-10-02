USE RollsMary

declare @sContext_info varbinary(128)
set @sContext_info = cast('skipTableLog' as varbinary(128))
set Context_info @sContext_info

SELECT TOP 10 * 
--update aa set wCageCodeIn = mc.wCageCodeIn 
FROM mFloorPlan aa INNER JOIN dbo.mCage mc ON aa.wCompNo = mc.wCompNo

SELECT TOP 10 * 
--update aa set wCageCodeIn = mc.wCageCodeIn 
FROM mAgentBalRollingMth aa INNER JOIN dbo.mCage mc ON aa.wCompNo = mc.wCompNo


SELECT * 
--UPDATE ect SET ect.wCageCodeIn = mc.wCageCodeIn
FROM dbo.eCreditTran ect INNER JOIN dbo.mCage mc ON ect.wCompNo = mc.wCompNo AND mc.wCageCode = '001'
WHERE ect.wCageCodeIn != mc.wCageCodeIn