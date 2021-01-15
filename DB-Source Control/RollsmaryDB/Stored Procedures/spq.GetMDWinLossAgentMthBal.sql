SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetMDWinLossAgentMthBal] (
	
		@pYear varchar(4),
		@pAgentCodeIn varchar(14),
		@pLineGrp varchar(14)	
)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED


	
	----For DBML
	--DECLARE @ResultData TABLE
	--(
	--	wAgentCodeIn VARCHAR(14),
	--	wYear  VARCHAR(4),
	--	wMonth INT,
	--	wBalance Numeric(18,4),
	--	wStoreAmt Numeric(18,4),
	--	wStoreCnt INT,
	--	wDrawAmt Numeric(18,4),
	--	wDrawCNT INT
		
	--)

	--SELECT * FROM @ResultData
	--RETURN

	


	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate        
	exec spq.GetCurrList 'HKD', '', '', ''

	;With cteMthBal AS(
		SELECT wAgentCodeIn, wYear, wMonth, SUM(wStoreCashChip * cr.wFxRate) AS wBalance
		FROM mAgentMthBal mb
		INNER JOIN #tmpCurrRate cr
		ON mb.wCurrCode = cr.wToCurrCode
		WHERE wYear = @pYear AND wAgentCodeIn = @pAgentCodeIn
		GROUP BY wAgentCodeIn, wYear, wMonth
	),
	cteMthBalDtl AS (
		SELECT wAgentCodeIn, wYear, wMonth, 
		SUM((CASE WHEN wTranType = 'CS' THEN wStoreCashChip ELSE 0 END) * cr.wFxRate) AS wStoreAmt,
		SUM((CASE WHEN wTranType = 'CR' THEN wStoreCashChip ELSE 0 END) * cr.wFxRate) * -1 AS wDrawAmt,
		SUM(CASE WHEN wTranType = 'CS' THEN wTranCount ELSE 0 END) AS wStoreCnt,
		SUM(CASE WHEN wTranType = 'CR' THEN wTranCount ELSE 0 END) AS wDrawCnt
		FROM mAgentmthBalDtl mb
		INNER JOIN #tmpCurrRate cr
		ON mb.wCurrCode = cr.wToCurrCode
		WHERE wYear = @pYear AND wAgentCodeIn = @pAgentCodeIn
		GROUP BY wAgentCodeIn, wYear, wMonth
		
	)
	SELECT mb.wAgentCodeIn, mb.wYear, Cast(mb.wMonth AS INT) AS wMonth, ROUND(mb.wBalance, 0) AS wBalance,  ROUND(dtl.wStoreAmt,0) AS wStoreAmt, dtl.wStoreCnt, ROUND(dtl.wDrawAmt,0) AS wDrawAmt, dtl.wDrawCnt
	FROM cteMthBal mb
	INNER JOIN cteMthBalDtl dtl
	ON dtl.wAgentCodeIN = mb.wAgentCodeIn AND dtl.wYear = mb.wYear AND dtl.wMonth = mb.wMonth
	
	
	IF object_id('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
 
END



GO
