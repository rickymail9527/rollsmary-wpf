--[dbo].[mFloorPlan]
SELECT TOP 1 fp.wCageCodeIn,'>>',fp.wCageCodeIn,*
--Update fp SET fp.wCageCodeIn = mc.wCageCodeIn  
FROM mFloorPlan fp
INNER JOIN dbo.mCage mc
ON fp.wCompNo = mc.wCompNo

ALTER TABLE mFloorPlan
ALTER column wCageCodeIn [varchar](14) not NULL
