SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	 CREATE PROCEDURE [test].[SetTransferCentreRollBack]
	(
		@pMainCompNo			INT,
		@pType					VARCHAR(20),			-- SETTLE | CENTRE | BPLAY | MTHINT | INSTANT
		@pRemark				NVARCHAR(500),
		@pRollBackGUID			VARCHAR(30),
		@pTryRun				CHAR(1),
		@pIsTransfer			CHAR(1),				-- Y = Run Transfer Centre | N = Update Status Only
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
			--wGUID					VARCHAR(30),
			TranID					INT					
			,DtlID					INT
			,wTranSeq				INT
			,wTranSubSeq			INT
			,wTransferTranType		VARCHAR(6)
			,wTranType				VARCHAR(6)
			,wTransferType			VARCHAR(20)
			,wType					VARCHAR(10)
			,wStoreType				VARCHAR(10)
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
		CREATE TABLE #sResult (
			TranID					INT
			,DtlID					INT
			,wTranSeq				INT
			,wTranSubSeq			INT
			,wTransferTranType		VARCHAR(6)
			,wTranType				VARCHAR(6)
			,wTransferType			VARCHAR(20)
			,wType					VARCHAR(10)
			,wStoreType				VARCHAR(10)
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

		DECLARE
	    	@sBeginTranCount			INT = 0,
			@sLoopStart					INT = 1,
			@sXMLStr					NVARCHAR(MAX),
			@sGuid						VARCHAR(30)	= dbo.fnGetGuid(@pMainCompNo, 'TRB'),		--FORMAT( DATEADD(HOUR,8,GETUTCDATE()),'yyyyMMddHHmmssfff')
			@sPenaltyRID				BIGINT,
			@sRtnRemark					NVARCHAR(2000)
			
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
				wAmount				NUMERIC(18,4),
				wPenalty			NUMERIC(18,4),
				wStatus				CHAR(1),
				wTranType			VARCHAR(10)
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
			,wPenaltyRtnAmount AS wPenalty
			,wStatus
			,wTranType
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
			,0 AS wPenalty
			,wStatus
			,wTranType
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
			,0 AS wPenalty
			,wStatus
			,wTranType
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
			,0 AS wPenalty
			,wStatus
			,wTranType
			FROM dbo.eChipTran WHERE wGuid = @pRollBackGUID
			ORDER BY wCurDateTime desc
			

			--SELECT * FROM #VoidData

			--Special Handle ('CWR','TSR')
			UPDATE #VoidData SET wAmount = wAmount * -1 WHERE wTranType in ('CWR','TSR')
			-------------------------------------------------------------------------------------------------------------------------------
					 								      
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
  
  				IF (ISNULL((SELECT TOP 1 wRollBackGuid FROM dbo.eTransferCentre WHERE wGuid = @pRollBackGUID),'N') != 'N')
				BEGIN
					SET @pErrCode = '664'
					--SET @pErrMsg = 'Data already RollBack!'
					SET @pErrMsg = N'記錄不能被刪除 或 已經被刪除'
					RAISERROR (@pErrMsg, 16, 1);          
				END   

				--Check Record Close or not
				IF ((SELECT COUNT(*) FROM #VoidData WHERE wTransferType IN ('CHIP','CAPITAL') AND wTranType = 'CS' AND wStatus = 'C') > 0)
				BEGIN
					SET @pErrCode = '665'
					SET @pErrMsg = N'記錄已被修改,不能刪除'
					RAISERROR (@pErrMsg, 16, 1);               
				END              

				IF ((SELECT COUNT(*) FROM #VoidData WHERE wTransferType IN ('IOU','SPIOU') AND wTranType in ('IO','CIO','SIO','SO','TSO','CWO')) > 0)
				BEGIN

					IF ((SELECT COUNT(*) 
					FROM #VoidData vd 
					INNER JOIN 
					dbo.eRollTranDtl rtd 
					ON vd.wRefNo = rtd.wIOURefNo
					AND vd.wTransferType IN ('IOU','SPIOU')) > 0)
					BEGIN
						SET @pErrCode = '665'
						SET @pErrMsg = N'借貸單已綁定轉碼,不能刪除'
						RAISERROR (@pErrMsg, 16, 1);               
					END
				END      
  
				-- Check eSettleTran
				IF (@pType = 'SETTLE')
				BEGIN
					IF ((SELECT TOP 1 wStatus FROM eSettleTran WHERE wGuidSettle = @pRollBackGUID) = 'X')
					BEGIN
						SET @pErrCode = '666'
						--SET @pErrMsg = 'Data already RollBack!'
						SET @pErrMsg = N'記錄已被刪除'
						RAISERROR (@pErrMsg, 16, 1);          
					END  
				END  
				
				-- Check eTransferCentre
				IF (@pType = 'CENTRE')
				BEGIN
					IF (ISNULL((SELECT TOP 1 wCanVoid FROM dbo.eTransferCentre WHERE wGuid = @pRollBackGUID),'N') = 'N')
					BEGIN
						SET @pErrCode = '666'
						--SET @pErrMsg = 'Data already RollBack!'
						SET @pErrMsg = N'記錄不能被刪除 或 已經被刪除'
						RAISERROR (@pErrMsg, 16, 1);          
					END              
				END		
				
				-- Check eBPlayExChangeLog		          
				IF (@pType = 'BPLAY')
				BEGIN
					DECLARE @sBPlayRefNo VARCHAR(20), @sSettleYearMth VARCHAR(6)
					SELECT @sBPlayRefNo = wBPlayRefNo FROM dbo.eBPlayExChangeLog WHERE wGuidGen = @pRollBackGUID
					SELECT @sSettleYearMth = wRollTranYearMth FROM dbo.eBPlayTranSettle bts WHERE wRefNo = @sBPlayRefNo AND ISNULL(wRollTranYearMth,'') != ''
					
					-- In case null value
					IF (ISNULL(@sSettleYearMth,'') = '')
					BEGIN
						SELECT @sSettleYearMth = FORMAT(wDate,'yyyyMM') FROM dbo.eBPlayTran WHERE wRefNo = @sBPlayRefNo
					END                  
										
					IF ((SELECT ecs.wComplete FROM dbo.eTransferCentre etc
					INNER JOIN dbo.eCompShift ecs 
					ON etc.wShiftDate = ecs.wDate
					AND etc.wShift = ecs.wShift
					AND etc.wCompNo = ecs.wCompNo
					WHERE wGuid = @pRollBackGUID) = 1)
					BEGIN
						SET @pErrCode = '665'
						SET @pErrMsg = N'不能刪除上更交易'
						RAISERROR (@pErrMsg, 16, 1);                  
					END                  

					IF (ISNULL((SELECT TOP 1 wGuidVoid FROM dbo.eBPlayExChangeLog WHERE wGuidGen = @pRollBackGUID),'') != '')
					BEGIN
						SET @pErrCode = '666'
						--SET @pErrMsg = 'Data already RollBack!'
						SET @pErrMsg = N'記錄已被刪除'
						RAISERROR (@pErrMsg, 16, 1);          
					END              

					IF ((SELECT COUNT(*) FROM dbo.eBPlayTranSettle bts WHERE wRefNo = @sBPlayRefNo AND ISNULL(wSettleInstantTranNo,'') != '') > 0)
					BEGIN
						SET @pErrCode = '667'
						SET @pErrMsg = N'記錄已被即出,不能刪除'
						RAISERROR (@pErrMsg, 16, 1);          
					END    

					IF ((SELECT COUNT(*) FROM dbo.eSettleTran st WHERE wYearMth = @sSettleYearMth AND wSettleLineGrp = '') > 0)
					BEGIN
						SET @pErrCode = '668'
						SET @pErrMsg = N'已生成月結數據,不能刪除'
						RAISERROR (@pErrMsg, 16, 1);          
					END  
				END		
				
				-- Check 即出
				IF (@pType = 'INSTANT')
				BEGIN
					IF exists (
						SELECT h.wAgentCodeIn,
							h.wYearMth,
							h.wLocationGrp
						FROM dbo.eSettleTranInstant h
						INNER JOIN dbo.eSettleTranInstantDtlSum dtlsum
							ON h.wSettleTranNo = dtlsum.wSettleTranNo
						INNER JOIN dbo.eSettleTran st
							ON st.wAgentCodeIn = h.wAgentCodeIn
								AND st.wYearMth = h.wYearMth
								AND h.wLocationGrp = st.wLocationGrp
								AND st.wSettleType = 'M'
						WHERE st.wSettleType = 'M'
							AND dtlsum.wTranType = 'TC'
							AND dtlsum.wGuid = @sGUID
					)
					BEGIN
						SET @pErrCode = '669'
						SET @pErrMsg = N'已生成月結數據,不能刪除'
						RAISERROR (@pErrMsg, 16, 1);          
					END  
				END


				-- Run RollBack Data  ----------------------------------------------------------------------------------
				IF (@pIsTransfer = 'Y')
				BEGIN
  					SET @sLoopStart = 1;
                    
					WHILE(@sLoopStart <= (SELECT COUNT(*) FROM #VoidData))
					BEGIN

						SET @sXMLStr = '';

						IF (SELECT wAmount + wPenalty FROM #VoidData WHERE wRowNum = @sLoopStart) > 0 BEGIN
																																																																											
							SET @sXMLStr = (SELECT																																																																											 
							(SELECT 
							wMainCompNo	= @pMainCompNo
							,wCompNo 	
							,wUpdBy	= @pUpdBy	
							,wAuthBy = @pAuthBy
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
							,wPenalty = wPenalty
							,wCurrCode = wCurrCode
							,wFxRate = wFxRate
							,wFxRateToHKD = wFxRate
							,wRemark = @pRemark --Comment by carey(SMS USE)--CONCAT(N'系統取消 - ' , @pRemark)
							,wSysRemark = CONCAT(N'系統取消 - ' , @pRemark)
							,wRefNo = wRefNo
							FROM #VoidData 
							WHERE wRowNum = @sLoopStart
							FOR XML RAW('TransferModelDtl'), TYPE)									
										
							FOR XML PATH('DataSet'))
					
							--SELECT @sXMLStr
							INSERT INTO #sResult
							EXEC [spa].[SetTransferCentre] @sXMLStr,@pTryRun,'', 'Y',@sGUID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT

						END

						IF @pErrCode > 0 BEGIN      
							RAISERROR (@pErrMsg, 16, 1);
						END 

						SET @sLoopStart = @sLoopStart + 1

					END          
  		 
					-- RollBack Iou Penalty
					IF (@pTryRun = 'N')
					BEGIN
												
						SELECT ROW_NUMBER() OVER (ORDER BY RowID) AS TmpID, RowID 
						INTO #VoidPenalty
						FROM dbo.eIOUPenalty 
						WHERE wguid = @pRollBackGUID
						
						SET @sLoopStart = 1;

						WHILE(@sLoopStart <= (SELECT COUNT(*) FROM #VoidPenalty))
						BEGIN

							DECLARE @pUpdDt DATETIME2 = dbo.fnUTC8Now()
							SET @sXMLStr = ''

							SELECT @sXMLStr = '<DataSet><Record 
							RowID="0" 
							wCompNo = "' + CAST(wCompNo AS VARCHAR(5)) + '" 
							wCurrCode = "' + wCurrCode + '"
							wFxRate = "1"
							wPenaltyRtnAmount = "' + CAST(wOutAmt AS VARCHAR(50)) + '"															
							wAgentCodeIn = "' + wAgentCodeIn + '"
							wCurDateTime = "' + CONVERT(VARCHAR, @pUpdDt, 21) + '"
							wDate ="' + CONVERT(VARCHAR, wDate, 21) + '"
							wRemark = "' + CONCAT(CASE WHEN @pType = 'MTHINT' THEN N'取消月息 - ' + iouP.wRemark ELSE  N'系統取消 - ' END, @pRemark) + '"
							wSysRemark = "' + CONCAT(CASE WHEN @pType = 'MTHINT' THEN N'取消月息 - ' + iouP.wRemark ELSE  N'系統取消 - ' END, @pRemark) + '"
							wPenaltyRID = "' + CONVERT(VARCHAR, iouP.RowID) + '"
							wGuid = "' + wGuid + '"
							/>
							</DataSet>'
							FROM dbo.eIOUPenalty iouP
							INNER JOIN
							#VoidPenalty vp
							ON iouP.RowID = vp.RowID
							WHERE vp.TmpID = @sLoopStart

							EXEC [spa].[SetPenaltyCentre] @sXMLStr, null, 'B', @pMainCompNo, 'Y', @pUpdBy, @pAuthBy, @pUpdDt, @sGuid, 'Y', @pErrCode OUTPUT, @pErrMsg OUTPUT , @sRtnRemark OUTPUT 
							
							--SET @sXMLStr =
							--(SELECT
							--(SELECT 
							--iouP.RowID				
							--,wTranNo				
							--,wCompNo				
							--,wCageCodeIn			
							--,wDate				
							--,wShift				
							--,wCurDateTime		
							--,wAgentCodeIn		
							--,wCurrCode			
							--,wFxRate				
							--,wOutAmt				
							--,wOutAmtHKD			
							--,wPeriodCodeIn		
							--,wUpdBy				
							--,wUpdDt				
							--,wStatus				
							--,wActionType			
							--,wSystem				
							--,wInAmt				
							--,wSettleTranNo		
							--,wTotSettleAmt		
							--,wBFRemain			
							--,wDisable_Permanent	
							--,wDisable_Current	
							--,wItemType			
							--,wMType				
							--,wRefNo				
							--,wSettleType			
							--FROM dbo.eIOUPenalty iouP
							--INNER JOIN
							--#VoidPenalty vp
							--ON iouP.RowID = vp.RowID
							--WHERE vp.TmpID = @sLoopStart
							--FOR XML RAW('Record'), TYPE)
							--FOR XML PATH('DataSet'))

							----SELECT @sXMLStr

							--EXEC spa.eIOUPenaltyProcess @pMainCompNo, @sXMLStr, 'D', 'Y', '','N',@sGuid, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sPenaltyRID OUTPUT

        					IF @pErrCode != 0 BEGIN  							                       
		    					SET @pErrCode = 7;
    	    					RAISERROR (@pErrCode, 11, 1);
	    					END

							SET @sLoopStart = @sLoopStart + 1

						END

						
					END				
				END  
				--------------------------------------------------------------------------------------------------------              
                
				--Update Rolling Centre --------------------------------------------------------------------------------
				IF (@pTryRun = 'N')
				BEGIN
					IF ((SELECT COUNT(*) FROM dbo.eRollingCentreDtl ercd WHERE ercd.wGuid = @pRollBackGUID) > 0)
					BEGIN
						UPDATE ercd 
						SET ercd.wStatus = 'V'
						FROM dbo.eRollingCentreDtl ercd WHERE ercd.wGuid = @pRollBackGUID
					END
				END
				--------------------------------------------------------------------------------------------------------

				--Update Settle Tran  ----------------------------------------------------------------------------------            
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
					FROM dbo.eSettleTran			
					WHERE wGUIDSettle = @pRollBackGUID
					AND wGuidSettleVoid = @sGuid
				END		 	
				--------------------------------------------------------------------------------------------------------

				--Update Settle Tran  ----------------------------------------------------------------------------------            
				IF	(@pTryRun = 'N' AND @pType = 'BPLAY')
				BEGIN	
					UPDATE bel SET 
					wGuidVoid = @sGuid
					,wStatus = 'T'
					FROM eBPlayExChangeLog bel WHERE wGuidGen = @pRollBackGUID

					UPDATE bt SET
					bt.wExchangeStatus = 'N' 
					FROM eBPlayTran bt
					INNER JOIN eBPlayExChangeLog bel
					ON bt.wRefNo = bel.wBPlayRefNo
					WHERE bel.wGuidGen = @pRollBackGUID

				END
				--------------------------------------------------------------------------------------------------------

				--Update eTransferCentre  ------------------------------------------------------------------------------
				IF (@pTryRun = 'N')
				BEGIN
                
					UPDATE etc SET 
					wRollBackGuid = @sGuid
					,wRollBackUpdBy = @pUpdBy
					,wRollBackAuthBy = @pAuthBy
					,wRollBackUpdDt = dbo.fnUTC8Now()
					,wRollBackRemark = @pRemark
					,wCanVoid = 'N'
					FROM eTransferCentre etc WHERE wGuid = @pRollBackGUID
				END              
				--------------------------------------------------------------------------------------------------------
	        
			IF @pRtnTable = 'Y'
			BEGIN
				SELECT @sGUID AS wGuid,* FROM #sResult	          
			END 

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	ROLLBACK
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
			

				
				
	

	END

GO
