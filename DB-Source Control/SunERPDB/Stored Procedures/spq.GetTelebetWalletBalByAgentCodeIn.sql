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

		--	Return dbml
		--DECLARE @rtnTable AS TABLE(
		--	 AgentCodeIn  VARCHAR(14),
		--	 AgentCName  NVARCHAR(30),
		--	 AgentCode  NVARCHAR(20),
		--	 AgentCode_Display NVARCHAR(30),
		--	 CurrCode VARCHAR(3),
		--	 Ratio NUMERIC(18,4),	  	
		--	 RemainAmount NUMERIC(18,4), --2019-05-07，OP#26233,好E投錢包中加入未回M大數  		
		--	 RemainAmountWin NUMERIC(18,4),	 
		--	 RemainAmountCash NUMERIC(18,4),	 
		--	 RemainAmountMarker NUMERIC(18,4)	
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
		VALUES --('CNY', 0),
			--   ('CNY', 50.0000),
			  -- ('CNY', 85.0000), --2018-08-02 好E投  代理佣金(18年8月1日起) CNY 從88-->85,   HKD 從86-->80,
			  -- ('CNY', 87.0000),
			 --  ('CNY', 88.0000),
			   ('HKD', 0), 
			   ('UDC', 0),
			   ('PHP', 0)
			   --('KRW', 0)
			 --  ('HKD', 50.0000),
			 --  ('HKD', 80.0000),
			 --  ('HKD', 83.0000),
			--   ('HKD', 86.0000);
		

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
			;WITH cteWalletRemainAmountWin AS (
			 SELECT  '' AgentCodeIn  , twb.CurrCode,twb.Ratio ,
				SUM(twb.Amount) RemainAmountWin FROM dbo.TelebetWalletBal twb
				WHERE 	StoreType = 'WIN'  
				GROUP BY 	 twb.CurrCode,twb.Ratio 	   			
			), cteTotalSum AS (
				SELECT '' AS AgentCodeIn, '' AS AgentCName,'' AS AgentCode, '' AS AgentCode_Display,r.CurrCode,r.Ratio,
						ISNULL(SUM(twb.Amount),0) AS RemainAmount	  ,
					    SUM(twb.AmountC) AS RemainAmountCash,	   						
						SUM(twb.AmountI+twb.AmountMI+twb.AmountCI+twb.AmountS) AS RemainAmountMarker
				FROM @RatioList AS r 
				LEFT JOIN dbo.TelebetWalletBal AS twb 
					ON r.CurrCode = twb.CurrCode 
					AND r.Ratio = twb.Ratio				
				GROUP BY r.CurrCode,r.Ratio
			), cteTotalSumResult AS (
				SELECT ctets.AgentCodeIn,
                       ctets.AgentCName,
                       ctets.AgentCode,
                       ctets.AgentCode_Display,
                       ctets.CurrCode,
                       ctets.Ratio,
                       ctets.RemainAmount,
					   ctewraw.RemainAmountWin,
                      (  ISNULL(ctets.RemainAmountCash,0) -ISNULL(ctewraw.RemainAmountWin,0) ) RemainAmountCash,
                       ctets.RemainAmountMarker		
				FROM cteTotalSum  ctets
				LEFT JOIN cteWalletRemainAmountWin ctewraw ON  ctets.CurrCode=ctewraw.CurrCode AND ctets.Ratio=ctewraw.Ratio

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
				cts.RemainAmount,			  				
				ISNULL(RemainAmountWin,0) RemainAmountWin,
				ISNULL(cts.RemainAmountCash,0) RemainAmountCash	,
				ISNULL(cts.RemainAmountMarker,0) RemainAmountMarker
			FROM cteTotalSumResult cts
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

			;WITH cteWalletRemainAmountWin AS (
			 SELECT twb.AgentCodeIn  , twb.CurrCode,twb.Ratio ,
				SUM(twb.Amount) RemainAmountWin FROM dbo.TelebetWalletBal twb
				WHERE 	StoreType = 'WIN' 
					AND twb.AgentCodeIn=@pAgentCodeIn  
				GROUP BY 	twb.AgentCodeIn	, twb.CurrCode,twb.Ratio 	   			
			), cteAmount AS(
				SELECT ctwb.AgentCodeIn, r.CurrCode,r.Ratio,										  
						SUM(ctwb.AmountC) AS RemainAmountCash,	   						
						SUM(ctwb.AmountI+ctwb.AmountMI+ctwb.AmountCI+ctwb.AmountS) AS RemainAmountMarker,
						ISNULL(SUM (ctwb.Amount), 0) AS RemainAmount
				FROM @RatioList AS r 
				LEFT JOIN dbo.TelebetWalletBal AS ctwb 
					ON r.CurrCode = ctwb.CurrCode 
					AND r.Ratio = ctwb.Ratio			
				GROUP BY ctwb.AgentCodeIn, r.CurrCode, r.Ratio
			),cteAmountResult AS(
				 SELECT ctea.AgentCodeIn,
                        ctea.CurrCode,
                        ctea.Ratio,
                        ISNULL(ctea.RemainAmountCash,0)-ISNULL(ctewraw.RemainAmountWin,0) AS RemainAmountCash,
						ctewraw.RemainAmountWin,
                        ctea.RemainAmountMarker,
                        ctea.RemainAmount FROM cteAmount  ctea
						LEFT JOIN 	cteWalletRemainAmountWin ctewraw ON ctewraw.AgentCodeIn = ctea.AgentCodeIn	 AND ctea.CurrCode=ctewraw.CurrCode AND ctea.Ratio=ctewraw.Ratio	  																													   		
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
				ISNULL(amt.RemainAmount,0) AS RemainAmount,	  				
				ISNULL(RemainAmountWin,0) AS RemainAmountWin,
				ISNULL(amt.RemainAmountCash,0) RemainAmountCash	,
				ISNULL(amt.RemainAmountMarker,0) RemainAmountMarker
			FROM cteAmountResult  AS amt  
			INNER JOIN 	RollsMary.dbo.mAgent AS ma 
				ON amt.AgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN cteNotReturnMAmt AS nrma ---2019-05-07，OP#26233,好E投錢包中加入未回M大數
				ON nrma.AgentCodeIn = amt.AgentCodeIn
				   AND nrma.Ratio = amt.Ratio
				   AND nrma.CurrCode = amt.CurrCode
			LEFT JOIN cteWinLossSum sghwl
				ON sghwl.Ratio = amt.Ratio
				AND sghwl.CurrCode = amt.CurrCode
			WHERE amt.AgentCodeIn = @pAgentCodeIn
			ORDER BY amt.CurrCode,amt.Ratio;
		END

		IF OBJECT_ID('tempdb..#sGameHistWinLoss') IS NOT NULL
			DROP TABLE #sGameHistWinLoss
    END;

GO
