SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTelebetWalletCashout] (
    @pXML XML,
	@pMainCompNo INT,
	@pMainCageCodeIn VARCHAR(14),
	@pMainCounter VARCHAR(2),
	@pNonceToken VARCHAR(64),
	@pUpdBy BIGINT,
	@pAuthBy BIGINT,
	@pTryRun CHAR(1) = 'Y',
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT,
	@pUUID VARCHAR(30) OUTPUT

	/*
	exec [spa].[SetTelebetWalletCashout] 
	'<DataSet>
		<Record RowID="0" CompNo="10" CageCodeIn="1000000001" CageDate="2015-10-05 00:00:00.000000" CageShift="1" CrtTimestamp="2018-05-14 10:24:08.298565" AgentCodeIn="1000031235" TranType="CR" ActionType="CASH_OUT" StoreType="CAPITAL" CapitalType="" CurrCode="CNY" Ratio="88.0000" Amount="500000" AmountC="0" AmountS="0" AmountI="0" AmountCI="0" AmountMI="0" SysStatus="O" Remark="" UUID="" UUIDChipB="" UUIDMarker="" UpdBy="1000000000" AuthBy="0" UpdDT="2018-05-14 10:26:00.203966" RecordState="I" />
	 </DataSet>',
	10, '1000000001', '1', null, 1000000000, 0, 'Y', 0, '', ''
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	
	--DECLARE	@RtnResult AS TABLE (
	--		 TranID INT,
	--		 DtlID INT,
	--		 TranSeq INT,
	--		 TranSubSeq INT,
	--		 TransferTranType VARCHAR(6),
	--		 TranType VARCHAR(6),
	--		 TransferType VARCHAR(20),
	--		 TranAmtType VARCHAR(10),
	--		 StoreType VARCHAR(10),
	--		 RefNo VARCHAR(20),
	--		 RowID BIGINT,
	--		 TranAgentCodeIn VARCHAR(14),
	--		 TranAgentCode NVARCHAR(20),
	--		 TranAgentCode_Display NVARCHAR(30),
	--		 RelateAgentCodeIn VARCHAR(14),
	--		 RelateAgentCode NVARCHAR(20),
	--		 CompNo INT,
	--		 CompCName NVARCHAR(20),
	--		 LocationGrp VARCHAR(15),
	--		 CageCodeIn VARCHAR(14),
	--		 CageCName NVARCHAR(30),
	--		 CounterCd VARCHAR(2),
	--		 CurrCode VARCHAR(3),
	--		 CrtTimestamp DATETIME2,
	--		 Remark NVARCHAR(1500),
	--		 SysRemark NVARCHAR(1500),
	--		 IsInternalTran CHAR(1),
	--		 Amount NUMERIC(18, 4),
	--		 AmountHKD NUMERIC(18, 4),
	--		 FxRate NUMERIC(12, 6),
	--		 FxRateToHKD NUMERIC(12, 6),
	--		 Penalty NUMERIC(18, 4),
	--		 PenaltyHKD NUMERIC(18, 4),
	--		 ActionStatus CHAR(1),
	--		 CustomerRID BIGINT,
	--		 Customer NVARCHAR(50),
	--		 PrtPage INT
	--		);
	--	SELECT * FROM  @RtnResult	RETURN
	

	--因為涉及到SetTransferCentre的Return，所以這個temp table暫時用帶w
	DECLARE	@Result AS TABLE (
			 TranID INT,
			 DtlID INT,
			 wTranSeq INT,
			 wTranSubSeq INT,
			 wTransferTranType VARCHAR(6),
			 wTranType VARCHAR(6),
			 wTransferType VARCHAR(20),
			 wType VARCHAR(10),
			 wStoreType VARCHAR(10),
			 wRefNo VARCHAR(20),
			 RowID BIGINT,
			 wTranAgentCodeIn VARCHAR(14),
			 wTranAgentCode NVARCHAR(20),
			 wTranAgentCode_Display NVARCHAR(30),
			 wRelateAgentCodeIn VARCHAR(14),
			 wRelateAgentCode NVARCHAR(20),
			 wCompNo INT,
			 wCompCName NVARCHAR(20),
			 wLocationGrp VARCHAR(15),
			 wCageCodeIn VARCHAR(14),
			 wCageCName NVARCHAR(30),
			 wCounter VARCHAR(2),
			 wCurrCode VARCHAR(3),
			 wCurDateTime DATETIME2,
			 wRemark NVARCHAR(1500),
			 wSysRemark NVARCHAR(1500),
			 wIsInternalTran CHAR(1),
			 wAmount NUMERIC(18, 4),
			 wAmountHKD NUMERIC(18, 4),
			 wFxRate NUMERIC(12, 6),
			 wFxRateToHKD NUMERIC(12, 6),
			 wPenalty NUMERIC(18, 4),
			 wPenaltyHKD NUMERIC(18, 4),
			 wAction CHAR(1),
			 wCustomerRID BIGINT,
			 wCustomer NVARCHAR(50),
			 wPrtPage INT
			);

	DECLARE 
		@sBeginTranCount INT = 0,
		@sRunIndex INT = 1,
		@sRunCnt INT = 0,
		@sEasyBetStoreCardAgentCodeIn VARCHAR(14) = '',
		@sUUID VARCHAR(30) = RollsMary.dbo.fnGetGuid(@pMainCompNo,'TWO'),
		@sXMLStr NVARCHAR(MAX) = ''

	DECLARE 
		@sAgentCodeIn VARCHAR(14),
		@sRealAmount NUMERIC(18, 4) = 0,
		@sRealAmountCash NUMERIC(18, 4) = 0,
		@sRealAmountMarker NUMERIC(18, 4) = 0,
		@sRealAmountWin NUMERIC(18, 4) = 0,
		@sCurrCode varchar(3),
		@sRemark NVARCHAR(2000),
		@sCustomerRID BIGINT,
		@sCustomerCName NVARCHAR(50),
		@sAgentCodeIn_A VARCHAR(14),
		@sAgentCodeIn_B VARCHAR(14),
		@sRatio NUMERIC(18,4) = 0,
		@sCalRatio NUMERIC(18,4) = 0,

		@sAgentCode_Display NVARCHAR(30),
		@sEasyBetStoreCardAgent_Display NVARCHAR(30),

		@sTotalWalletAmt NUMERIC(18, 4),
		@sTotalWalletAmtMarker NUMERIC(18, 4),
		@sTotalWalletAmtWin NUMERIC(18, 4),
		@sTotalWalletAmtC NUMERIC(18, 4),
		@sTotalWalletAmtS NUMERIC(18, 4),
		@sTotalWalletAmtI NUMERIC(18, 4),
		@sTotalWalletAmtCI NUMERIC(18, 4),
		@sTotalWalletAmtMI NUMERIC(18, 4),
		@sXMLStr_ChipTranMTBFundInSource NVARCHAR(MAX)			--ChipTranMTBFundInSource XML

	DECLARE @vDataSet_SetTelebetWalletCashout TABLE(
        AgentCodeIn VARCHAR(14),
		Amount NUMERIC(18, 4),
		CurrCode VARCHAR(3),
		Remark NVARCHAR(1500),
		Ratio NUMERIC(18, 4),
		
		AmountCash NUMERIC(18, 4),
		AmountMarker NUMERIC(18, 4),
		AmountWin NUMERIC(18, 4)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetTelebetWalletCashout
	(
	    AgentCodeIn,
		Amount,
		CurrCode,
		Remark,
		Ratio,
		AmountCash,
		AmountMarker,
		AmountWin
	)
	SELECT
		AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
		Amount = T.tmp.value('@Amount', 'NUMERIC(18,4)'),
		CurrCode = T.tmp.value('@CurrCode', 'VARCHAR(3)'),
		Remark = T.tmp.value('@Remark', 'NVARCHAR(1500)'),
		Ratio = T.tmp.value('@Ratio', 'NUMERIC(18,4)'),
		AmountCash = T.tmp.value('@AmountCash', 'NUMERIC(18,4)'),
		AmountMarker = T.tmp.value('@AmountMarker', 'NUMERIC(18,4)'),
		AmountWin = T.tmp.value('@AmountWin', 'NUMERIC(18,4)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)

    SELECT @pErrCode = 0, @pErrMsg = '';

    --SELECT * FROM @vDataSet_SetTelebetWalletCashout vdsstwc
	BEGIN TRY
		SELECT @sAgentCodeIn = AgentCodeIn ,
			   @sRealAmount = Amount ,
			   @sCurrCode = CurrCode ,
			   @sRemark = Remark,
			   @sRatio = Ratio,
			   @sRealAmountCash = AmountCash,
			   @sRealAmountMarker = AmountMarker,
			   @sRealAmountWin = AmountWin,
			   @sCalRatio = (1 - (Ratio/ 100))
		FROM @vDataSet_SetTelebetWalletCashout
		
		IF (@sRatio != 0)
		BEGIN
			SET @pErrCode = 002
			SET @pErrMsg = N'佔成錯誤'
			RETURN;
		END

		SELECT 
			@sTotalWalletAmt = SUM(twb.Amount),
			@sTotalWalletAmtMarker = SUM(twb.AmountS + twb.AmountI + twb.AmountCI + twb.AmountMI),
			@sTotalWalletAmtWin = SUM(IIF(twb.StoreType = 'WIN', twb.AmountC, 0)),
			@sTotalWalletAmtC = SUM(twb.AmountC),
			@sTotalWalletAmtS = SUM(twb.AmountS),
			@sTotalWalletAmtI = SUM(twb.AmountI),
			@sTotalWalletAmtCI = SUM(twb.AmountCI),
			@sTotalWalletAmtMI = SUM(twb.AmountMI)
		FROM dbo.TelebetWalletBal twb
		WHERE twb.AgentCodeIn = @sAgentCodeIn
			AND twb.CurrCode = @sCurrCode
			AND twb.Ratio = @sRatio


		IF ( ISNULL(@sTotalWalletAmt, 0) < @sRealAmount) OR (ISNULL(@sTotalWalletAmtC, 0) < @sRealAmountCash) OR ((ISNULL(@sTotalWalletAmtMarker, 0)) < @sRealAmountMarker) OR ((ISNULL(@sTotalWalletAmtWin, 0)) < @sRealAmountWin)
		BEGIN
			SET @pErrCode = 001
			SET @pErrMsg = N'錢包餘額不足'
			RETURN;
		END

		IF (@sRealAmount != (@sRealAmountCash+@sRealAmountMarker+@sRealAmountWin)) 
		BEGIN
			SET @pErrCode = 003
			SET @pErrMsg = N'提點數目有誤'
			RETURN;
		END

		-------------------------------------------------------------------------------
		CREATE TABLE #sChipTranMTBFundInSource ( 
			[wRunID] BIGINT,
			[RowID] bigint, 
			[wCompNo] int, 
			[wCageCodeIn] varchar(14), 
			[wCurDateTime] datetime2(7), 
			[wAgentCodeIn] varchar(14), 
			[wBatchGuid] varchar(30), 
			[wGuid] varchar(30), 
			[wRefRid] bigint, 
			[wRefNo] varchar(50), 
			[wType] varchar(20), 
			[wTranType] varchar(5), 
			[wCurrCode] varchar(3), 
			[wRatio] decimal(18,4), 
			[wAmount] decimal(18,4), 
			[wTotSetAmt] decimal(18,4), 
			[wSourceType] varchar(15), 
			[wStatus] char(1), 
			[wRemark] nvarchar(200), 
			[wCurrCode_Org] varchar(3), 
			[wFxRate] decimal(12,6), 
			[wCompNo_Org] int, 
			[wCageCodeIn_Org] varchar(14), 
			[wAgentCodeIn_Org] varchar(14), 
			[wAmount_Org] decimal(18,4), 
			[wSettleRid] bigint, 
			[wTotSetAmt_Org] decimal(18,4),

			[wRtnAmt] decimal(18,4), 
			[wRtnAmt_Org] decimal(18,4),
			[wRollType] VARCHAR(5)
		)

		-------------------------------------------------------------------------------
		Create table #sCurrList
		(	
			wCurr varchar(3),
			wCName nvarchar(20),
			wEName nvarchar(20),
			wFxRate NUMERIC(12,6) default 0,
			wFxRateDivide numeric(12,6) default 0,
			wToCurr varchar(3)		
		);

		Insert into #sCurrList (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
		EXEC RollsMary.dbo.spqGetCurrList '', 'HKD', '', '';	

		-------------------------------------------------------------------------------
		-- Group by Location
		;WITH cteDefaultCage AS (
			SELECT * FROM RollsMary.dbo.mSysTable WHERE wItemCode LIKE '%DEFAULT_TRANSFER_%'
		)
		SELECT mc.wCompNo AS wCompNo_Fm,
		mc.wCName AS wCName_Fm,
		mc.wLocation,
		0 AS wCompNo ,
		CONVERT(NVARCHAR(30),'') AS wCName,
		dc.wValue AS wCageCodeIn
		INTO #sTranferCompMap
		FROM RollsMary.dbo.mCompany mc 
		INNER JOIN cteDefaultCage dc
		ON dc.wItemCode = 'DEFAULT_TRANSFER_' + UPPER(mc.wLocationGrp)
	
		UPDATE tcm SET
		tcm.wCompNo = mc.wCompNo,
		tcm.wCName = mc2.wCName
		FROM #sTranferCompMap tcm
		INNER JOIN RollsMary.dbo.mCage mc
		ON mc.wCageCodeIn = tcm.wCageCodeIn
		INNER JOIN RollsMary.dbo.mCompany mc2
		ON mc.wCompNo = mc2.wCompNo 	
		-------------------------------------------------------------------------------
		---
		SELECT @sAgentCodeIn_A = mst.wValue FROM RollsMary.dbo.mSysTable mst WHERE mst.wItemCode = 'EASYBET_STORE_CARD'
		--SELECT @sAgentCodeIn_B = mst.wValue FROM RollsMary.dbo.mSysTable mst WHERE mst.wItemCode = 'EASYBET_B_STORE_CARD'
		
		SELECT TOP 1
			@sCustomerRID = mc.RowID,
			@sCustomerCName = mc.wCustCName
		FROM RollsMary.dbo.mCustomer mc
		WHERE mc.wAgentCodeIn = @sAgentCodeIn
			AND mc.wStatus = 'A'
		ORDER BY mc.wCreateDateTime      

		SET @sEasyBetStoreCardAgentCodeIn = @sAgentCodeIn_A

		SELECT @sAgentCode_Display = CASE WHEN (ma.wAgentCode_Old <> '') THEN ma.wAgentCode_Old ELSE ma.wAgentCode END FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn
		SELECT @sEasyBetStoreCardAgent_Display = CASE WHEN (ma.wAgentCode_Old <> '') THEN ma.wAgentCode_Old ELSE ma.wAgentCode END FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn

		--SELECT @sAgentCode_Display, @sEasyBetStoreCardAgent_Display
		--Marker
		SELECT ROW_NUMBER() OVER (
				ORDER BY iou.wCurDateTime
				) AS RunID,
			iou.wCompNo AS CompNo,
			iou.wCageCodeIn AS CageCodeIn,
			iou.wCounter AS CounterCd,
			iou.wAgentCodeIn AS AgentCodeIn,
			iou.wRefNo AS IOURefNo,
			iou.wAmount - iou.wTotSetAmt AS Outstanding,
			iou.wCurrCode AS CurrCode,
			0 AS RtnAmt
		INTO #sTeleBetMarkerData
		FROM dbo.TelebetWalletTran twt
		INNER JOIN RollsMary.dbo.eIOUTran iou
			ON ISNULL(twt.UUIDMarker, '') = iou.wGuid
				AND RIGHT(iou.wTranType, 1) = 'O'
				AND iou.wStatus = 'O'
		WHERE twt.ActionType = 'CASH_IN'
			AND twt.StoreType = 'CAPITAL'
			AND iou.wAgentCodeIn = @sAgentCodeIn
			AND iou.wCurrCode = @sCurrCode
			AND twt.Ratio = @sRatio

		
		--Update Marker Rtn Amount
		CREATE TABLE #sTeleBetRtnMarkerData (
			RunID INT IDENTITY,
			RefRunID INT, 
			CompNo INT,
			CageCodeIn VARCHAR(14),
			CounterCd VARCHAR(2),
			IOURefNo VARCHAR(20),
			RtnAmt DECIMAL(18,4),
			StoreType VARCHAR(10)
		)

		-- Cal eChipTranMTBFundInSourceDtl
		BEGIN
			BEGIN
				-- 計算錢包本金比例是否正常
				-- Marker跟比例FLOW 
				DECLARE
					@sRealAmountC			NUMERIC(18,4) = 0,
					@sRealAmountS			NUMERIC(18,4) = 0,
					@sRealAmountI			NUMERIC(18,4) = 0,
					@sRealAmountCI			NUMERIC(18,4) = 0,
					@sRealAmountMI			NUMERIC(18,4) = 0,
					@sRealAmountDiff		NUMERIC(18,4) = 0
					
				SET @sRealAmountC  = @sRealAmountCash
				IF(@sTotalWalletAmtMarker > 0)
				BEGIN
					SET @sRealAmountS  = ROUND(@sRealAmountMarker * @sTotalWalletAmtS  / @sTotalWalletAmtMarker, 0)
					SET @sRealAmountI  = ROUND(@sRealAmountMarker * @sTotalWalletAmtI  / @sTotalWalletAmtMarker, 0)
					SET @sRealAmountCI = ROUND(@sRealAmountMarker * @sTotalWalletAmtCI / @sTotalWalletAmtMarker, 0)
					SET @sRealAmountMI = ROUND(@sRealAmountMarker * @sTotalWalletAmtMI / @sTotalWalletAmtMarker, 0)
				END 
					
				SET @sRealAmountDiff  = @sRealAmountMarker - (@sRealAmountS + @sRealAmountI + @sRealAmountCI + @sRealAmountMI);
				
				--處理小數點
				IF (@sRealAmountDiff <> 0)
				BEGIN
					IF (@sRealAmountS > 0) SET @sRealAmountS = @sRealAmountS + @sRealAmountDiff;
					ELSE IF (@sRealAmountMI > 0) SET @sRealAmountMI = @sRealAmountMI + @sRealAmountDiff;
					ELSE IF (@sRealAmountI > 0) SET @sRealAmountI = @sRealAmountI + @sRealAmountDiff;
					ELSE IF (@sRealAmountCI > 0) SET @sRealAmountCI = @sRealAmountCI + @sRealAmountDiff;
				END

				IF (
					@sRealAmountC  < 0 OR
					@sRealAmountS  < 0 OR
					@sRealAmountI  < 0 OR
					@sRealAmountCI < 0 OR
					@sRealAmountMI < 0 
				)
				BEGIN
					SET @pErrCode = 999
					SET @pErrMsg = 'System Error'
					RETURN;
				END
	
				-- 計算後比例金額與MARKER提點不相等
				IF (@sRealAmountMarker != (@sRealAmountS+@sRealAmountI+@sRealAmountCI+@sRealAmountMI))
				BEGIN
					SET @pErrCode = 7008
					SET @pErrMsg = N'ERR_AMOUNT_RATIO_NOT_MATCH'
					RETURN;
				END
				-----------------------------------------------------------------------------------------
				DECLARE @sReturnSourceSeq TABLE (
					wSeqNo INT,
					wType VARCHAR(20),
					wSourceType VARCHAR(10)
				)
				---
				-- CHIP STORETYPE SEQ	
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (11, 'ECHIP_B', 'WIN_N')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (12, 'ECHIP_B', 'WIN_C_N')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (13, 'ECHIP_B', 'WIN_R_N')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (14, 'ECHIP_B', 'STORE_CH_N')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (15, 'ECHIP_B', 'STORE_CC_N')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (16, 'ECHIP_B', 'STORE_C_N')

				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (17, 'ECHIP_B', 'WIN')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (18, 'ECHIP_B', 'WIN_C')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (19, 'ECHIP_B', 'WIN_R')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (20, 'ECHIP_B', 'STORE_CH')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (21, 'ECHIP_B', 'STORE_CC')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (22, 'ECHIP_B', 'STORE_C')

				---
				-- WIN SEQ		
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (30, 'WIN_C', 'WIN_N')
				---
				-- MARKER 跟Ratio
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (40, 'EIOU'		,'CIO')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (40, 'MARKER_CHIP','CIO')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (41, 'EIOU'		,'IOU')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (41, 'MARKER_CHIP','IOU')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (42, 'EIOU'		,'CREDIT')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (42, 'MARKER_CHIP','CREDIT')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (43, 'EIOU'		,'MASTER')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (43, 'MARKER_CHIP','MASTER')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (44, 'EIOU'		,'HOLD_COMM')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (44, 'MARKER_CHIP','HOLD_COMM')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (45, 'EIOU'		,'MTHINT_M')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (45, 'MARKER_CHIP','MTHINT_M')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (46, 'EIOU'		,'CAPITAL_M')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (46, 'MARKER_CHIP','CAPITAL_M')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (47, 'EIOU'		,'MTHINT')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (47, 'MARKER_CHIP','MTHINT')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (48, 'EIOU'		,'CAPITAL')
				INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (48, 'MARKER_CHIP','CAPITAL')

				--SELECT * FROM @sReturnSourceSeq
			END
			-- 勾點類型及實際金額
			BEGIN
				DECLARE @sReturnRollTypeAndAmountSeq TABLE (
					wRunID INT IDENTITY(1,1),
					wRollType VARCHAR(5),
					wAmount NUMERIC(18,4),
					wTotAmount NUMERIC(18,4)
				)
				INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('WIN' , @sRealAmountWin , 0)
				INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('C' , @sRealAmountC , 0)
				INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('S' , @sRealAmountS , 0)
				INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('I' , @sRealAmountI , 0)
				INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('CI', @sRealAmountCI, 0)
				INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('MI', @sRealAmountMI, 0)

			END
	
			INSERT INTO #sChipTranMTBFundInSource
			(
				wRunID,
				RowID,
				wCompNo,
				wCageCodeIn,
				wCurDateTime,
				wAgentCodeIn,
				wBatchGuid,
				wGuid,
				wRefRid,
				wRefNo,
				wType,
				wTranType,
				wCurrCode,
				wRatio,
				wAmount,
				wTotSetAmt,
				wSourceType,
				wStatus,
				wRemark,
				wCurrCode_Org,
				wFxRate,
				wCompNo_Org,
				wCageCodeIn_Org,
				wAgentCodeIn_Org,
				wAmount_Org,
				wSettleRid,
				wTotSetAmt_Org,
				wRtnAmt,
				wRtnAmt_Org,
				wRollType
			)
			SELECT ROW_NUMBER() OVER(PARTITION BY CASE WHEN (ectmfis.wType IN ('WIN_C')) THEN 'WIN'
														WHEN (ectmfis.wType IN ('ECHIP_B')) THEN 'C'
														WHEN (ectmfis.wType IN ('EIOU','MARKER_CHIP') AND ectmfis.wSourceType IN ('CAPITAL','CAPITAL_M','MTHINT_M','MASTER','CREDIT','HOLD_COMM')) THEN 'S'
 														WHEN (ectmfis.wType IN ('EIOU','MARKER_CHIP') AND ectmfis.wSourceType = 'IOU') THEN 'I'
														WHEN (ectmfis.wType IN ('EIOU','MARKER_CHIP') AND ectmfis.wSourceType IN ('CIO','HOLD_MAXIOU','POKER')) THEN 'CI'
														WHEN (ectmfis.wType IN ('EIOU','MARKER_CHIP') AND ectmfis.wSourceType = 'MTHINT') THEN 'MI'
												   END 
									 ORDER BY rs.wSeqNo, ectmfis.wCurDateTime),
				   ectmfis.RowID,
				   ectmfis.wCompNo,
				   ectmfis.wCageCodeIn,
				   ectmfis.wCurDateTime,
				   ectmfis.wAgentCodeIn,
				   ectmfis.wBatchGuid,
				   ectmfis.wGuid,
				   ectmfis.wRefRid,
				   ectmfis.wRefNo,
				   ectmfis.wType,
				   ectmfis.wTranType,
				   ectmfis.wCurrCode,
				   ectmfis.wRatio,
				   ectmfis.wAmount,
				   ectmfis.wTotSetAmt,
				   ectmfis.wSourceType,
				   ectmfis.wStatus,
				   ectmfis.wRemark,
				   ectmfis.wCurrCode_Org,
				   ectmfis.wFxRate,
				   ectmfis.wCompNo_Org,
				   ectmfis.wCageCodeIn_Org,
				   ectmfis.wAgentCodeIn_Org,
				   ectmfis.wAmount_Org,
				   ectmfis.wSettleRid,
				   ectmfis.wTotSetAmt_Org ,
				   0,
				   0,
				   CASE WHEN (ectmfis.wType IN ('WIN_C')) THEN 'WIN'
						WHEN (ectmfis.wType IN ('ECHIP_B')) THEN 'C'
						WHEN (ectmfis.wType IN ('EIOU','MARKER_CHIP') AND ectmfis.wSourceType IN ('CAPITAL','CAPITAL_M','MTHINT_M','MASTER','CREDIT','HOLD_COMM')) THEN 'S'
 						WHEN (ectmfis.wType IN ('EIOU','MARKER_CHIP') AND ectmfis.wSourceType = 'IOU') THEN 'I'
						WHEN (ectmfis.wType IN ('EIOU','MARKER_CHIP') AND ectmfis.wSourceType IN ('CIO','HOLD_MAXIOU','POKER')) THEN 'CI'
						WHEN (ectmfis.wType IN ('EIOU','MARKER_CHIP') AND ectmfis.wSourceType = 'MTHINT') THEN 'MI'
				   END
			FROM RollsMary.dbo.eChipTranMTBFundInSource ectmfis
			INNER JOIN @sReturnSourceSeq rs
				ON rs.wSourceType = ectmfis.wSourceType
				AND rs.wType = ectmfis.wType
			WHERE ectmfis.wStatus = 'O'
				AND ectmfis.wAmount - ectmfis.wTotSetAmt > 0
				AND ectmfis.wAgentCodeIn = @sAgentCodeIn
				AND ectmfis.wCurrCode = @sCurrCode
				AND ectmfis.wRatio = @sRatio

			-- Start Calculate 
			DECLARE @sLoopTargetAmtRemain NUMERIC(18,4) = 0,
					@sLoopRollType varchar(5)

			DECLARE @sLoopStart INT,
					@sLoopCount INT

			DECLARE @sSubLoopStart INT,
					@sSubLoopCount INT,
					@sSubLoopAmt NUMERIC(18,4) = 0
			
			BEGIN
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM @sReturnRollTypeAndAmountSeq 

				WHILE (@sLoopStart <= @sLoopCount)
				BEGIN
					IF (SELECT COUNT(1) 
						FROM @sReturnRollTypeAndAmountSeq 
						WHERE wRunID = @sLoopStart 
							AND wAmount > 0 
					) > 0
					BEGIN
						UPDATE srrtaas
						SET @sLoopTargetAmtRemain = srrtaas.wAmount,
							@sLoopRollType = srrtaas.wRollType
						FROM @sReturnRollTypeAndAmountSeq srrtaas 
						WHERE wRunID = @sLoopStart

						SET @sSubLoopStart = 1
						SET @sSubLoopCount = 0
						SELECT @sSubLoopCount = COUNT(*) FROM #sChipTranMTBFundInSource WHERE wRollType = @sLoopRollType

						WHILE (@sSubLoopStart <= @sSubLoopCount AND @sLoopTargetAmtRemain > 0)
						BEGIN
							IF (SELECT COUNT(1) 
								FROM #sChipTranMTBFundInSource 
								WHERE wRollType = @sLoopRollType
									AND wRunID = @sSubLoopStart 
									AND wTotSetAmt < wAmount 
									AND wAmount - wTotSetAmt - wRtnAmt > 0 
							) > 0
							BEGIN
								SET @sSubLoopAmt = 0

								UPDATE sctmfis
								SET @sSubLoopAmt = CASE WHEN @sLoopTargetAmtRemain > wAmount - wTotSetAmt - wRtnAmt THEN  wAmount - wTotSetAmt - wRtnAmt ELSE @sLoopTargetAmtRemain END,
									sctmfis.wRtnAmt = CASE WHEN @sLoopTargetAmtRemain > wAmount - wTotSetAmt - wRtnAmt THEN  wAmount - wTotSetAmt - wRtnAmt ELSE @sLoopTargetAmtRemain END,
									sctmfis.wRtnAmt_Org = (CASE WHEN @sLoopTargetAmtRemain > wAmount - wTotSetAmt - wRtnAmt THEN  wAmount - wTotSetAmt - wRtnAmt ELSE @sLoopTargetAmtRemain END + wRtnAmt) * 1/sctmfis.wFxRate
								FROM #sChipTranMTBFundInSource sctmfis
								WHERE wRollType = @sLoopRollType
									AND wRunID = @sSubLoopStart 
									AND wTotSetAmt < wAmount
									AND wAmount - wTotSetAmt - wRtnAmt > 0

								SET @sLoopTargetAmtRemain = @sLoopTargetAmtRemain - @sSubLoopAmt

								UPDATE srrtaas
								SET srrtaas.wTotAmount = srrtaas.wTotAmount + @sSubLoopAmt
								--SELECT * 
								FROM @sReturnRollTypeAndAmountSeq srrtaas
								WHERE srrtaas.wRollType = @sLoopRollType
							END					
							SET @sSubLoopStart = @sSubLoopStart + 1 						
						END
					END
					SET @sLoopStart = @sLoopStart + 1
				END
			END
			
			IF (SELECT COUNT(1) 
				FROM @sReturnRollTypeAndAmountSeq swtd 
				WHERE swtd.wAmount <> swtd.wTotAmount
			) > 0
			BEGIN
				SET @pErrCode = 004
				SET @pErrMsg = N'錢包餘額不足'
				RETURN;
			END
		END
		---
		SELECT 
			ROW_NUMBER() OVER(PARTITION BY sctmfis.wAgentCodeIn_Org ORDER BY tcto.wCompNo) AS wRunID,
			sctmfis.wAgentCodeIn_Org,
			@pMainCompNo AS wCompNo_Fm,
			@pMainCageCodeIn AS wCageCodeIn_Fm,
			tcto.wCompNo AS wTransferCompNo,
			tcto.wCageCodeIn AS wTransferCageCodeIn,
			sctmfis.wRollType AS wRollType,
			IIF(sctmfis.wType IN ('EIOU','MARKER_CHIP'), 'STORE_CC', sctmfis.wSourceType) AS wSourceType,
			sctmfis.wCurrCode,
			sctmfis.wFxRate,
			sctmfis.wCurrCode_Org,
			SUM(sctmfis.wRtnAmt) AS wRtnAmt,
			SUM(sctmfis.wRtnAmt_Org) AS wRtnAmt_Org
		INTO #sChipTranMTBFundInSource_Grp
		FROM #sChipTranMTBFundInSource sctmfis
		INNER JOIN #sTranferCompMap tcto
			ON tcto.wCompNo_Fm = ISNULL(sctmfis.wCompNo_Org,sctmfis.wCompNo)
		WHERE sctmfis.wRtnAmt > 0
		GROUP BY sctmfis.wAgentCodeIn_Org,
				 sctmfis.wType,
				 sctmfis.wRollType,
				 sctmfis.wSourceType,
				 sctmfis.wFxRate,
				 sctmfis.wCurrCode,
				 sctmfis.wCurrCode_Org,
				 tcto.wCompNo,
				 tcto.wCageCodeIn
		---
		--Wallet Amount
		SELECT sctmfisg.wCompNo_Fm,
			sctmfisg.wCageCodeIn_Fm,
			sctmfisg.wAgentCodeIn_Org,
			sctmfisg.wCurrCode,
			sctmfisg.wRollType,
			SUM(sctmfisg.wRtnAmt) AS wAmount,
			IIF(sctmfisg.wRollType = 'WIN', @sRealAmountWin, @sRealAmountC) AS wAmountC,
			@sRealAmountS AS wAmountS,
			@sRealAmountI AS wAmountI,
			@sRealAmountCI AS wAmountCI,
			@sRealAmountMI AS wAmountMI
		INTO #sWalletTranData
		FROM #sChipTranMTBFundInSource_Grp sctmfisg
		GROUP BY sctmfisg.wCompNo_Fm,
			sctmfisg.wCageCodeIn_Fm,
			sctmfisg.wAgentCodeIn_Org,
			sctmfisg.wCurrCode,
			sctmfisg.wRollType

		IF (SELECT COUNT(1) 
			FROM #sWalletTranData swtd 
			WHERE swtd.wAmount <> (wAmountC+wAmountS+wAmountI+wAmountCI+wAmountMI)
		) > 0
		BEGIN
			SET @pErrCode = 7008
			SET @pErrMsg = N'ERR_AMOUNT_RATIO_NOT_MATCH'
			RETURN;
		END
		---
		--贏錢要先回m, 本金係卡錢果d 可以直接提, 回m 要先排到期日, 早到期的先回, 同時間開的要回對公司有風險果d 先
		---
		IF	(SELECT COUNT(*) FROM #sTeleBetMarkerData md) > 0 AND (SELECT COUNT(*) FROM #sChipTranMTBFundInSource_Grp WHERE wRollType IN ('WIN', 'S', 'I', 'CI', 'MI')) > 0
		BEGIN
			SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sChipTranMTBFundInSource_Grp 
				
			WHILE @sRunIndex <= @sRunCnt 
			BEGIN
				DECLARE @sCanRtnAmt DECIMAL(18,4) = 0, @sIOUAmt DECIMAL(18,4)  = 0, @sIOURefNo VARCHAR(20) = '',
				@sRuniouIndex INT = 1, @sRuniouCnt INT = 0
				SELECT @sCanRtnAmt = (wRtnAmt) FROM #sChipTranMTBFundInSource_Grp WHERE wRollType IN ('WIN', 'S', 'I', 'CI', 'MI') AND wRunID = @sRunIndex
					
				IF @sCanRtnAmt > 0
				BEGIN
						
					SELECT @sRuniouIndex = 1 , @sRuniouCnt = COUNT(*) FROM #sTeleBetMarkerData 
						
					WHILE @sRuniouIndex <= @sRuniouCnt
					BEGIN
						SELECT @sIOURefNo = IOURefNo, @sIOUAmt = Outstanding - RtnAmt FROM #sTeleBetMarkerData WHERE RunID = @sRuniouIndex
						
						IF @sIOUAmt > 0 AND @sCanRtnAmt > 0
						BEGIN
							IF	@sCanRtnAmt >= @sIOUAmt
							BEGIN
								INSERT INTO #sTeleBetRtnMarkerData
									    ( RefRunID , 
											CompNo ,
									        CageCodeIn ,
									        CounterCd ,
									        IOURefNo ,
									        RtnAmt,
											StoreType
									    )
								SELECT @sRuniouIndex,wCompNo_Fm,wCageCodeIn_Fm,'1',@sIOURefNo,@sIOUAmt, CASE WHEN (wSourceType = 'WIN_C') THEN 'WIN' ELSE 'STORE_C' END
								FROM #sChipTranMTBFundInSource_Grp WHERE wRunID = @sRunIndex

								UPDATE md SET md.RtnAmt = md.RtnAmt + @sIOUAmt FROM #sTeleBetMarkerData md WHERE RunID = @sRuniouIndex

								SET @sCanRtnAmt = @sCanRtnAmt - @sIOUAmt
							END
							ELSE
                            BEGIN
								INSERT INTO #sTeleBetRtnMarkerData
									    ( RefRunID ,
											CompNo ,
									        CageCodeIn ,
									        CounterCd ,
									        IOURefNo ,
									        RtnAmt,
											StoreType
									    )
								SELECT @sRuniouIndex,wCompNo_Fm,wCageCodeIn_Fm,'1',@sIOURefNo,@sCanRtnAmt, CASE WHEN (wSourceType = 'WIN_C') THEN 'WIN' ELSE 'STORE_C' END
								FROM #sChipTranMTBFundInSource_Grp WHERE wRunID = @sRunIndex

								UPDATE md SET md.RtnAmt = md.RtnAmt + @sCanRtnAmt FROM #sTeleBetMarkerData md WHERE RunID = @sRuniouIndex

								SET @sCanRtnAmt = 0
							END
						END

						SET @sRuniouIndex = @sRuniouIndex + 1
					END
				END
					
				SET @sRunIndex = @sRunIndex + 1
			END           

			--回M 至百位
			SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetMarkerData 
			
			WHILE @sRunIndex <= @sRunCnt 
			BEGIN

				DECLARE @sDiff NUMERIC(18,4) = 0 , @sUpdateKey INT = 0
				SELECT @sDiff =  bmd.RtnAmt - (FLOOR(bmd.RtnAmt / 100) * 100) FROM #sTeleBetMarkerData bmd WHERE bmd.RunID = @sRunIndex

				UPDATE bmd SET bmd.RtnAmt = FLOOR(bmd.RtnAmt / 100) * 100 FROM #sTeleBetMarkerData bmd WHERE bmd.RunID = @sRunIndex
				SELECT @sUpdateKey = MAX(brmd.RunID) FROM #sTeleBetRtnMarkerData brmd WHERE brmd.RefRunID = @sRunIndex
				UPDATE brmd SET brmd.RtnAmt =RtnAmt - @sDiff FROM #sTeleBetRtnMarkerData brmd WHERE RunID = @sUpdateKey

				SET @sRunIndex = @sRunIndex + 1
			END
		END  
		
		-------------------------------------------------------------------------------
		--Check temptable result
		--SELECT '#sChipTranMTBFundInSource',* FROM #sChipTranMTBFundInSource sctmfis
		--SELECT '#sChipTranMTBFundInSource_Grp',* FROM #sChipTranMTBFundInSource_Grp stbtd
		--SELECT '#sWalletTranData',* FROM #sWalletTranData swtd
		--SELECT '#sTeleBetMarkerData',* FROM #sTeleBetMarkerData stbtd
		--SELECT '#sTeleBetRtnMarkerData',* FROM #sTeleBetRtnMarkerData stbrmd
		--RETURN;
		---
		
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END
		
		IF	@pTryRun = 'N'
		BEGIN
			BEGIN --存回AGENT
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sChipTranMTBFundInSource_Grp stbtd 
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = it.wCompNo_Fm
					,wCageCodeIn = it.wCageCodeIn_Fm
					,wCounter = '1'
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetTelebetFundOut'	
					,wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
					FROM #sChipTranMTBFundInSource_Grp it WHERE it.wRunID = @sRunIndex
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = 1
					,DtlID = 1
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = it.wCompNo_Fm 
					,wCageCodeIn = it.wCageCodeIn_Fm 
					,wCounter = '1'
					,wAmount = it.wRtnAmt
					,wCurrCode = it.wCurrCode
					,wFxRate = 1
					,wFxRateToHKD = cl.wFxRate
					,wRefNo = ''
					,wRemark = N'轉帳 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wRtnAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + N' [錢包:' + @sAgentCode_Display + N' - ' + CONVERT(NVARCHAR(20),@sRatio) + N'%]'
					,wSysRemark = N'轉帳 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wRtnAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + N' [錢包:' + @sAgentCode_Display + N' - ' + CONVERT(NVARCHAR(20),@sRatio) + N'%]'
					FROM #sChipTranMTBFundInSource_Grp it 
					INNER JOIN #sCurrList cl
					ON it.wCurrCode = cl.wCurr
					INNER JOIN RollsMary.dbo.mAgent ma
					ON ma.wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
					WHERE it.wRunID = @sRunIndex 
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = it.wSourceType
					FROM #sChipTranMTBFundInSource_Grp it 
					WHERE it.wRunID = @sRunIndex FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = 1
					,DtlID = 2
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = it.wAgentCodeIn_Org
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = it.wTransferCompNo  
					,wCageCodeIn = it.wTransferCageCodeIn 
					,wCounter = '1'
					,wAmount = it.wRtnAmt
					,wCurrCode = it.wCurrCode			
					,wFxRate = 1
					,wFxRateToHKD = cl.wFxRate
					,wRefNo = ''
					,wRemark = N'轉帳 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wRtnAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + N' 由 [' + @sEasyBetStoreCardAgent_Display + N'] ' + CASE WHEN (@sRatio > 0) THEN CONVERT(NVARCHAR(20),@sRatio) + N'佔' ELSE N'' END
					,wSysRemark = N'轉帳 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wRtnAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + N' 由 [' + @sEasyBetStoreCardAgent_Display + N'] ' + CASE WHEN (@sRatio > 0) THEN CONVERT(NVARCHAR(20),@sRatio) + N'佔' ELSE N'' END
					
					FROM #sChipTranMTBFundInSource_Grp it 
					INNER JOIN #sCurrList cl
					ON it.wCurrCode = cl.wCurr
					INNER JOIN RollsMary.dbo.mAgent ma
					ON ma.wAgentCodeIn = it.wAgentCodeIn_Org
					WHERE it.wRunID = @sRunIndex
					FOR XML RAW('TransferModelDtl'), TYPE),

					(SELECT 
					DtlID = '2'
					,wStoreType = it.wSourceType
					FROM #sChipTranMTBFundInSource_Grp it 
					WHERE it.wRunID = @sRunIndex  FOR XML RAW('ChipTranDtl'), TYPE) 
					
					FOR XML PATH('DataSet'))
					
					--SELECT @sXMLStr
					--SELECT '#1'
					INSERT INTO @Result
					EXEC [RollsMary].[spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @sUUID output,@pErrCode output,@pErrMsg OUTPUT
						--SELECT '#3'
  
					SET @sRunIndex = @sRunIndex + 1
				END

			END

			--SELECT '#1', * FROM @Result
			BEGIN --回M
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetMarkerData 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
					IF (SELECT RtnAmt FROM #sTeleBetMarkerData WHERE RunID = @sRunIndex) > 0
					BEGIN
						SET @sXMLStr = '';
																																																																											
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo = md.CompNo	
						,wCageCodeIn = md.CageCodeIn
						,wCounter = md.CounterCd
						,wUpdBy	= @pUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= @sCustomerCName
						,wCustomerRid = @sCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetTelebetFundOut'	
						,wAgentCodeIn = md.AgentCodeIn
						FROM #sTeleBetMarkerData md WHERE md.RunID = @sRunIndex
						FOR XML RAW('TransferModel'), TYPE) ,
				
						(SELECT 
						RunData = 'Y'					
						,TranID = 1
						,DtlID = ROW_NUMBER() OVER (ORDER BY md.RunID)
						,wTranSeq = ROW_NUMBER() OVER (ORDER BY md.RunID)
						,RowID = 0
						,wAgentCodeIn = md.AgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = rmd.CompNo
						,wCageCodeIn = rmd.CageCodeIn
						,wCounter = rmd.CounterCd
						,wAmount = rmd.RtnAmt
						,wCurrCode= md.CurrCode
						,wFxRate = 1
						,wFxRateToHKD = iou.wFxRate
						,wRefNo = ''
						,wRemark = N'回M ' + md.IOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(rmd.RtnAmt / 10000 AS numeric(18,4)))) + N' 萬' + md.CurrCode
						,wSysRemark = N'回M ' + md.IOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(rmd.RtnAmt / 10000 AS numeric(18,4)))) + N' 萬' + md.CurrCode
						FROM #sTeleBetMarkerData md 
						INNER JOIN #sTeleBetRtnMarkerData rmd
						ON md.RunID = rmd.RefRunID
						INNER JOIN RollsMary.dbo.eIOUTran iou
						ON md.IOURefNo = iou.wRefNo
						AND RIGHT(iou.wTranType,1) = 'O'
						AND iou.wStatus = 'O'
						WHERE md.RunID = @sRunIndex
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = ROW_NUMBER() OVER (ORDER BY md.RunID)
						,wStoreType = rmd.StoreType
						FROM #sTeleBetMarkerData md 
						INNER JOIN #sTeleBetRtnMarkerData rmd
						ON md.RunID = rmd.RefRunID
						WHERE md.RunID = @sRunIndex
						FOR XML RAW('ChipTranDtl'), TYPE), 

						(SELECT 
						RunData = 'Y'					
						,TranID = 1
						,DtlID = (SELECT COUNT(*) + 1 FROM #sTeleBetRtnMarkerData WHERE RefRunID = @sRunIndex)
						,wTranSeq = (SELECT COUNT(*) + 1 FROM #sTeleBetRtnMarkerData WHERE RefRunID = @sRunIndex)
						,RowID = 0
						,iou.wAgentCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'IOU'
						,wType = wIOUType
						,iou.wCompNo 
						,iou.wCageCodeIn
						,iou.wCounter
						,wAmount = md.RtnAmt
						,iou.wCurrCode 				
						,wFxRate = 1
						,wFxRateToHKD = wFxRate
						,wRefNo 
						,wRemark = N'回M ' + md.IOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(md.RtnAmt / 10000 AS numeric(18,4)))) + N' 萬' + md.CurrCode
						,wSysRemark = N'回M ' + md.IOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(md.RtnAmt / 10000 AS numeric(18,4)))) + N' 萬' + md.CurrCode

						FROM #sTeleBetMarkerData md 
						INNER JOIN RollsMary.dbo.eIOUTran iou
						ON md.IOURefNo = iou.wRefNo
						AND RIGHT(iou.wTranType,1) = 'O'
						AND iou.wStatus = 'O'
						WHERE md.RunID = @sRunIndex
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = (SELECT COUNT(*) + 1 FROM #sTeleBetRtnMarkerData WHERE RefRunID = @sRunIndex)
						,wReturnType = 'C'
						,wTranType
						,wAgentCodeInRoll
						,wCreditDay  
						,wPenaltyRate  
						,wBadDebt	
						,wBPlayRefNo	
						,wConditionType 
						,wOrgDate	
						,wCheckOutDateTime	
						FROM #sTeleBetMarkerData md 
						INNER JOIN RollsMary.dbo.eIOUTran iou
						ON md.IOURefNo = iou.wRefNo
						AND RIGHT(iou.wTranType,1) = 'O'
						AND iou.wStatus = 'O'
						WHERE md.RunID = @sRunIndex
						FOR XML RAW('IOUTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))
				
						--SELECT @sXMLStr
						--SELECT '#4'
						
						INSERT INTO @Result
						exec [RollsMary].[spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @sUUID output,@pErrCode output,@pErrMsg OUTPUT
  
						--SELECT '#5'
						IF @pErrCode > 0 BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END 
					END

					SET @sRunIndex = @sRunIndex + 1
				END
			END

			--SELECT '#6', * FROM @Result r ROLLBACK;
			SET @sXMLStr = '';
					
			SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							s.wCompNo_Fm AS CompNo,
							s.wCageCodeIn_Fm AS CageCodeIn,
							ecs.wDate AS CageDate,
							ecs.wShift AS CageShift,
						    ps.PitDate,
							dbo.fnUTC8Now() AS CrtTimestamp,
							s.wAgentCodeIn_Org AS AgentCodeIn,
							'CR' AS TranType,
							'CASH_OUT' AS ActionType,
							IIF(s.wRollType = 'WIN', 'WIN', 'CAPITAL') AS StoreType,
							'' AS CapitalType,
							s.wCurrCode AS CurrCode,
							@sRatio AS Ratio,
							s.wAmount AS Amount, -- 點數
							s.wAmountC AS AmountC,
							s.wAmountS AS AmountS,
							s.wAmountI AS AmountI,
							s.wAmountCI AS AmountCI,
							s.wAmountMI AS AmountMI,
							N'' AS Remark,
							@sUUID AS UUID,	
							'' AS UUIDChipB,
							'' AS UUIDMarker,
							@pUpdBy AS UpdBy,
							@pAuthBy AS AuthBy,
							'C' AS SysStatus,
							'I' AS RecordState
						FROM #sWalletTranData s
						INNER JOIN RollsMary.dbo.eCompShift ecs
							ON ecs.wCompNo = s.wCompNo_Fm
							AND ecs.wCageCodeIn = s.wCageCodeIn_Fm
							AND ecs.wComplete = 0
						LEFT JOIN dbo.PitShift ps  --2019-02-01 SCM V3 (OP#23489, [SCM V3] 報表) -> 加多一個Column系TelebetWalletTran入面，想加一個叫場面日期PitDate（根據PitShift入場）
							ON ps.CompNo = s.wCompNo_Fm
								AND ps.CageCodeIn = s.wCageCodeIn_Fm
								AND ps.EndDT = '2099-12-31 00:00:00'
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
			EXEC [spa].[SetTelebetWalletTran] 
				@pXML = @sXMLStr, -- xml
			    @pMainCompNo = 33, -- int
			    @pTestMode = 0, -- int
			    @pNonceToken = '', -- varchar(64)
			    @pReturnResultSet = 'N', -- char(1)
			    @pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)	
				
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END 
			
			BEGIN --Wallet Source
				
				;WITH ctexml (xmlstr) AS (
					select  (SELECT * FROM ( 
					--UPDATE DATA
					SELECT 
						RowID,
						wCompNo,
						wCageCodeIn,
						wCurDateTime,
						wAgentCodeIn,
						wBatchGuid,
						wGuid,
						wRefRid,
						wRefNo,
						wType,
						wTranType,
						wCurrCode,
						wRatio,
						wAmount,
						wRtnAmt AS wTotSetAmt,
						wSourceType,
						IIF(wAmount = wRtnAmt, 'C', wStatus) AS wStatus,
						wRemark,
						wCurrCode_Org,
						wFxRate,
						wCompNo_Org,
						wCageCodeIn_Org,
						wAgentCodeIn_Org,
						wAmount_Org,
						wSettleRid,
						wTotSetAmt_Org,
						RecordStage = 'U'
					FROM #sChipTranMTBFundInSource
					WHERE wRtnAmt > 0
					UNION ALL
					--NEW DATA
					SELECT 
						RowID = -1
						,wCompNo = wCompNo
						,wCageCodeIn = wCageCodeIn
						,wCurDateTime = dbo.fnUTC8Now()
						,wAgentCodeIn = wAgentCodeIn
						,wBatchGuid = @sUUID
						,wGuid = ''
						,wRefRid = 0
						,wRefNo = ''
						,wType = wType
						,wTranType = 'CR'
						,wCurrCode = wCurrCode
						,wRatio = @sRatio
						,wAmount = wRtnAmt  
						,wTotSetAmt = 0
						,wSourceType = wSourceType
						,wStatus = 'C'
						,wRemark = ''
						,wCurrCode_Org = wCurrCode_Org
						,wFxRate = wFxRate 
						,wCompNo_Org = wCompNo_Org
						,wCageCodeIn_Org = wCageCodeIn_Org
						,wAgentCodeIn_Org = wAgentCodeIn_Org
						,wAmount_Org = wRtnAmt_Org
						,wSettleRid = RowID
						,wTotSetAmt_Org = NULL
						,RecordStage = 'I'
					FROM #sChipTranMTBFundInSource
					WHERE wRtnAmt > 0
					) AS a
					FOR XML RAW('Record'), TYPE)
					FOR XML PATH('DataSet') 
				)
				SELECT @sXMLStr_ChipTranMTBFundInSource = ctexml.xmlstr FROM ctexml

				--Wallet Source
				--SELECT * FROM dbo.eChipTranMTBFundInSource ectmfis
				EXEC RollsMary.spa.SetChipTranMTBFundInSource @pXML = @sXMLStr_ChipTranMTBFundInSource,                 -- xml
													@pMainCompNo = @pMainCompNo,             -- int
													@pNonceToken = '',            -- varchar(64)
													@pErrCode = @pErrCode OUTPUT, -- int
													@pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
													@pRtnTable = 'N'               -- char(1)
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
			END
		END
		ELSE
        BEGIN
			DECLARE @sDtlID INT = 1
			BEGIN --存回AGENT
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sChipTranMTBFundInSource_Grp stbtd 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
					IF	(SELECT COUNT(*) FROM #sChipTranMTBFundInSource_Grp it WHERE it.wRunID = @sRunIndex)  > 0
					BEGIN
						SET @sDtlID = @sDtlID + 1
						BEGIN -- 本金
							-- 本金 from 
							INSERT INTO @Result
							( TranID ,
								DtlID ,
								wTranSeq ,
								wTranSubSeq ,
								wTransferTranType ,
								wTranType ,
								wTransferType ,
								wType ,
								wStoreType ,
								wRefNo ,
								RowID ,
								wTranAgentCodeIn ,
								wTranAgentCode ,
								wTranAgentCode_Display ,
								wRelateAgentCodeIn ,
								wRelateAgentCode ,
								wCompNo ,
								wCompCName ,
								wLocationGrp ,
								wCageCodeIn ,
								wCageCName ,
								wCounter ,
								wCurrCode ,
								wCurDateTime ,
								wRemark ,
								wSysRemark ,
								wIsInternalTran ,
								wAmount ,
								wAmountHKD ,
								wFxRate ,
								wFxRateToHKD ,
								wPenalty ,
								wPenaltyHKD ,
								wAction ,
								wCustomerRID ,
								wCustomer ,
								wPrtPage
							)
							SELECT 
							TranID = 1
							,DtlID = @sDtlID
							,wTranSeq = @sDtlID
							,wTranSubSeq = @sDtlID
							,wTransferTranType = 'FROM'
							,wTranType = 'CR'					
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wStoreType = ''
							,wRefNo = ''
							,RowID = 0
							,wTranAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
							,wTranAgentCode = ma.wAgentCode
							,wTranAgentCode_Display = ma.wAgentCode_Display
							,wRelateAgentCodeIn = ''
							,wRelateAgentCode = ''
							,wCompNo = it.wCompNo_Fm
							,wCompCName = mc.wCName
							,wLocationGrp = mc.wLocationGrp
							,wCageCodeIn = it.wCageCodeIn_Fm
							,wCageCName = mca.wCName
							,wCounter = 1
							,wCurrCode = it.wCurrCode
							,wCurDateTime = dbo.fnUTC8Now()
							,wRemark = N'轉帳 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wRtnAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + N' [錢包:' + @sAgentCode_Display + N' - ' + CONVERT(NVARCHAR(20),@sRatio) + N'%]'
							,wSysRemark = N'轉帳 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wRtnAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + N' [錢包:' + @sAgentCode_Display + N' - ' + CONVERT(NVARCHAR(20),@sRatio) + N'%]'
							,wIsInternalTran = 'N'
							,wAmount = it.wRtnAmt 
							,wAmountHKD = it.wRtnAmt * cl.wFxRate
							,wFxRate = cl.wFxRate
							,wFxRateToHKD = cl.wFxRate
							,wPenalty = 0
							,wPenaltyHKD = 0
							,wAction = 'A'
							,wCustomerRID = 0 
							,wCustomer = ''
							,wPrtPage = ''
							FROM #sChipTranMTBFundInSource_Grp it 
							INNER JOIN #sCurrList cl
							ON it.wCurrCode = cl.wCurr
							INNER JOIN RollsMary.dbo.mAgent ma
							ON ma.wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
							INNER JOIN RollsMary.dbo.mCompany mc
							ON it.wCompNo_Fm = mc.wCompNo
							INNER JOIN RollsMary.dbo.mCage mca
							ON it.wCageCodeIn_Fm = mca.wCageCodeIn
							WHERE it.wRunID = @sRunIndex 

							SET @sDtlID = @sDtlID + 1
							-- 本金 To
							INSERT INTO @Result
							( TranID ,
								DtlID ,
								wTranSeq ,
								wTranSubSeq ,
								wTransferTranType ,
								wTranType ,
								wTransferType ,
								wType ,
								wStoreType ,
								wRefNo ,
								RowID ,
								wTranAgentCodeIn ,
								wTranAgentCode ,
								wTranAgentCode_Display ,
								wRelateAgentCodeIn ,
								wRelateAgentCode ,
								wCompNo ,
								wCompCName ,
								wLocationGrp ,
								wCageCodeIn ,
								wCageCName ,
								wCounter ,
								wCurrCode ,
								wCurDateTime ,
								wRemark ,
								wSysRemark ,
								wIsInternalTran ,
								wAmount ,
								wAmountHKD ,
								wFxRate ,
								wFxRateToHKD ,
								wPenalty ,
								wPenaltyHKD ,
								wAction ,
								wCustomerRID ,
								wCustomer ,
								wPrtPage
							)
							SELECT 
							TranID = 1
							,DtlID = @sDtlID 
							,wTranSeq = @sDtlID
							,wTranSubSeq = @sDtlID
							,wTransferTranType = 'TO'
							,wTranType = 'CS'					
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wStoreType = ''
							,wRefNo = ''
							,RowID = 0
							,wTranAgentCodeIn = it.wAgentCodeIn_Org
							,wTranAgentCode = ma.wAgentCode
							,wTranAgentCode_Display = ma.wAgentCode_Display
							,wRelateAgentCodeIn = ''
							,wRelateAgentCode = ''
							,wCompNo = it.wTransferCompNo
							,wCompCName = mc.wCName
							,wLocationGrp = mc.wLocationGrp
							,wCageCodeIn = it.wTransferCageCodeIn
							,wCageCName = mca.wCName
							,wCounter = 1
							,wCurrCode = it.wCurrCode
							,wCurDateTime = dbo.fnUTC8Now()
							,wRemark = N'轉帳 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wRtnAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + N' 由 [' + @sEasyBetStoreCardAgent_Display + N'] ' + CASE WHEN (@sRatio > 0) THEN CONVERT(NVARCHAR(20),@sRatio) + N'佔' ELSE N'' END
							,wSysRemark = N'轉帳 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wRtnAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + N' 由 [' + @sEasyBetStoreCardAgent_Display + N'] ' + CASE WHEN (@sRatio > 0) THEN CONVERT(NVARCHAR(20),@sRatio) + N'佔' ELSE N'' END
							,wIsInternalTran = 'N'
							,wAmount = it.wRtnAmt 
							,wAmountHKD = it.wRtnAmt * cl.wFxRate
							,wFxRate = cl.wFxRate
							,wFxRateToHKD = cl.wFxRate
							,wPenalty = 0
							,wPenaltyHKD = 0
							,wAction = 'A'
							,wCustomerRID = 0 
							,wCustomer = ''
							,wPrtPage = ''
							FROM #sChipTranMTBFundInSource_Grp it 
							INNER JOIN #sCurrList cl
							ON it.wCurrCode = cl.wCurr
							INNER JOIN RollsMary.dbo.mAgent ma
							ON ma.wAgentCodeIn = it.wAgentCodeIn_Org
							INNER JOIN RollsMary.dbo.mCompany mc
							ON it.wTransferCompNo = mc.wCompNo
							INNER JOIN RollsMary.dbo.mCage mca
							ON it.wTransferCageCodeIn = mca.wCageCodeIn
							WHERE it.wRunID = @sRunIndex
						END

					END

					SET @sRunIndex = @sRunIndex + 1
				END

			END

			BEGIN --回M
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetMarkerData 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
					IF (SELECT RtnAmt FROM #sTeleBetMarkerData WHERE RunID = @sRunIndex) > 0
					BEGIN
						SET @sDtlID = @sDtlID + 1
						INSERT INTO @Result
						( TranID ,
							DtlID ,
							wTranSeq ,
							wTranSubSeq ,
							wTransferTranType ,
							wTranType ,
							wTransferType ,
							wType ,
							wStoreType ,
							wRefNo ,
							RowID ,
							wTranAgentCodeIn ,
							wTranAgentCode ,
							wTranAgentCode_Display ,
							wRelateAgentCodeIn ,
							wRelateAgentCode ,
							wCompNo ,
							wCompCName ,
							wLocationGrp ,
							wCageCodeIn ,
							wCageCName ,
							wCounter ,
							wCurrCode ,
							wCurDateTime ,
							wRemark ,
							wSysRemark ,
							wIsInternalTran ,
							wAmount ,
							wAmountHKD ,
							wFxRate ,
							wFxRateToHKD ,
							wPenalty ,
							wPenaltyHKD ,
							wAction ,
							wCustomerRID ,
							wCustomer ,
							wPrtPage
						)
						SELECT 
						TranID = 1
						,DtlID = @sDtlID
						,wTranSeq = @sDtlID
						,wTranSubSeq = @sDtlID
						,wTransferTranType = 'FROM'
						,wTranType = 'CR'					
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wStoreType = ''
						,wRefNo = ''
						,RowID = 0
						,wTranAgentCodeIn = md.AgentCodeIn
						,wTranAgentCode = ma.wAgentCode
						,wTranAgentCode_Display = ma.wAgentCode_Display
						,wRelateAgentCodeIn = ''
						,wRelateAgentCode = ''
						,wCompNo = md.CompNo
						,wCompCName = mc.wCName
						,wLocationGrp = mc.wLocationGrp
						,wCageCodeIn = md.CageCodeIn
						,wCageCName = mca.wCName
						,wCounter = 1
						,wCurrCode = md.CurrCode
						,wCurDateTime = dbo.fnUTC8Now()
						,wRemark = N'回M ' + md.IOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(md.RtnAmt AS NUMERIC(18,4)) / 10000)) + N' 萬' + md.CurrCode
						,wSysRemark = N'回M ' + md.IOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(md.RtnAmt AS NUMERIC(18,4)) / 10000)) + N' 萬' + md.CurrCode
						,wIsInternalTran = 'N'
						,wAmount = md.RtnAmt
						,wAmountHKD = md.RtnAmt * iou.wFxRate
						,wFxRate = wFxRate
						,wFxRateToHKD = wFxRate
						,wPenalty = 0
						,wPenaltyHKD = 0
						,wAction = 'A'
						,wCustomerRID = 0 
						,wCustomer = ''
						,wPrtPage = ''
						FROM #sTeleBetMarkerData md 
						INNER JOIN RollsMary.dbo.eIOUTran iou
						ON md.IOURefNo = iou.wRefNo
						AND RIGHT(iou.wTranType,1) = 'O'
						AND iou.wStatus = 'O'
						INNER JOIN RollsMary.dbo.mAgent ma
						ON md.AgentCodeIn = ma.wAgentCodeIn
						INNER JOIN RollsMary.dbo.mCompany mc
						ON md.CompNo = mc.wCompNo
						INNER JOIN RollsMary.dbo.mCage mca
						ON md.CageCodeIn = mca.wCageCodeIn
						WHERE md.RunID = @sRunIndex

					END

					SET @sRunIndex = @sRunIndex + 1
				END
			END
		END
		IF @pErrCode > 0 BEGIN
			RAISERROR ('', 16, 1);
		END	
		
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN			
        	COMMIT
		END

		-- Return result
		SET @pUUID = @sUUID;

		SELECT r.TranID ,
               r.DtlID ,
               r.wTranSeq AS TranSeq,
               r.wTranSubSeq AS TranSubSeq,
               r.wTransferTranType AS TransferTranType,
               r.wTranType AS TranType,
               r.wTransferType AS TransferType,
               r.wType AS TranAmtType,
               r.wStoreType AS StoreType,
               r.wRefNo AS RefNo,
               r.RowID ,
               r.wTranAgentCodeIn AS TranAgentCodeIn,
               r.wTranAgentCode AS TranAgentCode,
               r.wTranAgentCode_Display AS TranAgentCode_Display,
               r.wRelateAgentCodeIn AS RelateAgentCodeIn,
               r.wRelateAgentCode AS RelateAgentCode,
               r.wCompNo AS CompNo,
               r.wCompCName AS CompCName,
               r.wLocationGrp AS LocationGrp,
               r.wCageCodeIn AS CageCodeIn,
               r.wCageCName AS CageCName,
               r.wCounter AS CounterCd,
               r.wCurrCode AS CurrCode,
               r.wCurDateTime AS CrtTimestamp,
               r.wRemark AS Remark,
               r.wSysRemark AS SysRemark,
               r.wIsInternalTran AS IsInternalTran,
               r.wAmount AS Amount,
               r.wAmountHKD AS AmountHKD,
               r.wFxRate AS FxRate,
               r.wFxRateToHKD AS FxRateToHKD,
               r.wPenalty AS Penalty,
               r.wPenaltyHKD AS PenaltyHKD,
               r.wAction AS ActionStatus,
               r.wCustomerRID AS CustomerRID,
               r.wCustomer AS Customer,
               r.wPrtPage AS PrtPage
		FROM @Result r
	END TRY

	BEGIN CATCH
		--SELECT '#2'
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
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
	
	IF OBJECT_ID('tempdb..#sTranferCompMap') IS NOT NULL
	DROP TABLE #sTranferCompMap
	IF OBJECT_ID('tempdb..#sChipTranMTBFundInSource') IS NOT NULL
	DROP TABLE #sChipTranMTBFundInSource
	IF OBJECT_ID('tempdb..#sChipTranMTBFundInSource_Grp') IS NOT NULL
	DROP TABLE #sChipTranMTBFundInSource_Grp;
	IF OBJECT_ID('tempdb..#sWalletTranData') IS NOT NULL
	DROP TABLE #sWalletTranData;
END
















GO
