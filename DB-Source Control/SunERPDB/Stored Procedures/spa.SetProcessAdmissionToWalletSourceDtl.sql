SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessAdmissionToWalletSourceDtl]
/*
	版面: FUND_OUT_SETTLE / PLAY_EXIT_SETTLE
*/
(
	@pAdmissionID			BIGINT,
	@pUUID					VARCHAR(30),
    @pWin_XML				XML,
	@pCap_XML				XML,
    @pMainCompNo			INT,
	@pTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken			VARCHAR(64), 
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT
	/*
	*/
)
AS	
BEGIN
	SET NOCOUNT ON;
	DECLARE
		@sBeginTranCount		INT = 0
		
	DECLARE 
        @sDocHandle									INT
        ,@sDocHandle_Cap							INT
		,@sAgentCodeIn								VARCHAR(14)
		,@sCalRatio									NUMERIC(18,4) = 0
		,@sCurDateTime								DATETIME2 = dbo.fnUTC8Now()
		,@sXMLStr_ChipTranMTBFundInSource			NVARCHAR(MAX)			--ChipTranMTBFundInSource XML
		,@sXMLStr_AdmissionIDFundInSource			NVARCHAR(MAX)			--AdmissionIDFundInSource XML

	SET @sBeginTranCount = @@trancount;
	/* 
		Checking
		1. Check customer does not exist
		2. Check AdmissionID does not exist
	*/

	SELECT 
		@sAgentCodeIn = tt.AgentCodeIn,
		@sCalRatio = (1 - (tt.Ratio/ 100))
	FROM dbo.TelebetTran tt
	WHERE tt.AdmissionID = @pAdmissionID
	
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pWin_XML
	EXEC sp_xml_preparedocument @sDocHandle_Cap OUTPUT, @pCap_XML

	BEGIN TRY
		SELECT
			AgentCodeIn = @sAgentCodeIn,
			RecType = 'WIN_C',
			SourceType = 'WIN_N',
			*	
		INTO
			#sDataSet_SetWinAmount
		FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			CompNo INT,
			CageCodeIn VARCHAR(14),
			CurrCode VARCHAR(3),
			WinAmount NUMERIC(18,4)
		)

		SELECT
			*	
		INTO
			#sDataSet_SetCapAmount
		FROM OPENXML (@sDocHandle_Cap, 'DataSet/Record', 1)
		WITH (
			RealAmountC NUMERIC(18,4),
			RealAmountS NUMERIC(18,4),
			RealAmountI NUMERIC(18,4),
			RealAmountCI NUMERIC(18,4),
			RealAmountMI NUMERIC(18,4),
			PointAmountC NUMERIC(18,4),
			PointAmountS NUMERIC(18,4),
			PointAmountI NUMERIC(18,4),
			PointAmountCI NUMERIC(18,4),
			PointAmountMI NUMERIC(18,4)
		)

		--SELECT * FROM #sDataSet_SetWinAmount sdsswa
		--RETURN;
		BEGIN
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
		-- 扣入場編號 類型及金額
		BEGIN
			DECLARE
				@sRealAmountC			NUMERIC(18,4) = 0,
				@sRealAmountS			NUMERIC(18,4) = 0,
				@sRealAmountI			NUMERIC(18,4) = 0,
				@sRealAmountCI			NUMERIC(18,4) = 0,
				@sRealAmountMI			NUMERIC(18,4) = 0,

				@sPointAmountC			NUMERIC(18,4) = 0,
				@sPointAmountS			NUMERIC(18,4) = 0,
				@sPointAmountI			NUMERIC(18,4) = 0,
				@sPointAmountCI			NUMERIC(18,4) = 0,
				@sPointAmountMI			NUMERIC(18,4) = 0

			SELECT TOP 1 
				@sRealAmountC = RealAmountC,
				@sRealAmountS = RealAmountS,	
				@sRealAmountI = RealAmountI,	
				@sRealAmountCI = RealAmountCI,
				@sRealAmountMI = RealAmountMI,	
				
				@sPointAmountC = PointAmountC,	
				@sPointAmountS = PointAmountS,	
				@sPointAmountI = PointAmountI,	
				@sPointAmountCI = PointAmountCI,
				@sPointAmountMI = PointAmountMI 
			FROM #sDataSet_SetCapAmount

			DECLARE @sReturnRollTypeAndAmountSeq TABLE (
				wRunID INT IDENTITY(1,1),
				wRollType VARCHAR(5),
				wPointAmount NUMERIC(18,4),
				wPointTotAmount NUMERIC(18,4),
				wActualAmount NUMERIC(18,4),
				wActualTotAmount NUMERIC(18,4)
			)
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wPointAmount, wPointTotAmount, wActualAmount, wActualTotAmount) VALUES ('C' , @sPointAmountC, 0, @sRealAmountC, 0)
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wPointAmount, wPointTotAmount, wActualAmount, wActualTotAmount) VALUES ('S' , @sPointAmountS, 0, @sRealAmountS,  0)
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wPointAmount, wPointTotAmount, wActualAmount, wActualTotAmount) VALUES ('I' , @sPointAmountI, 0, @sRealAmountI,  0)
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wPointAmount, wPointTotAmount, wActualAmount, wActualTotAmount) VALUES ('CI', @sPointAmountCI, 0, @sRealAmountCI, 0)
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wPointAmount, wPointTotAmount, wActualAmount, wActualTotAmount) VALUES ('MI', @sPointAmountMI, 0, @sRealAmountMI, 0)

		END

		CREATE TABLE #sAdmissionIDFundInSource ( 
			[wRunID] BIGINT, 
			[RowID] bigint, 
			[CompNo] int, 
			[CageCodeIn] varchar(14), 
			[CrtTimestamp] datetime2(7), 
			[AgentCodeIn] varchar(14), 
			[AdmissionID] bigint, 
			[UUID] varchar(30), 
			[RecType] varchar(20), 
			[TranType] varchar(5), 
			[CurrCode] varchar(3), 
			[Amount] decimal(18,4), 
			[TotSetAmt] decimal(18,4),
			[ActualAmount] decimal(18,4), 
			[ActualTotSetAmt] decimal(18,4),  
			[SourceType] varchar(15), 
			[RecStatus] char(1), 
			[Remark] nvarchar(200), 
			[CurrCode_Org] varchar(3), 
			[FxRate] decimal(12,6), 
			[CompNo_Org] int, 
			[CageCodeIn_Org] varchar(14), 
			[AgentCodeIn_Org] varchar(14), 
			[Amount_Org] decimal(18,4),
			[ActualAmount_Org] decimal(18,4),

			[wRtnAmt] decimal(18,4), 
			[wRtnAmt_Org] decimal(18,4),
			[wRtnActualAmt] decimal(18,4), 
			[wRollType] VARCHAR(5)
		)

		INSERT INTO #sAdmissionIDFundInSource
		(
		    wRunID,
		    RowID,
		    CompNo,
		    CageCodeIn,
		    CrtTimestamp,
			AgentCodeIn,
		    AdmissionID,
		    UUID,
		    RecType,
		    TranType,
		    CurrCode,
		    Amount,
		    TotSetAmt,
		    ActualAmount,
		    ActualTotSetAmt,
		    SourceType,
		    RecStatus,
		    Remark,
		    CurrCode_Org,
		    FxRate,
		    CompNo_Org,
		    CageCodeIn_Org,
		    AgentCodeIn_Org,
		    Amount_Org,
		    ActualAmount_Org,
		    wRtnAmt,
		    wRtnAmt_Org,
		    wRtnActualAmt,
		    wRollType
		)
		SELECT ROW_NUMBER() OVER(PARTITION BY CASE WHEN (aifis.RecType IN ('ECHIP_B', 'WIN_C')) THEN 'C'
													WHEN (aifis.RecType IN ('EIOU','MARKER_CHIP') AND aifis.SourceType IN ('CAPITAL','CAPITAL_M','MTHINT_M','MASTER','CREDIT','HOLD_COMM')) THEN 'S'
 													WHEN (aifis.RecType IN ('EIOU','MARKER_CHIP') AND aifis.SourceType = 'IOU') THEN 'I'
													WHEN (aifis.RecType IN ('EIOU','MARKER_CHIP') AND aifis.SourceType IN ('CIO','HOLD_MAXIOU','POKER')) THEN 'CI'
													WHEN (aifis.RecType IN ('EIOU','MARKER_CHIP') AND aifis.SourceType = 'MTHINT') THEN 'MI'
											   END 
								 ORDER BY rs.wSeqNo, aifis.CrtTimestamp),
			   aifis.RowID,
               aifis.CompNo,
               aifis.CageCodeIn,
               aifis.CrtTimestamp,
			   aifis.AgentCodeIn,
               aifis.AdmissionID,
               aifis.UUID,
               aifis.RecType,
               aifis.TranType,
               aifis.CurrCode,
               aifis.Amount,
               aifis.TotSetAmt,
               aifis.ActualAmount,
               aifis.ActualTotSetAmt,
               aifis.SourceType,
               aifis.RecStatus,
               aifis.Remark,
               aifis.CurrCode_Org,
               aifis.FxRate,
               aifis.CompNo_Org,
               aifis.CageCodeIn_Org,
               aifis.AgentCodeIn_Org,
               aifis.Amount_Org,
               aifis.ActualAmount_Org,
			   0,
			   0,
			   0,
			   CASE WHEN (aifis.RecType IN ('ECHIP_B', 'WIN_C')) THEN 'C'
					WHEN (aifis.RecType IN ('EIOU','MARKER_CHIP') AND aifis.SourceType IN ('CAPITAL','CAPITAL_M','MTHINT_M','MASTER','CREDIT','HOLD_COMM')) THEN 'S'
 					WHEN (aifis.RecType IN ('EIOU','MARKER_CHIP') AND aifis.SourceType = 'IOU') THEN 'I'
					WHEN (aifis.RecType IN ('EIOU','MARKER_CHIP') AND aifis.SourceType IN ('CIO','HOLD_MAXIOU','POKER')) THEN 'CI'
					WHEN (aifis.RecType IN ('EIOU','MARKER_CHIP') AND aifis.SourceType = 'MTHINT') THEN 'MI'
			   END
		FROM dbo.AdmissionIDFundInSource aifis
		INNER JOIN @sReturnSourceSeq rs
			ON rs.wSourceType = aifis.SourceType
			AND rs.wType = aifis.RecType
		WHERE aifis.AdmissionID = @pAdmissionID
			AND aifis.RecStatus = 'O'

		-- Start Calculate 
		DECLARE @sLoopTargetPointAmtRemain NUMERIC(18,4) = 0,
				@sLoopRollType varchar(5)

		DECLARE @sLoopStart INT,
				@sLoopCount INT

		DECLARE @sSubLoopStart INT,
				@sSubLoopCount INT,
				@sSubLoopPointAmt NUMERIC(18,4) = 0
			
		BEGIN
			SET @sLoopStart = 1
			SET @sLoopCount = 0
			SELECT @sLoopCount = COUNT(*) FROM @sReturnRollTypeAndAmountSeq 

			WHILE (@sLoopStart <= @sLoopCount)
			BEGIN
				IF (SELECT COUNT(1) 
					FROM @sReturnRollTypeAndAmountSeq 
					WHERE wRunID = @sLoopStart 
						AND wPointAmount > 0 
				) > 0
				BEGIN
					UPDATE srrtaas
					SET @sLoopTargetPointAmtRemain = srrtaas.wPointAmount,
						@sLoopRollType = srrtaas.wRollType
					FROM @sReturnRollTypeAndAmountSeq srrtaas 
					WHERE wRunID = @sLoopStart
					 
					SET @sSubLoopStart = 1
					SET @sSubLoopCount = 0
					SELECT @sSubLoopCount = COUNT(*) FROM #sAdmissionIDFundInSource WHERE wRollType = @sLoopRollType

					WHILE (@sSubLoopStart <= @sSubLoopCount AND @sLoopTargetPointAmtRemain > 0)
					BEGIN
						IF (SELECT COUNT(1) 
							FROM #sAdmissionIDFundInSource 
							WHERE wRollType = @sLoopRollType
								AND wRunID = @sSubLoopStart 
								AND TotSetAmt < Amount 
								AND Amount - TotSetAmt - wRtnAmt > 0 
						) > 0
						BEGIN
							SET @sSubLoopPointAmt = 0

							UPDATE sctmfis
							SET @sSubLoopPointAmt = CASE WHEN @sLoopTargetPointAmtRemain > Amount - TotSetAmt - wRtnAmt THEN  Amount - TotSetAmt - wRtnAmt ELSE @sLoopTargetPointAmtRemain END,
								sctmfis.wRtnAmt = CASE WHEN @sLoopTargetPointAmtRemain > Amount - TotSetAmt - wRtnAmt THEN  Amount - TotSetAmt - wRtnAmt ELSE @sLoopTargetPointAmtRemain END,
								sctmfis.wRtnAmt_Org = (CASE WHEN @sLoopTargetPointAmtRemain > Amount - TotSetAmt - wRtnAmt THEN  Amount - TotSetAmt - wRtnAmt ELSE @sLoopTargetPointAmtRemain END + wRtnAmt) * 1/sctmfis.FxRate
							FROM #sAdmissionIDFundInSource sctmfis
							WHERE wRollType = @sLoopRollType
								AND wRunID = @sSubLoopStart 
								AND TotSetAmt < Amount
								AND Amount - TotSetAmt - wRtnAmt > 0

							SET @sLoopTargetPointAmtRemain = @sLoopTargetPointAmtRemain - @sSubLoopPointAmt
							UPDATE srrtaas
							SET srrtaas.wPointTotAmount = srrtaas.wPointTotAmount + @sSubLoopPointAmt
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
			WHERE swtd.wPointAmount <> swtd.wPointTotAmount
		) > 0
		BEGIN
			SET @pErrCode = 004
			SET @pErrMsg = N'錢包餘額不足扣款'
			RETURN;
		END

		---
		--Round Actual Amount
		UPDATE saifis
		SET saifis.wRtnActualAmt = ROUND(saifis.wRtnAmt * @sCalRatio, 0)
		FROM #sAdmissionIDFundInSource saifis
		WHERE saifis.wRtnAmt > 0

		DECLARE @sFailCnt INT = 0
		;WITH cteRollTypeList AS (
			SELECT 
				saifis.wRollType, 
				SUM(saifis.wRtnActualAmt) AS wRtnActualAmt
			FROM #sAdmissionIDFundInSource saifis
			WHERE saifis.wRtnAmt > 0
			GROUP BY saifis.wRollType
		)
		SELECT @sFailCnt = COUNT(1)
		FROM cteRollTypeList crtl
		INNER JOIN @sReturnRollTypeAndAmountSeq srrtaas
			ON srrtaas.wRollType = crtl.wRollType
		WHERE srrtaas.wActualAmount <> crtl.wRtnActualAmt
		
		IF (@sFailCnt > 0)
		BEGIN
			SET @pErrCode = 004
			SET @pErrMsg = N'錢包餘額不足扣款'
			RETURN;
		END

		;WITH ctexml (xmlstr) AS (
			select  (SELECT * FROM ( 
			--UPDATE DATA
			SELECT 
				RowID = RowID
				,CompNo = CompNo
				,CageCodeIn = CageCodeIn
				,CrtTimestamp = CrtTimestamp
				,AgentCodeIn = AgentCodeIn
				,AdmissionID = AdmissionID
				,UUID = UUID
				,RecType = RecType
				,TranType = TranType
				,CurrCode = CurrCode
				,Amount = Amount  
				,TotSetAmt = TotSetAmt + wRtnAmt
				,ActualAmount = ActualAmount  
				,ActualTotSetAmt = ActualTotSetAmt + (wRtnActualAmt)
				,SourceType = SourceType
				,RecStatus = IIF(Amount = wRtnAmt, 'C', RecStatus)
				,Remark = Remark
				,CurrCode_Org = CurrCode_Org
				,FxRate = FxRate 
				,CompNo_Org = CompNo_Org
				,CageCodeIn_Org = CageCodeIn_Org
				,AgentCodeIn_Org = AgentCodeIn_Org
				,Amount_Org = Amount_Org
				,ActualAmount_Org = ActualAmount_Org  
				,RecordStage = 'U'
			FROM #sAdmissionIDFundInSource
			WHERE wRtnAmt > 0
			UNION ALL
			--NEW DATA
			SELECT 
				RowID = -1
				,CompNo = CompNo
				,CageCodeIn = CageCodeIn
				,CrtTimestamp = @sCurDateTime
				,AgentCodeIn = AgentCodeIn
				,AdmissionID = @pAdmissionID
				,UUID = @pUUID
				,RecType = RecType
				,TranType = 'CR'
				,CurrCode = CurrCode
				,Amount = wRtnAmt  
				,TotSetAmt = 0
				,ActualAmount = wRtnActualAmt
				,ActualTotSetAmt = 0
				,SourceType = SourceType
				,RecStatus = 'C'
				,Remark = ''
				,CurrCode_Org = CurrCode_Org
				,FxRate = FxRate 
				,CompNo_Org = CompNo_Org
				,CageCodeIn_Org = CageCodeIn_Org
				,AgentCodeIn_Org = AgentCodeIn_Org
				,Amount_Org = wRtnAmt_Org
				,ActualAmount_Org = wRtnAmt_Org * @sCalRatio
				,RecordStage = 'I'
			FROM #sAdmissionIDFundInSource
			WHERE wRtnAmt > 0
			UNION ALL
			--NEW WIN DATA - 贏錢儲新現金
			SELECT 
				RowID = -1
				,CompNo = CompNo
				,CageCodeIn = CageCodeIn
				,CrtTimestamp = @sCurDateTime
				,AgentCodeIn = AgentCodeIn
				,AdmissionID = @pAdmissionID
				,UUID = @pUUID
				,RecType = RecType
				,TranType = 'CR'
				,CurrCode = CurrCode
				,Amount = WinAmount  
				,TotSetAmt = 0
				,ActualAmount = WinAmount * @sCalRatio
				,ActualTotSetAmt = 0
				,SourceType = SourceType
				,RecStatus = 'C'
				,Remark = ''
				,CurrCode_Org = CurrCode
				,FxRate = 1 
				,CompNo_Org = CompNo
				,CageCodeIn_Org = CageCodeIn
				,AgentCodeIn_Org = AgentCodeIn
				,Amount_Org = WinAmount
				,ActualAmount_Org = WinAmount * @sCalRatio
				,RecordStage = 'I'
			FROM #sDataSet_SetWinAmount
			WHERE WinAmount > 0

			) AS a
			FOR XML RAW('Record'), TYPE)
			FOR XML PATH('DataSet') 
		)
		SELECT @sXMLStr_AdmissionIDFundInSource = ctexml.xmlstr FROM ctexml
		--SELECT @sXMLStr_AdmissionIDFundInSource

		;WITH ctexml (xmlstr) AS (
			select  (SELECT * FROM ( 
			--NEW DATA
			SELECT 
				RowID = -1
				,wCompNo = CompNo
				,wCageCodeIn = CageCodeIn
				,wCurDateTime = @sCurDateTime
				,wAgentCodeIn = AgentCodeIn
				,wBatchGuid = @pUUID
				,wGuid = ''
				,wRefRid = 0
				,wRefNo = ''
				,wType = RecType
				,wTranType = 'CS'
				,wCurrCode = CurrCode
				,wRatio = 0
				,wAmount = wRtnActualAmt  
				,wTotSetAmt = 0
				,wSourceType = SourceType
				,wStatus = 'O'
				,wRemark = ''
				,wCurrCode_Org = CurrCode_Org
				,wFxRate = FxRate 
				,wCompNo_Org = CompNo_Org
				,wCageCodeIn_Org = CageCodeIn_Org
				,wAgentCodeIn_Org = AgentCodeIn_Org
				,wAmount_Org = wRtnAmt_Org * @sCalRatio
				,wSettleRid = NULL
				,wTotSetAmt_Org = NULL
				,RecordStage = 'I'
			FROM #sAdmissionIDFundInSource
			WHERE wRtnAmt > 0
			UNION ALL
			SELECT 
				RowID = -1
				,wCompNo = CompNo
				,wCageCodeIn = CageCodeIn
				,wCurDateTime = @sCurDateTime
				,wAgentCodeIn = AgentCodeIn
				,wBatchGuid = @pUUID
				,wGuid = ''
				,wRefRid = 0
				,wRefNo = ''
				,wType = RecType
				,wTranType = 'CS'
				,wCurrCode = CurrCode
				,wRatio = 0
				,wAmount = WinAmount * @sCalRatio 
				,wTotSetAmt = 0
				,wSourceType = SourceType
				,wStatus = 'O'
				,wRemark = ''
				,wCurrCode_Org = CurrCode
				,wFxRate = 1 
				,wCompNo_Org = CompNo
				,wCageCodeIn_Org = CageCodeIn
				,wAgentCodeIn_Org = AgentCodeIn
				,wAmount_Org = WinAmount * @sCalRatio
				,wSettleRid = NULL
				,wTotSetAmt_Org = NULL
				,RecordStage = 'I'
			FROM #sDataSet_SetWinAmount
			WHERE WinAmount > 0
			) AS a
			FOR XML RAW('Record'), TYPE)
			FOR XML PATH('DataSet') 
		)
		SELECT @sXMLStr_ChipTranMTBFundInSource = ctexml.xmlstr FROM ctexml
		--SELECT @sXMLStr_ChipTranMTBFundInSource

		IF @sBeginTranCount = 0 
		BEGIN
	        BEGIN TRAN
	    END
			--Admission Source
			--SELECT * FROM SUNERP.dbo.AdmissionIDFundInSource aifis
			EXEC SUNERP.[spa].[SetAdmissionIDFundInSource] 
												@pXML = @sXMLStr_AdmissionIDFundInSource,                 -- xml
												@pMainCompNo = @pMainCompNo,             -- int
												@pNonceToken = '',            -- varchar(64)
												@pErrCode = @pErrCode OUTPUT, -- int
												@pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
												@pRtnTable = 'N'               -- char(1)

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
			
			----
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

		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
	END TRY
    BEGIN CATCH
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

	IF OBJECT_ID('tempdb..#sAdmissionIDFundInSource') IS NOT NULL
	DROP TABLE #sAdmissionIDFundInSource;
END






















GO
