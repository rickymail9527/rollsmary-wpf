SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[TelebetLiveWinLossInOut] (
	/*
		exec [spa].[TelebetLiveWinLossInOut] 2, 'LIVE_PLAY_EXIT', '1000049270', 'AA0109-0016', 'CNY', 990000, 0, '', 0
		exec [spa].[TelebetLiveWinLossInOut] 2, 'AGENT_EDIT', '1000049270', 'AA0109-0016', 'CNY', 20000, 0, '', 0

	*/
	@pTranNo BIGINT,
	@pActionType VARCHAR(30), --AGENT_EDIT
	@pAgentCodeIn VARCHAR(14),
	@pTelbCustomerID VARCHAR(30),
	@pCurrCode VARCHAR(3),
	@pAmount NUMERIC(18, 4),
	@pRollingAmt NUMERIC(18, 4),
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

	---------------------------------------------------------------------------------------------------------
	SET @vLogInfo = CONCAT (
			'&pTranNo=', @pTranNo,
			'&pActionType=', @pActionType,
			'&pAgentCodeIn=', @pAgentCodeIn,
			'&pTelbCustomerID=', @pTelbCustomerID,
			'&pCurrCode=', @pCurrCode,
			'&pAmount=', @pAmount,
			'&pRollingAmt=', @pRollingAmt	
			);
	SET @sCheckSuccess = 'Y'
	---------------------------------------------------------------------------------------------------------
	--Check tranNo is not exist. 
	DECLARE @sTranNoCnt INT

	SELECT @sTranNoCnt = COUNT(*)
	FROM dbo.eTelebetFundTran etft
	WHERE etft.wType = 'LIVE_WIN_LOSS'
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
	--Check credit
	SELECT @sCustWinLossBal = etcb.wAmount
	FROM dbo.eTelebetCustBal etcb
	WHERE etcb.wType = 'LIVE_WIN_LOSS'
		AND etcb.wCurrCode = @pCurrCode
		AND etcb.wCustomerRid = @sCustomerRid

	IF (
			@pActionType = 'AGENT_EDIT'
			AND isnull(@sCustWinLossBal, 0) <= 0 
			AND @pAmount < 0		 --Request withdrawal
			AND @pAmount > (isnull(@sCustWinLossBal, 0) * -1)
			)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '7032'
		SET @pMessage = 'Agent cannot decrease winloss when balance is equal or less than 0.'

		PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	IF (
			@pActionType = 'AGENT_EDIT'
			AND isnull(@sCustWinLossBal, 0) >= 0		
			AND @pAmount > 0		 --Request add winloss
			)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '7033'
		SET @pMessage = 'Agent cannot increase winloss when balance is equal or more than 0.'

		PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	IF (
			@pActionType = 'AGENT_EDIT'
			AND (
					(
						isnull(@sCustWinLossBal, 0) >= 0
						AND (isnull(@sCustWinLossBal, 0) + @pAmount) < 0
						)
					OR (
						isnull(@sCustWinLossBal, 0) <= 0
						AND (isnull(@sCustWinLossBal, 0) + @pAmount) > 0
						)
					)
				)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '7034'
		SET @pMessage = 'Invalid value edit customer winloss.'

		PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	---------------------------------------------------------------------------------------------------------
	--Insert / update
	IF (
			@sCustomerCnt = 1
			AND @sCheckSuccess = 'Y'
			)
	BEGIN
		DECLARE @sCustBalCnt INT
		DECLARE @sCurDateTime datetime2(7)
		SET @sCurDateTime = GETDATE();

		SELECT @sCustBalCnt = count(*) 
		FROM dbo.eTelebetCustBal etcb
		WHERE etcb.wType = 'LIVE_WIN_LOSS'
			AND etcb.wCustomerRid = @sCustomerRid
			AND etcb.wCurrCode = @pCurrCode

		SELECT @sCustWinLossBal = etcb.wAmount
		FROM dbo.eTelebetCustBal etcb
		WHERE etcb.wType = 'LIVE_WIN_LOSS'
			AND etcb.wCustomerRid = @sCustomerRid
			AND etcb.wCurrCode = @pCurrCode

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
			wTelbBPlayRatio,
			wRollingAmt
		)
		VALUES
		(
		    'LIVE_WIN_LOSS', -- wType - varchar
		    @pActionType, -- wActionType - varchar
		    @sCurDateTime, -- wCurDateTime - datetime2
		    @sCustomerRid, -- wCustomerRid - bigint
		    @pCurrCode, -- wCurrCode - varchar
		    @pAmount, -- wAmount - numeric
		    isnull(@sCustWinLossBal, 0) + @pAmount, -- wTotSetAmt - numeric
		    '', -- wCompanyCode - varchar
		    null, -- wSessionID - bigint
		    @pTranNo, -- wTranNo - bigint
		    N'', -- wRemark - nvarchar
		    @sCurDateTime, -- wUpdDt - datetime2
			0,
			ISNULL(@pRollingAmt, 0)
		)

		IF (@sCustBalCnt = 0)
		BEGIN
			INSERT INTO dbo.eTelebetCustBal
			(
			    wType,
			    wAgentCodeIn,
			    wCustomerRid,
			    wCurrCode,
			    wAmount,
			    wUpdDt
			)
			VALUES
			(
			    'LIVE_WIN_LOSS', -- wType - varchar
			    @pAgentCodeIn, -- wAgentCodeIn - varchar
			    @sCustomerRid, -- wCustomerRid - bigint
			    @pCurrCode, -- wCurrCode - varchar
			    @pAmount, -- wAmount - numeric
			    @sCurDateTime -- wUpdDt - datetime2
			)
		END 
		ELSE IF (@sCustBalCnt = 1)
		BEGIN
			UPDATE etcb
			SET etcb.wAmount = etcb.wAmount + @pAmount,
				etcb.wUpdDt = @sCurDateTime
			--SELECT *
			FROM dbo.eTelebetCustBal etcb
			WHERE etcb.wType = 'LIVE_WIN_LOSS'
				AND etcb.wCustomerRid = @sCustomerRid
				AND etcb.wCurrCode = @pCurrCode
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
		@pApiName = N'TelebetLiveWinLossInOut',
		@pQueryStr = @pActionType,
		@pPostData = @vLogInfo,
		@pTranType = 'O',
		@pSrc = 'Rollsmary',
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
		N'TelebetLiveWinLossInOut',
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
