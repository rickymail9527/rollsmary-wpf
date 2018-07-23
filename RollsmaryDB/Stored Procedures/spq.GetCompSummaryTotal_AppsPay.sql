SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompSummaryTotal_AppsPay]
( 
	@pCompNo		INT = 10,
	@pCageCodeIn	VARCHAR(14) = '1000000001'
)
WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	--/*
	--for edmx
	--DECLARE @sRtnLst TABLE
	--(
	--	wCompNo int, 
	--	wCageCodeIn Varchar(14),		
	--	wTotalAppsPay NUMERIC(19, 4)  NOT NULL
	--);
	--Select * from @sRtnLst;
	--*/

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
    	@sCompNo int,       
		@sCageCodeIn VARCHAR(14),  
        @sYear varchar(4), 
        @sMonth varchar(2),
		@sYearMth varchar(6)
	
	------------------------------------------------------------------------------------
	Declare @sDate datetime, @sBase INT, @sPeriodCodeIn varchar(14)
	
	---
	SET @sBase = 10000;
	set @sCompNo = @pCompNo;
	SET @sCageCodeIn = @pCageCodeIn

	select top 1 @sDate=wDate from eCompshift with(index(PI_eCompShift01)) 
	Where wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn order by wCompNo, wCageCodeIn, wDate desc, wShift desc

	Select @sYear = wYear, @sMonth = wMonth from mSettlePeriod with(index(PI_mSettlePeriod01)) 
	Where wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn And wStartDate <= @sDate And wEndDate >= @sDate

	SET @sYearMth = @sYear + @sMonth

	INSERT INTO #tmpCurrRate 
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', @sYearMth, '')
	
	;WITH cteAllChipTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wCashChip, wNNChip, wTranType, wStatus, wUpdBy, wCurrCode FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wCashChip, wNNChip, wTranType, wStatus, wUpdBy, wCurrCode FROM arch.vwChipTran AS vct WITH (nolock) 
	)
	SELECT 
		c.wCompNo, 
		c.wCageCodeIn, 
		SUM((ISNULL(wCashChip,0)+isnull(wNNCHip,0)) * CASE WHEN c.wTranType='CS' THEN 1 ELSE -1 END * tcr.wFxRate)/@sBase AS wTotalAppsPay
	From cteAllChipTran c with (NOLOCK)
	INNER JOIN #tmpCurrRate tcr
		ON tcr.wCurrCode = c.wCurrCode
	Where 
		c.wCompNo=@pCompNo 
		AND c.wCageCodeIn = @pCageCodeIn
		AND c.wStatus = 'O' 	 
		AND c.wUpdBy = 100000001
	GROUP BY c.wCompNo, c.wCageCodeIn

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
END
GO
