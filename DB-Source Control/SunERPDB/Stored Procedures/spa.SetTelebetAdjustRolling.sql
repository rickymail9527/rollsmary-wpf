SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTelebetAdjustRolling] (
	/*
	版面：電投--> 電投調整

	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);

	EXEC spa.SetTelebetAdjustRolling 
			@pCompNo = 34,                  -- int
			@pCageCodeIn = '3400000001',              -- int
			@pAgentCodeIn = '1000010180',            -- varchar(14)
			@pDate = '2018-12-18',         -- date
			@pShift = '1',                  -- char(1)
			@pRollingAmt = 10000,           -- numeric(18, 4)
			@pAdmissionID = 48,             -- bigint
			@pChipCode = 'TB',              -- VARCHAR(10)
			@pMainCompNo = 10,             -- int
			@pTestMode = 0,               -- int
			@pNonceToken = '123',            -- varchar(64)
			@pReturnResultSet = 'Y',       -- char(1)
			@pErrCode = 0, -- int
			@pErrMsg = '',    -- nvarchar(200)
			@pYear = '2029',			
			@pMonth	 = '12'

	select @pErrCode, @pErrMsg
	*/
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14),
	@pAgentCodeIn		VARCHAR(14),
	@pDate				DATE,
	@pShift				CHAR(1),
	@pRollingAmt		NUMERIC(18,4),
	@pAdmissionID		BIGINT,
	@pChipCode          VARCHAR(10),  ----OP#24353,2019-03-11 chipcode由用戶選擇
    @pMainCompNo		INT,
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken		VARCHAR(64), 
	@pReturnResultSet	CHAR(1) = 'N',
	@pYear				VARCHAR(4) = '',			
	@pMonth				VARCHAR(2) = '',
	@pUpdBy				BIGINT = 1000000000,
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	DECLARE @sBeginTranCount INT = 0

	DECLARE @sRollTranRID BIGINT = 0
	DECLARE @sRollTranDtlRID BIGINT = 0
	DECLARE @sRollTranDtlRatioRID BIGINT = 0
	DECLARE @sCurrCode VARCHAR(3)
	DECLARE @sShowType VARCHAR(5) 
	DECLARE @sFxRate NUMERIC(12,6)
	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now()
	DECLARE @sChipCode VARCHAR(10)

	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn --默認 JJ3
	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)
	DECLARE @sCompNo INT = @pCompNo
	DECLARE @sCageCodeIn VARCHAR(14) = @pCageCodeIn
	DECLARE @sPeriodCodeIn VARCHAR(20)
	DECLARE @sDate DATE = @pDate
	DECLARE @sShift CHAR(1) = @pShift
	DECLARE @sRollingAmt NUMERIC(18, 4) = @pRollingAmt

	DECLARE @sUpdBy BIGINT = @pUpdBy


	----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
	---------end result set--------
	-------------------------------------------------------------------------------------------------------------------------

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	
	DECLARE @sResult AS TABLE (
		RowID BIGINT,
		Admission BIGINT,
		RollTranRid BIGINT
	)
	/* For DBML
	SELECT RowID,
           Admission,
           RollTranRid	
	FROM @sResult 
	RETURN;
	--*/
	BEGIN TRY	                
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		IF NOT EXISTS(SELECT 1 FROM dbo.TelebetTran tt WITH(NOLOCK) WHERE tt.AdmissionID = @pAdmissionID)
		BEGIN
			SET @pErrCode = 1001
			SET @pErrMsg = 'ERR_ADMISSIONID_NOT_EXISTS'
			RAISERROR(@pErrMsg,16,1)
		END

		-------------------------------------------------------------------------------------------------------------------------
		SELECT @sYear = msp.wYear, @sMonth = msp.wMonth, @sPeriodCodeIn = msp.wPeriodCodeIn
			FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
			WHERE msp.wCompNo = @pCompNo AND
					msp.wCageCodeIn = @pCageCodeIn AND
					(@pDate BETWEEN msp.wStartDate AND msp.wEndDate)

		-------------------------------------------------------------------------------------------------------------------------
		-- get user input (year & month)
		IF NULLIF(@pYear, '') IS NOT NULL
		BEGIN
			SET @sYear = @pYear; 
		END

		IF NULLIF(@pMonth, '') IS NOT NULL 
		BEGIN
			SET @sMonth = @pMonth;
		END

		-------------------------------------------------------------------------------------------------------------------------
		SET @sChipCode = @pChipCode;

		SELECT @sCurrCode = tt.CurrCode, 
			   @sShowType = IIF(tt.Ratio = 0, 'E', 'BE')
			--,@sChipCode = IIF(tt.TelbTranVer = 1,'TB','EB')  --OP#24353,2019-03-11 chipcode由用戶選擇
		FROM dbo.TelebetTran tt
		WHERE tt.AdmissionID = @pAdmissionID

		SET @sFxRate = isnull((SELECT TOP 1 wFxRate	FROM RollsMary.dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYear+@sMonth, '', '')), 0)

		IF NULLIF(@sCageCodeIn, '') IS NULL
		BEGIN
			SET @sCageCodeIn = CONCAT(CAST(@sCompNo AS VARCHAR(2)), '00000001')
		END;

		IF NULLIF(@sPeriodCodeIn, '') IS NULL
		BEGIN
			SET @sPeriodCodeIn = CONCAT(CAST(@sCompNo AS VARCHAR(2)), '_', @sYear, @sMonth, '_001')
		END;

		-------------------------------------------------------------------------------------------------------------------------

		--IF ISNULL(@sAgentCodeIn,'') = '' OR ISNULL(@sYear,'') = '' OR ISNULL(@sMonth,'') = '' OR 
		--   ISNULL(@pCompNo,0) = 0 OR ISNULL(@pCageCodeIn,'') = '' OR ISNULL(@sPeriodCodeIn,'') = '' OR 
		--   @sDate IS NULL OR ISNULL(@sShift,'') = '' OR ISNULL(@sRollingAmt,0) = 0 OR ISNULL(@pAdmissionID,0) = 0 OR
  --         ISNULL(@sCurrCode,'') = '' OR ISNULL(@sShowType,'') = ''
		--BEGIN
		--	SET @pErrCode = 1002
		--	SET @pErrMsg = 'ERR_PARAMETER_MISSING'
		--	RAISERROR(@pErrMsg,16,1)
		--END


		EXEC RollsMary.spa.GetRowID @pCompNo = @sCompNo,                    -- int
						  @pTableName = 'eRollTran',                -- varchar(50)
						  @pReturnRID = @sRollTranRID OUTPUT -- bigint

		EXEC RollsMary.spa.GetRowID @pCompNo = @sCompNo,                    -- int
						  @pTableName = 'eRollTranDtl',                -- varchar(50)
						  @pReturnRID = @sRollTranDtlRID OUTPUT -- bigint

		EXEC RollsMary.spa.GetRowID_Mut @pCompNo = @sCompNo,                     -- int
							  @pTableName = 'eRollTranDtlRatio',                 -- varchar(50)
							  @pRecNum = 5,                     -- bigint
							  @pReturnRID = @sRollTranDtlRatioRID OUTPUT -- bigint

		SET @sRollTranDtlRatioRID -= 4

		-- (Start) Insert Record to eRollTran
		INSERT INTO RollsMary.dbo.eRollTran
		(
			RowID,
			wCompNo,
			wCageCodeIn,
			wTranNo,
			wDate,
			wShift,
			wInDateTime,
			wOutDateTime,
			wCounter,
			wRollCount,
			wChipCode,
			wAgentCodeIn,
			wCurrCode,
			wCardCode,
			wRolling,
			wRollingKey,
			wCustWinLoss,
			wStatus,
			wStatus_Place,
			wStatus_SMS,
			wPeriodCodeIn,
			wUpdBy,
			wUpdDt,
			wAgentStaffName,
			wSettleInstantTranNo,
			wIsOperateTran,
			wIsGrpFirst,
			wIsCageFirst,
			wFxRate,
			wIsPotentialAgent,
			wPotentialFollowUpBy,
			wPotentialFollowUpDt,
			wTableType,
			wRefNoOperate,
			wRefNoForeign,
			wRefNoBPlay,
			wShowType,
			wTelbSessionID,
			wCustType,
			wPlayType,
			wIsSCGunner,
			wPointSettleType,
			wTableCheckOutAmt,
			wTips,
			wWinLoss,
			wGuid,
			wArchive,
			wIsSkipNation,
			wSettleCurrCode
		)
		VALUES (
			@sRollTranRID,
			@sCompNo,
			@sCageCodeIn,
			CAST(@sRollTranRID AS VARCHAR(14)),
			@sDate,
			@sShift,
			@sNow,
			@sNow,
			'1',
			'1',
			@sChipCode,
			@sAgentCodeIn,
			@sCurrCode,
			N'',
			@sRollingAmt,
			@sRollingAmt,
			0.0000,
			'C',
			'C',
			'C',
			@sPeriodCodeIn,
			@sUpdBy,
			@sNow,
			N'',
			NULL,
			'N',
			'N',
			'N',
			1.000000,
			'N',
			NULL,
			NULL,
			'',
			'',
			'',
			'',
			@sShowType,
			NULL,
			'N',
			'TEL',
			'Y',
			'',
			0.0000,
			0.0000,
			0.0000,
			'',
			'N',
			'N',
			@sCurrCode
			)
		-- (End) Insert Record to eRollTran

		-- (Start) Insert Record to eRollTranDtl
		INSERT INTO RollsMary.dbo.eRollTranDtl
		(
			RowID,
			wCompNo,
			wCageCodeIn,
			wTranNo,
			wSeqNo,
			wDate,
			wShift,
			wPeriodCodeIn,
			wRollDateTime,
			wCashType,
			wRolling,
			wDailyBal,
			wMthBal,
			wRemark,
			wSetType,
			wUpdBy,
			wUpdDt,
			wPrtPage,
			wPrtRow,
			wRollTranBal,
			wIOURefNo,
			wSettleInstantTranNo,
			wYear,
			wMonth,
			wAgentCodeIn,
			wCageDailyBal,
			wCageMthBal,
			wCurrCode,
			wFxRate,
			wIsMthInterestRoll,
			wIsLocalCapital,
			wAuthBy,
			wFxRateChip,
			wRollingHKD,
			wTelbSessionID,
			wRollSource,
			wGuid,
			wArchive,
			wSettleCurrCode,
			wSettleInstantRefNo
		)
		VALUES (
			@sRollTranDtlRID,
			@sCompNo,
			@sCageCodeIn,
			CAST(@sRollTranRID AS VARCHAR(14)),
			1,
			@sDate,
			@sShift,
			@sPeriodCodeIn,
			@sNow,
			'N',
			@sRollingAmt,
			@sRollingAmt,
			@sRollingAmt,
			N'系統人員退回投注錯誤之轉碼',
			'KEY',
			@sUpdBy,
			@sNow,
			0,
			0,
			@sRollingAmt,
			'',
			'',
			@sYear,
			@sMonth,
			@sAgentCodeIn,
			@sRollingAmt,
			@sRollingAmt,
			@sCurrCode,
			@sFxRate,
			'N',
			'N',
			NULL,
			1.000000,
			@sRollingAmt * @sFxRate,
			'',
			'',
			'',
			'N',
			@sCurrCode,
			''
			)
		-- (End) Insert Record to eRollTranDtl

		-- (Start) Insert Record to eRollTranDtlRatio
		INSERT INTO RollsMary.dbo.eRollTranDtlRatio
		(
			RowID,
			wReferRID,
			wRollTypeCode,
			wRollInput,
			wRollRatio,
			wRatio,
			wUpdBy,
			wUpdDt,
			wArchive
		)
		VALUES
		(   @sRollTranDtlRatioRID,             -- RowID - bigint
			@sRollTranDtlRID,             -- wReferRID - bigint
			'C',            -- wRollTypeCode - varchar(5)
			@sRollingAmt,          -- wRollInput - numeric(18, 4)
			@sRollingAmt,          -- wRollRatio - numeric(18, 4)
			1,          -- wRatio - numeric(18, 4)
			@sUpdBy,             -- wUpdBy - bigint
			@sNow, -- wUpdDt - datetime2(7)
			''             -- wArchive - varchar(1)
			),
		(   @sRollTranDtlRatioRID + 1,             -- RowID - bigint
			@sRollTranDtlRID,             -- wReferRID - bigint
			'CI',            -- wRollTypeCode - varchar(5)
			0,          -- wRollInput - numeric(18, 4)
			0,          -- wRollRatio - numeric(18, 4)
			0,          -- wRatio - numeric(18, 4)
			@sUpdBy,             -- wUpdBy - bigint
			@sNow, -- wUpdDt - datetime2(7)
			''             -- wArchive - varchar(1)
			),
		(   @sRollTranDtlRatioRID + 2,             -- RowID - bigint
			@sRollTranDtlRID,             -- wReferRID - bigint
			'I',            -- wRollTypeCode - varchar(5)
			0,          -- wRollInput - numeric(18, 4)
			0,          -- wRollRatio - numeric(18, 4)
			0,          -- wRatio - numeric(18, 4)
			@sUpdBy,             -- wUpdBy - bigint
			@sNow, -- wUpdDt - datetime2(7)
			''             -- wArchive - varchar(1)
			),
		(   @sRollTranDtlRatioRID + 3,             -- RowID - bigint
			@sRollTranDtlRID,             -- wReferRID - bigint
			'MI',            -- wRollTypeCode - varchar(5)
			0,          -- wRollInput - numeric(18, 4)
			0,          -- wRollRatio - numeric(18, 4)
			0,          -- wRatio - numeric(18, 4)
			@sUpdBy,             -- wUpdBy - bigint
			@sNow, -- wUpdDt - datetime2(7)
			''             -- wArchive - varchar(1)
			),
		(   @sRollTranDtlRatioRID + 4,             -- RowID - bigint
			@sRollTranDtlRID,             -- wReferRID - bigint
			'S',            -- wRollTypeCode - varchar(5)
			0,          -- wRollInput - numeric(18, 4)
			0,          -- wRollRatio - numeric(18, 4)
			0,          -- wRatio - numeric(18, 4)
			@sUpdBy,             -- wUpdBy - bigint
			@sNow, -- wUpdDt - datetime2(7)
			''             -- wArchive - varchar(1)
			)
		-- (End) Insert Record to eRollTranDtlRatio

		-- (Start) Adjust Rolling Record to AdjustRolling
		INSERT INTO SUNERP.dbo.TelebetAdjustRolling
			(
				wRollTranRID,
				wAdmissionID,
				wCompNo,
				wCageCodeIn,
				wDate,
				wShift,
				wYear,
				wMonth,
				wRollingAmt,
				wUpdBy,
				wUpdDt
			)
			VALUES
			(
				@sRollTranRID,
				@pAdmissionID,
				@sCompNo,
				@sCageCodeIn,
				@sDate,
				@sShift,
				@sYear,
				@sMonth,
				@sRollingAmt,
				@sUpdBy,
				@sNow
			)
		-- (End) Adjust Rolling Record to AdjustRolling

		SELECT RowID,
               Admission,
               RollTranRid 
		FROM @sResult

		IF @sBeginTranCount = 0
			AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
        END;
	END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000);
        
        SET @sErrorNum = ERROR_NUMBER();
		SET @pErrCode = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 70001;
            END;

        SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW          			
                              
    END CATCH;

END
GO
