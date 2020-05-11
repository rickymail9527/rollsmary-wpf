SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****99- eBPlayTranSettle ****/
	 CREATE PROCEDURE [spa].[SetBPlayTranSettle]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64),
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eBPlayTranSettle', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eBPlayTranSettle
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wRefNo varchar(15),wCompNo int,wCurDateTime datetime2(7),wDate date,
	                    wShift char(1),wAgentCodeIn varchar(14),wCommRate numeric(18, 4),wRatio numeric(18, 4),wCapitalCurrCode char(3),
	                    wCapitalCommission numeric(18, 4),wCapitalDrink numeric(18, 4),wCapitalExpense numeric(18, 4),wCapitalCashOut numeric(18, 4),wCapitalDiscountRebate numeric(18, 4),
	                    wCapitalRealWinLoss numeric(18, 4),wCustCurrCode char(3),wCustCommission numeric(18, 4),wCustDrink numeric(18, 4),wCustDiscountRebate numeric(18, 4),
	                    wCustRealWinLoss numeric(18, 4),wSettleCurrCode char(3),wSettleCommission numeric(18, 4),wSettleDrink numeric(18, 4),wSettleDiscountRebate numeric(18, 4),
	                    wSettleRealWinLoss numeric(18, 4),wSettleRealWinLossDiff numeric(18, 4),wSettleCommissionDiff numeric(18, 4),wSettleDrinkDiff numeric(18, 4),wSettleExchangeDiff numeric(18, 4),
	                    wCommissionHKD numeric(18, 4),wDrinkHKD numeric(18, 4),wRealWinLossHKD numeric(18, 4),wRealWinLossDiffHKD numeric(18, 4),wCommissionDiffHKD numeric(18, 4),
	                    wDrinkDiffHKD numeric(18, 4),wExchangeDiffHKD numeric(18, 4),wSettleDateTime datetime2(7),wType varchar(10),wUpdBy bigint,
	                    wUpdDt datetime2(7),wBPlayTranRID bigint,wTranDate date,wBPlayAgentCodeIn varchar(14),wParticipantName nvarchar(40),
	                    wDrinkRate numeric(18, 4),wFxRate numeric(12, 4),wDiscountRebateRate numeric(18, 4),wAirTicketRebate numeric(18, 4),wCapitalAirTicketRebate numeric(18, 4),
	                    wCustAirTicketRebate numeric(18, 4),wSettleExpense numeric(18, 4),wSettleCashOut numeric(18, 4),wSettleAirTicketRebate numeric(18, 4),wRemark nvarchar(1000),
	                    wCapitalTips numeric(18, 4),wTableCheckOutAmt numeric(18, 4),wDiff numeric(18, 4),wRollTranDtlRID bigint,wRollTranYearMth varchar(6),
	                    wSettleInstantTranNo varchar(14)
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
				
				-- MAIN Logic here, example here is inserting dataset to eBPlayTranSettle
				INSERT INTO 
					[dbo].[eBPlayTranSettle](wRefNo,wCompNo,wCurDateTime,wDate,
	                    wShift,wAgentCodeIn,wCommRate,wRatio,wCapitalCurrCode,
	                    wCapitalCommission,wCapitalDrink,wCapitalExpense,wCapitalCashOut,wCapitalDiscountRebate,
	                    wCapitalRealWinLoss,wCustCurrCode,wCustCommission,wCustDrink,wCustDiscountRebate,
	                    wCustRealWinLoss,wSettleCurrCode,wSettleCommission,wSettleDrink,wSettleDiscountRebate,
	                    wSettleRealWinLoss,wSettleRealWinLossDiff,wSettleCommissionDiff,wSettleDrinkDiff,wSettleExchangeDiff,
	                    wCommissionHKD,wDrinkHKD,wRealWinLossHKD,wRealWinLossDiffHKD,wCommissionDiffHKD,
	                    wDrinkDiffHKD,wExchangeDiffHKD,wSettleDateTime,wType,wUpdBy,
	                    wUpdDt,wBPlayTranRID,wTranDate,wBPlayAgentCodeIn,wParticipantName,
	                    wDrinkRate,wFxRate,wDiscountRebateRate,wAirTicketRebate,wCapitalAirTicketRebate,
	                    wCustAirTicketRebate,wSettleExpense,wSettleCashOut,wSettleAirTicketRebate,wRemark,
	                    wCapitalTips,wTableCheckOutAmt,wDiff,wRollTranDtlRID,wRollTranYearMth,
	                    wSettleInstantTranNo)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eBPlayTranSettle','','N','N','N','') to get below string
					wRefNo,wCompNo,wCurDateTime,wDate,
	                    wShift,wAgentCodeIn,wCommRate,wRatio,wCapitalCurrCode,
	                    wCapitalCommission,wCapitalDrink,wCapitalExpense,wCapitalCashOut,wCapitalDiscountRebate,
	                    wCapitalRealWinLoss,wCustCurrCode,wCustCommission,wCustDrink,wCustDiscountRebate,
	                    wCustRealWinLoss,wSettleCurrCode,wSettleCommission,wSettleDrink,wSettleDiscountRebate,
	                    wSettleRealWinLoss,wSettleRealWinLossDiff,wSettleCommissionDiff,wSettleDrinkDiff,wSettleExchangeDiff,
	                    wCommissionHKD,wDrinkHKD,wRealWinLossHKD,wRealWinLossDiffHKD,wCommissionDiffHKD,
	                    wDrinkDiffHKD,wExchangeDiffHKD,wSettleDateTime,wType,wUpdBy,
	                    wUpdDt,wBPlayTranRID,wTranDate,wBPlayAgentCodeIn,wParticipantName,
	                    wDrinkRate,wFxRate,wDiscountRebateRate,wAirTicketRebate,wCapitalAirTicketRebate,
	                    wCustAirTicketRebate,wSettleExpense,wSettleCashOut,wSettleAirTicketRebate,wRemark,
	                    wCapitalTips,wTableCheckOutAmt,wDiff,wRollTranDtlRID,wRollTranYearMth,
	                    wSettleInstantTranNo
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
	            	-- Can use dbo.fnGetAllFieldNameInTable('eBPlayTranSettle','','N','N','Y','tmp') to get below string
	wRefNo = tmp.wRefNo,wCompNo = tmp.wCompNo,wCurDateTime = tmp.wCurDateTime,wDate = tmp.wDate,wShift = tmp.wShift,
	                    wAgentCodeIn = tmp.wAgentCodeIn,wCommRate = tmp.wCommRate,wRatio = tmp.wRatio,wCapitalCurrCode = tmp.wCapitalCurrCode,wCapitalCommission = tmp.wCapitalCommission,
	                    wCapitalDrink = tmp.wCapitalDrink,wCapitalExpense = tmp.wCapitalExpense,wCapitalCashOut = tmp.wCapitalCashOut,wCapitalDiscountRebate = tmp.wCapitalDiscountRebate,wCapitalRealWinLoss = tmp.wCapitalRealWinLoss,
	                    wCustCurrCode = tmp.wCustCurrCode,wCustCommission = tmp.wCustCommission,wCustDrink = tmp.wCustDrink,wCustDiscountRebate = tmp.wCustDiscountRebate,wCustRealWinLoss = tmp.wCustRealWinLoss,
	                    wSettleCurrCode = tmp.wSettleCurrCode,wSettleCommission = tmp.wSettleCommission,wSettleDrink = tmp.wSettleDrink,wSettleDiscountRebate = tmp.wSettleDiscountRebate,wSettleRealWinLoss = tmp.wSettleRealWinLoss,
	                    wSettleRealWinLossDiff = tmp.wSettleRealWinLossDiff,wSettleCommissionDiff = tmp.wSettleCommissionDiff,wSettleDrinkDiff = tmp.wSettleDrinkDiff,wSettleExchangeDiff = tmp.wSettleExchangeDiff,wCommissionHKD = tmp.wCommissionHKD,
	                    wDrinkHKD = tmp.wDrinkHKD,wRealWinLossHKD = tmp.wRealWinLossHKD,wRealWinLossDiffHKD = tmp.wRealWinLossDiffHKD,wCommissionDiffHKD = tmp.wCommissionDiffHKD,wDrinkDiffHKD = tmp.wDrinkDiffHKD,
	                    wExchangeDiffHKD = tmp.wExchangeDiffHKD,wSettleDateTime = tmp.wSettleDateTime,wType = tmp.wType,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,
	                    wBPlayTranRID = tmp.wBPlayTranRID,wTranDate = tmp.wTranDate,wBPlayAgentCodeIn = tmp.wBPlayAgentCodeIn,wParticipantName = tmp.wParticipantName,wDrinkRate = tmp.wDrinkRate,
	                    wFxRate = tmp.wFxRate,wDiscountRebateRate = tmp.wDiscountRebateRate,wAirTicketRebate = tmp.wAirTicketRebate,wCapitalAirTicketRebate = tmp.wCapitalAirTicketRebate,wCustAirTicketRebate = tmp.wCustAirTicketRebate,
	                    wSettleExpense = tmp.wSettleExpense,wSettleCashOut = tmp.wSettleCashOut,wSettleAirTicketRebate = tmp.wSettleAirTicketRebate,wRemark = tmp.wRemark,wCapitalTips = tmp.wCapitalTips,
	                    wTableCheckOutAmt = tmp.wTableCheckOutAmt,wDiff = tmp.wDiff,wRollTranDtlRID = tmp.wRollTranDtlRID,wRollTranYearMth = tmp.wRollTranYearMth,wSettleInstantTranNo = tmp.wSettleInstantTranNo
	            FROM
	            	[dbo].[eBPlayTranSettle] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eBPlayTranSettle] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			SELECT
	        		RowID = RowID
			FROM
	        	#sDataSet
			
			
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
