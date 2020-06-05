SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[SCMv3_ActionTelebetExchange] (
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
	                                          @pAdmissionID = 50,            -- bigint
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
	--SELECT * FROM  @Result	RETURN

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
		@sTransferAgentCodeIn VARCHAR(14) = '',
		@sCustomerRID BIGINT,
		@sCustomerCName NVARCHAR(50),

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
		@sRatio_Capital NUMERIC(18,4) = 0,
		@sRatio_WinLoss NUMERIC(18,4) = 0,
		@sAdmissionIDRemark NVARCHAR(30) = N' [入場編號:' + CAST(@pAdmissionID AS NVARCHAR(10)) + ']'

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
			@sCustomerRID = tt.CustomerRID,
			@sCustomerCName = mc.wCustCName,
			@sRatio_Capital = (1 - (tt.Ratio/ 100)),
			@sRatio_WinLoss = (1 - (tt.Ratio/ 100))
		FROM SUNERP.dbo.TelebetTran tt
		INNER JOIN dbo.mCustomer mc
			ON tt.CustomerRID = mc.RowID
		WHERE tt.AdmissionID = @pAdmissionID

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

				--SELECT @sRatio_Capital = (1 - (ebpta.wRatio/ 100)) 
				--FROM dbo.eBPlayTranAgent ebpta
				--WHERE ebpta.wBPlayTranRID = @sBPlayTranRID
				--	AND wAgentCodeIn = @sAgentCodeIn

				--SET @sRatio_WinLoss = 1 -- 2019-03-21, 如果係有B單, 100% 存入代理戶口, 佔成靠B數交易
			END

		END

		IF (@sRatio_Capital = 1) --0佔
		BEGIN
			SELECT @sTransferAgentCodeIn = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SCMV3_STORE_CARD'
		END
		ELSE --有佔成
		BEGIN
			SELECT @sTransferAgentCodeIn = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SCMV3_B_STORE_CARD'
		END

		BEGIN -- Cal Result
			-- Floating point overflow
			SELECT 
				ttco.CompNo,
				ttco.CageCodeIn,
				CASE WHEN (
				(SUM(ttco.FundInAmt - ttco.WithdrawalCapital) * @sRatio_Capital)
				+
				(SUM(ttco.WinLoss - ttco.WithdrawalWin) * @sRatio_WinLoss)
				-
				CAST(FLOOR(SUM(ttco.FundInAmt - ttco.WithdrawalCapital) * @sRatio_Capital) AS NUMERIC(18, 4))
				-
				CAST(FLOOR(SUM(ttco.WinLoss - ttco.WithdrawalWin) * @sRatio_WinLoss) AS NUMERIC(18, 4))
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
					FLOOR(SUM(ttco.FundInAmt - ttco.WithdrawalCapital) * @sRatio_Capital) AS CapitalAmt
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
			SELECT ROW_NUMBER() OVER (ORDER BY ccod.CageCodeIn) AS RunID,
					ccod.CompNo ,
					ccod.CageCodeIn ,
					'1' AS CageCounter,
					ccod.AgentCodeIn ,
					ccod.CapitalAmt ,
					ccod.CurrCode
			INTO #sTeleBetCapitalData
			FROM cteCheckOutData ccod

			--Marker
			INSERT INTO #sTeleBetMarkerData
			(
			    RunID,
			    CompNo,
			    CageCodeIn,
			    CageCounter,
			    AgentCodeIn,
			    IOURefNo,
			    Outstanding,
			    CurrCode,
			    RtnAmt
			)
			SELECT 
				ROW_NUMBER() OVER ( ORDER BY iou.wCurDateTime ) AS RunID,
				iou.wCompNo AS CompNo,
				iou.wCageCodeIn AS CageCodeIn,
				iou.wCounter AS CageCounter,
				iou.wAgentCodeIn AS AgentCodeIn,
				iou.wRefNo AS IOURefNo,
				iou.wAmount - iou.wTotSetAmt AS Outstanding,
				iou.wCurrCode AS CurrCode,
				0 AS RtnAmt
			FROM SUNERP.dbo.TelebetTranDtlFundInRef ttdfir
			INNER JOIN dbo.eIOUTran iou
				ON ISNULL(ttdfir.UUID, '') = iou.wGuid
					AND RIGHT(iou.wTranType, 1) = 'O'
					AND iou.wStatus = 'O'
			WHERE ttdfir.AdmissionID = @pAdmissionID
				AND ttdfir.ActionType = 'MARKER'

			--WinLoss
			;WITH cteCapitalAmt AS (
				SELECT hd.CompNo,hd.CageCodeIn,hd.CageCounter,SUM(hd.CapitalAmt) AS wCapitalAmt 
				FROM #sTeleBetCapitalData hd
				GROUP BY hd.CompNo,hd.CageCodeIn,hd.CageCounter
			) ,
			cteWinLoss AS (
				SELECT 
					ttco.CompNo,
					ttco.CageCodeIn,
					'1' AS CageCounter,
					tt.AgentCodeIn,
					@sTransferAgentCodeIn AS TranAgentCodeIn,
					FLOOR(SUM(ttco.WinLoss - ttco.WithdrawalWin) * @sRatio_WinLoss) AS wWinLoss,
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
				,wl.wWinLoss + ISNULL(stofpd.wOverFlowPoint, 0) AS WinLoss
				,ISNULL(cca.wCapitalAmt,0) + wl.wWinLoss + ISNULL(stofpd.wOverFlowPoint, 0) AS RtnAgentAmt -- 館剩餘金額
				--,CAST(0 AS NUMERIC(18, 4)) AS TranOutAmt -- 館實際要轉出金額
				--,CAST(0 AS NUMERIC(18, 4)) AS TranInAmt -- 館實際要轉入金額
				--,CAST(0 AS NUMERIC(18, 4)) AS RtnAgentAmt -- 實際存入AGENT 金額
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
			/*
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
								SET TranInAmt = CASE WHEN @sTranOutAmt > 0 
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

								--Update Data----------------------------------------------------------------------------------------------------------------------
								UPDATE td
								SET td.TranOutAmt += tds.TranOutAmt
								FROM #sTeleBetTranData td
								INNER JOIN #stmpTeleBetTranData_Source tds
									ON td.CompNo = tds.CompNo
										AND td.CageCodeIn = tds.CageCodeIn
										AND td.CageCounter = tds.CageCounter
								WHERE tds.RunID = @sRunIndex_Source

								UPDATE td
								SET td.TranInAmt += tds.TranInAmt
								FROM #sTeleBetTranData td
								INNER JOIN #stmpTeleBetTranData tds
									ON td.CompNo = tds.CompNo
										AND td.CageCodeIn = tds.CageCodeIn
										AND td.CageCounter = tds.CageCounter
								WHERE tds.RunID = @sRunIndex

							END
							SET @sRunIndex_Source = @sRunIndex_Source + 1
						END
					END
				
					--SELECT * FROM #stmpTeleBetTranData WHERE RunID = @sRunIndex

					SET @sRunIndex = @sRunIndex + 1
				END
			END
			
			--Update Rtn Amount
			UPDATE ttd
			SET RtnAgentAmt = BalAmt-- - TranOutAmt + TranInAmt
			FROM #sTeleBetTranData ttd
			*/

			--Update Marker Rtn Amount
			CREATE TABLE #sTeleBetRtnMarkerData (
				RunID INT IDENTITY,
				RefRunID INT, 
				CompNo INT,
				CageCodeIn VARCHAR(14),
				CageCounter VARCHAR(2),
				IOURefNo VARCHAR(20),
				RtnAmt DECIMAL(18,4)

			)

			IF	(SELECT COUNT(*) FROM #sTeleBetMarkerData md) > 0
			BEGIN
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData 
				
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
					DECLARE @sCanRtnAmt DECIMAL(18,4) = 0, @sIOUAmt DECIMAL(18,4)  = 0, @sIOURefNo VARCHAR(20) = '',
					@sRuniouIndex INT = 1, @sRuniouCnt INT = 0
					SELECT @sCanRtnAmt = RtnAgentAmt FROM #sTeleBetTranData WHERE RunID = @sRunIndex
					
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
									      CageCounter ,
									      IOURefNo ,
									      RtnAmt
									    )
									SELECT 
										@sRuniouIndex,
										CompNo,
										CageCodeIn,
										CageCounter,
										@sIOURefNo,
										@sIOUAmt
									FROM #sTeleBetTranData
									WHERE RunID = @sRunIndex


									UPDATE md SET md.RtnAmt = md.RtnAmt + @sIOUAmt FROM #sTeleBetMarkerData md WHERE RunID = @sRuniouIndex

									SET @sCanRtnAmt = @sCanRtnAmt - @sIOUAmt
								END
								ELSE
                                BEGIN
									INSERT INTO #sTeleBetRtnMarkerData
									    ( RefRunID ,
										  CompNo ,
									      CageCodeIn ,
									      CageCounter ,
									      IOURefNo ,
									      RtnAmt
									    )
									SELECT 
										@sRuniouIndex,
										CompNo,
										CageCodeIn,
										CageCounter,
										@sIOURefNo,
										@sCanRtnAmt	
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
					UPDATE brmd SET brmd.RtnAmt = RtnAmt - @sDiff FROM #sTeleBetRtnMarkerData brmd WHERE RunID = @sUpdateKey

					SET @sRunIndex = @sRunIndex + 1
				END
			END
		END
		--Result For Checking------------------------------------------------------------------------------------------------------------
		SELECT '#sTeleBetMarkerData',* FROM #sTeleBetMarkerData stbhd
		SELECT '#sTeleBetRtnMarkerData',* FROM #sTeleBetRtnMarkerData stbrmd 
		--SELECT '#sTeleBetInternalTran',* FROM #sTeleBetInternalTran
		SELECT '#sTeleBetTranData',* FROM #sTeleBetTranData
		------------------------------------------------------------------------------------------------------
		DECLARE @pTelebetRtnAmt NUMERIC(18,4) = 0
		SELECT @pTelebetRtnAmt = SUM(RtnAgentAmt) FROM #sTeleBetTranData
		SET @pTelebetRtnAmt = ISNULL(@pTelebetRtnAmt,0)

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
			/*
			BEGIN --內部轉帳
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetInternalTran 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = CompNo_to
					,wCageCodeIn = CageCodeIn_to
					,wCounter = Counter_to
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'telb.SCMv3_ActionTelebetExchange'	
					,wAgentCodeIn = @sTransferAgentCodeIn
					,wSelfTransfer = 'Y'
					FROM #sTeleBetInternalTran it WHERE it.RunID = @sRunIndex
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = 1
					,DtlID = 1
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sTransferAgentCodeIn
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = it.CompNo_fm
					,wCageCodeIn = it.CageCodeIn_fm
					,wCounter = it.Counter_fm
					,wAmount = it.Amount
					,wCurrCode = it.CurrCode
					,wFxRate = 1
					,wFxRateToHKD = cl.wFxRate
					,wRefNo = ''
					,wRemark = N'內部轉帳' + @sAdmissionIDRemark
					,wSysRemark = N'內部轉帳' + @sAdmissionIDRemark
					FROM #sTeleBetInternalTran it 
					INNER JOIN #sCurrList_Telebet cl
					ON it.CurrCode = cl.wCurr
					WHERE it.RunID = @sRunIndex
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'  
					FROM #sTeleBetInternalTran it 
					WHERE it.RunID = @sRunIndex FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = 1
					,DtlID = 2
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = @sTransferAgentCodeIn
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo  = it.CompNo_to
					,wCageCodeIn = it.CageCodeIn_to
					,wCounter = it.Counter_to
					,wAmount = it.Amount
					,wCurrCode = it.CurrCode
					,wFxRate = 1
					,wFxRateToHKD = cl.wFxRate
					,wRefNo = ''
					,wRemark = N'內部轉帳' + @sAdmissionIDRemark
					,wSysRemark = N'內部轉帳' + @sAdmissionIDRemark

					FROM #sTeleBetInternalTran it 
					INNER JOIN #sCurrList_Telebet cl
					ON it.CurrCode = cl.wCurr
					WHERE it.RunID = @sRunIndex
					FOR XML RAW('TransferModelDtl'), TYPE),

					(SELECT 
					DtlID = '2'
					,wStoreType = 'STORE_C'  
					FROM #sTeleBetInternalTran it 
					WHERE it.RunID = @sRunIndex FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))
				
					--SELECT @sXMLStr

					INSERT INTO @Result
					exec [spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @sUUID output,@pErrCode output,@pErrMsg OUTPUT
  
					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END 

					SET @sRunIndex = @sRunIndex + 1
				END
			END
			*/
			BEGIN --存回AGENT
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData stbtd 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN

					IF	(SELECT COUNT(*) FROM #sTeleBetTranData it WHERE it.RunID = @sRunIndex AND it.RtnAgentAmt > 0 )  > 0
					BEGIN
						SET @sXMLStr = '';
																																																																											
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo = it.CompNo
						,wCageCodeIn = it.CageCodeIn
						,wCounter = it.CageCounter
						,wUpdBy	= @pUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= @sCustomerCName
						,wCustomerRid = @sCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetTelebetExchange'	
						,wAgentCodeIn = @sTransferAgentCodeIn
						FROM #sTeleBetTranData it WHERE it.RunID = @sRunIndex
						FOR XML RAW('TransferModel'), TYPE) ,
				
						(SELECT 
						RunData = 'Y'					
						,TranID = 1
						,DtlID = 1
						,wTranSeq = '1'
						,RowID = 0
						,wAgentCodeIn = @sTransferAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = it.CompNo
						,wCageCodeIn = it.CageCodeIn
						,wCounter = it.CageCounter
						,wAmount = CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END   
						,wCurrCode = it.CurrCode
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END / 10000 AS NUMERIC(18, 4)))) + N' 萬' + it.CurrCode + @sAdmissionIDRemark
						,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END / 10000 AS NUMERIC(18, 4)))) + N' 萬' + it.CurrCode + @sAdmissionIDRemark
						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList_Telebet cl
						ON it.CurrCode = cl.wCurr
						INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = @sTransferAgentCodeIn
						WHERE it.RunID = @sRunIndex AND CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END > 0
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = '1'
						,wStoreType = 'STORE_C'  
						FROM #sTeleBetTranData it 
						WHERE it.RunID = @sRunIndex FOR XML RAW('ChipTranDtl'), TYPE), 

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
						,wCounter = it.CageCounter
						,wAmount = CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END  
						,wCurrCode = it.CurrCode			
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END / 10000 AS NUMERIC(18, 4)))) + N' 萬' + it.CurrCode + @sAdmissionIDRemark
						,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END / 10000 AS NUMERIC(18, 4)))) + N' 萬' + it.CurrCode + @sAdmissionIDRemark

						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList_Telebet cl
						ON it.CurrCode = cl.wCurr
						INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = it.AgentCodeIn
						WHERE it.RunID = @sRunIndex AND CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END > 0
						FOR XML RAW('TransferModelDtl'), TYPE),

						(SELECT 
						DtlID = '2'
						,wStoreType = 'STORE_C'  
						FROM #sTeleBetTranData it 
						WHERE it.RunID = @sRunIndex FOR XML RAW('ChipTranDtl'), TYPE) ,

						(SELECT 
						RunData = 'Y'					
						,TranID = 1
						,DtlID = 3
						,wTranSeq = '3'
						,RowID = 0
						,wAgentCodeIn = @sTransferAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = it.CompNo 
						,wCageCodeIn = it.CageCodeIn 
						,wCounter = it.CageCounter
						,wAmount = (it.RtnAgentAmt - it.HoldAmt)
						,wCurrCode = it.CurrCode
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.RtnAgentAmt - it.HoldAmt) / 10000 AS NUMERIC(18, 4)))) + N'萬' + it.CurrCode + @sAdmissionIDRemark
						,wSysRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.RtnAgentAmt - it.HoldAmt) / 10000 AS NUMERIC(18, 4)))) + N'萬' + it.CurrCode + @sAdmissionIDRemark
						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList_Telebet cl
						ON it.CurrCode = cl.wCurr
						INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = @sTransferAgentCodeIn
						WHERE it.RunID = @sRunIndex
						AND it.RtnAgentAmt > it.HoldAmt 
						AND (it.RtnAgentAmt - it.HoldAmt) > 0
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = '3'
						,wStoreType = 'WIN'  
						FROM #sTeleBetTranData it 
						WHERE it.RunID = @sRunIndex AND it.RtnAgentAmt > it.HoldAmt FOR XML RAW('ChipTranDtl'), TYPE), 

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
						,wCompNo = it.CompNo  
						,wCageCodeIn = it.CageCodeIn 
						,wCounter = it.CageCounter
						,wAmount = (it.RtnAgentAmt - it.HoldAmt)
						,wCurrCode = it.CurrCode			
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.RtnAgentAmt - it.HoldAmt) / 10000 AS NUMERIC(18, 4)))) + N'萬' + it.CurrCode + @sAdmissionIDRemark
						,wSysRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.RtnAgentAmt - it.HoldAmt) / 10000 AS NUMERIC(18, 4)))) + N'萬' + it.CurrCode + @sAdmissionIDRemark

						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList_Telebet cl
						ON it.CurrCode = cl.wCurr
						INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = it.AgentCodeIn
						WHERE it.RunID = @sRunIndex
						AND it.RtnAgentAmt > it.HoldAmt 
						AND (it.RtnAgentAmt - it.HoldAmt) > 0
						FOR XML RAW('TransferModelDtl'), TYPE),

						(SELECT 
						DtlID = '4'
						,wStoreType = 'WIN'  
						FROM #sTeleBetTranData it 
						WHERE it.RunID = @sRunIndex AND it.RtnAgentAmt > it.HoldAmt FOR XML RAW('ChipTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))
				
						--SELECT @sXMLStr

						INSERT INTO @Result
						exec [spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @sUUID output,@pErrCode output,@pErrMsg OUTPUT
  
						IF @pErrCode > 0 BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END 
					END
					SET @sRunIndex = @sRunIndex + 1
				END
			END
			
			IF @sBPlayTranRID IS NOT NULL AND ISNULL(@sBPlayRefNo,'') != ''
			BEGIN --B數
				EXEC spa.SetBPlayExchange
					@pMainCompNo = @pMainCompNo, -- int
				    @pMainCageCodeIn = @pMainCageCodeIn, -- varchar(14)
				    @pMainCounter = @pMainCounter, -- varchar(2)
				    @pBPlayTranRID = @sBPlayTranRID, -- bigint
				    @pCompNo = @sBPlayCompNo, -- int
				    @pCageCodeIn = @sBPlayCageCodeIn, -- varchar(14)
				    @pCounter = '1', -- varchar(2)
				    @pUpdBy = @pUpdBy, -- bigint
				    @pAuthBy = @pAuthBy, -- bigint
				    @pRunInsert = 'Y', -- char(1)
				    @pRtnCode = @pErrCode OUTPUT, -- int
				    @pErrMessage = @pErrMsg OUTPUT,-- nvarchar(2000)
					@pGuid = @sUUID,
					@pIsRtnTable = 'N',
					@pRtnTable = @sBPlayResultXml OUTPUT,
					@pTelebetRtnAmt = @pTelebetRtnAmt

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END 

				--SELECT @sBPlayResultXml
				
				EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @sBPlayResultXml

				INSERT 	INTO
	    			#sSetTelebetExchange_BPlayResult
				SELECT *
				FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
				WITH (
					RowID INT,
					wTranType VARCHAR(2),
					wAgentCodeIn VARCHAR(14),
					wCashChip NUMERIC(18, 9),
					wRemark NVARCHAR(1000),
					wAgentCode NVARCHAR(20),
					wCName NVARCHAR(30),
					wCurrCode VARCHAR(3),
					wGUID VARCHAR(30)
				)
				
				EXEC sp_xml_removedocument @sDocHandle

				--SELECT * FROM #sSetTelebetExchange_BPlayResult

				--INSERT INTO @Result
				--( TranID ,
				--	DtlID ,
				--	wTranSeq ,
				--	wTranSubSeq ,
				--	wTransferTranType ,
				--	wTranType ,
				--	wTransferType ,
				--	wType ,
				--	wStoreType ,
				--	wRefNo ,
				--	RowID ,
				--	wTranAgentCodeIn ,
				--	wTranAgentCode ,
				--	wTranAgentCode_Display ,
				--	wRelateAgentCodeIn ,
				--	wRelateAgentCode ,
				--	wCompNo ,
				--	wCompCName ,
				--	wLocationGrp ,
				--	wCageCodeIn ,
				--	wCageCName ,
				--	wCounter ,
				--	wCurrCode ,
				--	wCurDateTime ,
				--	wRemark ,
				--	wSysRemark ,
				--	wIsInternalTran ,
				--	wAmount ,
				--	wAmountHKD ,
				--	wFxRate ,
				--	wFxRateToHKD ,
				--	wPenalty ,
				--	wPenaltyHKD ,
				--	wAction ,
				--	wCustomerRID ,
				--	wCustomer ,
				--	wPrtPage
				--)
				--SELECT 
				--TranID = 1
				--,DtlID = 7 + rs.RowID
				--,wTranSeq = 7 + rs.RowID
				--,wTranSubSeq = 7 + rs.RowID
				--,wTransferTranType = CASE WHEN rs.wTranType = 'CS' THEN 'TO' ELSE 'FROM' END 
				--,wTranType = rs.wTranType					
				--,wTransferType = 'CHIP'
				--,wType = 'B'
				--,wStoreType = ''
				--,wRefNo = ''
				--,RowID = 0
				--,wTranAgentCodeIn = rs.wAgentCodeIn
				--,wTranAgentCode = rs.wAgentCode
				--,wTranAgentCode_Display = ma.wAgentCode_Display
				--,wRelateAgentCodeIn = ''
				--,wRelateAgentCode = ''
				--,wCompNo = @sBPlayCompNo
				--,wCompCName = ''
				--,wLocationGrp = ''
				--,wCageCodeIn = @sBPlayCageCodeIn
				--,wCageCName = ''
				--,wCounter = 1
				--,wCurrCode = rs.wCurrCode
				--,wCurDateTime = dbo.fnUTC8Now()
				--,wRemark = rs.wRemark
				--,wSysRemark = rs.wRemark
				--,wIsInternalTran = 'N'
				--,wAmount = rs.wCashChip
				--,wAmountHKD = rs.wCashChip
				--,wFxRate = 1
				--,wFxRateToHKD = 1
				--,wPenalty = 0
				--,wPenaltyHKD = 0
				--,wAction = 'A'
				--,wCustomerRID = 0 
				--,wCustomer = ''
				--,wPrtPage = ''
				--FROM #sSetTelebetExchange_BPlayResult rs
				--INNER JOIN dbo.mAgent ma
				--ON rs.wAgentCodeIn = ma.wAgentCodeIn

			END

			IF @sBPlayTranRID IS NULL AND ISNULL(@sBPlayRefNo,'') = ''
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
						,wCageCodeIn =  md.CageCodeIn
						,wCounter = md.CageCounter
						,wUpdBy	= @pUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= @sCustomerCName
						,wCustomerRid = @sCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetTelebetExchange'	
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
						,wCounter = rmd.CageCounter
						,wAmount = rmd.RtnAmt
						,wCurrCode = md.CurrCode
						,wFxRate = 1
						,wFxRateToHKD = iou.wFxRate
						,wRefNo = ''
						,wRemark = N'回M ' + md.IOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(rmd.RtnAmt / 10000 AS NUMERIC(18, 4)))) + N' 萬' + md.CurrCode + @sAdmissionIDRemark
						,wSysRemark = N'回M ' + md.IOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(rmd.RtnAmt / 10000 AS NUMERIC(18, 4)))) + N' 萬' + md.CurrCode + @sAdmissionIDRemark
						FROM #sTeleBetMarkerData md 
						INNER JOIN #sTeleBetRtnMarkerData rmd
						ON md.RunID = rmd.RefRunID
						INNER JOIN dbo.eIOUTran iou
						ON md.IOURefNo = iou.wRefNo
						AND RIGHT(iou.wTranType,1) = 'O'
						AND iou.wStatus = 'O'
						WHERE md.RunID = @sRunIndex
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = ROW_NUMBER() OVER (ORDER BY md.RunID)
						,wStoreType = ''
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
						,wRemark = N'回M ' + md.IOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(md.RtnAmt / 10000 AS NUMERIC(18, 4)))) + N' 萬' + md.CurrCode + @sAdmissionIDRemark
						,wSysRemark = N'回M ' + md.IOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(md.RtnAmt / 10000 AS NUMERIC(18, 4)))) + N' 萬' + md.CurrCode + @sAdmissionIDRemark

						FROM #sTeleBetMarkerData md 
						INNER JOIN dbo.eIOUTran iou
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
						INNER JOIN dbo.eIOUTran iou
						ON md.IOURefNo = iou.wRefNo
						AND RIGHT(iou.wTranType,1) = 'O'
						AND iou.wStatus = 'O'
						WHERE md.RunID = @sRunIndex
						FOR XML RAW('IOUTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))
				
						INSERT INTO @Result
						exec [spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @sUUID output,@pErrCode output,@pErrMsg OUTPUT
  
						IF @pErrCode > 0 BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END 
					END

					SET @sRunIndex = @sRunIndex + 1
				END
			END
		
		END
		ELSE
		BEGIN
			--模擬Transfer	
			/*
			BEGIN --內部轉帳
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetInternalTran 

				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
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
						,DtlID = 2
						,wTranSeq = 2
						,wTranSubSeq = 2
						,wTransferTranType = 'FROM'
						,wTranType = 'CR'					
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wStoreType = ''
						,wRefNo = ''
						,RowID = 0
						,wTranAgentCodeIn = @sTransferAgentCodeIn
						,wTranAgentCode = ma.wAgentCode
						,wTranAgentCode_Display = ma.wAgentCode_Display
						,wRelateAgentCodeIn = ''
						,wRelateAgentCode = ''
						,wCompNo = it.CompNo_fm
						,wCompCName = mc.wCName
						,wLocationGrp = mc.wLocationGrp
						,wCageCodeIn = it.CageCodeIn_fm
						,wCageCName = mca.wCName
						,wCounter = 1
						,wCurrCode = it.CurrCode
						,wCurDateTime = dbo.fnUTC8Now()
						,wRemark = N'內部轉帳' + @sAdmissionIDRemark
						,wSysRemark = N'內部轉帳' + @sAdmissionIDRemark
						,wIsInternalTran = 'Y'
						,wAmount = it.Amount 
						,wAmountHKD = it.Amount * wFxRate
						,wFxRate = wFxRate
						,wFxRateToHKD = wFxRate
						,wPenalty = 0
						,wPenaltyHKD = 0
						,wAction = 'A'
						,wCustomerRID = 0 
						,wCustomer = ''
						,wPrtPage = ''
						FROM #sTeleBetInternalTran it 
						INNER JOIN #sCurrList_Telebet cl
						ON it.CurrCode = cl.wCurr
						INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = @sTransferAgentCodeIn
						INNER JOIN dbo.mCompany mc
						ON it.CompNo_fm = mc.wCompNo
						INNER JOIN dbo.mCage mca
						ON it.CageCodeIn_fm = mca.wCageCodeIn
						WHERE it.RunID = @sRunIndex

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
						,DtlID = 2
						,wTranSeq = 2
						,wTranSubSeq = 2
						,wTransferTranType = 'TO'
						,wTranType = 'CS'					
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wStoreType = ''
						,wRefNo = ''
						,RowID = 0
						,wTranAgentCodeIn = @sTransferAgentCodeIn
						,wTranAgentCode = ma.wAgentCode
						,wTranAgentCode_Display = ma.wAgentCode_Display
						,wRelateAgentCodeIn = ''
						,wRelateAgentCode = ''
						,wCompNo = it.CompNo_to
						,wCompCName = mc.wCName
						,wLocationGrp = mc.wLocationGrp
						,wCageCodeIn = it.CageCodeIn_to
						,wCageCName = mca.wCName
						,wCounter = 1
						,wCurrCode = it.CurrCode
						,wCurDateTime = dbo.fnUTC8Now()
						,wRemark = N'內部轉帳' + @sAdmissionIDRemark
						,wSysRemark = N'內部轉帳' + @sAdmissionIDRemark
						,wIsInternalTran = 'Y'
						,wAmount = it.Amount
						,wAmountHKD = it.Amount  * wFxRate
						,wFxRate = wFxRate
						,wFxRateToHKD = wFxRate
						,wPenalty = 0
						,wPenaltyHKD = 0
						,wAction = 'A'
						,wCustomerRID = 0 
						,wCustomer = ''
						,wPrtPage = ''
						FROM #sTeleBetInternalTran it 
						INNER JOIN #sCurrList_Telebet cl
						ON it.CurrCode = cl.wCurr
						INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = @sTransferAgentCodeIn
						INNER JOIN dbo.mCompany mc
						ON it.CompNo_to = mc.wCompNo
						INNER JOIN dbo.mCage mca
						ON it.CageCodeIn_to = mca.wCageCodeIn
						WHERE it.RunID = @sRunIndex
					END

					SET @sRunIndex = @sRunIndex + 1
				END
			END
			*/	
			BEGIN --存回AGENT
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData stbtd 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
					IF	(SELECT COUNT(*) FROM #sTeleBetTranData it WHERE it.RunID = @sRunIndex AND it.RtnAgentAmt > 0 )  > 0
					BEGIN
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
							,DtlID = 2
							,wTranSeq = 2
							,wTranSubSeq = 2
							,wTransferTranType = 'FROM'
							,wTranType = 'CR'					
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wStoreType = ''
							,wRefNo = ''
							,RowID = 0
							,wTranAgentCodeIn = @sTransferAgentCodeIn
							,wTranAgentCode = ma.wAgentCode
							,wTranAgentCode_Display = ma.wAgentCode_Display
							,wRelateAgentCodeIn = ''
							,wRelateAgentCode = ''
							,wCompNo = it.CompNo
							,wCompCName = mc.wCName
							,wLocationGrp = mc.wLocationGrp
							,wCageCodeIn = it.CageCodeIn
							,wCageCName = mca.wCName
							,wCounter = 1
							,wCurrCode = it.CurrCode
							,wCurDateTime = dbo.fnUTC8Now()
							,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END / 10000 AS NUMERIC(18, 4)))) + N' 萬' + it.CurrCode + @sAdmissionIDRemark
							,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END / 10000 AS NUMERIC(18, 4)))) + N' 萬' + it.CurrCode + @sAdmissionIDRemark
							,wIsInternalTran = 'N'
							,wAmount = CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END 
							,wAmountHKD = CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END * wFxRate
							,wFxRate = wFxRate
							,wFxRateToHKD = wFxRate
							,wPenalty = 0
							,wPenaltyHKD = 0
							,wAction = 'A'
							,wCustomerRID = 0 
							,wCustomer = ''
							,wPrtPage = ''
							FROM #sTeleBetTranData it 
							INNER JOIN #sCurrList_Telebet cl
							ON it.CurrCode = cl.wCurr
							INNER JOIN dbo.mAgent ma
							ON ma.wAgentCodeIn = @sTransferAgentCodeIn
							INNER JOIN dbo.mCompany mc
							ON it.CompNo = mc.wCompNo
							INNER JOIN dbo.mCage mca
							ON it.CageCodeIn = mca.wCageCodeIn
							WHERE it.RunID = @sRunIndex AND CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END > 0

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
							,DtlID = 3
							,wTranSeq = 3
							,wTranSubSeq = 3
							,wTransferTranType = 'TO'
							,wTranType = 'CS'					
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wStoreType = ''
							,wRefNo = ''
							,RowID = 0
							,wTranAgentCodeIn = it.AgentCodeIn
							,wTranAgentCode = ma.wAgentCode
							,wTranAgentCode_Display = ma.wAgentCode_Display
							,wRelateAgentCodeIn = ''
							,wRelateAgentCode = ''
							,wCompNo = it.CompNo
							,wCompCName = mc.wCName
							,wLocationGrp = mc.wLocationGrp
							,wCageCodeIn = it.CageCodeIn
							,wCageCName = mca.wCName
							,wCounter = 1
							,wCurrCode = it.CurrCode
							,wCurDateTime = dbo.fnUTC8Now()
							,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END / 10000 AS NUMERIC(18, 4)))) + N' 萬' + it.CurrCode + @sAdmissionIDRemark
							,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END / 10000 AS NUMERIC(18, 4)))) + N' 萬' + it.CurrCode + @sAdmissionIDRemark
							,wIsInternalTran = 'N'
							,wAmount = CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END  
							,wAmountHKD = CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END * wFxRate
							,wFxRate = wFxRate
							,wFxRateToHKD = wFxRate
							,wPenalty = 0
							,wPenaltyHKD = 0
							,wAction = 'A'
							,wCustomerRID = 0 
							,wCustomer = ''
							,wPrtPage = ''
							FROM #sTeleBetTranData it 
							INNER JOIN #sCurrList_Telebet cl
							ON it.CurrCode = cl.wCurr
							INNER JOIN dbo.mAgent ma
							ON ma.wAgentCodeIn = it.AgentCodeIn
							INNER JOIN dbo.mCompany mc
							ON it.CompNo = mc.wCompNo
							INNER JOIN dbo.mCage mca
							ON it.CageCodeIn = mca.wCageCodeIn
							WHERE it.RunID = @sRunIndex AND CASE WHEN it.RtnAgentAmt > it.HoldAmt THEN it.HoldAmt ELSE it.RtnAgentAmt END > 0
						END
						BEGIN --羸錢
							-- 羸錢 from 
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
							,DtlID = 4
							,wTranSeq = 4
							,wTranSubSeq = 4
							,wTransferTranType = 'FROM'
							,wTranType = 'CR'					
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wStoreType = ''
							,wRefNo = ''
							,RowID = 0
							,wTranAgentCodeIn = @sTransferAgentCodeIn
							,wTranAgentCode = ma.wAgentCode
							,wTranAgentCode_Display = ma.wAgentCode_Display
							,wRelateAgentCodeIn = ''
							,wRelateAgentCode = ''
							,wCompNo = it.CompNo
							,wCompCName = mc.wCName
							,wLocationGrp = mc.wLocationGrp
							,wCageCodeIn = it.CageCodeIn
							,wCageCName = mca.wCName
							,wCounter = 1
							,wCurrCode = it.CurrCode
							,wCurDateTime = dbo.fnUTC8Now()
							,wRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.RtnAgentAmt - it.HoldAmt) / 10000 AS NUMERIC(18, 4)))) + N'萬' + it.CurrCode + @sAdmissionIDRemark
							,wSysRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.RtnAgentAmt - it.HoldAmt) / 10000 AS NUMERIC(18, 4)))) + N'萬' + it.CurrCode + @sAdmissionIDRemark
							,wIsInternalTran = 'N'
							,wAmount = (it.RtnAgentAmt - it.HoldAmt) 
							,wAmountHKD = (it.RtnAgentAmt - it.HoldAmt) * wFxRate
							,wFxRate = wFxRate
							,wFxRateToHKD = wFxRate
							,wPenalty = 0
							,wPenaltyHKD = 0
							,wAction = 'A'
							,wCustomerRID = 0 
							,wCustomer = ''
							,wPrtPage = ''
							FROM #sTeleBetTranData it 
							INNER JOIN #sCurrList_Telebet cl
							ON it.CurrCode = cl.wCurr
							INNER JOIN dbo.mAgent ma
							ON ma.wAgentCodeIn = @sTransferAgentCodeIn
							INNER JOIN dbo.mCompany mc
							ON it.CompNo = mc.wCompNo
							INNER JOIN dbo.mCage mca
							ON it.CageCodeIn = mca.wCageCodeIn
							WHERE it.RunID = @sRunIndex
							AND it.RtnAgentAmt > it.HoldAmt 
							AND (it.RtnAgentAmt - it.HoldAmt) > 0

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
							,DtlID = 5
							,wTranSeq = 5
							,wTranSubSeq = 5
							,wTransferTranType = 'TO'
							,wTranType = 'CS'					
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wStoreType = ''
							,wRefNo = ''
							,RowID = 0
							,wTranAgentCodeIn = it.AgentCodeIn
							,wTranAgentCode = ma.wAgentCode
							,wTranAgentCode_Display = ma.wAgentCode_Display
							,wRelateAgentCodeIn = ''
							,wRelateAgentCode = ''
							,wCompNo = it.CompNo
							,wCompCName = mc.wCName
							,wLocationGrp = mc.wLocationGrp
							,wCageCodeIn = it.CageCodeIn
							,wCageCName = mca.wCName
							,wCounter = 1
							,wCurrCode = it.CurrCode
							,wCurDateTime = dbo.fnUTC8Now()
							,wRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.RtnAgentAmt - it.HoldAmt) / 10000 AS NUMERIC(18, 4)))) + N'萬' + it.CurrCode + @sAdmissionIDRemark
							,wSysRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.RtnAgentAmt - it.HoldAmt) / 10000 AS NUMERIC(18, 4)))) + N'萬' + it.CurrCode + @sAdmissionIDRemark
							,wIsInternalTran = 'N'
							,wAmount = (it.RtnAgentAmt - it.HoldAmt) 
							,wAmountHKD = (it.RtnAgentAmt - it.HoldAmt) * wFxRate
							,wFxRate = wFxRate
							,wFxRateToHKD = wFxRate
							,wPenalty = 0
							,wPenaltyHKD = 0
							,wAction = 'A'
							,wCustomerRID = 0 
							,wCustomer = ''
							,wPrtPage = ''
							FROM #sTeleBetTranData it 
							INNER JOIN #sCurrList_Telebet cl
							ON it.CurrCode = cl.wCurr
							INNER JOIN dbo.mAgent ma
							ON ma.wAgentCodeIn = it.AgentCodeIn
							INNER JOIN dbo.mCompany mc
							ON it.CompNo = mc.wCompNo
							INNER JOIN dbo.mCage mca
							ON it.CageCodeIn = mca.wCageCodeIn
							WHERE it.RunID = @sRunIndex
							AND it.RtnAgentAmt > it.HoldAmt 
							AND (it.RtnAgentAmt - it.HoldAmt) > 0
						END
					END

					SET @sRunIndex = @sRunIndex + 1
				END

			END

			--SELECT @sBPlayTranRID , @sBPlayRefNo
			IF @sBPlayTranRID IS NOT NULL AND ISNULL(@sBPlayRefNo,'') != ''
			BEGIN --B數
				EXEC spa.SetBPlayExchange
					@pMainCompNo = @pMainCompNo, -- int
				    @pMainCageCodeIn = @pMainCageCodeIn, -- varchar(14)
				    @pMainCounter = @pMainCounter, -- varchar(2)
				    @pBPlayTranRID = @sBPlayTranRID, -- bigint
				    @pCompNo = @sBPlayCompNo, -- int
				    @pCageCodeIn = @sBPlayCageCodeIn, -- varchar(14)
				    @pCounter = '1', -- varchar(2)
				    @pUpdBy = @pUpdBy, -- bigint
				    @pAuthBy = @pAuthBy, -- bigint
				    @pRunInsert = 'N', -- char(1)
				    @pRtnCode = @pErrCode OUTPUT, -- int
				    @pErrMessage = @pErrMsg OUTPUT,-- nvarchar(2000)
					@pGuid = @sUUID,
					@pIsRtnTable = 'N',
					@pRtnTable = @sBPlayResultXml OUTPUT,
					@pTelebetRtnAmt = @pTelebetRtnAmt

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END

				--SELECT @sBPlayResultXml
				
				EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @sBPlayResultXml

				INSERT 	INTO
	    			#sSetTelebetExchange_BPlayResult
				SELECT * 
				FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
				WITH (
					RowID INT,
					wTranType VARCHAR(2),
					wAgentCodeIn VARCHAR(14),
					wCashChip NUMERIC(18, 9),
					wRemark NVARCHAR(1000),
					wAgentCode NVARCHAR(20),
					wCName NVARCHAR(30),
					wCurrCode VARCHAR(3),
					wGUID VARCHAR(30)
				)
				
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
				,DtlID = 7 + rs.RowID
				,wTranSeq = 7 + rs.RowID
				,wTranSubSeq = 7 + rs.RowID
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
						ON  mc.wCompNo = @sBPlayCompNo
				LEFT JOIN dbo.mCage mca
						ON  mca.wCageCodeIn = @sBPlayCageCodeIn

			END

			IF @sBPlayTranRID IS NULL AND ISNULL(@sBPlayRefNo,'') = ''
			BEGIN --回M
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetMarkerData 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
					IF (SELECT RtnAmt FROM #sTeleBetMarkerData WHERE RunID = @sRunIndex) > 0
					BEGIN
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
						,DtlID = 7
						,wTranSeq = 7
						,wTranSubSeq = 7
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
						INNER JOIN dbo.eIOUTran iou
						ON md.IOURefNo = iou.wRefNo
						AND RIGHT(iou.wTranType,1) = 'O'
						AND iou.wStatus = 'O'
						INNER JOIN dbo.mAgent ma
						ON md.AgentCodeIn = ma.wAgentCodeIn
						INNER JOIN dbo.mCompany mc
						ON md.CompNo = mc.wCompNo
						INNER JOIN dbo.mCage mca
						ON md.CageCodeIn = mca.wCageCodeIn
						WHERE md.RunID = @sRunIndex

					END

					SET @sRunIndex = @sRunIndex + 1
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
	IF OBJECT_ID('tempdb..#sTeleBetOverfloatPointData') IS NOT NULL
	DROP TABLE #sTeleBetOverfloatPointData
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
END



GO
