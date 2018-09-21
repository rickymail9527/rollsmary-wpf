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
	SELECT [RowID]
      ,[wCompNo]
      ,[wCageCodeIn]
      ,[wDate]
      ,[wEndDateTime]
      ,[wComplete]
      ,[wUpdBy]
      ,[wUpdDt]
	FROM [dbo].[ePlaceShift]
	WHERE RowID = @pRowID;
END