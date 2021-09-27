SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettlePeriod_ByRowID_Queue]
(
	/*Get所有Field，  mSettlePeriod 
		For sync to Cali*/
	@pRowID bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	/*舊代碼 mSettlePeriod _settlePeriod = pDb.mSettlePeriods.Where(c => c.RowID == _apiLog.wReferRID).FirstOrDefault();*/
	SELECT [RowID]
      ,[wCompNo]
	  ,[wCageCodeIn]
      ,[wPeriodCodeIn]
      ,[wYear]
      ,[wMonth]
      ,[wPeriod]
      ,[wStartDate]
      ,[wEndDate]
      ,[wStartDateTime]
      ,[wEndDateTime]
      ,[wUpdBy]
      ,[wUpdDt]
	FROM [dbo].[mSettlePeriod]
	WHERE RowID = @pRowID;
END
GO
