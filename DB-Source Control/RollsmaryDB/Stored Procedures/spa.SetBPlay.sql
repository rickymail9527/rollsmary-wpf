SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	
	CREATE PROCEDURE [spa].[SetBPlay]
	(
		/*
			版面 : B數, 電投
		*/
		@pXMLBPlayTranDtl			XML,
		@pXMLBPlayTranAgentLst		XML,
		@pXMLBPlayTranDtlInOut		XML,

	    @pMainCompNo				INT,
	    @pNonceToken				VARCHAR(64), 
	    @pErrCode					INT = 0 OUTPUT,
	    @pErrMsg					NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
			@sGUID								VARCHAR(30),
	        @sThisTableName						VARCHAR(50) = 'eBPlay', -- For RowID
	    	@sBeginTranCount					INT = 0,
	        @sRecCount							INT = 0,
	        @sRuningIndex						INT = 1,
	        @sRowID								BIGINT = 0,
	        @sDocHandle_BPlayTranDtl			INT,
			@sDocHandle_BPlayTranAgentLst		INT,
			@sDocHandle_BPlayTranDtlInOut		INT,
			@sNow								DATETIME2(7) = dbo.fnUTC8Now(),          
			@sXMLStr							NVARCHAR(MAX),	-- For Update Record	
			@sMainCageCodeIn					VARCHAR(14),
			@sMainCounter						VARCHAR(2)
			
		--Get Default Main Cage
		SELECT @sMainCageCodeIn = wCageCodeIn, @sMainCounter = 1 FROM dbo.mCage mc WHERE mc.wCompNo = @pMainCompNo AND mc.wCageCode = '001'
			
			        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT,
			BPlayRefNo	VARCHAR(20)
	    )

		--SELECT * FROM @sReturnRowID RETURN 
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '', @sGUID = dbo.fnGetGuid(@pMainCompNo, 'BPT')--FORMAT(@sNow,'yyyyMMddHHmmssfff')
	    
	    EXEC sp_xml_preparedocument @sDocHandle_BPlayTranDtl OUTPUT, @pXMLBPlayTranDtl
		EXEC sp_xml_preparedocument @sDocHandle_BPlayTranAgentLst OUTPUT, @pXMLBPlayTranAgentLst
		EXEC sp_xml_preparedocument @sDocHandle_BPlayTranDtlInOut OUTPUT, @pXMLBPlayTranDtlInOut
	    
		---------------------
		SELECT
			*
		INTO
			#sBPlayTranDtl
		FROM OPENXML (@sDocHandle_BPlayTranDtl, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT,wBPlayTranRID BIGINT,wBPlayType VARCHAR(2),wSeqNo INT,wCompNo INT,wCageCodeIn VARCHAR(14)
			,wCurDateTime DATETIME2(7),wDate DATE,wShift CHAR(1),wGunterID VARCHAR(30),wPeriodCodeIn VARCHAR(14),wGameSite VARCHAR(30)
			,wGameSiteTax NUMERIC(18,4),wAgentCodeIn VARCHAR(14),wRollTranNo VARCHAR(14),wCommType VARCHAR(5),wCommRate NUMERIC(18,4)
			,wTableName NVARCHAR(100),wPlayType VARCHAR(10),wRemark NVARCHAR(2000),wStatusPlace VARCHAR(5),wStatusBPlay VARCHAR(5),wStatusSMS VARCHAR(5)
			,wCapital NUMERIC(18,4),wCapitalTemp NUMERIC(18,4),wCapitalTempSMS NUMERIC(18,4),wCapitalCurrCode CHAR(3),wCapitalFxRate NUMERIC(12,6),wCustAmount NUMERIC(18,4)
			,wCustCurrCode CHAR(3),wCustFxRate NUMERIC(12,6),wSettleCurrCode CHAR(3),wAmount NUMERIC(18,4),wRolling NUMERIC(18,4),wWinLoss NUMERIC(18,4),wUpdBy BIGINT
			,wUpdDt DATETIME2(7),wStartBy BIGINT,wEndBy BIGINT,wSendAgentSMS VARCHAR(1),wOpenBalance NUMERIC(18,4),wOpenBalanceRemark NVARCHAR(1000)
			,wMainDailySeqNo INT,wGunterLogin VARCHAR(30),wGunterPassword VARCHAR(30),wExternalAgentCodeName NVARCHAR(200),wFollowStaff NVARCHAR(200),wCapitalFxRateDiv NUMERIC(12,6)
			,wCustFxRateDiv NUMERIC(12,6),wCapitalTempRemark NVARCHAR(200),wCustToCompFxRate NUMERIC(12,6),wCustToCompFxRateDiv NUMERIC(12,6),wCapitalToCompFxRate NUMERIC(12,6)
			,wCapitalToCompFxRateDiv NUMERIC(12,6),wOnTableCapitalAmt NUMERIC(18,4),wChipCode VARCHAR(10),wAgentCode NVARCHAR(40),wAgentCode_Display NVARCHAR(60),wAgentCName NVARCHAR(60)
			,wUpdByCName NVARCHAR(60),wUpdEName NVARCHAR(80),wStartByCName NVARCHAR(60),wEndByCName NVARCHAR(60),wCurrCode CHAR(3),wCountryCode VARCHAR(10),wCustomerRID BIGINT
			,wCustCName NVARCHAR(60),wCustExtID VARCHAR(50),wCustExtName NVARCHAR(100),wCustomerName_Mix NVARCHAR(100),wTotalCurRolling NUMERIC(17),wTotalCurWinLoss NUMERIC(17)
			,wLastSeqCapital NUMERIC(18,4),wLastSeqCustCurrency CHAR(3),wLastSeqCapitalCurrency CHAR(3),wLastSeqCustFxRate NUMERIC(12,6),wLastSeqCapitalFxRate NUMERIC(17),wLastSeqCommRate NUMERIC(18,4)
			,wLastSeqCustCurrencyCName NVARCHAR(40),wLastSeqCapitalCurrencyCName NVARCHAR(40),wRefNo VARCHAR(20),wCompCommRate NUMERIC(18,4),wCompDrinkRate NUMERIC(18,4),wCompDiscountRebateRate NUMERIC(18,4)
			,wEndDate DATE,wLastSeqNo INT,wGameSiteName NVARCHAR(60),wHaveStaff SMALLINT,wIsAdminMode VARCHAR(1),wDrinkRate NUMERIC(18,4),wDiscountRebateRate NUMERIC(18,4),wAddCustType VARCHAR(1)
			,wCapitalType VARCHAR(15),wExpense NUMERIC(18,4),wCashOut NUMERIC(18,4),wCreditDay NUMERIC(18,4),wAirTicketRebate NUMERIC(18,4),wTableCheckOutAmt NUMERIC(18,4),wCustType CHAR(1)
			,wCapLimit CHAR(1),wGuarantor NVARCHAR(100),wExchangeStatus CHAR(1),wCapLimitAmt NUMERIC(18,4),wForeignType CHAR(1),wForeignCommRate NUMERIC(18,4),wIsSecretPlay CHAR(1)
			,wIsMaxIOU CHAR(1),wStoreLocal NUMERIC(18,4),wLocalFxRate NUMERIC(12,6),wMaxIOUHoldAmt NUMERIC(18,4),wIsStoreLocal CHAR(1),wLastBPlayTranDtlRID BIGINT, wAuthBy BIGINT
			,wTelbSessionID VARCHAR(50), wTelebetRid BIGINT, wTelebetSessionID BIGINT,wAgentPaySettle CHAR(1),wSPIOURefNo NVARCHAR(15), wRollAmount NUMERIC(18,4), wMaxIOUHoldAmtTemp NUMERIC(18,4) 
			,wExchangeCurrCode VARCHAR(3), wIOURtnDigit INT, wRollSource VARCHAR(15), wIsDiffRate CHAR(1), wRateType CHAR(1), wSourceCurrCode VARCHAR(3), wRewardCommRate NUMERIC(18,4), PitTranRequestRID BIGINT
		)
        
		SELECT
			*
		INTO
			#sBPlayTranAgent
		FROM OPENXML (@sDocHandle_BPlayTranAgentLst, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wBPlayTranRID BIGINT, wAgentCodeIn varchar(18), wParticipantName NVARCHAR(40), wParticipantType NVARCHAR(15), 
			wRatio NUMERIC(18, 4), wCommRate NUMERIC(18, 4), wUpdBy BIGINT, wUpdDt DATETIME2, wShareRatio NUMERIC(18, 4), RecordState VARCHAR(1)
		)	   

		SELECT
			*
		INTO
			#sBPlayTranDtlInOut
		FROM OPENXML (@sDocHandle_BPlayTranDtlInOut, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wBPlayTranDtlRID BIGINT, wCurDateTime DATETIME2, wInOutType VARCHAR(5), wAmount NUMERIC(18, 4)
			, wCustFxRate NUMERIC(12, 6), wCustFxRateDiv NUMERIC(12, 6), wCustToCompFxRate NUMERIC(12, 6), wCustToCompFxRateDiv NUMERIC(12, 6)
			, wRemark NVARCHAR(500), wUpdBy BIGINT, wUpdDt DATETIME2, wCustomerRID BIGINT, wCustExtID NVARCHAR(30)
			, wCustExtName NVARCHAR(50), wRefNo VARCHAR(20), wCustName NVARCHAR(50), wCustToBPlaySiteFxRate NUMERIC(12, 6)
			, wCustToBPlaySiteFxRateDiv NUMERIC(12, 6), wExpType VARCHAR(5), RecordState VARCHAR(1)

		)	

		---------------------------------------------------------------------------------------------------------------------------------------------------

		DECLARE  
		@sDtlIsAdminMode					VARCHAR(10) = 'N',
		@sUpdBy								BIGINT,
		@sAuthBy							BIGINT,
		@sCustomerRID						BIGINT,
		@sCustomer							NVARCHAR(50),

		@sBPlayTranRefNo					VARCHAR(15) = '',
		@sBPlayTranSPIOURefNo				VARCHAR(15) = '',

    	@sBPlayTranRID						BIGINT,
       	@sBPlayTranDtlRID					BIGINT,
        @sBPlayTranDtlSeqNo					INT,


        @sDtlStatusBPlay					VARCHAR(5) = '',
		       
		@sCurrentAccountDate				DATETIME, -- used by eBPlayTran and eBPlayTranDtl wDate column
		@sCurrentAccountShift				VARCHAR(1),
		@sPeriodCodeIn						VARCHAR(14),

		@sTranCompNo						INT

				
		SELECT
  		@sUpdBy	= wUpdBy
		,@sAuthBy = wAuthBy
		,@sCustomerRID = wCustomerRID
		,@sCustomer = wCustCName

		,@sBPlayTranRefNo = wRefNo
				
		,@sBPlayTranRID = wBPlayTranRID
		,@sBPlayTranDtlRID = RowID 
		,@sBPlayTranDtlSeqNo = wSeqNo

		,@sDtlStatusBPlay = wStatusBPlay

		,@sTranCompNo = wCompNo
		FROM #sBPlayTranDtl

		--SELECT @sCurrentAccountDate=wDate, @sCurrentAccountShift=wShift from eCompShift Where wCompNo = @sTranCompNo And wComplete = 0

		--Update Shift Info to Record
		SELECT @sPeriodCodeIn = sp.wPeriodCodeIn, 
		@sCurrentAccountDate = cs.wDate, 
		@sCurrentAccountShift = cs.wShift
		FROM #sBPlayTranDtl bt
			INNER JOIN mSettlePeriod sp ON sp.wCompNo = bt.wCompNo AND sp.wCageCodeIn = bt.wCageCodeIn
			INNER JOIN eCompShift cs ON cs.wCompNo=sp.wCompNo AND cs.wCageCodeIn = sp.wCageCodeIn and cs.wComplete=0 And cs.wDate between sp.wStartDate And sp.wEndDate;

		---------------------------------------------------------------------------------------------------------------------------------------------------
		
		/*
		wStatusPlace
		1 = Not Confirm
		2 = Confirm
		3 = Not Approved

		wStatusBPlay
		1 設定中 
		2 要求開場 
		3 要求修改 
		4 要求取消 
		5 要求加彩 
		6 要求離場 
		9 已取消 
		10 已離場
		11 己結算
		*/
		-------------------------------------------------------------------------

		-- If wStatusBPlay = 2, save wUpdBy to wStartBy, if =5, save to wEndBy
		UPDATE
            #sBPlayTranDtl
		SET
            wStartBy = CASE WHEN wStatusBPlay = '2' THEN wUpdBy ELSE wStartBy END,
			wEndBy = CASE WHEN wStatusBPlay = '6' THEN wUpdBy ELSE wEndBy END
		-- END wStartBy, wEndBy

		
		-- IF THERE IS wStatusBPlay Changes ---
        UPDATE
            tmp
        SET
            -- 已結算就唔轉PlaceStatus
            tmp.wStatusPlace = CASE WHEN tmp.wStatusBPlay = '11' THEN 2 ELSE 1 END 
	    FROM 
            eBPlayTranDtl otd
        INNER JOIN
    	    #sBPlayTranDtl tmp ON otd.RowID = tmp.RowID
        WHERE
            otd.wStatusBPlay != tmp.wStatusBPlay
        OR
            (otd.wStatusBPlay = '5' AND tmp.wCapital != ISNULL(tmp.wCapitalTemp + tmp.wCapital, tmp.wCapital))
         -- END If THERE IS wStatusBPlay Changes 

		-------------------------------------------------------------------------	    
	    BEGIN TRY
		
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
  
			----------------------------Add Customer---------------------------

			IF (SELECT COUNT(1) FROM #sBPlayTranDtl WHERE ISNULL(wCustomerRid,-1) = -1 ) > 0
			BEGIN
						
				SELECT @sXMLStr = (
				SELECT
				0 as RowID
				,wCompNo
				,(SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = wCompNo) AS wCageCodeIn
				,wAgentCodeIn
				,wCustCName 
				--,wCustEName
				--,wNickName
				--,wFeatureRemark
				--,wLikeRemark
				--,wAddress
				--,wOccupation
				--,wPost
				--,wSex
				--,wBirthDate
				--,wBirthNationality
				--,wIDType
				--,wIDNationality
				,'A' AS wStatus
				,'BPlay' AS wType
				,@sUpdBy AS wUpdBy
				,@sNow AS wUpdDt
				--,wIDNo
				--,wEliteCodeIn
				,NULL AS wGroup
				--,wImportRid
				,'N' AS wIsTelbet
				--,wTelbCustomerID
				--,wTelbPw
				--,wTelbSMS
				--,wTelbCreditType
				--,wTelbCredit
				--,wTelbExpireDate
				--,wTelbCurrCode
				--,wTelbWrittenLang
				FROM #sBPlayTranDtl
				FOR XML RAW('Record'), ROOT('DataSet'))

				EXEC [spa].[SetCustomer] @sXMLStr,'I',@pMainCompNo,@pNonceToken,'N',@sCustomerRID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT

				IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE CUSTOMER TRAN ERROR', 16, 1);
				END

				SELECT @sCustomer = wCustCName FROM mCustomer where RowID = @sCustomerRID

				UPDATE #sBPlayTranDtl SET wCustomerRid = @sCustomerRID

			END
  
			-------------------------------------------------------------------
		
			IF (@sDtlStatusBPlay = '5' )
			BEGIN
				-- IF 加彩 Free Hold Amt
				-- 之後系統POP UP 再加
            
				DECLARE @sHoldCapitalCount int = 0
				DECLARE @sHoldCapitalLoop int = 1

				SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY RowID),* INTO #sHoldCapital FROM eCapitalTran WHERE wBPlayRefNo = @sBPlayTranRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O' AND wIOURefNo IS NULL
				SELECT @sHoldCapitalCount = COUNT(*) FROM #sHoldCapital
				WHILE (@sHoldCapitalLoop <= @sHoldCapitalCount)	
				BEGIN  				
                
					-- 解凍 FROM CAPITAL TO CASH
					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @sMainCageCodeIn
					,wMainCounter = @sMainCounter
					,wCompNo 	
					,wCageCodeIn
					,wCounter
					,wUpdBy	= @sUpdBy	
					,wAuthBy = @sAuthBy
					,wDepositor	= @sCustomer
					,wCustomerRid = @sCustomerRID
					,wIDNo = ''
					,wFuncCd = 'spa.SetBPlay'	
					,wAgentCodeIn
					FROM #sHoldCapital		
					FOR XML RAW('TransferModel'), TYPE) ,

					/*
					<TransferModelDtl RunData="Y" TranID="1" DtlID="1" wTranSeq="1" RowID="0" wAgentCodeIn="1000048718" 
					wTransferTranType="FROM" wTransferType="CASH" wType="CASH" wCompNo="0" wAmount="200000" 
					wPenalty="0" wCurrCode="HKD" wFxRate="1.000000" wRefNo="" wRemark="" />
					*/
					
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = RowID
					,wAgentCodeIn = wAgentCodeIn
					,wTransferTranType = 'FROM'
					,wTransferType = 'CAPITAL'
					,wType = 'H'
					,wCompNo = wCompNo
					,wCageCodeIn = wCageCodeIn
					,wCounter = wCounter
					,wAmount = wAmount
					,wPenalty = 0
					,wCurrCode = wCurrCode
					,wFxRate = 1
					,wFxRateToHKD = wFxRate
					,wRefNo = wRefNo
					,wRemark = N'[系統修改' + CONVERT(VARCHAR(50), GETDATE(), 20) + ' ' + @sBPlayTranRefNo + N' - 加彩'
					,wSysRemark = N'[系統修改' + CONVERT(VARCHAR(50), GETDATE(), 20) + ' ' + @sBPlayTranRefNo + N' - 加彩'
					FROM #sHoldCapital WHERE wRowNum = @sHoldCapitalLoop FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '2'
					,wTranSeq = '2'
					,RowID = RowID
					,wAgentCodeIn = wAgentCodeIn
					,wTransferTranType = 'TO'
					,wTransferType = 'CASH'
					,wType = 'CASH'
					,wCompNo = wCompNo
					,wCageCodeIn = wCageCodeIn
					,wCounter = wCounter
					,wAmount = wAmount
					,wPenalty = 0
					,wCurrCode = wCurrCode
					,wFxRate = 1
					,wFxRateToHKD = wFxRate
					,wRefNo = wRefNo
					,wRemark = N'[系統修改' + CONVERT(VARCHAR(50), GETDATE(), 20) + ' ' + @sBPlayTranRefNo + N' - 加彩'
					,wSysRemark = N'[系統修改' + CONVERT(VARCHAR(50), GETDATE(), 20) + ' ' + @sBPlayTranRefNo + N' - 加彩'
					FROM #sHoldCapital WHERE wRowNum = @sHoldCapitalLoop FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wBPlayRefNo = wBPlayRefNo
					,wOrgDate = @sNow
					,wDayIssueInterest = wDayIssueInterest
					,wRate = wRate
					,wIOURefNo = wIOURefNo
					,wIsVoid = wIsVoid
					,wIOURid = wIOURid
					,wIOUType = wIOUType
					,wForeignTourNo = wForeignTourNo
					,wFBPlayRefNo = wFBPlayRefNo
					,wForeignRefNo = wForeignRefNo
					,wAmountHKD = wAmountHKD
					,wMType = wMType
					,wAmount_ToNew = wAmount_ToNew 
					FROM #sHoldCapital WHERE wRowNum = @sHoldCapitalLoop FOR XML RAW('CapitalTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))

					exec [spa].[SetTransferCentre] @sXMLStr,'N','','N',@sGUID output,@pErrCode output,@pErrMsg OUTPUT
  
					IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE CapitalTranDtl ERROR', 16, 1);
					END    
					
					SET @sHoldCapitalLoop = @sHoldCapitalLoop + 1
				END
				
			END
			----------------------------------------------------------------------------------------------------------------------------------------------		

			-- 直接跳過場面確認	
			UPDATE
	           	tmp
			SET
				wStatusPlace = '2',
				wStatusBPlay = CASE wStatusBPlay 
	                				WHEN '3' THEN '1'		-- 外場, 修改 => 設定中
									WHEN '4' THEN '9'		-- 外場, 取消 => 已取消
									WHEN '6' THEN '10'		-- 外場, 離場 => 已離場
	                				ELSE wStatusBPlay END,
				wCapital = CASE WHEN wStatusBPlay = '5' THEN wCapital + wCapitalTemp ELSE wCapital END,
				-- 凍結柴加彩
				wMaxIOUHoldAmt = CASE WHEN wStatusBPlay = '5' AND wIsMaxIOU = 'Y' THEN wMaxIOUHoldAmt + wMaxIOUHoldAmtTemp ELSE wMaxIOUHoldAmt END, 
				wOnTableCapitalAmt = CASE WHEN wStatusBPlay = '5' THEN wOnTableCapitalAmt + wCapitalTemp ELSE 0 END,
				wCapitalTempSMS = CASE WHEN wStatusBPlay = '5' THEN wCapitalTemp ELSE 0 END,				
				wRemark = CASE WHEN wStatusBPlay = '5' And wCapitalTemp <>0 THEN 
				ISNULL(wRemark + CHAR(13), '') + N'加彩' + CAST(dbo.FormatNumber(wCapitalTemp / 10000, 2, 2) AS NVARCHAR(30)) + N'萬, ' + isnull(wCapitalTempRemark,'') 
				ELSE wRemark END
			FROM 
				#sBPlayTranDtl tmp 
				WHERE
				tmp.wBPlayTranRID = (select top 1 wBPlayTranRID from #sBPlayTranDtl)
			 
			   
			-- 加完彩清番個數佢
			UPDATE
				tmp
			SET 
				wCapitalTemp = 0
			FROM 
				#sBPlayTranDtl tmp 

				
			----------------------------------------------------------------------------------------------------------------------------------------------
				
		-- New Record ------------------------------------------------------------------------------------------------------------------------------------
		-- eBPlayTran, suppose only 1 row data for each call -------------------------------------------------
			IF (SELECT COUNT(*) FROM #sBPlayTranDtl WHERE wBPlayTranRID = 0) > 0 BEGIN
  
				exec dbo.spaGetAutoGenRefNo -1, @sTranCompNo, 'B_TRAN', @sBPlayTranRefNo output;
				SET @sXMLStr = '';

				SET @sXMLStr = (SELECT wCompNo = wCompNo
					,wCageCodeIn = f.wCageCodeIn 
					,wCurDateTime = @sNow
					,wDate = @sCurrentAccountDate
					,wShift = @sCurrentAccountShift
					,wPeriodCodeIn = @sPeriodCodeIn
					,wAgentCodeIn = f.wAgentCodeIn
					,wStatus = CASE WHEN wStatusBPlay = '1' THEN '1' ELSE '2' END
					,wStatusSMS = 'O'
					,wCapital = wCapital
					,wRolling = wRolling
					,wWinLoss = wWinLoss
					,wUpdBy = f.wUpdBy
					,wUpdDt = @sNow
					,wRefNo = @sBPlayTranRefNo
					,wStartDate = @sCurrentAccountDate
					,wEndDate = NULL
					,wLastSeqNo = 1 
					,wBPlayType = f.wBPlayType
					,wCurrCode = f.wCurrCode
					,wCustomerRID = f.wCustomerRID
					,wCustCName = f.wCustCName
					,wCustExtID = f.wCustExtID
					,wCustExtName = f.wCustExtName
					,wCompCommRate = f.wCommRate
					,wCompDrinkRate = f.wDrinkRate
					,wCompDiscountRebateRate = f.wCompDiscountRebateRate
					,wCapLimit = f.wCapLimit
					,wGuarantor = f.wGuarantor
					,wExchangeStatus = f.wExchangeStatus
					,wCapLimitAmt = f.wCapLimitAmt
					,wForeignType = f.wForeignType
					,wForeignCommRate = f.wForeignCommRate
					,wIsSecretPlay = f.wIsSecretPlay
					,wIsMaxIOU = f.wIsMaxIOU
					,wStoreLocal = f.wStoreLocal
					,wLocalFxRate = f.wLocalFxRate
					,wMaxIOUHoldAmt = f.wMaxIOUHoldAmt
					,wIsStoreLocal = f.wIsStoreLocal
					,wTelbSessionID = f.wTelbSessionID
					,wTelebetRid = f.wTelebetRid
					,wTelebetSessionID = f.wTelebetSessionID
					,wRollAmount = f.wRollAmount
					,wExchangeCurrCode = f.wExchangeCurrCode
					,wIOURtnDigit = f.wIOURtnDigit
					,wRollSource = f.wRollSource
					,wIsDiffRate = f.wIsDiffRate
					,wRateType = f.wRateType
					,wSourceCurrCode = f.wSourceCurrCode
					,wRewardCommRate = f.wRewardCommRate
					,@sGUID AS wGuid

				FROM #sBPlayTranDtl f 
				FOR XML RAW('Record'), ROOT('DataSet'))

				--------------------EXEC INSERT BPlayTran --------------------------
				EXEC spa.SetBPlayTran @sXMLStr, 'I', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE BPlayTran ERROR', 16, 1);
				END
				
				SET @sBPlayTranRID = @sRowID

				UPDATE bpd SET wBPlayTranRID = @sRowID, wRefNo = @sBPlayTranRefNo FROM #sBPlayTranDtl bpd


				--Update PitRequest
				IF	EXISTS(SELECT 1 FROM #sBPlayTranDtl sbptd WHERE sbptd.PitTranRequestRID > 0)
				BEGIN
					DECLARE @sPitRequestDtlXML xml

					SET @sPitRequestDtlXML = ''
					SELECT @sPitRequestDtlXML = (
						SELECT 
							TOP 1
							0 AS RowID,
							ptr.RowID AS PitTranRequestRID,
							'' AS ShowType,
							'' AS RollTranNo,
							'BPLAY' AS RollType,
							@sBPlayTranRefNo AS ReferNo,
							'' AS CurrCode,
							0 AS Amt,
							'' AS ToAgentCodeIn,
							'' AS SettleUUID,
							@sUpdBy AS UpdBy,
							@sNow AS UpdDT,
							'I' AS RecordState 
						FROM SUNERP.dbo.PitTranRequest ptr
						INNER JOIN sunerp.dbo.PitTranRequestDtl ptrd
							ON ptrd.PitTranRequestRID = ptr.RowID
						WHERE 
							ptr.RowID = (SELECT TOP 1 PitTranRequestRID FROM #sBPlayTranDtl sbptd WHERE sbptd.PitTranRequestRID > 0)
						FOR XML RAW('Record'),
						ROOT('DataSet'));

					EXEC SUNERP.spa.SetPitTranRequestDtl @pXML = @sPitRequestDtlXML,                 -- xml
												  @pMainCompNo = @pMainCompNo,             -- int
												  @pTestMode = 0,               -- int
												  @pIsReturnRID = 'N',           -- char(1)
												  @pNonceToken = NULL,            -- varchar(64)
												  @pErrCode = @pErrCode OUTPUT, -- int
												  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

					IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE PitTranRequestDtl ERROR', 16, 1);
					END
				END

			END          

			IF ISNULL(@sBPlayTranDtlRID, 0) = 0 
			BEGIN -- 新增BPlayTranDtl

				SET @sXMLStr = '';

				SET @sXMLStr = (SELECT 
					wBPlayTranRID = @sBPlayTranRID
					,wSeqNo = f.wSeqNo
					,wCompNo = f.wCompNo
					,wCageCodeIn = f.wCageCodeIn
					,wCurDateTime = @sNow
					,wDate = @sCurrentAccountDate
					,wShift = @sCurrentAccountShift
					,wGunterID = wGunterID
					,wPeriodCodeIn = @sPeriodCodeIn
					,wGameSite = wGameSite
					,wGameSiteTax = wGameSiteTax
					,wAgentCodeIn = wAgentCodeIn
					,wRollTranNo = wRollTranNo
					,wCommType = wCommType
					,wCommRate = wCommRate
					,wTableName = wTableName
					,wPlayType = wPlayType
					,wRemark = ISNULL(wRemark, '')
					,wStatusPlace = wStatusPlace
					,wStatusBPlay = wStatusBPlay
					,wStatusSMS = '0'
					,wCapital = f.wCapital
					,wCapitalCurrCode = wCapitalCurrCode
					,wCapitalFxRate = wCapitalFxRate
					,wCustAmount = wCustAmount
					,wCustCurrCode = wCustCurrCode
					,wCustFxRate = wCustFxRate
					,wSettleCurrCode = wSettleCurrCode
					,wAmount = (CASE WHEN wAmount = 0 THEN f.wCapital 
					* dbo.fnZeroThanOneElseValue(wCapitalFxRate) 
					* dbo.fnZeroThanOneElseValue(wCustFxRate) 
					/ dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) 
					/ dbo.fnZeroThanOneElseValue(wCustFxRateDiv) ELSE wAmount END)
					,wRolling = wRolling
					,wWinLoss = wWinLoss
					,wStartBy = wStartBy
					,wEndBy = wEndBy
					,wUpdBy = wUpdBy
					,wUpdDt = wUpdDt
					,wSendAgentSMS = wSendAgentSMS
					,wOpenBalance = wOpenBalance
					,wOpenBalanceRemark = wOpenBalanceRemark
					,wGunterLogin = wGunterLogin
					,wGunterPassword = wGunterPassword
					,wExternalAgentCodeName = wExternalAgentCodeName
					,wFollowStaff = wFollowStaff
					,wCapitalFxRateDiv = wCapitalFxRateDiv
					,wCustFxRateDiv = wCustFxRateDiv
					,wCapitalTempRemark = wCapitalTempRemark
					,wCustToCompFxRate = wCustFxRate
					,wCustToCompFxRateDiv = wCustFxRateDiv
					,wCapitalToCompFxRate = wCapitalFxRate
					,wCapitalToCompFxRateDiv = wCapitalFxRateDiv
					,wOnTableCapitalAmt = wOnTableCapitalAmt
					,wCapitalType = f.wCapitalType
					,wDrinkRate = f.wDrinkRate
					,wDiscountRebateRate = f.wDiscountRebateRate
					,wCreditDay = f.wCreditDay
					,wExpense = f.wExpense
					,wCashOut = f.wCashOut
					,wAirTicketRebate = f.wAirTicketRebate
					,wCustType = f.wCustType
					,wAgentPaySettle = 'N'
					,wChipCode = f.wChipCode
					,wTableCheckOutAmt = f.wTableCheckOutAmt
					,wAuthBy = f.wAuthBy
					,wCapitalTemp = 0
					,wCapitalTempSMS = 0
					,wMainDailySeqNo = 0
					,wRollAmount = f.wRollAmount

				FROM #sBPlayTranDtl f
				FOR XML RAW('Record'), ROOT('DataSet'))

				--------------------EXEC INSERT BPlayTranDtl --------------------------
				EXEC spa.SetBPlayTranDtl @sXMLStr, 'I', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE BPlayTranDtl ERROR', 16, 1);
				END

				SET @sBPlayTranDtlRID = @sRowID

				UPDATE bpd SET RowID = @sRowID FROM #sBPlayTranDtl bpd
			
			END
			-- Edit Record ------------------------------------------------------------------------------------------------------------------------------------
			ELSE BEGIN
  
				-- 修改BPlayTran          
				SET @sXMLStr = ''
			
				SET @sXMLStr = (SELECT
					RowID = ot.RowID					
					,wCompNo=ot.wCompNo
					,wCageCodeIn=ot.wCageCodeIn
					,wCurDateTime=ot.wCurDateTime
					,wDate=ot.wDate
					,wShift=ot.wShift
					,wPeriodCodeIn=ot.wPeriodCodeIn
					,wRefNo=ot.wRefNo
					,wSPIOURefNo=ot.wSPIOURefNo
					,wCustCName=ot.wCustCName
					,wBPlayType=ot.wBPlayType
					,wStatus=ot.wStatus
					,wStatusSMS=ot.wStatusSMS
					,wCurrCode=otd.wCurrCode
					,wStartDate=ot.wStartDate
					,wEndDate=ot.wEndDate
					,wLastSeqNo=ot.wLastSeqNo
					,wUpdBy=ot.wUpdBy
					,wUpdDt=ot.wUpdDt
					,wCountryCode=ot.wCountryCode
					,wLocalFxRateDiff=ot.wLocalFxRateDiff
					          
					,wCustomerRID = otd.wCustomerRID
					,wAgentCodeIn = otd.wAgentCodeIn
					,wCapital = otd.wCapital 
					,wRolling = otd.wRolling 
					,wWinLoss = otd.wWinLoss
					,wCustExtID = otd.wCustExtId
					,wCustExtName = otd.wCustExtName
					,wCompCommRate = otd.wCommRate
					,wCompDrinkRate = otd.wDrinkRate
					,wCompDiscountRebateRate = otd.wCompDiscountRebateRate
					,wCapLimit = otd.wCapLimit
					,wGuarantor = otd.wGuarantor
					,wExchangeStatus = otd.wExchangeStatus
					,wCapLimitAmt = otd.wCapLimitAmt
					,wForeignType = otd.wForeignType
					,wForeignCommRate = otd.wForeignCommRate
					,wIsSecretPlay = otd.wIsSecretPlay
					,wIsMaxIOU = otd.wIsMaxIOU
					,wStoreLocal = otd.wStoreLocal
					,wLocalFxRate = otd.wLocalFxRate
					,wMaxIOUHoldAmt = otd.wMaxIOUHoldAmt
					,wIsStoreLocal = otd.wIsStoreLocal
					,wTelbSessionID =otd.wTelbSessionID
					,wTelebetRid =otd.wTelebetRid
					,wTelebetSessionID =otd.wTelebetSessionID
					,wExchangeCurrCode = otd.wExchangeCurrCode
					,wIOURtnDigit = otd.wIOURtnDigit
					,wRollSource = otd.wRollSource
					,wIsDiffRate = otd.wIsDiffRate
					,wRateType = otd.wRateType
					,wSourceCurrCode = otd.wSourceCurrCode
					,wRewardCommRate = otd.wRewardCommRate
					,wGuid = ot.wGuid
				FROM
            		eBPlayTran ot
				INNER JOIN
            		#sBPlayTranDtl otd ON ot.rowID = otd.wBPlayTranRID
				WHERE
					ot.wCurrCode != otd.wCurrCode OR             
        			ot.wCustomerRID != otd.wCustomerRID OR
					ot.wAgentCodeIn != otd.wAgentCodeIn OR
              		ot.wCapital != otd.wCapital OR
					ot.wRolling != otd.wRolling OR
					ot.wWinLoss != otd.wWinLoss OR
					ot.wCustExtID != otd.wCustExtID OR
					ot.wCompCommRate != otd.wCommRate OR
					ot.wCompDrinkRate != otd.wDrinkRate OR
					ot.wCompDiscountRebateRate != otd.wCompDiscountRebateRate OR
					isnull(ot.wCapLimit,'N') != otd.wCapLimit OR
					isnull(ot.wGuarantor,'') != otd.wGuarantor OR
					isnull(ot.wExchangeStatus,'') != otd.wExchangeStatus OR
					isnull(ot.wCapLimitAmt,0) != otd.wCapLimitAmt OR
					isnull(ot.wForeignType,'N') != otd.wForeignType OR
					isnull(ot.wForeignCommRate, 0) != otd.wForeignCommRate OR
					isnull(ot.wIsSecretPlay,'N') != otd.wIsSecretPlay OR
					isnull(ot.wIsMaxIOU,'N') != otd.wIsMaxIOU OR
					isnull(ot.wStoreLocal,0) != otd.wStoreLocal OR
					isnull(ot.wLocalFxRate,0) != otd.wLocalFxRate OR
					isnull(ot.wMaxIOUHoldAmt,0) != otd.wMaxIOUHoldAmt OR
					isnull(ot.wIsStoreLocal,'N') != otd.wIsStoreLocal OR
					ISNULL(ot.wExchangeCurrCode,'HKD') != otd.wExchangeCurrCode OR
					ISNULL(ot.wIOURtnDigit, '-2') != otd.wIOURtnDigit OR
					ISNULL(ot.wRollSource,'') != otd.wRollSource OR
					ISNULL(ot.wIsDiffRate, 'N') != otd.wIsDiffRate OR
					ISNULL(ot.wRateType, 'D') != otd.wRateType OR
					ISNULL(ot.wSourceCurrCode, 'HKD') != otd.wSourceCurrCode OR
					ot.wRewardCommRate != otd.wRewardCommRate
				FOR XML RAW('Record'), ROOT('DataSet'))

				IF	ISNULL(@sXMLStr,'') != ''
				BEGIN
					--------------------EXEC INSERT BPlayTran --------------------------
					EXEC spa.SetBPlayTran @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;
					
					IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE BPlayTran ERROR', 16, 1);
					END
				END        
				
				-- 修改BPlayTranDtl
				SET @sXMLStr = ''
				
				SET @sXMLStr = (SELECT
					RowID =  otd.RowID,             
					wBPlayTranRID = tmp.wBPlayTranRID, 
					wSeqNo = tmp.wSeqNo, 
					wCompNo = tmp.wCompNo, 
					wCageCodeIn = tmp.wCageCodeIn, 
					wCurDateTime = tmp.wCurDateTime, 
					wDate = tmp.wDate, 
					wShift = tmp.wShift, 
					wGunterID = tmp.wGunterID,
					wPeriodCodeIn = tmp.wPeriodCodeIn, 
					wGameSite = tmp.wGameSite, 
					wGameSiteTax = tmp.wGameSiteTax, 
					wAgentCodeIn = tmp.wAgentCodeIn, 
					--wIntroducer = tmp.wIntroducer, 
					wRollTranNo = tmp.wRollTranNo, 
					--wMutiplyPercentage = tmp.wMutiplyPercentage, 
					wCommType = tmp.wCommType, 
               
					wTableName = tmp.wTableName, 
					wPlayType = tmp.wPlayType, 
					wRemark = ISNULL(tmp.wRemark,''), 
					wStatusPlace = tmp.wStatusPlace, 
					wStatusBPlay = tmp.wStatusBPlay, 
					wStatusSMS = tmp.wStatusSMS, 
					wCapital = tmp.wCapital, 
					wCapitalTemp = tmp.wCapitalTemp,
					wCapitalTempSMS = tmp.wCapitalTempSMS,
					wCapitalCurrCode = tmp.wCapitalCurrCode, 
              
					wCustAmount = tmp.wCustAmount, 
					wCustCurrCode = tmp.wCustCurrCode, 
               
					wSettleCurrCode=tmp.wSettleCurrCode,
					wAmount = tmp.wAmount, 
					wRolling = tmp.wRolling, 
					wWinLoss = tmp.wWinLoss, 
					wUpdBy = tmp.wUpdBy, 
					wUpdDt = tmp.wUpdDt,
					wStartBy = tmp.wStartBy,
					wEndBy = tmp.wEndBy,
					wSendAgentSMS = tmp.wSendAgentSMS,
					wOpenBalance = tmp.wOpenBalance,
					wOpenBalanceRemark = tmp.wOpenBalanceRemark,
					wGunterLogin = tmp.wGunterLogin, 
					wGunterPassword = tmp.wGunterPassword, 
					wExternalAgentCodeName = tmp.wExternalAgentCodeName, 
					wFollowStaff = tmp.wFollowStaff, 
           
					wCapitalTempRemark = tmp.wCapitalTempRemark,
               
					wOnTableCapitalAmt = tmp.wOnTableCapitalAmt,
					wCapitalType = tmp.wCapitalType,
					wExpense = tmp.wExpense,
					wCashOut = tmp.wCashOut,
					wCommRate = tmp.wCommRate,
					wDrinkRate = tmp.wDrinkRate, 
					wAirTicketRebate = tmp.wAirTicketRebate,
					wDiscountRebateRate = tmp.wDiscountRebateRate,
					wCreditDay = tmp.wCreditDay,

					wCapitalFxRate = tmp.wCapitalFxRate, 
					wCapitalFxRateDiv = tmp.wCapitalFxRateDiv,
					wCustFxRate = tmp.wCustFxRate,  
					wCustFxRateDiv = tmp.wCustFxRateDiv,

					wCustToCompFxRate = tmp.wCustFxRate, 
					wCustToCompFxRateDiv = tmp.wCustFxRateDiv,
					wCapitalToCompFxRate = tmp.wCapitalFxRate,
					wCapitalToCompFxRateDiv = tmp.wCapitalFxRateDiv,

					wCustType = tmp.wCustType,
					wChipCode = tmp.wChipCode,
					wTableCheckOutAmt = tmp.wTableCheckOutAmt,
					wAuthBy = tmp.wAuthBy,
					wAgentPaySettle = otd.wAgentPaySettle,
					wRollAmount = tmp.wRollAmount
				FROM 
            		eBPlayTranDtl otd
				INNER JOIN
    	    		#sBPlayTranDtl tmp ON otd.RowID = tmp.RowID
				FOR XML RAW('Record'), ROOT('DataSet'))
			
				IF	ISNULL(@sXMLStr,'') != ''
				BEGIN
					--------------------EXEC INSERT BPlayTranDtl --------------------------
					EXEC spa.SetBPlayTranDtl @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;
					
					IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE BPlayTranDtl ERROR', 16, 1);
					END
				END  
				
				      
			END          

		-- END eBPlayTran, suppose only 1 row data for each call ---------------------------------------------




		-- ADMIN Mode -----------------------------------------------------------------------------------------------
			SET @sXMLStr = ''
				
				SET @sXMLStr = (SELECT
				RowID = otd.RowID
				
				,otd.wBPlayTranRID
				,otd.wSeqNo
				,otd.wCompNo
				,otd.wCageCodeIn
				,otd.wCurDateTime
				,otd.wDate
				,otd.wShift
				,otd.wGunterID
				,otd.wPeriodCodeIn
				,otd.wGameSite
				,otd.wGameSiteTax
				,otd.wAgentCodeIn
				,otd.wRollTranNo
				,otd.wTableName
				,otd.wPlayType
				,otd.wRemark
				,otd.wStatusPlace
				,otd.wStatusBPlay
				,otd.wStatusSMS
				,otd.wCapitalType
				,otd.wCapital
				,otd.wCapitalTemp
				,otd.wCapitalTempSMS
				,otd.wCustAmount				
				,otd.wRolling
				,otd.wWinLoss
				,otd.wSendAgentSMS
				,otd.wOpenBalance
				,otd.wOpenBalanceRemark
				,otd.wStartBy
				,otd.wEndBy
				,otd.wUpdBy
				,otd.wUpdDt
				,otd.wGunterLogin
				,otd.wGunterPassword
				,otd.wExternalAgentCodeName
				,otd.wFollowStaff
				,otd.wCapitalTempRemark
				,otd.wMainDailySeqNo
				,otd.wOnTableCapitalAmt
				,otd.wExpense
				,otd.wCashOut
				,wCustType = tmp.wCustType
				,otd.wTableCheckOutAmt
				,otd.wAgentPaySettle
				,otd.wChipCode
				,otd.wAuthBy	
				,otd.wRollAmount			
				 
				,wSettleCurrCode = tmp.wSettleCurrCode
				,wCapitalCurrCode = tmp.wCapitalCurrCode
				,wCapitalFxRate = tmp.wCapitalFxRate
				,wCapitalFxRateDiv = tmp.wCapitalFxRateDiv
				,wCapitalToCompFxRate = tmp.wCapitalToCompFxRate 
				,wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv
        		,wCustCurrCode = tmp.wCustCurrCode
				,wCustFxRate = tmp.wCustFxRate
				,wCustFxRateDiv = tmp.wCustFxRateDiv
				,wCustToCompFxRate = tmp.wCustToCompFxRate 
				,wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv
				,wAmount = dbo.fnZeroThanOneElseValue(otd.wCapital) * dbo.fnZeroThanOneElseValue(tmp.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(tmp.wCapitalFxRateDiv)
				,wCommType = tmp.wCommType
				,wCommRate = tmp.wCommRate
				,wDrinkRate = tmp.wDrinkRate
				,wCreditDay = tmp.wCreditDay
				,wDiscountRebateRate = tmp.wDiscountRebateRate
				,wAirTicketRebate = tmp.wAirTicketRebate			
			FROM
          		eBPlayTranDtl otd
			INNER JOIN
           		#sBPlayTranDtl tmp ON otd.wBPlayTranRID = tmp.wBPlayTranRID
			WHERE
           		tmp.wIsAdminMode = 'Y'
			AND
        		otd.RowID != tmp.RowID
			FOR XML RAW('Record'), ROOT('DataSet'))            
			
			IF	ISNULL(@sXMLStr,'') != ''
			BEGIN 				        
				--------------------EXEC INSERT BPlayTranDtl --------------------------
				EXEC spa.SetBPlayTranDtl @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE BPlayTranDtl ERROR', 16, 1);
				END
			END  

			
        -- END ADMIN Mode -------------------------------------------------------------------------------------------



		-- UPDATE HEADER --------------------------------------------------------------------------------------------
			SET @sXMLStr = ''
		
			SELECT 
				TOP 1
				@sBPlayTranSPIOURefNo = iou.wSPIOURefNo 
			FROM 
				dbo.eRollTranDtl rtd
			INNER JOIN
				#sBPlayTranDtl tmp ON rtd.wTranNo = tmp.wRollTranNo
		    INNER JOIN dbo.eRollTranDtlIOU rtdi ON rtd.RowID = rtdi.wReferRID
			INNER JOIN
				eIOUTran iou WITH (NOLOCK) ON rtdi.wIOURefNo = iou.wRefNo
			WHERE 
				rtd.wSetType = 'KEY'
			AND 
				RIGHT(iou.wTranType,1) = 'O' AND ISNULL(iou.wSPIOURefNo, '') != ''

			IF ISNULL(@sBPlayTranSPIOURefNo, '') = '' BEGIN
				SELECT @sBPlayTranSPIOURefNo = wSPIOURefNo FROM #sBPlayTranDtl;
			END
		
			;WITH cteBPlayTranSeqNo AS (
				SELECT
    				wBPlayTranRID,
					wLastSeqNo = COUNT(wSeqNo)
				FROM
    				eBPlayTranDtl
	    		WHERE
    				wStatusBPlay != '9' AND wBPlayTranRID = @sBPlayTranRID
				GROUP BY
    				wBPlayTranRID
			),
			cteUpdateHeader AS (
				SELECT
					otd.wBPlayTranRID, ls.wLastSeqNo,
					-- 最後一場的本金
					wCapital = CAST(SUM(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wCapital ELSE 0 END * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
					wRolling = CAST(SUM(wRolling * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
					wWinLoss = CAST(SUM(wWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
					wLastStatusBPlay = MAX(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wStatusBPlay ELSE '' END),
					wLastStatusPlace = MAX(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wStatusPlace ELSE '' END)
				FROM
					eBPlayTranDtl otd
				LEFT JOIN
            		cteBPlayTranSeqNo ls ON otd.wBPlayTranRID = ls.wBPlayTranRID
				WHERE
					otd.wBPlayTranRID = @sBPlayTranRID
				AND
					otd.wStatusBPlay NOT IN ('9')
				GROUP BY
					otd.wBPlayTranRID, ls.wLastSeqNo
			)


			SELECT @sXMLStr = (SELECT 
				ot.RowID
				,ot.wCompNo
				,ot.wCageCodeIn
				,ot.wCurDateTime
				,ot.wDate
				,ot.wShift
				,ot.wPeriodCodeIn
				,ot.wRefNo
				,ot.wAgentCodeIn
				,ot.wCustomerRID
				,ot.wCustCName
				,ot.wBPlayType
				,ot.wStatusSMS
				,ot.wCurrCode
				,ot.wStartDate
				,ot.wEndDate
				,ot.wUpdBy
				,ot.wUpdDt
				,ot.wCountryCode
				,ot.wCustExtID
				,ot.wCustExtName
				,ot.wCapLimit
				,ot.wGuarantor
				,ot.wExchangeStatus
				,ot.wCapLimitAmt
				,ot.wForeignType
				,ot.wForeignCommRate
				,ot.wIsSecretPlay
				,ot.wIsMaxIOU
				,ot.wStoreLocal
				,ot.wLocalFxRate
				,ot.wLocalFxRateDiff
				,ot.wMaxIOUHoldAmt
				,ot.wIsStoreLocal
				,ot.wTelbSessionID
				,ot.wTelebetRid
				,ot.wTelebetSessionID
				,ot.wCompCommRate
				,ot.wCompDrinkRate 
				,ot.wCompDiscountRebateRate
				
				,wCapital = ISNULL(otd.wCapital, 0)
				,wRolling = ISNULL(otd.wRolling, 0)
				,wWinLoss = ISNULL(otd.wWinLoss, 0)
				,wSPIOURefNo = ISNULL(@sBPlayTranSPIOURefNo, '')
				,wStatus = CASE 
							WHEN wLastStatusBPlay = '1' OR (wLastStatusBPlay ='6' AND wLastStatusPlace='2') OR wLastStatusBPlay = '9' THEN '1' 
							WHEN wLastStatusBPlay BETWEEN 2 AND 5 OR (wLastStatusBPlay ='6' AND wLastStatusPlace='1') THEN '2'
							WHEN wLastStatusBPlay = '10' THEN '3'
							WHEN wLastStatusBPlay = '11' THEN '4' 
							ELSE '1' END				
				,wLastSeqNo = ISNULL(otd.wLastSeqNo, 0)
				,ot.wExchangeCurrCode
				,ot.wIOURtnDigit
				,ot.wRollSource
				,ot.wIsDiffRate
				,ot.wRateType
				,ot.wSourceCurrCode
				,ot.wRewardCommRate
				,ot.wGuid
			FROM
				eBPlayTran ot
			LEFT JOIN
				cteUpdateHeader otd ON ot.RowID = otd.wBPlayTranRID
			WHERE
				ot.RowID = @sBPlayTranRID
			FOR XML RAW('Record'), ROOT('DataSet'))
            			
			IF	ISNULL(@sXMLStr,'') != ''
			BEGIN
				--------------------EXEC INSERT BPlayTran --------------------------
				EXEC spa.SetBPlayTran @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

				IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE BPlayTran ERROR', 16, 1);
				END

			END 

		-- END UPDATE HEADER ----------------------------------------------------------------------------------------



		-- Update eBPlayTranDtlInOut ----------------------------------------------------------------------------------------

			SELECT @sXMLStr = (SELECT 
			RowID
			,wBPlayTranDtlRID = @sBPlayTranDtlRID
			,wCurDateTime
			,wInOutType
			,wAmount
			,wCustFxRate
			,wCustFxRateDiv
			,wCustToCompFxRate
			,wCustToCompFxRateDiv
			,wRemark
			,wUpdBy = @sUpdBy
			,wUpdDt = @sNow
			,wCustomerRID
			,wCustExtID
			,wCustExtName
			,wRefNo = @sBPlayTranRefNo
			,wCustName
			,wCustToBPlaySiteFxRate
			,wCustToBPlaySiteFxRateDiv
			,wExpType	
			,RecordState		
			FROM	#sBPlayTranDtlInOut
			FOR XML RAW('Record'), ROOT('DataSet'))

			--------------------EXEC INSERT BPlayTranDtlInOut --------------------------
			EXEC spa.SetBPlayTranDtlInOut @sXMLStr, @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

			IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE BPlayTranDtlInOut ERROR', 16, 1);
			END

		-- End eBPlayTranDtlInOut ----------------------------------------------------------------------------------------

  
        
		-- eBPlayTranComp & Admin Mode ----------------------------------------------------------------------------
		IF (@sBPlayTranDtlSeqNo <= 1 OR @sDtlIsAdminMode = 'Y') BEGIN

			-- Check Ratio if diff then update eRollTran and Recal
			DECLARE @pOrgRatio int, @pNewRatio int

			SELECT @pOrgRatio = wRatio + wShareRatio 
			FROM eBPlayTranAgent 
			WHERE wBPlayTranRID = @sBPlayTranRID
			AND wAgentCodeIn = (SELECT wAgentCodeIn FROM #sBPlayTranDtl)			

			-- Add Checking before delete eBPlayTranAgent

			----------------------------------------------------------

			UPDATE #sBPlayTranAgent SET wBPlayTranRID = @sBPlayTranRID

			SET @sXMLStr = (SELECT 
			RowID
			,wBPlayTranRID
			,wAgentCodeIn
			,wParticipantName
			,wParticipantType
			,wRatio
			,wCommRate
			,wUpdBy = @sUpdBy
			,wUpdDt = @sNow
			,wShareRatio 
			,RecordState
			FROM	#sBPlayTranAgent
			FOR XML RAW('Record'), ROOT('DataSet'))


			--------------------EXEC INSERT BPlayTranAgent --------------------------
			EXEC spa.SetBPlayTranAgent @sXMLStr, @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

			IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE BPlayTranAgent ERROR', 16, 1);
			END

			----------------------------------------------------------

			SELECT @pNewRatio = wRatio + wShareRatio 
			FROM eBPlayTranAgent 
			WHERE wBPlayTranRID = @sBPlayTranRID
			AND wAgentCodeIn = (SELECT wAgentCodeIn FROM #sBPlayTranDtl)

			IF	(@pOrgRatio != @pNewRatio) BEGIN
				IF (SELECT COUNT(*) FROM eRollTranDtlBPlay WHERE wBPlayTranRefNo = @sBPlayTranRefNo) > 0 BEGIN
								
				SET @sXMLStr = ''
				SET @sXMLStr = (SELECT 			
				RowID
				,wCompNo
				,wCageCodeIn
				,wTranNo
				,wDate
				,wShift
				,wInDateTime
				,wOutDateTime
				,wCounter
				,wRollCount
				,wChipCode
				,wAgentCodeIn
				,wCurrCode
				,wCardCode
				,wRolling
				,wRollingKey
				,wCustWinLoss
				,wStatus
				,wStatus_Place
				,wStatus_SMS
				,wPeriodCodeIn
				,wUpdBy
				,wUpdDt
				,wAgentStaffName
				,wSettleInstantTranNo
				,wIsOperateTran
				,wIsGrpFirst
				,wIsCageFirst
				,wFxRate
				,wIsPotentialAgent
				,wPotentialFollowUpBy
				,wPotentialFollowUpDt
				,wTableType
				,wRefNoOperate
				,wRefNoForeign
				,wRefNoBPlay
				,wShowType = CASE WHEN @pNewRatio = 0 THEN 'BX' ELSE 'B' END
				,wTelbSessionID
				,wCustType
				,wPlayType
				,wTableCheckOutAmt
				,wTips
				,wWinLoss
				,wGuid
				,wIsSkipNation
				,wSettleCurrCode
				FROM dbo.eRollTran rt
				WHERE wTranNo IN (SELECT wTranNo FROM eRollTranDtlBPlay WHERE wBPlayTranRefNo = @sBPlayTranRefNo)
				FOR XML RAW('Record'), ROOT('DataSet'))

				--------------------EXEC INSERT RollTran --------------------------
				IF	ISNULL(@sXMLStr,'') != ''
				BEGIN               
					EXEC spa.SetRollTran @sXMLStr,'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;
					
					IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE RollTran ERROR', 16, 1);
					END
				END
				----------------------------------------------------------
				
				--ReCal
				DECLARE @pFRollDateTime	AS DATETIME,
				@pRtdCompNo		AS INT,
				@pwAgentCodeIn AS VARCHAR(14)

				SELECT 
					@pFRollDateTime = wRollDateTime,
					@pRtdCompNo		= wCompNo,
					@pwAgentCodeIn	= wAgentCodeIn
				FROM
					dbo.eRollTranDtl rtd
				WHERE 
					wTranNo IN (SELECT wTranNo FROM eRollTranDtlBPlay WHERE wBPlayTranRefNo = @sBPlayTranRefNo)
				and
					wSeqNo = '1'

				--Insert [util].[spzRecalRollTranDailyAndMonthlyBal] resultSet for prevent SetPlay return wrong result set.
				CREATE TABLE #TmpResult (
					RowID BIGINT
					,wCompNo INT
					,wCageCodeIn VARCHAR(14)
					,wTranNo VARCHAR(14)
					,wSeqNo INT
					,wDate DATE
					,wShift CHAR(1)
					,wPeriodCodeIn VARCHAR(14)
					,wRollDateTime DATETIME2
					,wCashType VARCHAR(5)
					,wRolling NUMERIC(18,4)
					,wDailyBal NUMERIC(18,4)
					,wMthBal NUMERIC(18,4)
					,wRemark NVARCHAR(100)
					,wSetType VARCHAR(5)
					,wUpdBy BIGINT
					,wUpdDt DATETIME2
					,wPrtPage INT
					,wPrtRow INT
					,wRollTranBal NUMERIC(18,4)
					,wIOURefNo VARCHAR(50)
					,wSettleInstantTranNo VARCHAR(20)
					,wYear VARCHAR(4)
					,wMonth VARCHAR(2)
					,wAgentCodeIn VARCHAR(14)
					,wCageDailyBal NUMERIC(18,4)
					,wCageMthBal NUMERIC(18,4)
					,wCurrCode VARCHAR(3)
					,wFxRate NUMERIC(12,6)
					,wIsMthInterestRoll CHAR(1)
					,wIsLocalCapital CHAR(1)
					,wAuthBy BIGINT
					,wFxRateChip NUMERIC(12,6)
					,wRollingHKD NUMERIC(18,4)
					,wTelbSessionID VARCHAR(35)
					,wRollSource VARCHAR(10)
					,RowID_R NUMERIC(18,4) 		 	
					,wDailyBal_R NUMERIC(18,4)		
					,wMthBal_R NUMERIC(18,4) 		
					,wCageDailyBal_R NUMERIC(18,4)	
					,wCageMthBal_R NUMERIC(18,4)	
				)

				INSERT INTO #TmpResult
				exec [util].[spzRecalRollTranDailyAndMonthlyBal] @pFRollDateTime, @pRtdCompNo, @pwAgentCodeIn , 1

				END
			END 
		END       
	
  
		--End eBPlayTranComp & Admin Mode ----------------------------------------------------------------------------          


		-- Create BPlay SettleItemSet Start --
		IF (SELECT COUNT(*) FROM #sBPlayTranDtl sbptd WHERE wCapitalType IN ('S', 'M') AND sbptd.wIsDiffRate = 'Y') > 0 BEGIN
			DECLARE
				@cCompNo INT,
				@cCageCodeIn VARCHAR(14),
				@cAgentCodeIn varchar(14),
				@cPlayType VARCHAR(10),
				@cCapitalType VARCHAR(15),
				@cCurrCode VARCHAR(3),
				@cChipCode VARCHAR(10),
				@cCustType CHAR(1),
				@cRatio NUMERIC(18,4),
				@cCommRate NUMERIC(18,4),
				@cDrinkRate NUMERIC(18,4),
				@cUpdBy BIGINT,
				@cUpdDt DATETIME2;

			SELECT 
				TOP 1
				@cCompNo = wCompNo,  
				@cCageCodeIn = wCageCodeIn,
				@cAgentCodeIn = wAgentCodeIn,
				@cPlayType = wPlayType,
				@cCapitalType = wCapitalType,
				@cCurrCode = wCurrCode,
				@cChipCode = wChipCode,
				@cCustType = wCustType,
				@cCommRate = wCommRate,
				@cDrinkRate = wDrinkRate,
				@cUpdBy = wUpdBy,
				@cUpdDt = wUpdDt
			FROM #sBPlayTranDtl

			IF (SELECT COUNT(RowID) FROM #sBPlayTranAgent) > 0 BEGIN
				SELECT 
					TOP 1 
					@cRatio = sbpta.wRatio 
				FROM #sBPlayTranAgent sbpta
				WHERE sbpta.wAgentCodeIn = @cAgentCodeIn
			END
			ELSE
			BEGIN
				SELECT 
					TOP 1 
					@cRatio = ebpta.wRatio 
				FROM dbo.eBPlayTranAgent ebpta
				INNER JOIN #sBPlayTranDtl sbptd
					ON sbptd.wBPlayTranRID = ebpta.wBPlayTranRID
				WHERE ebpta.wAgentCodeIn = @cAgentCodeIn
			END
			

			EXEC spa.BPlaySettleItemSetCreate 
				@cCompNo, 
				@cCageCodeIn,
				@cAgentCodeIn, 
				@cPlayType, 
				@cCapitalType, 
				@cCurrCode,
				@cChipCode,
				@cCustType,
				@cRatio,
				@cCommRate,
				@cDrinkRate,
				@cUpdBy,
				@cUpdDt,
				@pErrCode OUTPUT,
				@pErrMsg OUTPUT
			
			IF @pErrCode > 0 BEGIN
				RAISERROR ('INSERT BPlaySettleItemSet ERROR', 16, 1);
			END
		END
		

		-- End --

		
		-- Return RowID affected
		SELECT
	        RowID = RowID,
			BPlayRefNo = wRefNo
	    FROM
	        #sBPlayTranDtl
	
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
	
	    EXEC sp_xml_removedocument @sDocHandle_BPlayTranDtl
		EXEC sp_xml_removedocument @sDocHandle_BPlayTranAgentLst
		EXEC sp_xml_removedocument @sDocHandle_BPlayTranDtlInOut


		if object_id('tempdb..#sHoldCapital') is not null
			drop table #sHoldCapital
		if object_id('tempdb..#sBPlayTranDtl') is not null
			drop table #sBPlayTranDtl
		if object_id('tempdb..#sBPlayTranAgent') is not null
			drop table #sBPlayTranAgent
		if object_id('tempdb..#sBPlayTranDtlInOut') is not null
			drop table #sBPlayTranDtlInOut		


	END






GO
