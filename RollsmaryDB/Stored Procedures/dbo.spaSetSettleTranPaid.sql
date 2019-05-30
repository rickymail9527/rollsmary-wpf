SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	 CREATE PROCEDURE [dbo].[spaSetSettleTranPaid]
	(
	    @pXML_SettleTran		XML,
		@pXML_IOUTran			XML,		
		@pTryRun				CHAR(1),
		@pIsTransfer			CHAR(1),				-- Y | N
	    @pMainCompNo			INT,
	    @pSettleTranGuid		varchar(30),
		@pStoreCard				VARCHAR(5),				--Format 15-XX
		@pSettleMth				VARCHAR(6),				--Format 201504
		@pDepositor				NVARCHAR(50),			--出佣人
		@pCustomerRid			BIGINT,
		@pRemark				NVARCHAR(400),
		@pUpdBy					BIGINT,
		@pAuthBy				BIGINT,
		@pCentralUpdBy			BIGINT,
		@pIVRAuthBy				VARCHAR(14),
		@pIVRAuthDt				DATETIME2,
	    @pNonceToken			VARCHAR(64), 
	    @pErrCode				INT = 0 OUTPUT,
	    @pErrMsg				NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		/*
			
			2015-09-29 出佣FLOW

			1. 先回各 出佣 Location 的IOU
			2. 剩餘數 可揀選存 本地(存相同貨幣) / 指定地方(存HKD)
			3. 如揀指定地方 而同時需要回M 則 直接轉換成該M 貨幣回數, 餘數轉HKD 存入指定地方		

			-- 2015-09-29 只做出佣
		
		*/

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
			@sGuid						VARCHAR(17)	= FORMAT( DATEADD(HOUR,8,GETUTCDATE()),'yyyyMMddHHmmssfff'),
			@sMainCompName				NVARCHAR(30) = (SELECT wCName FROM dbo.mCompany WHERE wCompNo = @pMainCompNo),
	        @sDocHandle_SettleTran		INT,
			@sDocHandle_IOUTran			INT,
			@sDocHandle_CurrRate		INT  

		DECLARE 
			@sSettleLineGrp				NVARCHAR(15)

		EXEC sp_xml_preparedocument @sDocHandle_SettleTran	OUTPUT, @pXML_SettleTran
		EXEC sp_xml_preparedocument @sDocHandle_IOUTran		OUTPUT, @pXML_IOUTran

		SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY wCompNo),* INTO
    		#sSettleTran
		FROM OPENXML (@sDocHandle_SettleTran, 'DataSet/SettleTran', 1)
		WITH (
			wAgentCodeIn		VARCHAR(14),
			wLocationGrp		VARCHAR(15),
			wCompNo				INT,
			wCurrCode			VARCHAR(3),
			wAmount				NUMERIC(18,4),
			wToLocationGrp		VARCHAR(15),
			wToCompNo			INT,
			wToCurrCode			VARCHAR(3),
			wRateType			CHAR(1)				-- M | D 	
		);

		SELECT * INTO
    		#sIOUTran
		FROM OPENXML (@sDocHandle_IOUTran, 'DataSet/IOUTran', 1)
		WITH (
			wRefNo				VARCHAR(15),
			wAmount				NUMERIC(18,4),
			wRateType			CHAR(1)				-- M | D 
		);


		--SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'M' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrList('','',@pSettleMth,'','') 
		--INSERT INTO #sCurrRate
		SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) 
						    
		--SELECT * FROM #sCurrRate

		SET @pErrCode = 0;

	    BEGIN TRY
  
  	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
  
				-- Check Settle Tran
				SELECT @pErrCode = CASE WHEN COUNT(*) = 0 THEN 102 ELSE 0 END
					, @pErrMsg = CASE WHEN COUNT(*) = 0 THEN 'Already Paid!' ELSE '' END
					, @sSettleLineGrp = MAX(st.wSettleLineGrp)
				FROM dbo.eSettleTran st   
				WHERE wGuid = @pSettleTranGuid
				AND wStatus = 'O'                        
				
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END   

				IF	(@pTryRun = 'N')
				BEGIN
                
					DECLARE @sUpdDt DATETIME2 =  dbo.fnUTC8Now() 
                    
		 			--Update Settle Tran
					UPDATE st					
					SET wStatus = 'C'
						,wGuidSettle = @sGuid

						,wPaidBy = @pUpdBy
						,wUpdBy = @pUpdBy
						,wAuthBy = @pAuthBy
						,wCentralUpdBy = @pCentralUpdBy

						,wPaidDt = @sUpdDt
						,wUpdDt = @sUpdDt

						,wCustomerRid = @pCustomerRid
						,wRecBy = @pDepositor

						,wRemark = @pRemark							
						
						,wPaidDate = cs.wDate
						,wPaidShift = cs.wShift
						,wPaidCompNo = @pMainCompNo

						,wIVRAuthBy = @pIVRAuthBy
						,wIVRAuthDt = @pIVRAuthDt

					FROM dbo.eSettleTran st
					INNER JOIN mSettlePeriod sp ON sp.wCompNo = @pMainCompNo
					INNER JOIN eCompShift cs ON cs.wCompNo=sp.wCompNo and cs.wComplete=0 And cs.wDate between sp.wStartDate And sp.wEndDate
					WHERE wGuid = @pSettleTranGuid
					AND wStatus = 'O'
				END
            
				------------------------------------------------------------------------------------------------------------------------------
				IF (@sSettleLineGrp = '')
				BEGIN
					--Get Store Card
					DECLARE @sStoreCardAgentCodeIn VARCHAR(14) 
			
					select @sStoreCardAgentCodeIn = wAgentCodeIn from magent where wAgentCode = @pStoreCard and wtype='store' 

					-- Check Store Card 
					SELECT @pErrCode = CASE WHEN ISNULL(@sStoreCardAgentCodeIn,'') = '' THEN 101 ELSE 0 END
							,@pErrMsg = CASE WHEN ISNULL(@sStoreCardAgentCodeIn,'') = '' THEN 'Store Card not Ready' ELSE '' END
				
					IF @pErrCode > 0 BEGIN
							RAISERROR (@pErrMsg, 16, 1);
					END   
				END

				--Get Max Balance Store CompNo in every location grp
				SELECT grp.wLocationGrp
					,ab.wCompNo
					,ab.wCurrCode
				INTO #sStoreCardComp
				FROM (
					SELECT ab.wAgentCodeIn
						,mc.wLocationGrp
						,ab.wCurrCode
						,MAX(ab.wStoreCashChip) AS wStoreCashChip
					FROM dbo.mAgentBal ab
					INNER JOIN dbo.mCompany mc
						ON ab.wCompNo = mc.wCompNo
					WHERE wAgentCodeIn = @sStoreCardAgentCodeIn
					GROUP BY ab.wAgentCodeIn
						,mc.wLocationGrp
						,ab.wCurrCode
					) grp
				INNER JOIN (
					SELECT ab.*
						,mc.wLocationGrp
					FROM dbo.mAgentBal ab
					INNER JOIN dbo.mCompany mc
						ON ab.wCompNo = mc.wCompNo
					) ab
					ON grp.wAgentCodeIn = ab.wAgentCodeIn
						AND grp.wStoreCashChip = ab.wStoreCashChip
						AND grp.wCurrCode = ab.wCurrCode
						AND grp.wLocationGrp = ab.wLocationGrp

				-------------------------------------------------------------------------------------------------------------------------------
						 								      
				

				-- 直接出佣
				IF (@pIsTransfer = 'Y')
				BEGIN
  					SET @sLoopStart = 1;

					WHILE(@sLoopStart <= (SELECT COUNT(*) FROM #sSettleTran))
					BEGIN
			
						IF ((SELECT wAmount FROM #sSettleTran st WHERE wRowNum = @sLoopStart) > 0)
						BEGIN

							SET @sXMLStr = '';																																																																												
					
							SET @sXMLStr = (SELECT
							(SELECT 
							wMainCompNo	= @pMainCompNo
							,wCompNo 	
							,wUpdBy	= @pUpdBy	
							,wAuthBy = 0
							,wDepositor	= @pDepositor
							,wCustomerRid = 0
							,wIDNo = ''
							,wFuncCd = 'spa.SetSettleTranPaid'	
							,wAgentCodeIn
							FROM #sSettleTran st
							WHERE wRowNum = @sLoopStart
							FOR XML RAW('TransferModel'), TYPE) ,

							(SELECT 
							RunData = 'Y'					
							,TranID = 1
							,DtlID = 1
							,wTranSeq = '1'
							,RowID = 0
							,wAgentCodeIn = @sStoreCardAgentCodeIn
							,wTransferTranType = 'FROM'
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wCompNo = ISNULL(scc.wCompNo,st.wCompNo)
							,wAmount = st.wAmount
							,wCurrCode = st.wCurrCode
							,wFxRate = CASE WHEN st.wCurrCode = st.wToCurrCode THEN 1 ELSE cr.wFxRate END
							,wFxRateToHKD = CASE WHEN st.wCurrCode = 'HKD' THEN 1 ELSE crHKD.wFxRate END
							,wRemark = CONCAT(@sMainCompName , N'出佣[' + @pSettleMth + '] - ' , ag.wAgentCode_Display , ' ' , ag.wCName + ' ' , mlu.wTitle , N' 實出佣 ' , FORMAT(st.wAmount / 10000,'#,##0.######'), N' 萬 ' , mCurr.wCName , N' 至 ' , Tomc.wCName, ' ', @pRemark)
							,wSysRemark = CONCAT(@sMainCompName , N'出佣[' + @pSettleMth + '] - ' , ag.wAgentCode_Display , ' ' , ag.wCName + ' ' , mlu.wTitle , N' 實出佣 ' , FORMAT(st.wAmount / 10000,'#,##0.######'), N' 萬 ' , mCurr.wCName , N' 至 ' , Tomc.wCName, ' ', @pRemark)
							FROM #sSettleTran st
							INNER JOIN dbo.mAgent ag
							ON st.wAgentCodeIn = ag.wAgentCodeIn
					
							LEFT JOIN #sStoreCardComp scc 
							ON st.wLocationGrp = scc.wLocationGrp 
							AND st.wCurrCode = scc.wCurrCode

							LEFT JOIN #sCurrRate cr
							ON st.wCurrCode = cr.wCurrCode
							AND st.wToCurrCode = cr.wToCurrCode
							--AND st.wRateType = cr.wRateType

							LEFT JOIN #sCurrRate crHKD
							ON st.wCurrCode = crHKD.wCurrCode
							AND 'HKD' = crHKD.wToCurrCode
							--AND st.wRateType = crHKD.wRateType

							INNER JOIN dbo.mCompany mc
							ON mc.wCompNo = ISNULL(scc.wCompNo,st.wCompNo)
							LEFT JOIN dbo.mLookUp mlu
							ON mlu.wType = 'COUNTRY'
							AND mc.wLocation = mlu.wCode

							INNER JOIN dbo.mCurrency mCurr
							ON mCurr.wCurrCode = st.wCurrCode

							INNER JOIN dbo.mCompany Tomc
							ON Tomc.wCompNo = st.wToCompNo

							WHERE wRowNum = @sLoopStart
							FOR XML RAW('TransferModelDtl'), TYPE), 

							(SELECT 
							RunData = 'Y'					
							,TranID = 1
							,DtlID = 2
							,wTranSeq = '1'
							,RowID = 0
							,wAgentCodeIn = st.wAgentCodeIn
							,wTransferTranType = 'TO'
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wCompNo = st.wToCompNo
							,wAmount = st.wAmount * CASE WHEN st.wCurrCode = st.wToCurrCode THEN 1 ELSE cr.wFxRate END
							,wCurrCode = st.wToCurrCode
							,wFxRate = 1
							,wFxRateToHKD = CASE WHEN st.wToCurrCode = 'HKD' THEN 1 ELSE crHKD.wFxRate END
							,wRemark = CONCAT(@sMainCompName , N'出佣[' + @pSettleMth + '] - ' , ag.wAgentCode_Display , ' ' , ag.wCName + ' ' , mlu.wTitle , N' 實出佣 ' , FORMAT(st.wAmount / 10000,'#,##0.######'), N' 萬 ' , mCurr.wCName , N' 至 ' , Tomc.wCName, ' ', @pRemark)
							,wSysRemark = CONCAT(@sMainCompName , N'出佣[' + @pSettleMth + '] - ' , ag.wAgentCode_Display , ' ' , ag.wCName + ' ' , mlu.wTitle , N' 實出佣 ' , FORMAT(st.wAmount / 10000,'#,##0.######'), N' 萬 ' , mCurr.wCName , N' 至 ' , Tomc.wCName, ' ', @pRemark)
							FROM #sSettleTran st
							INNER JOIN dbo.mAgent ag
							ON st.wAgentCodeIn = ag.wAgentCodeIn

							LEFT JOIN #sStoreCardComp scc 
							ON st.wLocationGrp = scc.wLocationGrp 
							AND st.wCurrCode = scc.wCurrCode

							LEFT JOIN #sCurrRate cr
							ON st.wCurrCode = cr.wCurrCode
							AND st.wToCurrCode = cr.wToCurrCode
							--AND st.wRateType = cr.wRateType

							LEFT JOIN #sCurrRate crHKD
							ON st.wToCurrCode = crHKD.wCurrCode
							AND 'HKD' = crHKD.wToCurrCode
							--AND st.wRateType = crHKD.wRateType

							INNER JOIN dbo.mCompany mc
							ON mc.wCompNo = ISNULL(scc.wCompNo,st.wCompNo)
							LEFT JOIN dbo.mLookUp mlu
							ON mlu.wType = 'COUNTRY'
							AND mc.wLocation = mlu.wCode

							INNER JOIN dbo.mCurrency mCurr
							ON mCurr.wCurrCode = st.wCurrCode

							INNER JOIN dbo.mCompany Tomc
							ON Tomc.wCompNo = st.wToCompNo


							WHERE wRowNum = @sLoopStart
							FOR XML RAW('TransferModelDtl'), TYPE), 


							(SELECT 
							DtlID = 1
							,wStoreType = 'WIN'
							FROM #sSettleTran st
							WHERE wRowNum = @sLoopStart
							FOR XML RAW('ChipTranDtl'), TYPE), 

							(SELECT 
							DtlID = 2
							,wStoreType = 'WIN'
							FROM #sSettleTran st
							WHERE wRowNum = @sLoopStart
							FOR XML RAW('ChipTranDtl'), TYPE)
										
							FOR XML PATH('DataSet'))
	
							INSERT INTO #sResult
							exec [dbo].[spaSetTransferCentre] @sXMLStr,@pTryRun,'', 'Y',@sGUID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT
  
							IF @pErrCode > 0 BEGIN
								RAISERROR (@pErrMsg, 16, 1);
							END 

						END 

						SET @sLoopStart = @sLoopStart + 1

					END  
				END        
  		 


	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END  
  
			SELECT * FROM #sResult	          
			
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
	
		EXEC sp_xml_removedocument @sDocHandle_SettleTran
		EXEC sp_xml_removedocument @sDocHandle_IOUTran

		IF object_id('tempdb..#sResult') IS NOT NULL
			DROP TABLE #sResult			

		IF object_id('tempdb..#sSettleTran') IS NOT NULL
			DROP TABLE #sSettleTran	
		IF object_id('tempdb..#sIOUTran') IS NOT NULL
			DROP TABLE #sIOUTran	
		IF object_id('tempdb..#sCurrRate') IS NOT NULL
			DROP TABLE #sCurrRate	

		IF object_id('tempdb..#sStoreCardComp') IS NOT NULL
			DROP TABLE #sStoreCardComp	
	

	END
GO
