SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
	/*
	exec [spa].[SetTelebetWalletCashout] 
	'<DataSet>
		<Record RowID="0" CompNo="10" CageCodeIn="1000000001" CageDate="2015-10-05 00:00:00.000000" CageShift="1" CrtTimestamp="2018-05-14 10:24:08.298565" AgentCodeIn="1000031235" TranType="CR" ActionType="CASH_OUT" StoreType="CAPITAL" CapitalType="" CurrCode="CNY" Ratio="88.0000" Amount="500000" AmountC="0" AmountS="0" AmountI="0" AmountCI="0" AmountMI="0" SysStatus="O" Remark="" UUID="" UUIDChipB="" UUIDMarker="" UpdBy="1000000000" AuthBy="0" UpdDT="2018-05-14 10:26:00.203966" RecordState="I" />
	 </DataSet>',
	10, '1000000001', '1', null, 1000000000, 0, 'Y', 0, '', ''
	*/

CREATE PROCEDURE [spa].[SetTelebetTipsTransfer_PART2]
(
    @pJson NVARCHAR(MAX),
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
)
AS
BEGIN
	--//============================================
	--//
	--//============================================
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	--//============================================
	--//
	--//============================================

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
	
	DECLARE @sThisTableName VARCHAR(50) = 'eTelebetWalletTran', -- For RowID
		@sBeginTranCount INT = 0,
		@sRunIndex INT = 1,
		@sRunCnt INT = 0,
		@sEasyBetStoreCardAgentCodeIn VARCHAR(14) = '',
		@sUUID VARCHAR(30) = RollsMary.dbo.fnGetGuid(@pMainCompNo,'TWO'),
		@sXMLStr NVARCHAR(MAX) = ''

	DECLARE 
		@sAgentCodeIn VARCHAR(14),
		@sAmount NUMERIC(18, 4),
		@sCurrCode varchar(3),
		@sRemark NVARCHAR(2000),
		@sCustomerRID BIGINT,
		@sCustomerCName NVARCHAR(50),
		@sTotalCapitalAmt NUMERIC(18, 4),
		@sTotalWinAmt NUMERIC(18, 4),
		@sAgentCodeIn_A VARCHAR(14),
		@sAgentCodeIn_B VARCHAR(14),
		@sRatio NUMERIC(18,4) = 0,
		@sCalRatio NUMERIC(18,4) = 0,

		@sAgentCode_Display NVARCHAR(30),
		@sEasyBetStoreCardAgent_Display NVARCHAR(30),

		@sTotalWalletAmt NUMERIC(18, 4)

	DECLARE @vDataSet_SetTelebetWalletCashout TABLE(
        AgentCodeIn VARCHAR(14),
		Amount NUMERIC(18, 4),
		CurrCode VARCHAR(3),
		Remark NVARCHAR(1500),
		Ratio NUMERIC(18, 4)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	--========================================
	--Get Json
	--========================================
	INSERT INTO @vDataSet_SetTelebetWalletCashout
	(
	    AgentCodeIn,
		Amount,
		CurrCode,
		Remark,
		Ratio
	)
	SELECT *
    FROM OPENJSON(@pJson)		
		WITH (
			AgentCodeIn VARCHAR(14),
			Amount NUMERIC(18, 4),
			CurrCode VARCHAR(3),
			Remark NVARCHAR(1500),
			Ratio NUMERIC(18, 4)
		 );      

    SELECT @pErrCode = 0, @pErrMsg = '';

	--========================================
	--
	--========================================
	BEGIN TRY
		SELECT @sAgentCodeIn = AgentCodeIn ,
			   @sAmount = Amount ,
			   @sCurrCode = CurrCode ,
			   @sRemark = Remark,
			   @sRatio = Ratio,
			   @sCalRatio = (1 - (Ratio/ 100))
		FROM @vDataSet_SetTelebetWalletCashout

		SELECT @sTotalWalletAmt = SUM(twb.Amount) 
		FROM dbo.TelebetWalletBal twb
		WHERE twb.AgentCodeIn = @sAgentCodeIn
			AND twb.CurrCode = @sCurrCode
			AND twb.Ratio = @sRatio

		IF ( ISNULL(@sTotalWalletAmt, 0) < @sAmount) 
		BEGIN
			SET @pErrCode = 001
			SET @pErrMsg = N'錢包餘額不足'
			RETURN;
		END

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

		CREATE TABLE #sTeleBetTranData (
			RunID BIGINT IDENTITY(1,1),
			CompNo INT,
			CageCodeIn VARCHAR(14),
			CounterCd VARCHAR(2),
			AgentCodeIn VARCHAR(14),
			TranAgentCodeIn VARCHAR(14),
			CurrCode VARCHAR(3),
			FundOutCapitalAmt NUMERIC(18, 4),
			FundOutWinAmt NUMERIC(18, 4)
		)
		-------------------------------------------------------------------------------
		SELECT @sAgentCodeIn_A = mst.wValue FROM RollsMary.dbo.mSysTable mst WHERE mst.wItemCode = 'EASYBET_STORE_CARD'
		SELECT @sAgentCodeIn_B = mst.wValue FROM RollsMary.dbo.mSysTable mst WHERE mst.wItemCode = 'EASYBET_B_STORE_CARD'
		
		SELECT TOP 1
			@sCustomerRID = mc.RowID,
			@sCustomerCName = mc.wCustCName
		FROM RollsMary.dbo.mCustomer mc
		WHERE mc.wAgentCodeIn = @sAgentCodeIn
			AND mc.wStatus = 'A'
		ORDER BY mc.wCreateDateTime      

		IF (@sCalRatio = 1) --0佔
		BEGIN
			SET @sEasyBetStoreCardAgentCodeIn = @sAgentCodeIn_A
		END
		ELSE --有佔成
		BEGIN
			SET @sEasyBetStoreCardAgentCodeIn = @sAgentCodeIn_B
		END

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

		--Cash out Amount
		SELECT ROW_NUMBER() OVER (
				ORDER BY twb.CageCodeIn
				) AS RunID,
			twb.CompNo,
			twb.CageCodeIn,
			twb.StoreType,
			SUM(twb.Amount * @sCalRatio) AS wTotAmount --真錢金額
		INTO #sTmpTelebetWalletData
		FROM dbo.TelebetWalletBal twb
		WHERE twb.AgentCodeIn = @sAgentCodeIn
			AND twb.CurrCode = @sCurrCode
			AND twb.Ratio = @sRatio
		GROUP BY twb.CompNo,
			twb.CageCodeIn,
			twb.StoreType,
			twb.CurrCode
		HAVING FLOOR(SUM(twb.Amount * @sCalRatio)) <> 0
		ORDER BY twb.CompNo DESC 

		IF	(SELECT COUNT(*) FROM #sTmpTelebetWalletData md) > 0
		BEGIN
			SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTmpTelebetWalletData 
				
			DECLARE @sRemainCashoutAmt DECIMAL(18,4) = (@sAmount * @sCalRatio)--真錢金額
			WHILE @sRunIndex <= @sRunCnt 
			BEGIN
				DECLARE @sCompNo INT, @sCageCodeIn VARCHAR(14), @sTotalAmount NUMERIC(18, 4)
				--Loop WIN Amount
				SELECT @sCompNo = CompNo, @sCageCodeIn = CageCodeIn, @sTotalAmount = (CASE WHEN (StoreType = 'WIN') THEN wTotAmount ELSE 0 END) FROM #sTmpTelebetWalletData WHERE RunID = @sRunIndex

				IF (@sTotalAmount > 0 AND @sRemainCashoutAmt > 0)
				BEGIN
					IF (@sTotalAmount > @sRemainCashoutAmt)
					BEGIN
						INSERT INTO #sTeleBetTranData
							( CompNo ,
							  CageCodeIn ,
							  CounterCd ,
							  AgentCodeIn ,
							  TranAgentCodeIn ,
							  CurrCode ,
							  FundOutCapitalAmt ,
							  FundOutWinAmt
							)
						VALUES  ( @sCompNo , -- CompNo - int
								  @sCageCodeIn , -- CageCodeIn - varchar(14)
								  '1' , -- CounterCd - varchar(2)
								  @sAgentCodeIn , -- AgentCodeIn - varchar(14)
								  @sEasyBetStoreCardAgentCodeIn , -- TranAgentCodeIn - varchar(14)
								  @sCurrCode , -- CurrCode - varchar(3)
								  0 , -- FundOutCapitalAmt - numeric
								  FLOOR(@sRemainCashoutAmt)  -- FundOutWinAmt - numeric
								)
						SET @sRemainCashoutAmt = 0
					END
					ELSE 
					BEGIN
						INSERT INTO #sTeleBetTranData
							( CompNo ,
							  CageCodeIn ,
							  CounterCd ,
							  AgentCodeIn ,
							  TranAgentCodeIn ,
							  CurrCode ,
							  FundOutCapitalAmt ,
							  FundOutWinAmt
							)
						VALUES  ( @sCompNo , -- CompNo - int
								  @sCageCodeIn , -- CageCodeIn - varchar(14)
								  '1' , -- CounterCd - varchar(2)
								  @sAgentCodeIn , -- AgentCodeIn - varchar(14)
								  @sEasyBetStoreCardAgentCodeIn , -- TranAgentCodeIn - varchar(14)
								  @sCurrCode , -- CurrCode - varchar(3)
								  0 , -- FundOutCapitalAmt - numeric
								  FLOOR(@sTotalAmount)  -- FundOutWinAmt - numeric
								)
						SET @sRemainCashoutAmt = @sRemainCashoutAmt - @sTotalAmount
					END
				END
				SET @sRunIndex = @sRunIndex + 1
			END
			--SET @sRunIndex = @sRunIndex + 1

			-------------------------------------------------------------------------------------------------------
			SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTmpTelebetWalletData 
			WHILE @sRunIndex <= @sRunCnt 
			BEGIN
				--Loop CAPITAL Amount
				SELECT @sCompNo = CompNo, @sCageCodeIn = CageCodeIn, @sTotalAmount = (CASE WHEN (StoreType = 'CAPITAL') THEN wTotAmount ELSE 0 END) FROM #sTmpTelebetWalletData WHERE RunID = @sRunIndex
				
				IF (@sTotalAmount > 0 AND @sRemainCashoutAmt > 0)
				BEGIN
					IF (@sTotalAmount > @sRemainCashoutAmt)
					BEGIN
						INSERT INTO #sTeleBetTranData
							( CompNo ,
								CageCodeIn ,
								CounterCd ,
								AgentCodeIn ,
								TranAgentCodeIn ,
								CurrCode ,
								FundOutCapitalAmt ,
								FundOutWinAmt
							)
						VALUES  ( @sCompNo , -- CompNo - int
									@sCageCodeIn , -- CageCodeIn - varchar(14)
									'1' , -- CounterCd - varchar(2)
									@sAgentCodeIn , -- AgentCodeIn - varchar(14)
									@sEasyBetStoreCardAgentCodeIn , -- TranAgentCodeIn - varchar(14)
									@sCurrCode , -- CurrCode - varchar(3)
									FLOOR(@sRemainCashoutAmt) , -- FundOutCapitalAmt - numeric
									0 -- FundOutWinAmt - numeric
								)
						SET @sRemainCashoutAmt = 0
					END
					ELSE 
					BEGIN
						INSERT INTO #sTeleBetTranData
							( CompNo ,
								CageCodeIn ,
								CounterCd ,
								AgentCodeIn ,
								TranAgentCodeIn ,
								CurrCode ,
								FundOutCapitalAmt ,
								FundOutWinAmt
							)
						VALUES  ( @sCompNo , -- CompNo - int
									@sCageCodeIn , -- CageCodeIn - varchar(14)
									'1' , -- CounterCd - varchar(2)
									@sAgentCodeIn , -- AgentCodeIn - varchar(14)
									@sEasyBetStoreCardAgentCodeIn , -- TranAgentCodeIn - varchar(14)
									@sCurrCode , -- CurrCode - varchar(3)
									FLOOR(@sTotalAmount) , -- FundOutCapitalAmt - numeric
									0  -- FundOutWinAmt - numeric
								)
						SET @sRemainCashoutAmt = @sRemainCashoutAmt - @sTotalAmount
					END
				END

				SET @sRunIndex = @sRunIndex + 1
			END
			--SET @sRunIndex = @sRunIndex + 1
		END

		-- Filter 走 0 蚊
		DELETE d
		FROM #sTeleBetTranData d
		WHERE FundOutCapitalAmt + FundOutWinAmt = 0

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

		IF	(SELECT COUNT(*) FROM #sTeleBetMarkerData md) > 0
		BEGIN
			SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData 
				
			WHILE @sRunIndex <= @sRunCnt 
			BEGIN
				DECLARE @sCanRtnAmt DECIMAL(18,4) = 0, @sIOUAmt DECIMAL(18,4)  = 0, @sIOURefNo VARCHAR(20) = '',
				@sRuniouIndex INT = 1, @sRuniouCnt INT = 0
				SELECT @sCanRtnAmt = (FundOutCapitalAmt + FundOutWinAmt) FROM #sTeleBetTranData WHERE RunID = @sRunIndex
					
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
								SELECT @sRuniouIndex,CompNo,CageCodeIn,CounterCd,@sIOURefNo,@sIOUAmt, CASE WHEN (FundOutCapitalAmt > 0) THEN 'STORE_C' WHEN (FundOutWinAmt > 0) THEN 'WIN' ELSE '' END
								FROM #sTeleBetTranData WHERE RunID = @sRunIndex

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
								SELECT @sRuniouIndex,CompNo,CageCodeIn,CounterCd,@sIOURefNo,@sCanRtnAmt, CASE WHEN (FundOutCapitalAmt > 0) THEN 'STORE_C' WHEN (FundOutWinAmt > 0) THEN 'WIN' ELSE '' END
								FROM #sTeleBetTranData WHERE RunID = @sRunIndex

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

		--SELECT * FROM #sTeleBetTranData stbtd

		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END
		
		IF	@pTryRun = 'N'
		BEGIN
			BEGIN --存回AGENT
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData stbtd 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN

					IF	(SELECT COUNT(*) FROM #sTeleBetTranData it WHERE it.RunID = @sRunIndex AND (it.FundOutCapitalAmt + it.FundOutWinAmt) > 0 )  > 0
					BEGIN
						SET @sXMLStr = '';
																																																																											
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo = CompNo
						,wCageCodeIn = it.CageCodeIn
						,wCounter = CounterCd
						,wUpdBy	= @pUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= @sCustomerCName
						,wCustomerRid = @sCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetTelebetFundOut'	
						,wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
						FROM #sTeleBetTranData it WHERE it.RunID = @sRunIndex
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
						,wCompNo = it.CompNo 
						,wCageCodeIn = it.CageCodeIn 
						,wCounter = it.CounterCd
						,wAmount = it.FundOutCapitalAmt
						,wCurrCode = it.CurrCode
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.FundOutCapitalAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.CurrCode + N' [錢包:' + @sAgentCode_Display + N' - ' + CONVERT(NVARCHAR(20),@sRatio) + N'%]'
						,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.FundOutCapitalAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.CurrCode + N' [錢包:' + @sAgentCode_Display + N' - ' + CONVERT(NVARCHAR(20),@sRatio) + N'%]'
						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList cl
						ON it.CurrCode = cl.wCurr
						INNER JOIN RollsMary.dbo.mAgent ma
						ON ma.wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
						WHERE it.RunID = @sRunIndex AND it.FundOutCapitalAmt >0
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = '1'
						,wStoreType = 'STORE_C'  
						FROM #sTeleBetTranData it 
						WHERE it.RunID = @sRunIndex AND it.FundOutCapitalAmt >0 FOR XML RAW('ChipTranDtl'), TYPE), 

						(SELECT 
						RunData = 'Y'					
						,TranID = 1
						,DtlID = 2
						,wTranSeq = '2'
						,RowID = 0
						,wAgentCodeIn = it.AgentCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = it.CompNo  
						,wCageCodeIn = it.CageCodeIn 
						,wCounter = it.CounterCd
						,wAmount = it.FundOutCapitalAmt 
						,wCurrCode = it.CurrCode			
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.FundOutCapitalAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.CurrCode + N' 由 [' + @sEasyBetStoreCardAgent_Display + N'] ' + CASE WHEN (@sRatio > 0) THEN CONVERT(NVARCHAR(20),@sRatio) + N'佔' ELSE N'' END
						,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.FundOutCapitalAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.CurrCode + N' 由 [' + @sEasyBetStoreCardAgent_Display + N'] ' + CASE WHEN (@sRatio > 0) THEN CONVERT(NVARCHAR(20),@sRatio) + N'佔' ELSE N'' END

						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList cl
						ON it.CurrCode = cl.wCurr
						INNER JOIN RollsMary.dbo.mAgent ma
						ON ma.wAgentCodeIn = it.AgentCodeIn
						WHERE it.RunID = @sRunIndex AND it.FundOutCapitalAmt > 0
						FOR XML RAW('TransferModelDtl'), TYPE),

						(SELECT 
						DtlID = '2'
						,wStoreType = 'STORE_C'  
						FROM #sTeleBetTranData it 
						WHERE it.RunID = @sRunIndex AND it.FundOutCapitalAmt > 0 FOR XML RAW('ChipTranDtl'), TYPE) ,

						(SELECT 
						RunData = 'Y'					
						,TranID = 1
						,DtlID = 3
						,wTranSeq = '3'
						,RowID = 0
						,wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = it.CompNo 
						,wCageCodeIn = it.CageCodeIn 
						,wCounter = it.CounterCd
						,wAmount = it.FundOutWinAmt
						,wCurrCode = it.CurrCode
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.FundOutWinAmt) / 10000 AS numeric(18,4)))) + N'萬' + it.CurrCode + N' [錢包:' + @sAgentCode_Display + N' - ' + CONVERT(NVARCHAR(20),@sRatio) + N'%]'
						,wSysRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.FundOutWinAmt) / 10000 AS numeric(18,4)))) + N'萬' + it.CurrCode + N' [錢包:' + @sAgentCode_Display + N' - ' + CONVERT(NVARCHAR(20),@sRatio) + N'%]'
						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList cl
						ON it.CurrCode = cl.wCurr
						INNER JOIN RollsMary.dbo.mAgent ma
						ON ma.wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
						WHERE it.RunID = @sRunIndex
						AND it.FundOutWinAmt > 0
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = '3'
						,wStoreType = 'WIN'  
						FROM #sTeleBetTranData it 
						WHERE it.RunID = @sRunIndex AND it.FundOutWinAmt > 0 FOR XML RAW('ChipTranDtl'), TYPE), 

						(SELECT 
						RunData = 'Y'					
						,TranID = 2
						,DtlID = 4
						,wTranSeq = '4'
						,RowID = 0
						,wAgentCodeIn = it.AgentCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo= it.CompNo 
						,wCageCodeIn = it.CageCodeIn 
						,wCounter = it.CounterCd
						,wAmount = it.FundOutWinAmt
						,wCurrCode = it.CurrCode				
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.FundOutWinAmt) / 10000 AS numeric(18,4)))) + N'萬' + it.CurrCode + N' 由 [' + @sEasyBetStoreCardAgent_Display + N'] ' + CASE WHEN (@sRatio > 0) THEN CONVERT(NVARCHAR(20),@sRatio) + N'佔' ELSE N'' END
						,wSysRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.FundOutWinAmt) / 10000  AS numeric(18,4)))) + N'萬' + it.CurrCode + N' 由 [' + @sEasyBetStoreCardAgent_Display + N'] ' + CASE WHEN (@sRatio > 0) THEN CONVERT(NVARCHAR(20),@sRatio) + N'佔' ELSE N'' END

						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList cl
						ON it.CurrCode = cl.wCurr
						INNER JOIN RollsMary.dbo.mAgent ma
						ON ma.wAgentCodeIn = it.AgentCodeIn
						WHERE it.RunID = @sRunIndex
						AND it.FundOutWinAmt > 0
						FOR XML RAW('TransferModelDtl'), TYPE),

						(SELECT 
						DtlID = '4'
						,wStoreType = 'WIN'  
						FROM #sTeleBetTranData it 
						WHERE it.RunID = @sRunIndex AND it.FundOutWinAmt > 0 FOR XML RAW('ChipTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))
				
						--SELECT @sXMLStr
						--SELECT '#1'
						INSERT INTO @Result
						exec [RollsMary].[spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @sUUID output,@pErrCode output,@pErrMsg OUTPUT
  --SELECT '#3'
  
						IF @pErrCode > 0 BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END 
					END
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
		
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END 
			--SELECT '#6', * FROM @Result r ROLLBACK;
			SET @sXMLStr = '';
					
			SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							s.CompNo AS CompNo,
							s.CageCodeIn AS CageCodeIn,
							ecs.wDate AS CageDate,
							ecs.wShift AS CageShift,
						    ps.PitDate,
							dbo.fnUTC8Now() AS CrtTimestamp,
							s.AgentCodeIn AS AgentCodeIn,
							'CR' AS TranType,
							'CASH_OUT' AS ActionType,
							CASE WHEN (s.FundOutCapitalAmt > 0) THEN 'CAPITAL' WHEN (s.FundOutWinAmt > 0) THEN 'WIN' END AS StoreType,
							'' AS CapitalType,
							s.CurrCode AS CurrCode,
							@sRatio AS Ratio,
							CASE WHEN (s.FundOutCapitalAmt > 0) THEN s.FundOutCapitalAmt / @sCalRatio WHEN (s.FundOutWinAmt > 0) THEN s.FundOutWinAmt / @sCalRatio END AS Amount, -- 點數
							0 AS AmountC,
							0 AS AmountS,
							0 AS AmountI,
							0 AS AmountCI,
							0 AS AmountMI,
							N'' AS Remark,
							@sUUID AS UUID,	
							'' AS UUIDChipB,
							'' AS UUIDMarker,
							@pUpdBy AS UpdBy,
							@pAuthBy AS AuthBy,
							'C' AS SysStatus,
							'I' AS RecordState
						FROM #sTeleBetTranData s
						INNER JOIN RollsMary.dbo.eCompShift ecs
							ON ecs.wCompNo = s.CompNo
							AND ecs.wCageCodeIn = s.CageCodeIn
							AND ecs.wComplete = 0
						LEFT JOIN dbo.PitShift ps  --2019-02-01 SCM V3 (OP#23489, [SCM V3] 報表) -> 加多一個Column系TelebetWalletTran入面，想加一個叫場面日期PitDate（根據PitShift入場）
							ON ps.CompNo = s.CompNo
									AND ps.CageCodeIn = s.CageCodeIn
									AND ps.EndDT = '2099-12-31 00:00:00'
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
			EXEC [spa].[SetTelebetWalletTran] 
				@pXML = @sXMLStr, -- xml
			    @pMainCompNo = 34, -- int
			    @pTestMode = 0, -- int
			    @pNonceToken = '', -- varchar(64)
			    @pReturnResultSet = 'N', -- char(1)
			    @pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)	
				
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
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





	--//============================================
	--//
	--//============================================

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
END
GO
