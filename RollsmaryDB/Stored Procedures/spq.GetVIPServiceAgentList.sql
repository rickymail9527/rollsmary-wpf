SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetVIPServiceAgentList] (
	    @pTableRowId BIGINT,
		@pTableName VARCHAR(20)

)


AS
BEGIN
	SET NOCOUNT ON

	SELECT vs.RowID, vs.wTableRid, vs.wTableName, vs.wAgentCodeIn, ag.wAgentCode, ag.wAgentCode_Old,
	ag.wAgentCode_Display, ag.wCName AS wAgentCName
	FROM dbo.eVIPServiceAgent vs
	INNER JOIN mAgent ag
	ON ag.wAgentCodeIn = vs.wAgentCodeIn
	WHERE wTableName = @pTableName 
	AND vs.wTableRid = @pTableRowId


	
	
	
END



GO
