SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spaTelebetThirdPartyFundInOut] (
	/*
		exec dbo.spaTelebetThirdPartyFundInOut 123456, 1, 'FUND_IN', 'Sg', 'nst01', 'CNY', 10000, '', 0, ''
		exec dbo.spaTelebetThirdPartyFundInOut 123456, 2, 'FUND_OUT', 'Sg', 'nst01', 'CNY', 5000, '', 0, ''
	*/
	@pSessionID bigint,
	@pTranNo bigint,
	@pActionType VARCHAR(30), --FUND_IN, FUND_OUT
	@pthirdPartyCompCode VARCHAR(20),
	@pthirdPartyUserID VARCHAR(30),
	@pCurrCode varchar(3),
	@pAmount numeric(18, 4),
	@pTelbCustomerID varchar(30) OUTPUT, 
	@pRtnCode varchar(4) OUTPUT,
	@pMessage NVARCHAR(500) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
 
	DECLARE @sCustomerRid bigint
	DECLARE @sCustCashBal numeric(18, 4)
	DECLARE @sCheckSuccess char(1)
	DECLARE @vLogInfo VARCHAR(300)
	---------------------------------------------------------------------------------------------------------
	SET @vLogInfo = CONCAT('pSessionID=', @pSessionID, '&pTranNo=',@pTranNo, '&pActionType=',@pActionType,'&pthirdPartyCompCode=',@pthirdPartyCompCode,'&pthirdPartyUserID=',@pthirdPartyUserID,'&pCurrCode=',@pCurrCode,'&pAmount=',@pAmount);
	SET @sCheckSuccess = 'Y'
	---------------------------------------------------------------------------------------------------------
	--Check third party company code. 
	DECLARE @sCompCnt INT

	SELECT @sCompCnt = COUNT(*)
	FROM dbo.eTelebet3rdCompMap etcm
	WHERE etcm.w3rdComparyCode Collate Chinese_Taiwan_Stroke_CS_AS = @pthirdPartyCompCode

	IF (@sCompCnt = 0)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '1039'
		SET @pMessage = 'Company not exist.'
		PRINT 'RtnCode: ' + CAST(@pRtnCode AS varchar(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	---------------------------------------------------------------------------------------------------------
	--Check tranNo is not exist. 
	DECLARE @sTranNoCnt INT

	SELECT @sTranNoCnt = COUNT(*)
	FROM dbo.eTelebet3rdTran ett
	WHERE ett.wTranNo = @pTranNo

	IF (@sTranNoCnt = 1)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '7013'
		SET @pMessage = 'Transaction has been done successfully already.'
		PRINT 'RtnCode: ' + CAST(@pRtnCode AS varchar(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	---------------------------------------------------------------------------------------------------------
	--Check currency is not match the third party company
	DECLARE @sCurrCnt INT

	SELECT @sCurrCnt = COUNT(*)
	FROM dbo.eTelebet3rdCompMap etcm
	WHERE etcm.w3rdComparyCode = @pthirdPartyCompCode AND etcm.wCompCurrCode = @pCurrCode

	IF (@sCurrCnt = 0)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '1038'
		SET @pMessage = 'Invalid value of Currency Code'
		PRINT 'RtnCode: ' + CAST(@pRtnCode AS varchar(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END 

	---------------------------------------------------------------------------------------------------------
	--Check third party customer status.
	DECLARE @sCustomerCnt INT

	SELECT @sCustomerCnt = count(*)
	FROM dbo.eTelebet3rdCustBal etcb
	LEFT JOIN dbo.mCustomer mc
		ON etcb.wCustomerRid = mc.RowID
			AND mc.wStatus = 'A'
	WHERE etcb.w3rdUserID = @pthirdPartyUserID
		AND mc.RowID IS NOT NULL

	IF (@sCustomerCnt = 0)
	BEGIN
		--Customer not exist
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '5004'
		SET @pMessage = 'ERR_ACCOUNT_NOT_FOUND'
		PRINT 'RtnCode: ' + CAST(@pRtnCode AS varchar(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	IF (@sCustomerCnt > 1)
	BEGIN
		--Multi customer existing
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '5009'
		SET @pMessage = 'Multi customer existing.'
		PRINT 'RtnCode: ' + CAST(@pRtnCode AS varchar(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	---------------------------------------------------------------------------------------------------------
	--Check credit
	SELECT @sCustomerRid = mc.RowID, @pTelbCustomerID = mc.wTelbCustomerID
	FROM dbo.eTelebet3rdCustBal etcb
	LEFT JOIN dbo.mCustomer mc ON etcb.wCustomerRid = mc.RowID AND mc.wStatus = 'A'
	WHERE etcb.w3rdUserID = @pthirdPartyUserID AND mc.RowID IS NOT NULL

	SELECT @sCustCashBal = isnull(etcb.wCashBal, 0)
	FROM dbo.eTelebet3rdCustBal etcb
	WHERE etcb.wCustomerRid = @sCustomerRid AND etcb.w3rdUserID = @pthirdPartyUserID
	
	IF (@pActionType = 'FUND_OUT' AND (@sCustCashBal - @pAmount) < 0)
	BEGIN 
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '4004'
		SET @pMessage = 'Credit not enough'
		PRINT 'RtnCode: ' + CAST(@pRtnCode AS varchar(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END 

    ---------------------------------------------------------------------------------------------------------
	--Insert / update
	IF (@sCustomerCnt = 1 AND @sCheckSuccess = 'Y')
	BEGIN
		BEGIN TRAN t1
		
		INSERT INTO dbo.eTelebet3rdTran
		(
		    wType,
		    wCurDateTime,
		    wCustomerRid,
		    wCurrCode,
		    wAmount,
		    wSessionID,
			wTranNo
		)
		VALUES
		(
		    @pActionType, -- wType - varchar
		    GETDATE(), -- wCurDateTime - datetime2
		    @sCustomerRid, -- wCustomerRid - bigint
		    @pCurrCode, -- wCurrCode - char
		    @pAmount, -- wAmount - numeric
		    @pSessionID, -- wSessionID - bigint
			@pTranNo
		)

		UPDATE etcb
		SET wCashBal = wCashBal + CASE WHEN (@pActionType = 'FUND_IN') THEN @pAmount ELSE @pAmount * -1 END
		FROM dbo.eTelebet3rdCustBal etcb
		WHERE etcb.wCustomerRid = @sCustomerRid AND etcb.w3rdUserID = @pthirdPartyUserID

		COMMIT TRAN t1

		SET @pRtnCode = '0001'
		SET @pMessage = 'Success'
		PRINT 'RtnCode: ' + CAST(@pRtnCode AS varchar(20))
		PRINT 'Message: ' + @pMessage
		GOTO SPReturn;
	END
	--*/
	---------------------------------------------------------------------------------------------------------
RETURN;
SPReturn:

EXEC [spa].[WriteApiLog]
		@pCompNo = 0,
		@pApiName = N'TelebetThirdPartyFundInOut',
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
	EXEC spa.WriteErrorLog 0, 0, N'spaTelebetThirdPartyFundInOut', @vLogInfo, 0, ''
	/* 
		SELECT
			ERROR_NUMBER() AS ErrorNumber,
			ERROR_SEVERITY() AS ErrorSeverity,
			ERROR_STATE() AS ErrorState,
			ERROR_PROCEDURE() AS ErrorProcedure,
			ERROR_LINE() AS ErrorLine,
			ERROR_MESSAGE() AS ErrorMessage
	*/
END CATCH
GO
