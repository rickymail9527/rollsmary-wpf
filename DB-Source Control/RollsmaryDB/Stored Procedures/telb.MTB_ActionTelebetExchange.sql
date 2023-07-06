SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [telb].[MTB_ActionTelebetExchange] (
	@pMainCompNo			INT,
	@pMainCageCodeIn		VARCHAR(14),
	@pMainCounter			VARCHAR(2),
	@pAdmissionID			BIGINT,
	@pUpdBy					BIGINT,
	@pAuthBy				BIGINT,
	@pTryRun				CHAR(1) = 'Y',
	@pRefRid				BIGINT,
	@pNonceToken			VARCHAR(64),
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT,
	@pUUID					VARCHAR(30) OUTPUT
	/*
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200),
	        @pUUID VARCHAR(30);
	EXEC [test].[SCMv3_ActionTelebetExchange] @pMainCompNo = 10,             -- int
	                                          @pMainCageCodeIn = '1000000000',        -- varchar(14)
	                                          @pMainCounter = '1',           -- varchar(2)
	                                          @pAdmissionID = 3183458,            -- bigint
	                                          @pUpdBy = 1000000000,                  -- bigint
	                                          @pAuthBy = 1000000000,                 -- bigint
	                                          @pTryRun = 'Y',                -- char(1)
	                                          @pRefRid = 0,                 -- bigint
	                                          @pNonceToken = '',            -- varchar(64)
	                                          @pErrCode = @pErrCode OUTPUT, -- int
	                                          @pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
	                                          @pUUID = @pUUID OUTPUT        -- varchar(30)

	select @pErrCode, @pErrMsg, @pUUID
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	IF (SELECT tt.SysStage FROM SUNERP.dbo.TelebetTran tt WHERE tt.AdmissionID = @pAdmissionID) <> '308'
	BEGIN
		SET @pErrCode = 001
		SET @pErrMsg = N'記錄未離場 或 已交易'
		RETURN;
	END

	--IF (@pAuthBy <= 0 AND @pTryRun = 'N')
	--BEGIN
	--	SET @pErrCode = 002
	--	SET @pErrMsg = N'授權人不存在'
	--	RETURN;
	--END 
	
	IF (SELECT ISNULL(SUM(ttco.FundInAmt+ttco.WinLoss-ttco.WithdrawalCapital-ttco.WithdrawalWin-ttco.Tips), 0) FROM SUNERP.dbo.TelebetTranCheckOut ttco WHERE ttco.AdmissionID = @pAdmissionID) 
		<> 
	   (SELECT ISNULL(SUM(tghb.CustCurTableBal), 0) FROM SUNERP.dbo.TelebetGameHistBal tghb WHERE tghb.AdmissionID = @pAdmissionID)
	BEGIN
		SET @pErrCode = 7018
		SET @pErrMsg = N'交易有誤'
		RETURN;
	END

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
--	SELECT * FROM  @Result	RETURN

	DECLARE @sTmpInsertTable TABLE (
		RunID INT IDENTITY(1,1),
		CompNo int,
		CageCodeIn varchar(14),
		CageDate date,
		CageShift char(1),
		AgentCodeIn varchar(14),
		StoreType varchar(20),
		CurrCode varchar(3),
		Amount numeric(18, 4),
		AmountC numeric(18, 4),
		AmountS numeric(18, 4),
		AmountI numeric(18, 4),
		AmountCI numeric(18, 4),
		AmountMI numeric(18, 4),
		PointAmount numeric(18, 4),
		PointAmountC numeric(18, 4),
		PointAmountS numeric(18, 4),
		PointAmountI numeric(18, 4),
		PointAmountCI numeric(18, 4),
		PointAmountMI numeric(18, 4),
		Remark nvarchar(1500)
	)
	
	--OP#20113 好E投錢包SMS  -> 電投戶口錢包 寫入Queue
	 DECLARE @sRtnWalletTran AS TABLE (
		RowID  BIGINT
	 );

	Create table #sCurrList_Telebet
	(	
		wCurr varchar(3),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wToCurr varchar(3)		
	);

	CREATE TABLE #sSetTelebetExchange_BPlayResult 
	(
		RowID INT,
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wTranType VARCHAR(2),
		wAgentCodeIn VARCHAR(14),
		wCashChip NUMERIC(18, 9),
		wRemark NVARCHAR(1000),
		wAgentCode NVARCHAR(20),
		wCName NVARCHAR(30),
		wCurrCode VARCHAR(3),
		wGUID VARCHAR(30)
	)

	CREATE TABLE #sTeleBetMarkerData
	(
		RunID BIGINT,
		CompNo INT NOT NULL,
		CageCodeIn VARCHAR(14) NOT NULL,
		CageCounter VARCHAR(2) NOT NULL,
		AgentCodeIn VARCHAR(14) NOT NULL,
		IOURefNo VARCHAR(15),
		Outstanding NUMERIC(18,4),
		CurrCode VARCHAR(3) NOT NULL,
		RtnAmt NUMERIC(18,4)
	)
	
	Insert into #sCurrList_Telebet (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
	EXEC dbo.spqGetCurrList '', 'HKD', '', '';	

	DECLARE @sThisTableName VARCHAR(50) = 'TelebetTranDtl', -- For RowID
		@sBeginTranCount INT = 0,
		@sAgentCodeIn VARCHAR(14) = '',
		--@sTransferAgentCodeIn VARCHAR(14) = '',
		--@sBPlayWinlossAgentCodeIn VARCHAR(14) = '',
		--@sCustomerRID BIGINT,
		--@sCustomerCName NVARCHAR(50),

		@sBPlayTranRID BIGINT,
		@sBPlayRefNo VARCHAR(20) = '',
		@sBPlayCompNo INT,
		@sBPlayCageCodeIn VARCHAR(14),
		@sBPlayResultXml XML,
		@sDocHandle	INT,

		@sRunIndex INT = 1,
		@sRunCnt INT = 0,
		@sUUID VARCHAR(30) = dbo.fnGetGuid(@pMainCompNo,'TBE'),
		@sXMLStr NVARCHAR(MAX) = '',
		@sCalRatio NUMERIC(18,4) = 0,
		--@sRatio_WinLoss NUMERIC(18,4) = 0,
		@sAdmissionIDRemark NVARCHAR(30) = N' [入場編號:' + CAST(@pAdmissionID AS NVARCHAR(10)) + ']'

	DECLARE
		@sWinXMLStr NVARCHAR(MAX) = '',
		@sCapXMLStr NVARCHAR(MAX) = '',
		@sWithdrawal_CapitalTotAmt NUMERIC(18, 4),
		@sWithdrawal_CapitalTotAmtC NUMERIC(18, 4),
		@sWithdrawal_CapitalTotAmtS NUMERIC(18, 4),
		@sWithdrawal_CapitalTotAmtI NUMERIC(18, 4),
		@sWithdrawal_CapitalTotAmtCI NUMERIC(18, 4),
		@sWithdrawal_CapitalTotAmtMI NUMERIC(18, 4)
	
	DECLARE @sRtnAmt NUMERIC(18,4)

	DECLARE @sSCMCount INT = 0, @sSCMStart INT = 1, @sSCMRefNo VARCHAR(20) , @sSCMComp INT, @sCageCodeIn VARCHAR(14), @sTmpBPlayTranRID BIGINT
	--DECLARE @sIsExtGrpAgent VARCHAR(1) = 'N'

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
		IF (@pRefRid = 0)
		BEGIN
			DECLARE @pReturnRID BIGINT;
			EXEC SUNERP.spa.GetRowID @pCompNo = @pMainCompNo,                    -- int
			                         @pTableName = @sThisTableName,                -- varchar(50)
			                         @pReturnRID = @pReturnRID OUTPUT -- bigint
			
			SET @pRefRid = @pReturnRID
		END

		SELECT 
			@sAgentCodeIn = tt.AgentCodeIn,
			--@sCustomerRID = tt.CustomerRID,
			--@sCustomerCName = mc.wCustCName,
			@sCalRatio = (1 - (tt.Ratio/ 100))
			--@sRatio_WinLoss = (1 - (tt.Ratio/ 100))
		FROM SUNERP.dbo.TelebetTran tt
		INNER JOIN dbo.mCustomer mc
			ON tt.CustomerRID = mc.RowID
		WHERE tt.AdmissionID = @pAdmissionID

		--IF (SELECT COUNT(1) FROM RollsMary.dbo.mAgentExt mae WHERE mae.wAgentCodeIn = @sAgentCodeIn AND mae.wIsExtGrp = 'Y') > 0
		--BEGIN
		--	SET @sIsExtGrpAgent = 'Y'

		--	SET @pErrCode = 001
		--	SET @pErrMsg = N'團M不能結算'
		--	RETURN;
		--END

		BEGIN --Check Bplay
			SELECT TOP 1 @sBPlayRefNo = ttpti.RefNo
			FROM SUNERP.dbo.TelebetTranPlayTypeInfo ttpti
			WHERE ttpti.AdmissionID = @pAdmissionID
				AND ttpti.PlayType = 'BPLAY'

			IF (ISNULL(@sBPlayRefNo, '') <> '')
			BEGIN
				SELECT 
					@sBPlayTranRID = RowID,
					@sBPlayCompNo = ebpt.wCompNo,
					@sBPlayCageCodeIn = ebpt.wCageCodeIn
				FROM dbo.eBPlayTran ebpt
				WHERE ebpt.wRefNo = @sBPlayRefNo

				SELECT @sCalRatio = (1 - (ebpta.wRatio/ 100)) 
				FROM dbo.eBPlayTranAgent ebpta
				WHERE ebpta.wBPlayTranRID = @sBPlayTranRID
					AND wAgentCodeIn = @sAgentCodeIn

				IF (SELECT COUNT(1) FROM dbo.eSCMv3_BPlayTran esmbpt WHERE esmbpt.wRefBPlayNo = @sBPlayRefNo) = 0
				BEGIN
					SET @pErrCode = 001
					SET @pErrMsg = N'記錄未離場 或 未結算'
					RETURN;
				END
				--SET @sRatio_WinLoss = 1 -- 2019-03-21, 如果係有B單, 100% 存入代理戶口, 佔成靠B數交易
			END

		END

		--IF (ISNULL(@sBPlayRefNo, '') = '') --0佔
		--BEGIN
		--	SELECT @sTransferAgentCodeIn = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SCMV3_STORE_CARD'
		--END
		--ELSE --有佔成
		--BEGIN
		--	SELECT @sTransferAgentCodeIn = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SCMV3_B_STORE_CARD'
		--	SELECT @sBPlayWinlossAgentCodeIn = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode ='BPLAY_EXCHANGE_CARD01'
		--END

		BEGIN -- Cal Result
			-- Floating point overflow
			SELECT 
				ttco.CompNo,
				ttco.CageCodeIn,
				CASE WHEN (
				(SUM(ttco.FundInAmt - ttco.WithdrawalCapital))
				+
				(SUM(ttco.WinLoss - ttco.WithdrawalWin))
				-
				CAST(FLOOR(SUM(ttco.FundInAmt - ttco.WithdrawalCapital)) AS NUMERIC(18, 4))
				-
				CAST(FLOOR(SUM(ttco.WinLoss - ttco.WithdrawalWin)) AS NUMERIC(18, 4))
				-
				(SUM(ttco.Tips))
				) >= 1 THEN 1 ELSE 0 END AS wOverFlowPoint
			INTO #sTeleBetOverfloatPointData
			FROM SUNERP.dbo.TelebetTranCheckOut ttco
			WHERE ttco.AdmissionID = @pAdmissionID
			GROUP BY 
				ttco.CompNo,
				ttco.CageCodeIn

			--Capital Amount
			;WITH cteCheckOutData AS (
				SELECT 
					ttco.CompNo,
					ttco.CageCodeIn,
					tt.AgentCodeIn,
					tt.CurrCode,
					FLOOR(SUM(ttco.FundInAmt - ttco.WithdrawalCapital)) AS CapitalAmt,
					FLOOR(SUM(ttco.Tips)) AS TipsAmt
				FROM SUNERP.dbo.TelebetTranCheckOut ttco
				INNER JOIN SUNERP.dbo.TelebetTran tt
					ON tt.AdmissionID = ttco.AdmissionID
				WHERE ttco.AdmissionID = @pAdmissionID
				GROUP BY 
					ttco.CompNo,
					ttco.CageCodeIn,
					tt.AgentCodeIn,
					tt.CurrCode
			)
			SELECT ROW_NUMBER() OVER (ORDER BY ccod.CageCodeIn) AS wRunID,
					ccod.CompNo ,
					ccod.CageCodeIn ,
					'1' AS CageCounter,
					ccod.AgentCodeIn ,
					ccod.CapitalAmt ,
					ccod.TipsAmt,
					ccod.CurrCode
			INTO #sTeleBetCapitalData
			FROM cteCheckOutData ccod

			--WinLoss
			;WITH cteCapitalAmt AS (
				SELECT hd.CompNo,hd.CageCodeIn,hd.CageCounter,SUM(hd.CapitalAmt) AS wCapitalAmt,SUM(hd.TipsAmt) AS wTipsAmt
				FROM #sTeleBetCapitalData hd
				GROUP BY hd.CompNo,hd.CageCodeIn,hd.CageCounter
			) ,
			cteWinLoss AS (
				SELECT 
					ttco.CompNo,
					ttco.CageCodeIn,
					'1' AS CageCounter,
					tt.AgentCodeIn,
					'' AS TranAgentCodeIn,
					FLOOR(SUM(ttco.WinLoss - ttco.WithdrawalWin)) AS wWinLoss,
					tt.CurrCode
				FROM SUNERP.dbo.TelebetTranCheckOut ttco
				INNER JOIN SUNERP.dbo.TelebetTran tt
					ON tt.AdmissionID = ttco.AdmissionID
				WHERE tt.AdmissionID = @pAdmissionID
				GROUP BY 
					ttco.CompNo,
					ttco.CageCodeIn,
					tt.AgentCodeIn,
					tt.CurrCode
			)
			SELECT 
				ROW_NUMBER() OVER (ORDER BY wl.CompNo) AS RunID
				,wl.CompNo
				,wl.CageCodeIn
				,wl.CageCounter
				,ecs.wDate AS CageDate
				,ecs.wShift AS CageShift
				,wl.AgentCodeIn
				,wl.CurrCode
				,ISNULL(cca.wCapitalAmt,0) AS HoldAmt
				,ISNULL(cca.wTipsAmt,0) AS wTipsAmt
				,wl.wWinLoss + ISNULL(stofpd.wOverFlowPoint, 0) AS WinLoss
				,ISNULL(cca.wCapitalAmt,0) + wl.wWinLoss - ISNULL(cca.wTipsAmt,0) + ISNULL(stofpd.wOverFlowPoint, 0) AS BalAmt -- 館剩餘金額
				,CAST(0 AS NUMERIC(18, 4)) AS TranOutAmt -- 館實際要轉出金額
				,CAST(0 AS NUMERIC(18, 4)) AS TranInAmt -- 館實際要轉入金額
				,CAST(0 AS NUMERIC(18, 4)) AS RtnAgentAmt -- 實際存入AGENT 金額
				-----------------------------------Agent交收數
				,CAST(0 AS NUMERIC(18, 4)) AS Agent_RtnAgentAmt_Store_C -- 實際存入AGENT 金額 存C
				,CAST(0 AS NUMERIC(18, 4)) AS Agent_RtnAgentAmt_WIN -- 實際存入AGENT 金額 WIN
			INTO #sTeleBetTranData
			FROM cteWinLoss wl
			INNER JOIN dbo.eCompShift ecs
				ON ecs.wCompNo = wl.CompNo
				AND ecs.wCageCodeIn = wl.CageCodeIn
				AND ecs.wComplete = 0
			LEFT JOIN cteCapitalAmt cca
				ON wl.CompNo = cca.CompNo
					AND wl.CageCodeIn = cca.CageCodeIn
					AND wl.CageCounter = cca.CageCounter
			LEFT JOIN #sTeleBetOverfloatPointData stofpd
				ON stofpd.CompNo = wl.CompNo
					AND stofpd.CageCodeIn = wl.CageCodeIn
			---------------------------------------------------------------------------------------
			--Cal Bal Transaction
			DECLARE @pTotalTranOutAmt NUMERIC(18,4)

			CREATE TABLE #sTeleBetInternalTran  (
				RunID INT IDENTITY,
				CompNo_fm INT,
				CageCodeIn_fm VARCHAR(14),
				Counter_fm VARCHAR(2),
				CompNo_to INT,
				CageCodeIn_to VARCHAR(14),
				Counter_to VARCHAR(2),
				CurrCode VARCHAR(3),
				Amount DECIMAL(18,4)
			)

			SELECT 
				ROW_NUMBER() OVER (ORDER BY WinLoss) AS RunID, 
				CompNo,
				CageCodeIn,
				CageCounter,
				AgentCodeIn,
				CurrCode,
				HoldAmt,
				WinLoss,
				BalAmt,
				TranOutAmt,
				TranInAmt,
				RtnAgentAmt
			INTO #stmpTeleBetTranData 
			FROM #sTeleBetTranData WHERE BalAmt < 0

			SELECT @pTotalTranOutAmt = SUM(stbtd.BalAmt) FROM #stmpTeleBetTranData stbtd

			IF	(SELECT COUNT(*) FROM #stmpTeleBetTranData) > 0 
			BEGIN
				DECLARE @sRunIndex_Source INT = 1, @sRunCnt_Source INT = 0

				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #stmpTeleBetTranData

				WHILE @sRunIndex <= @sRunCnt
				BEGIN
					IF OBJECT_ID('tempdb..#stmpTeleBetTranData_Source') IS NOT NULL
					DROP TABLE #stmpTeleBetTranData_Source

					--Find wBalAmt > 0 
					SELECT 
						ROW_NUMBER() OVER (ORDER BY WinLoss) AS RunID, 
						CompNo,
						CageCodeIn,
						CageCounter,
						AgentCodeIn,
						CurrCode,
						HoldAmt,
						WinLoss,
						BalAmt,
						TranOutAmt,
						TranInAmt,
						RtnAgentAmt
					INTO #stmpTeleBetTranData_Source 
					FROM #sTeleBetTranData WHERE BalAmt - TranOutAmt > 0

					SET @sRunIndex_Source = 1
					SELECT @sRunCnt_Source = COUNT(*) FROM #stmpTeleBetTranData_Source

					IF	@sRunCnt_Source > 0
					BEGIN
						WHILE @sRunIndex_Source <= @sRunCnt_Source
						BEGIN
							IF @pTotalTranOutAmt < 0
							BEGIN
								DECLARE 
									@sTranOutAmt DECIMAL(18,4) = 0, 
									@sTranInAmt DECIMAL(18,4) = 0

								SELECT @sTranOutAmt = BalAmt - TranOutAmt FROM #stmpTeleBetTranData_Source WHERE RunID = @sRunIndex_Source

								UPDATE td
								SET TranInAmt = TranInAmt + CASE WHEN @sTranOutAmt > 0 
													 THEN 
														(CASE WHEN @sTranOutAmt > (BalAmt + TranInAmt) * - 1 
														      THEN (BalAmt + TranInAmt) * - 1 
															  ELSE @sTranOutAmt 
														 END) 
													 ELSE 0 
												END,
									@sTranInAmt = CASE WHEN @sTranOutAmt > 0 
													 THEN 
														(CASE WHEN @sTranOutAmt > (BalAmt + TranInAmt) * - 1 
														      THEN (BalAmt + TranInAmt) * - 1 
															  ELSE @sTranOutAmt 
														 END) 
													 ELSE 0 
												END
								FROM #stmpTeleBetTranData td
								WHERE RunID = @sRunIndex
									AND (BalAmt + TranInAmt) < 0

								UPDATE td
								SET td.TranOutAmt = td.TranOutAmt + @sTranInAmt
								FROM #stmpTeleBetTranData_Source td
								WHERE td.RunID = @sRunIndex_Source

								SET @pTotalTranOutAmt = @pTotalTranOutAmt + @sTranInAmt

								--SELECT * FROM #stmpTeleBetTranData_Source
								--SELECT * FROM #stmpTeleBetTranData

								--Insert Internal Tran-------------------------------------------------------------------------------------------------------------
								INSERT INTO #sTeleBetInternalTran (
									CompNo_fm,
									CageCodeIn_fm,
									Counter_fm,
									CompNo_to,
									CageCodeIn_to,
									Counter_to,
									CurrCode,
									Amount
								)
								SELECT 
									tds.CompNo AS wCompNo_fm,
									tds.CageCodeIn AS wCageCodeIn_fm,
									tds.CageCounter AS wCounter_fm,
									td.CompNo AS wCompNo_to,
									td.CageCodeIn AS wCageCodeIn_to,
									td.CageCounter AS wCounter_to,
									tds.CurrCode,
									@sTranInAmt AS wAmount
								FROM #stmpTeleBetTranData_Source tds
								LEFT JOIN #stmpTeleBetTranData td
									ON 1 = 1
								WHERE tds.RunID = @sRunIndex_Source
									AND td.RunID = @sRunIndex
									AND @sTranInAmt > 0

								--Update Data----------------------------------------------------------------------------------------------------------------------
								UPDATE td
								SET td.TranOutAmt = tds.TranOutAmt
								FROM #sTeleBetTranData td
								INNER JOIN #stmpTeleBetTranData_Source tds
									ON td.CompNo = tds.CompNo
										AND td.CageCodeIn = tds.CageCodeIn
										AND td.CageCounter = tds.CageCounter
								WHERE tds.RunID = @sRunIndex_Source

							END
							SET @sRunIndex_Source = @sRunIndex_Source + 1
						END
					END
				
					UPDATE td
					SET td.TranInAmt = tds.TranInAmt
					FROM #sTeleBetTranData td
					INNER JOIN #stmpTeleBetTranData tds
						ON td.CompNo = tds.CompNo
							AND td.CageCodeIn = tds.CageCodeIn
							AND td.CageCounter = tds.CageCounter
					WHERE tds.RunID = @sRunIndex

					--SELECT * FROM #stmpTeleBetTranData WHERE wRunID = @sRunIndex

					SET @sRunIndex = @sRunIndex + 1
				END
			END

			--Update Rtn Amount
			UPDATE ttd
			SET RtnAgentAmt = BalAmt - TranOutAmt + TranInAmt
			FROM #sTeleBetTranData ttd
			
		END

		BEGIN  --Update StoreC Win
			IF	(SELECT COUNT(*) FROM #sTeleBetTranData) > 0 
			BEGIN
				DECLARE @sHoldAmt DECIMAL(18,4) = 0, @sAgentRtnAmt DECIMAL(18,4)

				SELECT @sHoldAmt = SUM(HoldAmt) FROM #sTeleBetTranData
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData

				WHILE @sRunIndex <= @sRunCnt
				BEGIN
					SELECT @sAgentRtnAmt = CASE WHEN RtnAgentAmt > 0 THEN RtnAgentAmt ELSE 0 END  FROM #sTeleBetTranData WHERE RunID = @sRunIndex
					
					UPDATE td SET 
					td.Agent_RtnAgentAmt_Store_C = CASE WHEN @sAgentRtnAmt > @sHoldAmt THEN @sHoldAmt ELSE @sAgentRtnAmt END 
					,td.Agent_RtnAgentAmt_WIN = CASE WHEN @sAgentRtnAmt > @sHoldAmt THEN @sAgentRtnAmt - @sHoldAmt ELSE 0 END 
					FROM  #sTeleBetTranData td WHERE RunID = @sRunIndex
					SET @sHoldAmt = CASE WHEN @sAgentRtnAmt > @sHoldAmt THEN 0 ELSE @sHoldAmt - @sAgentRtnAmt END 

					SET @sRunIndex = @sRunIndex + 1
				END

			END
		END
		
		BEGIN -- 變回0佔點數 為了存回Wallet
			SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData stbtd 
			
			WHILE @sRunIndex <= @sRunCnt 
			BEGIN

				IF	(SELECT COUNT(*) FROM #sTeleBetTranData it WHERE it.RunID = @sRunIndex AND it.Agent_RtnAgentAmt_Store_C > 0 )  > 0
				BEGIN
					--Insert Capital 
					INSERT INTO @sTmpInsertTable
					(
						CompNo, CageCodeIn, CageDate, CageShift, AgentCodeIn,
						StoreType, CurrCode, Amount, 
						AmountC,AmountS,AmountI,AmountCI,AmountMI,
						PointAmount, 
						PointAmountC,PointAmountS,PointAmountI,PointAmountCI,PointAmountMI,
						Remark
					)
					SELECT 
						it.CompNo, it.CageCodeIn, it.CageDate, it.CageShift, it.AgentCodeIn,
						'CAPITAL', it.CurrCode, FLOOR(it.Agent_RtnAgentAmt_Store_C * @sCalRatio),
						0,0,0,0,0,
						it.Agent_RtnAgentAmt_Store_C,
						0,0,0,0,0,
						@sAdmissionIDRemark 
					FROM #sTeleBetTranData it 
					WHERE it.RunID = @sRunIndex 
				END
					
				IF	(SELECT COUNT(*) FROM #sTeleBetTranData it WHERE it.RunID = @sRunIndex AND it.Agent_RtnAgentAmt_WIN > 0 )  > 0
				BEGIN							
					--Insert WinC 
					INSERT INTO @sTmpInsertTable 
					(
						CompNo, CageCodeIn, CageDate, CageShift, AgentCodeIn,
						StoreType, CurrCode, Amount,
						AmountC,AmountS,AmountI,AmountCI,AmountMI,
						PointAmount, 
						PointAmountC,PointAmountS,PointAmountI,PointAmountCI,PointAmountMI,
						Remark
					)
					SELECT 
						it.CompNo, it.CageCodeIn, it.CageDate, it.CageShift, it.AgentCodeIn,
						'WIN', it.CurrCode, FLOOR(it.Agent_RtnAgentAmt_WIN * @sCalRatio), 
						0,0,0,0,0,
						it.Agent_RtnAgentAmt_WIN , 
						0,0,0,0,0,
						@sAdmissionIDRemark
					FROM #sTeleBetTranData it 
					INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = it.AgentCodeIn
					WHERE it.RunID = @sRunIndex
				END

				SET @sRunIndex = @sRunIndex + 1
			END		
		END
		--Checking******-------------------------------------------------------------------------------------------------------------------------------
		IF (
				SELECT SUM(stit.Amount)
				FROM @sTmpInsertTable stit
				) <> (
				SELECT SUM(FLOOR((ttco.FundInAmt + ttco.WinLoss - ttco.Tips - ttco.WithdrawalCapital - ttco.WithdrawalWin) * @sCalRatio))
				FROM SUNERP.dbo.TelebetTranCheckOut ttco
				WHERE ttco.AdmissionID = @pAdmissionID
				)
		BEGIN
			SET @pErrCode = 7018
			SET @pErrMsg = N'交易有誤'
			RETURN;
		END

		BEGIN --處理回本金比例
			SELECT 
				@sWithdrawal_CapitalTotAmt = SUM(ttd.Amount)  ,
				@sWithdrawal_CapitalTotAmtC  = SUM(ttd.AmountC) ,
				@sWithdrawal_CapitalTotAmtS  = SUM(ttd.AmountS) ,
				@sWithdrawal_CapitalTotAmtI  = SUM(ttd.AmountI) ,
				@sWithdrawal_CapitalTotAmtCI = SUM(ttd.AmountCI),
				@sWithdrawal_CapitalTotAmtMI = SUM(ttd.AmountMI)
			FROM SUNERP.dbo.TelebetTranDtl ttd
			WHERE ttd.ActionType IN ('FUND_IN', 'FUND_IN_REQUEST', 'TRANSFER_FUND_IN')
				AND ttd.SysStatus = 'C'
				AND ttd.AdmissionID = @pAdmissionID
			GROUP BY ttd.AdmissionID

			DECLARE
				@sWithdrawal_CapitalAmt		NUMERIC(18,4) = 0,
				@sStoreType					VARCHAR(20),
				@sAmountC					NUMERIC(18,4) = 0,
				@sAmountS					NUMERIC(18,4) = 0,
				@sAmountI					NUMERIC(18,4) = 0,
				@sAmountCI					NUMERIC(18,4) = 0,
				@sAmountMI					NUMERIC(18,4) = 0,
				@sAmountDiff				NUMERIC(18,4) = 0,

				@sWithdrawal_CapitalPointAmt NUMERIC(18,4) = 0,
				@sPointAmountC				NUMERIC(18,4) = 0,
				@sPointAmountS				NUMERIC(18,4) = 0,
				@sPointAmountI				NUMERIC(18,4) = 0,
				@sPointAmountCI				NUMERIC(18,4) = 0,
				@sPointAmountMI				NUMERIC(18,4) = 0,
				@sPointAmountDiff			NUMERIC(18,4) = 0

			SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM @sTmpInsertTable 
				
			WHILE @sRunIndex <= @sRunCnt 
			BEGIN
					
				SELECT 
					@sWithdrawal_CapitalAmt = stit.Amount,
					@sWithdrawal_CapitalPointAmt = stit.PointAmount,
					@sStoreType = stit.StoreType
				FROM @sTmpInsertTable stit
				WHERE stit.RunID = @sRunIndex
					
				IF (@sStoreType = 'CAPITAL')
				BEGIN
					SELECT @sWithdrawal_CapitalAmt, @sWithdrawal_CapitalTotAmtC,  @sWithdrawal_CapitalTotAmt
					SELECT @sWithdrawal_CapitalAmt, @sWithdrawal_CapitalTotAmtCI,  @sWithdrawal_CapitalTotAmt
					SET @sAmountC  = ROUND(@sWithdrawal_CapitalAmt * @sWithdrawal_CapitalTotAmtC / @sWithdrawal_CapitalTotAmt, 0)
					SET @sAmountS  = ROUND(@sWithdrawal_CapitalAmt * @sWithdrawal_CapitalTotAmtS / @sWithdrawal_CapitalTotAmt, 0)
					SET @sAmountI  = ROUND(@sWithdrawal_CapitalAmt * @sWithdrawal_CapitalTotAmtI / @sWithdrawal_CapitalTotAmt, 0)
					SET @sAmountCI = ROUND(@sWithdrawal_CapitalAmt * @sWithdrawal_CapitalTotAmtCI / @sWithdrawal_CapitalTotAmt, 0)
					SET @sAmountMI = ROUND(@sWithdrawal_CapitalAmt * @sWithdrawal_CapitalTotAmtMI / @sWithdrawal_CapitalTotAmt, 0)

					SET @sPointAmountC  = ROUND(@sWithdrawal_CapitalPointAmt * @sWithdrawal_CapitalTotAmtC / @sWithdrawal_CapitalTotAmt, 0)
					SET @sPointAmountS  = ROUND(@sWithdrawal_CapitalPointAmt * @sWithdrawal_CapitalTotAmtS / @sWithdrawal_CapitalTotAmt, 0)
					SET @sPointAmountI  = ROUND(@sWithdrawal_CapitalPointAmt * @sWithdrawal_CapitalTotAmtI / @sWithdrawal_CapitalTotAmt, 0)
					SET @sPointAmountCI = ROUND(@sWithdrawal_CapitalPointAmt * @sWithdrawal_CapitalTotAmtCI / @sWithdrawal_CapitalTotAmt, 0)
					SET @sPointAmountMI = ROUND(@sWithdrawal_CapitalPointAmt * @sWithdrawal_CapitalTotAmtMI / @sWithdrawal_CapitalTotAmt, 0)
					
					SET @sAmountDiff = @sWithdrawal_CapitalAmt - (@sAmountC + @sAmountS + @sAmountI + @sAmountCI + @sAmountMI);
					SET @sPointAmountDiff = @sWithdrawal_CapitalPointAmt - (@sPointAmountC + @sPointAmountS + @sPointAmountI + @sPointAmountCI + @sPointAmountMI);
					--處理小數點
					IF (@sAmountDiff <> 0)
					BEGIN
						IF (@sAmountCI > 0) SET @sAmountCI = @sAmountCI + @sAmountDiff;
						ELSE IF (@sAmountI > 0) SET @sAmountI = @sAmountI + @sAmountDiff;
						ELSE IF (@sAmountMI > 0) SET @sAmountMI = @sAmountMI + @sAmountDiff;
						ELSE IF (@sAmountS > 0) SET @sAmountS = @sAmountS + @sAmountDiff;
						ELSE IF (@sAmountC > 0) SET @sAmountC = @sAmountC + @sAmountDiff;
					END
					IF (@sPointAmountDiff <> 0)
					BEGIN
						IF (@sPointAmountCI > 0) SET @sPointAmountCI = @sPointAmountCI + @sPointAmountDiff;
						ELSE IF (@sPointAmountI > 0) SET @sPointAmountI = @sPointAmountI + @sPointAmountDiff;
						ELSE IF (@sPointAmountMI > 0) SET @sPointAmountMI = @sPointAmountMI + @sPointAmountDiff;
						ELSE IF (@sPointAmountS > 0) SET @sPointAmountS = @sPointAmountS + @sPointAmountDiff;
						ELSE IF (@sPointAmountC > 0) SET @sPointAmountC = @sPointAmountC + @sPointAmountDiff;
					END

					UPDATE stit
					SET 
						stit.AmountC = @sAmountC,
						stit.AmountS = @sAmountS,
						stit.AmountI = @sAmountI,
						stit.AmountCI = @sAmountCI,
						stit.AmountMI = @sAmountMI,
						
						stit.PointAmountC = @sPointAmountC,
						stit.PointAmountS = @sPointAmountS,
						stit.PointAmountI = @sPointAmountI,
						stit.PointAmountCI = @sPointAmountCI,
						stit.PointAmountMI = @sPointAmountMI
					FROM @sTmpInsertTable stit
					WHERE stit.RunID = @sRunIndex
				END
				ELSE 
				BEGIN
					--WIN
					UPDATE stit
					SET 
						stit.AmountC = stit.Amount
					FROM @sTmpInsertTable stit
					WHERE stit.RunID = @sRunIndex
				END

				SET @sRunIndex = @sRunIndex + 1;
			END
        END 
		
		--Result For Checking------------------------------------------------------------------------------------------------------------
		--SELECT '@sTmpInsertTable', * FROM @sTmpInsertTable stit
		--SELECT '#sTeleBetTranData',* FROM #sTeleBetTranData

		------------------------------------------------------------------------------------------------------
		DECLARE @pTelebetRtnAmt NUMERIC(18,4) = 0
		SELECT @pTelebetRtnAmt = SUM(Amount) FROM @sTmpInsertTable
		SET @pTelebetRtnAmt = ISNULL(@pTelebetRtnAmt,0)

		--SELECT @pTelebetRtnAmt
		------------------------------------------------------------------------------------------------------
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END
		IF (@pTryRun = 'N')
		BEGIN
			PRINT  @sUUID 
			SELECT @sXMLStr = (
					SELECT 
						@pAdmissionID AS AdmissionID,
						@sUUID AS UUID,
						@pRefRid AS RefRID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			DECLARE 
				@pTelebetTranDtlRid  BIGINT

			EXEC SUNERP.spa.SetProcessTelebetTran @pMainCompNo = @pMainCompNo,                                 -- int
			                               @pActionType = 'EXCHANGE',                 -- varchar(30)
			                               @pXML = @sXMLStr,                                  -- xml
			                               @pUpdBy = 1000000000,                              -- bigint
			                               @pTestMode = 0,                                   -- int
			                               @pNonceToken = '',                                -- varchar(64)
			                               @pErrCode = @pErrCode OUTPUT,                     -- int
			                               @pErrMsg = @pErrMsg OUTPUT,                       -- nvarchar(200)
			                               @pTelebetTranDtlRid = @pTelebetTranDtlRid OUTPUT  -- bigint

			
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			BEGIN
				BEGIN --存回agent wallet
					SET @sXMLStr = '';
					SELECT @sXMLStr = (
								SELECT 
									0 AS RowID,
									s.CompNo AS CompNo,
									s.CageCodeIn AS CageCodeIn,
									s.CageDate AS CageDate,
									s.CageShift AS CageShift,
									ps.PitDate,--PitData
									dbo.fnUTC8Now() AS CrtTimestamp,
									s.AgentCodeIn,
									'CS' AS TranType, 
									'PLAY_EXIT_SETTLE' AS ActionType,
									s.StoreType AS StoreType,
									'' AS CapitalType,
									s.CurrCode AS CurrCode,
									0 AS Ratio,
									s.Amount AS Amount,
									s.AmountC AS AmountC,
									s.AmountS AS AmountS,
									s.AmountI AS AmountI,
									s.AmountCI AS AmountCI,
									s.AmountMI AS AmountMI,
									'C' AS SysStatus,
									s.Remark AS Remark,
									@sUUID AS UUID,
									'' AS UUIDChipB,
									'' AS UUIDMarker,
									1000000000 AS UpdBy,
									1000000000 AS AuthBy,
									'I' AS RecordState
								FROM @sTmpInsertTable s
									LEFT JOIN SUNERP.dbo.PitShift ps  --2019-03-18 SCM V3 (OP#23489, [SCM V3] 報表) -> 加多一個Column系TelebetWalletTran入面，想加一個叫場面日期PitDate（根據PitShift入場）
									ON ps.CompNo = s.CompNo
											AND ps.CageCodeIn = s.CageCodeIn
											AND ps.EndDT = '2099-12-31 00:00:00'
								FOR XML RAW('Record'),
									ROOT('DataSet')
								);
						
					INSERT INTO @sRtnWalletTran ( RowID )	
					EXEC SUNERP.spa.SetTelebetWalletTran @pXML = @sXMLStr,                 -- xml
												  @pMainCompNo = @pMainCompNo,             -- int
												  @pTestMode = 0,               -- int
												  @pNonceToken = '',            -- varchar(64)
												  @pReturnResultSet = 'Y',       -- char(1)
												  @pErrCode = @pErrCode OUTPUT, -- int
												  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END

			
					-----
					-- Insert WalletSourceDtl
					SET @sWinXMLStr = '';
					
					SELECT @sWinXMLStr = (
								SELECT stit.CompNo,
									   stit.CageCodeIn,
									   stit.CurrCode,
									   stit.Amount AS WinAmount
								FROM @sTmpInsertTable stit
								WHERE stit.StoreType = 'WIN'
								FOR XML RAW('Record'),
									ROOT('DataSet')
								);

					SET @sCapXMLStr = '';
					
					SELECT @sCapXMLStr = (
								SELECT 
									SUM(stit.AmountC) AS RealAmountC, 
									SUM(stit.AmountS) AS RealAmountS, 
									SUM(stit.AmountI) AS RealAmountI, 
									SUM(stit.AmountCI) AS RealAmountCI,
									SUM(stit.AmountMI) AS RealAmountMI,
									SUM(stit.PointAmountC) AS PointAmountC, 
									SUM(stit.PointAmountS) AS PointAmountS, 
									SUM(stit.PointAmountI) AS PointAmountI, 
									SUM(stit.PointAmountCI) AS PointAmountCI,
									SUM(stit.PointAmountMI) AS PointAmountMI
								FROM @sTmpInsertTable stit
								WHERE stit.StoreType = 'CAPITAL'
								FOR XML RAW('Record'),
									ROOT('DataSet')
								);

					--SELECT @sWinXMLStr, @sWithdrawal_CapitalAmtC, @sWithdrawal_CapitalAmtS, @sWithdrawal_CapitalAmtI, @sWithdrawal_CapitalAmtCI, @sWithdrawal_CapitalAmtMI
					EXEC [SUNERP].[spa].[SetProcessAdmissionToWalletSourceDtl] @pAdmissionID = @pAdmissionID,            -- bigint
																	  @pUUID = @sUUID,                  -- varchar(30)
																	  @pWin_XML = @sWinXMLStr,             -- xml
																	  @pCap_XML= @sCapXMLStr,         -- numeric(18, 4)
																	  @pMainCompNo = @pMainCompNo,             -- int
																	  @pTestMode = 0,               -- int
																	  @pNonceToken = '',            -- varchar(64)
																	  @pErrCode = @pErrCode OUTPUT, -- int
																	  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END

					-- Return result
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
						,DtlID = rs.RunID
						,wTranSeq = rs.RunID
						,wTranSubSeq =  rs.RunID
						,wTransferTranType = 'TO' 
						,wTranType = 'CSP'					
						,wTransferType = 'POINT'
						,wType = 'B'
						,wStoreType = ''
						,wRefNo = ''
						,RowID = 0
						,wTranAgentCodeIn = rs.AgentCodeIn
						,wTranAgentCode = ma.wAgentCode
						,wTranAgentCode_Display = ma.wAgentCode_Display
						,wRelateAgentCodeIn = ''
						,wRelateAgentCode = ''
						,wCompNo = @sBPlayCompNo
						--,wCompCName = ''
						,wCompCName = mc.wCName --2019-03-25 Fix Poup有公司名稱沒顯示
						,wLocationGrp = ''
						,wCageCodeIn = @sBPlayCageCodeIn
						--,wCageCName = ''
						,wCageCName = mca.wCName
						,wCounter = 1
						,wCurrCode = rs.CurrCode
						,wCurDateTime = dbo.fnUTC8Now()
						,wRemark = rs.Remark
						,wSysRemark = rs.Remark
						,wIsInternalTran = 'N'
						,wAmount = rs.Amount
						,wAmountHKD = rs.Amount * sclt.wFxRate
						,wFxRate = 1
						,wFxRateToHKD = sclt.wFxRate
						,wPenalty = 0
						,wPenaltyHKD = 0
						,wAction = 'A'
						,wCustomerRID = 0 
						,wCustomer = ''
						,wPrtPage = ''
						FROM @sTmpInsertTable rs
						INNER JOIN dbo.mAgent ma
						ON rs.AgentCodeIn = ma.wAgentCodeIn
						INNER JOIN #sCurrList_Telebet sclt
							ON rs.CurrCode = sclt.wCurr
						--2019-03-25 Fix Poup有公司名稱沒顯示
						LEFT JOIN dbo.mCompany mc  
								ON  mc.wCompNo = rs.CompNo
						LEFT JOIN dbo.mCage mca
								ON  mca.wCageCodeIn = rs.CageCodeIn
				
				END

				IF @sBPlayTranRID IS NOT NULL AND ISNULL(@sBPlayRefNo,'') != ''
				BEGIN --B數
					SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), * 
					INTO #sSCMBPlay_Real
					FROM dbo.eSCMv3_BPlayTran 					
					WHERE wRefBPlayNo = @sBPlayRefNo
										
					SELECT @sSCMCount = COUNT(*) FROM #sSCMBPlay_Real

					WHILE (@sSCMStart <= @sSCMCount)		
					BEGIN

						SELECT @sTmpBPlayTranRID = RowID, @sSCMComp = wCompNo, @sCageCodeIn = wCageCodeIn FROM #sSCMBPlay_Real WHERE wRowNum = @sSCMStart

						SET @sRtnAmt = iif(@sSCMStart=1,@pTelebetRtnAmt,0)

						EXEC spa.SetSCMv3_BPlayExchange 
								@pMainCompNo = @pMainCompNo,                        -- int
								@pMainCageCodeIn = @pMainCageCodeIn,                   -- varchar(14)
								@pMainCounter = @pMainCounter,                      -- varchar(2)
								@pBPlayTranRID = @sTmpBPlayTranRID,                      -- bigint
								@pCompNo = @sSCMComp,                            -- int
								@pCageCodeIn = @sCageCodeIn,                       -- varchar(14)
								@pCounter = '1',                          -- varchar(2)
								@pUpdBy = @pUpdBy,                             -- bigint
								@pAuthBy = @pAuthBy,                            -- bigint
								@pRunInsert = 'Y',                        -- char(1)
								@pRtnCode = @pErrCode OUTPUT,            -- int
								@pErrMessage = @pErrMsg OUTPUT,      -- nvarchar(2000)
								@pGuid = @sUUID,                  -- varchar(30)
								@pIsRtnTable = 'N',      -- char(1)
								@pRtnTable = @sBPlayResultXml OUTPUT,          -- xml
								@pTelebetRtnAmt = @sRtnAmt -- numeric(18, 4)

						SET @sSCMStart = @sSCMStart + 1 

						IF @pErrCode > 0 BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END 

					END

					IF @pErrCode = 0 
					BEGIN
						UPDATE ebt
						SET ebt.wExchangeStatus = 'Y' 
						FROM dbo.eBPlayTran ebt 
						WHERE wRefNo = @sBPlayRefNo
					END
				END
			END
		END
		ELSE
		BEGIN
			--模擬Transfer	
			BEGIN
				--SELECT '#1'
				--SELECT * FROM @sTmpInsertTable stit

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
					,DtlID = rs.RunID
					,wTranSeq = rs.RunID
					,wTranSubSeq =  rs.RunID
					,wTransferTranType = 'TO' 
					,wTranType = 'CSP'					
					,wTransferType = 'POINT'
					,wType = 'B'
					,wStoreType = ''
					,wRefNo = ''
					,RowID = 0
					,wTranAgentCodeIn = rs.AgentCodeIn
					,wTranAgentCode = ma.wAgentCode
					,wTranAgentCode_Display = ma.wAgentCode_Display
					,wRelateAgentCodeIn = ''
					,wRelateAgentCode = ''
					,wCompNo = @sBPlayCompNo
					--,wCompCName = ''
					,wCompCName = mc.wCName --2019-03-25 Fix Poup有公司名稱沒顯示
					,wLocationGrp = ''
					,wCageCodeIn = @sBPlayCageCodeIn
					--,wCageCName = ''
					,wCageCName = mca.wCName
					,wCounter = 1
					,wCurrCode = rs.CurrCode
					,wCurDateTime = dbo.fnUTC8Now()
					,wRemark = rs.Remark
					,wSysRemark = rs.Remark
					,wIsInternalTran = 'N'
					,wAmount = rs.Amount
					,wAmountHKD = rs.Amount * sclt.wFxRate
					,wFxRate = 1
					,wFxRateToHKD = sclt.wFxRate
					,wPenalty = 0
					,wPenaltyHKD = 0
					,wAction = 'A'
					,wCustomerRID = 0 
					,wCustomer = ''
					,wPrtPage = ''
					FROM @sTmpInsertTable rs
					INNER JOIN dbo.mAgent ma
					ON rs.AgentCodeIn = ma.wAgentCodeIn
					INNER JOIN #sCurrList_Telebet sclt
						ON rs.CurrCode = sclt.wCurr
					--2019-03-25 Fix Poup有公司名稱沒顯示
					LEFT JOIN dbo.mCompany mc  
							ON  mc.wCompNo = rs.CompNo
					LEFT JOIN dbo.mCage mca
							ON  mca.wCageCodeIn = rs.CageCodeIn

				IF @sBPlayTranRID IS NOT NULL AND ISNULL(@sBPlayRefNo,'') != ''
				BEGIN --B數
					SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), * 
					INTO #sSCMBPlay
					FROM dbo.eSCMv3_BPlayTran 					
					WHERE wRefBPlayNo = @sBPlayRefNo
										
					SELECT @sSCMCount = COUNT(*) FROM #sSCMBPlay
					SET @sSCMStart = 1
					WHILE (@sSCMStart <= @sSCMCount)		
					BEGIN

						SELECT @sTmpBPlayTranRID = RowID, @sSCMComp = wCompNo, @sCageCodeIn = wCageCodeIn FROM #sSCMBPlay WHERE wRowNum = @sSCMStart
					
						SET @sRtnAmt = iif(@sSCMStart=1,@pTelebetRtnAmt,0)

						EXEC spa.SetSCMv3_BPlayExchange 
								@pMainCompNo = @pMainCompNo,                        -- int
								@pMainCageCodeIn = @pMainCageCodeIn,                   -- varchar(14)
								@pMainCounter = @pMainCounter,                      -- varchar(2)
								@pBPlayTranRID = @sTmpBPlayTranRID,                      -- bigint
								@pCompNo = @sSCMComp,                            -- int
								@pCageCodeIn = @sCageCodeIn,                       -- varchar(14)
								@pCounter = '1',                          -- varchar(2)
								@pUpdBy = @pUpdBy,                             -- bigint
								@pAuthBy = @pAuthBy,                            -- bigint
								@pRunInsert = 'N',                        -- char(1)
								@pRtnCode = @pErrCode OUTPUT,            -- int
								@pErrMessage = @pErrMsg OUTPUT,      -- nvarchar(2000)
								@pGuid = @sUUID,                  -- varchar(30)
								@pIsRtnTable = 'N',      -- char(1)
								@pRtnTable = @sBPlayResultXml OUTPUT,          -- xml
								@pTelebetRtnAmt = @sRtnAmt -- numeric(18, 4)

						--SELECT @sBPlayResultXml
						EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @sBPlayResultXml

						INSERT 	INTO
	    					#sSetTelebetExchange_BPlayResult
						SELECT * 
						FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
						WITH (
							RowID INT,
							wCompNo INT,
							wCageCodeIn VARCHAR(14),
							wTranType VARCHAR(2),
							wAgentCodeIn VARCHAR(14),
							wCashChip NUMERIC(18, 9),
							wRemark NVARCHAR(1000),
							wAgentCode NVARCHAR(20),
							wCName NVARCHAR(30),
							wCurrCode VARCHAR(3),
							wGUID VARCHAR(30)
						)
				
						SET @sSCMStart = @sSCMStart + 1  
					END

					EXEC sp_xml_removedocument @sDocHandle
						--SELECT * FROM #sSetTelebetExchange_BPlayResult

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
					,DtlID = 9 + rs.RowID
					,wTranSeq = 9 + rs.RowID
					,wTranSubSeq = 9 + rs.RowID
					,wTransferTranType = CASE WHEN rs.wTranType = 'CS' THEN 'TO' ELSE 'FROM' END 
					,wTranType = rs.wTranType					
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wStoreType = ''
					,wRefNo = ''
					,RowID = 0
					,wTranAgentCodeIn = rs.wAgentCodeIn
					,wTranAgentCode = rs.wAgentCode
					,wTranAgentCode_Display = ma.wAgentCode_Display
					,wRelateAgentCodeIn = ''
					,wRelateAgentCode = ''
					,wCompNo = @sBPlayCompNo
					--,wCompCName = ''
					,wCompCName = mc.wCName --2019-03-25 Fix Poup有公司名稱沒顯示
					,wLocationGrp = ''
					,wCageCodeIn = @sBPlayCageCodeIn
					--,wCageCName = ''
					,wCageCName = mca.wCName
					,wCounter = 1
					,wCurrCode = rs.wCurrCode
					,wCurDateTime = dbo.fnUTC8Now()
					,wRemark = rs.wRemark
					,wSysRemark = rs.wRemark
					,wIsInternalTran = 'N'
					,wAmount = rs.wCashChip
					,wAmountHKD = rs.wCashChip
					,wFxRate = 1
					,wFxRateToHKD = 1
					,wPenalty = 0
					,wPenaltyHKD = 0
					,wAction = 'A'
					,wCustomerRID = 0 
					,wCustomer = ''
					,wPrtPage = ''
					FROM #sSetTelebetExchange_BPlayResult rs
					INNER JOIN dbo.mAgent ma
					ON rs.wAgentCodeIn = ma.wAgentCodeIn
					--2019-03-25 Fix Poup有公司名稱沒顯示
					LEFT JOIN dbo.mCompany mc  
							ON  mc.wCompNo = rs.wCompNo
					LEFT JOIN dbo.mCage mca
							ON  mca.wCageCodeIn = rs.wCageCodeIn
						
					IF	(@pErrCode > 0 )
					BEGIN
						RAISERROR (@pErrMsg, 11, 1)
					END  
				END
			END
		END

		SET @pUUID = @sUUID;

		SELECT * FROM @Result

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END
	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH
	
	IF OBJECT_ID('tempdb..#sCurrList_Telebet') IS NOT NULL
	DROP TABLE #sCurrList_Telebet
	IF OBJECT_ID('tempdb..#sSetTelebetExchange_BPlayResult') IS NOT NULL
	DROP TABLE #sSetTelebetExchange_BPlayResult
	IF OBJECT_ID('tempdb..#sTeleBetOverflowPointData') IS NOT NULL
	DROP TABLE #sTeleBetOverflowPointData
	IF OBJECT_ID('tempdb..#sTeleBetCapitalData') IS NOT NULL
	DROP TABLE #sTeleBetCapitalData
	IF OBJECT_ID('tempdb..#sTeleBetMarkerData') IS NOT NULL
	DROP TABLE #sTeleBetMarkerData
	IF OBJECT_ID('tempdb..#sTeleBetTranData') IS NOT NULL
	DROP TABLE #sTeleBetTranData
	IF OBJECT_ID('tempdb..#sTeleBetInternalTran') IS NOT NULL
	DROP TABLE #sTeleBetInternalTran
	IF OBJECT_ID('tempdb..#stmpTeleBetTranData') IS NOT NULL
	DROP TABLE #stmpTeleBetTranData
	IF OBJECT_ID('tempdb..#sSCMBPlay_Real') IS NOT NULL
	DROP TABLE #sSCMBPlay_Real
	IF OBJECT_ID('tempdb..#sSCMBPlay') IS NOT NULL
	DROP TABLE #sSCMBPlay
	
END








GO
