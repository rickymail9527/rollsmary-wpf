SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****22- eSettleTranInstantDtl ****/
	 CREATE PROCEDURE [spa].[SetSettleTranInstantDtl]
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
	        @sThisTableName			VARCHAR(50) = 'eSettleTranInstantDtl', -- For RowID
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
	    
	    --  eSettleTranInstantDtl
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wSettleTranNo varchar(25),wYearMth varchar(6),
	                    wDate date,wCurDateTime datetime2(7),wShift char(10),wSettleType varchar(2),wSettleCompNo int,
	                    wAgentCodeIn varchar(14),wDnAgentCodeIn varchar(14),wCurrCode varchar(3),wC_Roll numeric(18, 4),wC_CommRate numeric(18, 6),
	                    wC_DrinkRate numeric(18, 6),wC_Comm numeric(18, 4),wC_Drink numeric(18, 4),wS_Roll numeric(18, 4),wS_CommRate numeric(18, 6),
	                    wS_DrinkRate numeric(18, 6),wS_Comm numeric(18, 4),wS_Drink numeric(18, 4),wI_Roll numeric(18, 4),wI_CommRate numeric(18, 6),
	                    wI_DrinkRate numeric(18, 6),wI_Comm numeric(18, 4),wI_Drink numeric(18, 4),wCI_CommRate numeric(18, 6),wCI_DrinkRate numeric(18, 6),
	                    wCI_Roll numeric(18, 4),wCI_Comm numeric(18, 4),wCI_Drink numeric(18, 4),wBFDrink numeric(18, 4),wBFDrinkDeduct numeric(18, 4),
	                    wBFExp numeric(18, 4),wBFExpDeduct numeric(18, 4),wPenalty numeric(18, 4),wPenaltyDeduct numeric(18, 4),wCurTotComm numeric(18, 4),
	                    wCurTotDrink numeric(18, 4),wCurTotExp numeric(18, 4),wDrinkToNextMonth numeric(18, 4),wDrinkToCash numeric(18, 4),wDrinkRemain numeric(18, 4),
	                    wExpRemain numeric(18, 4),wCommission numeric(18, 4),wCommissionCutoff numeric(18, 4),wTranType varchar(3),wStatus char(1),
	                    wUpdBy bigint,wUpdDt datetime2(7),wCurTotExp_Card numeric(18, 4),wDrinkGrp int,wSettleLevel int,
	                    wSettleLineGrp nvarchar(10),wBonusType varchar(10),wCondition varchar(5),wCurTotDrinkRemain numeric(18, 4),wRefRowID bigint,
	                    wFxRate numeric(18, 4),wLocationGrp varchar(15),wGlobalPointFxRateToLocal numeric(18, 4),wGlobalPoint_InHKD numeric(18, 4),wGlobalPoint_InForeignCurr numeric(18, 4),
	                    wTableType varchar(10),wCurrCodeLocal varchar(3),wFxRateCurrToLocal numeric(12, 6),wFxRateDivideCurrToLocal numeric(12, 6),wFxRateCurrToHKD numeric(12, 6),
	                    wFxRateDivideCurrToHKD numeric(12, 6),wCommissionHKD numeric(18, 4),wCommissionCutoffHKD numeric(18, 4),wCardCode varchar(5),wC_Roll_A_Play numeric(18, 4),
	                    wC_Comm_A_Play numeric(18, 4),wC_Roll_B_Play numeric(18, 4),wC_Comm_B_Play numeric(18, 4),wC_Roll_BX_Play numeric(18, 4),wC_Comm_BX_Play numeric(18, 4),
	                    wC_Roll_B_BX_Play numeric(18, 4),wC_Comm_B_BX_Play numeric(18, 4),wPlayType varchar(10)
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
				
				-- MAIN Logic here, example here is inserting dataset to eSettleTranInstantDtl
				INSERT INTO 
					[dbo].[eSettleTranInstantDtl](RowID,wCompNo,wCageCodeIn,wSettleTranNo,wYearMth,
	                    wDate,wCurDateTime,wShift,wSettleType,wSettleCompNo,
	                    wAgentCodeIn,wDnAgentCodeIn,wCurrCode,wC_Roll,wC_CommRate,
	                    wC_DrinkRate,wC_Comm,wC_Drink,wS_Roll,wS_CommRate,
	                    wS_DrinkRate,wS_Comm,wS_Drink,wI_Roll,wI_CommRate,
	                    wI_DrinkRate,wI_Comm,wI_Drink,wCI_CommRate,wCI_DrinkRate,
	                    wCI_Roll,wCI_Comm,wCI_Drink,wBFDrink,wBFDrinkDeduct,
	                    wBFExp,wBFExpDeduct,wPenalty,wPenaltyDeduct,wCurTotComm,
	                    wCurTotDrink,wCurTotExp,wDrinkToNextMonth,wDrinkToCash,wDrinkRemain,
	                    wExpRemain,wCommission,wCommissionCutoff,wTranType,wStatus,
	                    wUpdBy,wUpdDt,wCurTotExp_Card,wDrinkGrp,wSettleLevel,
	                    wSettleLineGrp,wBonusType,wCondition,wCurTotDrinkRemain,wRefRowID,
	                    wFxRate,wLocationGrp,wGlobalPointFxRateToLocal,wGlobalPoint_InHKD,wGlobalPoint_InForeignCurr,
	                    wTableType,wCurrCodeLocal,wFxRateCurrToLocal,wFxRateDivideCurrToLocal,wFxRateCurrToHKD,
	                    wFxRateDivideCurrToHKD,wCommissionHKD,wCommissionCutoffHKD,wCardCode,wC_Roll_A_Play,
	                    wC_Comm_A_Play,wC_Roll_B_Play,wC_Comm_B_Play,wC_Roll_BX_Play,wC_Comm_BX_Play,
	                    wC_Roll_B_BX_Play,wC_Comm_B_BX_Play,wPlayType)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eSettleTranInstantDtl','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wSettleTranNo,wYearMth,
	                    wDate,wCurDateTime,wShift,wSettleType,wSettleCompNo,
	                    wAgentCodeIn,wDnAgentCodeIn,wCurrCode,wC_Roll,wC_CommRate,
	                    wC_DrinkRate,wC_Comm,wC_Drink,wS_Roll,wS_CommRate,
	                    wS_DrinkRate,wS_Comm,wS_Drink,wI_Roll,wI_CommRate,
	                    wI_DrinkRate,wI_Comm,wI_Drink,wCI_CommRate,wCI_DrinkRate,
	                    wCI_Roll,wCI_Comm,wCI_Drink,wBFDrink,wBFDrinkDeduct,
	                    wBFExp,wBFExpDeduct,wPenalty,wPenaltyDeduct,wCurTotComm,
	                    wCurTotDrink,wCurTotExp,wDrinkToNextMonth,wDrinkToCash,wDrinkRemain,
	                    wExpRemain,wCommission,wCommissionCutoff,wTranType,wStatus,
	                    wUpdBy,wUpdDt,wCurTotExp_Card,wDrinkGrp,wSettleLevel,
	                    wSettleLineGrp,wBonusType,wCondition,wCurTotDrinkRemain,wRefRowID,
	                    wFxRate,wLocationGrp,wGlobalPointFxRateToLocal,wGlobalPoint_InHKD,wGlobalPoint_InForeignCurr,
	                    wTableType,wCurrCodeLocal,wFxRateCurrToLocal,wFxRateDivideCurrToLocal,wFxRateCurrToHKD,
	                    wFxRateDivideCurrToHKD,wCommissionHKD,wCommissionCutoffHKD,wCardCode,wC_Roll_A_Play,
	                    wC_Comm_A_Play,wC_Roll_B_Play,wC_Comm_B_Play,wC_Roll_BX_Play,wC_Comm_BX_Play,
	                    wC_Roll_B_BX_Play,wC_Comm_B_BX_Play,wPlayType
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eSettleTranInstantDtl','','N','N','Y','tmp') to get below string
	                    wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wSettleTranNo = tmp.wSettleTranNo,wYearMth = tmp.wYearMth,wDate = tmp.wDate,
	                    wCurDateTime = tmp.wCurDateTime,wShift = tmp.wShift,wSettleType = tmp.wSettleType,wSettleCompNo = tmp.wSettleCompNo,wAgentCodeIn = tmp.wAgentCodeIn,
	                    wDnAgentCodeIn = tmp.wDnAgentCodeIn,wCurrCode = tmp.wCurrCode,wC_Roll = tmp.wC_Roll,wC_CommRate = tmp.wC_CommRate,wC_DrinkRate = tmp.wC_DrinkRate,
	                    wC_Comm = tmp.wC_Comm,wC_Drink = tmp.wC_Drink,wS_Roll = tmp.wS_Roll,wS_CommRate = tmp.wS_CommRate,wS_DrinkRate = tmp.wS_DrinkRate,
	                    wS_Comm = tmp.wS_Comm,wS_Drink = tmp.wS_Drink,wI_Roll = tmp.wI_Roll,wI_CommRate = tmp.wI_CommRate,wI_DrinkRate = tmp.wI_DrinkRate,
	                    wI_Comm = tmp.wI_Comm,wI_Drink = tmp.wI_Drink,wCI_CommRate = tmp.wCI_CommRate,wCI_DrinkRate = tmp.wCI_DrinkRate,wCI_Roll = tmp.wCI_Roll,
	                    wCI_Comm = tmp.wCI_Comm,wCI_Drink = tmp.wCI_Drink,wBFDrink = tmp.wBFDrink,wBFDrinkDeduct = tmp.wBFDrinkDeduct,wBFExp = tmp.wBFExp,
	                    wBFExpDeduct = tmp.wBFExpDeduct,wPenalty = tmp.wPenalty,wPenaltyDeduct = tmp.wPenaltyDeduct,wCurTotComm = tmp.wCurTotComm,wCurTotDrink = tmp.wCurTotDrink,
	                    wCurTotExp = tmp.wCurTotExp,wDrinkToNextMonth = tmp.wDrinkToNextMonth,wDrinkToCash = tmp.wDrinkToCash,wDrinkRemain = tmp.wDrinkRemain,wExpRemain = tmp.wExpRemain,
	                    wCommission = tmp.wCommission,wCommissionCutoff = tmp.wCommissionCutoff,wTranType = tmp.wTranType,wStatus = tmp.wStatus,wUpdBy = tmp.wUpdBy,
	                    wUpdDt = tmp.wUpdDt,wCurTotExp_Card = tmp.wCurTotExp_Card,wDrinkGrp = tmp.wDrinkGrp,wSettleLevel = tmp.wSettleLevel,wSettleLineGrp = tmp.wSettleLineGrp,
	                    wBonusType = tmp.wBonusType,wCondition = tmp.wCondition,wCurTotDrinkRemain = tmp.wCurTotDrinkRemain,wRefRowID = tmp.wRefRowID,wFxRate = tmp.wFxRate,
	                    wLocationGrp = tmp.wLocationGrp,wGlobalPointFxRateToLocal = tmp.wGlobalPointFxRateToLocal,wGlobalPoint_InHKD = tmp.wGlobalPoint_InHKD,wGlobalPoint_InForeignCurr = tmp.wGlobalPoint_InForeignCurr,wTableType = tmp.wTableType,
	                    wCurrCodeLocal = tmp.wCurrCodeLocal,wFxRateCurrToLocal = tmp.wFxRateCurrToLocal,wFxRateDivideCurrToLocal = tmp.wFxRateDivideCurrToLocal,wFxRateCurrToHKD = tmp.wFxRateCurrToHKD,wFxRateDivideCurrToHKD = tmp.wFxRateDivideCurrToHKD,
	                    wCommissionHKD = tmp.wCommissionHKD,wCommissionCutoffHKD = tmp.wCommissionCutoffHKD,wCardCode = tmp.wCardCode,wC_Roll_A_Play = tmp.wC_Roll_A_Play,wC_Comm_A_Play = tmp.wC_Comm_A_Play,
	                    wC_Roll_B_Play = tmp.wC_Roll_B_Play,wC_Comm_B_Play = tmp.wC_Comm_B_Play,wC_Roll_BX_Play = tmp.wC_Roll_BX_Play,wC_Comm_BX_Play = tmp.wC_Comm_BX_Play,wC_Roll_B_BX_Play = tmp.wC_Roll_B_BX_Play,
	                    wC_Comm_B_BX_Play = tmp.wC_Comm_B_BX_Play,wPlayType=tmp.wPlayType
	            FROM
	            	[dbo].[eSettleTranInstantDtl] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eSettleTranInstantDtl] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
