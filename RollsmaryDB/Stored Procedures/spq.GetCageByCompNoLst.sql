SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCageByCompNoLst]
	@pCompNo int
AS
BEGIN
	SELECT 
	   [RowID]
      ,[wCompNo]
      ,[wCageCode]
      ,[wCageCodeIn]
      ,[wCName]
      ,[wEName]
      ,[wStatus]
      ,[wTerminateDate]
      ,[wUpdBy]
      ,[wUpdDt]
	FROM [dbo].[mCage]
	WHERE wCompNo = @pCompNo AND wStatus = 'A'
END
GO
