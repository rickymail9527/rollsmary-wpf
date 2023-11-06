SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [spq].[GetPitRequestUpdatedInfo]

/*
	exec [spq].[GetPitRequestDtl] 10000000010017
*/

	@pPitTranRequestRID			BIGINT

AS
BEGIN
	SET NOCOUNT ON;

SELECT pr.RowID,
       pr.UUID,
	   pr.UpdBy,
	   pr.RecStatus
	FROM dbo.PitTranRequest pr
	WHERE pr.RowID = @pPitTranRequestRID 
END




GO
