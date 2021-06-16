SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentLookUpItemByRowID]
(
	@pRowID		BIGINT
)
AS
BEGIN
	SELECT 
		lui.RowID,
		lui.RecType,
		lui.RecCode,
		ISNULL(ma.wAgentCode_Old, '') AS AgentCode_Old,
		lui.SeqNo,
		lui.Title,
		lui.RecDesc,
		lui.RecStatus,
		lui.UpdBy,
		lui.UpdDT,
		lui.UserLineGrp,
		lui.ParentCode,
		lui.CanEdit,
		lui.CanSelect
	FROM 
		dbo.LookUpItem lui
	LEFT JOIN
		RollsMary.dbo.mAgent ma
	ON
		lui.RecCode = ma.wAgentCodeIn
	WHERE
		lui.RowID = @pRowID
END

GO
