SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessWalletToAdmissionSourceDtl]
/*
	版面: V2 Assign Point
*/
(
	@pAdmissionID			BIGINT,
	@pAgentCodeIn			VARCHAR(14),
	@pCurrCode	 			VARCHAR(3),
	@pUUID					VARCHAR(30),
	@pXML					XML,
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
	
	DECLARE @sWalletAndAdmissionData TABLE (
		Ratio			NUMERIC(18,4),

		PointAmtCash	NUMERIC(18,4),
		PointAmtMarker	NUMERIC(18,4),
		PointAmtC		NUMERIC(18,4),
		PointAmtS		NUMERIC(18,4),
		PointAmtI		NUMERIC(18,4),
		PointAmtCI		NUMERIC(18,4),
		PointAmtMI		NUMERIC(18,4),

		RealAmtCash		NUMERIC(18,4),
		RealAmtMarker	NUMERIC(18,4),
		RealAmtC		NUMERIC(18,4),
		RealAmtS		NUMERIC(18,4),
		RealAmtI		NUMERIC(18,4),
		RealAmtCI		NUMERIC(18,4),
		RealAmtMI		NUMERIC(18,4)
	)
	
	INSERT INTO @sWalletAndAdmissionData
	(
	    Ratio,
	    PointAmtCash,
	    PointAmtMarker,
	    PointAmtC ,
	    PointAmtS ,
	    PointAmtI ,
	    PointAmtCI,
	    PointAmtMI,
	    RealAmtCash,
	    RealAmtMarker,
	    RealAmtC ,
	    RealAmtS ,
	    RealAmtI ,
	    RealAmtCI,
	    RealAmtMI
	)
	SELECT
		Ratio = T.tmp.value('@Ratio', 'NUMERIC(18,4)'),
		PointAmtCash = T.tmp.value('@PointAmtCash', 'NUMERIC(18,4)'),
		PointAmtMarker = T.tmp.value('@PointAmtMarker', 'NUMERIC(18,4)'),
		PointAmtC = T.tmp.value('@PointAmtC', 'NUMERIC(18,4)'),
		PointAmtS = T.tmp.value('@PointAmtS', 'NUMERIC(18,4)'),
		PointAmtI = T.tmp.value('@PointAmtI', 'NUMERIC(18,4)'),
		PointAmtCI = T.tmp.value('@PointAmtCI', 'NUMERIC(18,4)'),
		PointAmtMI = T.tmp.value('@PointAmtMI', 'NUMERIC(18,4)'),
		RealAmtCash = T.tmp.value('@RealAmtMarker', 'NUMERIC(18,4)'),
		RealAmtMarker = T.tmp.value('@RealAmtMarker', 'NUMERIC(18,4)'),
		RealAmtC = T.tmp.value('@RealAmtC', 'NUMERIC(18,4)'),
		RealAmtS = T.tmp.value('@RealAmtS', 'NUMERIC(18,4)'),
		RealAmtI = T.tmp.value('@RealAmtI', 'NUMERIC(18,4)'),
		RealAmtCI = T.tmp.value('@RealAmtCI', 'NUMERIC(18,4)'),
		RealAmtMI = T.tmp.value('@RealAmtMI', 'NUMERIC(18,4)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)

	DECLARE
		@sBeginTranCount		INT = 0
		
	DECLARE 
		@sCurDateTime								DATETIME2 = dbo.fnUTC8Now()
		,@sXMLStr_ChipTranMTBFundInSource			NVARCHAR(MAX)			--ChipTranMTBFundInSource XML
		,@sXMLStr_AdmissionIDFundInSource			NVARCHAR(MAX)			--AdmissionIDFundInSource XML

	DECLARE
		@sRatio					NUMERIC(18,4) = 0,
		@sCalRatio				NUMERIC(18,4) = 0,
		@sRealAmountCash		NUMERIC(18,4) = 0,
		@sRealAmountMarker		NUMERIC(18,4) = 0,
		@sRealAmountC			NUMERIC(18,4) = 0,
		@sRealAmountS			NUMERIC(18,4) = 0,
		@sRealAmountI			NUMERIC(18,4) = 0,
		@sRealAmountCI			NUMERIC(18,4) = 0,
		@sRealAmountMI			NUMERIC(18,4) = 0,
		
		@sPointAmountCash		NUMERIC(18,4) = 0,
		@sPointAmountMarker		NUMERIC(18,4) = 0,
		@sPointAmountC			NUMERIC(18,4) = 0,
		@sPointAmountS			NUMERIC(18,4) = 0,
		@sPointAmountI			NUMERIC(18,4) = 0,
		@sPointAmountCI			NUMERIC(18,4) = 0,
		@sPointAmountMI			NUMERIC(18,4) = 0

	SET @sBeginTranCount = @@trancount;
	/* 
		Checking
		1. Check customer does not exist
		2. Check AdmissionID does not exist
	*/
	
	BEGIN TRY
	
		SELECT TOP 1
			   @sRatio = swaad.Ratio,
			   @sRealAmountCash	= swaad.RealAmtCash,
			   @sRealAmountMarker = swaad.RealAmtMarker,
			   @sRealAmountC = swaad.RealAmtC,
			   @sRealAmountS = swaad.RealAmtS,
			   @sRealAmountI = swaad.RealAmtI,
			   @sRealAmountCI = swaad.RealAmtCI,
			   @sRealAmountMI = swaad.RealAmtMI,
			   @sPointAmountCash = swaad.PointAmtCash,
			   @sPointAmountMarker = swaad.PointAmtMarker,
			   @sPointAmountC = swaad.PointAmtC,
			   @sPointAmountS = swaad.PointAmtS,
			   @sPointAmountI = swaad.PointAmtI,
			   @sPointAmountCI = swaad.PointAmtCI,
			   @sPointAmountMI = swaad.PointAmtMI 
		FROM @sWalletAndAdmissionData swaad

		SET @sCalRatio = (1 - (@sRatio/100))
		BEGIN
			DECLARE @sReturnSourceSeq TABLE (
				wSeqNo INT,
				wType VARCHAR(20),
				wSourceType VARCHAR(10)
			)
			---
			-- CHIP STORETYPE SEQ	
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (11, 'ECHIP_B', 'STORE_C')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (12, 'ECHIP_B', 'STORE_CC')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (13, 'ECHIP_B', 'STORE_CH')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (14, 'ECHIP_B', 'WIN_R')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (15, 'ECHIP_B', 'WIN_C')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (16, 'ECHIP_B', 'WIN')

			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (17, 'ECHIP_B', 'STORE_C_N')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (18, 'ECHIP_B', 'STORE_CC_N')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (19, 'ECHIP_B', 'STORE_CH_N')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (20, 'ECHIP_B', 'WIN_R_N')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (21, 'ECHIP_B', 'WIN_C_N')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (22, 'ECHIP_B', 'WIN_N')

			---
			-- WIN SEQ		
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (30, 'WIN_C', 'WIN_N')
			---
			-- MARKER 跟Ratio
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (40, 'EIOU'		,'CAPITAL')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (40, 'MARKER_CHIP','CAPITAL')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (41, 'EIOU'		,'MTHINT')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (41, 'MARKER_CHIP','MTHINT')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (42, 'EIOU'		,'CAPITAL_M')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (42, 'MARKER_CHIP','CAPITAL_M')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (43, 'EIOU'		,'MTHINT_M')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (43, 'MARKER_CHIP','MTHINT_M')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (44, 'EIOU'		,'HOLD_COMM')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (44, 'MARKER_CHIP','HOLD_COMM')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (45, 'EIOU'		,'MASTER')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (45, 'MARKER_CHIP','MASTER')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (46, 'EIOU'		,'CREDIT')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (46, 'MARKER_CHIP','CREDIT')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (47, 'EIOU'		,'IOU')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (47, 'MARKER_CHIP','IOU')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (48, 'EIOU'		,'CIO')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wType, wSourceType) VALUES (48, 'MARKER_CHIP','CIO')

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
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('C' , @sRealAmountC, 0)
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('S' , @sRealAmountS, 0)
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('I' , @sRealAmountI, 0)
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('CI', @sRealAmountCI, 0)
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('MI', @sRealAmountMI, 0)

		END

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
		SELECT ROW_NUMBER() OVER(PARTITION BY CASE WHEN (ectmfis.wType IN ('ECHIP_B', 'WIN_C')) THEN 'C'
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
			   CASE WHEN (ectmfis.wType IN ('ECHIP_B', 'WIN_C')) THEN 'C'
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
			AND ectmfis.wAgentCodeIn = @pAgentCodeIn
			AND ectmfis.wCurrCode = @pCurrCode
			AND ectmfis.wRatio = 0

		-- Start Calculate 
		DECLARE @sLoopTargetAmtRemain NUMERIC(18,4) = 0,
				@sLoopRollType varchar(5)

		DECLARE @sLoopStart INT,
				@sLoopCount INT

		DECLARE @sSubLoopStart INT,
				@sSubLoopCount INT,
				@sSubLoopAmt NUMERIC(18,4) = 0

		--SELECT * FROM #sChipTranMTBFundInSource
		--SELECT * FROM @sReturnRollTypeAndAmountSeq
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

		--SELECT * FROM @sReturnRollTypeAndAmountSeq
			
		IF (SELECT COUNT(1) 
			FROM @sReturnRollTypeAndAmountSeq swtd 
			WHERE swtd.wAmount <> swtd.wTotAmount
		) > 0
		BEGIN
			SET @pErrCode = 004
			SET @pErrMsg = N'錢包餘額不足'
			RETURN;
		END

		IF (SELECT SUM(wRtnAmt) 
			FROM #sChipTranMTBFundInSource
			WHERE wRtnAmt > 0) / @sCalRatio != (@sPointAmountCash + @sPointAmountMarker)
		BEGIN
			SET @pErrCode = 005
			SET @pErrMsg = N'點數不正確'
			RETURN;
		END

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
				wTotSetAmt + wRtnAmt AS wTotSetAmt,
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
				,wCurDateTime = @sCurDateTime
				,wAgentCodeIn = wAgentCodeIn
				,wBatchGuid = @pUUID
				,wGuid = ''
				,wRefRid = 0
				,wRefNo = ''
				,wType = wType
				,wTranType = 'CR'
				,wCurrCode = wCurrCode
				,wRatio = 0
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
		--SELECT @sXMLStr_ChipTranMTBFundInSource

		;WITH ctexml (xmlstr) AS (
			select  (SELECT * FROM ( 
			--NEW DATA
			SELECT 
				RowID = -1
				,CompNo = wCompNo
				,CageCodeIn = wCageCodeIn
				,CrtTimestamp = @sCurDateTime
				,AgentCodeIn = wAgentCodeIn
				,AdmissionID = @pAdmissionID
				,UUID = @pUUID
				,RecType = wType
				,TranType = 'CS'
				,CurrCode = wCurrCode
				,Amount = wRtnAmt / @sCalRatio --點數金額
				,TotSetAmt = 0
				,ActualAmount = wRtnAmt --點數實際金額
				,ActualTotSetAmt = 0
				,SourceType = wSourceType
				,RecStatus = 'O'
				,Remark = ''
				,CurrCode_Org = wCurrCode_Org
				,FxRate = wFxRate 
				,CompNo_Org = wCompNo_Org
				,CageCodeIn_Org = wCageCodeIn_Org
				,AgentCodeIn_Org = wAgentCodeIn_Org
				,Amount_Org = wRtnAmt_Org / @sCalRatio --點數金額
				,ActualAmount_Org = wRtnAmt_Org --點數實際金額
				,RecordStage = 'I'
			FROM #sChipTranMTBFundInSource
			WHERE wRtnAmt > 0
			) AS a
			FOR XML RAW('Record'), TYPE)
			FOR XML PATH('DataSet') 
		)
		SELECT @sXMLStr_AdmissionIDFundInSource = ctexml.xmlstr FROM ctexml
		--SELECT @sXMLStr_AdmissionIDFundInSource

		IF @sBeginTranCount = 0 
		BEGIN
	        BEGIN TRAN
	    END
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
			--SELECT @pErrCode, @pErrMsg
			--SELECT * FROM dbo.eChipTranMTBFundInSource ectmfis
	
			----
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
			--SELECT @pErrCode, @pErrMsg
			--SELECT * FROM SUNERP.dbo.AdmissionIDFundInSource aifis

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

	IF OBJECT_ID('tempdb..#sChipTranMTBFundInSource') IS NOT NULL
	DROP TABLE #sChipTranMTBFundInSource;
END
















GO
