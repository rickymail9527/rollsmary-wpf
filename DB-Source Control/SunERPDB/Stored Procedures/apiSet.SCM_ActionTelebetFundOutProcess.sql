SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_ActionTelebetFundOutProcess]
/*
	版面: API
	2019-07-18 新SCM系統不会再發給SUNCITY了
	2019-07-26 新SCM需要發給UE PEOPLE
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
		@sRatio NUMERIC(18,4) = 0,
		@sWithdrawal_CapitalAmt NUMERIC(18, 4),
		@sWithdrawal_WinAmt NUMERIC(18, 4),
		@sAdmissionIDRemark NVARCHAR(30) = N' [入場編號:' + CAST(@pAdmissionID AS NVARCHAR(10)) + ']'

	SET @sBeginTranCount = @@trancount;
		
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY

		SELECT 
			@sRatio = tt.Ratio
		FROM dbo.TelebetTran tt
		WHERE tt.AdmissionID = @pAdmissionID		

		SELECT 
			@sWithdrawal_CapitalAmt = SUM(ttd.WithdrawalCapital),
			@sWithdrawal_WinAmt = SUM(ttd.WithdrawalWin)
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

			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END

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
							@sRatio AS Ratio,
							s.Amount AS Amount,
							0 AS AmountC,
							0 AS AmountS,
							0 AS AmountI,
							0 AS AmountCI,
							0 AS AmountMI,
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

			--R#54743, OP#23490, [API+SP] 電投戶口至代理錢包,
			--寫入eQueProcs wProcsType = 'SCMV3_TELB_WALLET_CUST_FUND_OUT_SMS'
			SELECT  @sXMLStr = (
				  SELECT RowID 
					FROM @sRtnWalletTran
				FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC RollsMary.spa.SetQueProcs @pProcsType = 'SCMV3_TELB_WALLET_CUST_FUND_OUT_SMS',             -- varchar(50)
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

			EXEC RollsMary.spa.SetQueProcs @pProcsType = 'SCMV3_SUNPEOPLE_EASYBET_FUND_OUT_SMS',             -- varchar(50)
									@pSpParamXML = @sXMLStr,          -- xml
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

			EXEC spa.SetProcessTelebetTran @pMainCompNo = 10,                                 -- int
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
