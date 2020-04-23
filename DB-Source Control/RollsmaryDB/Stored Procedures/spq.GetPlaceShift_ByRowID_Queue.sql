SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPlaceShift_ByRowID_Queue]
(
	/*Get所有Field，等於Select * from ePlaceShift where RowID = @pRowID
	  For Sync to Cali*/
	@pRowID bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	/*舊代碼   ePlaceShift _placeShift = pDb.ePlaceShifts.Where(c => c.RowID == _apiLog.wReferRID).FirstOrDefault();*/
	WITH cteAllPlaceShift AS (
	  SELECT eps.RowID,
		    eps.wCompNo,
		    eps.wCageCodeIn,
		    eps.wDate,
		    eps.wEndDateTime,
		    eps.wComplete,
		    eps.wUpdBy,
		    eps.wUpdDt FROM dbo.ePlaceShift AS eps
	  UNION ALL
	  SELECT vps.RowID,
		    vps.wCompNo,
		    vps.wCageCodeIn,
		    vps.wDate,
		    vps.wEndDateTime,
		    vps.wComplete,
		    vps.wUpdBy,
		    vps.wUpdDt FROM arch.vwPlaceShift AS vps
     )
	SELECT [RowID]
      ,[wCompNo]
      ,[wCageCodeIn]
      ,[wDate]
      ,[wEndDateTime]
      ,[wComplete]
      ,[wUpdBy]
      ,[wUpdDt]
	FROM cteAllPlaceShift
	WHERE RowID = @pRowID;
END
GO
