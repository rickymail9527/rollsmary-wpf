SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCompSummaryTotal_AppsPay_Offline]
( 
	@pCompNo		INT = 10,
	@pCageCodeIn	VARCHAR(14) = '1000000001'
)
WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	
	----for edmx
	--DECLARE @sRtnLst TABLE
	--(
	--	wCompNo int, 
	--	wCageCodeIn Varchar(14),		
	--	wTotalAppsPay NUMERIC(19, 4)  NOT NULL
	--);
	--Select * from @sRtnLst;
	--return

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

	DECLARE 
    	@sCompNo INT,       
		@sCageCodeIn VARCHAR(14),  
        @sYear VARCHAR(4), 
        @sMonth VARCHAR(2),
		@sYearMth VARCHAR(6)
	
	------------------------------------------------------------------------------------
	DECLARE @sDate DATETIME, @sBase INT, @sPeriodCodeIn VARCHAR(14)
	
	---
	SET @sBase = 10000;
	SET @sCompNo = @pCompNo;
	SET @sCageCodeIn = @pCageCodeIn

	IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.eCompshift WITH(INDEX(PI_eCompShift01)) WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn) > 0)
		BEGIN
			SELECT TOP 1 @sDate=wDate FROM RollsMary_Offline.dbo.eCompshift WITH(INDEX(PI_eCompShift01)) 
			WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn ORDER BY wCompNo, wCageCodeIn, wDate DESC, wShift DESC	    
		END
	ELSE
		BEGIN
			SELECT TOP 1 @sDate=wDate FROM RollsMary.dbo.eCompshift WITH(INDEX(PI_eCompShift01)) 
			WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn ORDER BY wCompNo, wCageCodeIn, wDate DESC, wShift DESC	    
		END

	IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.mSettlePeriod WITH(INDEX(PI_mSettlePeriod01)) WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND wStartDate <= @sDate AND wEndDate >= @sDate) > 0)
		BEGIN
			SELECT @sYear = wYear, @sMonth = wMonth FROM RollsMary_Offline.dbo.mSettlePeriod WITH(INDEX(PI_mSettlePeriod01)) 
			WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND wStartDate <= @sDate AND wEndDate >= @sDate
		END
	ELSE
		BEGIN
			SELECT @sYear = wYear, @sMonth = wMonth FROM RollsMary.dbo.mSettlePeriod WITH(INDEX(PI_mSettlePeriod01)) 
			WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND wStartDate <= @sDate AND wEndDate >= @sDate	    
		END

	SET @sYearMth = @sYear + @sMonth

	INSERT INTO #tmpCurrRate 
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', @sYearMth, '')
	
	;WITH cteAllWriteChipTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wCashChip, wNNChip, wTranType, wStatus, wUpdBy, wCurrCode FROM RollsMary_Offline.dbo.eChipTran AS ect WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wCashChip, wNNChip, wTranType, wStatus, wUpdBy, wCurrCode FROM RollsMary_Offline.arch.vwChipTran AS vct WITH (NOLOCK) 
	), cteAllReadChipTran AS (
		SELECT ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wCashChip, ect.wNNChip, ect.wTranType, ect.wStatus, ect.wUpdBy, ect.wCurrCode FROM RollsMary.dbo.eChipTran AS ect WITH (NOLOCK)
		LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = ect.RowID
		WHERE wct.RowID IS NULL
		UNION ALL
		SELECT vct.RowID, vct.wCompNo, vct.wCageCodeIn, vct.wCashChip, vct.wNNChip, vct.wTranType, vct.wStatus, vct.wUpdBy, vct.wCurrCode FROM arch.vwChipTran AS vct WITH (NOLOCK) 
		LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = vct.RowID
		WHERE wct.RowID IS NULL
	), cteAllChipTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wCashChip, wNNChip, wTranType, wStatus, wUpdBy, wCurrCode FROM cteAllWriteChipTran
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wCashChip, wNNChip, wTranType, wStatus, wUpdBy, wCurrCode FROM cteAllReadChipTran 
	)
	SELECT 
		c.wCompNo, 
		c.wCageCodeIn, 
		SUM((ISNULL(wCashChip,0)+ISNULL(wNNCHip,0)) * CASE WHEN c.wTranType='CS' THEN 1 ELSE -1 END * tcr.wFxRate)/@sBase AS wTotalAppsPay
	FROM cteAllChipTran c WITH (NOLOCK)
	INNER JOIN #tmpCurrRate tcr
		ON tcr.wCurrCode = c.wCurrCode
	WHERE 
		c.wCompNo=@pCompNo 
		AND c.wCageCodeIn = @pCageCodeIn
		AND c.wStatus = 'O' 	 
		AND c.wUpdBy = 100000001
	GROUP BY c.wCompNo, c.wCageCodeIn

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
END

GO
