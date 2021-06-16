SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[TelebetGameOpFundInOut] (
	/*
		exec dbo.spaTelebetGameOpFundInOut 70001, 1, 'FUND_IN', 'Sg', 'nst02', 'CNY', 18000, '', 0, ''
		exec dbo.spaTelebetGameOpFundInOut 70001, 4, 'FUND_OUT', 'Sg', 'nst02', 'PHP', -5000, '', 0, ''
	*/
	@pSessionID BIGINT,
	@pTranNo BIGINT,
	@pActionType VARCHAR(30), --FUND_IN, FUND_OUT
	@pthirdPartyCompCode VARCHAR(20),
	@pthirdPartyUserID VARCHAR(30),
	@pCurrCode VARCHAR(3),
	@pAmount NUMERIC(18, 4),
	@pTelbCustomerID VARCHAR(30) OUTPUT,
	@pRtnCode VARCHAR(4) OUTPUT,
	@pMessage NVARCHAR(500) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sCustomerRid BIGINT
	DECLARE @sCustFundInBal NUMERIC(18, 4)
	DECLARE @sCustWinLossBal NUMERIC(18, 4)
	DECLARE @sCheckSuccess CHAR(1)
	DECLARE @vLogInfo VARCHAR(300)

	---------------------------------------------------------------------------------------------------------
	SET @vLogInfo = CONCAT (
			'pSessionID=', @pSessionID,
			'&pTranNo=', @pTranNo,
			'&pActionType=', @pActionType,
			'&pthirdPartyCompCode=', @pthirdPartyCompCode,
			'&pthirdPartyUserID=', @pthirdPartyUserID,
			'&pCurrCode=', @pCurrCode,
			'&pAmount=', @pAmount
			);
	SET @sCheckSuccess = 'Y'

	---------------------------------------------------------------------------------------------------------
	--Check third party Company code. 
	DECLARE @sCompCnt INT

	SELECT @sCompCnt = COUNT(*)
	FROM dbo.mTelebetComp mtc
	WHERE mtc.wType = 'GAME_OPERATOR'
		AND mtc.wCompanyCode Collate Chinese_Taiwan_Stroke_CS_AS = @pthirdPartyCompCode

	IF (@sCompCnt = 0)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '1039'
		SET @pMessage = 'Company not exist.'

		PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	---------------------------------------------------------------------------------------------------------
	--Check tranNo is not exist. 
	DECLARE @sTranNoCnt INT

	SELECT @sTranNoCnt = COUNT(*)
	FROM dbo.eTelebetFundTran etft
	WHERE etft.wType = 'GAME_OPERATOR'
		AND etft.wCompanyCode Collate Chinese_Taiwan_Stroke_CS_AS = @pthirdPartyCompCode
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
	--Check currency is not match the third party Company
	DECLARE @sCurrCnt INT

	SELECT @sCurrCnt = COUNT(*)
	FROM dbo.mTelebetComp mtc
	WHERE mtc.wType = 'GAME_OPERATOR'
		AND mtc.wCompanyCode Collate Chinese_Taiwan_Stroke_CS_AS = @pthirdPartyCompCode
		AND mtc.wCompCurrCode = @pCurrCode

	IF (@sCurrCnt = 0)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pRtnCode = '1038'
		SET @pMessage = 'Invalid value of Currency Code'

		PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
		PRINT 'Message: ' + @pMessage

		GOTO SPReturn;
	END

	---------------------------------------------------------------------------------------------------------
	--Check third party customer status.
	DECLARE @sCustomerCnt INT

	SELECT @sCustomerCnt = count(*)
	FROM dbo.eTelebetCustBal etcb
	INNER JOIN dbo.mCustomer mc
		ON etcb.wCustomerRid = mc.RowID
			AND mc.wStatus = 'A'
	WHERE etcb.wType = 'GAME_OPERATOR'
		AND etcb.wCurrCode = @pCurrCode
		AND mc.wGameOpUserId = @pthirdPartyUserID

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

	---------------------------------------------------------------------------------------------------------
	--Get CustFundIn Amount
	SELECT @sCustomerRid = mc.RowID,
		@pTelbCustomerID = mc.wTelbCustomerID,
		@sCustFundInBal = etcb.wAmount
	FROM dbo.eTelebetCustBal etcb
	INNER JOIN dbo.mCustomer mc
		ON etcb.wCustomerRid = mc.RowID
			AND mc.wStatus = 'A'
	WHERE etcb.wType = 'GAME_OPERATOR'
		AND etcb.wCurrCode = @pCurrCode
		AND mc.wGameOpUserId = @pthirdPartyUserID

	--Get WinLoss Amount
	SELECT @sCustWinLossBal = etcb.wAmount
	FROM dbo.eTelebetCustBal etcb
	INNER JOIN dbo.mCustomer mc
		ON etcb.wCustomerRid = mc.RowID
			AND mc.wStatus = 'A'
	WHERE etcb.wType = 'WIN_LOSS'
		AND etcb.wCurrCode = @pCurrCode
		AND mc.wGameOpUserId = @pthirdPartyUserID

	IF (
			@pActionType = 'FUND_OUT'
			AND (isnull(@sCustFundInBal, 0) + isnull(@sCustWinLossBal, 0) + @pAmount) < 0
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
		BEGIN TRAN t1
		DECLARE @sCurDateTime datetime2(7)
		SET @sCurDateTime = GETDATE();

		------------------------------------------------------------
		-- Update Game Operator original capital
		INSERT INTO dbo.eTelebetFundTran (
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
		VALUES (
			'GAME_OPERATOR', -- wType - varchar
			@pActionType, -- wTranType - char
			@sCurDateTime, -- wCurDateTime - datetime2
			@sCustomerRid, -- wCustomerRid - bigint
			@pCurrCode, -- wCurrCode - varchar
			(CASE WHEN (isnull(@sCustFundInBal, 0) + @pAmount) < 0 AND @pActionType = 'FUND_OUT' THEN (ISNULL(@sCustFundInBal, 0) * -1) ELSE @pAmount END), -- wAmount - numeric
			isnull(@sCustFundInBal, 0) + (CASE WHEN (isnull(@sCustFundInBal, 0) + @pAmount) < 0 AND @pActionType = 'FUND_OUT' THEN (ISNULL(@sCustFundInBal, 0) * -1) ELSE @pAmount END),  -- wTotSetAmt - numeric
			@pthirdPartyCompCode, -- wCompanyCode - varchar
			@pSessionID, -- wSessionID - bigint
			@pTranNo, -- wTranNo - bigint
		    N'', -- wRemark - nvarchar
			@sCurDateTime -- wUpdDt - datetime2
			)

		UPDATE etcb
		SET etcb.wAmount = etcb.wAmount + (CASE WHEN (isnull(@sCustFundInBal, 0) + @pAmount) < 0 AND @pActionType = 'FUND_OUT' THEN (ISNULL(@sCustFundInBal, 0) * -1) ELSE @pAmount END),
			etcb.wUpdDt = @sCurDateTime
		--SELECT *
		FROM dbo.eTelebetCustBal etcb
		WHERE etcb.wType = 'GAME_OPERATOR'
			AND etcb.wCustomerRid = @sCustomerRid
			AND etcb.wCurrCode = @pCurrCode
		------------------------------------------------------------
		--If "FUND_OUT" Amount more than original capital, then fundOut "WIN_LOSS"
		IF (
			@pActionType = 'FUND_OUT'
			AND (isnull(@sCustFundInBal, 0) + @pAmount) < 0
			)
		BEGIN
			-- Update Game Operator WIN_LOSS
			INSERT INTO dbo.eTelebetFundTran (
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
			VALUES (
				'WIN_LOSS', -- wType - varchar
				@pActionType, -- wTranType - char
				@sCurDateTime, -- wCurDateTime - datetime2
				@sCustomerRid, -- wCustomerRid - bigint
				@pCurrCode, -- wCurrCode - varchar
				(isnull(@sCustFundInBal, 0) + @pAmount), -- wAmount - numeric
				isnull(@sCustWinLossBal, 0) + (isnull(@sCustFundInBal, 0) + @pAmount),  -- wTotSetAmt - numeric
				@pthirdPartyCompCode, -- wCompanyCode - varchar
				@pSessionID, -- wSessionID - bigint
				@pTranNo, -- wTranNo - bigint
				N'', -- wRemark - nvarchar
				@sCurDateTime -- wUpdDt - datetime2
				)

			UPDATE etcb
			SET etcb.wAmount = etcb.wAmount + (isnull(@sCustFundInBal, 0) + @pAmount),
				etcb.wUpdDt = @sCurDateTime
			--SELECT *
			FROM dbo.eTelebetCustBal etcb
			WHERE etcb.wType = 'WIN_LOSS'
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
		@pApiName = N'TelebetGameOpFundInOut',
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
	*/
END CATCH
GO
