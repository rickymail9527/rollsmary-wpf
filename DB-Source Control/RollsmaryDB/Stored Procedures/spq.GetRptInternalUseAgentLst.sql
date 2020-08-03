SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptInternalUseAgentLst]
 -- EXEC spq.GetRptInternalUseAgentLst
	--(
	--	@pAgentCodeIn VARCHAR(14) = null
	--)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	SELECT
		ma.wAgentCodeIn,
		ma.wAgentCode,
		ma.wCName
	FROM dbo.mAgent ma
	INNER JOIN	dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
	WHERE mae.wInternalUse = 'Y'
END
GO
