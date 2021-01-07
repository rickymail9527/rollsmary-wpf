SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetTelbAgentByAgentCode] (
	/* 
		exec spqGetTelbAgentByAgentCode N'AA1'		
	*/
	@pAgentCode AS NVARCHAR(40)
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sCnt INT = 0
	DECLARE @sDateCurr DATE
	DECLARE @sAgentCodeIn VARCHAR(14)
	DECLARE @sTelebetCurrCode AS VARCHAR(3)
	DECLARE @sTotChipBAmount NUMERIC(18, 4)

	--------------------------------------------------------------------------------------
	--Get Agent by wAgentCode
	SELECT TOP 1 @sAgentCodeIn = ma.wAgentCodeIn
	FROM dbo.mAgent ma
	WHERE (CASE WHEN isnull(ma.wAgentCode_Old, '') = '' THEN ma.wAgentCode ELSE ma.wAgentCode_Old END = @pAgentCode)
		AND ma.wType = 'AGENT'
		AND ma.wStatus = 'A'

	--------------------------------------------------------------------------------------
	--Check is not game operator
	SELECT @sCnt = COUNT(*)
	FROM dbo.mTelebetComp mtc
	WHERE mtc.wAgentCodeIn = @sAgentCodeIn

	--------------------------------------------------------------------------------------
	--Get agent telebet settle currency
	SELECT @sTelebetCurrCode = isnull(ma.wTelebetCurrCode, 'CNY')
	FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @sAgentCodeIn
		AND ma.wType = 'AGENT'
		AND ma.wStatus = 'A'

	SELECT @sDateCurr = MAX(mcp.wDate)
	FROM dbo.mCurrencyPeriod mcp
	WHERE mcp.wToCurrCode = @sTelebetCurrCode

	--------------------------------------------------------------------------------------
	--Get chipB amount
	SELECT @sTotChipBAmount = SUM(ISNULL(mab.wStoreCashChip, 0) * cl.wFxRate)
	FROM dbo.mAgentBal mab
	LEFT JOIN dbo.mCurrencyPeriod cl
		ON isnull(mab.wCurrCode, 'CNY') = cl.wCurrCode
			AND cl.wToCurrCode = 'CNY'
			AND cl.wType = 'DATE'
			AND cl.wDate = @sDateCurr
	WHERE mab.wAgentCodeIn = @sAgentCodeIn

	SELECT *
	FROM dbo.mAgentBal mab
	LEFT JOIN dbo.mCurrencyPeriod cl
		ON mab.wCurrCode = cl.wCurrCode
			AND cl.wToCurrCode = 'CNY'
			AND cl.wType = 'DATE'
			AND cl.wDate = @sDateCurr
	WHERE mab.wAgentCodeIn = @sAgentCodeIn

	--------------------------------------------------------------------------------------
	-- Return result.
	SELECT ma.RowID,
		ma.wCName,
		ma.wAgentCodeIn,
		ma.wAgentCode,
		@sTelebetCurrCode AS wTelebetCurrCode,
		CASE WHEN @sCnt > 0 THEN 'Y' ELSE 'N' END AS wIsGameOp,
		ma.wIsSysTelbPw,
		@sTotChipBAmount AS wTotChipBAmount
	FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @sAgentCodeIn
		AND ma.wType = 'AGENT'
		AND ma.wStatus = 'A'
END
GO
