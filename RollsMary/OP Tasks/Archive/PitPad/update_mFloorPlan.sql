IF (SELECT COUNT(RowID) FROM dbo.mFloorPlan WHERE wType='PLACE_SEAT' AND wObjectId >=4 AND wObjectId <=8 
  AND wRefRID in(SELECT DISTINCT wRefRID FROM dbo.mFloorPlan WHERE wObjectId = 4)) > 0 
BEGIN
	UPDATE dbo.mFloorPlan SET wObjectId = wObjectId + 1 WHERE wType='PLACE_SEAT' AND wObjectId >=4 AND wObjectId <=8 
	  AND wRefRID in(SELECT DISTINCT wRefRID FROM dbo.mFloorPlan WHERE wObjectId = 4)
END
