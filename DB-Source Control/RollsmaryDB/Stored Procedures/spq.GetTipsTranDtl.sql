SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTipsTranDtl](
	@pType varchar(10), --AGENT/STAFF
	@pAgentCodeIn VARCHAR(14) = '',
	@pUsrRID BIGINT = 0
	/*
		EXEC [spq].[GetTipsTranDtl] 'AGENT','1000010180',0
		EXEC [spq].[GetTipsTranDtl] 'STAFF','',1000000001
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
		[RowID]
      ,[wTipsTranRowID]
      ,[wType]
      ,[wAgentCodeIn]
      ,[wUsrRID]
	FROM [dbo].[eTipsTranDtl]
    WHERE 
		(@pType = 'AGENT' AND [wAgentCodeIn] = @pAgentCodeIn) OR
		(@pType = 'STAFF' AND [wUsrRID] = @pUsrRID)
END
GO
