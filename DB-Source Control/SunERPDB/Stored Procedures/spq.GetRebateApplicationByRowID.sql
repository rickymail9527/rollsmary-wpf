SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRebateApplicationByRowID](
/*

*/
	@pRebateApplicationRid	BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT ra.RowID,
           ra.JsonContent,
		   aa.ExaminedBy,
		   aa.AgentCodeIn,
		   aa.RowID AS AgentAppRowID
	FROM dbo.RebateApplication ra 
	INNER JOIN dbo.AgentApplication AS aa ON aa.AppRID = ra.RowID AND aa.RecType = 'REBATE_APP'
	WHERE ra.RowID = @pRebateApplicationRid
END 




GO
