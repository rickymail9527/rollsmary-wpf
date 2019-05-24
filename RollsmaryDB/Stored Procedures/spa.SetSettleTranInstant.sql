SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****88- eSettleTranInstant ****/
	 CREATE PROCEDURE [spa].[SetSettleTranInstant]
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
	        @sThisTableName			VARCHAR(50) = 'eSettleTranInstant', -- For RowID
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
	    
	    --  eSettleTranInstant
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wSettleTranNo varchar(20),wYearMth varchar(6),
	                    wDate date,wCurDateTime datetime2(7),wShift char(1),wSettleType varchar(50),wAgentCodeIn varchar(14),
	                    wCurrCode varchar(3),wC_Roll numeric(18, 4),wC_Comm numeric(18, 4),wC_Drink numeric(18, 4),wS_Roll numeric(18, 4),
	                    wS_Comm numeric(18, 4),wS_Drink numeric(18, 4),wI_Roll numeric(18, 4),wI_Comm numeric(18, 4),wI_Drink numeric(18, 4),
	                    wCI_Roll numeric(18, 4),wCI_Comm numeric(18, 4),wCI_Drink numeric(18, 4),wBFDrink numeric(18, 4),wBFDrinkDeduct numeric(18, 4),
	                    wBFExp numeric(18, 4),wBFExpDeduct numeric(18, 4),wPenalty numeric(18, 4),wPenaltyDeduct numeric(18, 4),wCurTotComm numeric(18, 4),
	                    wCurTotDrink numeric(18, 4),wCurTotExp numeric(18, 4),wCurTotExp_Card numeric(18, 4),wDrinkToNextMonth numeric(18, 4),wDrinkToCash numeric(18, 4),
	                    wDrinkRemain numeric(18, 4),wExpRemain numeric(18, 4),wCommission numeric(18, 4),wCommissionCutoff numeric(18, 4),wSettleCurrCode char(3),
	                    wSettleFxRate numeric(12, 6),wSettleCommissionCutoff numeric(18, 4),wStatus char(1),wPaidCompNo int,wPaidDate date,
	                    wPaidShift varchar(50),wPaidBy bigint,wPaidDt datetime2(7),wUpdBy bigint,wUpdDt datetime2(7),
	                    wSettleLineGrp nvarchar(10),wCurTotDrinkRemain numeric(18, 4),wToAgentCodeIn varchar(14),wRemark nvarchar(100),wRefSettleTranNo varchar(50),
	                    wToExpCardCodeIn varchar(14),wType varchar(50),wVoidCompNo int,wVoidDate date,wVoidDateTime datetime2(7),
	                    wVoidUpdBy bigint,wVoidUpdDt datetime2(7),wVoidShift char(10),wReferRID bigint,wDeductExpOpt int,
	                    wToExpCard1CodeIn varchar(14),wToExpCard2CodeIn varchar(14),wToBFExpCardCodeIn varchar(14),wToDiffCardCodeIn varchar(14),wRefChipMoveTranNo varchar(20),
	                    wFxRate numeric(12, 6),wPaidAtMacau char(1),wLocationGrp varchar(15),wGlobalPointFxRateToLocal numeric(12, 6),wGlobalPoint_InHKD numeric(18, 4),
	                    wGlobalPoint_InForeignCurr numeric(18, 4),wCommissionHKD numeric(18, 4),wCommissionCutoffHKD numeric(18, 4),wCustomerRid bigint,wRemarkCancel nvarchar(100),
	                    wEliteMember varchar(15),wToBPlayAgentCodeIn varchar(14),wBPlayChipTranRid bigint,wBPlaySettleRidLst varchar(2000),wC_Roll_A_Play numeric(18, 4),
	                    wC_Comm_A_Play numeric(18, 4),wC_Roll_B_Play numeric(18, 4),wC_Comm_B_Play numeric(18, 4),wC_Roll_BX_Play numeric(18, 4),wC_Comm_BX_Play numeric(18, 4),
	                    wC_Roll_B_BX_Play numeric(18, 4),wC_Comm_B_BX_Play numeric(18, 4)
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
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eSettleTranInstant
				INSERT INTO 
					[dbo].[eSettleTranInstant](RowID,wCompNo,wCageCodeIn,wSettleTranNo,wYearMth,
	                    wDate,wCurDateTime,wShift,wSettleType,wAgentCodeIn,
	                    wCurrCode,wC_Roll,wC_Comm,wC_Drink,wS_Roll,
	                    wS_Comm,wS_Drink,wI_Roll,wI_Comm,wI_Drink,
	                    wCI_Roll,wCI_Comm,wCI_Drink,wBFDrink,wBFDrinkDeduct,
	                    wBFExp,wBFExpDeduct,wPenalty,wPenaltyDeduct,wCurTotComm,
	                    wCurTotDrink,wCurTotExp,wCurTotExp_Card,wDrinkToNextMonth,wDrinkToCash,
	                    wDrinkRemain,wExpRemain,wCommission,wCommissionCutoff,wSettleCurrCode,
	                    wSettleFxRate,wSettleCommissionCutoff,wStatus,wPaidCompNo,wPaidDate,
	                    wPaidShift,wPaidBy,wPaidDt,wUpdBy,wUpdDt,
	                    wSettleLineGrp,wCurTotDrinkRemain,wToAgentCodeIn,wRemark,wRefSettleTranNo,
	                    wToExpCardCodeIn,wType,wVoidCompNo,wVoidDate,wVoidDateTime,
	                    wVoidUpdBy,wVoidUpdDt,wVoidShift,wReferRID,wDeductExpOpt,
	                    wToExpCard1CodeIn,wToExpCard2CodeIn,wToBFExpCardCodeIn,wToDiffCardCodeIn,wRefChipMoveTranNo,
	                    wFxRate,wPaidAtMacau,wLocationGrp,wGlobalPointFxRateToLocal,wGlobalPoint_InHKD,
	                    wGlobalPoint_InForeignCurr,wCommissionHKD,wCommissionCutoffHKD,wCustomerRid,wRemarkCancel,
	                    wEliteMember,wToBPlayAgentCodeIn,wBPlayChipTranRid,wBPlaySettleRidLst,wC_Roll_A_Play,
	                    wC_Comm_A_Play,wC_Roll_B_Play,wC_Comm_B_Play,wC_Roll_BX_Play,wC_Comm_BX_Play,
	                    wC_Roll_B_BX_Play,wC_Comm_B_BX_Play)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eSettleTranInstant','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wSettleTranNo,wYearMth,
	                    wDate,wCurDateTime,wShift,wSettleType,wAgentCodeIn,
	                    wCurrCode,wC_Roll,wC_Comm,wC_Drink,wS_Roll,
	                    wS_Comm,wS_Drink,wI_Roll,wI_Comm,wI_Drink,
	                    wCI_Roll,wCI_Comm,wCI_Drink,wBFDrink,wBFDrinkDeduct,
	                    wBFExp,wBFExpDeduct,wPenalty,wPenaltyDeduct,wCurTotComm,
	                    wCurTotDrink,wCurTotExp,wCurTotExp_Card,wDrinkToNextMonth,wDrinkToCash,
	                    wDrinkRemain,wExpRemain,wCommission,wCommissionCutoff,wSettleCurrCode,
	                    wSettleFxRate,wSettleCommissionCutoff,wStatus,wPaidCompNo,wPaidDate,
	                    wPaidShift,wPaidBy,wPaidDt,wUpdBy,wUpdDt,
	                    wSettleLineGrp,wCurTotDrinkRemain,wToAgentCodeIn,wRemark,wRefSettleTranNo,
	                    wToExpCardCodeIn,wType,wVoidCompNo,wVoidDate,wVoidDateTime,
	                    wVoidUpdBy,wVoidUpdDt,wVoidShift,wReferRID,wDeductExpOpt,
	                    wToExpCard1CodeIn,wToExpCard2CodeIn,wToBFExpCardCodeIn,wToDiffCardCodeIn,wRefChipMoveTranNo,
	                    wFxRate,wPaidAtMacau,wLocationGrp,wGlobalPointFxRateToLocal,wGlobalPoint_InHKD,
	                    wGlobalPoint_InForeignCurr,wCommissionHKD,wCommissionCutoffHKD,wCustomerRid,wRemarkCancel,
	                    wEliteMember,wToBPlayAgentCodeIn,wBPlayChipTranRid,wBPlaySettleRidLst,wC_Roll_A_Play,
	                    wC_Comm_A_Play,wC_Roll_B_Play,wC_Comm_B_Play,wC_Roll_BX_Play,wC_Comm_BX_Play,
	                    wC_Roll_B_BX_Play,wC_Comm_B_BX_Play
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eSettleTranInstant','','N','N','Y','tmp') to get below string
	wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wSettleTranNo = tmp.wSettleTranNo,wYearMth = tmp.wYearMth,wDate = tmp.wDate,
	                    wCurDateTime = tmp.wCurDateTime,wShift = tmp.wShift,wSettleType = tmp.wSettleType,wAgentCodeIn = tmp.wAgentCodeIn,wCurrCode = tmp.wCurrCode,
	                    wC_Roll = tmp.wC_Roll,wC_Comm = tmp.wC_Comm,wC_Drink = tmp.wC_Drink,wS_Roll = tmp.wS_Roll,wS_Comm = tmp.wS_Comm,
	                    wS_Drink = tmp.wS_Drink,wI_Roll = tmp.wI_Roll,wI_Comm = tmp.wI_Comm,wI_Drink = tmp.wI_Drink,wCI_Roll = tmp.wCI_Roll,
	                    wCI_Comm = tmp.wCI_Comm,wCI_Drink = tmp.wCI_Drink,wBFDrink = tmp.wBFDrink,wBFDrinkDeduct = tmp.wBFDrinkDeduct,wBFExp = tmp.wBFExp,
	                    wBFExpDeduct = tmp.wBFExpDeduct,wPenalty = tmp.wPenalty,wPenaltyDeduct = tmp.wPenaltyDeduct,wCurTotComm = tmp.wCurTotComm,wCurTotDrink = tmp.wCurTotDrink,
	                    wCurTotExp = tmp.wCurTotExp,wCurTotExp_Card = tmp.wCurTotExp_Card,wDrinkToNextMonth = tmp.wDrinkToNextMonth,wDrinkToCash = tmp.wDrinkToCash,wDrinkRemain = tmp.wDrinkRemain,
	                    wExpRemain = tmp.wExpRemain,wCommission = tmp.wCommission,wCommissionCutoff = tmp.wCommissionCutoff,wSettleCurrCode = tmp.wSettleCurrCode,wSettleFxRate = tmp.wSettleFxRate,
	                    wSettleCommissionCutoff = tmp.wSettleCommissionCutoff,wStatus = tmp.wStatus,wPaidCompNo = tmp.wPaidCompNo,wPaidDate = tmp.wPaidDate,wPaidShift = tmp.wPaidShift,
	                    wPaidBy = tmp.wPaidBy,wPaidDt = tmp.wPaidDt,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wSettleLineGrp = tmp.wSettleLineGrp,
	                    wCurTotDrinkRemain = tmp.wCurTotDrinkRemain,wToAgentCodeIn = tmp.wToAgentCodeIn,wRemark = tmp.wRemark,wRefSettleTranNo = tmp.wRefSettleTranNo,wToExpCardCodeIn = tmp.wToExpCardCodeIn,
	                    wType = tmp.wType,wVoidCompNo = tmp.wVoidCompNo,wVoidDate = tmp.wVoidDate,wVoidDateTime = tmp.wVoidDateTime,wVoidUpdBy = tmp.wVoidUpdBy,
	                    wVoidUpdDt = tmp.wVoidUpdDt,wVoidShift = tmp.wVoidShift,wReferRID = tmp.wReferRID,wDeductExpOpt = tmp.wDeductExpOpt,wToExpCard1CodeIn = tmp.wToExpCard1CodeIn,
	                    wToExpCard2CodeIn = tmp.wToExpCard2CodeIn,wToBFExpCardCodeIn = tmp.wToBFExpCardCodeIn,wToDiffCardCodeIn = tmp.wToDiffCardCodeIn,wRefChipMoveTranNo = tmp.wRefChipMoveTranNo,wFxRate = tmp.wFxRate,
	                    wPaidAtMacau = tmp.wPaidAtMacau,wLocationGrp = tmp.wLocationGrp,wGlobalPointFxRateToLocal = tmp.wGlobalPointFxRateToLocal,wGlobalPoint_InHKD = tmp.wGlobalPoint_InHKD,wGlobalPoint_InForeignCurr = tmp.wGlobalPoint_InForeignCurr,
	                    wCommissionHKD = tmp.wCommissionHKD,wCommissionCutoffHKD = tmp.wCommissionCutoffHKD,wCustomerRid = tmp.wCustomerRid,wRemarkCancel = tmp.wRemarkCancel,wEliteMember = tmp.wEliteMember,
	                    wToBPlayAgentCodeIn = tmp.wToBPlayAgentCodeIn,wBPlayChipTranRid = tmp.wBPlayChipTranRid,wBPlaySettleRidLst = tmp.wBPlaySettleRidLst,wC_Roll_A_Play = tmp.wC_Roll_A_Play,wC_Comm_A_Play = tmp.wC_Comm_A_Play,
	                    wC_Roll_B_Play = tmp.wC_Roll_B_Play,wC_Comm_B_Play = tmp.wC_Comm_B_Play,wC_Roll_BX_Play = tmp.wC_Roll_BX_Play,wC_Comm_BX_Play = tmp.wC_Comm_BX_Play,wC_Roll_B_BX_Play = tmp.wC_Roll_B_BX_Play,
	                    wC_Comm_B_BX_Play = tmp.wC_Comm_B_BX_Play
	            FROM
	            	[dbo].[eSettleTranInstant] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eSettleTranInstant] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet
	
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
