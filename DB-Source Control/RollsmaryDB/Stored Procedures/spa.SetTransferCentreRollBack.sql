SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTransferCentreRollBack] (
	@pMainCompNo INT,
	@pMainCageCodeIn VARCHAR(14),
	@pMainCounter VARCHAR(2),
	@pType VARCHAR(20), -- SETTLE | CENTRE | BPLAY | MTHINT | INSTANT | REMITTANCE | EMI | GMSETTLE | TELEBET | CRMTRANSFER | ROLLING_EXCHANGE | PROGRAM_EXCHANGE | PROGRAM_EXCHANGER
	@pRemark NVARCHAR(500),
	@pRollBackGUID VARCHAR(30),
	@pTryRun CHAR(1),
	@pIsTransfer CHAR(1), -- Y = Run Transfer Centre | N = Update Status Only
	@pUpdBy BIGINT,
	@pAuthBy BIGINT,
	@pNonceToken VARCHAR(64),
	@pRtnTable CHAR(1) = 'Y',
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	-- For edmx
	DECLARE @Result AS TABLE (
		--wGUID					VARCHAR(30),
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
		wRemark NVARCHAR(500),
		wSysRemark NVARCHAR(500),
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
	-- Result Set Same as SetTransferCentre
	CREATE TABLE #sResult (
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
		wRemark NVARCHAR(500),
		wSysRemark NVARCHAR(500),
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

	CREATE TABLE #sSetExpRtn (RowID BIGINT);


	DECLARE @sBeginTranCount INT = 0,
		@sLoopStart INT = 1,
		@sXMLStr NVARCHAR(MAX),
		@sGuid VARCHAR(30) = dbo.fnGetGuid(@pMainCompNo, 'TRB'), --FORMAT( DATEADD(HOUR,8,GETUTCDATE()),'yyyyMMddHHmmssfff')
		@sPenaltyRID BIGINT,
		@sRtnRemark NVARCHAR(2000),
		@sRunEMI CHAR(1) = 'N',
		@sRunReferrer CHAR(1) = 'N'

	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now()

	--Special Case for emi
	SELECT @sRunEMI = 'Y' FROM dbo.eUsrChipTran euct WHERE wGuid = @pRollBackGUID
	SELECT @sRunReferrer = 'Y' FROM SUNERP.dbo.ReferrerChipTran rct WHERE rct.UUID = @pRollBackGUID

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = 'OK';

	--SET XACT_ABORT ON; 
	BEGIN TRY
		CREATE TABLE #VoidData (
			wRowNum INT IDENTITY(1, 1),
			wTransferType VARCHAR(20),
			wTransferTranType VARCHAR(6),
			RowID BIGINT,
			wAgentCodeIn VARCHAR(14),
			wType VARCHAR(10),
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wCounter VARCHAR(2),
			wCurrCode VARCHAR(3),
			wFxRate NUMERIC(12, 6),
			wRefNo VARCHAR(15),
			wAmount NUMERIC(18, 4),
			wPenalty NUMERIC(18, 4),
			wStatus CHAR(1),
			wTranType VARCHAR(10)
			);

		-- Get All Data with GUID
		-- IOU Tran
		INSERT INTO #VoidData
		SELECT 'IOU' AS wTransferType,
			'VOID' AS wTransferTranType,
			RowID,
			wAgentCodeIn,
			'IOU' AS wType,
			wCompNo,
			wCageCodeIn,
			wCounter,
			wCurrCode,
			wFxRate,
			wRefNo,
			wAmount,
			wPenaltyRtnAmount AS wPenalty,
			wStatus,
			wTranType
		FROM dbo.eIOUTran
		WHERE wGuid = @pRollBackGUID;

		-- Special IOU Tran
		INSERT INTO #VoidData
		SELECT 'SPIOU' AS wTransferType,
			'VOID' AS wTransferTranType,
			RowID,
			wAgentCodeIn,
			'IOU' AS wType,
			wCompNo,
			wCageCodeIn,
			wCounter,
			wCurrCode,
			wFxRate,
			wRefNo,
			wAmount,
			0 AS wPenalty,
			wStatus,
			wTranType
		FROM dbo.eSpecialIOUTran
		WHERE wGuid = @pRollBackGUID;

		-- Capital Tran
		INSERT INTO #VoidData
		SELECT 'CAPITAL' AS wTransferType,
			'VOID' AS wTransferTranType,
			RowID,
			wAgentCodeIn,
			wType,
			wCompNo,
			wCageCodeIn,
			wCounter,
			wCurrCode,
			wFxRate,
			wRefNo,
			wAmount,
			0 AS wPenalty,
			wStatus,
			wTranType
		FROM dbo.eCapitalTran
		WHERE wGuid = @pRollBackGUID;

		-- Chip Tran
		INSERT INTO #VoidData
		SELECT 'CHIP' AS wTransferType,
			'VOID' AS wTransferTranType,
			RowID,
			wAgentCodeIn,
			wType,
			wCompNo,
			wCageCodeIn,
			wCounter,
			wCurrCode,
			wFxRate,
			wRefNo = CASE WHEN wType = 'I' THEN wRefNo ELSE '' END,
			wCashChip AS wAmount,
			0 AS wPenalty,
			wStatus,
			wTranType
		FROM dbo.eChipTran
		WHERE wGuid = @pRollBackGUID
		ORDER BY wCurDateTime DESC;

		--SELECT * FROM #VoidData
		--Special Handle ('CWR','TSR')
		UPDATE #VoidData
		SET wAmount = wAmount * - 1
		WHERE wTranType IN ('CWR', 'TSR');

		-------------------------------------------------------------------------------------------------------------------------------
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		IF (
				ISNULL((
						SELECT TOP 1 wRollBackGuid
						FROM dbo.eTransferCentre
						WHERE wGuid = @pRollBackGUID
						), 'N') != 'N'
				)
		BEGIN
			SET @pErrCode = '664';
			--SET @pErrMsg = 'Data already RollBack!'
			SET @pErrMsg = N'記錄不能被刪除 或 已經被刪除';

			RAISERROR (
					@pErrMsg,
					16,
					1
					);
		END;

		--Check Record Close or not
		IF (
				(
					SELECT COUNT(*)
					FROM #VoidData
					WHERE wTransferType IN ('CHIP', 'CAPITAL')
						AND wTranType = 'CS'
						AND wStatus = 'C'
					) > 0
				)
		BEGIN
			SET @pErrCode = '665';
			SET @pErrMsg = N'記錄已被修改,不能刪除';

			RAISERROR (
					@pErrMsg,
					16,
					1
					);
		END;

		IF (
				(
					SELECT COUNT(*)
					FROM #VoidData
					WHERE wTransferType IN ('IOU', 'SPIOU')
						AND wTranType IN ('IO', 'CIO', 'SIO', 'SO', 'TSO', 'CWO')
					) > 0
				)
		BEGIN
			IF (
					(
						SELECT COUNT(*)
						FROM #VoidData vd
					--	INNER JOIN dbo.eRollTranDtl rtd					
					--		ON vd.wRefNo = rtd.wIOURefNo							
						INNER JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wIOURefNo= vd.wRefNo 	AND vd.wTransferType IN ('IOU', 'SPIOU')
						) > 0
					)
			BEGIN
				SET @pErrCode = '665';
				SET @pErrMsg = N'借貸單已綁定轉碼,不能刪除';

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;
		END;

		-- Check Type
		IF (@pType NOT IN ('SETTLE','CENTRE','BPLAY','MTHINT','INSTANT','REMITTANCE','EMI','GMSETTLE','TELEBET','CRMTRANSFER','ROLLING_EXCHANGE','PROGRAM_EXCHANGE','PROGRAM_EXCHANGER'))
		BEGIN

			SET @pErrCode = '666';
			--SET @pErrMsg = 'Data already RollBack!'
			SET @pErrMsg = N'類型錯誤';

			RAISERROR (
					@pErrMsg,
					16,
					1
					);

		END;

		-- Check eSettleTran
		IF (@pType = 'SETTLE')
		BEGIN
			IF (
					(
						SELECT TOP 1 wStatus
						FROM eSettleTran
						WHERE wGuidSettle = @pRollBackGUID
						) = 'X'
					)
			BEGIN
				SET @pErrCode = '666';
				--SET @pErrMsg = 'Data already RollBack!'
				SET @pErrMsg = N'記錄已被刪除';

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;
		END;

		-- Check eTransferCentre
		IF (@pType = 'CENTRE')
		BEGIN
			IF (
					ISNULL((
							SELECT TOP 1 wCanVoid
							FROM dbo.eTransferCentre
							WHERE wGuid = @pRollBackGUID
							), 'N') = 'N'
					)
			BEGIN
				SET @pErrCode = '666';
				--SET @pErrMsg = 'Data already RollBack!'
				SET @pErrMsg = N'記錄不能被刪除 或 已經被刪除';

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;

			--eChipTranMTBFundInSource if already use
			IF (
					ISNULL((
							SELECT COUNT(1)
							FROM dbo.eChipTranMTBFundInSource
							WHERE wGuid = @pRollBackGUID AND wTotSetAmt > 0
							), 0) > 0
					)
			BEGIN
				SET @pErrCode = '666';				
				SET @pErrMsg = N'記錄不能被刪除';

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;
		END;

		-- Check eBPlayExChangeLog		          
		IF (@pType = 'BPLAY')
		BEGIN
			DECLARE @sBPlayRefNo VARCHAR(20),
				@sSettleYearMth VARCHAR(6);

			SELECT @sBPlayRefNo = wBPlayRefNo
			FROM dbo.eBPlayExchangeLog
			WHERE wGuidGen = @pRollBackGUID;

			SELECT @sSettleYearMth = wRollTranYearMth
			FROM dbo.eBPlayTranSettle bts
			WHERE wRefNo = @sBPlayRefNo
				AND ISNULL(wRollTranYearMth, '') != '';

			-- In case null value
			IF (ISNULL(@sSettleYearMth, '') = '')
			BEGIN
				SELECT @sSettleYearMth = FORMAT(wDate, 'yyyyMM')
				FROM dbo.eBPlayTran
				WHERE wRefNo = @sBPlayRefNo;
			END;

			IF (
					(
						SELECT ecs.wComplete
						FROM dbo.eTransferCentre etc
						INNER JOIN dbo.eCompShift ecs
							ON etc.wShiftDate = ecs.wDate
								AND etc.wShift = ecs.wShift
								AND etc.wCompNo = ecs.wCompNo
								AND etc.wCageCodeIn = ecs.wCageCodeIn
						WHERE wGuid = @pRollBackGUID
						) = 1
					)
			BEGIN
				SET @pErrCode = '665';
				SET @pErrMsg = N'不能刪除上更交易';

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;

			IF (
					ISNULL((
							SELECT TOP 1 wGuidVoid
							FROM dbo.eBPlayExchangeLog
							WHERE wGuidGen = @pRollBackGUID
							), '') != ''
					)
			BEGIN
				SET @pErrCode = '666';
				--SET @pErrMsg = 'Data already RollBack!'
				SET @pErrMsg = N'記錄已被刪除';

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;

			IF (
					(
						SELECT COUNT(*)
						FROM dbo.eBPlayTranSettle bts
						WHERE wRefNo = @sBPlayRefNo
							AND ISNULL(wSettleInstantTranNo, '') != ''
						) > 0
					)
			BEGIN
				SET @pErrCode = '667';
				SET @pErrMsg = N'記錄已被即出,不能刪除';

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;

			IF (
					(
						SELECT COUNT(*)
						FROM dbo.eSettleTran st
						WHERE wYearMth = @sSettleYearMth
							AND wSettleLineGrp = ''
						) > 0
					)
			BEGIN
				SET @pErrCode = '668';
				SET @pErrMsg = N'已生成月結數據,不能刪除';

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;
		END;

		-- Check 即出
		IF (@pType = 'INSTANT')
		BEGIN
			IF EXISTS (
					SELECT h.wAgentCodeIn,
						h.wYearMth,
						h.wLocationGrp
					FROM dbo.eSettleTranInstant h
					INNER JOIN dbo.eSettleTranInstantDtlSum dtlsum
						ON h.wSettleTranNo = dtlsum.wSettleTranNo
					INNER JOIN dbo.eSettleTran st
						ON st.wAgentCodeIn = h.wAgentCodeIn
							AND st.wYearMth = h.wYearMth
							AND h.wLocationGrp = st.wLocationGrp
							AND st.wSettleType = 'M'
					WHERE st.wSettleType = 'M'
						AND dtlsum.wTranType = 'TC'
						AND dtlsum.wGuid = @sGuid
					)
			BEGIN
				SET @pErrCode = '669';
				SET @pErrMsg = N'已生成月結數據,不能刪除';

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;
		END;

		-- Check REMITTANCE
		IF (@pType = 'REMITTANCE')
		BEGIN
			IF (
					ISNULL((
							SELECT TOP 1 wExchangeStatus
							FROM dbo.eRemittanceTran
							WHERE wGuid = @pRollBackGUID
							), 'N') = 'N'
					)
			BEGIN
				SET @pErrCode = '666';
				--SET @pErrMsg = 'Data already RollBack!'
				SET @pErrMsg = N'記錄不能被刪除 或 已經被刪除';

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;
		END;

		-- Check GROUP MARKER SETTLE
		IF (@pType = 'GMSETTLE')
		BEGIN
			IF (
					ISNULL((
							SELECT TOP 1 egms.wStatus
							FROM dbo.eGroupMarkerSettle AS egms
							WHERE wGuid = @pRollBackGUID
							), 'N') = 'T'
					)
			BEGIN
				SET @pErrCode = '666';
				--SET @pErrMsg = 'Data already RollBack!'
				SET @pErrMsg = N'記錄不能被刪除 或 已經被刪除';

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;
		END;

		-- Check Telebet Exchange
		IF (@pType = 'TELEBET')
		BEGIN
			IF (
					ISNULL((
							SELECT TOP 1 ett.wSysStage
							FROM dbo.eTelebetTranDtl ttd
							INNER JOIN dbo.eTelebetTran ett
							ON ttd.wTelebetTranRid = ett.RowID
							WHERE wGuid = @pRollBackGUID
							), '0') != '209'
					)
			BEGIN
				SET @pErrCode = '666';
				--SET @pErrMsg = 'Data already RollBack!'
				SET @pErrMsg = N'記錄不能被刪除 或 已經被刪除';

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;
		END;

		-- Check CRMTRANSFER
		IF (@pType = 'CRMTRANSFER')
		BEGIN
			IF (
					ISNULL((
							SELECT TOP 1 wStatus
							FROM CRM.dbo.eCashTransfer
							WHERE wTransferGUID = @pRollBackGUID
							), 'T') = 'T'
					)
			BEGIN
				SET @pErrCode = '666';
				--SET @pErrMsg = 'Data already RollBack!'
				SET @pErrMsg = N'記錄不能被刪除 或 已經被刪除';

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;
		END;

		-- Check ROLLING_EXCHANGE
		IF (@pType = 'ROLLING_EXCHANGE')
		BEGIN
			--即出後不能取消

			IF EXISTS(SELECT 1
			FROM  eRollingCentreDtl rcd
			INNER JOIN dbo.eSettleTranInstantDtlSum estids
				ON CAST(rcd.wRefNo AS BIGINT) = estids.wReferRID
			INNER JOIN dbo.eSettleTranInstant esti			
				ON estids.wSettleTranNo = esti.wSettleTranNo
			WHERE 
				esti.wType = 'NORMAL'
				AND esti.wSettleType = 'RI'
				AND estids.wTranType = 'D'
				AND rcd.wGuid = @pRollBackGUID
				AND rcd.wType = 'CHECKOUT')
			BEGIN
				SET @pErrCode = '666';
				SET @pErrMsg = N'記錄己即出，不能被刪除';

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END

		END
		
		--GetBackRemark -- PROGRAM_EXCHANGER

		DECLARE @sProgramExchangeRemark TABLE (
			CurrCode VARCHAR(3), Remark NVARCHAR(1000)
		)

		IF @pType = 'PROGRAM_EXCHANGER'
		BEGIN
			IF (@pTryRun = 'N' AND @pUpdBy = @pAuthBy)
			BEGIN
				SET @pErrCode = 777
				SET @pErrMsg = N'授權人與經手人相同'

				RAISERROR (@pErrMsg, 16, 1);
			END

			INSERT INTO @sProgramExchangeRemark
			SELECT pcel.CurrCode,
                   pcel.Remark	
			FROM SUNERP.dbo.ProgramCentreExchangeLog pcel WHERE pcel.GuidGen = @pRollBackGUID
		END

		-- Run RollBack Data  -----------------------------------------------------------------------------
		IF (@pIsTransfer = 'Y')
		BEGIN
			SET @sLoopStart = 1;

			WHILE (
					@sLoopStart <= (
						SELECT COUNT(*)
						FROM #VoidData
						)
					)
			BEGIN
				SET @sXMLStr = '';

				IF (
						SELECT wAmount + wPenalty
						FROM #VoidData
						WHERE wRowNum = @sLoopStart
						) > 0
				BEGIN
					SET @sXMLStr = (
							SELECT (
									SELECT wMainCompNo = @pMainCompNo,
										wMainCageCodeIn = @pMainCageCodeIn,
										wMainCounter = @pMainCounter,
										wCompNo,
										wCageCodeIn,
										wCounter,
										wUpdBy = @pUpdBy,
										wAuthBy = @pAuthBy,
										wDepositor = '',
										wCustomerRid = 0,
										wIDNo = '',
										wFuncCd = 'spa.SetTransferCentreRollBack',
										wAgentCodeIn
									FROM #VoidData
									WHERE wRowNum = @sLoopStart
									FOR XML RAW('TransferModel'),
										TYPE
									),
								(
									SELECT RunData = 'Y',
										TranID = 1,
										DtlID = 1,
										wTranSeq = '1',
										RowID = RowID,
										wAgentCodeIn = wAgentCodeIn,
										wTransferTranType = wTransferTranType,
										wTransferType = wTransferType,
										wType = wType,
										wCompNo = wCompNo,
										wCageCodeIn = wCageCodeIn,
										wCounter = wCounter,
										wAmount = wAmount,
										wPenalty = wPenalty,
										wCurrCode = wCurrCode,
										wFxRate = wFxRate,
										wFxRateToHKD = wFxRate,
										wRemark = @pRemark --Comment by carey(SMS USE)--CONCAT(N'系統取消 - ' , @pRemark)
										,
										wSysRemark = CONCAT (
											N'系統取消 - ',
											CASE WHEN @pType = 'PROGRAM_EXCHANGER' THEN pr.Remark ELSE @pRemark END 
											),
										wRefNo = wRefNo
									FROM #VoidData vd
									LEFT JOIN @sProgramExchangeRemark pr
									ON vd.wCurrCode = pr.CurrCode
									WHERE wRowNum = @sLoopStart
									FOR XML RAW('TransferModelDtl'),
										TYPE
									)
							FOR XML PATH('DataSet')
							);

					--SELECT @sXMLStr
					INSERT INTO #sResult
					EXEC [spa].[SetTransferCentre] @sXMLStr,
						@pTryRun,
						'',
						'Y',
						@sGuid OUTPUT,
						@pErrCode OUTPUT,
						@pErrMsg OUTPUT;

					IF @pErrCode != 0
					BEGIN
						RAISERROR (
								@pErrMsg,
								16,
								1
								);
					END;
				END;

				IF @pErrCode > 0
				BEGIN
					RAISERROR (
							@pErrMsg,
							16,
							1
							);
				END;

				SET @sLoopStart = @sLoopStart + 1;
			END;

			-- RollBack Iou Penalty
			IF (@pTryRun = 'N')
			BEGIN
				SELECT ROW_NUMBER() OVER (
						ORDER BY RowID
						) AS TmpID,
					RowID
				INTO #VoidPenalty
				FROM dbo.eIOUPenalty
				WHERE wGuid = @pRollBackGUID;

				SET @sLoopStart = 1;

				WHILE (
						@sLoopStart <= (
							SELECT COUNT(*)
							FROM #VoidPenalty
							)
						)
				BEGIN
					DECLARE @pUpdDt DATETIME2 = dbo.fnUTC8Now();

					SET @sXMLStr = '';

					SELECT @sXMLStr = '<DataSet><Record 
							RowID="0" 
							wCompNo = "' + CAST(wCompNo AS VARCHAR(5)) + '" 
							wCageCodeIn = "' + CAST(wCageCodeIn AS VARCHAR(14)) + '" 
							wCurrCode = "' + wCurrCode + '"
							wFxRate = "1"
							wPenaltyRtnAmount = "' + CAST(wOutAmt AS VARCHAR(50)) + '"															
							wAgentCodeIn = "' + wAgentCodeIn + '"
							wCurDateTime = "' + CONVERT(VARCHAR, @pUpdDt, 21) + '"
							wDate ="' + CONVERT(VARCHAR, 
							wDate, 21) + '"
							wRemark = "' + CONCAT (
							CASE WHEN @pType = 'MTHINT' THEN N'取消月息 - ' + iouP.wRemark ELSE N'系統取消 - ' END,
							@pRemark
							) + '"
							wSysRemark = "' + CONCAT (
							CASE WHEN @pType = 'MTHINT' THEN N'取消月息 - ' + iouP.wRemark ELSE N'系統取消 - ' END,
							@pRemark
							) + '"
							wPenaltyRID = "' + CONVERT(VARCHAR, iouP.RowID) + '"
							wGuid = "' + wGuid + 
						'"
							/>
							</DataSet>'
					FROM dbo.eIOUPenalty iouP
					INNER JOIN #VoidPenalty vp
						ON iouP.RowID = vp.RowID
					WHERE vp.TmpID = @sLoopStart;

					EXEC [spa].[SetPenaltyCentre] @sXMLStr,
						NULL,
						'B',
						@pMainCompNo,
						@pMainCageCodein,
						@pMainCounter,
						'Y',
						@pUpdBy,
						@pAuthBy,
						@pUpdDt,
						@sGuid,
						'Y',
						@pErrCode OUTPUT,
						@pErrMsg OUTPUT,
						@sRtnRemark OUTPUT;

					IF @pErrCode != 0
					BEGIN
						SET @pErrCode = 7;

						RAISERROR (
								@pErrCode,
								11,
								1
								);
					END;

					SET @sLoopStart = @sLoopStart + 1;
				END;
			END;
		END;

		--------------------------------------------------------------------------------------------------------       
		
		--Update Rolling Centre --------------------------------------------------------------------------------
		--只係ROLLBACK 提卡/出M...etc
		IF (@pTryRun = 'N' AND @pType NOT IN ('ROLLING_EXCHANGE','BPLAY') )
		BEGIN
			IF ((SELECT COUNT(*) FROM dbo.eRollingCentreDtl ercd WHERE ercd.wGuid = @pRollBackGUID) > 0)
			BEGIN
				UPDATE ercd 
				SET ercd.wStatus = 'V'
				FROM dbo.eRollingCentreDtl ercd WHERE ercd.wGuid = @pRollBackGUID
			END
		END

		--Rollback 交易動作
		--CHECKOUT 動作 轉為 'O'
		--其他RECORD 要搵map 返wSettleRid 扣返SetAmt 再UPDATE STATUS
		IF (@pTryRun = 'N' AND @pType IN ('ROLLING_EXCHANGE','BPLAY'))
		BEGIN
			
			--Update Back Record
			UPDATE dtl SET wTotSetAmt = CASE WHEN dtl.wType = 'ECHIP_I' THEN dtl.wTotSetAmt ELSE dtl.wTotSetAmt - ercd.wAmount END,
			wTotSetAmt_Org = CASE WHEN dtl.wType = 'ECHIP_I' THEN dtl.wTotSetAmt_Org ELSE dtl.wTotSetAmt_Org - ercd.wAmount_Org END ,
			dtl.wStatus = CASE WHEN dtl.wType = 'ECHIP_I' THEN 'O' ELSE 'C' END 
			FROM eRollingCentreDtl ercd
			INNER JOIN dbo.eRollingCentreDtl dtl
			ON ercd.wSettleRid = dtl.RowID
			WHERE ercd.wGuid = @pRollBackGUID 
			AND ercd.wType NOT IN ('RTN_EIOU_TMP')

			--Update Status
			UPDATE ercd SET ercd.wStatus = CASE WHEN wType = 'CHECKOUT' THEN 'O' ELSE 'V' END 
			FROM eRollingCentreDtl ercd
			WHERE ercd.wGuid = @pRollBackGUID 

			--K錢/水錢
			update ercio SET ercio.wStatus = 'T'
			FROM dbo.eRollingCentreInOut ercio 
			WHERE ercio.wGuid = @pRollBackGUID

			UPDATE erl SET
            wGuidVoid = @sGuid
			FROM dbo.eRollingCentreExchangeLog erl
			WHERE erl.wGuidGen = @pRollBackGUID



		END

		--------------------------------------------------------------------------------------------------------
		
		--Update Capital Tran Freeze Dtl
		--RECORD 要搵map 返wSettleRid 扣返SetAmt 再UPDATE STATUS 
		IF(@pTryRun = 'N' AND @pType = 'CENTRE')
			AND (SELECT COUNT(1) FROM #VoidData WHERE wTransferType = 'CAPITAL' AND wType = 'F') > 0
		BEGIN

			--Update Back Record
			UPDATE dtl SET wTotSetAmt = dtl.wTotSetAmt - ercd.wAmount ,
			wTotSetAmt_Org = dtl.wTotSetAmt_Org - ercd.wAmount_Org ,
			dtl.wStatus = 'O'  
			FROM dbo.eCapitalTranFreezeSource ercd
			INNER JOIN dbo.eCapitalTranFreezeSource dtl
			ON ercd.wSettleRid = dtl.RowID
			WHERE ercd.wGuid = @pRollBackGUID 

			--Update Status
			UPDATE ercd SET ercd.wStatus = 'V' 
			FROM dbo.eCapitalTranFreezeSource ercd
			WHERE ercd.wGuid = @pRollBackGUID 				
		END    

		--------------------------------------------------------------------------------------------------------

		--Update Settle Tran  --------------------------------------------------------------------------------------------------------            
		IF (
				@pTryRun = 'N'
				AND @pType = 'SETTLE'
				)
		BEGIN
			DECLARE @sRecCount INT,
				@sStartRID BIGINT,
				@sRID BIGINT,
				@sUpdDt DATETIME2 = dbo.fnUTC8Now();

			--Update Settle Tran
			UPDATE dbo.eSettleTran
			SET wStatus = 'X',
				wGuidSettleVoid = @sGuid,
				wRemarkCancel = @pRemark,
				wUpdBy = @pUpdBy,
				wAuthBy = @pAuthBy,
				wUpdDt = @sUpdDt
			WHERE wGuidSettle = @pRollBackGUID
				AND wStatus = 'C';

			SELECT @sRecCount = COUNT(*)
			FROM dbo.eSettleTran
			WHERE wGuidSettle = @pRollBackGUID
				AND wGuidSettleVoid = @sGuid;

			EXEC spa.GetRowID_Mut @pMainCompNo,	'eSettleTran', @sRecCount, @sRID OUTPUT;

			SET @sStartRID = @sRID - @sRecCount;

			INSERT INTO dbo.eSettleTran (
				RowID,
				wCompNo,
				wCageCodeIn,
				wSettleTranNo,
				wYearMth,
				wDate,
				wCurDateTime,
				wShift,
				wSettleType,
				wAgentCodeIn,
				wCurrCode,
				wC_Roll,
				wC_Comm,
				wC_Drink,
				wS_Roll,
				wS_Comm,
				wS_Drink,
				wI_Roll,
				wI_Comm,
				wI_Drink,
				wCI_Roll,
				wCI_Comm,
				wCI_Drink,
				wBFDrink,
				wBFDrinkDeduct,
				wBFExp,
				wBFExpDeduct,
				wPenalty,
				wPenaltyDeduct,
				wCurTotComm,
				wCurTotDrink,
				wCurTotExp,
				wCurTotExp_Card,
				wDrinkToNextMonth,
				wDrinkToCash,
				wDrinkRemain,
				wExpRemain,
				wCommission,
				wCommissionCutoff,
				wStatus,
				wPaidCompNo,
				wPaidCageCodeIn,
				wPaidDate,
				wPaidShift,
				wPaidBy,
				wPaidDt,
				wUpdBy,
				wUpdDt,
				wSettleLineGrp,
				wCurTotDrinkRemain,
				wRecBy,
				wRemark,
				wRemarkCancel,
				wDrinkToCashRate,
				wLocationGrp,
				wCurTotExp_Org,
				wCurTotExp_CardOrg,
				wCurTotExpFxRate,
				wGlobalPoint_InHKD,
				wGlobalPointUse_InHKD,
				wGlobalPointUse_InForeignCurr,
				wGlobalPointFxRateToLocal,
				wCommissionCutoffHKD,
				wCentralUpdBy,
				wAuthBy,
				wIVRAuthBy,
				wIVRAuthDt,
				wExpRemainFinal_Normal,
				wExpRemainFinal_Card,
				wCustomerRid,
				wGuid,
				wGuidSettle,
				wGuidSettleVoid,
				wMI_Roll,
				wMI_Comm,
				wMI_Drink
				)
			SELECT @sStartRID + ROW_NUMBER() OVER (
					ORDER BY RowID DESC
					) AS RowID,
				wCompNo,
				wCageCodeIn,
				wSettleTranNo,
				wYearMth,
				wDate,
				wCurDateTime,
				wShift,
				wSettleType,
				wAgentCodeIn,
				wCurrCode,
				wC_Roll,
				wC_Comm,
				wC_Drink,
				wS_Roll,
				wS_Comm,
				wS_Drink,
				wI_Roll,
				wI_Comm,
				wI_Drink,
				wCI_Roll,
				wCI_Comm,
				wCI_Drink,
				wBFDrink,
				wBFDrinkDeduct,
				wBFExp,
				wBFExpDeduct,
				wPenalty,
				wPenaltyDeduct,
				wCurTotComm,
				wCurTotDrink,
				wCurTotExp,
				wCurTotExp_Card,
				wDrinkToNextMonth,
				wDrinkToCash,
				wDrinkRemain,
				wExpRemain,
				wCommission,
				wCommissionCutoff,
				'O' AS wStatus,
				NULL AS wPaidCompNo,
				NULL AS wPaidCageCodeIn,
				NULL AS wPaidDate,
				NULL AS wPaidShift,
				NULL AS wPaidBy,
				NULL AS wPaidDt,
				@pUpdBy AS wUpdBy,
				@sUpdDt AS wUpdDt,
				wSettleLineGrp,
				wCurTotDrinkRemain,
				'' AS wRecBy,
				'' AS wRemark,
				'' AS wRemarkCancel,
				wDrinkToCashRate,
				wLocationGrp,
				wCurTotExp_Org,
				wCurTotExp_CardOrg,
				wCurTotExpFxRate,
				wGlobalPoint_InHKD,
				wGlobalPointUse_InHKD,
				wGlobalPointUse_InForeignCurr,
				wGlobalPointFxRateToLocal,
				wCommissionCutoffHKD,
				NULL AS wCentralUpdBy,
				NULL AS wAuthBy,
				NULL AS wIVRAuthBy,
				NULL AS wIVRAuthDt,
				wExpRemainFinal_Normal,
				wExpRemainFinal_Card,
				NULL AS wCustomerRid,
				wGuid,
				'' AS wGuidSettle,
				'' AS wGuidSettleVoid,
				wMI_Roll,
				wMI_Comm,
				wMI_Drink
			FROM dbo.eSettleTran
			WHERE wGuidSettle = @pRollBackGUID
				AND wGuidSettleVoid = @sGuid;

			----------------------------------------------------------------
			-- 綜合出糧 找本月消費
			----------------------------------------------------------------
			DECLARE @sYearMth VARCHAR(6),
				@sDate DATETIME,
				@sShift CHAR(1)
			DECLARE @sCurDateTime DATETIME2(7) = dbo.fnUTC8Now()
			DECLARE @sAgentCodeIn VARCHAR(14)
			DECLARE @sErrCode INT,
				@sErrMsg NVARCHAR(200)
			DECLARE @sIsEnableMthPaidSettleExp VARCHAR(1)

			SELECT @sIsEnableMthPaidSettleExp = wValue
			FROM dbo.mSysTable WITH (NOLOCK)
			WHERE wItemCode = 'IS_ENABLE_MTHPAID_SETTLE_EXP'

			SET @sIsEnableMthPaidSettleExp = isnull(@sIsEnableMthPaidSettleExp, 'N')

			IF (@sIsEnableMthPaidSettleExp = 'Y')
			BEGIN
				-- Get the Current Year and Month	
				SELECT @sYearMth = wYear + wMonth
				FROM mSettlePeriod
				WHERE wCompNo = 10
					AND (
						SELECT TOP 1 wDate
						FROM eCompShift
						WHERE wCompNo = 10
							AND wCageCodeIn = '1000000001'
							AND wEndDateTime IS NULL
							AND wComplete = 0
						ORDER BY wDate DESC
						) BETWEEN wStartDate AND wEndDate

				IF (
						EXISTS (
							SELECT RowID
							FROM dbo.eExpTran
							WHERE wGuid = @pRollBackGUID
							)
						)
				BEGIN
					SELECT TOP 1 @sDate = wDate,
						@sShift = wShift
					FROM eCompShift
					WHERE wCompNo = @pMainCompNo
						AND wCageCodeIn = @pMainCageCodeIn
						AND wEndDateTime IS NULL
						AND wComplete = 0
					ORDER BY wDate DESC

					SELECT @sXMLStr = (
							SELECT RowID = 0,
								wCompNo = s.wCompNo,
								wCageCodeIn,
								wDate = @sDate,
								wCurDateTime = @sCurDateTime,
								wShift = @sShift,
								wAgentCodeIn,
								wCardCodeIn,
								wCustName,
								wShopName,
								wCurCode,
								wRoomNo,
								wRoomCfmCode,
								wRoomBookDt,
								wRoomCheckInDt,
								wRoomDeptDt,
								wNight,
								wUnit,
								wPrice = wPrice * - 1,
								wRoomExpAmt,
								wAmount = wAmount * - 1,
								wExpLocation,
								wVoucherNo,
								wVoucherDt = @sDate,
								wRemark = N'取消 - ' + s.wRemark,
								wPeriodCodeIn,
								wExpType,
								wExpGroup,
								wDeductType,
								wPrtPage,
								wPrtRow,
								wTotSetAmt,
								wUpdBy = @pUpdBy,
								wUpdDt = @sCurDateTime,
								wRefRid,
								wReferId
								-- KEY
								,
								wGuid = @sGuid,
								wExpSite,
								wReferUpdBy,
								wSettleInstantTranNo,
								wEliteCodeIn,
								wIsAdj,
								wProductCategory,
								wProductDetail,
								wBookingRid = -1,
								wBookingActionRid = -1,
								wIsDepositExposed = 'N',
             			        wBookingStatus = ''
							FROM dbo.eExpTran s
							WHERE wGuid = @pRollBackGUID
							FOR XML RAW('Record'),
								ROOT('DataSet')
							)

					SET @sErrCode = 0
					SET @sErrMsg = ''

					INSERT INTO #sSetExpRtn (RowID)
					EXEC spa.SetExpTran @sXMLStr,
						'I',
						@pMainCompNo,
						'',
						@sErrCode,
						@sErrMsg

					--select * from #sSetExpRtn
					IF @sErrCode > 0
					BEGIN
						RAISERROR (
								'Insert eExpTran ERROR (Void)',
								16,
								1
								);
					END

					-------------------------------------------------------------------------------
					--
					-- Sync Records with CRM System
					DECLARE @zSyncRefRowID BIGINT
					DECLARE @vSync_ErrCode INT, @vSync_ErrMsg NVARCHAR(200)	

					DECLARE Sync_cursor CURSOR
					FOR
						SELECT RowID
						FROM dbo.eExpTran
						WHERE wExpGroup <> 'UO'
							AND wGuid = @sGUID
						ORDER BY RowID

					OPEN Sync_cursor;
					FETCH NEXT FROM Sync_cursor	INTO @zSyncRefRowID

					WHILE @@FETCH_STATUS = 0
					BEGIN
						EXEC [spa].[SynRecToOtherParties]
							@pCompMainNo = @pMainCompNo,
							@pActionName = N'EXPENSE_INSTANT',
							@pSyncRefRowID = @zSyncRefRowID,
							@pSyncData = NULL,
							@pActionType = N'I',
							@pErrCode = @vSync_ErrCode OUTPUT,
							@pErrMsg = @vSync_ErrMsg OUTPUT
						
						FETCH NEXT FROM Sync_cursor INTO @zSyncRefRowID
					END;
					CLOSE Sync_cursor
					DEALLOCATE Sync_cursor;

					/* Move to [spa].[SynRecToOtherParties]
						/*************************************************/
						/******* Sync to CRM API                         */
						/************************************************/
						DECLARE @zSyncCRMUrl NVARCHAR(3000)
						DECLARE @zSyncUrl NVARCHAR(3000)
						DECLARE @zSyncRefRowID BIGINT
						DECLARE @zErrCode INT
						DECLARE @zErrMsg NVARCHAR(200)
						DECLARE @zCRMLicKey AS VARCHAR(40) = '',
							@zApiName AS VARCHAR(50) = 'CRM_API_',
							@zDataXml AS XML,
							@zDataStr AS NVARCHAR(max) = ''
						DECLARE @sSynRefRowID BIGINT

						SET @zSyncCRMUrl = NULL
						SET @zErrCode = 0
						SET @zErrMsg = ''
						SET @zCRMLicKey = NULL

						SELECT TOP 1 @zSyncCRMUrl = wValue
						FROM dbo.mSysTable
						WHERE wItemCode = 'SYNC_CRM_URL';

						SELECT TOP 1 @zCRMLicKey = wValue
						FROM dbo.mSysTable
						WHERE wItemCode = 'SYNC_CRM_KEY';

						IF @zSyncCRMUrl IS NOT NULL
							AND @zCRMLicKey IS NOT NULL
						BEGIN
							SET @zSyncUrl = @zSyncCRMUrl + '/api/updateExpense' + '?key=' + @zCRMLicKey
							SET @zApiName = @zApiName + 'Expense'

							DECLARE Sync_cursor CURSOR
							FOR
							SELECT RowID
							FROM dbo.eExpTran
							WHERE wExpGroup <> 'UO'
								AND wGuid = @sGUID
							ORDER BY RowID

							OPEN Sync_cursor;

							FETCH NEXT
							FROM Sync_cursor
							INTO @zSyncRefRowID

							WHILE @@FETCH_STATUS = 0
							BEGIN
								SET @zDataXml = (
										SELECT cast(e.RowID AS VARCHAR(14)) AS RollexId,
											e.wCompNo AS CompNo,
											e.wAgentCodeIn AS AgentId,
											convert(VARCHAR(19), e.wCurDateTime, 120) AS ExpenseDate,
											e.wCurCode AS Currency,
											e.wAmount AS Amount,
											isnull(e.wRemark, '') AS Description,
											isnull(e.wVoucherNo, '') AS ReferenceNo
										FROM dbo.eExpTran e
										WHERE e.RowID = @zSyncRefRowID
										FOR XML PATH('expense')
										)
								SET @zDataStr = dbo.fn_XmlToJson(@zDataXml)

								EXEC [spa].[WriteApiLog] @pCompNo = @pMainCompNo,
									@pApiName = @zApiName,
									@pQueryStr = @zSyncUrl,
									@pPostData = @zDataStr,
									@pTranType = 'O',
									@pSrc = 'MARY',
									@pResponse = '',
									@pFailCnt = 0,
									@pReferRID = @zSyncRefRowID,
									@pStatus = 'O',
									@pActionDt = NULL,
									@pType = 'SYNC',
									@pRtnCode = @zErrCode OUTPUT,
									@pErrMsg = @zErrMsg OUTPUT

								FETCH NEXT
								FROM Sync_cursor
								INTO @zSyncRefRowID
							END;

							CLOSE Sync_cursor

							DEALLOCATE Sync_cursor;
						END
						ELSE
						BEGIN
							DECLARE Sync_cursor CURSOR
							FOR
							SELECT RowID
							FROM dbo.eExpTran
							WHERE wExpGroup <> 'UO'
								AND wGuid = @sGUID
							ORDER BY RowID

							OPEN Sync_cursor;

							FETCH NEXT
							FROM Sync_cursor
							INTO @sSynRefRowID

							WHILE @@FETCH_STATUS = 0
							BEGIN
								EXEC dbo.spaCreateApilog 'EXP',
									@pMainCompNo,
									@sSynRefRowID

								FETCH NEXT
								FROM Sync_cursor
								INTO @sSynRefRowID
							END;

							CLOSE Sync_cursor

							DEALLOCATE Sync_cursor;
						END
					*/
				END
			END
		END;

		--------------------------------------------------------------------------------------------------------
		--Update BPlay Tran  --------------------------------------------------------------------------------------------------------            
		IF (
				@pTryRun = 'N'
				AND @pType = 'BPLAY'
				)
		BEGIN
			UPDATE bel
			SET wGuidVoid = @sGuid,
				wStatus = 'T'
			FROM eBPlayExchangeLog bel
			WHERE wGuidGen = @pRollBackGUID;

			UPDATE bt
			SET bt.wExchangeStatus = 'N'
			FROM eBPlayTran bt
			INNER JOIN eBPlayExchangeLog bel
				ON bt.wRefNo = bel.wBPlayRefNo
			WHERE bel.wGuidGen = @pRollBackGUID;
		END;

		--------------------------------------------------------------------------------------------------------
		--Update REMITTANCE Tran  --------------------------------------------------------------------------------------------------------            
		IF (
				@pTryRun = 'N'
				AND @pType = 'REMITTANCE'
				)
		BEGIN
			DECLARE
				@pToCompNo VARCHAR(100);

			SET @pToCompNo = (
							   SELECT DISTINCT
								CAST(edn.wCompNo AS VARCHAR(100)) + ',' AS 'data()'
							   FROM
								dbo.eDeptNotification AS edn
                                INNER JOIN dbo.eRemittanceTran ert ON ert.RowID = edn.wRefRid
                                AND ert.wGuid = @pRollBackGUID
							   WHERE
								edn.wFunctionCd = 'REMITTANCETRAN_EXLST'
							 FOR
							   XML PATH('')
							 );
			SET @pToCompNo = SUBSTRING(@pToCompNo, 1, LEN(@pToCompNo) - 1);

			DECLARE	@sDeptNotXML XML = (
										 SELECT
											RowID = 0,
											wFunctionCd = 'REMITTANCETRANLST',
											wCompNo = @pMainCompNo,
											wToCompNo = @pToCompNo,
											wAgentCodeIn = ert.wAgentCodeIn,
											wRefNo = ert.wRefNo,
											wRefRid = ert.RowID,
											wRefTable = 'eRemittanceTran',
											wFmDeptRid = 0,
											wToDeptRid = 0,
											wStatus = 'O',
											wData = N'交易取消',
											wCurDateTime = @sNow,
											wUpdDt = @sNow,
											wUpdBy = @pUpdBy,
											wCreateBy = @pUpdBy
										 FROM
											dbo.eRemittanceTran ert
										 WHERE
											ert.wGuid = @pRollBackGUID
									   FOR
										 XML RAW('Record'),
											 ROOT('DataSet')
									   );

			UPDATE
				ert
			SET	
				ert.wExchangeStatus = 'N',
				ert.wGuid = ''
			FROM
				dbo.eRemittanceTran ert
			WHERE
				ert.wGuid = @pRollBackGUID;
				--PRINT CAST(@sDeptNotXML AS NVARCHAR(max));

			--CREATE TABLE #sDeptNotificationRtn (
			--	 RowID BIGINT,
			--	 wFunctionCd VARCHAR(50),
			--	 wCompNo INT,
			--	 wToCompNo VARCHAR(100),
			--	 wAgentCodeIn VARCHAR(14),
			--	 wRefNo VARCHAR(50),
			--	 wRefRid BIGINT,
			--	 wRefTable VARCHAR(50),
			--	 wFmDeptRid BIGINT,
			--	 wToDeptRid BIGINT,
			--	 wStatus CHAR(1),
			--	 wData NVARCHAR(MAX),
			--	 wCurDateTime DATETIME2,
			--	 wUpdDt DATETIME2,
			--	 wUpdBy BIGINT,
			--	 wCreateBy BIGINT
			--	);

			--INSERT	INTO #sDeptNotificationRtn
			--		( RowID,
			--		  wFunctionCd,
			--		  wCompNo,
			--		  wToCompNo,
			--		  wAgentCodeIn,
			--		  wRefNo,
			--		  wRefRid,
			--		  wRefTable,
			--		  wFmDeptRid,
			--		  wToDeptRid,
			--		  wStatus,
			--		  wData,
			--		  wCurDateTime,
			--		  wUpdDt,
			--		  wUpdBy,
			--		  wCreateBy )
			--		EXEC spa.SetDeptNotification @sDeptNotXML, -- xml
			--			'I', -- char(1)
			--			@pMainCompNo, -- int
			--			'', -- varchar(64)
			--			@pErrCode OUTPUT, -- int
			--			@pErrMsg OUTPUT; -- nvarchar(200)
		END;

		--------------------------------------------------------------------------------------------------------
		--Update EMI Tran  --------------------------------------------------------------------------------------------------------            
		IF ((
				@pTryRun = 'N'
				AND @pType = 'EMI'
				) OR @sRunEMI = 'Y')
		BEGIN
			--PRINT 'EMI';

			SELECT @sAgentCodeIn = mst.wValue
			FROM dbo.mSysTable AS mst
			WHERE mst.wItemCode = 'AGENTFORUSR';

			DECLARE @sUsrChipXML XML = (
					SELECT 
						0 AS wRowID,
						euct.wCompNo,
						euct.wCageCodeIn,
						euct.wDate,
						euct.wCurDateTime,
						euct.wShift,
						euct.wOrgDate,
						euct.wCounter,
						euct.wTranType,
						wUsrRid = (
							SELECT TOP 1 euct2.wUsrRid
							FROM dbo.eUsrChipTran AS euct2
							WHERE euct2.wGuid = @pRollBackGUID
							),
						euct.wAgentCodeIn,
						euct.wDepositor,
						euct.wRefNo,
						euct.wCashChip,
						euct.wType,
						euct.wSysRemark,
						euct.wRemark,
						euct.wStatus,
						euct.wTotSetAmt_Cash,
						euct.wPeriodCodeIn,
						euct.wLinkRefNo,
						euct.wGuid,
						euct.wUpdBy,
						euct.wUpdDt,
						euct.wGrpTotAmt_Cash,
						euct.wIsInternal,
						euct.wAuthBy,
						euct.wCurrCode,
						euct.wFxRate,
						euct.wLocGrpTotAmt_Cash,
						euct.wLineGrp
					FROM dbo.eChipTran AS euct
					INNER JOIN dbo.mSysTable mst
					ON euct.wAgentCodeIn = mst.wValue
					AND mst.wItemCode = 'AGENTFORUSR'
					WHERE euct.wGuid = @sGuid
					FOR XML RAW('Record'),
						ROOT('DataSet')
					);

			--SELECT @sUsrChipXML;
			EXEC spa.SetUsrChipTran @sUsrChipXML,
				'I',
				@sGuid,
				@pMainCompNo,
				'',
				'N',
				@pErrCode OUTPUT,
				@pErrMsg OUTPUT;

			IF @pErrCode != 0
			BEGIN
				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;
		END;

		--Update GMSETTLE Tran  --------------------------------------------------------------------------------------------------------            
		IF (
				@pTryRun = 'N'
				AND @pType = 'GMSETTLE'
				)
		BEGIN
			DECLARE	@sGMSXMLStr NVARCHAR(MAX);
			DECLARE	@sReturnRowID TABLE ( RowID BIGINT );

			SET @sGMSXMLStr = (
				SELECT
					RowID
					,wCurDateTime
					,wYearMth
					,wLocationGrp
					,wAgentCodeIn
					,wCurrCode
					,wRolling
					,wWinLoss
					,wTips
					,wSettleAmount
					,wCompSettleAmt
					,wGrpSettleAmt
					,'T' AS wStatus
					,@pRollBackGUID AS wGuid
					,@sGuid AS wRollBackGuid
					,@pUpdBy AS wUpdBy
					,@sNow AS wUpdDt
					,@pAuthBy AS wAuthBy
					,'R' AS RecordState
				FROM
					dbo.eGroupMarkerSettle egms
				WHERE
					egms.wGuid = @pRollBackGUID
				FOR
				XML	RAW('Record'),
					ROOT('DataSet')
				);   

			 EXEC [spa].[SetGroupMarkerSettle]
				@pXML = @sGMSXMLStr,
				@pMainCompNo = @pMainCompNo,
				@pRtnTable = 'N',
				@pNonceToken = NULL,
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT;

			IF @pErrCode != 0
				BEGIN
					RAISERROR (@pErrMsg, 16, 1); 
				END;
		END;

		--Update eTelebetTranDtl Tran  --------------------------------------------------------------------------------------------------------            
		IF (
				@pTryRun = 'N'
				AND @pType = 'TELEBET'
				)
		BEGIN
			
			DECLARE @sSessionID BIGINT

			SELECT @sSessionID = tt.wSessionID 
			FROM eTelebetTran tt
			INNER JOIN eTelebetTranDtl dtl
			ON tt.RowID = dtl.wTelebetTranRid
			WHERE dtl.wGuid = @pRollBackGUID

			--Rollback bplay------------------------------
			BEGIN
				UPDATE bel
				SET wGuidVoid = @sGuid,
					wStatus = 'T'
				FROM eBPlayExchangeLog bel
				WHERE wGuidGen = @pRollBackGUID;

				UPDATE bt
				SET bt.wExchangeStatus = 'N'
				FROM eBPlayTran bt
				INNER JOIN eBPlayExchangeLog bel
					ON bt.wRefNo = bel.wBPlayRefNo
				WHERE bel.wGuidGen = @pRollBackGUID;
			END;
			----------------------------------------------------------------------------------------------------

			SELECT @sXMLStr = (
					SELECT @sSessionID AS wSessionID,@sGUID AS wGuid
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			DECLARE  @pTelebetTranRid  bigint,
				@pTelebetTranDtlRid  BIGINT
                
			DECLARE @sTelebetReturnRowID TABLE (
				wCustomerRid BIGINT,
				wTelebetTranRid BIGINT
				)

			INSERT INTO @sTelebetReturnRowID
			EXEC [spa].[SetProcessTelebetTran] @pXML = @sXMLStr, -- xml
				@pXMLCheckOutData = NULL, -- xml
				@pActionType = 'C', -- char(1)
				@pUpdBy = @pUpdBy, -- bigint
				@pMainCompNo = @pMainCompNo, -- int
				@pNonceToken = '', -- varchar(64)
				@pErrCode = @pErrCode, -- int
				@pErrMsg = @pErrMsg, -- nvarchar(200)
				@pTelebetTranRid = @pTelebetTranRid, -- bigint
				@pTelebetTranDtlRid = @pTelebetTranDtlRid -- bigint


			IF @pErrCode != 0
				BEGIN
					RAISERROR (@pErrMsg, 16, 1); 
				END;
		END;

		--Update eCashTransfer Tran  --------------------------------------------------------------------------------------------------------            
		IF (
				@pTryRun = 'N'
				AND @pType = 'CRMTRANSFER'
				)
		BEGIN

			--Rollback eCashTransfer------------------------------
			BEGIN
				UPDATE ct
				SET wStatus = 'T'
				,ct.wUpdDt = dbo.fnUTC8Now()
				FROM CRM.dbo.eCashTransfer ct
				WHERE ct.wTransferGUID = @pRollBackGUID;
			END;
			----------------------------------------------------------------------------------------------------
		
		END;


		--Update Program Centre --------------------------------------------------------------------------------------------------------------
		IF (
			@pTryRun = 'N'
			AND @pType = 'PROGRAM_EXCHANGE'
		)
		BEGIN
			--Rollback ProgramCentre
			BEGIN 

				UPDATE pc SET pc.RecStatus = 'S' 
				,pc.UpdBy = @pUpdBy
				,pc.UpdDT = @sNow
				FROM SUNERP.dbo.ProgramCentreDtl pcd
				INNER JOIN sunerp.dbo.ProgramCentre pc
				ON pcd.ProgramCentreRID = pc.RowID
				WHERE pcd.UUID = @pRollBackGUID

				UPDATE pcd SET pcd.RecStatus = 'T'
				, pcd.UpdBy = @pUpdBy
				, pcd.UpdDT = @sNow
				FROM SUNERP.dbo.ProgramCentreDtl pcd 
				WHERE pcd.UUID = @pRollBackGUID

				UPDATE erl SET
				erl.GuidVoid = @sGuid
				, erl.UpdBy = @pUpdBy
				, erl.UpdDT = @sNow
				, erl.RecStatus = 'T'
				FROM SUNERP.dbo.ProgramCentreExchangeLog erl
				WHERE erl.GuidGen = @pRollBackGUID

				DECLARE @vXMLInsertExp NVARCHAR(max)
				SET @vXMLInsertExp = (
					SELECT RowID = 0 ,
                            eet.wCompNo,
                            eet.wCageCodeIn,
                            eet.wTranNo,
                            wDate = FORMAT(@sNow, 'yyyy-MM-dd') ,
                            wCurDateTime = @sNow,
                            eet.wShift,
                            eet.wAgentCodeIn,
                            eet.wCardCodeIn,
                            eet.wCustName,
                            eet.wRequestAgentCodeIn,
                            eet.wShopName,
                            eet.wExpTypeCode,
                            eet.wExpTargetCode,
                            eet.wExpCode,
                            eet.wExpSubCode1,
                            eet.wCurCode,
                            eet.wRoomNo,
                            eet.wRoomCfmCode,
                            eet.wRoomBookDt,
                            eet.wRoomCheckInDt,
                            eet.wRoomDeptDt,
                            eet.wNight,
                            eet.wUnit,
                            wPrice = eet.wPrice * -1, 
                            eet.wRoomExpAmt,
                            wAmount = eet.wAmount * -1,
                            eet.wExpLocation,
                            eet.wVoucherNo,
                            eet.wVoucherDt,
                            wRemark = N'交易取消' + eet.wRemark,
                            wPeriodCodeIn = (SELECT TOP 1 sp.wPeriodCodeIn FROM Rollsmary.dbo.mSettlePeriod sp WHERE wCompNo = eet.wCompNo AND CAST(FORMAT(@sNow, 'yyyy-MM-dd') + ' 12:00:00' AS DATETIME2) BETWEEN sp.wStartDateTime AND sp.wEndDateTime ORDER BY sp.wPeriodCodeIn) ,
                            eet.wExpType,
                            eet.wExpGroup,
                            eet.wDeductType,
                            eet.wPrtPage,
                            eet.wPrtRow,
                            eet.wTotSetAmt,
                            wUpdBy = @pUpdBy,
                            wUpdDt = @sNow,
                            eet.wRefRid,
                            eet.wReferId,
                            eet.wExpSite,
                            eet.wReferUpdBy,
                            eet.wEliteCodeIn,
                            eet.wSettleInstantTranNo,
                            eet.wIsAdj,
                            eet.wForeignTranRefNo,
                            eet.wFxRateHKD,
                            eet.wFxRateRMB,
                            eet.wExpDesc,
                            wExtUpdBy = (SELECT TOP 1 wCName FROM RollsMary.dbo.mUsr mu WHERE mu.RowID = @pUpdBy) ,
                            wInvoiceDateTime_CRM = @sNow,
                            wAmountActual_CRM = eet.wAmount * -1,
                            eet.wCardNo_CRM,
                            eet.wAuthorizer_CRM,
                            eet.wExpCategory,
                            eet.wGuid,
                            eet.wIsDeposit,
                            eet.wIsDepositDone,
                            eet.wProductCategory,
                            eet.wProductDetail,
                            eet.wBookingRid,
                            eet.wBookingActionRid,
                            eet.wIsDepositExposed,
                            eet.wBookingStatus
							FROM dbo.eExpTran eet 
							WHERE eet.wGuid = @pRollBackGUID
						FOR XML RAW('Record'), ROOT('DataSet')
				);
                                    
				IF @vXMLInsertExp != ''
				BEGIN
					-- 添加select返回值到臨時表，不需要此值
					DECLARE @tExpTran TABLE(RowId BIGINT);
					INSERT INTO @tExpTran(RowId)
					EXEC RollsMary.spa.SetExpTran @pXML = @vXMLInsertExp, -- xml
						@pActionType = 'I', -- char(1)
						@pMainCompNo = @pMainCompNo, -- int
						@pNonceToken = '', -- varchar(64)
						@pErrCode = @pErrCode OUTPUT, -- int
						@pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)	

					IF @pErrCode > 0 BEGIN		
						RAISERROR (@pErrMsg, 16, 1);
					END 
					IF NOT EXISTS( SELECT 1 FROM RollsMary.dbo.eExpTran e INNER JOIN @tExpTran et ON e.RowID=et.RowId)
					BEGIN
						SET @pErrMsg = N'沒有對應的射數記錄，保存失敗';
						THROW 50001, @pErrMsg, 1;
					END;
				END;

			END
		END

		--Update Program Centre 推薦人--------------------------------------------------------------------------------------------------------------
		IF (
			@pTryRun = 'N'
			AND @pType = 'PROGRAM_EXCHANGER'
		)
		BEGIN
			--Rollback ProgramCentre
			BEGIN 

				UPDATE pc SET pc.ReferrerRecStatus = 'S' 
				,pc.UpdBy = @pUpdBy
				,pc.UpdDT = @sNow
				FROM SUNERP.dbo.ProgramCentreDtl pcd
				INNER JOIN sunerp.dbo.ProgramCentre pc
				ON pcd.ProgramCentreRID = pc.RowID
				WHERE pcd.UUID = @pRollBackGUID

				UPDATE pcd SET pcd.RecStatus = 'T'
				, pcd.UpdBy = @pUpdBy
				, pcd.UpdDT = @sNow
				FROM SUNERP.dbo.ProgramCentreDtl pcd 
				WHERE pcd.UUID = @pRollBackGUID

				UPDATE erl SET
				erl.GuidVoid = @sGuid
				, erl.UpdBy = @pUpdBy
				, erl.UpdDT = @sNow
				, erl.RecStatus = 'T'
				FROM SUNERP.dbo.ProgramCentreExchangeLog erl
				WHERE erl.GuidGen = @pRollBackGUID

			END
		END

		--Update ReferrerChipTran --------------------------------------------------------------------------------------------------------------
		IF (
			@pTryRun = 'N'
			AND @sRunReferrer = 'Y'
		)
		BEGIN
			--SetReferrerChipTran
			DECLARE @vJson      NVARCHAR(MAX) = ''

			SET @vJson = (
				SELECT  0 AS RowID,
                        @sNow AS CrtTimestamp,
                        rct.ReferrerProfileRID,
                        rct.CompNo,
                        rct.CageCodeIn,
                        CASE WHEN rct.TranType = 'CS' THEN 'CR' ELSE 'CS' END AS TranType,
                        rct.SubType,
                        rct.CurrCode,
                        rct.FxRate,
                        rct.Amt,
                        rct.TotSetAmt,
                        @sGuid AS UUID,
                        rct.IsTransfer,
                        rct.CustomerRid,
                        @pRemark AS SysRemark,
                        '' AS Remark,
                        @pUpdBy AS UpdBy,
                        @sNow AS UpdDT,
                        @pAuthBy AS AuthBy
				FROM sunerp.dbo.ReferrerChipTran rct
				WHERE rct.UUID = @pRollBackGUID
				FOR JSON PATH
			);

			EXEC SUNERP.spa.SetReferrerChipTran @pBaseJson = N'{"TestMode":0,"NonceToken":""}',             -- nvarchar(max)
			                             @pJson = @vJson,                 -- nvarchar(max)
			                             @pActionType = 'I',            -- char(1)
			                             @pMainCompNo = @pMainCompNo,             -- int
			                             @pIsReturnRID = 'N',           -- char(1)
			                             @pErrCode = @pErrCode OUTPUT, -- int
			                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode > 0 BEGIN		
				RAISERROR (@pErrMsg, 16, 1);
			END; 	
		END

		--Update eChipTranMTBFundInSource --------------------------------------------------------------------------------------------------------------
		IF (@pTryRun = 'N' AND @pType IN ('CENTRE') AND RIGHT(@pRollBackGUID,3) = 'EBC')
		BEGIN

			DECLARE @sRollBackFundInBatchGuid VARCHAR(30)

			SELECT TOP 1 @sRollBackFundInBatchGuid = ercd.wBatchGuid FROM dbo.eChipTranMTBFundInSource ercd WHERE ercd.wGuid = @pRollBackGUID

			IF ((SELECT COUNT(*) FROM dbo.eChipTranMTBFundInSource ercd WHERE ercd.wGuid = @pRollBackGUID) > 0)
			BEGIN
				UPDATE ercd 
				SET ercd.wStatus = 'V'
				FROM dbo.eChipTranMTBFundInSource ercd WHERE ercd.wGuid = @pRollBackGUID
			END

			EXEC [SUNERP].[spa].[SetProcessMTBWalletFundInRollback] @pUUID = @sRollBackFundInBatchGuid,                   -- varchar(30)
														   @pUUID_CHIPB = @sGuid,             -- varchar(30)
														   @pUpdBy = @pUpdBy,                   -- bigint
														   @pAuthBy = @pAuthBy,                  -- bigint
														   @pMainCompNo = @pMainCompNo,              -- int
														   @pTestMode = 0,                -- int
														   @pNonceToken = '',             -- varchar(64)
														   @pErrCode = @pErrCode OUTPUT, -- int
														   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
		END

		--------------------------------------------------------------------------------------------------------
		
		--Update eTransferCentre  ------------------------------------------------------------------------------
		IF (@pTryRun = 'N')
		BEGIN
			UPDATE etc
			SET wRollBackGuid = @sGuid,
				wRollBackUpdBy = @pUpdBy,
				wRollBackAuthBy = @pAuthBy,
				wRollBackUpdDt = dbo.fnUTC8Now(),
				wRollBackRemark = @pRemark,
				wCanVoid = 'N'
			FROM eTransferCentre etc
			WHERE wGuid = @pRollBackGUID;
		END;
		--------------------------------------------------------------------------------------------------------
		--Recal magentbalDtl
		IF (@pTryRun = 'N')
		BEGIN
			DECLARE @sAgentCodeInStr VARCHAR(1000) = ''

			SELECT @sAgentCodeInStr = @sAgentCodeInStr + tt.wAgentCodeIn + ',' 
			FROM #VoidData tt
			inner JOIN dbo.mAgent ma
			ON tt.wAgentCodeIn = ma.wAgentCodeIn
			WHERE ma.wType= 'AGENT'

			SET @sAgentCodeInStr = SUBSTRING(@sAgentCodeInStr, 0, LEN(@sAgentCodeInStr))
				 
			--EXEC Rollsmary_Archive.dbo.RecalmAgentBalDtlTran @pAgentCodeInStr = @sAgentCodeInStr,                      -- varchar(14)
			--			@pCutOffDate = @sUpdDt ,    -- datetime2(7)
			--			@pCutOffDateEnd = NULL, -- datetime2(7)
			--			@pRunUpdate = 'Y',                        -- char(1)
			--			@pErrCode = @pErrCode OUTPUT,            -- int
			--			@pErrMsg = @pErrMsg OUTPUT               -- nvarchar(200)

			IF	ISNULL(@sAgentCodeInStr, '') <> ''
				 BEGIN
				--Queue-----------
				DECLARE  @vXML XML,
					@vSpName VARCHAR(50) = 'Rollsmary_Archive.dbo.RecalmAgentBalDtlTran',
					@vSpParam NVARCHAR(MAX)

				SET @vSpParam = '@pAgentCodeInStr=' + 'N''' + @sAgentCodeInStr + '''' +  
								', @pCutOffDate=''' + FORMAT(@sUpdDt,'yyyy-MM-dd HH:mm:ss.fffffff') + '''' + 
								', @pCutOffDateEnd= NULL' + 
								', @pRunUpdate=''Y''' +
								',@pErrCode=@pErrCode OUTPUT,@pErrMsg=@pErrMsg OUTPUT '


				SELECT @vXML = (
					SELECT @pMainCompNo AS wCompNo,
						'RECALMAGENTBALDTLTRAN' AS wProcsType,
						@vSpName AS wSpName,
						@vSpParam AS wSpParam,
						@pUpdBy AS wUpdBy
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)


				EXEC [spa].[SetQueProcs] 'RECALMAGENTBALDTLTRAN',
					@vXML,
					@pErrCode OUTPUT,
					@pErrMsg OUTPUT
				
				IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE mAgentBalDtlTran ERROR', 16, 1);
				END
			END
		END

		--------------------------------------------------------------------------------------------------------
		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT;
		END;

		IF @pRtnTable = 'Y'
		BEGIN
			SELECT @sGuid AS wGuid,
				*
			FROM #sResult;
		END;
	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000);

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID);

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END;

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
		END;

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT;
	END CATCH;

	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult;

	IF OBJECT_ID('tempdb..#VoidData') IS NOT NULL
		DROP TABLE #VoidData;

	IF OBJECT_ID('tempdb..#sSetExpRtn') IS NOT NULL
		DROP TABLE #sSetExpRtn;

	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
END;


GO
