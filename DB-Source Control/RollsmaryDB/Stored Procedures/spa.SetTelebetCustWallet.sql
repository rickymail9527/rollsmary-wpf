SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTelebetCustWallet] (
	/*
		exec [spa].[SetTelebetCustWallet] 1, 'AGENT_EDIT', '1000048634', 'AA0910-0014', 'CNY', 20000, 0, ''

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
	DECLARE @sAgentCodeIn varchar(14)
	DECLARE @sCustWinLossBal NUMERIC(18, 4)
	DECLARE @sCheckSuccess CHAR(1)
	DECLARE @vLogInfo VARCHAR(300)
	DECLARE @sCurDateTime datetime2(7)
	DECLARE @sTotalAmount DECIMAL(18, 4)

	DECLARE
		@sTestTransferCentre CHAR(1)			= 'N',
		@sTestTransferCentreError CHAR(1)		= 'N',
		@sBeginTranCount INT					= 0,
		@sXMLStr NVARCHAR(MAX)					= '',
		@sXMLStrLog NVARCHAR(MAX)				= '',
		@sGuid varchar(30)						= dbo.fnGetGuid(95, 'CRS')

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
	IF (@pAmount >= 0)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '7013'
		SET @pMessage = 'Transaction has been done successfully already.'

		PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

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
		SELECT @sCustomerRid = mc.RowID
		FROM dbo.mCustomer mc
		WHERE mc.wAgentCodeIn = @pAgentCodeIn
			AND mc.wTelbCustomerID = @pTelbCustomerID
			AND mc.wStatus = 'A'
	END
	
	---------------------------------------------------------------------------------------------------------
	SET @sCurDateTime = dbo.fnUTC8Now();
	SET @sAgentCodeIn = @pAgentCodeIn
	IF (@pAmount < 0)
	BEGIN
		SET @sTotalAmount = ABS(@pAmount)
	END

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
		    N'', -- wRemark - nvarchar
		    @sCurDateTime, -- wUpdDt - datetime2
			0
		)

		SET @sXMLStr = '';

		BEGIN /* Case 2 客人贏 Step 1.2 */	
			PRINT N'Case 2 客人贏 Step 1.2 '																																																																
			--SET @sXMLStr = (SELECT
			--	(
			--			SELECT wMainCompNo = @pMainCompNo,
			--				wCompNo = ecer.wCompNo,
			--				wUpdBy = @pUpdBy,
			--				wAuthBy = 0,
			--				wDepositor = @sCustomerCName,
			--				wCustomerRid = @sCustomerRid,
			--				wIDNo = '',
			--				wFuncCd = 'spa.SetCustExternalRollSettle',
			--				wAgentCodeIn = @sAgentCodeIn
			--			FOR XML RAW('TransferModel'), TYPE
			--		),
			--	(
			--			SELECT RunData = 'Y',
			--				TranID = '1',
			--				DtlID = '1',
			--				wTranSeq = '1',
			--				RowID = 0,
			--				wAgentCodeIn = @sAgentCodeIn,
			--				wTransferTranType = 'FROM',
			--				wTransferType = 'CASH',
			--				wType = 'CASH',
			--				wCompNo = 0,
			--				wAmount = @sTotalAmount,
			--				wCurrCode = @pCurrCode,
			--				wFxRate = 1,
			--				wFxRateToHKD = 1,
			--				wRefNo = '',
			--				wRemark = N'完場存入' + CAST(CONVERT(REAL, @pCustWinLossAmt / 10000) AS VARCHAR(50)) + N'萬',
			--				wSysRemark = N'入場編號 ' + cast(@pCustExternalRollRid AS NVARCHAR(14)) + ' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(REAL, @pCustWinLossAmt / 10000) AS VARCHAR(50)) + N'萬 (存本地) '
			--			FOR XML RAW('TransferModelDtl'), TYPE
			--		),
			--	(
			--			SELECT RunData = 'Y',
			--				TranID = '1',
			--				DtlID = '2',
			--				wTranSeq = '2',
			--				RowID = 0,
			--				wAgentCodeIn = @sAgentCodeIn,
			--				wTransferTranType = 'TO',
			--				wTransferType = 'CHIP',
			--				wType = 'B',
			--				wCompNo = ecer.wCompNo,
			--				wAmount = @sTotalAmount,
			--				wCurrCode = @pCurrCode,
			--				wFxRate = 1,
			--				wFxRateToHKD = 1,
			--				wRefNo = '',
			--				wRemark = N'完場存入' + CAST(CONVERT(REAL, @pCustWinLossAmt / 10000) AS VARCHAR(50)) + N'萬',
			--				wSysRemark = N'入場編號 ' + cast(@pCustExternalRollRid AS NVARCHAR(14)) + ' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(REAL, @pCustWinLossAmt / 10000) AS VARCHAR(50)) + N'萬 (存本地) '
			--			FOR XML RAW('TransferModelDtl'), TYPE
			--		),
			--	(
			--			SELECT DtlID = '2',
			--				wStoreType = 'STORE_C'
			--			FOR XML RAW('ChipTranDtl'),
			--				TYPE
			--		)
			--	FOR XML PATH('DataSet')
			--)

			--IF	(@sTestTransferCentre = 'Y')
			--BEGIN
			--	SELECT N'本地存款', @sXMLStr
			--END         

			--SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'本地存款 Store',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

			--exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'Y',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
						
			--IF @pRtnCode > 0 BEGIN
				    
			--	IF	(@sTestTransferCentreError = 'Y')
			--	BEGIN
			--		SELECT N'Error 本地存款',@sXMLStr
			--	END 
				    
			--	RAISERROR (@pErrMessage, 16, 1);
			--END 

		END

		COMMIT TRAN t1

		---------------------------------------------------------------------------------------------------------
		SET @pRtnCode = '0001'
		SET @pMessage = 'Success'

		PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	--*/
	---------------------------------------------------------------------------------------------------------
	RETURN;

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
