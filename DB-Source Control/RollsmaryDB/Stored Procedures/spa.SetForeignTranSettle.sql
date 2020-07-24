SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****133- eForeignTranSettle ****/
	 CREATE PROCEDURE [spa].[SetForeignTranSettle]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pRtnTable		CHAR(1),		-- Y | N 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eForeignTranSettle', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	    --select * from @sReturnRowID return;
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eForeignTranSettle
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCurDateTime datetime2(7),wDate date,wShift char(1),
	                    wAgentCodeIn varchar(14), wCapitalType VARCHAR(15), wCommRate numeric(18, 4),wRatio numeric(18, 4),wCapitalCurrCode varchar(3),wCapitalCommission numeric(18, 4),
	                    wCapitalDrink numeric(18, 4),wCapitalExpense numeric(18, 4),wCapitalCashOut numeric(18, 4),wCapitalCashIn NUMERIC(18,4),wCapitalRedEnv NUMERIC(18,4),
						wCapitalPettyCash NUMERIC(18,4),wCapitalExpRebate NUMERIC(18,4),wCapitalDiscountRebate numeric(18, 4),wCapitalRealWinLoss numeric(18, 4),
						wCustCurrCode varchar(3),wCustCommission numeric(18, 4),wCustDrink numeric(18, 4),wCustDiscountRebate numeric(18, 4),wCustRealWinLoss numeric(18, 4),
	                    wSettleCurrCode varchar(3),wSettleCommission numeric(18, 4),wSettleDrink numeric(18, 4),wSettleDiscountRebate numeric(18, 4),wSettleRealWinLoss numeric(18, 4),
	                    wSettleRealWinLossDiff numeric(18, 4),wSettleCommissionDiff numeric(18, 4),wSettleDrinkDiff numeric(18, 4),wSettleExchangeDiff numeric(18, 4),wCommissionHKD numeric(18, 4),
	                    wDrinkHKD numeric(18, 4),wRealWinLossHKD numeric(18, 4),wRealWinLossDiffHKD numeric(18, 4),wCommissionDiffHKD numeric(18, 4),wDrinkDiffHKD numeric(18, 4),
	                    wExchangeDiffHKD numeric(18, 4),wSettleDateTime datetime2(7),wType varchar(15),wUpdBy bigint,wUpdDt datetime2(7),
	                    wForeignTourNo varchar(20),wForeignTranRID bigint,wTranDate datetime2(7),wForeignAgentCodeIn varchar(14),wParticipantName nvarchar(40),
	                    wDrinkRate numeric(18, 4),wFxRate numeric(12, 6),wDiscountRebateRate numeric(18, 4),wAirTicketRebate numeric(18, 4),wCapitalAirTicketRebate numeric(18, 4),
	                    wCustAirTicketRebate numeric(18, 4),wSettleExpense numeric(18, 4),wSettleCashOut numeric(18, 4),wSettleCashIn NUMERIC(18,4),wSettleRedEnv NUMERIC(18,4),
						wSettlePettyCash NUMERIC(18,4),wSettleExpRebate NUMERIC(18,4),wSettleAirTicketRebate numeric(18, 4),wRemark nvarchar(1000),
						wCapitalQuickRepayCommRebate NUMERIC(18,4), wCustQuickRepayCommRebate NUMERIC(18,4), wSettleQuickRepayCommRebate NUMERIC(18,4),
						wCapitalFCashRollQuickRepayRebate NUMERIC(18,4), wCustFCashRollQuickRepayRebate NUMERIC(18,4), wSettleFCashRollQuickRepayRebate NUMERIC(18,4),
	                    wCapitalTips numeric(18, 4),wDateFxRate numeric(12,6), wDateFxRateDiv numeric(12,6)
	    )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				--UPDATE #sDataSet SET RowID = 0;
				--SELECT @sRecCount = COUNT(*) FROM #sDataSet
				--WHILE @sRuningIndex <= @sRecCount BEGIN
				--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				--	UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	   --             SET @sRuningIndex = @sRuningIndex + 1;
				--END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eForeignTranSettle
				INSERT INTO 
					[dbo].[eForeignTranSettle](wCompNo,wCurDateTime,wDate,wShift,
	                    wAgentCodeIn, wCapitalType,wCommRate,wRatio,wCapitalCurrCode,wCapitalCommission,
	                    wCapitalDrink,wCapitalExpense,wCapitalCashOut,wCapitalCashIn,wCapitalRedEnv,
						wCapitalPettyCash,wCapitalExpRebate,wCapitalDiscountRebate,wCapitalRealWinLoss,
	                    wCustCurrCode,wCustCommission,wCustDrink,wCustDiscountRebate,wCustRealWinLoss,
	                    wSettleCurrCode,wSettleCommission,wSettleDrink,wSettleDiscountRebate,wSettleRealWinLoss,
	                    wSettleRealWinLossDiff,wSettleCommissionDiff,wSettleDrinkDiff,wSettleExchangeDiff,wCommissionHKD,
	                    wDrinkHKD,wRealWinLossHKD,wRealWinLossDiffHKD,wCommissionDiffHKD,wDrinkDiffHKD,
	                    wExchangeDiffHKD,wSettleDateTime,wType,wUpdBy,wUpdDt,
	                    wForeignTourNo,wForeignTranRID,wTranDate,wForeignAgentCodeIn,wParticipantName,
	                    wDrinkRate,wFxRate,wDiscountRebateRate,wAirTicketRebate,wCapitalAirTicketRebate,
	                    wCustAirTicketRebate,wSettleExpense,wSettleCashOut,wSettleCashIn,wSettleRedEnv,
						wSettlePettyCash,wSettleExpRebate,wSettleAirTicketRebate,wRemark,
						wCapitalQuickRepayCommRebate, wCustQuickRepayCommRebate, wSettleQuickRepayCommRebate,
						wCapitalFCashRollQuickRepayRebate, wCustFCashRollQuickRepayRebate, wSettleFCashRollQuickRepayRebate,
	                    wCapitalTips,wDateFxRate,wDateFxRateDiv)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eForeignTranSettle','','N','N','N','') to get below string
					wCompNo,wCurDateTime,wDate,wShift,
	                    wAgentCodeIn, ISNULL(wCapitalType, ''),wCommRate,wRatio,wCapitalCurrCode,wCapitalCommission,
	                    wCapitalDrink,wCapitalExpense,wCapitalCashOut,wCapitalCashIn,wCapitalRedEnv,
						wCapitalPettyCash,wCapitalExpRebate,wCapitalDiscountRebate,wCapitalRealWinLoss,
	                    wCustCurrCode,wCustCommission,wCustDrink,wCustDiscountRebate,wCustRealWinLoss,
	                    wSettleCurrCode,wSettleCommission,wSettleDrink,wSettleDiscountRebate,wSettleRealWinLoss,
	                    wSettleRealWinLossDiff,wSettleCommissionDiff,wSettleDrinkDiff,wSettleExchangeDiff,wCommissionHKD,
	                    wDrinkHKD,wRealWinLossHKD,wRealWinLossDiffHKD,wCommissionDiffHKD,wDrinkDiffHKD,
	                    wExchangeDiffHKD,wSettleDateTime,wType,wUpdBy,wUpdDt,
	                    wForeignTourNo,wForeignTranRID,wTranDate,wForeignAgentCodeIn,wParticipantName,
	                    wDrinkRate,wFxRate,wDiscountRebateRate,wAirTicketRebate,wCapitalAirTicketRebate,
	                    wCustAirTicketRebate,wSettleExpense,wSettleCashOut,wSettleCashIn,wSettleRedEnv,
						wSettlePettyCash,wSettleExpRebate,wSettleAirTicketRebate,wRemark,
						ISNULL(wCapitalQuickRepayCommRebate, 0), ISNULL(wCustQuickRepayCommRebate, 0), ISNULL(wSettleQuickRepayCommRebate, 0),
						ISNULL(wCapitalFCashRollQuickRepayRebate, 0), ISNULL(wCustFCashRollQuickRepayRebate, 0), ISNULL(wSettleFCashRollQuickRepayRebate, 0),
	                    wCapitalTips,wDateFxRate,wDateFxRateDiv
				FROM
					#sDataSet

				UPDATE #sDataSet SET RowID = SCOPE_IDENTITY()
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eForeignTranSettle','','N','N','Y','tmp') to get below string
						wCompNo = tmp.wCompNo,wCurDateTime = tmp.wCurDateTime,wDate = tmp.wDate,wShift = tmp.wShift,wAgentCodeIn = tmp.wAgentCodeIn, wCapitalType = ISNULL(tmp.wCapitalType, ''),
	                    wCommRate = tmp.wCommRate,wRatio = tmp.wRatio,wCapitalCurrCode = tmp.wCapitalCurrCode,wCapitalCommission = tmp.wCapitalCommission,wCapitalDrink = tmp.wCapitalDrink,
	                    wCapitalExpense = tmp.wCapitalExpense,wCapitalCashOut = tmp.wCapitalCashOut,wCapitalCashIn = tmp.wCapitalCashIn,wCapitalRedEnv = tmp.wCapitalRedEnv,
						wCapitalPettyCash = tmp.wCapitalPettyCash,wCapitalExpRebate=tmp.wCapitalExpRebate,wCapitalDiscountRebate = tmp.wCapitalDiscountRebate,wCapitalRealWinLoss = tmp.wCapitalRealWinLoss,wCustCurrCode = tmp.wCustCurrCode,
	                    wCustCommission = tmp.wCustCommission,wCustDrink = tmp.wCustDrink,wCustDiscountRebate = tmp.wCustDiscountRebate,wCustRealWinLoss = tmp.wCustRealWinLoss,wSettleCurrCode = tmp.wSettleCurrCode,
	                    wSettleCommission = tmp.wSettleCommission,wSettleDrink = tmp.wSettleDrink,wSettleDiscountRebate = tmp.wSettleDiscountRebate,wSettleRealWinLoss = tmp.wSettleRealWinLoss,wSettleRealWinLossDiff = tmp.wSettleRealWinLossDiff,
	                    wSettleCommissionDiff = tmp.wSettleCommissionDiff,wSettleDrinkDiff = tmp.wSettleDrinkDiff,wSettleExchangeDiff = tmp.wSettleExchangeDiff,wCommissionHKD = tmp.wCommissionHKD,wDrinkHKD = tmp.wDrinkHKD,
	                    wRealWinLossHKD = tmp.wRealWinLossHKD,wRealWinLossDiffHKD = tmp.wRealWinLossDiffHKD,wCommissionDiffHKD = tmp.wCommissionDiffHKD,wDrinkDiffHKD = tmp.wDrinkDiffHKD,wExchangeDiffHKD = tmp.wExchangeDiffHKD,
	                    wSettleDateTime = tmp.wSettleDateTime,wType = tmp.wType,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wForeignTourNo = tmp.wForeignTourNo,
	                    wForeignTranRID = tmp.wForeignTranRID,wTranDate = tmp.wTranDate,wForeignAgentCodeIn = tmp.wForeignAgentCodeIn,wParticipantName = tmp.wParticipantName,wDrinkRate = tmp.wDrinkRate,
	                    wFxRate = tmp.wFxRate,wDiscountRebateRate = tmp.wDiscountRebateRate,wAirTicketRebate = tmp.wAirTicketRebate,wCapitalAirTicketRebate = tmp.wCapitalAirTicketRebate,wCustAirTicketRebate = tmp.wCustAirTicketRebate,
	                    wSettleExpense = tmp.wSettleExpense,wSettleCashOut = tmp.wSettleCashOut,wSettleCashIn = tmp.wSettleCashIn,wSettleRedEnv = tmp.wSettleRedEnv,
						wSettlePettyCash = tmp.wSettlePettyCash,wSettleExpRebate = tmp.wSettleExpRebate,wSettleAirTicketRebate = tmp.wSettleAirTicketRebate,wRemark = tmp.wRemark,wCapitalTips = tmp.wCapitalTips,
						wCapitalQuickRepayCommRebate = ISNULL(tmp.wCapitalQuickRepayCommRebate, 0), wCustQuickRepayCommRebate = ISNULL(tmp.wCustQuickRepayCommRebate, 0), wSettleQuickRepayCommRebate = ISNULL(tmp.wSettleQuickRepayCommRebate, 0),
						wCapitalFCashRollQuickRepayRebate = ISNULL(tmp.wCapitalFCashRollQuickRepayRebateRate, 0), wCustFCashRollQuickRepayRebate = ISNULL(tmp.wCustFCashRollQuickRepayRebate, 0), wSettleFCashRollQuickRepayRebate = ISNULL(tmp.wSettleFCashRollQuickRepayRebate, 0),
						wDateFxRate = tmp.wDateFxRate, wDateFxRateDiv = tmp.wDateFxRateDiv
	            FROM
	            	[dbo].[eForeignTranSettle] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eForeignTranSettle] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			IF @pRtnTable = 'Y' BEGIN
				SELECT
	        		    RowID = RowID
				FROM
	        		    #sDataSet
			END
	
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
	
	    EXEC sp_xml_removedocument @sDocHandle
	END
GO
