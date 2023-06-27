SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[MTB_ActionTelebetFundOutProcess]
/*
	版面: API
*/
(
    @pAdmissionID						BIGINT,
	@pRefRID							BIGINT,
	@pTestMode							INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken						VARCHAR(64), 
    @pErrCode							INT = 0 OUTPUT,
    @pErrMsg							NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	--/*
	IF (SELECT COUNT(1)
		FROM dbo.TelebetTranDtl ttd
		WHERE ttd.AdmissionID = @pAdmissionID
			AND ttd.RefRID = @pRefRid
			AND ttd.ActionType = 'FUND_OUT_SUCCESS'
		) > 0
	BEGIN
		SET @pErrCode = 7001
		SET @pErrMsg = N'ERR_TRANSACTION_DONE_ALREADY'
		RETURN;
	END

	IF (SELECT ttd.SysStatus 
		FROM dbo.TelebetTran ttd
		WHERE ttd.AdmissionID = @pAdmissionID
		) = 'C'
	BEGIN
		SET @pErrCode = 7017
		SET @pErrMsg = N'ERR_TRANSACTION_EXIT_ALREADY'
		RETURN;
	END
	
	DECLARE @sTmpInsertTable TABLE (
		CompNo int,
		CageCodeIn varchar(14),
		CageDate date,
		CageShift char(1),
		AgentCodeIn varchar(14),
		StoreType varchar(20),
		CurrCode varchar(3),
		Amount numeric(18, 4),
		Remark nvarchar(1500)
	)

	--OP#20113 好E投錢包SMS  -> 電投戶口錢包 寫入Queue
	 DECLARE @sRtnWalletTran AS TABLE (
		RowID  BIGINT
	 );


	DECLARE 
		@sBeginTranCount INT = 0,
		@sRunIndex INT = 1,
		@sRunCnt INT = 0,
		@sUUID VARCHAR(30) = RollsMary.dbo.fnGetGuid(10,'TBO'),
		@sXMLStr NVARCHAR(MAX) = '',
		@sWinXMLStr NVARCHAR(MAX) = '',
		@sCapXMLStr NVARCHAR(MAX) = '',
		@sRatio NUMERIC(18,4) = 0,
		@sCalRatio NUMERIC(18,4) = 0,
		@sWithdrawal_CapitalAmt NUMERIC(18, 4),
		@sWithdrawal_WinAmt NUMERIC(18, 4),
		@sWithdrawal_CapitalTotAmt NUMERIC(18, 4),
		@sWithdrawal_CapitalAmtC NUMERIC(18, 4),
		@sWithdrawal_CapitalAmtS NUMERIC(18, 4),
		@sWithdrawal_CapitalAmtI NUMERIC(18, 4),
		@sWithdrawal_CapitalAmtCI NUMERIC(18, 4),
		@sWithdrawal_CapitalAmtMI NUMERIC(18, 4),

		@sAdmissionIDRemark NVARCHAR(30) = N' [入場編號:' + CAST(@pAdmissionID AS NVARCHAR(10)) + ']'

	SET @sBeginTranCount = @@trancount;
		
    SELECT @pErrCode = 0, @pErrMsg = '';
	--/*
	BEGIN TRY

		SELECT 
			@sRatio = tt.Ratio,
			@sCalRatio = (1 - (tt.Ratio/ 100))
		FROM dbo.TelebetTran tt
		WHERE tt.AdmissionID = @pAdmissionID	

		-------------------------------------------------------------------------------
		SELECT 
			@sWithdrawal_CapitalAmt = ttd.WithdrawalCapital,
			@sWithdrawal_WinAmt = ttd.WithdrawalWin,
			@sWithdrawal_CapitalTotAmt = ttd.TotAmount,
			@sWithdrawal_CapitalAmtC = ttd.TotAmountC,
			@sWithdrawal_CapitalAmtS = ttd.TotAmountS,
			@sWithdrawal_CapitalAmtI = ttd.TotAmountI,
			@sWithdrawal_CapitalAmtCI = ttd.TotAmountCI,
			@sWithdrawal_CapitalAmtMI = ttd.TotAmountMI
		FROM dbo.TelebetTranDtl ttd
		WHERE ttd.AdmissionID = @pAdmissionID
			AND ttd.ActionType = 'FUND_OUT_REQUEST'
			AND ttd.RefRID = @pRefRid

		SELECT ROW_NUMBER() OVER (ORDER BY ttd.CompNo) AS RunID,
			ttd.CompNo,
			ttd.CageCodeIn,
			ecs.wDate AS CageDate,
			ecs.wShift AS CageShift,
			tt.AgentCodeIn,
			tt.CurrCode,
			FLOOR(ttd.WithdrawalCapital) AS FundOutCapitalAmt, -- 提取本金
			FLOOR(ttd.WithdrawalWin) AS FundOutWinAmt -- 提取贏錢
		INTO #sTeleBetTranData 
		FROM dbo.TelebetTran tt
		INNER JOIN dbo.TelebetTranDtl ttd
			ON ttd.AdmissionID = tt.AdmissionID
		INNER JOIN RollsMary.dbo.eCompShift ecs
			ON ecs.wCompNo = ttd.CompNo
			AND ecs.wCageCodeIn = ttd.CageCodeIn
			AND ecs.wComplete = 0
		WHERE ttd.AdmissionID = @pAdmissionID
			AND ttd.ActionType = 'FUND_OUT_REQUEST'
			AND ttd.RefRID = @pRefRid

		IF	(SELECT COUNT(*) FROM #sTeleBetTranData md) > 0
		BEGIN
			SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData 
				
			WHILE @sRunIndex <= @sRunCnt 
			BEGIN
				DECLARE 
					@sFundOutCapitalAmt DECIMAL(18,4) = 0, @sFundOutWinAmt DECIMAL(18,4) = 0, @sRuniouIndex INT = 1

				SELECT @sFundOutCapitalAmt = FundOutCapitalAmt, @sFundOutWinAmt = FundOutWinAmt FROM #sTeleBetTranData WHERE RunID = @sRunIndex

				IF (@sFundOutCapitalAmt > 0)
				BEGIN
					--Insert Capital 
					INSERT INTO @sTmpInsertTable
					(
					    CompNo,
					    CageCodeIn,
					    CageDate,
					    CageShift,
					    AgentCodeIn,
					    StoreType,
					    CurrCode,
					    Amount,
					    Remark
					)
					SELECT 
                        CompNo,
                        CageCodeIn,
                        CageDate,
                        CageShift,
                        AgentCodeIn,
						'CAPITAL',
                        CurrCode,
                        FundOutCapitalAmt,
						@sAdmissionIDRemark 
					FROM #sTeleBetTranData WHERE RunID = @sRunIndex
				END
				
				IF (@sFundOutWinAmt > 0)
				BEGIN
					--Insert WinC 
					INSERT INTO @sTmpInsertTable
					(
					    CompNo,
					    CageCodeIn,
					    CageDate,
					    CageShift,
					    AgentCodeIn,
					    StoreType,
					    CurrCode,
					    Amount,
					    Remark
					)
					SELECT 
                        CompNo,
                        CageCodeIn,
                        CageDate,
                        CageShift,
                        AgentCodeIn,
						'WIN',
                        CurrCode,
                        FundOutWinAmt,
						@sAdmissionIDRemark 
					FROM #sTeleBetTranData WHERE RunID = @sRunIndex
				END

				SET @sRunIndex = @sRunIndex + 1;
			END

			BEGIN
				--Cal AdmissionIDFundInSource
				DECLARE
					@sRealAmountC			NUMERIC(18,4) = 0,
					@sRealAmountS			NUMERIC(18,4) = 0,
					@sRealAmountI			NUMERIC(18,4) = 0,
					@sRealAmountCI			NUMERIC(18,4) = 0,
					@sRealAmountMI			NUMERIC(18,4) = 0,
					@sRealAmountDiff		NUMERIC(18,4) = 0,

					@sPointAmountC			NUMERIC(18,4) = 0,
					@sPointAmountS			NUMERIC(18,4) = 0,
					@sPointAmountI			NUMERIC(18,4) = 0,
					@sPointAmountCI			NUMERIC(18,4) = 0,
					@sPointAmountMI			NUMERIC(18,4) = 0,
					@sPointAmountDiff		NUMERIC(18,4) = 0

				SELECT
					@sPointAmountC  = ROUND(@sWithdrawal_CapitalAmt * @sWithdrawal_CapitalAmtC / @sWithdrawal_CapitalTotAmt, 0),
					@sPointAmountS  = ROUND(@sWithdrawal_CapitalAmt * @sWithdrawal_CapitalAmtS / @sWithdrawal_CapitalTotAmt, 0),
					@sPointAmountI  = ROUND(@sWithdrawal_CapitalAmt * @sWithdrawal_CapitalAmtI / @sWithdrawal_CapitalTotAmt, 0),
					@sPointAmountCI = ROUND(@sWithdrawal_CapitalAmt * @sWithdrawal_CapitalAmtCI / @sWithdrawal_CapitalTotAmt, 0),
					@sPointAmountMI = ROUND(@sWithdrawal_CapitalAmt * @sWithdrawal_CapitalAmtMI / @sWithdrawal_CapitalTotAmt, 0)

				SET @sPointAmountDiff = @sWithdrawal_CapitalAmt - (@sPointAmountC + @sPointAmountS + @sPointAmountI + @sPointAmountCI + @sPointAmountMI);
				--處理小數點
				IF (@sPointAmountDiff <> 0)
				BEGIN
					IF (@sPointAmountC > 0) SET @sPointAmountC = @sPointAmountC + @sPointAmountDiff;
					ELSE IF (@sPointAmountS > 0) SET @sPointAmountS = @sPointAmountS + @sPointAmountDiff;
					ELSE IF (@sPointAmountMI > 0) SET @sPointAmountMI = @sPointAmountMI + @sPointAmountDiff;
					ELSE IF (@sPointAmountI > 0) SET @sPointAmountI = @sPointAmountI + @sPointAmountDiff;
					ELSE IF (@sPointAmountCI > 0) SET @sPointAmountCI = @sPointAmountCI + @sPointAmountDiff;
				END

				--SELECT @sPointAmountC, @sPointAmountS, @sPointAmountI, @sPointAmountCI, @sPointAmountMI
				IF (@sPointAmountC < 0 OR @sPointAmountS < 0 OR @sPointAmountI < 0 OR @sPointAmountCI < 0 OR @sPointAmountMI < 0)
				BEGIN
					SET @pErrCode = 999
					SET @pErrMsg = 'System Error'
					RETURN;
				END

				IF (@sWithdrawal_CapitalAmt != (@sPointAmountC+@sPointAmountS+@sPointAmountI+@sPointAmountCI+@sPointAmountMI))
				BEGIN
					SET @pErrCode = 7008
					SET @pErrMsg = N'ERR_AMOUNT_RATIO_NOT_MATCH'
					RETURN;
				END

				------------
				--Process Real amount without decimal point
				DECLARE 
					@sRealAmountCapital NUMERIC(18, 4) = 0,
					@sRealAmountWin NUMERIC(18, 4) = 0

				SET @sRealAmountCapital = FLOOR(@sWithdrawal_CapitalAmt * @sCalRatio)
				SET @sRealAmountWin = FLOOR(@sWithdrawal_WinAmt * @sCalRatio)

				SELECT
					@sRealAmountC  = ROUND(@sPointAmountC  * @sCalRatio, 0),
					@sRealAmountS  = ROUND(@sPointAmountS  * @sCalRatio, 0),
					@sRealAmountI  = ROUND(@sPointAmountI  * @sCalRatio, 0),
					@sRealAmountCI = ROUND(@sPointAmountCI * @sCalRatio, 0),
					@sRealAmountMI = ROUND(@sPointAmountMI * @sCalRatio, 0)

				SET @sRealAmountDiff = @sRealAmountCapital - (@sRealAmountC + @sRealAmountS + @sRealAmountI + @sRealAmountCI + @sRealAmountMI);
				--處理小數點
				IF (@sRealAmountDiff != 0)
				BEGIN
					IF (@sRealAmountC > 0) SET @sRealAmountC = @sRealAmountC + @sRealAmountDiff;
					ELSE IF (@sRealAmountS > 0) SET @sRealAmountS = @sRealAmountS + @sRealAmountDiff;
					ELSE IF (@sRealAmountMI > 0) SET @sRealAmountMI = @sRealAmountMI + @sRealAmountDiff;
					ELSE IF (@sRealAmountI > 0) SET @sRealAmountI = @sRealAmountI + @sRealAmountDiff;
					ELSE IF (@sRealAmountCI > 0) SET @sRealAmountCI = @sRealAmountCI + @sRealAmountDiff;
				END
			END

			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END
			-----
			-- Insert WalletTran
			SET @sXMLStr = '';
					
			SELECT @sXMLStr = (
						SELECT 
							0 AS RowID,
							s.CompNo AS CompNo,
							s.CageCodeIn AS CageCodeIn,
							s.CageDate AS CageDate,
							s.CageShift AS CageShift,
							ps.PitDate,
							dbo.fnUTC8Now() AS CrtTimestamp,
							s.AgentCodeIn,
							'CS' AS TranType, 
							'FUND_OUT_SETTLE' AS ActionType,
							s.StoreType AS StoreType,
							'' AS CapitalType,
							s.CurrCode AS CurrCode,
							0 AS Ratio,
							(IIF(s.StoreType='CAPITAL', @sRealAmountC ,@sRealAmountWin)
							+IIF(s.StoreType='CAPITAL', @sRealAmountS ,0)
							+IIF(s.StoreType='CAPITAL', @sRealAmountI ,0)
							+IIF(s.StoreType='CAPITAL', @sRealAmountCI,0)
							+IIF(s.StoreType='CAPITAL', @sRealAmountMI,0)) AS Amount,
							IIF(s.StoreType='CAPITAL', @sRealAmountC ,@sRealAmountWin) AS AmountC,
							IIF(s.StoreType='CAPITAL', @sRealAmountS ,0) AS AmountS,
							IIF(s.StoreType='CAPITAL', @sRealAmountI ,0) AS AmountI,
							IIF(s.StoreType='CAPITAL', @sRealAmountCI,0) AS AmountCI,
							IIF(s.StoreType='CAPITAL', @sRealAmountMI,0) AS AmountMI,
							'C' AS SysStatus,
							s.Remark AS Remark,
							@sUUID AS UUID,
							'' AS UUIDChipB,
							'' AS UUIDMarker,
							1000000000 AS UpdBy,
							1000000000 AS AuthBy,
							'I' AS RecordState
						FROM @sTmpInsertTable s
						LEFT JOIN dbo.PitShift ps  --2019-02-01 SCM V3 (OP#23489, [SCM V3] 報表) -> 加多一個Column系TelebetWalletTran入面，想加一個叫場面日期PitDate（根據PitShift入場）
							ON ps.CompNo = s.CompNo
							AND ps.CageCodeIn = s.CageCodeIn
							AND ps.EndDT = '2099-12-31 00:00:00'
						FOR XML RAW('Record'),
							ROOT('DataSet')
						);

				--SELECT @sXMLStr
		    INSERT INTO @sRtnWalletTran ( RowID )	
			EXEC spa.SetTelebetWalletTran @pXML = @sXMLStr,                 -- xml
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
						SELECT 
							CompNo = ttd.CompNo,
							CageCodeIn = ttd.CageCodeIn,
							CurrCode = tt.CurrCode,
							WinAmount = ttd.WithdrawalWin
						FROM dbo.TelebetTranDtl ttd
						INNER JOIN dbo.TelebetTran tt
							ON tt.AdmissionID = ttd.AdmissionID
						WHERE ttd.AdmissionID = @pAdmissionID
							AND ttd.ActionType = 'FUND_OUT_REQUEST'
							AND ttd.RefRID = @pRefRid
							AND ttd.WithdrawalWin > 0
						FOR XML RAW('Record'),
							ROOT('DataSet')
						);

			SET @sCapXMLStr = '';
					
			SELECT @sCapXMLStr = (
						SELECT 
						@sRealAmountC AS RealAmountC  ,
						@sRealAmountS  AS RealAmountS 	,
						@sRealAmountI  AS RealAmountI 	,
						@sRealAmountCI AS RealAmountCI ,
						@sRealAmountMI AS RealAmountMI ,
						@sPointAmountC AS PointAmountC ,
						@sPointAmountS AS PointAmountS ,
						@sPointAmountI AS PointAmountI ,
						@sPointAmountCI AS PointAmountCI,
						@sPointAmountMI AS PointAmountMI

						FOR XML RAW('Record'),
							ROOT('DataSet')
						);

			--SELECT @sWinXMLStr
			EXEC [spa].[SetProcessAdmissionToWalletSourceDtl] @pAdmissionID = @pAdmissionID,            -- bigint
			                                                  @pUUID = @sUUID,                  -- varchar(30)
			                                                  @pWin_XML = @sWinXMLStr,             -- xml
			                                                  @pCap_XML = @sCapXMLStr,          -- xml
			                                                  @pMainCompNo = 34,             -- int
			                                                  @pTestMode = 0,               -- int
			                                                  @pNonceToken = '',            -- varchar(64)
			                                                  @pErrCode = @pErrCode OUTPUT, -- int
			                                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
			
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

			EXEC spa.SetProcessTelebetTran @pMainCompNo = 34,                                 -- int
			                               @pActionType = 'FUND_OUT_SUCCESS',                 -- varchar(30)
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
					'MTB_TELB_WALLET_CUST_FUND_OUT'	AS SMSType,
					@sRowID							AS ReferRID,
					ISNULL(@sUUID,'')				AS UUID,
					@sJsonSMSQueRequest				AS JsonRequest,
					''								AS JsonContent,
					'O'								AS RecStatus,
					GETDATE()						AS CrtDT,
					1000000000						AS CrtBy,
					GETDATE()						AS UpdDT,
					1000000000						AS UpdBy,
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

			IF @sBeginTranCount = 0 AND @@trancount > 0 
			BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END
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
  		EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
	--*/
END













GO
