SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[TelebetCustWalletInOut] (
	/*
		exec [spa].[TelebetCustWalletInOut] 3, 'AGENT_EDIT', '1000048634', 'AA0910-0010', 'CNY', 20000, 0, ''

	*/
	@pTranNo BIGINT,
	@pActionType VARCHAR(30), -- AGENT_EDIT
	@pAgentCodeIn VARCHAR(14),
	@pTelbCustomerID VARCHAR(30),
	@pCurrCode VARCHAR(3),
	@pAmount NUMERIC(18, 4),
	@pRtnCode VARCHAR(4) OUTPUT,
	@pMessage NVARCHAR(500) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	
	DECLARE @sRollTranRid BIGINT
	DECLARE @sCustomerRid BIGINT
	DECLARE @sCustomerName NVARCHAR(30)
	DECLARE @sAgentCodeIn varchar(14)
	DECLARE @sAgentCode NVARCHAR(30)
	
	DECLARE @sCheckSuccess CHAR(1)
	DECLARE @vLogInfo VARCHAR(300)
	DECLARE @sCurDateTime datetime2(7)

	DECLARE
		@sTestTransferCentre CHAR(1)			= 'N',
		@sTestTransferCentreError CHAR(1)		= 'N',
		@sBeginTranCount INT					= 0,
		@sXMLStr NVARCHAR(MAX)					= '',
		@sXMLStrLog NVARCHAR(MAX)				= '',
		@sGuid varchar(30)						= dbo.fnGetGuid(95, 'TCW')

	DECLARE
		@sRowID						BIGINT,
		@sRecCount					INT = 0,
	    @sRuningIndex				INT = 1
	---------------------------------------------------------------------------------------------------------
	SET @vLogInfo = CONCAT (
			'&pTranNo=', @pTranNo,
			'&pActionType=', @pActionType,
			'&pAgentCodeIn=', @pAgentCodeIn,
			'&pTelbCustomerID=', @pTelbCustomerID,
			'&pCurrCode=', @pCurrCode,
			'&pAmount=', @pAmount		
			);
	SET @sCheckSuccess = 'Y'
	--/*
	---------------------------------------------------------------------------------------------------------
	--Check tranNo does not exist. 
	DECLARE @sTranNoCnt INT

	SELECT @sTranNoCnt = COUNT(*)
	FROM dbo.eTelebetFundTran etft
	WHERE etft.wType = 'CUST_WALLET'
		AND etft.wActionType = @pActionType
		AND etft.wTranNo = @pTranNo

	IF (@sTranNoCnt = 1)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '7013'
		SET @pMessage = 'Transaction has been done successfully already.'

		PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	---------------------------------------------------------------------------------------------------------
	--Check Amount must less than 0.
	--IF (@pAmount >= 0)
	--BEGIN
	--	SET @sCheckSuccess = 'N'
	--	SET @pRtnCode = '4003'
	--	SET @pMessage = 'Invalid Cash Amount'

	--	PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
	--	PRINT 'Message: ' + @pMessage

	--	GOTO SPReturn;
	--END

	---------------------------------------------------------------------------------------------------------
	--Check customer status.
	DECLARE @sCustomerCnt INT

	SELECT @sCustomerCnt = count(*) 
	FROM dbo.mCustomer mc
	WHERE mc.wAgentCodeIn = @pAgentCodeIn
		AND mc.wTelbCustomerID = @pTelbCustomerID
		AND mc.wStatus = 'A'

	IF (@sCustomerCnt = 0)
	BEGIN
		--Customer not exist
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '5004'
		SET @pMessage = 'ERR_ACCOUNT_NOT_FOUND'

		PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	IF (@sCustomerCnt > 1)
	BEGIN
		--Multi customer existing
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '5009'
		SET @pMessage = 'Multi customer existing.'

		PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	IF (@sCustomerCnt = 1)
	BEGIN
		SELECT 
			@sCustomerRid = mc.RowID,
			@sCustomerName = mc.wCustCName
		FROM dbo.mCustomer mc
		WHERE mc.wAgentCodeIn = @pAgentCodeIn
			AND mc.wTelbCustomerID = @pTelbCustomerID
			AND mc.wStatus = 'A'
	END
	---------------------------------------------------------------------------------------------------------
	CREATE TABLE #tempCustChipBal (
		wRowNum				INT,
	    wCustomerRID		BIGINT,
    	wCompNo				VARCHAR(50),
        wTelBChip			NUMERIC(18, 4),
        wCurrCode			VARCHAR(3),
        wAgentCodeIn		VARCHAR(14),
        wChip_Store			NUMERIC(18, 4),
        wChip_Win			NUMERIC(18, 4)       
    )
	
	---------------------------------------------------------------------------------------------------------
	SET @sCurDateTime = dbo.fnUTC8Now();
	SET @sAgentCodeIn = @pAgentCodeIn

	SELECT @sAgentCode = ma.wAgentCode 
	FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @sAgentCodeIn

	---------------------------------------------------------------------------------------------------------
	--Insert / update
	IF (
			@sCustomerCnt = 1
			AND @sCheckSuccess = 'Y'
			)
	BEGIN

		BEGIN TRAN t1

		INSERT INTO dbo.eTelebetFundTran
		(
		    wType,
		    wActionType,
		    wCurDateTime,
		    wCustomerRid,
		    wCurrCode,
		    wAmount,
		    wTotSetAmt,
		    wCompanyCode,
		    wSessionID,
		    wTranNo,
		    wRemark,
		    wUpdDt,
			wTelbBPlayRatio
		)
		VALUES
		(
		    'CUST_WALLET', -- wType - varchar
		    @pActionType, -- wActionType - varchar
		    @sCurDateTime, -- wCurDateTime - datetime2
		    @sCustomerRid, -- wCustomerRid - bigint
		    @pCurrCode, -- wCurrCode - varchar
		    @pAmount, -- wAmount - numeric
		    @pAmount, -- wTotSetAmt - numeric
		    '', -- wCompanyCode - varchar
		    NULL, -- wSessionID - bigint
		    @pTranNo, -- wTranNo - bigint
		    @sGuid, -- wRemark - nvarchar
		    @sCurDateTime, -- wUpdDt - datetime2
			0
		)

		INSERT INTO #tempCustChipBal
		        ( wRowNum,
				  wCustomerRID ,
		          wCompNo ,
		          wTelBChip ,
		          wCurrCode ,
		          wAgentCodeIn ,
		          wChip_Store ,
		          wChip_Win
		        )
		SELECT ROW_NUMBER() OVER(ORDER BY wCustomerRID),
			   mcb.wCustomerRID ,
               mcb.wCompNo ,
               mcb.wTelBChip ,
               mcb.wCurrCode ,
               mcb.wAgentCodeIn ,
               mcb.wChip_Store ,
               mcb.wChip_Win
		FROM dbo.mCustomerBal mcb
		WHERE mcb.wCustomerRID = @sCustomerRid
			AND mcb.wAgentCodeIn = @sAgentCodeIn
			AND mcb.wChip_Win > 0
		


		SELECT @sRecCount = COUNT(1) FROM #tempCustChipBal;
		WHILE @sRuningIndex <= @sRecCount 
		BEGIN
			DECLARE @sCurCompNo			INT,
					@sCurCurrCode		VARCHAR(3),
					@sCurCashChip		NUMERIC(18, 4),
					@sCurCageCodeIn		VARCHAR(14),
					@sCurDate			DATE,
					@sCurShift			VARCHAR(1),
					@sCurPeriodCodeIn	VARCHAR(14)

			SELECT 
				@sCurCompNo = wCompNo,
				@sCurCurrCode = wCurrCode,
				@sCurCashChip = wChip_Win
			FROM #tempCustChipBal
			WHERE wRowNum = @sRuningIndex

			SELECT TOP 1 
				@sCurCageCodeIn = mc.wCageCodeIn 
			FROM dbo.mCage mc 
			WHERE mc.wCompNo = @sCurCompNo

			SELECT TOP 1 
				@sCurDate = ecs.wDate,
				@sCurShift = ecs.wShift
			FROM dbo.eCompShift ecs
			WHERE ecs.wCompNo = @sCurCompNo
			AND ecs.wComplete = 0
			ORDER BY ecs.wDate

			SELECT TOP 1 
				@sCurPeriodCodeIn = msp.wPeriodCodeIn
			FROM dbo.mSettlePeriod msp
			WHERE msp.wCompNo = @sCurCompNo
				AND @sCurDate BETWEEN msp.wStartDate AND msp.wEndDate


			--Insert CustomerChipTran ---------------------------------------
			SELECT @sXMLStr = (
			SELECT 0 AS RowID, @sCurCompNo AS wCompNo, @sCurCageCodeIn AS wCageCodeIn, @sCurDate AS wDate, @sCurShift AS wShift, 
				dbo.fnUTC8Now() AS wOrgDate, 1 AS wCounter, 'CR' AS wTranType, @sAgentCodeIn AS wAgentCodeIn, '' AS wRefNo, 
				'HKD' AS wChipCode, @sCurCashChip AS wCashChip, 0 AS wNNChip, 'WIN' AS wStoreType, 'TB' AS wType, 
				'' AS wRemark, 'O' AS wStatus, @sCurPeriodCodeIn AS wPeriodCodeIn, @sGuid AS wGuid, 1000000000 AS wUpdBy, dbo.fnUTC8Now() AS wUpdDt, 
				'Y' AS wIsInternal, 'N' AS wIsInterest, 0 AS wAuthBy, @sCustomerRid AS wCustomerRid, 
				@sCurCurrCode AS wCurrCode, 1 AS wFxRate, 'N' AS  wIsTransfer
			FOR XML RAW('Record'), ROOT('DataSet')
			);

			EXEC spa.SetCustomerChipTran 
				@pXML = @sXMLStr, -- xml
				@pActionType = 'I', -- char(1)
				@pMainCompNo = 33, -- int
				@pNonceToken = '', -- varchar(64)
				@pRtnTable = 'N', -- char(1)
				@pRtnRowID = @sRowID OUTPUT, -- bigint
				@pErrCode = @pRtnCode OUTPUT, -- int
				@pErrMsg = @pMessage OUTPUT -- nvarchar(200)


			--Insert AgentChipTran ---------------------------------------
			SET @sXMLStr = '';
			
			SET @sXMLStr = (SELECT
				(
						SELECT wMainCompNo = 33,
							wCompNo = @sCurCompNo,
							wUpdBy = 1000000000,
							wAuthBy = 0,
							wDepositor = @sCustomerName,
							wCustomerRid = @sCustomerRid,
							wIDNo = '',
							wFuncCd = 'spa.SetTelebetCustWallet',
							wAgentCodeIn = @sAgentCodeIn
						FOR XML RAW('TransferModel'), TYPE
					),
				(
						SELECT RunData = 'Y',
							TranID = '1',
							DtlID = '1',
							wTranSeq = '1',
							RowID = 0,
							wAgentCodeIn = @sAgentCodeIn,
							wTransferTranType = 'FROM',
							wTransferType = 'CASH',
							wType = 'CASH',
							wCompNo = 0,
							wAmount = @sCurCashChip,
							wCurrCode = @sCurCurrCode,
							wFxRate = 1,
							wFxRateToHKD = 1,
							wRefNo = '',
							wRemark = N'存入' + CAST(CONVERT(REAL, @sCurCashChip / 10000) AS VARCHAR(50)) + N'萬',
							wSysRemark = N'客人 ' + @sCustomerName + N' 存入' + ' - ' + @sAgentCode  + CAST(CONVERT(REAL, @sCurCashChip / 10000) AS VARCHAR(50)) + N'萬 (存本地) '
						FOR XML RAW('TransferModelDtl'), TYPE
					),
				(
						SELECT RunData = 'Y',
							TranID = '1',
							DtlID = '2',
							wTranSeq = '2',
							RowID = 0,
							wAgentCodeIn = @sAgentCodeIn,
							wTransferTranType = 'TO',
							wTransferType = 'CHIP',
							wType = 'B',
							wCompNo = @sCurCompNo,
							wAmount = @sCurCashChip,
							wCurrCode = @sCurCurrCode,
							wFxRate = 1,
							wFxRateToHKD = 1,
							wRefNo = '',
							wRemark = N'存入' + CAST(CONVERT(REAL, @sCurCashChip / 10000) AS VARCHAR(50)) + N'萬',
							wSysRemark = N'客人 ' + @sCustomerName + N' 存入' + ' - ' + @sAgentCode  + CAST(CONVERT(REAL, @sCurCashChip / 10000) AS VARCHAR(50)) + N'萬 (存本地) '
						FOR XML RAW('TransferModelDtl'), TYPE
					),
				(
						SELECT DtlID = '2',
							wStoreType = 'STORE_C'
						FOR XML RAW('ChipTranDtl'),
							TYPE
					)
				FOR XML PATH('DataSet')
			)

			IF	(@sTestTransferCentre = 'Y')
			BEGIN
				SELECT N'本地存款', @sXMLStr
			END         

			SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'本地存款 Store',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

			exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'Y', @sGuid output, @pRtnCode output, @pMessage OUTPUT
						
			IF @pRtnCode > 0 BEGIN
				    
				IF	(@sTestTransferCentreError = 'Y')
				BEGIN
					SELECT N'Error 本地存款',@sXMLStr
				END 
				    
				RAISERROR (@pMessage, 16, 1);
			END 
			

			SET @sRuningIndex = @sRuningIndex + 1;
		END

		COMMIT TRAN t1

		---------------------------------------------------------------------------------------------------------
		SET @pRtnCode = '0001'
		SET @pMessage = 'Success'

		PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	---------------------------------------------------------------------------------------------------------
	

	SPReturn:

	EXEC [spa].[WriteApiLog] @pCompNo = 0,
		@pApiName = N'SetTelebetCustWallet',
		@pQueryStr = @pActionType,
		@pPostData = @vLogInfo,
		@pTranType = 'O',
		@pSrc = 'Rollex',
		@pResponse = @pMessage,
		@pFailCnt = 0,
		@pReferRID = @pTranNo,
		@pStatus = 'C',
		@pActionDt = NULL,
		@pType = ''
		
	--*/
	RETURN;
END TRY

BEGIN CATCH
	ROLLBACK

	DECLARE @sErrorMsg nvarchar(500)
	SET @sErrorMsg = @vLogInfo + CHAR(13)+CHAR(10) + 'SP ErrorMsg: ' + ERROR_MESSAGE()
	
	EXEC spa.WriteErrorLog 0,
		0,
		N'SetTelebetCustWallet',
		@sErrorMsg,
		0,
		''
	/* 
	SELECT
		ERROR_NUMBER() AS ErrorNumber,
		ERROR_SEVERITY() AS ErrorSeverity,
		ERROR_STATE() AS ErrorState,
		ERROR_PROCEDURE() AS ErrorProcedure,
		ERROR_LINE() AS ErrorLine,
		ERROR_MESSAGE() AS ErrorMessage
	--*/
END CATCH
GO
