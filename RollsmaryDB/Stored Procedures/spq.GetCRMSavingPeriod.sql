SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetCRMSavingPeriod]
(
	/*		
		exec [spq].[GetCRMSavingPeriod] '1000010016','201401','201407'
		exec [spq].[GetCRMSavingPeriod] '1000015893','201301','201407'
		exec [spq].[GetCRMSavingPeriod] '1000029859','201301','201407'
		exec [spq].[GetCRMSavingPeriod] '1600010270','201301','201407'
		exec [spq].[GetCRMSavingPeriod] '1000048634','201301','201507'
		;
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pFYearMth AS VARCHAR(6),
	@pTYearMth AS VARCHAR(6)

)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sCountMonth	AS INT
	DECLARE @sSavingAmt		AS DECIMAL(18,4)
	DECLARE @sMthAmt		AS DECIMAL(18,4)
	DECLARE @sSavingCount	AS INT
	DECLARE @sTransferCount		AS DECIMAL(18,4)
	DECLARE @sTransferCountIn	AS DECIMAL(18,4)
	DECLARE @sTransferCountOut	AS DECIMAL(18,4)

	DECLARE @sFDateTime AS datetime,
			@sTDateTime AS datetime


	SELECT @sCountMonth =  DATEDIFF(MONTH,CAST (LEFT(@pFYearMth,4) + '-' + RIGHT(@pFYearMth,2) + '-1' AS DATE), CAST (LEFT(@pTYearMth,4) + '-' + RIGHT(@pTYearMth,2) + '-1' AS DATE)) + 1
			--GET 存款金額
            /*
			SELECT 
				@sSavingAmt =  SUM(wCashChip * wFxRate) 
			FROM 
				eChipTran ec 
			INNER JOIN 
				mSettlePeriod ms on ec.wPeriodCodeIn = ms.wPeriodCodeIn 
			WHERE
				ec.wAgentCodeIn = @pAgentCodeIn
			And
				(ms.wYear + wMonth >= @pFYearMth And ms.wYear + wMonth <= @pTYearMth)
			And
				wType = 'B' 
			And
				wIsInternal = 'N'
			*/
            -- Terry Email Dated: 2015-02-06 12:03
			;WITH cteAllChipTran AS (
				SELECT RowID, wAgentCodeIn, wType, wPeriodCodeIn, wTranType, wCashChip, wCurrCode, wIsTransfer
				FROM dbo.eChipTran AS ect WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wType, wPeriodCodeIn, wTranType, wCashChip, wCurrCode, wIsTransfer
				FROM arch.vwChipTran AS vct WITH (nolock) 
			)
			SELECT ec.* INTO #sAllChipTran 
			FROM cteAllChipTran ec WITH (nolock) 
			INNER JOIN 
				mSettlePeriod ms on ec.wPeriodCodeIn = ms.wPeriodCodeIn
			WHERE
				ec.wAgentCodeIn = @pAgentCodeIn
			AND
				(ms.wYear + wMonth <= @pTYearMth)
			AND
				ec.wType = 'B'

            SELECT 
				@sSavingAmt = SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wCashChip * cp.wFxRate)
			FROM 
				#sAllChipTran ec 
			INNER JOIN 
				mSettlePeriod ms on ec.wPeriodCodeIn = ms.wPeriodCodeIn 
			LEFT JOIN
				mCurrencyPeriod cp ON ec.wCurrCode = cp.wCurrCode AND cp.wToCurrCode = 'HKD' AND cp.wYearMth = ''
			WHERE
				ec.wAgentCodeIn = @pAgentCodeIn
			AND
				(ms.wYear + wMonth <= @pTYearMth)
			AND
				ec.wType = 'B'
		
    		/*
			--GET 月息金額
			SELECT 
				@sMthAmt = SUM(wAmount * wFxRate) 
			FROM 
				eCapitalTran ec
			INNER JOIN 
				mSettlePeriod ms on ec.wPeriodCodeIn = ms.wPeriodCodeIn 
			WHERE
				ec.wAgentCodeIn = @pAgentCodeIn
			And
				(ms.wYear + wMonth >= @pFYearMth And ms.wYear + wMonth <= @pTYearMth)
			And
				wType = 'M' 
			And
				wIsInternal = 'N'
            */
            -- Terry Email Dated: 2015-02-06 12:03
			;WITH cteAllCapitalTran AS (
				SELECT RowID, wTranType, wAmount, wFxRate, wPeriodCodeIn, wAgentCodeIn, wType, wIsInternal 
				FROM dbo.eCapitalTran AS ect WITH (nolock)
				UNION ALL
				SELECT RowID, wTranType, wAmount, wFxRate, wPeriodCodeIn, wAgentCodeIn, wType, wIsInternal  
				FROM arch.vwCapitalTran AS vct WITH (nolock)
			)
			SELECT 
				@sMthAmt = SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wAmount * wFxRate) 
			FROM 
				cteAllCapitalTran ec
			INNER JOIN 
				mSettlePeriod ms on ec.wPeriodCodeIn = ms.wPeriodCodeIn 
			WHERE
				ec.wAgentCodeIn = @pAgentCodeIn
			And
				ms.wYear + wMonth <= @pTYearMth
			And
				wType = 'M'
			And
				wIsInternal = 'N'
			
			GROUP BY wAgentCodeIn
					
            -- 平均結存數
			
			--Get Start Datetime
			SELECT TOP 1 @sFDateTime = wStartDateTime 
			FROM mSettlePeriod
			WHERE wYear + wMonth = @pFYearMth
			
			--Get End Datetime
			SELECT TOP 1 @sTDateTime = wEndDateTime 
			FROM mSettlePeriod
			WHERE wYear + wMonth = @pTYearMth
			
			--select @pFYearMth, @pTYearMth, @sFDateTime, @sTDateTime, (datediff(day, CONVERT(DATE, @sFDateTime), CONVERT(DATE, @sTDateTime))+ 1)
			
			-- Start Amount, the last transaction before start datetime
			;WITH cteAllChipTran AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wCurDateTime, wType, wTotSetAmt_Cash, wCashChip , wTranType, wFxRate
				FROM dbo.eChipTran AS ect WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wCurDateTime, wType, wTotSetAmt_Cash, wCashChip , wTranType, wFxRate 
				FROM arch.vwChipTran AS vct WITH (nolock) 
			), cteLastChipTran AS (
				SELECT wAgentCodeIn,
					wCurrCode,
					max(wCurDateTime) AS wLastChipTranBDateTime
				FROM cteAllChipTran ect
				WHERE wType = 'B'
					AND ect.wCurDateTime <= @sFDateTime
					AND ect.wAgentCodeIn = @pAgentCodeIn
				GROUP BY wAgentCodeIn,
					wCurrCode
			
			), cteAllTransaction AS (
				SELECT 'H' AS wValue, DATEDIFF(day, @sFDateTime, @sTDateTime) + 1 AS wDateDifference,
					ect.*
				FROM cteAllChipTran ect
				INNER JOIN cteLastChipTran clct
					ON clct.wAgentCodeIn = ect.wAgentCodeIn
						AND clct.wLastChipTranBDateTime = ect.wCurDateTime
						AND clct.wCurrCode = ect.wCurrCode
				
				UNION ALL
				-- Period Transaction
				SELECT 'D' as wValue, DATEDIFF(day, CONVERT(DATE, ect.wCurDateTime), @sTDateTime) + 1 AS wDateDifference,
					*
				FROM cteAllChipTran ect
				WHERE wType = 'B'
					AND ect.wAgentCodeIn = @pAgentCodeIn
					AND ect.wCurDateTime BETWEEN @sFDateTime AND @sTDateTime
			), 
			--SELECT * FROM cteAllTransaction
			cteAvgAmountByCurr AS (
			SELECT wAgentCodeIn
				 , wCurrCode
				 , Sum(CASE WHEN wValue = 'H' THEN wTotSetAmt_Cash ELSE wCashChip END * 
					   CASE WHEN wValue = 'H' THEN 1 ELSE (CASE WHEN wTranType like '%R' THEN -1 ELSE 1 END) END 
					   * wDateDifference  * wFxRate) / (datediff(day, CONVERT(DATE, @sFDateTime), CONVERT(DATE, @sTDateTime))+ 1) AS wAvgChipAmt
			FROM cteAllTransaction
			GROUP BY wAgentCodeIn, wCurrCode
			)
			
			SELECT @sSavingAmt = SUM(caabc.wAvgChipAmt * fgc.wFxRate) FROM cteAvgAmountByCurr caabc
			LEFT JOIN (Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) fgc
			on caabc.wCurrCode = fgc.wCurr        
            
					
			--GET 存取次數
			SELECT 
				@sSavingCount = COUNT(*),
				@sTransferCount = SUM(CASE WHEN ec.wIsTransfer = 'Y' THEN 1 ELSE 0 END),
				@sTransferCountIn =	SUM(CASE WHEN ec.wIsTransfer = 'Y' THEN CASE WHEN ec.wTranType = 'CS' Then 1 ELSE 0 END ELSE 0 END),
				@sTransferCountOut = SUM(CASE WHEN ec.wIsTransfer = 'Y' THEN CASE WHEN ec.wTranType = 'CR' Then 1 ELSE 0 END ELSE 0 END),
                -- Terry Email Dated: 2015-02-06 12:03
				@sTransferCountIn =	SUM(CASE WHEN ec.wTranType = 'CS' Then 1 ELSE 0 END),
				@sTransferCountOut = SUM(CASE WHEN ec.wTranType = 'CR' Then 1 ELSE 0 END)
			FROM 
				#sAllChipTran ec 
			INNER JOIN 
				mSettlePeriod ms on ec.wPeriodCodeIn = ms.wPeriodCodeIn 
			WHERE
				ec.wAgentCodeIn = @pAgentCodeIn
			And
				(ms.wYear + wMonth >= @pFYearMth and ms.wYear + wMonth <= @pTYearMth)
			And
				wType = 'B' 
			
			GROUP BY wAgentCodeIn
		
			--DECLARE @sintLoop			INT
			--DECLARE @sttlSavingAmt 	DECIMAL(22,4) = 0
			--DECLARE @sLoopYearMth		NVARCHAR(6)
			----計萛 Period 中的計每個月的存款總和
			--SET @sintLoop = 0
			--WHILE (@sintLoop <= @sCountMonth)
			--BEGIN
			--	-- GET 由開始月份到最後月份
			--	SET @sLoopYearMth = 
			--				CAST(YEAR(
			--						DATEADD(MONTH,@sintLoop,
			--						CAST(LEFT(@pFYearMth,4) + '-' + RIGHT(@pFYearMth,2) + '-1' AS DATE))) AS NVARCHAR) +  
			--				CONVERT(CHAR(2),
			--						DATEADD(MONTH,@sintLoop,
			--						CAST (LEFT(@pFYearMth,4) + '-' + RIGHT(@pFYearMth,2) + '-1' AS DATE)),1)
			--	PRINT @sLoopYearMth
			--	SELECT 
			--		@sttlSavingAmt = @sttlSavingAmt +  SUM(wCashChip * wFxRate) 
			--	FROM 
			--		eChipTran ec 
			--	INNER JOIN 
			--		mSettlePeriod ms on ec.wPeriodCodeIn = ms.wPeriodCodeIn 
			--	WHERE
			--		ec.wAgentCodeIn = @pAgentCodeIn
			--	And
			--		(ms.wYear + wMonth = @sLoopYearMth)
			--	And
			--		wType = 'B' 
			--	And
			--		wIsInternal = 'N'
			--	And
			--		wTranType = 'CS'
			--	GROUP BY wAgentCodeIn

			--SET @sintLoop = @sintLoop + 1
    
			--END


		SELECT 
			wSaving  = CAST (ISNULL(@sSavingAmt,0) AS DECIMAL(18,4)), 
			wMthSavingAmt = CAST(ISNULL(@sMthAmt,0) AS DECIMAL(18,4)),
			wTranCount = CAST(@sSavingCount AS INT),
			wAvgSavingAmt = CAST(@sSavingAmt AS DECIMAL(18,4)),
			wAvgTransferCount = CAST((@sTransferCount / @sCountMonth) AS DECIMAL(18,4)),
			wAvgTransferCountIn = isnull(CAST((@sTransferCountIn / @sCountMonth) AS DECIMAL(18,4)),0),
			wAvgTransferCountOut = isnull(CAST((@sTransferCountOut / @sCountMonth) AS DECIMAL(18,4)),0)
		
		IF OBJECT_ID('tempdb..#sAllChipTran') IS NOT NULL
			DROP TABLE #sAllChipTran;
END




GO
