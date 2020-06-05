SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spaTelebetPointInOut] (
	/*
		exec dbo.spaTelebetPointInOut 5, 'FUND_IN', '1000048634', 'AA0910-0016', 'PHP', 150000, 0, ''
		exec dbo.spaTelebetPointInOut 7, 'FUND_OUT', '1000048634', 'AA0910-0016', 'CNY', -50000, 0, ''
	*/
	@pTranNo BIGINT,
	@pActionType VARCHAR(30), --FUND_IN, FUND_OUT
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
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sCustomerRid BIGINT
	DECLARE @sAgentCodeIn varchar(14)
	DECLARE @sCustPointBal NUMERIC(18, 4)
	DECLARE @sCheckSuccess CHAR(1)
	DECLARE @vLogInfo VARCHAR(300)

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
	--Check tranNo is not exist. 
	DECLARE @sTranNoCnt INT

	SELECT @sTranNoCnt = COUNT(*)
	FROM dbo.eTelebetFundTran etft
	WHERE etft.wType = 'POINT'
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
	SELECT @sCustPointBal = etcb.wAmount
	FROM dbo.eTelebetCustBal etcb
	WHERE etcb.wType = 'POINT'
		AND etcb.wCurrCode = @pCurrCode
		AND etcb.wCustomerRid = @sCustomerRid

	IF (
			@pActionType = 'FUND_OUT'
			AND (isnull(@sCustPointBal, 0) + @pAmount) < 0
			)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '4004'
		SET @pMessage = 'Credit not enough'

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
		SET @sCurDateTime = GETDATE()

		SELECT @sCustBalCnt = count(*) 
		FROM dbo.eTelebetCustBal etcb
		WHERE etcb.wType = 'POINT'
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
		    wUpdDt
		)
		VALUES
		(
		    'POINT', -- wType - varchar
		    @pActionType, -- wActionType - varchar
		    @sCurDateTime, -- wCurDateTime - datetime2
		    @sCustomerRid, -- wCustomerRid - bigint
		    @pCurrCode, -- wCurrCode - varchar
		    @pAmount, -- wAmount - numeric
		    isnull(@sCustPointBal, 0) + @pAmount, -- wTotSetAmt - numeric
		    '', -- wCompanyCode - varchar
		    NULL, -- wSessionID - bigint
		    @pTranNo, -- wTranNo - bigint
		    N'', -- wRemark - nvarchar
		    @sCurDateTime -- wUpdDt - datetime2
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
			    'POINT', -- wType - varchar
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
			WHERE etcb.wType = 'POINT'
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
		@pApiName = N'TelebetPointInOut',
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
		N'TelebetPointInOut',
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
