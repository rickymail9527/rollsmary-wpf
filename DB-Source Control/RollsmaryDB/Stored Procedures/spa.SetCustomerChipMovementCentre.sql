SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomerChipMovementCentre]
(
	/*
		版面: 電投客人存款及明細
	*/

	@pXMLCustomerChipTran	XML,  
	@pActionType			VARCHAR(20),
	@pMainCompNo			INT,	 
	@pTryRun				CHAR(1), -- Y / N
	@pRtnRowID				BIGINT = 0 OUTPUT,     
	@pGUID					VARCHAR(30) OUTPUT,
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT
)
------------------------------------------------------------------------------
-- OP#6540
------------------------------------------------------------------------------
AS
BEGIN
	SET XACT_ABORT ON; 
	SET NOCOUNT ON;
	/*
	DECLARE @sInsertDataList TABLE
    (
		wSeq INT IDENTITY,
	    RowID bigint,wCompNo int,wCageCodeIn varchar(10),wDate datetime,wCurDateTime datetime2(7),
	    wShift varchar(1),wOrgDate datetime,wCounter varchar(2),wTranType varchar(2),wAgentCodeIn varchar(18),
	    wRefNo nvarchar(15),wChipCode varchar(10),wCashChip numeric(18, 4),wNNChip numeric(18, 4),wCashChip_ToNew numeric(18, 4),
	    wNNChip_ToNew numeric(18, 4),wStoreType varchar(10),wType varchar(10),wRemark nvarchar(500),wStatus varchar(2),
	    wLastSettleDate datetime,wTotSetAmt_Cash numeric(18, 4),wTotSetAmt_NN numeric(18, 4),wPeriodCodeIn varchar(14),wPrtPage int,
	    wPrtRow int,wLinkRefNo nvarchar(15),wGuid varchar(30),wUpdBy bigint,wUpdDt datetime2(7),
	    wGrpTotAmt_Cash numeric(18, 4),wIsInternal varchar(1),wIsInterest varchar(1),wInterestYearMth varchar(6),wAuthBy bigint,
	    wIOURefNo nvarchar(15),wGuidType varchar(15),wCustomerRid bigint,wSettleInstantTranNo varchar(20),wCurrCode varchar(5),
	    wFxRate numeric(12,6),wMonthlyRowID bigint,wToken varchar(40),wIsTransfer varchar(1)        
    )
	SELECT * FROM @sInsertDataList
	RETURN;
	--*/
    DECLARE 
    	@sDocHandleCustomerChipTran	INT,
		@sBeginTranCount			INT
    
	DECLARE
		@sRecCount					INT = 0,
	    @sRuningIndex				INT = 1,
		@sRowID						BIGINT,
		@sCurrCode					VARCHAR(3),
		@sExchangeFxRate			NUMERIC(12,6) = 1,
		@sTotTransferAmt			NUMERIC(18, 4) = 0,
		@sTotTransferDiffCurrAmt	NUMERIC(18, 4) = 0,
		@sXMLStr					NVARCHAR(MAX)			-- For Update Record
	DECLARE
		@sGuid						VARCHAR(30) = dbo.fnGetGuid(@pMainCompNo, 'CCT'),
		@sStoreCard_CustRid			BIGINT,
		@sStoreCard_AgentCodeIn		VARCHAR(14),
		@sRateCard_CustRid			BIGINT,
		@sRateCard_AgentCodeIn		VARCHAR(14)
        
	DECLARE 
		@sCheckSuccess CHAR(1) = 'Y'

	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate        
	--exec [spq].[GetCurrList] '', 'HKD', '', ''
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')

	-------------------------------------------------------------------------
    CREATE TABLE #rtn (
	    RowID			BIGINT,
    	wTable			VARCHAR(50),
        wInputRowID		BIGINT,
        wCageTotal		NUMERIC(18, 4),
        wGrpTotal		NUMERIC(18, 4),
        wGrpAllTotal	NUMERIC(18, 4)        
    )

    CREATE TABLE #sInsertDataList (
		wSeq INT IDENTITY,
	    RowID bigint,wCompNo int,wCageCodeIn varchar(10),wDate datetime,wCurDateTime datetime2(7),
	    wShift varchar(1),wOrgDate datetime,wCounter varchar(2),wTranType varchar(2),wAgentCodeIn varchar(18),
	    wRefNo nvarchar(15),wChipCode varchar(10),wCashChip numeric(18, 4),wNNChip numeric(18, 4),wCashChip_ToNew numeric(18, 4),
	    wNNChip_ToNew numeric(18, 4),wStoreType varchar(10),wType varchar(10),wRemark nvarchar(500),wStatus varchar(2),
	    wLastSettleDate datetime,wTotSetAmt_Cash numeric(18, 4),wTotSetAmt_NN numeric(18, 4),wPeriodCodeIn varchar(14),wPrtPage int,
	    wPrtRow int,wLinkRefNo nvarchar(15),wGuid varchar(30),wUpdBy bigint,wUpdDt datetime2(7),
	    wGrpTotAmt_Cash numeric(18, 4),wIsInternal varchar(1),wIsInterest varchar(1),wInterestYearMth varchar(6),wAuthBy bigint,
	    wIOURefNo nvarchar(15),wGuidType varchar(15),wCustomerRid bigint,wSettleInstantTranNo varchar(20),wCurrCode varchar(5),
	    wFxRate numeric(12,6),wMonthlyRowID bigint,wToken varchar(40),wIsTransfer varchar(1)        
    )

	-------------------------------------------------------------------------
    BEGIN TRY

		-- Keep the Last Trancount
		set @sBeginTranCount=@@trancount

		EXEC sp_xml_preparedocument @sDocHandleCustomerChipTran OUTPUT, @pXMLCustomerChipTran

		SELECT
			wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
    		*
		INTO
    		#sCustomerChipTran
		FROM OPENXML (@sDocHandleCustomerChipTran, 'DataSet/Record', 1)
		WITH (
			wRecType VARCHAR(1), wFmCurrCode VARCHAR(3), wToCurrCode VARCHAR(3), wExchangeFxRate NUMERIC(12,6),

			RowID bigint,wCompNo int,wCageCodeIn varchar(10),wDate datetime,wCurDateTime datetime2(7),
			wShift varchar(1),wOrgDate datetime,wCounter varchar(2),wTranType varchar(2),wAgentCodeIn varchar(18),
			wRefNo nvarchar(15),wChipCode varchar(10),wCashChip numeric(18, 4),wNNChip numeric(18, 4),wCashChip_ToNew numeric(18, 4),
			wNNChip_ToNew numeric(18, 4),wStoreType varchar(10),wType varchar(10),wRemark nvarchar(500),wStatus varchar(2),
			wLastSettleDate datetime,wTotSetAmt_Cash numeric(18, 4),wTotSetAmt_NN numeric(18, 4),wPeriodCodeIn varchar(14),wPrtPage int,
			wPrtRow int,wLinkRefNo nvarchar(15),wGuid varchar(30),wUpdBy bigint,wUpdDt datetime2(7),
			wGrpTotAmt_Cash numeric(18, 4),wIsInternal varchar(1),wIsInterest varchar(1),wInterestYearMth varchar(6),wAuthBy bigint,
			wIOURefNo nvarchar(15),wGuidType varchar(15),wCustomerRid bigint,wSettleInstantTranNo varchar(20),wCurrCode varchar(5),
			wFxRate numeric(12,6),wMonthlyRowID bigint,wToken varchar(40),wIsTransfer varchar(1)
		)
		
		-- Get Transfer card code
		SELECT TOP 1 @sStoreCard_AgentCodeIn = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'CUSTCHIP_EXCHANGE_CARD_AGENT'
		SELECT TOP 1 @sStoreCard_CustRid = CAST((CASE WHEN (mst.wValue = '') THEN '0' ELSE mst.wValue END) AS BIGINT) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'CUSTCHIP_EXCHANGE_CARD_CUSTRID'
		SELECT TOP 1 @sRateCard_AgentCodeIn = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'RATE_CARD_AGENT'
		SELECT TOP 1 @sRateCard_CustRid = CAST((CASE WHEN (mst.wValue = '') THEN '0' ELSE mst.wValue END) AS BIGINT) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'RATE_CARD_CUSTRID'
		
		/* For Test
			--33000000010049 (交收卡 - 客人)
			--33000000010050 (RATE卡 - 匯差)

			SET @sStoreCard_CustRid = 33000000010049
			SET @sStoreCard_AgentCodeIn = '3300020031'
			SET @sRateCard_CustRid = 33000000010050
			SET @sRateCard_AgentCodeIn = '3300020031'
		*/
		-------------------------------------------------------------------------
		-- Checking
		IF (ISNULL(@sStoreCard_AgentCodeIn, '') = '' 
			OR ISNULL(@sStoreCard_CustRid, 0) = 0 
			OR ISNULL(@sRateCard_AgentCodeIn, '') = '' 
			OR ISNULL(@sRateCard_CustRid, 0) = 0
		)
		BEGIN 
			SET @sCheckSuccess = 'N'
			SET @pErrCode = '999'
			SET @pErrMsg = N'Missing Transfer card.'
		END
        
		IF (
			SELECT COUNT(1)
			FROM #sCustomerChipTran scct
			GROUP BY scct.wCompNo,
				scct.wRecType
			HAVING COUNT(1) > 1
		) > 0
		BEGIN
			SET @sCheckSuccess = 'N'
			SET @pErrCode = '999'
			SET @pErrMsg = N'Invalid data model.'
		END

		IF (
		SELECT COUNT(1)
		FROM #sCustomerChipTran scct
		INNER JOIN dbo.mCustomerBal mcb
			ON mcb.wCustomerRID = scct.wCustomerRid
			AND mcb.wCurrCode = scct.wCurrCode
		WHERE scct.wRecType = 'D'
			AND scct.wTranType = 'CR'
			AND scct.wStoreType = 'WIN'
			AND (scct.wCashChip - mcb.wChip_Win) < 0
		) > 0
		BEGIN
			SET @sCheckSuccess = 'N'
			SET @pErrCode = '999'
			SET @pErrMsg = N'Over withdrawal.'
		END

		IF (
		SELECT COUNT(1)
		FROM #sCustomerChipTran scct
		INNER JOIN dbo.mCustomerBal mcb
			ON mcb.wCustomerRID = scct.wCustomerRid
			AND mcb.wCurrCode = scct.wCurrCode
		WHERE scct.wRecType = 'D'
			AND scct.wTranType = 'CR'
			AND scct.wStoreType <> 'WIN'
			AND (scct.wCashChip - mcb.wChip_Store) < 0
		) > 0
		BEGIN
			SET @sCheckSuccess = 'N'
			SET @pErrCode = '999'
			SET @pErrMsg = N'Over withdrawal.'
		END
		-------------------------------------------------------------------------
		IF (@sCheckSuccess = 'Y')
		BEGIN 
			IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN
			END

			IF (@pActionType = 'DEPOSIT')
			BEGIN
				-- Action: Deposit
				INSERT INTO #sInsertDataList
					( RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
					 wAgentCodeIn, wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
					 wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
					 wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
					 wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, 
					 wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer
					)
				SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
					wAgentCodeIn, wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
					wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
					wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, @sGuid AS wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
					wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, 
					wSettleInstantTranNo, cct.wCurrCode, tcr.wFxRate, wMonthlyRowID, wToken, wIsTransfer
				FROM #sCustomerChipTran cct
				LEFT JOIN #tmpCurrRate tcr
					ON cct.wCurrCode = tcr.wCurrCode
				WHERE wRecType = 'H'
			END
			ELSE
			BEGIN 
				SELECT @sCurrCode = wCurrCode,
					@sExchangeFxRate = wExchangeFxRate
				FROM #sCustomerChipTran
				WHERE wRecType = 'H'

				SELECT @sRecCount = COUNT(1) FROM #sCustomerChipTran;
				WHILE @sRuningIndex <= @sRecCount 
				BEGIN
					DECLARE 
						@sCurRecType CHAR(1),
						@sCurCompNo INT,
						@sCurCurrCode VARCHAR(3),
						@sCurCashChip NUMERIC(18, 4)

					-- WHEN wCompNo = @pMainCompNo = 提錢走
					-- WHEN wCompNo <> @pMainCompNo = 需要飛數
					SELECT 
						@sCurRecType = wRecType,
						@sCurCompNo = wCompNo,
						@sCurCurrCode = wCurrCode,
						@sCurCashChip = wCashChip
					FROM #sCustomerChipTran
					WHERE wRowNum = @sRuningIndex

					IF (@sCurRecType = 'D')
					BEGIN
						IF (@sCurCompNo <> @pMainCompNo)
						BEGIN 
							INSERT INTO #sInsertDataList 
							( RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
								wAgentCodeIn, 
								wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
								wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
								wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
								wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, 
								wCustomerRid, 
								wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer
							)
							SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
								wAgentCodeIn, 
								wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
								wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
								wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, @sGuid AS wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
								'Y', wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, 
								wCustomerRid, 
								wSettleInstantTranNo, cct.wCurrCode, tcr.wFxRate, wMonthlyRowID, wToken, wIsTransfer
							FROM #sCustomerChipTran cct
							LEFT JOIN #tmpCurrRate tcr
								ON cct.wCurrCode = tcr.wCurrCode
							WHERE wRowNum = @sRuningIndex
					
							INSERT INTO #sInsertDataList 
							( RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
								wAgentCodeIn, 
								wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
								wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
								wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
								wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, 
								wCustomerRid, 
								wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer
							)
							SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, 'CS', 
								CASE WHEN (@sCurrCode <> @sCurCurrCode) THEN @sRateCard_AgentCodeIn ELSE @sStoreCard_AgentCodeIn END, 
								wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
								wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
								wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, @sGuid AS wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
								'Y', wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, 
								CASE WHEN (@sCurrCode <> @sCurCurrCode) THEN @sRateCard_CustRid ELSE @sStoreCard_CustRid END, 
								wSettleInstantTranNo, cct.wCurrCode, tcr.wFxRate, wMonthlyRowID, wToken, wIsTransfer
							FROM #sCustomerChipTran cct
							LEFT JOIN #tmpCurrRate tcr
								ON cct.wCurrCode = tcr.wCurrCode
							WHERE wRowNum = @sRuningIndex

							IF (@sCurrCode <> @sCurCurrCode)
							BEGIN 
								SET @sTotTransferDiffCurrAmt = @sTotTransferDiffCurrAmt + (@sCurCashChip * @sExchangeFxRate)
							END
							ELSE
							BEGIN
								SET @sTotTransferAmt = @sTotTransferAmt + @sCurCashChip
							END	
						END
						ELSE IF (@sCurCompNo = @pMainCompNo AND @sCurrCode <> @sCurCurrCode)
						BEGIN
							INSERT INTO #sInsertDataList 
							( RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
								wAgentCodeIn, 
								wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
								wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
								wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
								wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, 
								wCustomerRid, 
								wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer
							)
							SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
								@sRateCard_AgentCodeIn, 
								wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
								wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
								wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, @sGuid AS wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
								'Y', wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, 
								@sRateCard_CustRid, 
								wSettleInstantTranNo, cct.wCurrCode, tcr.wFxRate, wMonthlyRowID, wToken, wIsTransfer
							FROM #sCustomerChipTran cct
							LEFT JOIN #tmpCurrRate tcr
								ON cct.wCurrCode = tcr.wCurrCode
							WHERE wRowNum = @sRuningIndex
					
							INSERT INTO #sInsertDataList 
							( RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
								wAgentCodeIn, 
								wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
								wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
								wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
								wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, 
								wCustomerRid, 
								wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer
							)
							SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, 'CS', 
								wAgentCodeIn, 
								wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
								wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
								wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, @sGuid AS wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
								'Y', wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, 
								wCustomerRid, 
								wSettleInstantTranNo, cct.wCurrCode, tcr.wFxRate, wMonthlyRowID, wToken, wIsTransfer
							FROM #sCustomerChipTran cct
							LEFT JOIN #tmpCurrRate tcr
								ON cct.wCurrCode = tcr.wCurrCode
							WHERE wRowNum = @sRuningIndex

					
							SET @sTotTransferDiffCurrAmt = @sTotTransferDiffCurrAmt + (@sCurCashChip * @sExchangeFxRate)
						END
					END 

					SET @sRuningIndex = @sRuningIndex + 1;
				END
				--
				IF (@sTotTransferAmt > 0 OR @sTotTransferDiffCurrAmt > 0)
				BEGIN
					DECLARE @sCashChipAmt NUMERIC(18, 4)
					SET @sCashChipAmt = CASE WHEN (@sTotTransferAmt <> 0) THEN @sTotTransferAmt 
											 WHEN (@sTotTransferDiffCurrAmt <> 0) THEN @sTotTransferDiffCurrAmt
											 ELSE 0 END

					-- From StoreCard
					INSERT INTO #sInsertDataList 
					( RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
						wAgentCodeIn, 
						wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
						wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
						wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
						wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, 
						wCustomerRid, 
						wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer
					)
					SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, 'CR', 
						CASE WHEN (@sTotTransferDiffCurrAmt > 0) THEN @sRateCard_AgentCodeIn ELSE @sStoreCard_AgentCodeIn END,  
						wRefNo, wChipCode, @sCashChipAmt, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
						wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
						wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, @sGuid AS wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
						'Y', wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, 
						CASE WHEN (@sTotTransferDiffCurrAmt > 0) THEN @sRateCard_CustRid ELSE @sStoreCard_CustRid END, 
						wSettleInstantTranNo, cct.wCurrCode, tcr.wFxRate, wMonthlyRowID, wToken, wIsTransfer
					FROM #sCustomerChipTran cct
					LEFT JOIN #tmpCurrRate tcr
						ON cct.wCurrCode = tcr.wCurrCode
					WHERE wRecType = 'H'

					-- To Customer
					INSERT INTO #sInsertDataList 
					( RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
						wAgentCodeIn, 
						wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
						wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
						wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
						wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, 
						wCustomerRid, 
						wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer
					)
					SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, 'CS', 
						wAgentCodeIn, 
						wRefNo, wChipCode, @sCashChipAmt, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
						wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
						wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, @sGuid AS wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
						'Y', wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, 
						wCustomerRid, 
						wSettleInstantTranNo, cct.wCurrCode, tcr.wFxRate, wMonthlyRowID, wToken, wIsTransfer
					FROM #sCustomerChipTran cct
					LEFT JOIN #tmpCurrRate tcr
						ON cct.wCurrCode = tcr.wCurrCode
					WHERE wRecType = 'H'
				END

				-- 最後提取金額
				INSERT INTO #sInsertDataList 
				( RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
					wAgentCodeIn, 
					wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
					wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
					wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
					wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, 
					wCustomerRid, 
					wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer
				)
				SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
					wAgentCodeIn, 
					wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
					wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
					wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, @sGuid AS wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
					wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, 
					wCustomerRid, 
					wSettleInstantTranNo, cct.wCurrCode, tcr.wFxRate, wMonthlyRowID, wToken, wIsTransfer
				FROM #sCustomerChipTran cct
				LEFT JOIN #tmpCurrRate tcr
					ON cct.wCurrCode = tcr.wCurrCode
				WHERE wRecType = 'H'

			END
	
			--For Update Field wDate DateTime Format to Date Format Example: 2014-12-19 10:23:52.500 To 2014-12-19 00:00:00.000(跟eCompShit For 保險用)
			UPDATE chip
			SET wDate = ecs.wDate
			FROM #sInsertDataList chip
			INNER JOIN eCompShift ecs
				ON chip.wCompNo = ecs.wCompNo
			WHERE chip.wDate != DATEADD(dd, 0, DATEDIFF(dd, 0, chip.wDate))
				AND chip.wDate BETWEEN ecs.wStartDateTime AND CASE WHEN ecs.wEndDateTime IS NULL THEN DATEADD(HOUR, 8, 
										GETUTCDATE()) ELSE ecs.wEndDateTime END
	
			-- Insert to CustomerChipTran 
			IF (@pTryRun <> 'Y')
			BEGIN 
				SELECT @sXMLStr = (
				SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
					wAgentCodeIn, wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
					wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, 
					wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, @sGuid AS wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, 
					wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, 
					wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, wIsTransfer
				FROM #sInsertDataList
				FOR XML RAW('Record'), ROOT('DataSet')
				);

				EXEC spa.SetCustomerChipTran 
					@pXML = @sXMLStr, -- xml
					@pActionType = 'I', -- char(1)
					@pMainCompNo = @pMainCompNo, -- int
					@pNonceToken = '', -- varchar(64)
					@pRtnTable = 'N', -- char(1)
					@pRtnRowID = @sRowID OUTPUT, -- bigint
					@pErrCode = @pErrCode OUTPUT, -- int
					@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

				SELECT TOP 1
					@pGUID = @sGuid,
					@pRtnRowID = ecct.RowID
				FROM dbo.eCustomerChipTran ecct
				WHERE ecct.wGuid = @sGuid
					AND ecct.wIsInternal = 'N'
			END

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				COMMIT;
			END		
	
		END
		--Preview result 
		SELECT wSeq, RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
			wAgentCodeIn, wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, 
			wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow, 
			wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy
			, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken, 
			wIsTransfer
		FROM #sInsertDataList
		ORDER BY wSeq DESC

    END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT

    END CATCH
	
	IF OBJECT_ID('tempdb..#rtn') IS NOT NULL
		DROP TABLE #rtn
END
GO
