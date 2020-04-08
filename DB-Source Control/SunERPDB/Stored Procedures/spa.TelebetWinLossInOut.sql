SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[TelebetWinLossInOut] (
	/*
		exec dbo.spaTelebetWinLossInOut Null, 1, 'AGENT_EDIT', '1000048634', 'AA0910-0014', 'CNY', 20000, 0, ''
		exec dbo.spaTelebetWinLossInOut 70000, 3, 'PLAY_EXIT', '1000048634', 'AA0910-0016', 'CNY', 150000,  0, ''
		exec dbo.spaTelebetWinLossInOut Null, 622, 'AGENT_EDIT', '1000048634', 'AA0910-0013', 'CNY', -66953, 0, ''

	*/
	@pSessionID BIGINT,
	@pTranNo BIGINT,
	@pActionType VARCHAR(30), --AGENT_EDIT, PLAY_EXIT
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
	
	DECLARE @sRollTranRid BIGINT, @sRollTranNo VARCHAR(14)
	DECLARE @sCustomerRid BIGINT
	DECLARE @sAgentCodeIn varchar(14)
	DECLARE @sCustWinLossBal NUMERIC(18, 4)
	DECLARE @sCheckSuccess CHAR(1)
	DECLARE @vLogInfo VARCHAR(300)

	---------------------------------------------------------------------------------------------------------
	SET @vLogInfo = CONCAT (
			'&pSessionID=', @pSessionID,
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
	FROM RollsMary.dbo.eTelebetFundTran etft
	WHERE etft.wType = 'WIN_LOSS'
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
	FROM RollsMary.dbo.mCustomer mc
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
		FROM RollsMary.dbo.mCustomer mc
		WHERE mc.wAgentCodeIn = @pAgentCodeIn
			AND mc.wTelbCustomerID = @pTelbCustomerID
			AND mc.wStatus = 'A'
	END
	---------------------------------------------------------------------------------------------------------
	--Check credit
	SELECT @sCustWinLossBal = etcb.wAmount
	FROM RollsMary.dbo.eTelebetCustBal etcb
	WHERE etcb.wType = 'WIN_LOSS'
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
	
	-----------------------------------------------------------------------------------
	-- Get TelbBPlay Ratio 
	DECLARE @sTelbBPlayRatio NUMERIC(18,4)
	DECLARE @sRefRowID BIGINT	
	IF isnull(@pSessionID,0)<>0
	BEGIN
		SELECT @sTelbBPlayRatio = ebta.wRatio
		FROM RollsMary.dbo.eBPlayTran ebpt
		INNER JOIN RollsMary.dbo.eBPlayTranAgent ebta
			ON ebpt.RowID = ebta.wBPlayTranRID
				AND ebpt.wAgentCodeIn = ebta.wAgentCodeIn
		WHERE ebpt.wTelbSessionID IS NOT NULL
			AND @pSessionID = ebpt.wTelebetSessionID

		--SELECT @sTelbBPlayRatio = ebta.wRatio
		--FROM dbo.eBPlayTran ebt
		--INNER JOIN dbo.eBPlayTranAgent ebta
		--	ON ebt.RowID = ebta.wBPlayTranRID
		--		AND ebt.wAgentCodeIn = ebta.wAgentCodeIn
		--WHERE ebt.wTelbSessionID IS NOT NULL
		--	AND (
		--		SELECT TOP 1 fs.item
		--		FROM dbo.fnSplit(ebt.wTelbSessionID, '_') fs
		--		) = cast(@pSessionID AS VARCHAR)		
	end
	set @sTelbBPlayRatio=isnull(@sTelbBPlayRatio,0)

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
		FROM RollsMary.dbo.eTelebetCustBal etcb
		WHERE etcb.wType = 'WIN_LOSS'
			AND etcb.wCustomerRid = @sCustomerRid
			AND etcb.wCurrCode = @pCurrCode

		SELECT @sCustWinLossBal = etcb.wAmount
		FROM RollsMary.dbo.eTelebetCustBal etcb
		WHERE etcb.wType = 'WIN_LOSS'
			AND etcb.wCustomerRid = @sCustomerRid
			AND etcb.wCurrCode = @pCurrCode

		BEGIN TRAN t1

		INSERT INTO RollsMary.dbo.eTelebetFundTran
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
		    'WIN_LOSS', -- wType - varchar
		    @pActionType, -- wActionType - varchar
		    @sCurDateTime, -- wCurDateTime - datetime2
		    @sCustomerRid, -- wCustomerRid - bigint
		    @pCurrCode, -- wCurrCode - varchar
		    @pAmount, -- wAmount - numeric
		    isnull(@sCustWinLossBal, 0) + @pAmount, -- wTotSetAmt - numeric
		    '', -- wCompanyCode - varchar
		    @pSessionID, -- wSessionID - bigint
		    @pTranNo, -- wTranNo - bigint
		    N'', -- wRemark - nvarchar
		    @sCurDateTime, -- wUpdDt - datetime2
			@sTelbBPlayRatio
		)

		IF (@sCustBalCnt = 0)
		BEGIN
			INSERT INTO RollsMary.dbo.eTelebetCustBal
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
			SET etcb.wAmount = etcb.wAmount + @pAmount,
				etcb.wUpdDt = @sCurDateTime
			--SELECT *
			FROM RollsMary.dbo.eTelebetCustBal etcb
			WHERE etcb.wType = 'WIN_LOSS'
				AND etcb.wCustomerRid = @sCustomerRid
				AND etcb.wCurrCode = @pCurrCode
		END

		DECLARE @sGameOpCustCnt int
		DECLARE @sGameOpCustWinLossAmt numeric(18, 4)
		DECLARE @sGameOpAmt numeric(18, 4)

		SELECT @sGameOpCustCnt = COUNT(*) 
		FROM RollsMary.dbo.mCustomer mc
		WHERE mc.wAgentCodeIn = @pAgentCodeIn
			AND mc.RowID = @sCustomerRid
			AND mc.wGameOpUserId IS NOT NULL

		IF (@pActionType = 'PLAY_EXIT')
		BEGIN
			DECLARE @sCustWinLossTranRid bigint
			DECLARE @sTotalCustWinLossAmt numeric(18, 4)

			-- Get RollTranRid by sessionID
			SELECT @sRollTranRid = mctl.wRollTranID, @sRollTranNo = CAST(mctl.wRollTranID AS VARCHAR(14))
			FROM RollsMary.dbo.mCustomerTelebetLog mctl
			WHERE mctl.wType = 'CUSTLOG'
				AND mctl.wSessionID = @pSessionID
				
			-- Get CustWinLossTran Last record
			SELECT TOP 1 @sCustWinLossTranRid = ecwlt.RowID 
			FROM RollsMary.dbo.eCustWinLossTran ecwlt
			WHERE ecwlt.wRollTranNo = @sRollTranNo
				AND ecwlt.wCurrCode = @pCurrCode
			ORDER BY ecwlt.wDate desc, ecwlt.wStartTime DESC

			IF (@sCustWinLossTranRid IS NOT NULL)
			BEGIN
				-- Update CustWinLossTran winloss amount
				UPDATE ecwlt
				SET ecwlt.wWinLoss = @pAmount
				FROM RollsMary.dbo.eCustWinLossTran ecwlt
				WHERE ecwlt.RowID = @sCustWinLossTranRid
			END

			-- Recal RollTran winloss amount
			UPDATE ert
			SET ert.wCustWinLoss = @pAmount
			FROM RollsMary.dbo.eRollTran ert
			WHERE ert.RowID = @sRollTranRid

		END

		IF (@sGameOpCustCnt = 1 AND @pActionType = 'PLAY_EXIT' AND @sAgentCodein_Vebet <> @pAgentCodeIn)
		BEGIN
			-- Settle WIN_LOSS Balance  
			-- BookCoin 'WIN' no need settle winloss
			IF (@sAgentCodein_BookCoin <> @pAgentCodeIn OR (@sAgentCodein_BookCoin = @pAgentCodeIn AND (isnull(@sCustWinLossBal, 0) + @pAmount) < 0))
			BEGIN
				UPDATE etcb
				SET @sGameOpCustWinLossAmt = etcb.wAmount,
					etcb.wAmount = 0,
					etcb.wUpdDt = @sCurDateTime
				FROM RollsMary.dbo.eTelebetCustBal etcb
				WHERE wType = 'WIN_LOSS'
					AND etcb.wAgentCodeIn = @pAgentCodeIn
					AND etcb.wCustomerRid = @sCustomerRid
					AND etcb.wCurrCode = @pCurrCode
			
				INSERT INTO RollsMary.dbo.eTelebetFundTran (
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
				VALUES (
					'WIN_LOSS', -- wType - varchar
					'SETTLE', -- wActionType - varchar
					@sCurDateTime, -- wCurDateTime - datetime2
					@sCustomerRid, -- wCustomerRid - bigint
					@pCurrCode, -- wCurrCode - varchar
					ISNULL(@sGameOpCustWinLossAmt, 0) * - 1, -- wAmount - numeric
					0, -- wTotSetAmt - numeric
					'', -- wCompanyCode - varchar
					@pSessionID, -- wSessionID - bigint
					NULL, -- wTranNo - bigint
					N'結算', -- wRemark - nvarchar
					@sCurDateTime, -- wUpdDt - datetime2
					@sTelbBPlayRatio
					)
			END
			
			-- Settle GAME_OPERATOR Balance (本金)
			UPDATE etcbo
			SET @sGameOpAmt = etcbo.wAmount,
				etcbo.wAmount = 0,
				etcbo.wUpdDt = @sCurDateTime
			FROM RollsMary.dbo.eTelebetCustBal etcbo
			WHERE wType = 'GAME_OPERATOR'
				AND etcbo.wAgentCodeIn = @pAgentCodeIn
				AND etcbo.wCustomerRid = @sCustomerRid
				AND etcbo.wCurrCode = @pCurrCode
			
			INSERT INTO RollsMary.dbo.eTelebetFundTran (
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
			VALUES (
				'GAME_OPERATOR', -- wType - varchar
				'SETTLE', -- wActionType - varchar
				@sCurDateTime, -- wCurDateTime - datetime2
				@sCustomerRid, -- wCustomerRid - bigint
				@pCurrCode, -- wCurrCode - varchar
				ISNULL(@sGameOpAmt, 0) * - 1, -- wAmount - numeric
				0, -- wTotSetAmt - numeric
				'', -- wCompanyCode - varchar
				NULL, -- wSessionID - bigint
				NULL, -- wTranNo - bigint
				N'結算', -- wRemark - nvarchar
				@sCurDateTime, -- wUpdDt - datetime2
				@sTelbBPlayRatio
				)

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

	EXEC RollsMary.[spa].[WriteApiLog] @pCompNo = 0,
		@pApiName = N'TelebetWinLossInOut',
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

	DECLARE @sErrorMsg NVARCHAR(500)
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
GO
