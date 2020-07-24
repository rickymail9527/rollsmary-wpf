SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SCMv3_ActionGenRollTranForPit] (
	@pMainCompNo	INT,
	@pAdmissionID	BIGINT,
	@pPitDate		DATE,
	@pNonceToken	VARCHAR(64),
	@pRollTranRid	BIGINT = 0 OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT

	/*
	DECLARE @pRollTranRid BIGINT,
			@pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC [telb].[SCMv3_ActionGenRollTranForPit] @pMainCompNo = 34,             -- int
	                                            @pAdmissionID = 2223,            -- bigint
	                                            @pPitDate = '2018-08-19',     -- date
	                                            @pNonceToken = '',            -- varchar(64)
												@pRollTranRid = @pRollTranRid OUTPUT,
	                                            @pErrCode = @pErrCode OUTPUT, -- int
	                                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	
	SELECT @pRollTranRid, @pErrCode, @pErrMsg
	*/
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
	DECLARE @sAgentCodeIn VARCHAR(14)
	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)
	DECLARE @sCompNo INT = @pMainCompNo
	DECLARE @sCageCodeIn VARCHAR(14)
	DECLARE @sPeriodCodeIn VARCHAR(20)
	DECLARE @sDate DATE = @pPitDate
	DECLARE @sShift CHAR(1) = '3'
	DECLARE @sUpdBy	BIGINT = 1000000000
	DECLARE @sRatio NUMERIC(18,4)
	DECLARE @sAgentCName NVARCHAR(50)
	DECLARE @sChipCode VARCHAR(10)
	DECLARE	@sTelbTranVer INT

	DECLARE @sCardCode VARCHAR(10)

	DECLARE @TmpCardCodeLst TABLE(
		RowID INT IDENTITY,
		wCardCode NVARCHAR(10),
		wIsNewCode char(1)		
	) 

	-------------------------------------------------------------------------------------------------------------------------
	SET NOCOUNT ON;
	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';
		
	DECLARE @sCnt INT = 0
	SELECT @sCnt = COUNT(1) 
	FROM dbo.eRollTran ert
	WHERE ert.wTelbSessionID = @pAdmissionID
		AND ert.wCompNo = @pMainCompNo

	IF (@sCnt > 0)
	BEGIN
		SET @pErrCode = 0
		SET @pErrMsg = ''

		SELECT @pRollTranRid = ert.RowID
		FROM dbo.eRollTran ert
		WHERE ert.wTelbSessionID = @pAdmissionID
			AND ert.wCompNo = @pMainCompNo

		RETURN;
	END

	BEGIN TRY
		SELECT 
			@sAgentCodeIn = tt.AgentCodeIn,
			@sCurrCode = tt.CurrCode, 
			@sShowType = IIF(tt.Ratio = 0, 'E', 'BE'),
			@sTelbTranVer = tt.TelbTranVer,
			@sRatio = tt.Ratio
		FROM SUNERP.dbo.TelebetTran tt
		WHERE tt.AdmissionID = @pAdmissionID

		SELECT @sYear = ps.PitYear,
			@sMonth = ps.PitMonth 
		FROM SUNERP.dbo.PitShift ps
		WHERE ps.PitDate = @pPitDate

		SET @sCageCodeIn = CONCAT(CAST(@sCompNo AS VARCHAR(2)), '00000001')
		SET @sPeriodCodeIn = CONCAT(CAST(@sCompNo AS VARCHAR(2)), '_', @sYear, @sMonth, '_001')

		SELECT @sAgentCName = ma.wCName 
		FROM dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @sAgentCodeIn

		SELECT @sChipCode = (CASE WHEN @sTelbTranVer = 1 THEN TelebetChipCode ELSE EasyBetChipCode END)
		FROM SUNERP.dbo.TelebetCompSet
		WHERE CompNo = @sCompNo
			AND CageCodeIn = @sCageCodeIn;

		SET @sFxRate = ISNULL((SELECT TOP 1 wFxRate	FROM RollsMary.dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYear+@sMonth, '', '')), 0)
		----------------------------------------------------------------------------------------------------------------------------
		IF @sRatio = 0
		BEGIN
			INSERT INTO @TmpCardCodeLst
			(
				wCardCode,
				wIsNewCode
			)
			EXEC Rollsmary.spq.GetCardCode_EasyBet 
						@pCompNo = @sCompNo, -- int
						@pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
						@pType = '', -- varchar(10)
						@pRefNo = '', -- varchar(20)
						@pCount = 1
		END
		ELSE
		BEGIN
			INSERT INTO @TmpCardCodeLst
			(
				wCardCode,
				wIsNewCode
			)
			EXEC Rollsmary.spq.GetCardCode_EasyBet 
						@pCompNo = @sCompNo, -- int
						@pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
						@pType = 'BPLAY', -- varchar(10)
						@pRefNo = '', -- varchar(20)
						@pCount = 1
		END

		SELECT @sCardCode = wCardCode
		FROM @TmpCardCodeLst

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
		
		------------------------------------------------------------------------------------------------
		-- Insert into eRollTranDtl
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN;
		END; 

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
			NULL,
			'1',
			'0',
			@sChipCode, --ChipCode從TelebetCompSet取
			@sAgentCodeIn,
			@sCurrCode,
			@sCardCode,
			0.0000,
			0.0000,
			NULL,
			'C',
			'C',
			'C',
			@sPeriodCodeIn,
			@sUpdBy,
			@sNow,
			@sAgentCName,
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
			@pAdmissionID,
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
			0,
			0,
			0,
			N'E城出碼電投確認自動生成',
			'KEY',
			@sUpdBy,
			@sNow,
			0,
			0,
			0,
			'',
			'',
			@sYear,
			@sMonth,
			@sAgentCodeIn,
			0,
			0,
			@sCurrCode,
			@sFxRate,
			'N',
			'N',
			NULL,
			1.000000,
			0,
			'',
			'',
			'',
			'N',
			@sCurrCode,
			''
			)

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
			0,          -- wRollInput - numeric(18, 4)
			0,          -- wRollRatio - numeric(18, 4)
			0,          -- wRatio - numeric(18, 4)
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

		SELECT @pRollTranRid = @sRollTranRID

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

END



GO
