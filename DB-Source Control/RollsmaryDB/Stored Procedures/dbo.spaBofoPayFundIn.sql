SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spaBofoPayFundIn] (
	/*
		exec dbo.spaBofoPayFundIn 1000048634, '#000111000111000', 10000, '', ''
	*/
	@pAgentCodeIn varchar(14),
	@pBofoPayTranNo varchar(30),
	@pBofoPayAmt numeric(18, 4),
	@pRtnCode VARCHAR(4) OUTPUT,
	@pMessage NVARCHAR(500) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE @sOrgDate date
	DECLARE @sCurDateTime datetime2(7)
	DECLARE @sBoFoPayCardCodeIn varchar(14)
	DECLARE @sDate date, @sShift char(1), @sPeriodCodeIn varchar(14), @sYearMth varchar(6)
	DECLARE @vLogInfo VARCHAR(300)
	DECLARE @sRID bigint
	DECLARE @sFxRate numeric(12, 6)
	---------------------------------------------------------------------------------------------------------

	SET @sOrgDate = CONVERT(date, getdate())
	SET @sCurDateTime = GETDATE()

	SELECT TOP 1 @sBoFoPayCardCodeIn = st.wValue FROM mSysTable st
	WHERE st.wItemCode = 'BOFOPAY_CARD' 

	SELECT TOP 1 @sDate = ecs.wDate, @sShift = ecs.wShift FROM dbo.eCompShift ecs
	WHERE ecs.wEndDateTime IS NULL
	AND ecs.wCompNo = 95

	SELECT TOP 1 @sPeriodCodeIn = msp.wPeriodCodeIn, @sYearMth = msp.wYear + msp.wMonth FROM dbo.mSettlePeriod msp
	WHERE msp.wCompNo = 95
	AND @sCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	SELECT TOP 1 @sFxRate = fn.wFxRate 
	from dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '') fn
	WHERE fn.wCurr = 'CNY'
	---------------------------------------------------------------------------------------------------------
	SET @vLogInfo = CONCAT (
			'pAgentCodeIn=', @pAgentCodeIn,
			'&pBofoPayTranNo=', @pBofoPayTranNo,
			'&pBofoPayAmt=', @pBofoPayAmt
			);
	---------------------------------------------------------------------------------------------------------
	BEGIN TRAN t1

	--Insert bofoPay log
	INSERT INTO dbo.eBofoPayTranLog
	(
	    wCurDateTime,
	    wAgentCodeIn,
	    wBofoPayTranNo,
	    wCurrCode,
	    wAmount
	)
	VALUES
	(
	    @sCurDateTime, -- wCurDateTime - datetime2
	    @pAgentCodeIn, -- wAgentCodeIn - varchar
	    @pBofoPayTranNo, -- wBofoPayTranNo - varchar
	    'CNY', -- wCurrCode - varchar
	    @pBofoPayAmt -- wAmount - decimal
	)
	
	---------------------------------------------------------------------------------------------------------
	--Insert eChiptran - Agent
	EXEC spaGetRowID 95, 'eChipTran', 1, @rtn = @sRID output;
	INSERT INTO dbo.eChipTran (
		RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime,					-- 1
		wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, 				-- 2
		wDepositor, wRefNo, wChipCode, wCashChip, wNNChip, 					-- 3
		wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wSysRemark, 		-- 4
		wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 	-- 5
		wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, 				-- 6
		wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 			-- 7
		wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, 		-- 8
		wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, 	-- 9
		wIsTransfer, wLocGrpTotAmt_Cash										-- 10
	)
	VALUES (
		@sRID, 95, '9500000001', @sDate, @sCurDateTime,						-- 1
		@sShift, @sOrgDate, '1', 'CS', @pAgentCodeIn, 						-- 2
		N'', NULL, 'HKD', @pBofoPayAmt, 0, 									-- 3
		0, 0, 'STORE_C', 'B', N'', 											-- 4
		N'寶付', 'O', NULL, 0, 0, 											-- 5
		@sPeriodCodeIn, 0, 0, NULL, @pBofoPayTranNo, 						-- 6
		1000000124, @sCurDateTime, 0, 'N', 'N', 							-- 7
		NULL, NULL, NULL, NULL, NULL, 										-- 8
		NULL, 'CNY', @sFxRate, NULL, NULL, 									-- 9
		'N', NULL															-- 10
	)

	---------------------------------------------------------------------------------------------------------
	--Insert eChiptran - Bofo store card
	EXEC spaGetRowID 95, 'eChipTran', 1, @rtn = @sRID output;
	INSERT INTO dbo.eChipTran (
		RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime,					-- 1
		wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, 				-- 2
		wDepositor, wRefNo, wChipCode, wCashChip, wNNChip, 					-- 3
		wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wSysRemark, 		-- 4
		wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 	-- 5
		wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, 				-- 6
		wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 			-- 7
		wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, 		-- 8
		wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, 	-- 9
		wIsTransfer, wLocGrpTotAmt_Cash										-- 10
	)
	VALUES (
		@sRID, 95, '9500000001', @sDate, @sCurDateTime,						-- 1
		@sShift, @sOrgDate, '1', 'CR', @sBoFoPayCardCodeIn, 				-- 2
		N'', NULL, 'HKD', @pBofoPayAmt, 0, 									-- 3
		0, 0, 'STORE_C', 'B', N'', 											-- 4
		N'寶付', 'O', NULL, 0, 0, 											-- 5
		@sPeriodCodeIn, 0, 0, NULL, @pBofoPayTranNo, 						-- 6
		1000000124, @sCurDateTime, 0, 'N', 'N', 							-- 7
		NULL, NULL, NULL, NULL, NULL, 										-- 8
		NULL, 'CNY', @sFxRate, NULL, NULL, 									-- 9
		'N', NULL															-- 10
	)

	COMMIT TRAN t1

	---------------------------------------------------------------------------------------------------------
	SET @pRtnCode = '0001'
	SET @pMessage = 'Success'

	PRINT 'RtnCode: ' + CAST(@pRtnCode AS VARCHAR(20))
	PRINT 'Message: ' + @pMessage

	GOTO SPReturn;

RETURN;

SPReturn:

EXEC [spa].[WriteApiLog] @pCompNo = 0,
	@pApiName = N'BofoPayTran',
	@pQueryStr = 'Insert',
	@pPostData = @vLogInfo,
	@pTranType = 'O',
	@pSrc = 'Rollex',
	@pResponse = @pMessage,
	@pFailCnt = 0,
	@pReferRID = 0,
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
		N'BofoPayTran',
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
