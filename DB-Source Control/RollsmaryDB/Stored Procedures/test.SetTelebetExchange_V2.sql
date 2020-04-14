SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[SetTelebetExchange_V2] (
	@pMainCompNo			INT,
	@pMainCageCodeIn		VARCHAR(14),
	@pMainCounter			VARCHAR(2),
	@pNonceToken			VARCHAR(64),
	@pSessionID				BIGINT,
	@pUpdBy					BIGINT,
	@pRtnTable				CHAR(1), -- Y | N
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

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
	
	IF (SELECT ett.wSysStage
		FROM dbo.eTelebetTran ett
		WHERE ett.wSessionID = @pSessionID
		) <> '208'
	BEGIN
		SET @pErrCode = 001
		SET @pErrMsg = N'記錄未離場 或 已交易'
		RETURN;
	END
	
	     --OP#20113 好E投錢包SMS  -> 電投戶口錢包 寫入Queue
	 DECLARE @sRtnWalletTran AS TABLE (
		RowID  BIGINT
	 );


	DECLARE @sTmpInsertTable TABLE (
		wCompNo int,
		wCageCodeIn varchar(14),
		wDate date,
		wShift char(1),
		wAgentCodeIn varchar(14),
		wType varchar(20),
		wCurrCode varchar(3),
		wAmount numeric(18, 4),
		wRemark nvarchar(1500)
	)

	DECLARE @sThisTableName VARCHAR(50) = 'eTelebetTran', -- For RowID
		@sBeginTranCount INT = 0,
		@sRunIndex INT = 1,
		@sRunCnt INT = 0,
		@sGUID VARCHAR(30) = dbo.fnGetGuid(@pMainCompNo,'TBE'),
		@sPROPSAgentCodeIn VARCHAR(14) = '',
		@sAgentCodeIn_A VARCHAR(14) = '',
		@sAgentCodeIn_B VARCHAR(14) = '',
		@sTransferAgentCodeIn VARCHAR(14) = '',
		@sCustomerRID BIGINT,
		@sCustomerCName NVARCHAR(50),
		@sXMLStr NVARCHAR(MAX) = '',
		@sBPlayRefNo VARCHAR(20) = '',
		@sBPlayTranRID BIGINT,
		@sBPlayCompNo INT,
		@sBPlayCageCodeIn VARCHAR(14),
		@sBPlayResultXml XML,
		@sDocHandle	INT,
		@sRatio NUMERIC(18,4) = 0,
		@sSessionIDRemark NVARCHAR(30) = N' [入場編號:' + CAST(@pSessionID AS NVARCHAR(10)) + ']'

	--DECLARE @sIsNewFlow VARCHAR(1) = 'N'

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	BEGIN TRY
		BEGIN -- Cal Result
			SELECT @sCustomerRID = tt.wCustomerRid,
				@sCustomerCName = mc.wCustCName,
				@sRatio = tt.wRatio
			FROM eTelebetTran tt
			INNER JOIN dbo.mCustomer mc
				ON tt.wCustomerRid = mc.RowID
			WHERE tt.wSessionID = @pSessionID

			-- Floating point overflow
			SELECT ettco.wCompNo,
				ettco.wCageCodeIn,
				CASE WHEN (
				(SUM(ettco.wFundInAmt - ettco.wWithdrawal_Capital))
				+
				(SUM(ettco.wWinLoss - ettco.wWithdrawal_Win))
				-
				CAST(FLOOR(SUM(ettco.wFundInAmt - ettco.wWithdrawal_Capital)) AS NUMERIC(18, 4))
				-
				CAST(FLOOR(SUM(ettco.wWinLoss - ettco.wWithdrawal_Win)) AS NUMERIC(18, 4))
				) >= 1 THEN 1 ELSE 0 END AS wOverFlowPoint
			INTO #sTeleBetOverFlowPointData
			FROM dbo.eTelebetTranCheckOut ettco
			INNER JOIN dbo.eTelebetTran ett
				ON ett.wSessionID = ettco.wSessionID
			WHERE ettco.wSessionID = @pSessionID
				AND ettco.wIsExit = 'N'
			GROUP BY ettco.wCompNo,
				ettco.wCageCodeIn

			--Capital Amount
			;WITH cteCheckOutData AS (
				SELECT ettco.wCompNo,
					ettco.wCageCodeIn,
					ett.wAgentCodeIn,
					ett.wCurrCode,
					FLOOR(SUM(ettco.wFundInAmt - ettco.wWithdrawal_Capital)) AS wCapitalAmt
				FROM dbo.eTelebetTranCheckOut ettco
				INNER JOIN dbo.eTelebetTran ett
					ON ett.wSessionID = ettco.wSessionID
				WHERE ettco.wSessionID = @pSessionID
					AND ettco.wIsExit = 'N'
				GROUP BY ettco.wCompNo,
					ettco.wCageCodeIn,
					ett.wAgentCodeIn,
					ett.wCurrCode
			)
			SELECT ROW_NUMBER() OVER (ORDER BY ccod.wCageCodeIn) AS wRunID,
					ccod.wCompNo ,
					ccod.wCageCodeIn ,
					'1' AS wCounter,
					ccod.wAgentCodeIn ,
					ccod.wCapitalAmt ,
					ccod.wCurrCode
			INTO #sTeleBetCapitalData
			FROM cteCheckOutData ccod

			--Hold Amt
			SELECT ROW_NUMBER() OVER (ORDER BY ect.wCurDateTime) AS wRunID,
				ect.wCompNo,
				ect.wCageCodeIn,
				ect.wCounter,
				ect.wAgentCodeIn,
				ettd.wHoldRefNo,
				ect.wAmount AS wHoldAmt,
				ect.wCurrCode
			INTO #sTeleBetHoldData
			FROM dbo.eTelebetTran ett
			INNER JOIN dbo.eTelebetTranDtl ettd
				ON ett.RowID = ettd.wTelebetTranRid
			INNER JOIN dbo.eCapitalTran ect
				ON ect.wType = 'H'
					AND ISNULL(ettd.wHoldRefNo, '') = ect.wRefNo
					AND ect.wTranType = 'CS'
					AND ect.wStatus = 'O'
			WHERE ett.wSessionID = @pSessionID

			--WinLoss
			;WITH cteHoldAmt AS (
				SELECT hd.wCompNo,hd.wCageCodeIn,hd.wCounter,SUM(hd.wHoldAmt) AS wHoldAmt 
				FROM #sTeleBetHoldData hd
				GROUP BY hd.wCompNo,hd.wCageCodeIn,hd.wCounter
			), cteCapitalAmt AS (
				SELECT hd.wCompNo,hd.wCageCodeIn,hd.wCounter,SUM(hd.wCapitalAmt) AS wCapitalAmt 
				FROM #sTeleBetCapitalData hd
				GROUP BY hd.wCompNo,hd.wCageCodeIn,hd.wCounter
			) ,
			cteWinLoss AS (
				SELECT ettco.wCompNo,ettco.wCageCodeIn,1 AS wCounter,ett.wAgentCodeIn, @sTransferAgentCodeIn AS wTranAgentCodeIn, FLOOR(SUM(ettco.wWinLoss - ettco.wWithdrawal_Win)) AS wWinLoss,ett.wCurrCode
				FROM dbo.eTelebetTran ett
				INNER JOIN eTelebetTranCheckOut ettco
					ON ett.wSessionID = ettco.wSessionID
				WHERE ett.wSessionID = @pSessionID
					AND ettco.wIsExit = 'N'
				GROUP BY ettco.wCompNo,ettco.wCageCodeIn,ett.wAgentCodeIn,ett.wCurrCode
			)
			SELECT 
			ROW_NUMBER() OVER (ORDER BY wl.wCompNo) AS wRunID
			,wl.wCompNo
			,wl.wCageCodeIn
			,wl.wCounter
			,ecs.wDate
			,ecs.wShift
			,wl.wAgentCodeIn
			,wl.wCurrCode
			,ISNULL(hd.wHoldAmt,0) + (CASE WHEN (ISNULL(hd.wHoldAmt,0) = 0) THEN ISNULL(cca.wCapitalAmt,0) ELSE 0 END) AS wHoldAmt
			,(wl.wWinLoss + ISNULL(stofpd.wOverFlowPoint, 0)) AS wWinLoss
			,ISNULL(hd.wHoldAmt,0) + (CASE WHEN (ISNULL(hd.wHoldAmt,0) = 0) THEN ISNULL(cca.wCapitalAmt,0) ELSE 0 END) + (wl.wWinLoss + ISNULL(stofpd.wOverFlowPoint, 0)) AS wBalAmt -- 館剩餘金額
			,CAST(0 AS NUMERIC(18, 4)) AS wTranOutAmt -- 館實際要轉出金額
			,CAST(0 AS NUMERIC(18, 4)) AS wTranInAmt -- 館實際要轉入金額
			,CAST(0 AS NUMERIC(18, 4)) AS wRtnAgentAmt -- 實際存入AGENT 金額
			INTO #sTeleBetTranData
			FROM cteWinLoss wl
			INNER JOIN dbo.eCompShift ecs
				ON ecs.wCompNo = wl.wCompNo
				AND ecs.wCageCodeIn = wl.wCageCodeIn
				AND ecs.wComplete = 0
			LEFT JOIN cteHoldAmt hd
				ON wl.wCompNo = hd.wCompNo
					AND wl.wCageCodeIn = hd.wCageCodeIn
					AND wl.wCounter = hd.wCounter
			LEFT JOIN cteCapitalAmt cca
				ON wl.wCompNo = cca.wCompNo
					AND wl.wCageCodeIn = cca.wCageCodeIn
					AND wl.wCounter = cca.wCounter
			LEFT JOIN #sTeleBetOverFlowPointData stofpd
				ON stofpd.wCompNo = wl.wCompNo
					AND stofpd.wCageCodeIn = wl.wCageCodeIn
			---------------------------------------------------------------------------------------
			--Cal Bal Transaction
			DECLARE @pTotalTranOutAmt NUMERIC(18,4)

			CREATE TABLE #sTeleBetInternalTran  (
				wRunID INT IDENTITY,
				wCompNo_fm INT,
				wCageCodeIn_fm VARCHAR(14),
				wCounter_fm VARCHAR(2),
				wCompNo_to INT,
				wCageCodeIn_to VARCHAR(14),
				wCounter_to VARCHAR(2),
				wCurrCode VARCHAR(3),
				wAmount DECIMAL(18,4)
			)

			SELECT ROW_NUMBER() OVER (ORDER BY wWinLoss) AS wRunID, 
			wCompNo,
			wCageCodeIn,
			wCounter,
			wAgentCodeIn,
			wCurrCode,
			wHoldAmt,
			wWinLoss,
			wBalAmt,
			wTranOutAmt,
			wTranInAmt,
			wRtnAgentAmt
			INTO #stmpTeleBetTranData FROM #sTeleBetTranData WHERE wBalAmt < 0

			SELECT @pTotalTranOutAmt = SUM(stbtd.wBalAmt) FROM #stmpTeleBetTranData stbtd

			IF	(SELECT COUNT(*) FROM #stmpTeleBetTranData) > 0 
			BEGIN
				DECLARE @sRunIndex_Source INT = 1, @sRunCnt_Source INT = 0

				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #stmpTeleBetTranData

				WHILE @sRunIndex <= @sRunCnt
				BEGIN
					IF OBJECT_ID('tempdb..#stmpTeleBetTranData_Source') IS NOT NULL
					DROP TABLE #stmpTeleBetTranData_Source

					--Find wBalAmt > 0 
					SELECT ROW_NUMBER() OVER (ORDER BY wWinLoss) AS wRunID, 
					wCompNo,
					wCageCodeIn,
					wCounter,
					wAgentCodeIn,
					wCurrCode,
					wHoldAmt,
					wWinLoss,
					wBalAmt,
					wTranOutAmt,
					wTranInAmt,
					wRtnAgentAmt
					INTO #stmpTeleBetTranData_Source FROM #sTeleBetTranData WHERE wBalAmt - wTranOutAmt > 0

					SET @sRunIndex_Source = 1
					SELECT @sRunCnt_Source = COUNT(*) FROM #stmpTeleBetTranData_Source

					IF	@sRunCnt_Source > 0
					BEGIN
						WHILE @sRunIndex_Source <= @sRunCnt_Source
						BEGIN
							IF @pTotalTranOutAmt < 0
							BEGIN
								DECLARE @sTranOutAmt DECIMAL(18,4) = 0
								, @sTranInAmt DECIMAL(18,4) = 0

								SELECT @sTranOutAmt = wBalAmt - wTranOutAmt FROM #stmpTeleBetTranData_Source WHERE wRunID = @sRunIndex_Source

								UPDATE td SET wTranInAmt = CASE WHEN @sTranOutAmt > 0 THEN CASE WHEN @sTranOutAmt > (wBalAmt + wTranInAmt) * -1 THEN (wBalAmt + wTranInAmt) * -1 ELSE @sTranOutAmt END ELSE 0 END ,
								@sTranInAmt =  CASE WHEN @sTranOutAmt > 0 THEN CASE WHEN @sTranOutAmt > (wBalAmt + wTranInAmt) * -1 THEN (wBalAmt + wTranInAmt) * -1 ELSE @sTranOutAmt END ELSE 0 END
								FROM #stmpTeleBetTranData td WHERE wRunID = @sRunIndex AND (wBalAmt + wTranInAmt) < 0

								UPDATE td SET td.wTranOutAmt = td.wTranOutAmt + @sTranInAmt FROM #stmpTeleBetTranData_Source td WHERE td.wRunID = @sRunIndex_Source

								SET @pTotalTranOutAmt = @pTotalTranOutAmt + @sTranInAmt

								--SELECT * FROM #stmpTeleBetTranData_Source
								--SELECT * FROM #stmpTeleBetTranData

								--Insert Internal Tran-------------------------------------------------------------------------------------------------------------
								INSERT INTO #sTeleBetInternalTran
										( wCompNo_fm ,
										  wCageCodeIn_fm ,
										  wCounter_fm ,
										  wCompNo_to ,
										  wCageCodeIn_to ,
										  wCounter_to ,
										  wCurrCode ,
										  wAmount
										)
								SELECT tds.wCompNo AS wCompNo_fm,
								tds.wCageCodeIn AS wCageCodeIn_fm,
								tds.wCounter AS wCounter_fm,
								td.wCompNo AS wCompNo_to,
								td.wCageCodeIn AS wCageCodeIn_to,
								td.wCounter AS wCounter_to,
								tds.wCurrCode,
								@sTranInAmt AS wAmount

								FROM #stmpTeleBetTranData_Source tds LEFT JOIN #stmpTeleBetTranData td
								ON 1=1 WHERE tds.wRunID = @sRunIndex_Source AND td.wRunID = @sRunIndex

								--Update Data----------------------------------------------------------------------------------------------------------------------

								UPDATE td SET td.wTranOutAmt = tds.wTranOutAmt
								FROM #sTeleBetTranData td INNER JOIN #stmpTeleBetTranData_Source tds ON td.wCompNo = tds.wCompNo AND td.wCageCodeIn = tds.wCageCodeIn AND td.wCounter = tds.wCounter
								WHERE tds.wRunID = @sRunIndex_Source

								UPDATE td SET td.wTranInAmt += tds.wTranInAmt
								FROM #sTeleBetTranData td INNER JOIN #stmpTeleBetTranData tds ON td.wCompNo = tds.wCompNo AND td.wCageCodeIn = tds.wCageCodeIn AND td.wCounter = tds.wCounter
								WHERE tds.wRunID = @sRunIndex

							END
							SET @sRunIndex_Source = @sRunIndex_Source + 1
						END
					END
				
					--SELECT * FROM #stmpTeleBetTranData WHERE wRunID = @sRunIndex

					SET @sRunIndex = @sRunIndex + 1
				END
			END

			--Update Rtn Amount
			UPDATE ttd SET wRtnAgentAmt = wBalAmt - wTranOutAmt + wTranInAmt
			FROM #sTeleBetTranData ttd

			--Result For Checking------------------------------------------------------------------------------------------------------------
			SELECT '#sTeleBetHoldData',* FROM #sTeleBetHoldData stbhd
			SELECT '#sTeleBetInternalTran',* FROM #sTeleBetInternalTran
			SELECT '#sTeleBetTranData',* FROM #sTeleBetTranData
			 
			BEGIN
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData stbtd 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN

					IF	(SELECT COUNT(*) FROM #sTeleBetTranData it WHERE it.wRunID = @sRunIndex AND it.wRtnAgentAmt > 0 )  > 0
					BEGIN
						--Insert Capital 
						INSERT INTO @sTmpInsertTable 
						( wCompNo , wCageCodeIn , wDate , wShift , wAgentCodeIn ,
						  wType , wCurrCode , wAmount 
						  , wRemark)
						SELECT 
							it.wCompNo, it.wCageCodeIn, it.wDate, it.wShift, it.wAgentCodeIn,
							'CAPITAL', it.wCurrCode, CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END ,
							N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END / 10000 AS NUMERIC(18, 4)))) + N' 萬' + it.wCurrCode + @sSessionIDRemark 
						FROM #sTeleBetTranData it 
						INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = it.wAgentCodeIn
						WHERE it.wRunID = @sRunIndex AND CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END >0
												
						--Insert WinC 
						INSERT INTO @sTmpInsertTable 
						( wCompNo , wCageCodeIn , wDate , wShift , wAgentCodeIn ,
						  wType , wCurrCode , wAmount 
						  , wRemark)
						SELECT 
							it.wCompNo, it.wCageCodeIn, it.wDate, it.wShift, it.wAgentCodeIn,
							'WIN', it.wCurrCode, it.wRtnAgentAmt - it.wHoldAmt, 
							N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.wRtnAgentAmt - it.wHoldAmt) / 10000 AS NUMERIC(18, 4)))) + N'萬' + it.wCurrCode + @sSessionIDRemark
						FROM #sTeleBetTranData it 
						INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = it.wAgentCodeIn
						WHERE it.wRunID = @sRunIndex
						AND it.wRtnAgentAmt > it.wHoldAmt 
						AND it.wRtnAgentAmt - it.wHoldAmt > 0
					END

					SET @sRunIndex = @sRunIndex + 1
				END		
			END

			--SELECT * FROM @sTmpInsertTable
			--RETURN;
			SET @sXMLStr = '';
					
			SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							s.wCompNo AS wCompNo,
							s.wCageCodeIn AS wCageCodeIn,
							s.wDate AS wDate,
							s.wShift AS wShift,
							dbo.fnUTC8Now() AS wCurDateTime,
							s.wAgentCodeIn AS wAgentCodeIn,
							'CS' AS wTranType,
							'PLAY_EXIT_SETTLE' AS wActionType,
							s.wType AS wType,
							'' AS wCapitalType,
							s.wCurrCode AS wCurrCode,
							@sRatio AS wRatio,
							s.wAmount AS wAmount,
							0 AS wAmount_C,
							0 AS wAmount_S,
							0 AS wAmount_I,
							0 AS wAmount_CI,
							0 AS wAmount_MI,
							s.wRemark AS wRemark,
							@sGUID AS wGuid,	
							'' AS wChipGuid,
							'' AS wIOUGuid,
							@pUpdBy AS wUpdBy,
							0 AS wAuthBy,
							'C' AS wStatus,
							'I' AS RecordState
						FROM @sTmpInsertTable s
						FOR XML RAW('Record'),
							ROOT('DataSet')
						);

		SELECT @sXMLStr

		 --INSERT INTO @sRtnWalletTran ( RowID )	
			--EXEC [telb].[SetTelebetAgentWalletTran] 
			--	@pXML = @sXMLStr, -- xml
			--    @pMainCompNo = 34, -- int
			--    @pTestMode = 0, -- int
			--    @pNonceToken = '', -- varchar(64)
			--    @pRtnTable = 'Y', -- char(1)
			--    @pErrCode = @pErrCode OUTPUT, -- int
			--    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

			--IF @pErrCode > 0 BEGIN
			--	RAISERROR (@pErrMsg, 16, 1);
			--END

			--2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包
			--寫入eQueProcs wProcsType = 'TELEBET_WALLET_CUST_FUND_OUT_SMS'
			--SELECT  @sXMLStr = (
			--	  SELECT RowID 
			--		FROM @sRtnWalletTran
			--	FOR XML RAW('Record'), ROOT('DataSet'));

			--EXEC [spa].[SetQueProcs] 'TELEBET_WALLET_CUST_FUND_OUT_SMS', @sXMLStr, 0, '';


			----------------------------------------------------------------------------

			--SELECT @sXMLStr = (
			--		SELECT @pSessionID AS wSessionID,@sGUID AS wGuid
			--		FOR XML RAW('Record'),
			--			ROOT('DataSet')
			--		)

			--DECLARE  @pTelebetTranRid  bigint,
			--	@pTelebetTranDtlRid  BIGINT
                
			--DECLARE  @sTeleBetReturnRowID TABLE (
			--	wCustomerRid BIGINT,
			--	wTelebetTranRid BIGINT
			--	)

			--INSERT INTO @sTeleBetReturnRowID ( wCustomerRid, wTelebetTranRid )	
			--EXEC [spa].[SetProcessTelebetTran] @pXML = @sXMLStr, -- xml
			--	@pXMLCheckOutData = NULL, -- xml
			--	@pActionType = 'X', -- char(1)
			--	@pUpdBy = @pUpdBy, -- bigint
			--	@pMainCompNo = @pMainCompNo, -- int
			--	@pNonceToken = '', -- varchar(64)
			--	@pErrCode = @pErrCode out, -- int
			--	@pErrMsg = @pErrMsg out, -- nvarchar(200)
			--	@pTelebetTranRid = @pTelebetTranRid out, -- bigint
			--	@pTelebetTranDtlRid = @pTelebetTranDtlRid out -- bigint

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
		END 

		SELECT * FROM @Result

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			ROLLBACK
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
	
	IF OBJECT_ID('tempdb..#sTeleBetCapitalData') IS NOT NULL
	DROP TABLE #sTeleBetCapitalData
	IF OBJECT_ID('tempdb..#sTeleBetOverFlowPointData') IS NOT NULL
	DROP TABLE #sTeleBetOverFlowPointData
	IF OBJECT_ID('tempdb..#sTeleBetHoldData') IS NOT NULL
	DROP TABLE #sTeleBetHoldData
	IF OBJECT_ID('tempdb..#sTeleBetRtnMarkerData') IS NOT NULL
	DROP TABLE #sTeleBetMarkerData
	IF OBJECT_ID('tempdb..#sTeleBetMarkerData') IS NOT NULL
	DROP TABLE #sTeleBetMarkerData
	IF OBJECT_ID('tempdb..#sTeleBetTranData') IS NOT NULL
	DROP TABLE #sTeleBetTranData
	IF OBJECT_ID('tempdb..#sTeleBetInternalTran') IS NOT NULL
	DROP TABLE #sTeleBetInternalTran
	IF OBJECT_ID('tempdb..#stmpTeleBetTranData') IS NOT NULL
	DROP TABLE #stmpTeleBetTranData
	IF OBJECT_ID('tempdb..#sSetTelebetExchange_BPlayResult') IS NOT NULL
	DROP TABLE #sSetTelebetExchange_BPlayResult
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
	DROP TABLE #sCurrList

END

GO
