SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[RS_APP_GetAgentMthPreIncome]
(
	@pAgentCodeInFrom VARCHAR(14),
	@pToCurrCode VARCHAR(3),
	@pErrCode INT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE 
	@sYearMthNow varchar(6) = CONVERT(varchar(6), GetDate(),112)
	--@sYearMthNow varchar(6) = '202305'

	CREATE TABLE #MthIncome (
		wCurrCodeCName NVARCHAR(5),
		wCurrCode VARCHAR(3),
		wTotCommOrg NUMERIC(18,4),
		wTotDrinkShareOrg NUMERIC(18,4),
		wTotDrinkNonShareOrg NUMERIC(18,4),
		wPaidComm NUMERIC(18,4)
	)

	CREATE TABLE #CurrList (
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)

	--Get result
	INSERT INTO #MthIncome
		EXEC [RollsMary].[spq].[GetAgentPointAndCommByYearMth] @pAgentCodeIn = @pAgentCodeInFrom, @pYearMth = @sYearMthNow

	--IF NOT EXISTS(SELECT 1 FROM #MthIncome)
	--BEGIN
	--	SET @pErrCode = 999
	--	RETURN;
	--END

	INSERT INTO #CurrList
		SELECT * from [RollsMary].[dbo].fnGetCurrList_All('', @pToCurrCode, @sYearMthNow, '')

	IF NOT EXISTS(SELECT 1 FROM #MthIncome)
	BEGIN
		SET @pErrCode = 1018
		RETURN;
	END


	INSERT INTO #MthIncome
		SELECT N'總數', 'ALL', ISNULL(SUM(ml.wTotCommOrg * cl.wFxRate_Mth), 0) AS wTotCommOrg, ISNULL(SUM(ml.wTotDrinkShareOrg * cl.wFxRate_Mth), 0) AS wTotDrinkShareOrg, ISNULL(SUM(ml.wTotDrinkNonShareOrg * cl.wFxRate_Mth), 0), ISNULL(SUM(ml.wPaidComm * cl.wFxRate_Mth), 0) 
			FROM #MthIncome ml
			INNER JOIN #CurrList cl
			ON ml.wCurrCode = cl.wCurrCode  
			AND cl.wToCurrCode = @pToCurrCode

	SELECT * FROM #MthIncome

	DROP TABLE IF EXISTS #MthIncome
	DROP TABLE IF EXISTS #CurrList
END


GO
