SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentProfileOverdueMarkerSet] (
	@pAgentCodeIn VARCHAR(14) = ''

	/*
	 2019-07-05 OverIOUAmt界面以萬為單位，所以返回时除以10000
	 2019-07-12 RowID如果是NULL, 返回時會SET做0

	exec [spq].[GetAgentProfileOverdueMarkerSet] '1000010237'
	*/
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT TOP 1 
		ISNULL(apoms.RowID, 0) AS RowID,
        ma.wAgentCodeIn AS AgentCodeIn,
        ISNULL(apoms.IsOverdueMarkerNotify, 'N') AS IsOverdueMarkerNotify,
        ISNULL(apoms.IOUOverdueDay, 0) AS IOUOverdueDay,
        ISNULL(apoms.OverIOUAmt, 0)/10000 AS OverIOUAmt,
        ISNULL(apoms.IsChipBNotify, 'N') AS IsChipBNotify,
        ISNULL(apoms.IsReturnIOUNotify, 'N') AS IsReturnIOUNotify,
        ISNULL(apoms.IsCashInRolling, 'N') AS IsCashInRolling
	FROM RollsMary.dbo.mAgent ma
	LEFT JOIN dbo.AgentProfileOverdueMarkerSet apoms
		ON apoms.AgentCodeIn = ma.wAgentCodeIn 
		AND apoms.RecStatus = 'A'
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

END



GO
