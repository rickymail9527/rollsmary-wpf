SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptTripPoint]
(
	/*	
		2020-01-22 OP#42165 [新會籍] 行程積分  Add 報表:食津累數報表->行程積分報表
		exec  [spq].[GetRptTripPoint]  '', '', '', ''
		exec  [spq].[GetRptTripPoint]  '10000000015857', '2020', '09', 'HKD'

	*/
	@pAgentCodeIn	VARCHAR(14)= '',
	@pYear			VARCHAR(4)= '', 
	@pMonth			VARCHAR(2)= '',
	@pCurrCode		VARCHAR(3) = ''

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @pYearMth VARCHAR(6) = @pYear + @pMonth;
	----------------------
	--DBML
	declare  @sRtnLst as TABLE
	(   	
		wAgentCodeIn		VARCHAR(14),
		wAgentCodeCName		NVARCHAR(50),
		wAgentCode_Display	NVARCHAR(30),
		wYearMth			VARCHAR(6),
		wTripPoint			NUMERIC(18,4)	DEFAULT(0),
		wExp				NUMERIC(18,4)	DEFAULT(0),
		wCurrTripPoint		NUMERIC(18,4)	DEFAULT(0),	
		wBalTripPoint		NUMERIC(18,4)	DEFAULT(0),
		wExpirePeriod		VARCHAR(6),
		wUpdBy				BIGINT,
		wUpdByCName			NVARCHAR(30),
		wUpdDt				DATETIME2(7)
    );

	IF 1 = 0
	BEGIN 
		SELECT * FROM @sRtnLst srl 
		RETURN;
	END
	-----------------------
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
	---------------------------
	--匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('HKD', '', NULL, '')
	------------------------
	;WITH cteCurExp  AS (
			SELECT SUM(ISNULL(eet.wAmount,0) * (1/ISNULL(curr.wFxRate,1))) AS wAmountHKD,
					eet.wAgentCodeIn
			From dbo.mSettlePeriod msp
			INNER JOIN dbo.eExpTran eet ON eet.wCompNo = msp.wCompNo  AND eet.wPeriodCodeIn = msp.wPeriodCodeIn
			LEFT JOIN #tmpCurrRate curr ON eet.wCurCode = curr.wToCurrCode
			Where (msp.wYear = @pYear OR @pYear= '')  
				AND (msp.wMonth = @pMonth	OR @pMonth= '')
				AND isnull(eet.wDeductType, '') !='X' 
				--AND (eet.wCurCode  = @pCurrCode OR ISNULL(@pCurrCode,'') = '')
			GROUP BY eet.wAgentCodeIn 
	), cteBFEXP AS (
			SELECT SUM(ISNULL(ebt.wInAmtHKD,0) - ISNULL(ebt.wTotSetAmtHKD,0))  AS wAmountHKD, 
					ebt.wAgentCodeIn
			From dbo.eBFTran ebt 
				inner join mSettlePeriod m on m.wPeriodCodeIn=ebt.wPeriodCodeIn
				inner join mSettlePeriod m2 on m2.wPeriodCodeIn=ebt.wPeriodCodeIn_Process
			Where (
					((m.wYear < @pYear Or (m.wYear = @pYear And m.wMonth<=@pMonth)) 
						AND (m2.wYear < @pYear Or (m2.wYear = @pYear And m2.wMonth<=@pMonth))) 
					OR ISNULL(@pYearMth,'') = '')
				And ebt.wActionType ='' And ebt.wItemGrp = 'BFEXP' And ebt.wStatus = 'O'
				--AND (ebt.wCurrCode  = @pCurrCode OR ISNULL(@pCurrCode,'') = '')
			GROUP BY ebt.wAgentCodeIn 
	)
	INSERT INTO @sRtnLst
	(
	    wAgentCodeIn,
	    wAgentCodeCName,
	    wAgentCode_Display,
	    wYearMth,
	    wTripPoint,
	    wExp,
	    wCurrTripPoint,
	    wBalTripPoint,
	    wExpirePeriod,
	    wUpdBy,
	    wUpdByCName,
	    wUpdDt
	)
	SELECT 
		a.wAgentCodeIn,
		a.wCName AS wAgentCodeCName,
		a.wAgentCode_Display,								--'戶口'
		(m.wYear + m.wMonth) AS wYearMth,						--'週期',
		e.wInAmtHKD AS	wTripPoint,							--'行程積分',
		(ISNULL(cce.wAmountHKD,0) + ISNULL(cbe.wAmountHKD,0)) AS wExp,			--'消費',
		e.wTotSetAmtHKD AS	wCurrTripPoint,					 --'本次使用行程積分',
		e.wInAmtHKD - e.wTotSetAmtHKD AS 	wBalTripPoint,	 --'結餘行程積分',
		e.wExpirePeriod,
		e.wUpdBy,
		mu.wCName AS wUpdByCName,
		e.wUpdDt
	FROM dbo.eBFTran e 
	INNER JOIN mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
	INNER JOIN mSettlePeriod m on m.wPeriodCodeIn= e.wPeriodCodeIn
	INNER join mSettlePeriod m2 on m2.wPeriodCodeIn=e.wPeriodCodeIn_Process
	LEFT JOIN cteCurExp	cce ON cce.wAgentCodeIn = e.wAgentCodeIn 
	LEFT JOIN cteBFEXP	cbe  ON cbe.wAgentCodeIn = e.wAgentCodeIn 
	LEFT JOIN dbo.mUsr mu ON mu.RowID = a.wUpdBy
	WHERE e.wPointType = 'TRIP_POINT'
		--AND (m.wYear + m.wMonth = @pYearMth OR ISNULL(@pYearMth,'') = '')
		AND(((m.wYear < @pYear Or (m.wYear = @pYear And m.wMonth<=@pMonth)) 
							AND (m2.wYear < @pYear Or (m2.wYear = @pYear And m2.wMonth<=@pMonth))) 
						OR ISNULL(@pYearMth,'') = '')
		AND (a.wAgentCodeIn  = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
		AND (e.wCurrCode  = @pCurrCode OR ISNULL(@pCurrCode,'') = '')
		AND e.wActionType = '' 
		AND e.wItemGrp = 'DRINK' 
		AND e.wStatus = 'O'
		And (e.wExpirePeriod >= @pYear + @pMonth OR ISNULL(@pYearMth,'') = '' ) --20210203 wExpirePeriod filter Ref: SetMthEndInfo (eBFtran)
	SELECT * FROM @sRtnLst ORDER BY wUpdDt desc;


	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate

END
	
GO
