SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlMarkerAnalysis]
(
	/*
		版面: 信貸 - 數據分析 - 簽碼及批額分析
		exec spq.GetCreditControlMarkerAnalysis '1000023325'
	*/
	
	@pAgentCodeIn	    varchar(14) = NULL
	
)
AS
BEGIN
	SET NOCOUNT ON	

	
	/*
    DECLARE @sRtnLst TABLE
    (
		LstThreeMthExpireCount,			INT NOT NULL DEFAULT 0,--三個月內過期還款單數
		LstThreeMthExpireCountProp,		NUMERIC(18,4) NOT NULL DEFAULT 0,--三個月內過期還款單數比例
		LstSixMthExpireCount,			INT NOT NULL DEFAULT 0,--六個月內過期還款單數
		LstSixMthExpireCountProp,		NUMERIC(18,4) NOT NULL DEFAULT 0, --六個月內過期還款單數比例
		LstThreeMthExpireDayProp,		NUMERIC(18,4) NOT NULL DEFAULT 0,--三個月平均過期天數
		LstSixMthExpireDayProp,			NUMERIC(18,4) NOT NULL DEFAULT 0,--六個月平均過期天數
		LstThreeExpireAmtProp,			NUMERIC(18,4) NOT NULL DEFAULT 0,--三個月內過期金額比例
		LstSixExpireAmtProp,			NUMERIC(18,4) NOT NULL DEFAULT 0,--六個月內過期金額比例
		LstThreeMixExpireDayProp,		INT NOT NULL DEFAULT 0, --三個月內過期最長天數
		LstSixMixExpireDayProp			INT NOT NULL DEFAULT 0, --六個月內過期最長天數
		LstMarkerDate					DATE,--最後簽Marker 日期
		LstMarkerCurrCode				VARCHAR(3),--最後簽Marker貨幣
		LstMarkerAmt					NUMERIC(18,4) NOT NULL DEFAULT 0,	--最後簽Marker 金額
		LstMarkerDay					INT NOT NULL DEFAULT 0--有額度無用天數
					
        
	);
	SELECT * FROM @sRtnLst
	--*/

	DECLARE @sAgentCodeIn	    varchar(14) = @pAgentCodeIn

	CREATE TABLE #sCurrRate(
		CurrCode VARCHAR(3),
		CName nvarchar(20),
		EName  nvarchar(20),
		FxRate numeric(12, 6),
		FxRateDivide numeric(12, 6),
		ToCurr VARCHAR(3)
	)
	DECLARE @sLstThreeMthDate AS DATE = DATEADD(MONTH,-3,dbo.fnUTC8Now())
	DECLARE @sLstSixMthDate AS DATE = DATEADD(MONTH,-6,dbo.fnUTC8Now())
	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now()
	INSERT INTO #sCurrRate ( CurrCode ,
	                         CName ,
	                         EName ,
	                         FxRate ,
	                         FxRateDivide ,
	                         ToCurr )
	EXEC spq.GetCurrListByDate @pCurrCode = '' ,     -- varchar(3)
	                           @pToCurrCode = 'HKD' ,   -- varchar(3)
	                           @pDate =  @sNow -- date
	
	DECLARE 
	@sLstThreeMthExpireCount AS NUMERIC(18,4) = 0,
	@sLstSixMthExpireCount AS NUMERIC(18,4) = 0,
	@sExpireCount		  AS NUMERIC(18,4) = 0,
	@sLstThreeMthExpireDay AS NUMERIC(18,4) = 0,
	@sLstSixMthExpireDay AS NUMERIC(18,4) = 0,
	@sExpireDay				AS NUMERIC(18,4) = 0,
	@sLstThreeExpireAmt		AS NUMERIC(18,4) = 0,
	@sLstSixExpireAmt		AS NUMERIC(18,4) = 0,
	@sExpireAmt				AS NUMERIC(18,4)  = 0,
	@sLstThreeMixExpireDay  AS NUMERIC(18,4) = 0,
	@sLstSixMixExpireDay  AS NUMERIC(18,4) = 0,
	@sMixExpireDay			AS NUMERIC(18,4) = 0,
	@sLstThreeMthExpireCountProp AS NUMERIC(18,4) = 0,
	@sLstSixMthExpireCountProp AS NUMERIC(18,4) = 0,
	@sLstThreeMthExpireDayProp AS NUMERIC(18,4) = 0,
	@sLstSixMthExpireDayProp AS NUMERIC(18,4) = 0,
	@sLstThreeExpireAmtProp AS NUMERIC(18,4) = 0,
	@sLstSixExpireAmtProp AS NUMERIC(18,4) = 0,
	@sLstMarkerDate			AS DATE,
	@sLstMarkerCurrCode		AS VARCHAR(3),
	@sLstMarkerAmt			AS NUMERIC(18,4) = 0,	
	@sLstMarkerDay			AS INT = 0


	CREATE TABLE #sIOUTran (
	RowID BIGINT, 
	wCreditDay INT,
	wCheckOutDateTime DATETIME2(7), 
	wCurDateTime DATETIME2(7), 
	wStatus char(1),
	wAmount numeric(18, 4), 
	wTotSetAmt numeric(18, 4), 
	wRateType char(1),
	wFxRate numeric(12, 6), 
	wRefNo varchar(15),
	wDate DATE, 
	wAgentCodeIn varchar(14), 
	wTranType varchar(5), 
	wCurrCode varchar(3)
	
	)

	CREATE TABLE #sSpecialIOUTran (
	RowID BIGINT, 
	wCreditDay INT,
	wCheckOutDateTime DATETIME2(7), 
	wCurDateTime DATETIME2(7), 
	wStatus char(1),
	wAmount numeric(18, 4), 
	wTotSetAmt numeric(18, 4), 
	wRateType char(1),
	wFxRate numeric(12, 6), 
	wRefNo varchar(15),
	wDate DATE, 
	wAgentCodeIn varchar(14), 
	wTranType varchar(5), 
	wCurrCode varchar(3),
	wSettleCurrCode varchar(3)
	)


	INSERT INTO #sIOUTran ( RowID ,
	                        wCreditDay ,
	                        wCheckOutDateTime ,
	                        wCurDateTime ,
	                        wStatus ,
	                        wAmount ,
	                        wTotSetAmt ,
	                        wRateType ,
	                        wFxRate ,
	                        wRefNo ,
	                        wDate ,
	                        wAgentCodeIn ,
	                        wTranType ,
	                        wCurrCode )
	 SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wStatus, wAmount, wTotSetAmt, wRateType, eit.wFxRate, wRefNo,
		  wDate, wAgentCodeIn, wTranType, wCurrCode 
		  FROM RollsMary.dbo.eIOUTran AS eit
		  WHERE wAgentCodeIn = @sAgentCodeIn
		  UNION ALL
		  SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wStatus, wAmount, wTotSetAmt, wRateType, wFxRate, wRefNo,
		  wDate, wAgentCodeIn, wTranType, wCurrCode 
		  FROM RollsMary.arch.vwIOUTran AS vit
		  WHERE wAgentCodeIn = @sAgentCodeIn

	INSERT INTO #sSpecialIOUTran ( RowID ,
	                               wCreditDay ,
	                               wCheckOutDateTime ,
	                               wCurDateTime ,
	                               wStatus ,
	                               wAmount ,
	                               wTotSetAmt ,
	                               wRateType ,
	                               wFxRate ,
	                               wRefNo ,
	                               wDate ,
	                               wAgentCodeIn ,
	                               wTranType ,
	                               wCurrCode,
								   wSettleCurrCode )
		SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wStatus, wAmount, wTotSetAmt, wRateType, wFxRate, wRefNo,
		wDate, wAgentCodeIn, wTranType, wCurrCode, wSettleCurrCode
		FROM RollsMary.dbo.eSpecialIOUTran AS esit
		WHERE wAgentCodeIn = @sAgentCodeIn
		UNION ALL
		SELECT RowID, wCreditDay, wCheckOutDateTime, wCurDateTime, wStatus, wAmount, wTotSetAmt, wRateType, wFxRate, wRefNo,
		wDate, wAgentCodeIn, wTranType, wCurrCode , wSettleCurrCode
		FROM RollsMary.arch.vwSpecialIOUTran AS vsit
		WHERE wAgentCodeIn = @sAgentCodeIn
    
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
		@sLstSixMthExpireCount = SUM( 
									CASE WHEN 
											DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstSixMthDate 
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
		@sLstSixMthExpireDay = SUM( 
									CASE WHEN 
										DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstSixMthDate 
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

		--@sLstThreeExpireAmt = SUM((wAmount - wTotSetAmt) * CASE WHEN iou.wRateType = 'D' THEN  cr.FxRate ELSE iou.wFxRate END),
		@sLstThreeExpireAmt = SUM(CASE WHEN DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstThreeMthDate THEN (wAmount - wTotSetAmt) * CASE WHEN iou.wRateType = 'D' THEN  cr.FxRate ELSE iou.wFxRate END ELSE 0 END),
		@sLstSixExpireAmt = SUM(CASE WHEN DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstSixMthDate THEN (wAmount - wTotSetAmt) * CASE WHEN iou.wRateType = 'D' THEN  cr.FxRate ELSE iou.wFxRate END ELSE 0 END),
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
		@sLstSixMixExpireDay = Max( 
									CASE WHEN 
										DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstSixMthDate 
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
		#sIOUTran iou LEFT JOIN 
	(SELECT 
		wRefNo,wDate=MAX(wDate)
	FROM 
		#sIOUTran iou
	WHERE 
		wAgentCodeIn  = @sAgentCodeIn
	AND 
		RIGHT(wTranType,1) = 'R' 
	GROUP BY 
		wRefNo
	) iour ON   iou.wRefNo = iour.wRefNo
	LEFT JOIN #sCurrRate cr ON iou.wCurrCode = cr.CurrCode 
	WHERE 
		iou.wAgentCodeIn = @sAgentCodeIn 
	AND 
		(
			DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  < iour.wDate 
		OR 
			(iou.wStatus = 'O' AND DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))) <dbo.fnUTC8Now()))
	AND RIGHT(iou.wTranType,1) = 'O'
	AND iou.wTranType NOT IN ('CWO','TSO')
	

	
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
		@sLstSixMthExpireCount = @sLstSixMthExpireCount +
									SUM( 
									CASE WHEN 
											DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstSixMthDate 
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
		@sLstSixMthExpireDay = @sLstSixMthExpireDay + 
									SUM( 
									CASE WHEN 
										DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstSixMthDate 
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
		--@sLstThreeExpireAmt =@sLstThreeExpireAmt + SUM((wAmount- wTotSetAmt) * CASE WHEN iou.wRateType = 'D' THEN  cr.FxRate ELSE iou.wFxRate END),
		@sLstThreeExpireAmt = @sLstThreeExpireAmt + SUM(CASE WHEN DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstThreeMthDate THEN (wAmount - wTotSetAmt) * CASE WHEN iou.wRateType = 'D' THEN  cr.FxRate ELSE iou.wFxRate END ELSE 0 END),
		@sLstSixExpireAmt = @sLstSixExpireAmt + SUM(CASE WHEN DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstSixMthDate THEN (wAmount - wTotSetAmt) * CASE WHEN iou.wRateType = 'D' THEN  cr.FxRate ELSE iou.wFxRate END ELSE 0 END),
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
		@sLstSixMixExpireDay = CASE WHEN @sLstSixMixExpireDay > Max( 
									CASE WHEN 
										DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstSixMthDate 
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
									@sLstSixMixExpireDay
								ELSE 
									 Max( 
									CASE WHEN 
										DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  > @sLstSixMthDate 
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
		#sSpecialIOUTran iou LEFT JOIN 
	
	(SELECT 
		wRefNo,wDate=MAX(wDate) 
	FROM 
		#sSpecialIOUTran
	WHERE 
		wAgentCodeIn  = @sAgentCodeIn
	AND 
		RIGHT(wTranType,1) = 'R' 
	GROUP BY wRefNo
	) iour ON   iou.wRefNo = iour.wRefNo
	LEFT JOIN #sCurrRate cr ON iou.wCurrCode = cr.CurrCode 
	WHERE 
		iou.wAgentCodeIn = @sAgentCodeIn 
	AND 
		(
			DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)))  < iour.wDate 
		OR 
			(iou.wStatus = 'O' AND DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))) <dbo.fnUTC8Now()))
	
	AND iou.wTranType NOT IN ('CWO','TSO')
	AND RIGHT(iou.wTranType,1) = 'O'
	


	SELECT 
		@sExpireAmt =  SUM((wAmount - wTotSetAmt) * CASE WHEN iou.wRateType = 'D' THEN  cr.FxRate ELSE iou.wFxRate END)
	FROM 
		#sIOUTran iou
	LEFT JOIN #sCurrRate cr ON iou.wCurrCode = cr.CurrCode 
	WHERE 
		iou.wAgentCodeIn = @sAgentCodeIn 
	AND  
		RIGHT(iou.wTranType,1) = 'O'

			

	SELECT 
		--@sMarkerCount =@sMarkerCount + COUNT(*) , 
		--@sLstThreeMthMarkerCount =@sLstThreeMthMarkerCount + SUM( CASE WHEN  DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE))) > @sLstThreeMthDate THEN 1 ELSE 0 END ),
		@sExpireAmt = @sExpireAmt +  SUM((wAmount - wTotSetAmt) * CASE WHEN iou.wRateType = 'D' THEN  cr.FxRate ELSE iou.wFxRate END)
		--@sTtlAmt =@sTtlAmt +  SUM((wAmount) * CASE WHEN iou.wRateType = 'D' THEN  cr.wFxRate ELSE iou.wFxRate END)
	FROM 
		#sSpecialIOUTran iou 
	LEFT JOIN #sCurrRate cr ON iou.wCurrCode = cr.CurrCode 
	WHERE 
		iou.wAgentCodeIn = @sAgentCodeIn 
	AND 
		iou.wTranType NOT IN ('CWO','TSO')
	AND 
		RIGHT(iou.wTranType,1) = 'O'

		

	-- avoid divide by zero problem
	SELECT @sExpireCount = CASE WHEN @sExpireCount = 0 THEN NULL ELSE @sExpireCount END,
		   @sExpireDay = CASE WHEN @sExpireDay = 0 THEN NULL ELSE @sExpireDay END,
		   @sExpireAmt = CASE WHEN @sExpireAmt = 0 THEN NULL ELSE @sExpireAmt END,
		   @sMixExpireDay = CASE WHEN @sMixExpireDay = 0 THEN NULL ELSE @sMixExpireDay END
		
	--SELECT @sLstThreeMthExpireCountProp = (ISNULL(@sLstThreeMthExpireCount, 0)/ @sExpireCount) *100,
	--	   @sLstSixMthExpireCountProp = (ISNULL(@sLstSixMthExpireCount, 0)/ @sExpireCount) * 100,
	--	   @sLstThreeMthExpireDayProp = ISNULL(@sLstThreeMthExpireDay, 0)/ @sExpireDay,
	--	   @sLstSixMthExpireDayProp = ISNULL(@sLstSixMthExpireDay, 0)/ @sExpireDay,
	--	   @sLstThreeExpireAmtProp = (ISNULL(@sLstThreeExpireAmt, 0)	/ @sExpireAmt) * 100,
	--	   @sLstSixExpireAmtProp = (ISNULL(@sLstSixExpireAmt, 0) / @sExpireAmt) * 100



		--SELECT
		--ISNULL(@sLstThreeMthExpireCount, 0)		AS wLstThreeMthExpireCount,
		--ISNULL(@sExpireCount, 0)				AS wExpireCount,
		--ISNULL(@sLstThreeMthExpireDay, 0)		AS wLstThreeMthExpireDay,
		--ISNULL(@sExpireDay, 0)					AS wExpireDay,
		--ISNULL(@sLstThreeExpireAmt, 0)			AS wLstThreeExpireAmt,
		--ISNULL(@sLstSixExpireAmt, 0)			AS wLstSixExpireAmt,
		--ISNULL(@sExpireAmt, 0)					AS wExpireAmt,			
		--ISNULL(@sLstThreeMixExpireDay, 0)		AS wLstThreeMixExpireDay,
		--ISNULL(@sMixExpireDay, 0)				AS wMixExpireDay 

	--最後開工時間和金額, 有額度而無用天數	
		SELECT 
		TOP 1
		@sLstMarkerDate = wDate , 
		@sLstMarkerAmt = wAmount,
		@sLstMarkerCurrCode =  wCurrCode
	
	FROM 
		#sIOUTran iou
	
	WHERE 
		iou.wAgentCodeIn = @sAgentCodeIn 
	AND  
		RIGHT(iou.wTranType,1) = 'O'
	AND 
		iou.wTranType NOT IN ('CWO','TSO')
	ORDER BY wCurDateTime DESC 

	SELECT 
		TOP 1
		@sLstMarkerDay = DATEDIFF(DAY,DATEADD(DAY, -1, CAST(ISNULL(wCheckOutDateTime,wCurDateTime) AS DATE)), dbo.fnUTC8Now() )
	
	FROM 
		#sIOUTran iou
	
	WHERE 
		iou.wAgentCodeIn = @sAgentCodeIn 
	AND  
		RIGHT(iou.wTranType,1) = 'O'
	AND 
		iou.wTranType NOT IN ('CWO','TSO')
	ORDER BY wCurDateTime DESC 

	SELECT 
		TOP 1
		@sLstMarkerDate = CASE WHEN @sLstMarkerDate > wDate THEN @sLstMarkerDate ELSE wDate END , 
		@sLstMarkerAmt = CASE WHEN @sLstMarkerDate > wDate THEN @sLstMarkerAmt ELSE wAmount END ,
		@sLstMarkerCurrCode =  CASE WHEN @sLstMarkerDate > wDate THEN @sLstMarkerCurrCode ELSE wSettleCurrCode END 
	
	FROM 
		#sSpecialIOUTran iou
	
	WHERE 
		iou.wAgentCodeIn = @sAgentCodeIn 
	AND  
		RIGHT(iou.wTranType,1) = 'O'
	AND 
		iou.wTranType NOT IN ('CWO','TSO')
	ORDER BY wCurDateTime DESC 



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
		#sSpecialIOUTran iou
	
	WHERE 
		iou.wAgentCodeIn = @sAgentCodeIn 
	AND  
		RIGHT(iou.wTranType,1) = 'O'
	AND 
		iou.wTranType NOT IN ('CWO','TSO')
	ORDER BY wCurDateTime DESC 


	SELECT CAST(ISNULL(@sLstThreeMthExpireCount, 0) AS INT) AS LstThreeMthExpireCount ,
		   ISNULL(@sLstThreeMthExpireCountProp, 0) AS LstThreeMthExpireCountProp ,
		   CAST(ISNULL(@sLstSixMthExpireCount, 0) AS INT) AS LstSixMthExpireCount ,
		   ISNULL(@sLstSixMthExpireCountProp, 0) AS LstSixMthExpireCountProp ,
		   ISNULL(@sLstThreeMthExpireDayProp, 0) AS LstThreeMthExpireDayProp ,
		   ISNULL(@sLstSixMthExpireDayProp, 0) AS LstSixMthExpireDayProp ,
		   ISNULL(@sLstThreeExpireAmtProp, 0) AS LstThreeExpireAmtProp ,
		   ISNULL(@sLstSixExpireAmtProp, 0) AS LstSixExpireAmtProp ,
		   CAST(ISNULL(@sLstThreeMixExpireDay, 0) AS INT) AS LstThreeMixExpireDay ,
		   CAST(ISNULL(@sLstSixMixExpireDay, 0) AS INT) AS LstSixMixExpireDay,
		   @sLstMarkerDate							AS LstMarkerDate,
		   ISNULL(@sLstMarkerCurrCode, '')						AS LstMarkerCurrCode,
		   ISNULL(@sLstMarkerAmt, 0)				AS LstMarkerAmt,	
		   ISNULL(@sLstMarkerDay, 0)				AS LstMarkerDay

			

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#sSpecialIOUTran') IS NOT NULL
		DROP TABLE #sSpecialIOUTran
	IF OBJECT_ID('tempdb..#sIOUTran') IS NOT NULL
		DROP TABLE #sIOUTran

END


GO
