SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTelebetWalletTran_CalcRemainAmount_ByRowID]
(
	 @inputAgentCodeIn	VARCHAR(14)
	 ,@inputCurrCode	VARCHAR(3)
	 ,@inputRatio		NUMERIC(18,4)
	 ,@inputRowID		bigint	
	 ,@pErrCode			INT = 0 OUTPUT
     ,@pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
		SET NOCOUNT ON;

		----------------------------------------------------------------------------------
		--Var
		----------------------------------------------------------------------------------
		DECLARE 
			@RatioList AS TABLE(
				CurrCode	VARCHAR(3)
				,Ratio		DECIMAL(18,4)
			)

		DECLARE	
			@pAgentCodeIn			VARCHAR(14)
			,@tempFinalOutputAmount	NUMERIC(18,4);

		----------------------------------------------------------------------------------
		--select result temp. value - Part1
		-->ref to [SUNERP].[spq].[GetTelebetWalletBalByAgentCodeIn] 
		----------------------------------------------------------------------------------
		SET @pAgentCodeIn = @inputAgentCodeIn;
		SELECT @pErrCode = 0, @pErrMsg = '';

		BEGIN TRY
			INSERT INTO @RatioList ( CurrCode
									, Ratio )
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
					AdmissionID		BIGINT
					,AgentCodeIn	VARCHAR(14)
					,Ratio			DECIMAL(18,4)
					,CurrCode		VARCHAR(3)
					,WinlossAmt		DECIMAL(18,4)
					,Amount			DECIMAL(18,4)
			)

			SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');

			--先獲取在場的SessionID和佔成比例等
			INSERT INTO #sGameHistWinLoss 
						( 
							AdmissionID
							, AgentCodeIn
							, Ratio
							, CurrCode
							, WinlossAmt
							, Amount 
						)		
			SELECT 
					tt.AdmissionID
					,tt.AgentCodeIn
					,tt.Ratio
					,tt.CurrCode
					,0
					,0
			FROM dbo.TelebetTran tt
			WHERE tt.SysStatus = 'O'
					AND (@pAgentCodeIn = '' OR AgentCodeIn = @pAgentCodeIn)
					AND tt.AdmissionID > 0
			GROUP BY tt.AdmissionID
					, tt.AgentCodeIn
					, tt.Ratio
					, tt.CurrCode;
		
			WITH cteWinLoss AS (
				SELECT 
					tgh.AdmissionID
					, SUM(tgh.WinlossAmt) AS WinLossAmt
				FROM #sGameHistWinLoss ghw
					INNER JOIN dbo.TelebetGameHist tgh ON tgh.AdmissionID = ghw.AdmissionID
				WHERE tgh.TranTypeCd = 'BH'
				GROUP BY tgh.AdmissionID
			)
			,cteTelebetAmt AS (
					SELECT ttd.AdmissionID
						,SUM(CASE WHEN ttd.ActionType = 'FUND_IN' THEN 1 
							ELSE - 1 
							END * ttd.Amount) AS Amount
					FROM #sGameHistWinLoss ghw
						INNER JOIN dbo.TelebetTranDtl ttd ON ttd.AdmissionID = ghw.AdmissionID
					WHERE ttd.ActionType IN ('FUND_IN', 'FUND_OUT')
					GROUP BY ttd.AdmissionID
			 )
			 UPDATE ghw
				 SET ghw.WinlossAmt = ISNULL(cw.WinLossAmt,0)
				 , ghw.Amount = ISNULL(ct.Amount,0)
			 FROM #sGameHistWinLoss ghw
			 LEFT JOIN cteWinLoss cw ON cw.AdmissionID = ghw.AdmissionID
			 LEFT JOIN cteTelebetAmt ct ON ct.AdmissionID = ghw.AdmissionID;

		 
			WITH cteTelebetWalletBal AS(
				SELECT * 
				FROM dbo.TelebetWalletBal  
				WHERE AgentCodeIn = @pAgentCodeIn
			)	
			,cteAmount AS(
				SELECT 
					ctwb.AgentCodeIn
					,r.CurrCode
					,r.Ratio
					,SUM(IIF(ctwb.ActionType NOT IN ( 'ASSIGN_POINT','TB_ASSIGN_POINT'),ctwb.Amount,0)) AS InAmount
					,SUM(IIF(ctwb.ActionType IN ('ASSIGN_POINT','TB_ASSIGN_POINT'),ABS(ctwb.Amount),0)) AS OutAmount
					,ISNULL(SUM (ctwb.Amount), 0) AS RemainAmount
				FROM @RatioList AS r 
					LEFT JOIN cteTelebetWalletBal AS ctwb 
						ON r.CurrCode = ctwb.CurrCode 
						AND r.Ratio = ctwb.Ratio			
				GROUP BY ctwb.AgentCodeIn
						, r.CurrCode
						, r.Ratio
			) 
			,cteWinLossSum AS (
				SELECT 
					sghwl.Ratio
					,sghwl.CurrCode
					,SUM(sghwl.WinlossAmt + sghwl.Amount) AS OutAmount
					,SUM(sghwl.WinlossAmt) AS WinLossAmount
				FROM #sGameHistWinLoss sghwl 
				GROUP BY sghwl.Ratio
						, sghwl.CurrCode
			)
			,cteNotReturnMAmt AS(  -- 2019-05-07，OP#26233,好E投錢包中加入未回M大數
				SELECT 
					twt.AgentCodeIn
					, twt.Ratio
					, twt.CurrCode
					, SUM((iou.wAmount - iou.wTotSetAmt)) AS NotReturnMAmt ---未回M大數
				FROM SUNERP.dbo.TelebetWalletTran twt WITH(NOLOCK)
				INNER JOIN RollsMary.dbo.eIOUTran iou WITH(NOLOCK) 
				ON iou.wGuid = twt.UUIDMarker
				GROUP BY twt.AgentCodeIn
						, twt.Ratio
						, twt.CurrCode
			)
			,tempTable_finalResultTemp AS(
				SELECT 
						ma.wAgentCodeIn AS AgentCodeIn
						,ma.wCName AS AgentCName
						,ma.wAgentCode AS AgentCode
						,ma.wAgentCode_Display AS AgentCode_Display
						,amt.CurrCode
						,amt.Ratio
						,amt.InAmount
						,ISNULL(sghwl.OutAmount, 0) AS OutAmount
						,ISNULL(sghwl.WinLossAmount,0) AS WinLossAmount
						,ISNULL(nrma.NotReturnMAmt,0) AS NotReturnMAmt
						,ISNULL(amt.RemainAmount,0) AS RemainAmount
						,ISNULL(amt.RemainAmount,0) * ((100 - ISNULL(amt.Ratio,0))/100)  AS RemainAmountActual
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
						and amt.CurrCode = @inputCurrCode
						and amt.Ratio = @inputRatio
			)
			----------------------------------------------------------------------------------
			--select result temp. value - Part 2
			----------------------------------------------------------------------------------
			SELECT 
				@tempFinalOutputAmount = temp.RemainAmount
			FROM 
				tempTable_finalResultTemp as temp

			select 
				@tempFinalOutputAmount = isnull(@tempFinalOutputAmount,0)
			----------------------------------------------------------------------------------
			--update remain amount
			--[SUNERP].dbo.TelebetWalletTran - GrpTotAmoun 
			----------------------------------------------------------------------------------
			UPDATE [SUNERP].dbo.TelebetWalletTran 
				SET GrpTotAmount = @tempFinalOutputAmount
			where RowID = @inputRowID
						        
			----------------------------------------------------------------------------------
			--drop object
			----------------------------------------------------------------------------------				 
			IF OBJECT_ID('tempdb..#sGameHistWinLoss') IS NOT NULL
			DROP TABLE #sGameHistWinLoss
		END TRY
		BEGIN CATCH
			DECLARE 
        				@sErrorNum INT, 
						@sCatchErrorMessage NVARCHAR(4000), 
						@xstate INT,
						@sProcedureName VARCHAR(100),
						@sRtnCodeLog INT,
						@sErrMessageLog NVARCHAR(4000)
        
						SET @sErrorNum = ERROR_NUMBER();
						SET @sCatchErrorMessage = ERROR_MESSAGE();
						SET @xstate = XACT_STATE();
						SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
					IF ISNULL(@pErrCode, 0) = 0 BEGIN
        				SET @pErrCode = 999;
					END
					SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
		END CATCH;

END
GO
