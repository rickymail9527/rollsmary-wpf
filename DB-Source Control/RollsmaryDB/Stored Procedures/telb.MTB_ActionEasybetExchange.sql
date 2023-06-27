SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [telb].[MTB_ActionEasybetExchange] (
	/*
	*/
	@pMainCompNo			INT,
	@pAdmissionID			BIGINT,
	@pRefRid				BIGINT,
	@pNonceToken			VARCHAR(64),
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	IF (
			SELECT COUNT(1)
			FROM SUNERP.dbo.TelebetTranDtl ttd
			INNER JOIN SUNERP.dbo.TelebetTran tt
				ON tt.AdmissionID = ttd.AdmissionID
			INNER JOIN SUNERP.dbo.TelebetWalletTran twt
				ON twt.UUID = ttd.UUID
			WHERE ttd.ActionType = 'FUND_IN'
				AND ttd.SysStatus = 'C'
				AND tt.Ratio <> twt.Ratio
				AND tt.AdmissionID = @pAdmissionID
		) > 0
	BEGIN
		SET @pErrCode = 7018
		SET @pErrMsg = N'佔成有誤'
		RETURN;
	END


	IF (SELECT tt.SysStage FROM SUNERP.dbo.TelebetTran tt WHERE tt.AdmissionID = @pAdmissionID) <> '308'
	BEGIN
		SET @pErrCode = 001
		SET @pErrMsg = N'記錄未離場 或 已交易'
		RETURN;
	END
	
	IF (SELECT ISNULL(SUM(ttco.FundInAmt+ttco.WinLoss-ttco.WithdrawalCapital-ttco.WithdrawalWin-ttco.Tips), 0) FROM SUNERP.dbo.TelebetTranCheckOut ttco WHERE ttco.AdmissionID = @pAdmissionID) 
		<> 
	   (SELECT ISNULL(SUM(tghb.CustCurTableBal), 0) FROM SUNERP.dbo.TelebetGameHistBal tghb WHERE tghb.AdmissionID = @pAdmissionID)
	BEGIN
		SET @pErrCode = 7018
		SET @pErrMsg = N'交易有誤'
		RETURN;
	END

	--OP#20113 好E投錢包SMS  -> 電投戶口錢包 寫入Queue
	 DECLARE @sRtnWalletTran AS TABLE (
		RowID  BIGINT
	 );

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
		Remark nvarchar(1500)
	)

	DECLARE @sThisTableName VARCHAR(50) = 'TelebetTran', -- For RowID
		@sBeginTranCount INT = 0,
		@sRunIndex INT = 1,
		@sRunCnt INT = 0,
		@sUUID VARCHAR(30) = dbo.fnGetGuid(@pMainCompNo,'TBE'),
		@sXMLStr NVARCHAR(MAX) = '',
		@sRatio NUMERIC(18,4) = 0,
		@sAdmissionIDRemark NVARCHAR(30) = N' [入場編號:' + CAST(@pAdmissionID AS NVARCHAR(10)) + ']'

	DECLARE
		@sWinXMLStr NVARCHAR(MAX) = '',
		@sWithdrawal_CapitalTotAmt NUMERIC(18, 4),
		@sWithdrawal_CapitalTotAmtC NUMERIC(18, 4),
		@sWithdrawal_CapitalTotAmtS NUMERIC(18, 4),
		@sWithdrawal_CapitalTotAmtI NUMERIC(18, 4),
		@sWithdrawal_CapitalTotAmtCI NUMERIC(18, 4),
		@sWithdrawal_CapitalTotAmtMI NUMERIC(18, 4),
		@sWithdrawal_CapitalAmtC NUMERIC(18, 4),
		@sWithdrawal_CapitalAmtS NUMERIC(18, 4),
		@sWithdrawal_CapitalAmtI NUMERIC(18, 4),
		@sWithdrawal_CapitalAmtCI NUMERIC(18, 4),
		@sWithdrawal_CapitalAmtMI NUMERIC(18, 4)

	SELECT @sRatio = ISNULL(tt.Ratio, 0) FROM SUNERP.dbo.TelebetTran tt
	WHERE tt.AdmissionID = @pAdmissionID

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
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

			
			BEGIN
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData stbtd 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN

					IF	(SELECT COUNT(*) FROM #sTeleBetTranData it WHERE it.RunID = @sRunIndex AND it.RtnAgentAmt > 0 )  > 0
					BEGIN
						--Insert Capital 
						INSERT INTO @sTmpInsertTable
						(
						    CompNo, CageCodeIn, CageDate, CageShift, AgentCodeIn,
						    StoreType, CurrCode, Amount, 
							AmountC,AmountS,AmountI,AmountCI,AmountMI,
						    Remark
						)
						SELECT 
							it.CompNo, it.CageCodeIn, it.CageDate, it.CageShift, it.AgentCodeIn,
							'CAPITAL', it.CurrCode, CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END ,
							0,0,0,0,0,
							N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END / 10000 AS NUMERIC(18, 4)))) + N' 萬' + it.CurrCode + @sAdmissionIDRemark 
						FROM #sTeleBetTranData it 
						INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = it.AgentCodeIn
						WHERE it.RunID = @sRunIndex AND CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END >0
												
						--Insert WinC 
						INSERT INTO @sTmpInsertTable 
						(
						    CompNo, CageCodeIn, CageDate, CageShift, AgentCodeIn,
						    StoreType, CurrCode, Amount,
							AmountC,AmountS,AmountI,AmountCI,AmountMI,
						    Remark
						)
						SELECT 
							it.CompNo, it.CageCodeIn, it.CageDate, it.CageShift, it.AgentCodeIn,
							'WIN', it.CurrCode, it.RtnAgentAmt - it.HoldAmt, 
							0,0,0,0,0,
							N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.RtnAgentAmt - it.HoldAmt) / 10000 AS NUMERIC(18, 4)))) + N'萬' + it.CurrCode + @sAdmissionIDRemark
						FROM #sTeleBetTranData it 
						INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = it.AgentCodeIn
						WHERE it.RunID = @sRunIndex
						AND it.RtnAgentAmt > it.HoldAmt 
						AND it.RtnAgentAmt - it.HoldAmt > 0
					END

					SET @sRunIndex = @sRunIndex + 1
				END		
			END

			--Result For Checking------------------------------------------------------------------------------------------------------------
			--SELECT '#sTeleBetHoldData',* FROM #sTeleBetHoldData stbhd
			--SELECT '#sTeleBetInternalTran',* FROM #sTeleBetInternalTran
			--SELECT '#sTeleBetTranData',* FROM #sTeleBetTranData
			--SELECT * FROM @sTmpInsertTable
			--RETURN;
			IF (
					SELECT SUM(stit.Amount)
					FROM @sTmpInsertTable stit
					) <> (
					SELECT SUM(ttco.FundInAmt + ttco.WinLoss - ttco.Tips - ttco.WithdrawalCapital - ttco.WithdrawalWin)
					FROM SUNERP.dbo.TelebetTranCheckOut ttco
					WHERE ttco.AdmissionID = @pAdmissionID
					)
			BEGIN
				SET @pErrCode = 7018
				SET @pErrMsg = N'交易有誤'
				RETURN;
			END

			
			BEGIN
				--處理回本金比例
				SELECT 
					@sWithdrawal_CapitalTotAmt =SUM(ttd.Amount)  ,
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
					@sWithdrawal_CapitalAmt		NUMERIC(18,4),
					@sStoreType				VARCHAR(20),
					@sAmountC					NUMERIC(18,4),
					@sAmountS					NUMERIC(18,4),
					@sAmountI					NUMERIC(18,4),
					@sAmountCI					NUMERIC(18,4),
					@sAmountMI					NUMERIC(18,4)

				
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM @sTmpInsertTable 
				
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
					
					SELECT 
						@sWithdrawal_CapitalAmt = stit.Amount,
						@sStoreType = stit.StoreType
					FROM @sTmpInsertTable stit
					WHERE stit.RunID = @sRunIndex
					
					IF (@sStoreType = 'CAPITAL')
					BEGIN
						SET @sAmountC  = @sWithdrawal_CapitalAmt * @sWithdrawal_CapitalTotAmtC / @sWithdrawal_CapitalTotAmt
						SET @sAmountS  = @sWithdrawal_CapitalAmt * @sWithdrawal_CapitalTotAmtS / @sWithdrawal_CapitalTotAmt
						SET @sAmountI  = @sWithdrawal_CapitalAmt * @sWithdrawal_CapitalTotAmtI / @sWithdrawal_CapitalTotAmt
						SET @sAmountCI = @sWithdrawal_CapitalAmt * @sWithdrawal_CapitalTotAmtCI / @sWithdrawal_CapitalTotAmt
						SET @sAmountMI = @sWithdrawal_CapitalAmt * @sWithdrawal_CapitalTotAmtMI / @sWithdrawal_CapitalTotAmt

						--處理小數點
						SET @sAmountC = CASE WHEN @sAmountC <= 0 THEN 0 ELSE @sWithdrawal_CapitalAmt - (FLOOR(@sAmountS) + FLOOR(@sAmountI) + FLOOR(@sAmountCI) + FLOOR(@sAmountMI)) END
						SET @sAmountS = CASE WHEN @sAmountS <= 0 THEN 0 ELSE @sWithdrawal_CapitalAmt - (FLOOR(@sAmountC) + FLOOR(@sAmountI) + FLOOR(@sAmountCI) + FLOOR(@sAmountMI)) END
						SET @sAmountI = CASE WHEN @sAmountI <= 0 THEN 0 ELSE @sWithdrawal_CapitalAmt - (FLOOR(@sAmountS) + FLOOR(@sAmountC) + FLOOR(@sAmountCI) + FLOOR(@sAmountMI)) END
						SET @sAmountCI = CASE WHEN @sAmountCI <= 0 THEN 0 ELSE @sWithdrawal_CapitalAmt - (FLOOR(@sAmountS) + FLOOR(@sAmountI) + FLOOR(@sAmountC) + FLOOR(@sAmountMI)) END 
						SET @sAmountMI = CASE WHEN @sAmountMI <= 0 THEN 0 ELSE @sWithdrawal_CapitalAmt - (FLOOR(@sAmountS) + FLOOR(@sAmountI) + FLOOR(@sAmountCI) + FLOOR(@sAmountC)) END 
					
						UPDATE stit
						SET 
							stit.AmountC = @sAmountC,
							stit.AmountS = @sAmountS,
							stit.AmountI = @sAmountI,
							stit.AmountCI = @sAmountCI,
							stit.AmountMI = @sAmountMI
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

				SELECT @sWithdrawal_CapitalAmtC = SUM(stit.AmountC),
					   @sWithdrawal_CapitalAmtS = SUM(stit.AmountS),
					   @sWithdrawal_CapitalAmtI = SUM(stit.AmountI),
					   @sWithdrawal_CapitalAmtCI = SUM(stit.AmountCI),
					   @sWithdrawal_CapitalAmtMI = SUM(stit.AmountMI)
				FROM @sTmpInsertTable stit
				WHERE stit.StoreType = 'CAPITAL'

            END 

			IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN;
			END;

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
							@sRatio AS Ratio,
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
			                              @pMainCompNo = 34,             -- int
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
                               stit.Amount
						FROM @sTmpInsertTable stit
						WHERE stit.StoreType = 'WIN'
						FOR XML RAW('Record'),
							ROOT('DataSet')
						);

			--SELECT @sWinXMLStr
			EXEC [SUNERP].[spa].[SetProcessAdmissionToWalletSourceDtl] @pAdmissionID = @pAdmissionID,            -- bigint
			                                                  @pUUID = @sUUID,                  -- varchar(30)
			                                                  @pWin_XML = @sWinXMLStr,             -- xml
			                                                  @pCapAmountC = @sWithdrawal_CapitalAmtC,          -- numeric(18, 4)
			                                                  @pCapAmountS = @sWithdrawal_CapitalAmtS,          -- numeric(18, 4)
			                                                  @pCapAmountI = @sWithdrawal_CapitalAmtI,          -- numeric(18, 4)
			                                                  @pCapAmountCI = @sWithdrawal_CapitalAmtCI,         -- numeric(18, 4)
			                                                  @pCapAmountMI = @sWithdrawal_CapitalAmtMI,         -- numeric(18, 4)
			                                                  @pMainCompNo = 34,             -- int
			                                                  @pTestMode = 0,               -- int
			                                                  @pNonceToken = '',            -- varchar(64)
			                                                  @pErrCode = @pErrCode OUTPUT, -- int
			                                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			--SMS
			DECLARE @sJsonSMSQueRequest NVARCHAR(4000), 
				@sXML_SMSQue XML;

			DECLARE @sRowID BIGINT, @sAgentCodeIn VARCHAR(14), @sCompNo int, @sCageCodeIn VARCHAR(14),  @sVarUpdBy VARCHAR(14) = CAST(1000000000 AS VARCHAR(14))

			SELECT @sRowID = RowID 
			FROM @sRtnWalletTran

			SELECT @sAgentCodeIn = s.AgentCodeIn, @sCompNo = s.CompNo, @sCageCodeIn = s.CageCodeIn
			FROM @sTmpInsertTable AS s

			SET @sJsonSMSQueRequest
				= N'{"pSMSType":"MTB_TELB_WALLET_CUST_FUND_OUT","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + CAST(@sRowID AS VARCHAR(20)) + N',"pUUID":"' + CAST(ISNULL(@sUUID,'') AS VARCHAR(30)) + N'","pCageCName":null,"pCageEName":null,"pCompNo":'
					+ CAST(@sCompNo AS VARCHAR(10)) + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';
			
			SET @sXML_SMSQue =
			(
				SELECT --TOP 1
					0								AS RowID,
					@sCompNo						AS CompNo,
					'MTB_TELB_WALLET_CUST_FUND_OUT'				AS SMSType,
					@sRowID							AS ReferRID,
					ISNULL(@sUUID,'')				AS UUID,
					@sJsonSMSQueRequest				AS JsonRequest,
					''								AS JsonContent,
					'O'								AS RecStatus,
					GETDATE()						AS CrtDT,
					1000000000							AS CrtBy,
					GETDATE()						AS UpdDT,
					1000000000							AS UpdBy,
					''								AS Response,
					5								AS Priority,
					GETDATE()						AS ActionDT
				FOR XML RAW('Record'), ROOT('DataSet')
			);
			
			EXEC SUNERP.spa.SetSMSQueProcs
				@pXML = @sXML_SMSQue,
				@pActionType = 'I',
				@pMainCompNo = @sCompNo,
				@pTestMode = 0,
				@pIsReturnRID = 'N',
				@pNonceToken = '',
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT;
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;

			SET @sJsonSMSQueRequest
				= N'{"pSMSType":"MTB_SUNPEOPLE_EASYBET_FUND_OUT","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + CAST(@sRowID AS VARCHAR(20)) + N',"pUUID":"' + CAST(ISNULL(@sUUID,'') AS VARCHAR(30)) + N'","pCageCName":null,"pCageEName":null,"pCompNo":'
					+ CAST(@sCompNo AS VARCHAR(10)) + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';
			
			SET @sXML_SMSQue =
			(
				SELECT --TOP 1
					0								AS RowID,
					@sCompNo						AS CompNo,
					'MTB_SUNPEOPLE_EASYBET_FUND_OUT'				AS SMSType,
					@sRowID							AS ReferRID,
					ISNULL(@sUUID,'')				AS UUID,
					@sJsonSMSQueRequest				AS JsonRequest,
					''								AS JsonContent,
					'O'								AS RecStatus,
					GETDATE()						AS CrtDT,
					1000000000							AS CrtBy,
					GETDATE()						AS UpdDT,
					1000000000							AS UpdBy,
					''								AS Response,
					5								AS Priority,
					GETDATE()						AS ActionDT
				FOR XML RAW('Record'), ROOT('DataSet')
			);
			
			EXEC SUNERP.spa.SetSMSQueProcs
				@pXML = @sXML_SMSQue,
				@pActionType = 'I',
				@pMainCompNo = @sCompNo,
				@pTestMode = 0,
				@pIsReturnRID = 'N',
				@pNonceToken = '',
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT;
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;
			--end sms

			/*
			--R#54743, OP#23490, [API+SP] 電投戶口至代理錢包,
			--寫入eQueProcs wProcsType = 'SCMV3_TELB_WALLET_CUST_FUND_OUT_SMS'
			SELECT  @sXMLStr = (
				  SELECT RowID 
					FROM @sRtnWalletTran
				FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC spa.SetQueProcs @pProcsType = 'SCMV3_TELB_WALLET_CUST_FUND_OUT_SMS',             -- varchar(50)
			                     @pSpParamXML = @sXMLStr,          -- xml
			                     @pErrCode = @pErrCode OUTPUT, -- int
			                     @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			----R#56404, OP#25066, [SCM V3]SunPeople好E投訊息(退點)
			--寫入eQueProcs wProcsType = 'SCMV3_SUNPEOPLE_EASYBET_FUND_OUT_SMS'
			SELECT  @sXMLStr = (
					SELECT RowID 
					FROM @sRtnWalletTran
				FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC spa.SetQueProcs @pProcsType = 'SCMV3_SUNPEOPLE_EASYBET_FUND_OUT_SMS',             -- varchar(50)
									@pSpParamXML = @sXMLStr,          -- xml
									@pErrCode = @pErrCode OUTPUT, -- int
									@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
			*/

			----------------------------------------------------------------------------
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

			EXEC SUNERP.spa.SetProcessTelebetTran @pMainCompNo = 10,                                 -- int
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
			
			IF @sBeginTranCount = 0
				AND @@trancount > 0
			BEGIN
				COMMIT
			END
			--*/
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

	IF OBJECT_ID('tempdb..#sTeleBetOverfloatPointData') IS NOT NULL
	DROP TABLE #sTeleBetOverfloatPointData
	IF OBJECT_ID('tempdb..#sTeleBetCapitalData') IS NOT NULL
	DROP TABLE #sTeleBetCapitalData
	IF OBJECT_ID('tempdb..#sTeleBetTranData') IS NOT NULL
	DROP TABLE #sTeleBetTranData
END

GO
