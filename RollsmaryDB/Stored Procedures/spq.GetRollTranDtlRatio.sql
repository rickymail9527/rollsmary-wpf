SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTranDtlRatio]
	@pReferRID bigint
AS
BEGIN
	SELECT [RowID]
		  ,[wReferRID]
		  ,[wRollTypeCode]
		  ,[wRollInput]
		  ,[wRollRatio]
		  ,[wRatio]
		  ,[wUpdBy]
		  ,[wUpdDt]
	  FROM [dbo].[eRollTranDtlRatio] WHERE wReferRID = @pReferRID
	  ORDER BY wRollTypeCode DESC
END

GO
