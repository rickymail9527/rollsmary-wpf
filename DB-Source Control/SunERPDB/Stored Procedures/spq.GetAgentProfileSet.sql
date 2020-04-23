SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentProfileSet] (
	@pAgentCodeIn VARCHAR(14) = ''

	/*
	exec [spq].[GetAgentProfileSet] '1000010180'
	*/
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sIsShareHolder VARCHAR(1) = 'N'

	IF EXISTS (
			SELECT 1
			FROM RollsMary.dbo.mAgentBal mab
			WHERE mab.wAgentCodeIn = @pAgentCodeIn
				AND (
					mab.wCapitalAmt > 0
					OR mab.wForeignCapitalAmt > 0
					)
			)
	BEGIN
		SET @sIsShareHolder = 'Y'
	END

	SELECT TOP 1 
		@sIsShareHolder AS IsShareHolder,
		ma.wAgentCodeIn AS AgentCodeIn,
        ISNULL(aps.EnableAppsSetting, 'Y') AS EnableAppsSetting
	FROM RollsMary.dbo.mAgent ma
	LEFT JOIN dbo.AgentProfileSet aps
		ON aps.AgentCodeIn = ma.wAgentCodeIn
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

END



GO
