SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GeteSettleTranAdditionalFee]
(
/*
	/****** Sample  ******/

	EXEC [spq].[GeteSettleTranAdditionalFee] 0, '202001' ,'' ,'' ,999,1,19



*/

	@pRowID			BIGINT = 0,
	@pYearMth		VARCHAR(6) = '',
	@pCurrCode		VARCHAR(3) = '',
	@pAgentCodeIn	VARCHAR(14) = '',

	@pTop			BIGINT = 99999,
	@pPageNum		INT = 1,
	@pPageSize		INT = 99999
)
AS
BEGIN

	IF 1 = 0
	BEGIN
		DECLARE  @sRtnLst AS TABLE
		( 
			wRecordCount 		BIGINT, 
			RowID				BIGINT,
			wYearMth			VARCHAR(6),
			wAgentCodeIn		VARCHAR(14),
			wAgentCode			NVARCHAR(20),
			wAgentCode_Old		NVARCHAR(20),
			wAgentCode_Display	NVARCHAR(30),
			wAgentCode_Src		NVARCHAR(20),
			wAgentType			VARCHAR(15),
			wCName				NVARCHAR(50),
			wCurrCode			VARCHAR(3),
			wAmount				NUMERIC(18,4),
			wTotSetAmt			NUMERIC(18,4),
			wUpdBy				BIGINT,
			wUpdByCName			NVARCHAR(30),
			wUpdDt				DATETIME2(7),
			wAdditionalFee		NUMERIC(18,4),
			wTotAdditionalFee	NUMERIC(18,4)
		);


		SELECT * FROM @sRtnLst srt RETURN; --dbml
	END
	---------------------------------------------------------------------------------------------------------------------
	--匯率
	CREATE TABLE #tmpCurrRate
	(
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
	---------------------------------------------------------------------------------------------------------------------

	--匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('', 'HKD', NULL, '')

	---------------------------------------------------------------------------------------------------------------------

	CREATE TABLE #sReturnTable
	(
		wRecordCount 		BIGINT, 
		RowID				BIGINT,
		wYearMth			VARCHAR(6),
		wAgentCodeIn		VARCHAR(14),
		wAgentCode			NVARCHAR(20),
		wAgentCode_Old		NVARCHAR(20),
		wAgentCode_Display	NVARCHAR(30),
		wAgentCode_Src		NVARCHAR(20),
		wAgentType			VARCHAR(15),
		wCName				NVARCHAR(50),
		wCurrCode			VARCHAR(3),
		wAmount				NUMERIC(18,4),
		wTotSetAmt			NUMERIC(18,4),
		wUpdBy				BIGINT,
		wUpdByCName			NVARCHAR(30),
		wUpdDt				DATETIME2(7),
		wAdditionalFee		NUMERIC(18,4),
		wTotAdditionalFee	NUMERIC(18,4)
	)

	
	
	INSERT INTO #sReturnTable 
	SELECT TOP(@pTop) 
			0 AS wRecordCount,
			estaf.RowID,
			estaf.wYearMth,
			estaf.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Old,
			ma.wAgentCode_Display,
			ma.wAgentCode_Src,
			ma.wAgentType,
			ma.wCName,
			estaf.wCurrCode,
			estaf.wAmount,
			estaf.wTotSetAmt,
			estaf.wUpdBy,
			mu.wCName AS wUpdByCName,
			estaf.wUpdDt,
			(estaf.wAmount - estaf.wTotSetAmt),
			0 AS wTotAdditionalFee
	FROM RollsMary.dbo.eSettleTranAdditionalFee	estaf
	LEFT JOIN RollsMary.dbo.mAgent ma ON estaf.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = estaf.wUpdBy
	WHERE (estaf.RowID = @pRowID OR ISNULL(@pRowID, 0) = 0)
		AND  (estaf.wYearMth = @pYearMth OR ISNULL(@pYearMth, '') = '')
		AND  (estaf.wCurrCode = @pCurrCode OR ISNULL(@pCurrCode, '') = '')
		AND  (estaf.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')

	UPDATE #sReturnTable
	SET wTotAdditionalFee  = (SELECT SUM((srt.wAmount - srt.wTotSetAmt)* curr.wFxRate) 
								FROM #sReturnTable srt LEFT JOIN #tmpCurrRate curr ON srt.wCurrCode = curr.wCurrCode),
		wRecordCount = (SELECT count (estaf.RowID) FROM RollsMary.dbo.eSettleTranAdditionalFee estaf 
								WHERE (estaf.RowID = @pRowID OR ISNULL(@pRowID, 0) = 0)
								AND  (estaf.wYearMth = @pYearMth OR ISNULL(@pYearMth, '') = '')
								AND  (estaf.wCurrCode = @pCurrCode OR ISNULL(@pCurrCode, '') = '')
								AND  (estaf.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = ''))


	SELECT * FROM #sReturnTable srt
	ORDER BY srt.RowID DESC
				OFFSET @pPageSize * (@pPageNum - 1) ROWS
			FETCH NEXT @pPageSize ROWS ONLY  


	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
	IF OBJECT_ID('tempdb..#sReturnTable') IS NOT NULL
		DROP TABLE #sReturnTable

END
 
GO
