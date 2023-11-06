SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlIOUTranByYearMth] (
	@pAgentCodeIn			VARCHAR(14),
    @pGpbyYearMth			VARCHAR(4)
	/*
	信貸監控開會版面 --> 已簽及過期數明細
	exec  [spq].[GetCreditControlIOUTranByYearMth] '1000010281','2012' -- 按月顯示
	exec  [spq].[GetCreditControlIOUTranByYearMth] '1000010281','' 
	OP 42467

	凍結數計法?
	按單計

	*/
)
AS
BEGIN
	SET NOCOUNT ON;

--DECLARE
--	@pAgentCodeIn			VARCHAR(14) = '1000010189',
--    @pGpbyYearMth			VARCHAR(6) = ''

		/*
	DECLARE @RtnResult TABLE  (		
		AgentCodeIn				VARCHAR(14),
		CheckOutYear			VARCHAR(4),
		CheckOutYearMth			VARCHAR(6),
		AmountHKD				NUMERIC(18, 4) DEFAULT 0, 
		OutstandingHKD			NUMERIC(18, 4) DEFAULT 0,
		OverdueHKD				NUMERIC(18, 4) DEFAULT 0,
		RefNoList				VARCHAR(MAX) 
		)
		*/


DECLARE @sAgentCodeIn	VARCHAR(14) = @pAgentCodeIn,
		@sNow DATETIME2(7) = dbo.fnUTC8Now(),
		@sGpbyYearMth VARCHAR(6) = @pGpbyYearMth,
		@sIsGpbyYearMth CHAR(1) = 'N'

		
	DECLARE @sCurYear VARCHAR(4), @sCurMth VARCHAR(2);

		SELECT @sIsGpbyYearMth = CASE WHEN ISNULL(@sGpbyYearMth, '') = '' THEN 'N' ELSE 'Y' END
	
	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);

	
	CREATE TABLE #sMonthTable (
	RecMonth INT
	)
	--IOU相關用既CurrList
	INSERT INTO #sCurrRate_IOU
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())



	CREATE TABLE #stmp(
	RefNo					VARCHAR(15),
	AgentCodeIn				VARCHAR(14),
	CurrCode				VARCHAR(4),
	CheckOutDateTime		DATETIME2(7),
	CheckOutYear			VARCHAR(4),
	CheckOutYearMth			VARCHAR(6),
    AmountHKD				NUMERIC(18, 4) DEFAULT 0, 
    OutstandingHKD			NUMERIC(18, 4) DEFAULT 0,
    OverdueHKD				NUMERIC(18, 4) DEFAULT 0,
	FreezeAmtHKD			NUMERIC(18, 4) DEFAULT 0,
	RtnAmtHKD				NUMERIC(18, 4) DEFAULT 0,
	Duedate					DATE,
	wStatus					CHAR(1)
	)

	CREATE TABLE #sReturnIOU(
	RefNo					VARCHAR(15),
	ReturnAmount			NUMERIC(18, 4) DEFAULT 0,
    ReturnAmountHKD			NUMERIC(18, 4) DEFAULT 0,
	FreezeAmtHKD			NUMERIC(18, 4) DEFAULT 0
	--wYear			VARCHAR(4),
	--wMonth			VARCHAR(2),
	)

	INSERT INTO #stmp
	(
	    RefNo,
	    AgentCodeIn,
	    CurrCode,
	    CheckOutDateTime,
	    CheckOutYear,
	    CheckOutYearMth,
	    AmountHKD,
	    OutstandingHKD,
	    OverdueHKD,
		FreezeAmtHKD,
		RtnAmtHKD,
	    Duedate,
		wStatus
	)
			SELECT 	
			eit.wRefNo,
			eit.wAgentCodeIn,
			eit.wCurrCode,
			ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime),
			msp.wYear AS CheckOutYear, 
			msp.wMonth AS CheckOutYearMth,
			ISNULL(eit.wAmount, 0) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scri.FxRate ELSE eit.wFxRate END, 1) AS AmountHKD,
			--CASE WHEN eit.wStatus != 'C' THEN ISNULL(eit.wAmount, 0) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scri.FxRate ELSE eit.wFxRate END, 1) ELSE 0 END AS AmountHKD,
			--CASE WHEN eit.wStatus != 'C' AND DATEADD(DAY, eit.wCreditDay - 1, ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime)) < @sNow THEN  ISNULL(eit.wAmount, 0) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scri.FxRate ELSE eit.wFxRate END, 1) ELSE 0 END,
			0,
			0,
			0,
			0,
		   	DATEADD(DAY, eit.wCreditDay - 1, ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime)) AS Duedate,
			eit.wStatus
		FROM RollsMary.dbo.eIOUTran eit
		INNER JOIN Rollsmary.dbo.mSettlePeriod AS msp
		ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = eit.wCompNo AND msp.wCageCodeIn = eit.wCageCodeIn
		LEFT JOIN #sCurrRate_IOU AS scri
		ON scri.CurrCode = eit.wCurrCode
		WHERE
			eit.wAgentCodeIn = @sAgentCodeIn
			AND eit.wIOUType != 'CH'
			AND RIGHT(eit.wTranType, 1) = 'O'
		UNION
			SELECT 	
			esit.wRefNo,
			esit.wAgentCodeIn,
			esit.wCurrCode,
			ISNULL(esit.wCheckOutDateTime, esit.wCurDateTime),
			msp.wYear AS CheckOutYear, 
			msp.wMonth AS CheckOutYearMth,
			ISNULL(esit.wAmount, 0) * ISNULL(CASE WHEN esit.wRateType = 'D' THEN scri.FxRate ELSE esit.wFxRate END, 1) AS AmountHKD,
			--CASE WHEN esit.wStatus != 'C' THEN ISNULL(esit.wAmount, 0) * ISNULL(CASE WHEN esit.wRateType = 'D' THEN scri.FxRate ELSE esit.wFxRate END, 1) ELSE 0 END ,
			--CASE WHEN esit.wStatus != 'C' AND DATEADD(DAY, esit.wCreditDay - 1, ISNULL(esit.wCheckOutDateTime, esit.wCurDateTime)) < @sNow THEN  ISNULL(esit.wAmount, 0) * ISNULL(CASE WHEN esit.wRateType = 'D' THEN scri.FxRate ELSE esit.wFxRate END, 1) ELSE 0 END,
			0,
			0,
			0,
			0,
		   	DATEADD(DAY, esit.wCreditDay - 1, ISNULL(esit.wCheckOutDateTime, esit.wCurDateTime)) AS Duedate,
			esit.wStatus
		FROM RollsMary.dbo.eSpecialIOUTran AS esit 
		INNER JOIN Rollsmary.dbo.mSettlePeriod AS msp
		ON ISNULL(esit.wCheckOutDateTime, esit.wCurDateTime) BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = esit.wCompNo AND msp.wCageCodeIn = esit.wCageCodeIn
		LEFT JOIN #sCurrRate_IOU AS scri
		ON scri.CurrCode = esit.wCurrCode
		WHERE
			esit.wAgentCodeIn = @sAgentCodeIn
			AND esit.wIOUType != 'CH'
			AND RIGHT(esit.wTranType, 1) = 'O'
			AND esit.wCheckOutDateTime IS NOT NULL -- 未開始計既唔計
	

	
		IF @sIsGpbyYearMth = 'Y' BEGIN
		DELETE #stmp
		WHERE CheckOutYear != @sGpbyYearMth		
		END
	
		UPDATE  st
		SET st.OutstandingHKD = mai.wOutstandingHKD - FreezeAmtHKD,
		st.OverdueHKD = mai.wOutstandingHKD - mai.wFreezeAmtHKD
		FROM #stmp st
		INNER JOIN Rollsmary.dbo.mAgentIOU AS mai
		ON mai.wRefNo = st.RefNo
		WHERE wStatus != 'C'
		AND st.Duedate < @sNow
		
		
		

		IF @sIsGpbyYearMth = 'Y' BEGIN

		INSERT INTO #sMonthTable
		(
			RecMonth
		)
		VALUES
		(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12)

	
		SELECT @sCurYear = YEAR(@sNow);
		SELECT @sCurMth = MONTH(@sNow)

		;WITH cteResult AS (
		SELECT 
               AgentCodeIn,
			   CheckOutYear,
			   --RIGHT(CheckOutYearMth, 2) AS CheckOutYearMth,
			   CheckOutYearMth,
               SUM(AmountHKD) AS AmountHKD,
			   SUM(OutstandingHKD) AS OutstandingHKD,
			   SUM(OverdueHKD) AS OverdueHKD,	  
			   STRING_AGG(CAST(RefNo AS VARCHAR(MAX)), ',') AS RefNoList
               FROM #stmp
			   WHERE CheckOutYear = @sGpbyYearMth
			   GROUP BY AgentCodeIn, CheckOutYearMth, CheckOutYear			   
			   UNION ALL
			   SELECT @pAgentCodeIn AS AgentCodeIn,
			   @pGpbyYearMth AS CheckOutYear, 
			   smt.RecMonth AS CheckOutYearMth,
			   0 AS AmountHKD,
			   0 AS OutstandingHKD, 
			   0 AS OverdueHKD,
			   '' AS RefNoList  FROM #sMonthTable AS smt
			   LEFT JOIN #stmp AS s
			   ON s.CheckOutYearMth = smt.RecMonth
			   WHERE
			   ((@pGpbyYearMth != @sCurYear)
			   OR (@pGpbyYearMth = @sCurYear AND smt.RecMonth <= @sCurMth))
			   AND s.AgentCodeIn IS NULL


		
		)   
			   SELECT * FROM cteResult
			   ORDER BY CheckOutYear DESC, CheckOutYearMth
			   
		END
		ELSE BEGIN
		SELECT 
               AgentCodeIn,
			   CheckOutYear ,
			   '' AS CheckOutYearMth,
			   SUM(AmountHKD) AS AmountHKD,
			   SUM(OutstandingHKD) AS OutstandingHKD,
			   SUM(OverdueHKD) AS OverdueHKD,
			   STRING_AGG(CAST(RefNo AS VARCHAR(MAX)), ',') AS RefNoList
               FROM #stmp
			   GROUP BY AgentCodeIn, CheckOutYear
			   ORDER BY CheckOutYear desc
        END

		--SELECT * FROM #stmp AS s


						
	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU
						
	IF OBJECT_ID('tempdb..#stmp') IS NOT NULL
		DROP TABLE #stmp
						
	IF OBJECT_ID('tempdb..#sReturnIOU') IS NOT NULL
		DROP TABLE #sReturnIOU

	IF OBJECT_ID('tempdb..#sMonthTable') IS NOT NULL
		DROP TABLE #sMonthTable
END


GO
