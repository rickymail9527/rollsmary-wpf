SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[GetTelebetAgentWalletBalByAgentCodeIn]
(
/*

		版面: 電投 - > 好易投錢包管理Dtl
		Remark:  OP#17393  好E投錢包記錄增加顯示戶口的貨幣,點數,佔成  20180517
		[telb].[GetTelebetAgentWalletBalByAgentCodeIn] '1000010180'
*/

	@pAgentCodeIn	VARCHAR(14)
)
AS
    BEGIN
        SET NOCOUNT ON;

		--Return dbml
		--DECLARE @rtnTable AS TABLE(
		--	 wAgentCodeIn  VARCHAR(14),
		--	 wAgentCName  NVARCHAR(30),
		--	 wAgentCode  NVARCHAR(20),
		--	 wAgentCode_Display NVARCHAR(30),
		--	 wCurrCode VARCHAR(3),
		--	 wRatio NUMERIC(18,4),
		--	 wInAmount NUMERIC(18,4),
		--	 wOutAmount NUMERIC(18,4),
		--	 wWinLossAmount NUMERIC(18,4),
		--	 wRemainAmount NUMERIC(18,4)
		--);
		--SELECT *  FROM @rtnTable;
		--End Return dbml

		DECLARE @RatioList AS TABLE(
			wCurrCode VARCHAR(3),
			wRatio DECIMAL(18,4)
		);

		INSERT INTO @RatioList ( wCurrCode, wRatio )
		VALUES ('CNY', 0),
			   ('CNY', 50.0000),
			   ('CNY', 85.0000), --2018-08-02 好E投  代理佣金(18年8月1日起) CNY 從88-->85,   HKD 從86-->80,
			   ('CNY', 88.0000),
			   ('HKD', 0),
			   ('HKD', 50.0000),
			   ('HKD', 80.0000),
			   ('HKD', 86.0000);

		CREATE TABLE #sGameHistWinLoss (
			wSessionID		BIGINT,
			wAgentCodeIn	VARCHAR(14),
			wRatio			DECIMAL(18,4),
			wCurrCode		VARCHAR(3),
			wWinlossAmt		DECIMAL(18,4),
			wAmount			DECIMAL(18,4)
		)

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
		SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');

		--先獲取在場的SessionID和佔成比例等
		INSERT INTO #sGameHistWinLoss ( wSessionID, wAgentCodeIn, wRatio, wCurrCode, wWinlossAmt, wAmount )		
		SELECT 
			ett.wSessionID, 
			ett.wAgentCodeIn, 
			ett.wRatio,
			ett.wCurrCode,
			0,
			0
		FROM dbo.eTelebetTran ett
		WHERE ett.wStatus = 'O'
			AND (@pAgentCodeIn = '' OR wAgentCodeIn = @pAgentCodeIn)
			AND ett.wSessionID > 0
		GROUP BY ett.wSessionID, ett.wAgentCodeIn, ett.wRatio, ett.wCurrCode

		;WITH cteWinLoss AS (
			SELECT eebgh.wSessionID, SUM(eebgh.wWinlossAmt) AS wWinLoss
			FROM #sGameHistWinLoss ghw
			INNER JOIN telb.eEasyBetGameHist eebgh ON eebgh.wSessionID = ghw.wSessionID
			WHERE eebgh.wTranType = 'BH'
			GROUP BY eebgh.wSessionID
		 ),cteTelebetAmt AS (
			SELECT ett.wSessionID,
			SUM(CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE - 1 END * ettd.wAmount) AS wAmount
			FROM #sGameHistWinLoss ghw
			INNER JOIN dbo.eTelebetTran ett ON ett.wSessionID = ghw.wSessionID
			INNER JOIN dbo.eTelebetTranDtl ettd ON ettd.wTelebetTranRid = ett.RowID
			WHERE wtype IN ('FUND_IN', 'FUND_OUT')
			GROUP BY ett.wSessionID
		 )
		 UPDATE ghw
		 SET ghw.wWinlossAmt = ISNULL(cw.wWinLoss,0), ghw.wAmount = ISNULL(ct.wAmount,0)
		 FROM #sGameHistWinLoss ghw
		 LEFT JOIN cteWinLoss cw ON cw.wSessionID = ghw.wSessionID
		 LEFT JOIN cteTelebetAmt ct ON ct.wSessionID = ghw.wSessionID

		IF	 @pAgentCodeIn = ''
		BEGIN 
			;WITH cteTotalSum AS (
				SELECT '' AS wAgentCodeIn, '' AS wAgentCName,'' AS wAgentCode, '' AS wAgentCode_Display,r.wCurrCode,r.wRatio,
						SUM(IIF(awb.wActionType <>'ASSIGN_POINT',awb.wAmount,0)) AS wInAmount,
						SUM(IIF(awb.wActionType = 'ASSIGN_POINT',ABS(awb.wAmount),0)) AS wOutAmount,
						ISNULL(SUM(awb.wAmount),0) AS wRemainAmount
				FROM @RatioList AS r 
				LEFT JOIN telb.eTelebetAgentWalletBal AS awb 
					ON r.wCurrCode = awb.wCurrCode 
					AND r.wRatio = awb.wRatio				
				GROUP BY r.wCurrCode,r.wRatio
			), cteWinLossSum AS (
				SELECT 
					sghwl.wRatio, 
					sghwl.wCurrCode, 
					SUM(sghwl.wWinlossAmt + sghwl.wAmount) AS wOutAmount,
					SUM(sghwl.wWinlossAmt) AS wWinLossAmount
				FROM #sGameHistWinLoss sghwl 
				GROUP BY sghwl.wRatio, sghwl.wCurrCode
			)
			SELECT 
				cts.wAgentCodeIn, 
				cts.wAgentCName, 
				cts.wAgentCode, 
				cts.wAgentCode_Display, 
				cts.wCurrCode, 
				cts.wRatio,
				cts.wInAmount, 
				ISNULL(cwls.wOutAmount,0) AS wOutAmount, 
				ISNULL(cwls.wWinLossAmount,0) AS wWinLossAmount,
				cts.wRemainAmount
			FROM cteTotalSum cts
			LEFT JOIN cteWinLossSum cwls
				ON cwls.wRatio = cts.wRatio
				AND cwls.wCurrCode = cts.wCurrCode
			ORDER BY cts.wCurrCode,cts.wRatio

		END
        ELSE	
		BEGIN

			;WITH telebetAgentWalletBal AS(
				SELECT * FROM telb.eTelebetAgentWalletBal  WHERE wAgentCodeIn = @pAgentCodeIn
			),	
			cteAmount AS(
				SELECT awb.wAgentCodeIn, r.wCurrCode,r.wRatio,
						SUM(IIF(awb.wActionType <> 'ASSIGN_POINT',awb.wAmount,0)) AS wInAmount,
						SUM(IIF(awb.wActionType = 'ASSIGN_POINT',ABS(awb.wAmount),0)) AS wOutAmount,						
						ISNULL(SUM (awb.wAmount), 0) AS wRemainAmount
				FROM @RatioList AS r 
				LEFT JOIN telebetAgentWalletBal AS awb 
					ON r.wCurrCode = awb.wCurrCode 
					AND r.wRatio = awb.wRatio			
				GROUP BY awb.wAgentCodeIn, r.wCurrCode, r.wRatio
			), 
			cteWinLossSum AS (
				SELECT 
					sghwl.wRatio, 
					sghwl.wCurrCode, 
					SUM(sghwl.wWinlossAmt + sghwl.wAmount) AS wOutAmount,
					SUM(sghwl.wWinlossAmt) AS wWinLossAmount
				FROM #sGameHistWinLoss sghwl 
				GROUP BY sghwl.wRatio, sghwl.wCurrCode
			)
			SELECT 
				ma.wAgentCodeIn,
				ma.wCName AS wAgentCName,
				ma.wAgentCode,
				ma.wAgentCode_Display,
				amt.wCurrCode,
				amt.wRatio,
				amt.wInAmount,
				ISNULL(sghwl.wOutAmount, 0) AS wOutAmount,
				ISNULL(sghwl.wWinLossAmount,0) AS wWinLossAmount, 
				ISNULL(amt.wRemainAmount,0) AS wRemainAmount
			FROM dbo.mAgent AS ma
			INNER JOIN cteAmount AS amt
				ON amt.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN cteWinLossSum sghwl
				ON sghwl.wRatio = amt.wRatio
				AND sghwl.wCurrCode = amt.wCurrCode
			WHERE ma.wAgentCodeIn = @pAgentCodeIn
			ORDER BY amt.wCurrCode,amt.wRatio;
		END

		IF OBJECT_ID('tempdb..#sGameHistWinLoss') IS NOT NULL
			DROP TABLE #sGameHistWinLoss
    END;
GO
