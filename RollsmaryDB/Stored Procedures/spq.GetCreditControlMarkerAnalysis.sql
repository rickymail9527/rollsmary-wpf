SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlMarkerAnalysis]
(
	/*
		exec spq.GetCreditControlMarkerAnalysis '1000010180'
	*/
	
	@pAgentCodeIn	    varchar(14) = NULL
	
)
AS
BEGIN
	SET NOCOUNT ON	

	/*
    DECLARE @sRtnLst TABLE
    (
		wLstThreeMthExpireCount		INT NOT NULL DEFAULT 0,--三個月內過期還款單數
		wExpireCount				INT NOT NULL DEFAULT 0,--過期還款單數
		wLstThreeMthMarkerCount		INT NOT NULL DEFAULT 0, --三個月內開的單
		wMarkerCount				INT NOT NULL DEFAULT 0,--開過多少單
		wLstThreeMthExpireDay		INT NOT NULL DEFAULT 0,--三個月內過期總天數
		wExpireDay					INT NOT NULL DEFAULT 0,--全部過期總天數
		wLstThreeExpireAmt			NUMERIC(18,4) NOT NULL DEFAULT 0, --三個月內過期還款數
		wExpireAmt					NUMERIC(18,4) NOT NULL DEFAULT 0, --全部過期還款數,
		wLstThreeMthTtlAmt			NUMERIC(18,4) NOT NULL DEFAULT 0,--三個月開單數
		wTtlAmt						NUMERIC(18,4) NOT NULL DEFAULT 0,--全部開單數
		wLstThreeMixExpireDay		INT NOT NULL DEFAULT 0,--三個月過期最長天數
		wMixExpireDay				INT NOT NULL DEFAULT 0, --過期最長天數
		wLstMarkerDate				DATE,--最後簽Marker 日期
		wLstMarkerCurrCode			VARCHAR(3),--最後簽Marker貨幣
		wLstMarkerAmt				NUMERIC(18,4) NOT NULL DEFAULT 0,	--最後簽Marker 金額
		wLstMarkerDay				INT NOT NULL DEFAULT 0--有額度無用天數
        
	);
	SELECT * FROM @sRtnLst
	--*/

	DECLARE @sLstThreeMthDate AS DATE = DATEADD(MONTH,-3,dbo.fnUTC8Now())

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	DECLARE 
	@sLstThreeMthExpireCount AS INT = 0,
	@sLstThreeMthMarkerCount AS INT = 0,
	@sExpireCount		  AS INT = 0,
	@sMarkerCount		  AS INT = 0,
	@sLstThreeMthExpireDay AS INT= 0,
	@sExpireDay				AS INT = 0,
	@sLstThreeExpireAmt		AS NUMERIC(18,4) = 0,
	@sExpireAmt				AS NUMERIC(18,4)  = 0,
	@sLstThreeMthTtlAmt		AS NUMERIC(18,4)  = 0,
	@sTtlAmt				AS NUMERIC(18,4) = 0,
	@sLstThreeMixExpireDay  AS INT = 0,
	@sMixExpireDay			AS INT = 0,
	@sLstMarkerDate			AS DATE,
	@sLstMarkerCurrCode		AS VARCHAR(3),
	@sLstMarkerAmt			AS NUMERIC(18,4) = 0,	
	@sLstMarkerDay			AS INT = 0
		
     ;WITH cteAllIOUTran AS (
		  SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wStatus, wAmount, wTotSetAmt, wRateType, wFxRate, wRefNo,
		  wDate, wAgentCodeIn, wTranType, wCurrCode 
		  FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wStatus, wAmount, wTotSetAmt, wRateType, wFxRate, wRefNo,
		  wDate, wAgentCodeIn, wTranType, wCurrCode 
		  FROM arch.vwIOUTran AS vit
	)
	SELECT 
		@sExpireCount = COUNT(*) , 
		@sLstThreeMthExpireCount = SUM( 
									CASE WHEN 
											DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstThreeMthDate 
									THEN 
										1 
									ELSE 
										0 
									END ),
		@sExpireDay = SUM(
							DATEDIFF(DAY,
									DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))),
									CASE WHEN 
										wStatus = 'O' 
									THEN 
										dbo.fnUTC8Now() 
									ELSE  
										iour.wDate 
									END )),
		@sLstThreeMthExpireDay = SUM( 
									CASE WHEN 
										DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstThreeMthDate 
									THEN 
										DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))),
										CASE WHEN 
											wStatus = 'O' THEN dbo.fnUTC8Now() 
										ELSE  
											iour.wDate 
										END ) 
									ELSE 
										0 
									END ),
		@sLstThreeExpireAmt = SUM((wAmount - wTotSetAmt) * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END),
		@sLstThreeMthTtlAmt = SUM((wAmount) * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END),
		@sLstThreeMixExpireDay = Max( 
									CASE WHEN 
										DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstThreeMthDate 
									THEN 
										DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))),
										CASE WHEN 
											wStatus = 'O' THEN dbo.fnUTC8Now() 
										ELSE  
											iour.wDate 
										END ) 
									ELSE 
										0 
									END ),
		@sMixExpireDay = Max(
							DATEDIFF(DAY,
									DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))),
									CASE WHEN 
										wStatus = 'O' 
									THEN 
										dbo.fnUTC8Now() 
									ELSE  
										iour.wDate 
									END ))
		
	FROM 
		cteAllIOUTran iou LEFT JOIN 
	(SELECT 
		wRefNo,wDate=MAX(wDate)
	FROM 
		cteAllIOUTran iou
	WHERE 
		wAgentCodeIn  = @pAgentCodeIn
	AND 
		RIGHT(wTranType,1) = 'R' 
	GROUP BY 
		wRefNo
	) iour ON   iou.wRefNo = iour.wRefNo
	LEFT JOIN #sCurrRate cr ON iou.wCurrCode = cr.wCurrCode 
	WHERE 
		iou.wAgentCodeIn = @pAgentCodeIn 
	AND 
		(
			DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  < iour.wDate 
		OR 
			(iou.wStatus = 'O' AND DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))) <dbo.fnUTC8Now()))
	AND RIGHT(iou.wTranType,1) = 'O'
	AND iou.wTranType NOT IN ('CWO','TSO')
	
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wStatus, wAmount, wTotSetAmt, wRateType, wFxRate, wRefNo,
		wDate, wAgentCodeIn, wTranType, wCurrCode
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wStatus, wAmount, wTotSetAmt, wRateType, wFxRate, wRefNo,
		wDate, wAgentCodeIn, wTranType, wCurrCode 
		FROM arch.vwSpecialIOUTran AS vsit
	)
	SELECT
		@sExpireCount =@sExpireCount + COUNT(*) , 
		@sLstThreeMthExpireCount = @sLstThreeMthExpireCount +
									SUM( 
									CASE WHEN 
											DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstThreeMthDate 
									THEN 
										1 
									ELSE 
										0 
									END ),
		@sExpireDay = @sExpireDay + SUM(
									DATEDIFF(DAY,
									DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))),
									CASE WHEN 
										wStatus = 'O' 
									THEN 
										dbo.fnUTC8Now() 
									ELSE  
										iour.wDate 
									END )),
		@sLstThreeMthExpireDay = @sLstThreeMthExpireDay + 
									SUM( 
									CASE WHEN 
										DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstThreeMthDate 
									THEN 
										DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))),
										CASE WHEN 
											wStatus = 'O' THEN dbo.fnUTC8Now() 
										ELSE  
											iour.wDate 
										END ) 
									ELSE 
										0 
									END ),
		@sLstThreeExpireAmt =@sLstThreeExpireAmt + SUM((wAmount- wTotSetAmt) * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END),
		@sLstThreeMthTtlAmt =@sLstThreeMthTtlAmt +  SUM((wAmount ) * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END),
		@sLstThreeMixExpireDay = CASE WHEN @sLstThreeMixExpireDay > Max( 
									CASE WHEN 
										DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstThreeMthDate 
									THEN 
										DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))),
										CASE WHEN 
											wStatus = 'O' THEN dbo.fnUTC8Now() 
										ELSE  
											iour.wDate 
										END ) 
									ELSE 
										0 
									END ) 
								THEN 
									@sLstThreeMixExpireDay
								ELSE 
									 Max( 
									CASE WHEN 
										DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstThreeMthDate 
									THEN 
										DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))),
										CASE WHEN 
											wStatus = 'O' THEN dbo.fnUTC8Now() 
										ELSE  
											iour.wDate 
										END ) 
									ELSE 
										0 
									END )
								END	
								,
		@sMixExpireDay = CASE WHEN @sMixExpireDay > Max(
							DATEDIFF(DAY,
									DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))),
									CASE WHEN 
										wStatus = 'O' 
									THEN 
										dbo.fnUTC8Now() 
									ELSE  
										iour.wDate 
									END ))
							THEN 
								@sMixExpireDay
							ELSE 
								Max(
							DATEDIFF(DAY,
									DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))),
									CASE WHEN 
										wStatus = 'O' 
									THEN 
										dbo.fnUTC8Now() 
									ELSE  
										iour.wDate 
									END ))
							END

	
	FROM 
		cteAllSpecialIOUTran iou LEFT JOIN 
	
	(SELECT 
		wRefNo,wDate=MAX(wDate) 
	FROM 
		cteAllSpecialIOUTran
	WHERE 
		wAgentCodeIn  = @pAgentCodeIn
	AND 
		RIGHT(wTranType,1) = 'R' 
	GROUP BY wRefNo
	) iour ON   iou.wRefNo = iour.wRefNo
	LEFT JOIN #sCurrRate cr ON iou.wCurrCode = cr.wCurrCode 
	WHERE 
		iou.wAgentCodeIn = @pAgentCodeIn 
	AND 
		(
			DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  < iour.wDate 
		OR 
			(iou.wStatus = 'O' AND DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))) <dbo.fnUTC8Now()))
	
	AND iou.wTranType NOT IN ('CWO','TSO')
	AND RIGHT(iou.wTranType,1) = 'O'
	

	;WITH cteAllIOUTran AS (
		  SELECT RowID, wAmount, wTotSetAmt, wRateType, wCreditDay, wFxRate,wCurrCode, wAgentCodeIn, wTranType,
		  wCheckOutDateTime, wCurDateTime FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wAmount, wTotSetAmt, wRateType, wCreditDay, wFxRate,wCurrCode, wAgentCodeIn, wTranType,
		  wCheckOutDateTime, wCurDateTime FROM arch.vwIOUTran AS vit
	)
	SELECT 
		@sMarkerCount = COUNT(*) , 
		@sLstThreeMthMarkerCount = SUM( CASE WHEN  DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))) > @sLstThreeMthDate THEN 1 ELSE 0 END ),
		@sExpireAmt =  SUM((wAmount - wTotSetAmt) * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END),
		@sTtlAmt =  SUM((wAmount) * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END)
	FROM 
		cteAllIOUTran iou
	LEFT JOIN #sCurrRate cr ON iou.wCurrCode = cr.wCurrCode 
	WHERE 
		iou.wAgentCodeIn = @pAgentCodeIn 
	AND  
		RIGHT(iou.wTranType,1) = 'O'
	
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wAmount, wTotSetAmt, wRateType, wCreditDay, wFxRate,wCurrCode, wAgentCodeIn, wTranType,
		wCheckOutDateTime, wCurDateTime FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAmount, wTotSetAmt, wRateType, wCreditDay, wFxRate,wCurrCode, wAgentCodeIn, wTranType,
		wCheckOutDateTime, wCurDateTime FROM arch.vwSpecialIOUTran AS vsit
	)
	SELECT 
		@sMarkerCount =@sMarkerCount + COUNT(*) , 
		@sLstThreeMthMarkerCount =@sLstThreeMthMarkerCount + SUM( CASE WHEN  DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))) > @sLstThreeMthDate THEN 1 ELSE 0 END ),
		@sExpireAmt =@sExpireAmt +  SUM((wAmount - wTotSetAmt) * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END),
		@sTtlAmt =@sTtlAmt +  SUM((wAmount) * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END)
	FROM 
		cteAllSpecialIOUTran iou 
	LEFT JOIN #sCurrRate cr ON iou.wCurrCode = cr.wCurrCode 
	WHERE 
		iou.wAgentCodeIn = @pAgentCodeIn 
	AND 
		iou.wTranType NOT IN ('CWO','TSO')
	AND 
		RIGHT(iou.wTranType,1) = 'O'

     ;WITH cteAllIOUTran AS (
		  SELECT RowID, wDate, wAmount, wCurrCode, wAgentCodeIn, wTranType, wCurDateTime FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wDate, wAmount, wCurrCode, wAgentCodeIn, wTranType, wCurDateTime FROM arch.vwIOUTran AS vit
	)
	SELECT 
		TOP 1
		@sLstMarkerDate = wDate , 
		@sLstMarkerAmt = wAmount,
		@sLstMarkerCurrCode =  wCurrCode
	
	FROM 
		cteAllIOUTran iou
	
	WHERE 
		iou.wAgentCodeIn = @pAgentCodeIn 
	AND  
		RIGHT(iou.wTranType,1) = 'O'
	AND 
		iou.wTranType NOT IN ('CWO','TSO')
	ORDER BY wCurDateTime DESC 

	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wDate, wAmount, wSettleCurrCode, wAgentCodeIn, wTranType, wCurDateTime FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wDate, wAmount, wSettleCurrCode, wAgentCodeIn, wTranType, wCurDateTime FROM arch.vwSpecialIOUTran AS vsit
	)
	SELECT 
		TOP 1
		@sLstMarkerDate = CASE WHEN @sLstMarkerDate > wDate THEN @sLstMarkerDate ELSE wDate END , 
		@sLstMarkerAmt = CASE WHEN @sLstMarkerDate > wDate THEN @sLstMarkerAmt ELSE wAmount END ,
		@sLstMarkerCurrCode =  CASE WHEN @sLstMarkerDate > wDate THEN @sLstMarkerCurrCode ELSE wSettleCurrCode END 
	
	FROM 
		cteAllSpecialIOUTran iou
	
	WHERE 
		iou.wAgentCodeIn = @pAgentCodeIn 
	AND  
		RIGHT(iou.wTranType,1) = 'O'
	AND 
		iou.wTranType NOT IN ('CWO','TSO')
	ORDER BY wCurDateTime DESC 

	;WITH cteAllIOUTran AS (
		  SELECT RowID, wCheckOutDateTime, wCurDateTime, wAgentCodeIn, wTranType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wCheckOutDateTime, wCurDateTime, wAgentCodeIn, wTranType FROM arch.vwIOUTran AS vit
	)
	SELECT 
		TOP 1
		@sLstMarkerDay = DATEDIFF(DAY,DATEADD(DAY, -1, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)), dbo.fnUTC8Now() )
	
	FROM 
		cteAllIOUTran iou
	
	WHERE 
		iou.wAgentCodeIn = @pAgentCodeIn 
	AND  
		RIGHT(iou.wTranType,1) = 'O'
	AND 
		iou.wTranType NOT IN ('CWO','TSO')
	ORDER BY wCurDateTime DESC 

	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wCheckOutDateTime, wCurDateTime, wAgentCodeIn, wTranType FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wCheckOutDateTime, wCurDateTime, wAgentCodeIn, wTranType FROM arch.vwSpecialIOUTran AS vsit
	)
	SELECT 
		TOP 1
		@sLstMarkerDay = 
			CASE WHEN 
				@sLstMarkerDay < DATEDIFF(DAY,DATEADD(DAY, -1, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)), dbo.fnUTC8Now() ) 
			THEN 
				@sLstMarkerDay 
			ELSE 
				DATEDIFF(DAY,DATEADD(DAY, -1, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)), dbo.fnUTC8Now() ) 
			END 
	
	FROM 
		cteAllSpecialIOUTran iou
	
	WHERE 
		iou.wAgentCodeIn = @pAgentCodeIn 
	AND  
		RIGHT(iou.wTranType,1) = 'O'
	AND 
		iou.wTranType NOT IN ('CWO','TSO')
	ORDER BY wCurDateTime DESC 


		SELECT
			ISNULL(@sLstThreeMthExpireCount, 0)		AS wLstThreeMthExpireCount,
			ISNULL(@sExpireCount, 0)				AS wExpireCount,
			ISNULL(@sLstThreeMthMarkerCount, 0)		AS wLstThreeMthMarkerCount,
			ISNULL(@sMarkerCount, 0)				AS wMarkerCount,
			ISNULL(@sLstThreeMthExpireDay, 0)		AS wLstThreeMthExpireDay,
			ISNULL(@sExpireDay, 0)					AS wExpireDay,
			ISNULL(@sLstThreeExpireAmt, 0)			AS wLstThreeExpireAmt,
			ISNULL(@sExpireAmt, 0)					AS wExpireAmt,
			ISNULL(@sLstThreeMthTtlAmt, 0)			AS wLstThreeMthTtlAmt,
			ISNULL(@sTtlAmt, 0)						AS wTtlAmt,
			ISNULL(@sLstThreeMixExpireDay, 0)		AS wLstThreeMixExpireDay,
			ISNULL(@sMixExpireDay, 0)				AS wMixExpireDay,
			@sLstMarkerDate							AS wLstMarkerDate,
			@sLstMarkerCurrCode						AS wLstMarkerCurrCode,
			ISNULL(@sLstMarkerAmt, 0)				AS wLstMarkerAmt,	
			ISNULL(@sLstMarkerDay, 0)				AS wLstMarkerDay

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate

END







GO
