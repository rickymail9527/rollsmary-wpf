SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_TelebetGameOperatorFundInOut] (
	/*
		exec [apiSet].[SCM_TelebetGameOperatorFundInOut] 70001, 1, 'FUND_IN', 'Sg', 'nst02', 'CNY', 18000, '', 0, ''
		exec [apiSet].[SCM_TelebetGameOperatorFundInOut]  70001, 4, 'FUND_OUT', 'Sg', 'nst02', 'PHP', -5000, '', 0, ''
	*/
	@pAdmissionID BIGINT,
	@pTranRID BIGINT,
	@pActionType VARCHAR(30), --FUND_IN, FUND_OUT
	@pCompanyCode VARCHAR(20),
	@pGameOpUserId VARCHAR(30),
	@pCurrCode VARCHAR(3),
	@pAmount NUMERIC(18, 4),
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pCustomerRID BIGINT OUTPUT,
	@pErrCode INT OUTPUT,
	@pErrMsg NVARCHAR(500) OUTPUT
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
	DECLARE @sRowID BIGINT
	DECLARE @sAgentCodeIn VARCHAR(14)
	DECLARE @sBeginTranCount INT = 0

	---------------------------------------------------------------------------------------------------------
	SET @vLogInfo = CONCAT (
			'pAdmissionID=', @pAdmissionID,
			'&pTranRID=', @pTranRID,
			'&pActionType=', @pActionType,
			'&pCompanyCode=', @pCompanyCode,
			'&pGameOpUserId=', @pGameOpUserId,
			'&pCurrCode=', @pCurrCode,
			'&pAmount=', @pAmount
			);
	SET @sCheckSuccess = 'Y'

	SELECT @pErrCode = 0, @pErrMsg = '';

	---------------------------------------------------------------------------------------------------------
	--Check third party Company code. 
	DECLARE @sCompCnt INT

	SELECT @sCompCnt = COUNT(*)
	FROM RollsMary.dbo.mTelebetComp mtc
	WHERE mtc.wType = 'GAME_OPERATOR'
		AND mtc.wCompanyCode Collate Chinese_Taiwan_Stroke_CS_AS = @pCompanyCode

	IF (@sCompCnt = 0)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pErrCode = 4001
		SET @pErrMsg = 'ERR_GAME_OPERATOR_NOT_EXIST'

		PRINT 'ErrCode: ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'ErrMsg ' + @pErrMsg

		GOTO SPReturn;
	END

	---------------------------------------------------------------------------------------------------------
	--Check tranNo is not exist. 
	DECLARE @sTranNoCnt INT

	SELECT @sTranNoCnt = COUNT(*)
	FROM dbo.TelebetCreditTran tct
	WHERE tct.CreditType = 'GAME_OPERATOR'
		AND tct.CompanyCode Collate Chinese_Taiwan_Stroke_CS_AS = @pCompanyCode
		AND tct.TranRID = @pTranRID

	IF (@sTranNoCnt = 1)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pErrCode = 1006
		SET @pErrMsg = 'ERR_TRANSACTION_DONE_ALREADY'

		PRINT 'ErrCode: ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'ErrMsg ' + @pErrMsg

		GOTO SPReturn;
	END

	---------------------------------------------------------------------------------------------------------
	--Check currency is not match the third party Company
	DECLARE @sCurrCnt INT

	SELECT @sCurrCnt = COUNT(*)
	FROM RollsMary.dbo.mTelebetComp mtc
	WHERE mtc.wType = 'GAME_OPERATOR'
		AND mtc.wCompanyCode Collate Chinese_Taiwan_Stroke_CS_AS = @pCompanyCode
		AND mtc.wCompCurrCode = @pCurrCode

	IF (@sCurrCnt = 0)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pErrCode = 1003
		SET @pErrMsg = 'ERR_INVALID_CURR_CODE'

		PRINT 'ErrCode: ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'ErrMsg ' + @pErrMsg

		GOTO SPReturn;
	END

	---------------------------------------------------------------------------------------------------------
	--Check third party customer status.
	DECLARE @sCustomerCnt INT

	SELECT @sCustomerCnt = count(*)
	FROM dbo.TelebetCreditBal tcb
	INNER JOIN RollsMary.dbo.mCustomer mc
		ON tcb.CustomerRID = mc.RowID
			AND mc.wStatus = 'A'
	WHERE tcb.CreditType = 'GAME_OPERATOR'
		AND tcb.CurrCode = @pCurrCode
		AND mc.wGameOpUserId = @pGameOpUserId

	IF (@sCustomerCnt = 0)
	BEGIN
		--Customer not exist
		SET @sCheckSuccess = 'N'
		SET @pErrCode = 4003
		SET @pErrMsg = 'ERR_CUST_NOT_FOUND'

		PRINT 'ErrCode: ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'ErrMsg ' + @pErrMsg

		GOTO SPReturn;
	END

	IF (@sCustomerCnt > 1)
	BEGIN
		--Multi customer existing
		SET @sCheckSuccess = 'N'
		SET @pErrCode = 4002
		SET @pErrMsg = 'ERR_MULTI_CUST_EXIST'

		PRINT 'ErrCode: ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'ErrMsg ' + @pErrMsg

		GOTO SPReturn;
	END

	---------------------------------------------------------------------------------------------------------
	--Get CustFundIn Amount
	SELECT @sCustomerRid = mc.RowID,
		@pCustomerRID = mc.RowID,
		@sCustFundInBal = tcb.Amount,
		@sAgentCodeIn = mc.wAgentCodeIn
	FROM dbo.TelebetCreditBal tcb
	INNER JOIN RollsMary.dbo.mCustomer mc
		ON tcb.CustomerRID = mc.RowID
			AND mc.wStatus = 'A'
	WHERE tcb.CreditType = 'GAME_OPERATOR'
		AND tcb.CurrCode = @pCurrCode
		AND mc.wGameOpUserId = @pGameOpUserId

	--Get WinLoss Amount
	SELECT @sCustWinLossBal = tcb.Amount
	FROM dbo.TelebetCreditBal tcb
	INNER JOIN RollsMary.dbo.mCustomer mc
		ON tcb.CustomerRID = mc.RowID
			AND mc.wStatus = 'A'
	WHERE tcb.CreditType = 'WIN_LOSS'
		AND tcb.CurrCode = @pCurrCode
		AND mc.wGameOpUserId = @pGameOpUserId

	IF (
			@pActionType = 'FUND_OUT'
			AND (isnull(@sCustFundInBal, 0) + isnull(@sCustWinLossBal, 0) + @pAmount) < 0
			)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pErrCode = 7002
		SET @pErrMsg = 'ERR_CREDIT_NOT_ENOUGH'

		PRINT 'ErrCode: ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'ErrMsg ' + @pErrMsg

		GOTO SPReturn;
	END

	---------------------------------------------------------------------------------------------------------
	--Insert / update
	IF (
			@sCustomerCnt = 1
			AND @sCheckSuccess = 'Y'
			)
	BEGIN
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END

		DECLARE @sCurDateTime datetime2(7)
		SET @sCurDateTime = GETDATE();

		------------------------------------------------------------
		-- Update Game Operator original capital
		EXEC spa.GetRowId 10, 'TelebetCreditTran', @sRowID OUTPUT

		INSERT INTO dbo.TelebetCreditTran
		(
		    RowID,
		    CreditType,
		    ActionType,
		    CrtTimestamp,
		    AgentCodeIn,
		    CustomerRID,
		    AdmissionID,
		    CurrCode,
		    Amount,
		    AmountBal,
		    CompanyCode,
		    TranRID,
		    Remark,
		    UpdDT
		)
		VALUES
		(   @sRowID, -- RowID - bigint
		    'GAME_OPERATOR', -- CreditType - varchar(20)
		    @pActionType, -- ActionType - varchar(20)
		    @sCurDateTime, -- CrtTimestamp - datetime2(7)
		    @sAgentCodeIn, -- AgentCodeIn - varchar(14)
		    @sCustomerRid, -- CustomerRID - bigint
		    @pAdmissionID, -- AdmissionID - bigint
		    @pCurrCode, -- CurrCode - varchar(3)
		    (CASE WHEN (isnull(@sCustFundInBal, 0) + @pAmount) < 0 AND @pActionType = 'FUND_OUT' THEN (ISNULL(@sCustFundInBal, 0) * -1) ELSE @pAmount END), -- Amount - numeric(18, 4)
		    isnull(@sCustFundInBal, 0) + (CASE WHEN (isnull(@sCustFundInBal, 0) + @pAmount) < 0 AND @pActionType = 'FUND_OUT' THEN (ISNULL(@sCustFundInBal, 0) * -1) ELSE @pAmount END), -- AmountBal - numeric(18, 4)
		    @pCompanyCode,            -- CompanyCode - varchar(20)
		    @pTranRID,             -- TranRID - bigint
		    N'',           -- Remark - nvarchar(300)
		    @sCurDateTime  -- UpdDT - datetime2(7)
		    )

		UPDATE tcb
		SET tcb.Amount = tcb.Amount + (CASE WHEN (isnull(@sCustFundInBal, 0) + @pAmount) < 0 AND @pActionType = 'FUND_OUT' THEN (ISNULL(@sCustFundInBal, 0) * -1) ELSE @pAmount END),
			tcb.UpdDt = @sCurDateTime
		--SELECT *
		FROM dbo.TelebetCreditBal tcb
		WHERE tcb.CreditType = 'GAME_OPERATOR'
			AND tcb.CustomerRID = @sCustomerRid
			AND tcb.CurrCode = @pCurrCode
		------------------------------------------------------------
		--If "FUND_OUT" Amount more than original capital, then fundOut "WIN_LOSS"
		IF (
			@pActionType = 'FUND_OUT'
			AND (isnull(@sCustFundInBal, 0) + @pAmount) < 0
			)
		BEGIN
			-- Update Game Operator WIN_LOSS
			EXEC spa.GetRowId 10, 'TelebetCreditTran', @sRowID OUTPUT

			INSERT INTO dbo.TelebetCreditTran
			(
			    RowID,
			    CreditType,
			    ActionType,
			    CrtTimestamp,
			    AgentCodeIn,
			    CustomerRID,
			    AdmissionID,
			    CurrCode,
			    Amount,
			    AmountBal,
			    CompanyCode,
			    TranRID,
			    Remark,
			    UpdDT
			)
			VALUES
			(   @sRowID, -- RowID - bigint
			    'WIN_LOSS', -- CreditType - varchar(20)
			    @pActionType, -- ActionType - varchar(20)
			    @sCurDateTime, -- CrtTimestamp - datetime2(7)
			    @sAgentCodeIn, -- AgentCodeIn - varchar(14)
			    @sCustomerRid, -- CustomerRID - bigint
			    @pAdmissionID, -- AdmissionID - bigint
			    @pCurrCode, -- CurrCode - varchar(3)
			    (isnull(@sCustFundInBal, 0) + @pAmount), -- Amount - numeric(18, 4)
			    isnull(@sCustWinLossBal, 0) + (isnull(@sCustFundInBal, 0) + @pAmount), -- AmountBal - numeric(18, 4)
			    @pCompanyCode, -- CompanyCode - varchar(20)
			    @pTranRID, -- TranRID - bigint
			    N'',-- Remark - nvarchar(300)
			    @sCurDateTime  -- UpdDT - datetime2(7)
			    )

			UPDATE tcb
			SET tcb.Amount = tcb.Amount + (isnull(@sCustFundInBal, 0) + @pAmount),
				tcb.UpdDt = @sCurDateTime
			--SELECT *
			FROM dbo.TelebetCreditBal tcb
			WHERE tcb.CreditType = 'WIN_LOSS'
				AND tcb.CustomerRID = @sCustomerRid
				AND tcb.CurrCode = @pCurrCode
		
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END

		---------------------------------------------------------------------------------------------------------
		PRINT 'ErrCode: ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'ErrMsg ' + @pErrMsg

		GOTO SPReturn;
	END

	--*/
	---------------------------------------------------------------------------------------------------------
	RETURN;

	SPReturn:

	EXEC [RollsMary].[spa].[WriteApiLog] @pCompNo = 0,
		@pApiName = N'SCM_TelebetGameOperatorFundInOut',
		@pQueryStr = @pActionType,
		@pPostData = @vLogInfo,
		@pTranType = 'O',
		@pSrc = 'Rollex',
		@pResponse = @pErrMsg,
		@pFailCnt = 0,
		@pReferRID = @pTranRID,
		@pStatus = 'C',
		@pActionDt = NULL,
		@pType = ''
END TRY
BEGIN CATCH
	DECLARE 
        @sErrorNum INT, 
        @sCatchErrorMessage NVARCHAR(4000), 
        @xstate INT,
        @sProcedureName VARCHAR(100),
        @sRtnCodeLog INT,
        @sErrMessageLog NVARCHAR(4000)
        
		SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
    IF ISNULL(@pErrCode, 0) = 0 BEGIN
        SET @pErrCode = 999;
    END
    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
    IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;

		DECLARE @sErrorMsg NVARCHAR(500)
		SET @sErrorMsg = @vLogInfo + CHAR(13)+CHAR(10) + 'SP ErrorMsg: ' + @pErrMsg
		EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', N'SCM_TelebetGameOperatorFundInOut', @sErrorMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END
	ELSE
		THROW
END CATCH
GO
