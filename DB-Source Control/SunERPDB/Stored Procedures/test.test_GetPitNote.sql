SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[test_GetPitNote]
/*demo 
demo 20*/
	@pAgentCodeIn VARCHAR(14) = '',
	@pCompNo		INT = 0,
	@pCageCodeIn	VARCHAR(14) = '',
	@pRecStatus		CHAR(1) = 'N' -- N - All / A - Active / T - Terminate

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
    @sCompNo INT = @pCompNo,
    @sCageCodeIn VARCHAR(14) = @pCageCodeIn,
	@sRecStatus CHAR(1) = @pRecStatus

	/*
DECLARE @sResult TABLE
(
    RowID BIGINT,
    CompNo INT,
    CageCodeIn VARCHAR(14),
    CrtTimestamp DATETIME2(7),
    AgentCodeIn VARCHAR(14),
	AgentCodeDisplay VARCHAR(14),
    RecStatus CHAR(1),
    Remark NVARCHAR(2000),
    UpdBy BIGINT,
	CageName NVARCHAR(30),
	UpdByName NVARCHAR(100),
    UpdDT DATETIME2(7)
)
	--*/

	SELECT 
		pn.RowID,
		pn.CompNo,
        pn.CageCodeIn,		
		pn.CrtTimestamp,
		pn.AgentCodeIn,
		ma.wAgentCode_Display AS AgentCodeDisplay,
        pn.RecStatus,
		pn.Remark,
        pn.UpdBy,
		mc.wCName AS CageName,
		ISNULL(mu.wCName, N'') AS UpdByName,
        pn.UpdDT
	FROM dbo.PitNote pn
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = pn.AgentCodeIn
	INNER JOIN RollsMary.dbo.mCage mc
		ON mc.wCageCodeIn = pn.CageCodeIn
		AND mc.wCompNo = pn.CompNo
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = pn.UpdBy
	WHERE 
		(@sCompNo = 0 OR pn.CompNo = @sCompNo)
		AND (@sCageCodeIn = '' OR pn.CageCodeIn = @sCageCodeIn)
		AND (@sAgentCodeIn = '' OR pn.AgentCodeIn = @sAgentCodeIn)
		AND (@sRecStatus = 'N' OR pn.RecStatus = @sRecStatus )
	
END


GO
