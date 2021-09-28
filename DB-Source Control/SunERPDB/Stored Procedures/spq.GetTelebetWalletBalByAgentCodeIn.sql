SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetWalletBalByAgentCodeIn]
(
/*
		2019-05-07，OP#26233,好E投錢包中加入未回M大數
		版面: 電投 - > 好易投錢包管理Dtl
		Remark:  OP#17393  好E投錢包記錄增加顯示戶口的貨幣,點數,佔成  20180517
		exec [spq].[GetTelebetWalletBalByAgentCodeIn] ''
*/

	@pAgentCodeIn	VARCHAR(14)
)
AS
    BEGIN
        SET NOCOUNT ON;

		--Return dbml
		--DECLARE @rtnTable AS TABLE(
		--	 AgentCodeIn  VARCHAR(14),
		--	 AgentCName  NVARCHAR(30),
		--	 AgentCode  NVARCHAR(20),
		--	 AgentCode_Display NVARCHAR(30),
		--	 CurrCode VARCHAR(3),
		--	 Ratio NUMERIC(18,4),
		--	 InAmount NUMERIC(18,4),
		--	 OutAmount NUMERIC(18,4),
		--     NotReturnMAmt NUMERIC(18,4),
		--	 WinLossAmount NUMERIC(18,4),
		--	 RemainAmount NUMERIC(18,4), --2019-05-07，OP#26233,好E投錢包中加入未回M大數
		--   RemainAmountActual NUMERIC(18,4),   --OP#24801,錢包餘點實際金額
		--   AmountCash NUMERIC(18,4),	 
		--	 AmountMarker NUMERIC(18,4)		  
		--);
		--SELECT *  FROM @rtnTable;
		--End Return dbml

		DECLARE @RatioList AS TABLE(
			CurrCode VARCHAR(3),
			Ratio DECIMAL(18,4)
		);

		----------------------------------------------------------------------------------
		--pls check [SUNERP].[spq].[SetTelebetWalletTran_CalcRemainAmount_ByRowID] when you update @RatioList 's  value
		INSERT INTO @RatioList ( CurrCode, Ratio )
		VALUES ('CNY', 0),
			   ('CNY', 50.0000),
			   ('CNY', 85.0000), --2018-08-02 好E投  代理佣金(18年8月1日起) CNY 從88-->85,   HKD 從86-->80,
			   ('CNY', 87.0000),
			   ('CNY', 88.0000),
			   ('HKD', 0),
			   ('HKD', 50.0000),
			   ('HKD', 80.0000),
			   ('HKD', 83.0000),
			   ('HKD', 86.0000);
		

		CREATE TABLE #sGameHistWinLoss (
			AdmissionID		BIGINT,
			AgentCodeIn		VARCHAR(14),
			Ratio			DECIMAL(18,4),
			CurrCode		VARCHAR(3),
			WinlossAmt		DECIMAL(18,4),
			Amount			DECIMAL(18,4)
		)

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
		SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');

		--先獲取在場的SessionID和佔成比例等
		INSERT INTO #sGameHistWinLoss ( AdmissionID, AgentCodeIn, Ratio, CurrCode, WinlossAmt, Amount )		
		SELECT 
			tt.AdmissionID, 
			tt.AgentCodeIn, 
			tt.Ratio,
			tt.CurrCode,
			0,
			0
		FROM dbo.TelebetTran tt
		WHERE tt.SysStatus = 'O'
			AND (@pAgentCodeIn = '' OR AgentCodeIn = @pAgentCodeIn)
			AND tt.AdmissionID > 0
		GROUP BY tt.AdmissionID, tt.AgentCodeIn, tt.Ratio, tt.CurrCode

		;WITH cteWinLoss AS (
			SELECT tgh.AdmissionID, SUM(tgh.WinlossAmt) AS WinLossAmt
			FROM #sGameHistWinLoss ghw
			INNER JOIN dbo.TelebetGameHist tgh ON tgh.AdmissionID = ghw.AdmissionID
			WHERE tgh.TranTypeCd = 'BH'
			GROUP BY tgh.AdmissionID
		 ),cteTelebetAmt AS (
			SELECT ttd.AdmissionID,
				   SUM(CASE WHEN ttd.ActionType = 'FUND_IN' THEN 1 ELSE - 1 END * ttd.Amount) AS Amount
			FROM #sGameHistWinLoss ghw
			INNER JOIN dbo.TelebetTranDtl ttd ON ttd.AdmissionID = ghw.AdmissionID
			WHERE ttd.ActionType IN ('FUND_IN', 'FUND_OUT')
			GROUP BY ttd.AdmissionID
		 )
		 UPDATE ghw
		 SET ghw.WinlossAmt = ISNULL(cw.WinLossAmt,0), ghw.Amount = ISNULL(ct.Amount,0)
		 FROM #sGameHistWinLoss ghw
		 LEFT JOIN cteWinLoss cw ON cw.AdmissionID = ghw.AdmissionID
		 LEFT JOIN cteTelebetAmt ct ON ct.AdmissionID = ghw.AdmissionID

		IF	 @pAgentCodeIn = ''
		BEGIN 
			;WITH cteTotalSum AS (
				SELECT '' AS AgentCodeIn, '' AS AgentCName,'' AS AgentCode, '' AS AgentCode_Display,r.CurrCode,r.Ratio,
						SUM(IIF(twb.ActionType <>'ASSIGN_POINT',twb.Amount,0)) AS InAmount,
						SUM(IIF(twb.ActionType = 'ASSIGN_POINT',ABS(twb.Amount),0)) AS OutAmount,
						ISNULL(SUM(twb.Amount),0) AS RemainAmount
				FROM @RatioList AS r 
				LEFT JOIN dbo.TelebetWalletBal AS twb 
					ON r.CurrCode = twb.CurrCode 
					AND r.Ratio = twb.Ratio				
				GROUP BY r.CurrCode,r.Ratio
			), cteWinLossSum AS (
				SELECT 
					sghwl.Ratio, 
					sghwl.CurrCode, 
					SUM(sghwl.WinlossAmt + sghwl.Amount) AS OutAmount,
					SUM(sghwl.WinlossAmt) AS WinLossAmount
				FROM #sGameHistWinLoss sghwl 
				GROUP BY sghwl.Ratio, sghwl.CurrCode
			),cteNotReturnMAmt AS(  ---	2019-05-07，OP#26233,好E投錢包中加入未回M大數
				SELECT '' AS AgentCodeIn, twt.Ratio, twt.CurrCode, SUM((iou.wAmount - iou.wTotSetAmt)) AS NotReturnMAmt ---未回M大數
						FROM SUNERP.dbo.TelebetWalletTran twt WITH(NOLOCK)
						INNER JOIN RollsMary.dbo.eIOUTran iou WITH(NOLOCK) 
						ON iou.wGuid = twt.UUIDMarker
						GROUP BY  twt.Ratio, twt.CurrCode
			)
			SELECT 
				cts.AgentCodeIn, 
				cts.AgentCName, 
				cts.AgentCode, 
				cts.AgentCode_Display, 
				cts.CurrCode, 
				cts.Ratio,
				cts.InAmount, 
				ISNULL(cwls.OutAmount,0) AS OutAmount, 
				ISNULL(cwls.WinLossAmount,0) AS WinLossAmount,
				ISNULL(nrma.NotReturnMAmt,0) AS NotReturnMAmt,
				cts.RemainAmount,
                ISNULL(cts.RemainAmount,0) * ((100 - ISNULL(cts.Ratio,0))/100)  AS RemainAmountActual
			FROM cteTotalSum cts
			LEFT JOIN cteNotReturnMAmt nrma 
				ON nrma.Ratio = cts.Ratio
				AND nrma.CurrCode = cts.CurrCode
			LEFT JOIN cteWinLossSum cwls
				ON cwls.Ratio = cts.Ratio
				AND cwls.CurrCode = cts.CurrCode
			ORDER BY cts.CurrCode,cts.Ratio

		END
        ELSE	
		BEGIN

			;WITH cteAmount AS(
				SELECT ctwb.AgentCodeIn, r.CurrCode,r.Ratio,
						SUM(IIF(ctwb.ActionType <> 'ASSIGN_POINT',ctwb.Amount,0)) AS InAmount,
						SUM(IIF(ctwb.ActionType = 'ASSIGN_POINT',ABS(ctwb.Amount),0)) AS OutAmount,								
						SUM(IIF(ctwb.ActionType <> 'ASSIGN_POINT',ctwb.AmountC,0)) AS AmountCash,	   						
						SUM(IIF(ctwb.ActionType <> 'ASSIGN_POINT',ctwb.AmountI+ctwb.AmountMI+ctwb.AmountCI+ctwb.AmountS,0)) AS AmountMarker,
						ISNULL(SUM (ctwb.Amount), 0) AS RemainAmount
				FROM @RatioList AS r 
				LEFT JOIN dbo.TelebetWalletBal AS ctwb 
					ON r.CurrCode = ctwb.CurrCode 
					AND r.Ratio = ctwb.Ratio			
				GROUP BY ctwb.AgentCodeIn, r.CurrCode, r.Ratio
			), 
			cteWinLossSum AS (
				SELECT 
					sghwl.Ratio, 
					sghwl.CurrCode, 
					SUM(sghwl.WinlossAmt + sghwl.Amount) AS OutAmount,
					SUM(sghwl.WinlossAmt) AS WinLossAmount
				FROM #sGameHistWinLoss sghwl 
				GROUP BY sghwl.Ratio, sghwl.CurrCode
			),
			cteNotReturnMAmt AS(  -- 2019-05-07，OP#26233,好E投錢包中加入未回M大數
				SELECT twt.AgentCodeIn, twt.Ratio, twt.CurrCode, SUM((iou.wAmount - iou.wTotSetAmt)) AS NotReturnMAmt ---未回M大數
						FROM SUNERP.dbo.TelebetWalletTran twt WITH(NOLOCK)
						INNER JOIN RollsMary.dbo.eIOUTran iou WITH(NOLOCK) 
						ON iou.wGuid = twt.UUIDMarker
						GROUP BY twt.AgentCodeIn, twt.Ratio, twt.CurrCode
			)
			SELECT 
				ma.wAgentCodeIn AS AgentCodeIn,
				ma.wCName AS AgentCName,
				ma.wAgentCode AS AgentCode,
				ma.wAgentCode_Display AS AgentCode_Display,				
				amt.CurrCode,
				amt.Ratio,
				amt.InAmount,
				ISNULL(sghwl.OutAmount, 0) AS OutAmount,
				ISNULL(sghwl.WinLossAmount,0) AS WinLossAmount, 
			    ISNULL(nrma.NotReturnMAmt,0) AS NotReturnMAmt,
				ISNULL(amt.RemainAmount,0) AS RemainAmount,
                ISNULL(amt.RemainAmount,0) * ((100 - ISNULL(amt.Ratio,0))/100)  AS RemainAmountActual, 				
				ISNULL(amt.AmountCash, 0) AmountCash,
				ISNULL(amt.AmountMarker, 0) AmountMarker
			FROM RollsMary.dbo.mAgent AS ma
			INNER JOIN cteAmount AS amt
				ON amt.AgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN cteNotReturnMAmt AS nrma ---2019-05-07，OP#26233,好E投錢包中加入未回M大數
				ON nrma.AgentCodeIn = ma.wAgentCodeIn
				   AND nrma.Ratio = amt.Ratio
				   AND nrma.CurrCode = amt.CurrCode
			LEFT JOIN cteWinLossSum sghwl
				ON sghwl.Ratio = amt.Ratio
				AND sghwl.CurrCode = amt.CurrCode
			WHERE ma.wAgentCodeIn = @pAgentCodeIn
			ORDER BY amt.CurrCode,amt.Ratio;
		END

		IF OBJECT_ID('tempdb..#sGameHistWinLoss') IS NOT NULL
			DROP TABLE #sGameHistWinLoss
    END;
GO
