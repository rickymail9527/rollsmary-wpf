SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCentreRatio]
(
	@pBatchGuid VARCHAR(30)
)
AS
BEGIN

	   SELECT RowID,
       wBatchGuid,
       wRollTypeCode,
       wRollKey,
       wRatio ,
	   wRollKeyReal
	   FROM dbo.eRollingCentreRatio 
	   WHERE wBatchGuid = @pBatchGuid

END


GO
