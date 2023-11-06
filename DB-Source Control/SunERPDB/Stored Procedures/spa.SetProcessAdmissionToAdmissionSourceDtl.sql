SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessAdmissionToAdmissionSourceDtl]
/*
	版面: EASYBET_FUND_IN
*/
(
	@pAdmissionID_Fm		BIGINT,
	@pAdmissionID_To		BIGINT,
	@pUUID					VARCHAR(30),
    @pWin_XML				XML,
	@pCapAmountC			NUMERIC(18, 4),
	@pCapAmountS			NUMERIC(18, 4),
	@pCapAmountI			NUMERIC(18, 4),
	@pCapAmountCI			NUMERIC(18, 4),
	@pCapAmountMI			NUMERIC(18, 4),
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
		,@sAgentCodeIn								VARCHAR(14)
		,@sRatio									NUMERIC(18,4) = 0
		,@sRatio_Capital							NUMERIC(18,4) = 0
		,@sCurDateTime								DATETIME2 = dbo.fnUTC8Now()
		,@sXMLStr_AdmissionIDFundInSource			NVARCHAR(MAX)			--AdmissionIDFundInSource XML

	SET @sBeginTranCount = @@trancount;
	/* 
		Checking
		1. Check customer does not exist
		2. Check AdmissionID does not exist
	*/

	SELECT 
		@sAgentCodeIn = tt.AgentCodeIn,
		@sRatio = tt.Ratio,
		@sRatio_Capital = (1 - (tt.Ratio/ 100))
	FROM dbo.TelebetTran tt
	WHERE tt.AdmissionID = @pAdmissionID_Fm
	
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pWin_XML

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

		--SELECT * FROM #sDataSet_SetWinAmount sdsswa
		--RETURN;
		BEGIN
			DECLARE @sReturnSourceSeq TABLE (
				wSeqNo INT,
				wSourceType VARCHAR(10)
			)
			-- CHIP STORETYPE SEQ, 同存入入場編號相反
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (11,'WIN_N')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (12,'WIN_C_N')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (13,'WIN_R_N')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (14,'STORE_CH_N')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (15,'STORE_CC_N')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (16,'STORE_C_N')

			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (17,'WIN')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (18,'WIN_C')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (19,'WIN_R')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (20,'STORE_CH')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (21,'STORE_CC')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (22,'STORE_C')
			---
			-- MARKER 跟Ratio, Marker 返回轉成MARKER_CHIP
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (30,'CAPITAL')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (30,'CAPITAL_M')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (30,'MTHINT_M')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (30,'MASTER')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (30,'CREDIT')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (30,'HOLD_COMM')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (30,'IOU')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (30,'CIO')
			INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (30,'MTHINT')

			--SELECT * FROM @sReturnSourceSeq
		END
		-- 扣入場編號 類型及金額
		BEGIN
			DECLARE @sReturnRollTypeAndAmountSeq TABLE (
				wRunID INT IDENTITY(1,1),
				wRollType VARCHAR(5),
				wAmount NUMERIC(18,4),
				wTotAmount NUMERIC(18,4)
			)
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('C' , @pCapAmountC , 0)
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('S' , @pCapAmountS , 0)
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('I' , @pCapAmountI , 0)
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('CI', @pCapAmountCI, 0)
			INSERT INTO @sReturnRollTypeAndAmountSeq (wRollType, wAmount, wTotAmount) VALUES ('MI', @pCapAmountMI, 0)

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
			   CASE WHEN (aifis.RecType IN ('ECHIP_B', 'WIN_C')) THEN 'C'
					WHEN (aifis.RecType IN ('EIOU','MARKER_CHIP') AND aifis.SourceType IN ('CAPITAL','CAPITAL_M','MTHINT_M','MASTER','CREDIT','HOLD_COMM')) THEN 'S'
 					WHEN (aifis.RecType IN ('EIOU','MARKER_CHIP') AND aifis.SourceType = 'IOU') THEN 'I'
					WHEN (aifis.RecType IN ('EIOU','MARKER_CHIP') AND aifis.SourceType IN ('CIO','HOLD_MAXIOU','POKER')) THEN 'CI'
					WHEN (aifis.RecType IN ('EIOU','MARKER_CHIP') AND aifis.SourceType = 'MTHINT') THEN 'MI'
			   END
		FROM dbo.AdmissionIDFundInSource aifis
		INNER JOIN @sReturnSourceSeq rs
			ON rs.wSourceType = aifis.SourceType
		WHERE aifis.AdmissionID = @pAdmissionID_Fm
			AND aifis.RecStatus = 'O'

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
					SELECT @sSubLoopCount = COUNT(*) FROM #sAdmissionIDFundInSource WHERE wRollType = @sLoopRollType

					WHILE (@sSubLoopStart <= @sSubLoopCount AND @sLoopTargetAmtRemain > 0)
					BEGIN
						IF (SELECT COUNT(1) 
							FROM #sAdmissionIDFundInSource 
							WHERE wRollType = @sLoopRollType
								AND wRunID = @sSubLoopStart 
								AND TotSetAmt < Amount 
								AND Amount - TotSetAmt - wRtnAmt > 0 
						) > 0
						BEGIN
							SET @sSubLoopAmt = 0

							UPDATE sctmfis
							SET @sSubLoopAmt = CASE WHEN @sLoopTargetAmtRemain > Amount - TotSetAmt - wRtnAmt THEN  Amount - TotSetAmt - wRtnAmt ELSE @sLoopTargetAmtRemain END,
								sctmfis.wRtnAmt = CASE WHEN @sLoopTargetAmtRemain > Amount - TotSetAmt - wRtnAmt THEN  Amount - TotSetAmt - wRtnAmt ELSE @sLoopTargetAmtRemain END,
								sctmfis.wRtnAmt_Org = (CASE WHEN @sLoopTargetAmtRemain > Amount - TotSetAmt - wRtnAmt THEN  Amount - TotSetAmt - wRtnAmt ELSE @sLoopTargetAmtRemain END + wRtnAmt) * 1/sctmfis.FxRate
							FROM #sAdmissionIDFundInSource sctmfis
							WHERE wRollType = @sLoopRollType
								AND wRunID = @sSubLoopStart 
								AND TotSetAmt < Amount
								AND Amount - TotSetAmt - wRtnAmt > 0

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
				,TotSetAmt = (TotSetAmt + wRtnAmt)
				,ActualAmount = ActualAmount
				,ActualTotSetAmt = ActualTotSetAmt + (wRtnAmt * @sRatio_Capital)
				,SourceType = SourceType
				,RecStatus = IIF(Amount = (TotSetAmt + wRtnAmt), 'C', RecStatus)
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
				,AdmissionID = @pAdmissionID_Fm
				,UUID = @pUUID
				,RecType = RecType
				,TranType = 'CR'
				,CurrCode = CurrCode
				,Amount = wRtnAmt  
				,TotSetAmt = 0
				,ActualAmount = wRtnAmt * @sRatio_Capital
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
				,ActualAmount_Org = wRtnAmt_Org * @sRatio_Capital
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
				,AdmissionID = @pAdmissionID_Fm
				,UUID = @pUUID
				,RecType = RecType
				,TranType = 'CR'
				,CurrCode = CurrCode
				,Amount = WinAmount  
				,TotSetAmt = 0
				,ActualAmount = WinAmount * @sRatio_Capital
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
				,ActualAmount_Org = WinAmount * @sRatio_Capital
				,RecordStage = 'I'
			FROM #sDataSet_SetWinAmount
			WHERE WinAmount > 0
			UNION ALL
			-----------------------------------------------------
			-- To admissionID NEW DATA
			SELECT 
				RowID = -1
				,CompNo = CompNo
				,CageCodeIn = CageCodeIn
				,CrtTimestamp = @sCurDateTime
				,AgentCodeIn = AgentCodeIn
				,AdmissionID = @pAdmissionID_To
				,UUID = @pUUID
				,RecType = RecType
				,TranType = 'CS'
				,CurrCode = CurrCode
				,Amount = wRtnAmt  
				,TotSetAmt = 0
				,ActualAmount = wRtnAmt * @sRatio_Capital
				,ActualTotSetAmt = 0
				,SourceType = SourceType
				,RecStatus = 'O'
				,Remark = ''
				,CurrCode_Org = CurrCode_Org
				,FxRate = FxRate 
				,CompNo_Org = CompNo_Org
				,CageCodeIn_Org = CageCodeIn_Org
				,AgentCodeIn_Org = AgentCodeIn_Org
				,Amount_Org = wRtnAmt_Org
				,ActualAmount_Org = wRtnAmt_Org * @sRatio_Capital
				,RecordStage = 'I'
			FROM #sAdmissionIDFundInSource
			WHERE wRtnAmt > 0
			UNION ALL
			--To admissionID NEW WIN DATA - 贏錢儲新現金
			SELECT 
				RowID = -1
				,CompNo = CompNo
				,CageCodeIn = CageCodeIn
				,CrtTimestamp = @sCurDateTime
				,AgentCodeIn = AgentCodeIn
				,AdmissionID = @pAdmissionID_To
				,UUID = @pUUID
				,RecType = RecType
				,TranType = 'CS'
				,CurrCode = CurrCode
				,Amount = WinAmount  
				,TotSetAmt = 0
				,ActualAmount = WinAmount * @sRatio_Capital
				,ActualTotSetAmt = 0
				,SourceType = SourceType
				,RecStatus = 'O'
				,Remark = ''
				,CurrCode_Org = CurrCode
				,FxRate = 1 
				,CompNo_Org = CompNo
				,CageCodeIn_Org = CageCodeIn
				,AgentCodeIn_Org = AgentCodeIn
				,Amount_Org = WinAmount
				,ActualAmount_Org = WinAmount * @sRatio_Capital
				,RecordStage = 'I'
			FROM #sDataSet_SetWinAmount
			WHERE WinAmount > 0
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
