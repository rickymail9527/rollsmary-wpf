SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	 CREATE PROCEDURE [dbo].[spaSetTransferCentreRollBack]
	(
		@pMainCompNo			INT,
		@pType					VARCHAR(20),			-- SETTLE | BPLAY
		@pRemark				NVARCHAR(500),
		@pRollBackGUID			VARCHAR(30),
		@pTryRun				CHAR(1),
		@pIsTransfer			CHAR(1),				-- Y | N
		@pUpdBy					BIGINT,
		@pAuthBy				BIGINT,
		@pNonceToken			VARCHAR(64), 
		@pRtnTable				CHAR(1) = 'Y',
		@pErrCode				INT = 0 OUTPUT,
		@pErrMsg				NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		-- For edmx
		DECLARE @Result AS TABLE(		
			TranID					INT
			,DtlID					INT
			,wTranSeq				INT
			,wTranSubSeq			INT
			,wTransferTranType		VARCHAR(6)
			,wTranType				VARCHAR(6)
			,wTransferType			VARCHAR(20)
			,wType					VARCHAR(10)
			,wRefNo					VARCHAR(20)
			,RowID					BIGINT
			,wTranAgentCodeIn		VARCHAR(14)
			,wTranAgentCode			NVARCHAR(20)
			,wTranAgentCode_Display	NVARCHAR(30)
			,wRelateAgentCodeIn		VARCHAR(14) 
			,wRelateAgentCode		NVARCHAR(20)
			,wCompNo				INT
			,wCompCName				NVARCHAR(20)
			,wLocationGrp			VARCHAR(15)		
			,wCurrCode				VARCHAR(3)
			,wCurDateTime			DATETIME2
			,wRemark				NVARCHAR(500)
			,wSysRemark				NVARCHAR(500)
			,wIsInternalTran		CHAR(1)
			,wAmount				NUMERIC(18,4)
			,wAmountHKD				NUMERIC(18,4)
			,wFxRate				NUMERIC(12,6)
			,wFxRateToHKD			NUMERIC(12,6)
			,wPenalty				NUMERIC(18,4)
			,wPenaltyHKD			NUMERIC(18,4)
			,wAction				CHAR(1)
			,wCustomerRID			BIGINT
			,wCustomer				NVARCHAR(50)

		)
		--SELECT * FROM  @Result	RETURN
	        
		-- Result Set Same as SetTransferCentre
		--DECLARE @Result AS TABLE(
		CREATE TABLE #sResult (
			TranID					INT
			,DtlID					INT
			,wTranSeq				INT
			,wTranSubSeq			INT
			,wTransferTranType		VARCHAR(6)
			,wTranType				VARCHAR(6)
			,wTransferType			VARCHAR(20)
			,wType					VARCHAR(10)
			,wRefNo					VARCHAR(20)
			,RowID					BIGINT
			,wTranAgentCodeIn		VARCHAR(14)
			,wTranAgentCode			NVARCHAR(20)
			,wTranAgentCode_Display	NVARCHAR(30)
			,wRelateAgentCodeIn		VARCHAR(14) 
			,wRelateAgentCode		NVARCHAR(20)
			,wCompNo				INT
			,wCompCName				NVARCHAR(20)
			,wLocationGrp			VARCHAR(15)		
			,wCurrCode				VARCHAR(3)
			,wCurDateTime			DATETIME2
			,wRemark				NVARCHAR(500)
			,wSysRemark				NVARCHAR(500)
			,wIsInternalTran		CHAR(1)
			,wAmount				NUMERIC(18,4)
			,wAmountHKD				NUMERIC(18,4)
			,wFxRate				NUMERIC(12,6)
			,wFxRateToHKD			NUMERIC(12,6)
			,wPenalty				NUMERIC(18,4)
			,wPenaltyHKD			NUMERIC(18,4)
			,wAction				CHAR(1)
			,wCustomerRID			BIGINT
			,wCustomer				NVARCHAR(50)

		)
		--SELECT * FROM  @Result	RETURN

		DECLARE
	    	@sBeginTranCount			INT = 0,
			@sLoopStart					INT = 1,
			@sXMLStr					NVARCHAR(MAX),
			@sGuid						VARCHAR(17)	= FORMAT( DATEADD(HOUR,8,GETUTCDATE()),'yyyyMMddHHmmssfff')
			
		SET @pErrCode = 0;

	    --SET XACT_ABORT ON; 
	    BEGIN TRY  
		
    
			
			CREATE TABLE #VoidData (
				wRowNum				INT IDENTITY(1,1),
				wTransferType		VARCHAR(20),
				wTransferTranType	VARCHAR(6),
				RowID				BIGINT,
				wAgentCodeIn		VARCHAR(14),
				wType				VARCHAR(10),
				wCompNo				INT,
				wCurrCode			VARCHAR(3),
				wFxRate				NUMERIC(12,6),
				wRefNo				VARCHAR(15),
				wAmount				NUMERIC(18,6)			
			)

			-- Get All Data with GUID
			-- IOU Tran
			INSERT INTO #VoidData
			SELECT
			'IOU' AS wTransferType
			,'VOID' AS wTransferTranType
			,RowID
			,wAgentCodeIn
			,'IOU' AS wType
			,wCompNo 
			,wCurrCode
			,wFxRate
			,wRefNo
			,wAmount
			FROM dbo.eIOUTran WHERE wGuid = @pRollBackGUID

			-- Special IOU Tran
			INSERT INTO #VoidData
			SELECT
			'SPIOU' AS wTransferType
			,'VOID' AS wTransferTranType
			,RowID
			,wAgentCodeIn
			,'IOU' AS wType
			,wCompNo 
			,wCurrCode
			,wFxRate
			,wRefNo
			,wAmount
			FROM dbo.eSpecialIOUTran WHERE wGuid = @pRollBackGUID

			-- Capital Tran
			INSERT INTO #VoidData
			SELECT
			'CAPITAL' AS wTransferType
			,'VOID' AS wTransferTranType
			,RowID
			,wAgentCodeIn
			,wType
			,wCompNo 
			,wCurrCode
			,wFxRate
			,wRefNo
			,wAmount
			FROM dbo.eCapitalTran WHERE wGuid = @pRollBackGUID

			-- Chip Tran
			INSERT INTO #VoidData
			SELECT 
			'CHIP' AS wTransferType
			,'VOID' AS wTransferTranType
			,RowID
			,wAgentCodeIn
			,wType
			,wCompNo
			,wCurrCode
			,wFxRate
			,wRefNo = CASE WHEN wType = 'I' THEN wRefNo ELSE '' END
			,wCashChip AS wAmount
			FROM dbo.eChipTran WHERE wGuid = @pRollBackGUID
			

			--SELECT * FROM #VoidData
			-------------------------------------------------------------------------------------------------------------------------------
					 								      
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
  
				-- Check eSettleTran
				IF (@pType = 'SETTLE')
				BEGIN
					IF ((SELECT TOP 1 wStatus FROM eSettleTran WHERE wGuidSettle = @pRollBackGUID) = 'X')
					BEGIN
						SET @pErrCode = '666'
						SET @pErrMsg = 'Data already RollBack!'
						RAISERROR (@pErrMsg, 16, 1);          
					END  
				END             
	
				IF (@pIsTransfer = 'Y')
				BEGIN
  					SET @sLoopStart = 1;
                    
					WHILE(@sLoopStart <= (SELECT COUNT(*) FROM #VoidData))
					BEGIN
			
						SET @sXMLStr = '';
																																																																											
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wCompNo 	
						,wUpdBy	= @pUpdBy	
						,wAuthBy = 0
						,wDepositor	= ''
						,wCustomerRid = 0
						,wIDNo = ''
						,wFuncCd = 'spa.SetTransferCentreRollBack'	
						,wAgentCodeIn
						FROM #VoidData 
						WHERE wRowNum = @sLoopStart
						FOR XML RAW('TransferModel'), TYPE) ,

						(SELECT 
						RunData = 'Y'					
						,TranID = 1
						,DtlID = 1
						,wTranSeq = '1'
						,RowID = RowID
						,wAgentCodeIn = wAgentCodeIn
						,wTransferTranType = wTransferTranType
						,wTransferType = wTransferType
						,wType = wType
						,wCompNo = wCompNo
						,wAmount = wAmount
						,wCurrCode = wCurrCode
						,wFxRate = wFxRate
						,wFxRateToHKD = wFxRate
						,wRemark = CONCAT(N'系統取消 - ' , @pRemark)
						,wSysRemark = CONCAT(N'系統取消 - ' , @pRemark)
						,wRefNo = wRefNo
						FROM #VoidData 
						WHERE wRowNum = @sLoopStart
						FOR XML RAW('TransferModelDtl'), TYPE)
									
										
						FOR XML PATH('DataSet'))
					
						--SELECT @sXMLStr

						INSERT INTO #sResult
						exec [dbo].[spaSetTransferCentre] @sXMLStr,@pTryRun,'', 'Y',@sGUID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT
  
						IF @pErrCode > 0 BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END 

						SET @sLoopStart = @sLoopStart + 1

					END          
  		 
				END
                
				--Update Settle Tran              
				IF	(@pTryRun = 'N' AND @pType = 'SETTLE')
				BEGIN					
					DECLARE @sRecCount int
					,@sStartRID BIGINT
					,@sRID BIGINT
					,@sUpdDt DATETIME2 =  dbo.fnUTC8Now()                 
						
															
		 			--Update Settle Tran
					UPDATE dbo.eSettleTran
					SET wStatus = 'X'
						,wGuidSettleVoid = @sGuid
						,wRemarkCancel = @pRemark
						,wUpdBy = @pUpdBy
						,wAuthBy = @pAuthBy
						,wUpdDt = @sUpdDt		
					WHERE wGUIDSettle = @pRollBackGUID
					AND wStatus = 'C'

					Select @sRecCount = count(*) from dbo.eSettleTran WHERE wGUIDSettle = @pRollBackGUID AND wGuidSettleVoid = @sGuid;
					EXEC spaGetRowID @pMainCompNo, 'eSettleTran', @sRecCount, @rtn = @sRID output;
					SET @sStartRID = @sRID - @sRecCount

					Insert into dbo.eSettleTran
					(
					    RowID,
					    wCompNo,
					    wCageCodeIn,
					    wSettleTranNo,
					    wYearMth,
					    wDate,
					    wCurDateTime,
					    wShift,
					    wSettleType,
					    wAgentCodeIn,
					    wCurrCode,
					    wC_Roll,
					    wC_Comm,
					    wC_Drink,
					    wS_Roll,
					    wS_Comm,
					    wS_Drink,
					    wI_Roll,
					    wI_Comm,
					    wI_Drink,
					    wCI_Roll,
					    wCI_Comm,
					    wCI_Drink,
					    wBFDrink,
					    wBFDrinkDeduct,
					    wBFExp,
					    wBFExpDeduct,
					    wPenalty,
					    wPenaltyDeduct,
					    wCurTotComm,
					    wCurTotDrink,
					    wCurTotExp,
					    wCurTotExp_Card,
					    wDrinkToNextMonth,
					    wDrinkToCash,
					    wDrinkRemain,
					    wExpRemain,
					    wCommission,
					    wCommissionCutoff,
					    wStatus,
					    wPaidCompNo,
					    wPaidDate,
					    wPaidShift,
					    wPaidBy,
					    wPaidDt,
					    wUpdBy,
					    wUpdDt,
					    wSettleLineGrp,
					    wCurTotDrinkRemain,
					    wRecBy,
					    wRemark,
					    wRemarkCancel,
					    wDrinkToCashRate,
					    wLocationGrp,
					    wCurTotExp_Org,
					    wCurTotExp_CardOrg,
					    wCurTotExpFxRate,
					    wGlobalPoint_InHKD,
					    wGlobalPointUse_InHKD,
					    wGlobalPointUse_InForeignCurr,
					    wGlobalPointFxRateToLocal,
					    wCommissionCutoffHKD,
					    wCentralUpdBy,
					    wAuthBy,
					    wIVRAuthBy,
					    wIVRAuthDt,
					    wExpRemainFinal_Normal,
					    wExpRemainFinal_Card,
					    wCustomerRid,
					    wGuid,
					    wGuidSettle,
					    wGuidSettleVoid
					)
					SELECT  
					    @sStartRID + ROW_NUMBER() OVER (ORDER BY RowID DESC) AS RowID,
					    wCompNo,
					    wCageCodeIn,
					    wSettleTranNo,
					    wYearMth,
					    wDate,
					    wCurDateTime,
					    wShift,
					    wSettleType,
					    wAgentCodeIn,
					    wCurrCode,
					    wC_Roll,
					    wC_Comm,
					    wC_Drink,
					    wS_Roll,
					    wS_Comm,
					    wS_Drink,
					    wI_Roll,
					    wI_Comm,
					    wI_Drink,
					    wCI_Roll,
					    wCI_Comm,
					    wCI_Drink,
					    wBFDrink,
					    wBFDrinkDeduct,
					    wBFExp,
					    wBFExpDeduct,
					    wPenalty,
					    wPenaltyDeduct,
					    wCurTotComm,
					    wCurTotDrink,
					    wCurTotExp,
					    wCurTotExp_Card,
					    wDrinkToNextMonth,
					    wDrinkToCash,
					    wDrinkRemain,
					    wExpRemain,
					    wCommission,
					    wCommissionCutoff,
					    'O' AS wStatus,
					    NULL AS wPaidCompNo,
					    NULL AS wPaidDate,
					    NULL AS wPaidShift,
					    NULL AS wPaidBy,
					    NULL AS wPaidDt,
					    @pUpdBy AS wUpdBy,
					    @sUpdDt AS wUpdDt,
					    wSettleLineGrp,
					    wCurTotDrinkRemain,
					    '' AS wRecBy,
					    '' AS wRemark,
					    '' AS wRemarkCancel,
					    wDrinkToCashRate,
					    wLocationGrp,
					    wCurTotExp_Org,
					    wCurTotExp_CardOrg,
					    wCurTotExpFxRate,
					    wGlobalPoint_InHKD,
					    wGlobalPointUse_InHKD,
					    wGlobalPointUse_InForeignCurr,
					    wGlobalPointFxRateToLocal,
					    wCommissionCutoffHKD,
					    NULL AS wCentralUpdBy,
					    NULL AS wAuthBy,
					    NULL AS wIVRAuthBy,
					    NULL AS wIVRAuthDt,
					    wExpRemainFinal_Normal,
					    wExpRemainFinal_Card,
					    NULL AS wCustomerRid,
					    wGuid,
					    '' AS wGuidSettle,
					    '' AS wGuidSettleVoid 
					--INTO #sSettleTranInsert
					FROM dbo.eSettleTran			
					WHERE wGUIDSettle = @pRollBackGUID
					AND wGuidSettleVoid = @sGuid
				END
		 	
	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END  
  
			IF @pRtnTable = 'Y'
			BEGIN
				SELECT * FROM #sResult	          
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
	


		IF object_id('tempdb..#sResult') IS NOT NULL
			DROP TABLE #sResult
					
		IF object_id('tempdb..#VoidData') IS NOT NULL
			DROP TABLE #VoidData	
			
		--IF object_id('tempdb..#sSettleTranInsert') IS NOT NULL
		--	DROP TABLE #sSettleTranInsert	
				
				
	

	END
GO
