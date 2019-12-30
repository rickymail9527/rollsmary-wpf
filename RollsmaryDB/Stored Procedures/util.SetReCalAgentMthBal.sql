SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[SetReCalAgentMthBal]
	(
	    @pFromYearMth varchar(6) = '',
		@pToYearMth varchar(6) = '',
		@pAgentCodeIn varchar(14) = '',
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        --@sThisTableName			VARCHAR(50) = 'eIOUWarn', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1--,
	        --@sRowID					BIGINT = 0,
	        --@sDocHandle				INT
	        
	 --   DECLARE @sReturnRowID TABLE (
	 --   	RowID		BIGINT
	 --   )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    
	    
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			  IF ISNULL(@pFromYearMth,'') = '' OR ISNULL(@pToYearMth,'') = '' BEGIN
				SET @pErrCode = 1;
				RAISERROR ('From/To YearMth is not allowed empty', 16, 1);
			  END
	        
	        SELECT wYear, wMonth, wStartDateTime, wEndDateTime  
					INTO #SettlePeriod
					FROM  mSettlePeriod sp
					WHERE wCompNo = 95 
					AND (CAST(sp.wYear AS varchar(4)) + CAST(sp.wMonth AS varchar(2))) >= @pFromYearMth  
					AND @pToYearMth >=(CAST(sp.wYear AS varchar(4)) + CAST(sp.wMonth AS varchar(2)))

					CREATE TABLE #AgentBal(
		
						[wAgentCodeIn] [varchar](14),
						[wCurrCode] [varchar](3),
						[wYear] [varchar](4),
						[wMonth] [varchar](2),
						[wTranType] [varchar](2),
						[wLineGrp] [nvarchar](10),
						[wChip_S_Cash] [numeric](18, 6),
						[wChip_S_CashChip] [numeric](18, 6),
						[wChip_S_Cheque] [numeric](18, 6),
						[wChip_W_Remittance] [numeric](18, 6),
						[wChip_W_Comm] [numeric](18, 6),
						[wChip_W_Win] [numeric](18, 6),
						--[wINChip_S_Cash] [numeric](18, 6),
						--[wINChip_S_CashChip] [numeric](18, 6),
						--[wINChip_S_Cheque] [numeric](18, 6),
						--[wINChip_W_Remittance] [numeric](18, 6),
						--[wINChip_W_Comm] [numeric](18, 6),
						--[wINChip_W_Win] [numeric](18, 6),
						[wTranCount] [int]
		
					);
	
					CREATE TABLE #AgentBalDtl(
		
						[wAgentCodeIn] [varchar](14),
						[wCurrCode] [varchar](3),
						[wYear] [varchar](4),
						[wMonth] [varchar](2),
						[wTranType] [varchar](2),
						[wLineGrp] [nvarchar](10),
						[wChip_S_Cash] [numeric](18, 6),
						[wChip_S_CashChip] [numeric](18, 6),
						[wChip_S_Cheque] [numeric](18, 6),
						[wChip_W_Remittance] [numeric](18, 6),
						[wChip_W_Comm] [numeric](18, 6),
						[wChip_W_Win] [numeric](18, 6),
						[wINChip_S_Cash] [numeric](18, 6),
						[wINChip_S_CashChip] [numeric](18, 6),
						[wINChip_S_Cheque] [numeric](18, 6),
						[wINChip_W_Remittance] [numeric](18, 6),
						[wINChip_W_Comm] [numeric](18, 6),
						[wINChip_W_Win] [numeric](18, 6),
						[wTranCount] [int]
		
					);

					CREATE TABLE #AgentBalMthResult(
		
						[wAgentCodeIn] [varchar](14),
						[wCurrCode] [varchar](3),
						[wYear] [varchar](4),
						[wMonth] [varchar](2),
						[wLineGrp] [nvarchar](10),
						[wChip_S_Cash] [numeric](18, 6),
						[wChip_S_CashChip] [numeric](18, 6),
						[wChip_S_Cheque] [numeric](18, 6),
						[wChip_W_Remittance] [numeric](18, 6),
						[wChip_W_Comm] [numeric](18, 6),
						[wChip_W_Win] [numeric](18, 6)

					);

					DELETE FROM mAgentMthBal
					WHERE (wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn='')
					AND  (CAST(wYear AS varchar(4)) + CAST (wMonth AS varchar(2))) >= @pFromYearMth AND (CAST(wYear AS varchar(4)) + CAST (wMonth AS varchar(2))) <= @pToYearMth 

					DELETE FROM mAgentMthBalDTL
					WHERE (wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn='')
					AND  (CAST(wYear AS varchar(4)) + CAST (wMonth AS varchar(2))) >= @pFromYearMth AND (CAST(wYear AS varchar(4)) + CAST (wMonth AS varchar(2))) <= @pToYearMth 

					;With cteTranType AS (
						SELECT DISTINCT wTranType FROM eChipTran
					)
					INSERT INTO #AgentBal (wAgentCodeIn, wCurrCode, wYear, wMonth, wTranType)	
					SELECT wAgentCodeIn, c.wCurrCode, s.wYear, s.wMonth, t.wTranType 
					FROM mAgent a, #SettlePeriod s, mCurrency c, cteTranType t
					WHERE a.wStatus = 'A' AND a.wType ='AGENT' AND  a.wCreateDate <= s.wStartDateTime 
					AND (a.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
					ORDER BY wAgentCodeIn, wCurrCode, wYear, wMonth
	
					;With cteChipTran AS (
						select ect.wAgentCodeIn,  ect.wCurrCode, ect.wGuid,
						sp.wYear, sp.wMonth, ect.wTranType, 
						SUM(CASE WHEN wStoreType = 'STORE_C'  THEN wCashChip ELSE 0 END  ) AS wChip_S_Cash,
						SUM(CASE WHEN wStoreType = 'STORE_CC' THEN wCashChip ELSE 0 END  ) AS wChip_S_CashChip,
						SUM(CASE WHEN wStoreType = 'STORE_CH' THEN wCashChip ELSE 0 END  ) AS wChip_S_Cheque,
						SUM(CASE WHEN wStoreType = 'WIN' THEN wCashChip ELSE 0 END  ) AS wChip_W_Win,
						SUM(CASE WHEN wStoreType = 'WIN_R' THEN wCashChip ELSE 0 END  ) AS wChip_W_Win_R,
						SUM(CASE WHEN wStoreType = 'WIN_C' THEN wCashChip ELSE 0 END  ) AS wChip_W_Win_C,
						SUM(CASE WHEN ect.wIsInternal = 'N' AND   --不需要算內部數的
						(ect.wPrtPage = 1 OR ect.wPrtPage IS NULL) -- 只計算prtPage = 1
						 and wStoreType = 'STORE_C'  THEN wCashChip ELSE 0 END  ) AS wINChip_S_Cash,
						SUM(CASE WHEN ect.wIsInternal = 'N' AND   --不需要算內部數的
						(ect.wPrtPage = 1 OR ect.wPrtPage IS NULL) -- 只計算prtPage = 1
						 and wStoreType = 'STORE_CC' THEN wCashChip ELSE 0 END  ) AS wINChip_S_CashChip,
						SUM(CASE WHEN ect.wIsInternal = 'N' AND   --不需要算內部數的
						(ect.wPrtPage = 1 OR ect.wPrtPage IS NULL) -- 只計算prtPage = 1
						and wStoreType = 'STORE_CH' THEN wCashChip ELSE 0 END  ) AS wINChip_S_Cheque,
						SUM(CASE WHEN ect.wIsInternal = 'N' AND   --不需要算內部數的
						(ect.wPrtPage = 1 OR ect.wPrtPage IS NULL) -- 只計算prtPage = 1
						and wStoreType = 'WIN' THEN wCashChip ELSE 0 END  ) AS wINChip_W_Win,
						SUM(CASE WHEN ect.wIsInternal = 'N' AND   --不需要算內部數的
						(ect.wPrtPage = 1 OR ect.wPrtPage IS NULL) -- 只計算prtPage = 1
						and wStoreType = 'WIN_R' THEN wCashChip ELSE 0 END  ) AS wINChip_W_Win_R,
						SUM(CASE WHEN ect.wIsInternal = 'N' AND   --不需要算內部數的
						(ect.wPrtPage = 1 OR ect.wPrtPage IS NULL) -- 只計算prtPage = 1
						and wStoreType = 'WIN_C' THEN wCashChip ELSE 0 END ) AS wINChip_W_Win_C,
						CASE WHEN ect.wIsInternal = 'N' AND   --不需要算內部數的
						(ect.wPrtPage = 1 OR ect.wPrtPage IS NULL) THEN 'Y' ELSE 'N' END AS IsCount
						FROM  #SettlePeriod sp 
						INNER JOIN eChipTran ect 
						ON ect.wCurDateTime >= sp.wStartDateTime AND ect.wCurDateTime <= sp.wEndDateTime
						WHERE ect.wType ='B' AND (ect.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
						GROUP BY ect.wAgentCodeIn, ect.wCurrCode, ect.wGuid,
						sp.wYear,  sp.wMonth, ect.wTranType, ect.wIsInternal, ect.wPrtPage
					),
					 cteResultWithInOutCount AS (
						SELECT wAgentCodeIn, wCurrCode,wYear, wMonth, wTranType, 
						SUM(wChip_S_Cash) AS wChip_S_Cash, SUM(wChip_S_CashChip) AS wChip_S_CashChip, SUM(wChip_S_Cheque) AS wChip_S_Cheque,
						SUM(wChip_W_Win) AS wChip_W_Win, SUM(wChip_W_Win_R) AS wChip_W_Win_R, SUM(wChip_W_Win_C) AS wChip_W_Win_C,
						SUM(wINChip_S_Cash) AS wINChip_S_Cash, SUM(wINChip_S_CashChip) AS wINChip_S_CashChip, SUM(wINChip_S_Cheque) AS wINChip_S_Cheque,
						SUM(wINChip_W_Win) AS wINChip_W_Win, SUM(wINChip_W_Win_R) AS wINChip_W_Win_R, SUM(wINChip_W_Win_C) AS wINChip_W_Win_C,
						SUM(CASE WHEN IsCount ='Y' THEN 1 ELSE 0 END ) AS wTranCount
						FROM cteChipTran ect 
						GROUP BY wAgentCodeIn, wCurrCode,wYear, wMonth, wTranType
					 )
					INSERT INTO #AgentBalDtl (wAgentCodeIn, wCurrCode, wYear, wMonth, wTranType, wChip_S_Cash, wChip_S_CashChip,
						wChip_S_Cheque, wChip_W_Remittance, wChip_W_Comm, wChip_W_Win, wINChip_S_Cash, wINChip_S_CashChip, wINChip_S_Cheque,
						wINChip_W_Remittance, wINChip_W_Comm, wINChip_W_Win, wTranCount)
					SELECT wAgentCodeIn, wCurrCode, wYear, wMonth, wTranType, wChip_S_Cash, wChip_S_CashChip, wChip_S_Cheque, wChip_W_Win,
						wChip_W_Win_R, wChip_W_Win_C, wINChip_S_Cash, wINChip_S_CashChip, wINChip_S_Cheque, wINChip_W_Win_R, wINChip_W_Win_C,
						wINChip_W_Win, wTranCount
					 FROM cteResultWithInOutCount ct
					ORDER By ct.wYear , CAST(ct.wMonth AS INT), ct.wCurrCode, ct.wTranType DESC

					UPDATE
						ap
					SET
						ap.wChip_S_Cash	= rc.wChip_S_Cash,
						ap.wChip_S_CashChip = rc.wChip_S_CashChip,
						ap.wChip_S_Cheque	= rc.wChip_S_Cheque,
						ap.wChip_W_Remittance = rc.wChip_W_Remittance,
						ap.wChip_W_Comm = rc.wChip_W_Comm,
						ap.wChip_W_Win = rc.wChip_W_Win,
						ap.wTranCount = rc.wTranCount
					FROM #AgentBal AS ap
					INNER JOIN #AgentBalDtl rc
					ON ap.wAgentCodeIn = rc.wAgentCodeIn AND ap.wCurrCode = rc.wCurrCode AND ap.wYear = rc.wYear
					AND ap.wMonth = rc.wMonth AND ap.wTranType = rc.wTranType;

					DECLARE 
					@wChip_S_Cash numeric(18, 6),
					@wChip_S_CashChip numeric(18, 6),
					@wChip_S_Cheque numeric(18, 6),
					@wChip_W_Win_R numeric(18, 6),
					@wChip_W_Win_C numeric(18, 6),
					@wChip_W_Win numeric(18, 6)
	
					INSERT INTO #AgentBalMthResult (wAgentCodeIn, wCurrCode, wYear, wMonth, wChip_S_Cash, wChip_S_CashChip, wChip_S_Cheque, wChip_W_Remittance, wChip_W_Comm, wChip_W_Win)
					SELECT wAgentCodeIn, wCurrCode, wYear, wMonth,  
							  SUM(CASE WHEN wTranType = 'CS' THEN wChip_S_Cash ELSE (wChip_S_Cash * -1) END) AS wChip_S_Cash,
							  SUM(CASE WHEN wTranType = 'CS' THEN wChip_S_CashChip ELSE (wChip_S_CashChip * -1) END) AS wChip_S_CashChip,
							  SUM(CASE WHEN wTranType = 'CS' THEN wChip_S_Cheque ELSE (wChip_S_Cheque * -1) END) AS wChip_S_Cheque,
							  SUM(CASE WHEN wTranType = 'CS' THEN wChip_W_Remittance ELSE (wChip_W_Remittance * -1) END) AS wChip_W_Remittance,
							  SUM(CASE WHEN wTranType = 'CS' THEN wChip_W_Comm ELSE (wChip_W_Comm * -1) END) AS wChip_W_Comm,
							  SUM(CASE WHEN wTranType = 'CS' THEN wChip_W_Win ELSE (wChip_W_Win * -1) END) AS wChip_W_Win
						FROM #AgentBal
						GROUP BY wAgentCodeIn, wCurrCode, wYear, wMonth

					;WITH cteMinMth AS (
						SELECT wAgentCodeIn, wCurrCode, MIN(wYear) AS wYear, MIN(wMonth) AS wMonth
						FROM #AgentBalMthResult 
						GROUP BY wAgentCodeIn, wCurrCode
					),
					cteLastMth AS (
						SELECT  ab.wAgentCodeIn, ab.wCurrCode, MAX(ab.wYear) AS wYear, MAX(ab.wMonth) AS wMonth
						FROM mAgentMthBal ab
						INNER JOIN cteMinMth mm
						ON ab.wAgentCodeIn = mm.wAgentCodeIn AND ab.wCurrCode = mm.wCurrCode 
						AND (CAST(ab.wYear AS varchar(4)) + CAST (ab.wMonth AS varchar(2))) <(CAST(mm.wYear AS varchar(4)) + CAST(mm.wMonth AS varchar(2)))
						GROUP BY ab.wAgentCodeIn, ab.wCurrCode
					)
					INSERT INTO #AgentBalMthResult (wAgentCodeIn, wCurrCode, wYear, wMonth, wChip_S_Cash, wChip_S_CashChip, wChip_S_Cheque, wChip_W_Remittance, wChip_W_Comm, wChip_W_Win)
					SELECT mb.wAgentCodeIn, mb.wCurrCode, mb.wYear, mb.wMonth, mb.wChip_S_Cash, mb.wChip_S_CashChip, mb.wChip_S_Cheque, mb.wChip_W_Remittance, mb.wChip_W_Comm, mb.wChip_W_Win FROM cteLastMth lm
					INNER JOIN mAgentMthBal mb
					ON mb.wAgentCodeIn = lm.wAgentCodeIn AND mb.wCurrCode = lm.wCurrCode AND mb.wYear = lm.wYear AND mb.wMonth = lm.wMonth
	
					;With cteResult AS (
						SELECT ROW_NUMBER() OVER (PARTITION BY ap.wAgentCodeIn, ap.wCurrCode ORDER BY ap.wAgentCodeIn, ap.wCurrCode, ap.wYear, ap.wMonth )  AS RN , *
						FROM #AgentBalMthResult ap
						)
					UPDATE cteResult
					SET
					wChip_S_Cash = CASE WHEN RN = 1  THEN  ISNULL(wChip_S_Cash,0) ELSE ISNULL(@wChip_S_Cash,0) END,
					@wChip_S_Cash = CASE WHEN RN = 1 THEN ISNULL(wChip_S_Cash,0) ELSE ISNULL(@wChip_S_Cash,0) + ISNULL(wChip_S_Cash,0) END ,

					wChip_S_CashChip = CASE WHEN RN = 1  THEN  ISNULL(wChip_S_CashChip,0) ELSE ISNULL(@wChip_S_CashChip,0) END,
					@wChip_S_CashChip = CASE WHEN RN = 1 THEN ISNULL(wChip_S_CashChip,0) ELSE ISNULL(@wChip_S_CashChip,0) + ISNULL(wChip_S_CashChip,0) END ,

					wChip_S_Cheque = CASE WHEN RN = 1  THEN  ISNULL(wChip_S_Cheque,0) ELSE ISNULL(@wChip_S_Cheque,0) END,
					@wChip_S_Cheque = CASE WHEN RN = 1 THEN ISNULL(wChip_S_Cheque,0) ELSE ISNULL(@wChip_S_Cheque,0) + ISNULL(wChip_S_Cheque,0) END ,

					wChip_W_Remittance = CASE WHEN RN = 1  THEN  ISNULL(wChip_W_Remittance,0) ELSE ISNULL(@wChip_W_Win_R,0) END,
					@wChip_W_Win_R = CASE WHEN RN = 1 THEN ISNULL(wChip_W_Remittance,0) ELSE ISNULL(@wChip_W_Win_R,0) + ISNULL(wChip_W_Remittance,0) END ,

					wChip_W_Comm = CASE WHEN RN = 1  THEN  ISNULL(wChip_W_Comm,0) ELSE ISNULL(@wChip_W_Win_C,0) END,
					@wChip_W_Win_C = CASE WHEN RN = 1 THEN ISNULL(wChip_W_Comm,0) ELSE ISNULL(@wChip_W_Win_C,0) + ISNULL(wChip_W_Comm,0) END ,

					wChip_W_Win = CASE WHEN RN = 1  THEN  ISNULL(wChip_W_Win,0) ELSE ISNULL(@wChip_W_Win,0) END,
					@wChip_W_Win = CASE WHEN RN = 1 THEN ISNULL(wChip_W_Win,0) ELSE ISNULL(@wChip_W_Win,0) + ISNULL(wChip_W_Win,0) END 

					INSERT INTO mAgentMthBalDtl(wAgentCodeIn, wCurrCode, wYear, wMonth ,wTranType ,wStoreCashChip, wChip_Store, wChip_Win, wLineGrp, wChip_S_Cash, wChip_S_CashChip, wChip_S_Cheque, wChip_W_Remittance, wChip_W_Comm, wChip_W_Win, wTranCount)
					SELECT wAgentCodeIn, wCurrCode, wYear, wMonth, wTranType,
						(wINChip_S_Cash + wINChip_S_CashChip + wINChip_S_Cheque + wINChip_W_Remittance + wINChip_W_Comm + wINChip_W_Win),
						(wINChip_S_Cash + wINChip_S_CashChip + wINChip_S_Cheque),
						(wINChip_W_Remittance + wINChip_W_Comm + wINChip_W_Win),
						'',
						wINChip_S_Cash,
						wINChip_S_CashChip,
						wINChip_S_Cheque,
						wINChip_W_Remittance,
						wINChip_W_Comm,
						wINChip_W_Win,
						wTranCount
					FROM #AgentBalDtl
	
					INSERT INTO mAgentMthBal (wAgentCodeIn, wCurrCode, wYear, wMonth, wStoreCashChip, wChip_Store, wChip_Win, wLineGrp, wChip_S_CashChip,wChip_S_Cash, wChip_S_Cheque, wChip_W_Remittance, wChip_W_Comm, wChip_W_Win)
					SELECT wAgentCodeIn, wCurrCode, wYear, wMonth,  
					(wChip_S_Cash + wChip_S_CashChip + wChip_S_Cheque + wChip_W_Remittance + wChip_W_Comm + wChip_W_Win),
					(wChip_W_Remittance + wChip_S_Cash + wChip_S_CashChip + wChip_S_Cheque),
					(wChip_W_Comm + wChip_W_Win),
					'',
					wChip_S_Cash,
					wChip_S_CashChip,
					wChip_S_Cheque,
					wChip_W_Remittance,
					wChip_W_Comm,
					wChip_W_Win
					FROM #AgentBalMthResult  
					WHERE (CAST(wYear AS varchar(4)) + CAST (wMonth AS varchar(2))) >= @pFromYearMth 

					IF object_id('tempdb..#SettlePeriod') IS NOT NULL
							DROP TABLE #SettlePeriod
					IF object_id('tempdb..#AgentBal') IS NOT NULL
							DROP TABLE #AgentBal
					IF object_id('tempdb..#AgentBalDtl') IS NOT NULL
							DROP TABLE #AgentBalDtl
					IF object_id('tempdb..#AgentBalMthResult') IS NOT NULL
							DROP TABLE #AgentBalMthResult
	
	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END
			
	    END TRY
	    BEGIN CATCH
			DECLARE 
	        	@sErrorNum INT, 
	            @sCatchErrorMessage NVARCHAR(4000), 
	            @xstate INT,
	            @sProcedureName VARCHAR(100),
	            @sRtnCodeLog INT,
	            @sErrMessageLog NVARCHAR(4000)
	        
			SELECT 
	        	@sErrorNum = ERROR_NUMBER(), 
	            @sCatchErrorMessage = ERROR_MESSAGE(), 
	            @xstate = XACT_STATE(), 
	            @sProcedureName = OBJECT_NAME(@@PROCID)
			
	        IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        	SET @pErrCode = 999;
	        END
	        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    
	END
GO
