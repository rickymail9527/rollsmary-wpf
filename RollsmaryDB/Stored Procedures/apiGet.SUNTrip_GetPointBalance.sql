SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNTrip_GetPointBalance] (
	@pAgentCodeIn VARCHAR(14)
/*
	Sun Trip Api
	GET即時全球1:1互換後可用積分

	此SP只作為取得當時月份(wYearMth)及授權人的原Agent
	取得後會在Coding中Call [spq].[GetAgentPointExp_V2]中取得積分

	SAMPLE: EXEC [apiGet].[SUNTrip_GetPointBalance] '1000010180'
*/
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	----DBML
	
	DECLARE @rtn TABLE (
		[wAgentCodeIn] VARCHAR(14),
		[wYearMth] VARCHAR(6)
		)

	SELECT *
	FROM @rtn r

	RETURN
	--*/

	DECLARE @sNow DATETIME2, @sYearMth VARCHAR(6), @sAgentCodeIn VARCHAR(14)

	SET @sNow = dbo.fnUTC8Now()

	--Get YearMth
	SELECT @sYearMth = msp.wYear + msp.wMonth 
	FROM dbo.mSettlePeriod msp
	WHERE msp.wCompNo = 95 AND @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	IF @sYearMth IS NULL
	BEGIN
		SELECT TOP 1 @sYearMth = msp.wYear + msp.wMonth
		FROM dbo.mSettlePeriod msp
		WHERE msp.wCompNo = 95
		ORDER BY msp.wEndDateTime DESC
	END

	--Get AgentCodeIn
	SELECT @sAgentCodeIn = CASE WHEN ma.wType = 'AGENT' THEN ma.wAgentCodeIn ELSE ma.wUpLvlAgentCodeIn END
	FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	--Return
	SELECT
		@sAgentCodeIn AS wAgentCodeIn,
		@sYearMth AS wYearMth
END


GO
