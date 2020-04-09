SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_ActionTelebetCreditWinLossInOut] (
	/*
		exec dbo.spaTelebetWinLossInOut Null, 1, 'AGENT_EDIT', '1000048634', 'AA0910-0014', 'CNY', 20000, 0, ''
		exec dbo.spaTelebetWinLossInOut 70000, 3, 'PLAY_EXIT', '1000048634', 'AA0910-0016', 'CNY', 150000,  0, ''
		exec dbo.spaTelebetWinLossInOut Null, 622, 'AGENT_EDIT', '1000048634', 'AA0910-0013', 'CNY', -66953, 0, ''

	*/
	@pAdmissionID BIGINT,
	@pTranNo BIGINT,
	@pActionType VARCHAR(30), --AGENT_EDIT, PLAY_EXIT
	@pAgentCodeIn VARCHAR(14),
	@pCustomerRID BIGINT,
	@pCurrCode VARCHAR(3),
	@pAmount NUMERIC(18, 4),
	@pErrCode int OUTPUT,
	@pErrMsg NVARCHAR(500) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;
	--/*
	BEGIN TRY
	
	DECLARE @sRollTranRid BIGINT, @sRollTranNo VARCHAR(14)
	DECLARE @sCustomerRid BIGINT
	DECLARE @sCustWinLossBal NUMERIC(18, 4)
	DECLARE @sCheckSuccess CHAR(1)
	DECLARE @vLogInfo VARCHAR(300)
	DECLARE @sRowID BIGINT
	DECLARE @sTelbCustomerID VARCHAR(30)
	DECLARE @sBeginTranCount INT = 0

	---------------------------------------------------------------------------------------------------------
	SET @vLogInfo = CONCAT (
			'&pSessionID=', @pAdmissionID,
			'&pTranNo=', @pTranNo,
			'&pActionType=', @pActionType,
			'&pAgentCodeIn=', @pAgentCodeIn,
			'&pCustomerRID=', @pCustomerRID,
			'&pCurrCode=', @pCurrCode,
			'&pAmount=', @pAmount		
			);
	SET @sCheckSuccess = 'Y'

	---------------------------------------------------------------------------------------------------------
	--Check tranNo is not exist. 
	DECLARE @sTranNoCnt INT

	SELECT @sTranNoCnt = COUNT(*)
	FROM dbo.TelebetCreditTran etft
	WHERE etft.CreditType = 'WIN_LOSS'
		AND etft.ActionType = @pActionType
		AND etft.TranRID = @pTranNo

	IF (@sTranNoCnt = 1)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pErrCode = 7001
		SET @pErrMsg = 'ERR_TRANSACTION_DONE_ALREADY'

		PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'Message: ' + @pErrMsg

		RETURN;
	END

	---------------------------------------------------------------------------------------------------------
	--Check customer status.
	DECLARE @sCustomerCnt INT

	SELECT @sCustomerCnt = count(*) 
	FROM RollsMary.dbo.mCustomer mc
	WHERE mc.wAgentCodeIn = @pAgentCodeIn
		AND mc.RowID = @pCustomerRID
		AND mc.wStatus = 'A'

	IF (@sCustomerCnt = 0)
	BEGIN
		--Customer not exist
		SET @sCheckSuccess = 'N'
		SET @pErrCode = 4003
		SET @pErrMsg = 'ERR_CUST_NOT_FOUND'

		PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'Message: ' + @pErrMsg

		RETURN;
	END

	IF (@sCustomerCnt > 1)
	BEGIN
		--Multi customer existing
		SET @sCheckSuccess = 'N'
		SET @pErrCode = 4002
		SET @pErrMsg = 'ERR_MULTI_CUST_EXIST'

		PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'Message: ' + @pErrMsg

		RETURN;
	END

	IF (@sCustomerCnt = 1)
	BEGIN
		SELECT @sCustomerRid = mc.RowID
		FROM RollsMary.dbo.mCustomer mc
		WHERE mc.wAgentCodeIn = @pAgentCodeIn
			AND mc.RowID = @pCustomerRID
			AND mc.wStatus = 'A'
	END
	---------------------------------------------------------------------------------------------------------
	--Check credit
	SELECT @sCustWinLossBal = etcb.Amount
	FROM dbo.TelebetCreditBal etcb
	WHERE etcb.CreditType = 'WIN_LOSS'
		AND etcb.CurrCode = @pCurrCode
		AND etcb.CustomerRID = @sCustomerRid

	IF (
			@pActionType = 'AGENT_EDIT'
			AND isnull(@sCustWinLossBal, 0) <= 0 
			AND @pAmount < 0		 --Request withdrawal
			AND @pAmount > (isnull(@sCustWinLossBal, 0) * -1)
			)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pErrCode = 7003
		SET @pErrMsg = 'ERR_WINLOSS_EQUAL_OR_LESS_THAN_ZERO'

		PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'Message: ' + @pErrMsg

		RETURN;
	END

	IF (
			@pActionType = 'AGENT_EDIT'
			AND isnull(@sCustWinLossBal, 0) >= 0		
			AND @pAmount > 0		 --Request add winloss
			)
	BEGIN
		SET @sCheckSuccess = 'N'
		SET @pErrCode = 7004
		SET @pErrMsg = 'ERR_WINLOSS_EQUAL_OR_MORE_THAN_ZERO'

		PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'Message: ' + @pErrMsg

		RETURN;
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
		SET @pErrCode = 7005
		SET @pErrMsg = 'ERR_INVALID_EDIT_CUST_WINLOSS'

		PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'Message: ' + @pErrMsg

		RETURN;
	END
	
	-----------------------------------------------------------------------------------
	-- Get TelbBPlay Ratio 
	DECLARE @sTelbBPlayRatio NUMERIC(18,4)
	DECLARE @sRefRowID BIGINT	
	/*
	IF isnull(@pAdmissionID,0)<>0
	BEGIN
		SELECT @sTelbBPlayRatio = ebta.wRatio
		FROM dbo.eBPlayTran ebpt
		INNER JOIN dbo.eBPlayTranAgent ebta
			ON ebpt.RowID = ebta.wBPlayTranRID
				AND ebpt.wAgentCodeIn = ebta.wAgentCodeIn
		WHERE ebpt.wTelbSessionID IS NOT NULL
			AND @pAdmissionID = ebpt.wTelebetSessionID

		--SELECT @sTelbBPlayRatio = ebta.wRatio
		--FROM dbo.eBPlayTran ebt
		--INNER JOIN dbo.eBPlayTranAgent ebta
		--	ON ebt.RowID = ebta.wBPlayTranRID
		--		AND ebt.wAgentCodeIn = ebta.wAgentCodeIn
		--WHERE ebt.wTelbSessionID IS NOT NULL
		--	AND (
		--		SELECT TOP 1 fs.item
		--		FROM dbo.fnSplit(ebt.wTelbSessionID, '_') fs
		--		) = cast(@pAdmissionID AS VARCHAR)		
	end
	*/
	set @sTelbBPlayRatio = 0 --ISNULL(@sTelbBPlayRatio,0)

	-----------------------------------------------------------------------------------
	-- Get BookCoin AgentCodeIn 
	DECLARE @sAgentCodein_BookCoin VARCHAR(14) = ''
	SELECT @sAgentCodein_BookCoin = mtc.wAgentCodeIn
	FROM RollsMary.dbo.mTelebetComp mtc
	WHERE mtc.wCompanyCode = 'JJ30105'

	-- Get Vebet AgentCodeIn 
	DECLARE @sAgentCodein_Vebet VARCHAR(14) = ''
	SELECT @sAgentCodein_Vebet = mtc.wAgentCodeIn
	FROM RollsMary.dbo.mTelebetComp mtc
	WHERE mtc.wCompanyCode = 'JP888'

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
		FROM dbo.TelebetCreditBal etcb
		WHERE etcb.CreditType = 'WIN_LOSS'
			AND etcb.CustomerRID = @sCustomerRid
			AND etcb.CurrCode = @pCurrCode

		SELECT @sCustWinLossBal = etcb.Amount
		FROM dbo.TelebetCreditBal etcb
		WHERE etcb.CreditType = 'WIN_LOSS'
			AND etcb.CustomerRID = @sCustomerRid
			AND etcb.CurrCode = @pCurrCode

		BEGIN TRAN t1
		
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
		(
			@sRowID,
		    'WIN_LOSS', -- wType - varchar
		    @pActionType, -- wActionType - varchar
		    @sCurDateTime, -- wCurDateTime - datetime2
			@pAgentCodeIn,
		    @sCustomerRid, -- wCustomerRid - bigint
		    @pAdmissionID, -- wSessionID - bigint
		    @pCurrCode, -- wCurrCode - varchar
		    @pAmount, -- wAmount - numeric
		    isnull(@sCustWinLossBal, 0) + @pAmount, -- wTotSetAmt - numeric
		    '', -- wCompanyCode - varchar
		    @pTranNo, -- wTranNo - bigint
		    N'', -- wRemark - nvarchar
		    @sCurDateTime -- wUpdDt - datetime2
		)

		IF (@sCustBalCnt = 0)
		BEGIN
			INSERT INTO dbo.TelebetCreditBal
			(
				CreditType,
				AgentCodeIn,
				CustomerRID,
				CurrCode,
				Amount,
				UpdDT
			)
			VALUES
			(
			    'WIN_LOSS', -- wType - varchar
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
			SET etcb.Amount = etcb.Amount + @pAmount,
				etcb.UpdDT = @sCurDateTime
			--SELECT *
			FROM dbo.TelebetCreditBal etcb
			WHERE etcb.CreditType = 'WIN_LOSS'
				AND etcb.CustomerRID = @sCustomerRid
				AND etcb.CurrCode = @pCurrCode
		END

		DECLARE @sGameOpCustCnt int
		DECLARE @sGameOpCustWinLossAmt numeric(18, 4)
		DECLARE @sGameOpAmt numeric(18, 4)

		SELECT @sGameOpCustCnt = COUNT(*) 
		FROM RollsMary.dbo.mCustomer mc
		WHERE mc.wAgentCodeIn = @pAgentCodeIn
			AND mc.RowID = @sCustomerRid
			AND mc.wGameOpUserId IS NOT NULL
			
		/*
		IF (@pActionType = 'PLAY_EXIT')
		BEGIN
			DECLARE @sCustWinLossTranRid bigint
			DECLARE @sTotalCustWinLossAmt numeric(18, 4)

			-- Get RollTranRid by sessionID
			SELECT @sRollTranRid = mctl.wRollTranID, @sRollTranNo = CAST(mctl.wRollTranID AS VARCHAR(14))
			FROM dbo.mCustomerTelebetLog mctl
			WHERE mctl.wType = 'CUSTLOG'
				AND mctl.wSessionID = @pAdmissionID
				
			-- Get CustWinLossTran Last record
			SELECT TOP 1 @sCustWinLossTranRid = ecwlt.RowID 
			FROM dbo.eCustWinLossTran ecwlt
			WHERE ecwlt.wRollTranNo = @sRollTranNo
				AND ecwlt.wCurrCode = @pCurrCode
			ORDER BY ecwlt.wDate desc, ecwlt.wStartTime DESC
			
			IF (@sCustWinLossTranRid IS NOT NULL)
			BEGIN
				-- Update CustWinLossTran winloss amount
				UPDATE ecwlt
				SET ecwlt.wWinLoss = @pAmount
				FROM dbo.eCustWinLossTran ecwlt
				WHERE ecwlt.RowID = @sCustWinLossTranRid
			END
			-- Recal RollTran winloss amount
			UPDATE ert
			SET ert.wCustWinLoss = @pAmount
			From dbo.eRollTran ert
			WHERE ert.RowID = @sRollTranRid
			
		END
		*/

		IF (@sGameOpCustCnt = 1 AND @pActionType = 'PLAY_EXIT' AND @sAgentCodein_Vebet <> @pAgentCodeIn)
		BEGIN
			-- Settle WIN_LOSS Balance  
			-- BookCoin 'WIN' no need settle winloss
			IF (@sAgentCodein_BookCoin <> @pAgentCodeIn OR (@sAgentCodein_BookCoin = @pAgentCodeIn AND (isnull(@sCustWinLossBal, 0) + @pAmount) < 0))
			BEGIN
				UPDATE etcb
				SET @sGameOpCustWinLossAmt = etcb.Amount,
					etcb.Amount = 0,
					etcb.UpdDT = @sCurDateTime
				FROM dbo.TelebetCreditBal etcb
				WHERE etcb.CreditType = 'WIN_LOSS'
					AND etcb.AgentCodeIn = @pAgentCodeIn
					AND etcb.CustomerRID = @sCustomerRid
					AND etcb.CurrCode = @pCurrCode
			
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
				VALUES (
					@sRowID,
					'WIN_LOSS', -- wType - varchar
					'SETTLE', -- wActionType - varchar
					@sCurDateTime, -- wCurDateTime - datetime2
					@pAgentCodeIn,
					@sCustomerRid, -- wCustomerRid - bigint
					@pAdmissionID, -- wSessionID - bigint
					@pCurrCode, -- wCurrCode - varchar
					ISNULL(@sGameOpCustWinLossAmt, 0) * - 1, -- wAmount - numeric
					0, -- wTotSetAmt - numeric
					'', -- wCompanyCode - varchar
					@sRowID, -- wTranNo - bigint
					N'結算', -- wRemark - nvarchar
					@sCurDateTime -- wUpdDt - datetime2
					)
			END
			
			-- Settle GAME_OPERATOR Balance (本金)
			UPDATE etcbo
			SET @sGameOpAmt = etcbo.Amount,
				etcbo.Amount = 0,
				etcbo.UpdDT = @sCurDateTime
			FROM dbo.TelebetCreditBal etcbo
			WHERE etcbo.CreditType = 'GAME_OPERATOR'
				AND etcbo.AgentCodeIn = @pAgentCodeIn
				AND etcbo.CustomerRID = @sCustomerRid
				AND etcbo.CurrCode = @pCurrCode
			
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
			VALUES (
				@sRowID,
				'GAME_OPERATOR', -- wType - varchar
				'SETTLE', -- wActionType - varchar
				@sCurDateTime, -- wCurDateTime - datetime2
				@pAgentCodeIn,
				@sCustomerRid, -- wCustomerRid - bigint
				0,
				@pCurrCode, -- wCurrCode - varchar
				ISNULL(@sGameOpAmt, 0) * - 1, -- wAmount - numeric
				0, -- wTotSetAmt - numeric
				'', -- wCompanyCode - varchar
				@sRowID, -- wTranNo - bigint
				N'結算', -- wRemark - nvarchar
				@sCurDateTime -- wUpdDt - datetime2
				)

		END
		
		COMMIT TRAN t1

		---------------------------------------------------------------------------------------------------------
		SET @pErrCode = 0
		SET @pErrMsg = 'Success'

		PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
		PRINT 'Message: ' + @pErrMsg

		RETURN;
	END

	---------------------------------------------------------------------------------------------------------
	
	END TRY

	BEGIN CATCH
		ROLLBACK

		DECLARE @sErrorMsg nvarchar(500)
		SET @sErrorMsg = @vLogInfo + CHAR(13)+CHAR(10) + 'SP ErrorMsg: ' + ERROR_MESSAGE()
	
		EXEC spa.WriteErrorLog 0,
			0,
			N'TelebetWinLossInOut',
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
	--*/
END
GO
