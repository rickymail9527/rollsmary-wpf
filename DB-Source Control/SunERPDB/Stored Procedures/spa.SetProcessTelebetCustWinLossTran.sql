SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessTelebetCustWinLossTran] (
	/*
	版面：E城出碼-->電投確認整個流程確認完， 需要GEN轉碼卡，場面記錄， 參考sp: [RollsMary].[spa].[SetWinLoss_PLACE] 和 [SUNERP].[spa].[SetProcessTelebetAdjustRolling] 

	Remark:加彩的時候，用同一個客人記錄，然後
	2019-05-13  SUNERP.dbo.PitTranCust加了新Field CustRemark, Set一個 Default tempty Value, Fix 出現 NULL Error
	2019-05-20  SCM V3 (OP#28265, [SCM] 電投出碼可以1次出碼, 兩種本金類型), 所以會有兩個Capital, dbo.PitTranCapita(C, M)
    2019-05-21  SCM V3 (OP#28265, [SCM] 電投出碼可以1次出碼, 兩種本金類型)  加彩
	2019-07-18 新SCM系統不会再發給SUNCITY了
	2019-07-26 新SCM需要發給UE PEOPLE

	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);

	EXEC spa.SetProcessTelebetCustWinLossTran 
			@pTelebetTranDtlRID = 30000000010031,             -- bigint
			@pUpdBy = 1000000000,	       -- bigint
			@pMainCompNo = 10,             -- int
			@pTestMode = 0,               -- int
			@pNonceToken = '',            -- varchar(64)
			@pReturnResultSet = 'Y',       -- char(1)
			@pErrCode = @pErrCode OUTPUT, -- int
			@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	select @pErrCode, @pErrMsg
	*/
	@pTelebetTranDtlRID BIGINT,
	@pUpdBy				BIGINT,
    @pMainCompNo		INT,
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken		VARCHAR(64), 
	@pReturnResultSet	CHAR(1) = 'N',
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	DECLARE @sBeginTranCount INT = 0

	DECLARE @sRollTranRID BIGINT = 0
	DECLARE @sRollTranDtlRID BIGINT = 0
	DECLARE @sRollTranDtlRatioRID BIGINT = 0
	DECLARE	@sCustWinLossRowID BIGINT = 0
	DECLARE @sCurrCode VARCHAR(3)
	DECLARE @sShowType VARCHAR(5) 
	DECLARE @sFxRate NUMERIC(12,6)
	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now()
	DECLARE @sXMLStr XML
	DECLARE @sCustWinLossRemarkXMLStr XML

	DECLARE @sAgentCodeIn VARCHAR(14)
	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)
	DECLARE @sCompNo INT
	DECLARE @sCageCodeIn VARCHAR(14)
	DECLARE @sPeriodCodeIn VARCHAR(20)
	DECLARE @sDate DATE
	DECLARE @sShift CHAR(1)
	DECLARE @sUpdBy	BIGINT = @pUpdBy
	DECLARE @sAdmissionID BIGINT
	DECLARE @sIsAddCapital VARCHAR(1) = 'N'
	DECLARE @sIsUsedMarker VARCHAR(1) = 'N'
	DECLARE @sIsUsedTwoTypeCapital VARCHAR(1) = 'N' --2019-05-20 OP#28265 同時用卡錢&出M
	DECLARE @sAmount NUMERIC(18,4) 
	DECLARE @sAmountC DECIMAL(18,4) ---2019-05-20 OP#28265 兩種類型-->用卡錢
	DECLARE	@sAmountM DECIMAL(18,4) ---2019-05-20 OP#28265 兩種類型-->出M
	DECLARE @sRefNoBPlay VARCHAR(200)
	DECLARE @sRefNoOperate VARCHAR(200)
	DECLARE @sPitDate DATE
	DECLARE @sRatio NUMERIC(18,4)


	
	DECLARE @sCustomerRID BIGINT
	DECLARE @sCustName NVARCHAR(30)
	DECLARE @sFeatureRemark NVARCHAR(200)
	DECLARE @sLikeRemark NVARCHAR(200)
	DECLARE @sIDNo VARCHAR(30)
	DECLARE @sIsCertification CHAR(1)
	DECLARE @sIDType VARCHAR(30)
	DECLARE @sAgentCName NVARCHAR(50),
			@sCustNickName NVARCHAR(30)

	--2019-03-11 OP#24352 加上場面記錄 Call SetPit
	DECLARE @sIsEnableSCMV3PitTran VARCHAR(1) = 'N', --SCMV3是否Call新的場面記錄PitTran
			@sIsEnableSCMV3CustWinLossTran VARCHAR(1) = 'Y',  --SCMV3是否Call舊的場面記錄eCustWinLossTran
			@sPitTranRid  BIGINT,
			@sXMLCustStr XML, --Cust
			@sXMLCapitalStr XML,--加彩
			@sXMLCustomerStr XML,--客人Customer
			@sXMLCustomerExtStr XML,--客人CustomerExt
			@sXMLPreferenceStr XML,--Preference
			@sXMLAgentStr	XML; -- Agent

	--2019-03-11 OP#24352 ChipCode 改爲跟公司從SUNERP.dbo.TelebetCompSet取
	--  TelebetTran.TelbTranVer  1: TelbetChipCode , 2: EasyBetChipCode
	DECLARE @sChipCode VARCHAR(10),
			@sTelbTranVer INT,
			@sMaxSwitchZoneCount INT = 0,
			@sTranZoneCount INT = 0;

	--cust
	DECLARE @sMemberClubRID BIGINT,
			@sMemberCodeID VARCHAR(50),
			@sCustRemark NVARCHAR(200);

	DECLARE @sCardCode VARCHAR(10)

	DECLARE @TmpCardCodeLst TABLE(
		RowID INT IDENTITY,
		wCardCode NVARCHAR(10),
		wIsNewCode char(1)		
	) 

	-------------------------------------------------------------------------------------------------------------------------

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY	                
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		IF NOT EXISTS(SELECT 1 FROM dbo.TelebetTranDtl ttd WITH(NOLOCK) WHERE ttd.RowID = @pTelebetTranDtlRID)
		BEGIN
			SET @pErrCode = 1001
			SET @pErrMsg = 'ERR_RECORD_NOT_EXISTS'
			RAISERROR(@pErrMsg,16,1)
		END

		-------------------------------------------------------------------------------------------------------------------------
		--SELECT @sIsEnableSCMV3PitTran = wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SCMV3_PITTRAN';
		SELECT @sIsEnableSCMV3PitTran = dbo.fnGetIsEnableSCMv3PitTran(@pUpdBy);
		SELECT @sIsEnableSCMV3CustWinLossTran = wValue  FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SCMV3_CUSTWINLOSSTRAN';

		
		--2019-03-12  CompNo & CageCodeIn  以TelebetTranDtl的爲準
		SELECT @sCompNo = ttd.CompNo,@sCageCodeIn = ttd.CageCodeIn,
			 @sAdmissionID = ttd.AdmissionID, @sAmount = ttd.Amount
		FROM dbo.TelebetTranDtl ttd WITH(NOLOCK)
		INNER JOIN dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = ttd.AdmissionID
		WHERE ttd.RowID = @pTelebetTranDtlRID

		--2019-03-30 因爲有轉場，直接從TelebetTran取的compNo已經不準，所以要改爲從TelebetChangeZone取
		SELECT  @sMaxSwitchZoneCount = MAX(SwitchZoneCount),  @sTranZoneCount = COUNT(1)
		FROM dbo.TelebetChangeZone
		WHERE AdmissionID = @sAdmissionID

		IF @sTranZoneCount > 0
		BEGIN
			SELECT @sCompNo = tcs.CompNo,
					@sCageCodeIn = tcs.CageCodeIn
			FROM dbo.TelebetChangeZone tcz
			INNER JOIN dbo.TelebetCompSet tcs ON tcs.ZoneCD = tcz.ToZoneCD
			WHERE tcz.AdmissionID = @sAdmissionID AND
				  tcz.SwitchZoneCount = @sMaxSwitchZoneCount
		END
		ELSE
		BEGIN
			SELECT @sCompNo = ttd.CompNo,
					@sCageCodeIn = ttd.CageCodeIn
			FROM dbo.TelebetTranDtl  ttd WITH(NOLOCK)
			WHERE ttd.RowID = @pTelebetTranDtlRID
		END

		SELECT --@sCompNo = tt.CompNo,
			--@sCageCodeIn = tt.CageCodeIn,
			@sAgentCodeIn = tt.AgentCodeIn,
			@sCurrCode = tt.CurrCode, 
			@sShowType = IIF(tt.Ratio = 0, 'E', 'BE'),
			@sCustomerRID = tt.CustomerRID,
			@sTelbTranVer = tt.TelbTranVer,
			@sRatio = tt.Ratio
		FROM dbo.TelebetTran tt WITH(NOLOCK)
		WHERE tt.AdmissionID = @sAdmissionID

		--取ChipCode
		SELECT @sChipCode = (CASE WHEN @sTelbTranVer = 1 THEN TelebetChipCode ELSE EasyBetChipCode END) 
				FROM dbo.TelebetCompSet WHERE CompNo = @sCompNo AND CageCodeIn = @sCageCodeIn;

		IF (
			SELECT COUNT(1) 
			FROM dbo.TelebetTranDtl ttd WITH(NOLOCK)
			WHERE ttd.AdmissionID = @sAdmissionID AND
				  ttd.SysStatus = 'C' AND
				  ttd.RowID <> @pTelebetTranDtlRID
		) > 0
		BEGIN
			SET @sIsAddCapital = 'Y'
		END

		IF EXISTS (SELECT 1
				   FROM dbo.TelebetTranDtlFundInRef ttdfir WITH(NOLOCK)
				   WHERE ttdfir.TelebetTranDtlRID = @pTelebetTranDtlRID AND
						 ttdfir.ActionType = 'MARKER')
		BEGIN
			SET @sIsUsedMarker = 'Y'
		END

		----2019-05-20 OP#28265 同時用卡錢&出M
		SELECT @sAmountC = ttde.AmountChipB, @sAmountM = ttde.AmountMarker  FROM dbo.TelebetTranDtlExt  ttde WHERE ttde.TelebetTranDtlRID = @pTelebetTranDtlRID;
		SET @sAmountC = ISNULL(@sAmountC,0);
		SET @sAmountM = ISNULL(@sAmountM,0);
		IF EXISTS(SELECT 1
					FROM dbo.TelebetTranDtlExt ttde WHERE ttde.TelebetTranDtlRID = @pTelebetTranDtlRID AND 
					ttde.CapitalType = 'CHIPB_MARKER'
		)
		BEGIN
			SET @sIsUsedTwoTypeCapital = 'Y'
		END		
		ELSE
		BEGIN
			--卡錢/出M時， 信@sAmount
			IF @sIsUsedMarker = 'Y'
			BEGIN
				SET @sAmountM = @sAmount
			END
			ELSE
            BEGIN
			   	SET @sAmountC = @sAmount  			
			END
			
		END			



		SELECT @sRefNoOperate = ttpti.RefNo
		FROM dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK)
		WHERE ttpti.AdmissionID = @sAdmissionID AND
				ttpti.PlayType = 'OPERATE' AND
				ISNULL(ttpti.RefNo,'') <> '' 

		SELECT @sRefNoBPlay = ttpti.RefNo
		FROM dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK)
		WHERE ttpti.AdmissionID = @sAdmissionID AND
				ttpti.PlayType = 'BPLAY' AND
				ISNULL(ttpti.RefNo,'') <> '' 
		-------------------------------------------------------------------------------------------------------------------------

		SELECT @sDate = ecs.wDate, @sShift = ecs.wShift
		FROM RollsMary.dbo.eCompShift ecs WITH(NOLOCK)
		WHERE ecs.wCompNo = @sCompNo AND
			  ecs.wCageCodeIn = @sCageCodeIn AND
			  ecs.wComplete = 0

		SELECT @sYear = msp.wYear, @sMonth = msp.wMonth, @sPeriodCodeIn = msp.wPeriodCodeIn
		FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
		WHERE msp.wCompNo = @sCompNo AND
				msp.wCageCodeIn = @sCageCodeIn AND
				(@sDate BETWEEN msp.wStartDate AND msp.wEndDate)

		SET @sFxRate = ISNULL((SELECT TOP 1 wFxRate	FROM RollsMary.dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYear+@sMonth, '', '')), 0)

		SELECT @sCustName = mc.wCustCName, @sFeatureRemark = mc.wFeatureRemark, @sLikeRemark = mc.wLikeRemark,
				@sCustNickName = mc.wNickName,@sCustRemark = mc.wRemark,
			   @sIDNo = mc.wIDNo, @sIsCertification = mc.wIsCertification, @sIDType = mc.wIDType
		FROM RollsMary.dbo.mCustomer mc WITH(NOLOCK)
		WHERE mc.RowID = @sCustomerRID 

		SELECT @sAgentCName = ma.wCName
		FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
		WHERE ma.wAgentCodeIn = @sAgentCodeIn

		SELECT @sPitDate = ps.PitDate
		FROM dbo.PitShift ps
		WHERE ps.CompNo = @sCompNo AND
			  ps.CageCodeIn = @sCageCodeIn AND
			  @sNow BETWEEN ps.StartDT AND ps.EndDT;

		IF @sPitDate IS NULL
		BEGIN
			SET @sPitDate = @sdate
		END

		-------------------------------------------------------------------------------------------------------------------------
		--2019-03-12 因爲有ChangeZone轉場，僅是用wTelbSessionID判斷不了，所以加上wCompNo ,另，1個COMP 只有一個CAGE 有數, 所以只用CompNo來Filter
		IF NOT EXISTS(SELECT 1
				  FROM RollsMary.dbo.eRollTran rt WITH(NOLOCK)
				  WHERE rt.wTelbSessionID = @sAdmissionID AND rt.wCompNo = @sCompNo)
		BEGIN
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
				ISNULL(@sRefNoOperate,''),
				'',
				ISNULL(@sRefNoBPlay,''),
				@sShowType,
				@sAdmissionID,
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
				@pUpdBy,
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
				@pUpdBy,             -- wUpdBy - bigint
				@sNow, -- wUpdDt - datetime2(7)
				''             -- wArchive - varchar(1)
				),
			(   @sRollTranDtlRatioRID + 1,             -- RowID - bigint
				@sRollTranDtlRID,             -- wReferRID - bigint
				'CI',            -- wRollTypeCode - varchar(5)
				0,          -- wRollInput - numeric(18, 4)
				0,          -- wRollRatio - numeric(18, 4)
				0,          -- wRatio - numeric(18, 4)
				@pUpdBy,             -- wUpdBy - bigint
				@sNow, -- wUpdDt - datetime2(7)
				''             -- wArchive - varchar(1)
				),
			(   @sRollTranDtlRatioRID + 2,             -- RowID - bigint
				@sRollTranDtlRID,             -- wReferRID - bigint
				'I',            -- wRollTypeCode - varchar(5)
				0,          -- wRollInput - numeric(18, 4)
				0,          -- wRollRatio - numeric(18, 4)
				0,          -- wRatio - numeric(18, 4)
				@pUpdBy,             -- wUpdBy - bigint
				@sNow, -- wUpdDt - datetime2(7)
				''             -- wArchive - varchar(1)
				),
			(   @sRollTranDtlRatioRID + 3,             -- RowID - bigint
				@sRollTranDtlRID,             -- wReferRID - bigint
				'MI',            -- wRollTypeCode - varchar(5)
				0,          -- wRollInput - numeric(18, 4)
				0,          -- wRollRatio - numeric(18, 4)
				0,          -- wRatio - numeric(18, 4)
				@pUpdBy,             -- wUpdBy - bigint
				@sNow, -- wUpdDt - datetime2(7)
				''             -- wArchive - varchar(1)
				),
			(   @sRollTranDtlRatioRID + 4,             -- RowID - bigint
				@sRollTranDtlRID,             -- wReferRID - bigint
				'S',            -- wRollTypeCode - varchar(5)
				0,          -- wRollInput - numeric(18, 4)
				0,          -- wRollRatio - numeric(18, 4)
				0,          -- wRatio - numeric(18, 4)
				@pUpdBy,             -- wUpdBy - bigint
				@sNow, -- wUpdDt - datetime2(7)
				''             -- wArchive - varchar(1)
				)

			--新增轉碼卡的時候,如果有B數單，需要Insert到eRollTranDtlBPlay
			IF ISNULL(@sRefNoBPlay,'') <> ''
			BEGIN
				INSERT INTO Rollsmary.dbo.eRollTranDtlBPlay
				(
				    wTranNo,
				    wReferRID,
				    wBPlayTranRefNo,
				    wBPlayTranDtlRID,
				    wUpdBy,
				    wUpdDt,
				    wArchive
				)
				SELECT CAST(@sRollTranRID AS VARCHAR(14)),
					   @sRollTranDtlRID,
					   ebpt.wRefNo,
					   ebptd.RowID,
					   @sUpdBy,
					   @sNow,
					   'N'
				FROM Rollsmary.dbo.eBPlayTran ebpt
				INNER JOIN Rollsmary.dbo.eBPlayTranDtl ebptd ON ebptd.wBPlayTranRID = ebpt.RowID
				WHERE ebpt.wRefNo = @sRefNoBPlay
			END

			----------------------------------------------------------------------------------------------------------------------
			--2019-03-11 舊的場面記錄eCustWinLossTran ON時，才Call Trip
			IF @sIsEnableSCMV3CustWinLossTran = 'Y'
			BEGIN
				-- check if a existing trip should extend to cover this custwinlosstran (Trip enddate + 24hrs)
				IF NOT EXISTS (SELECT 1
							FROM RollsMary.dbo.eTrip AS et
							WHERE et.wAgentCodeIn = @sAgentCodeIn AND
									(@sNow BETWEEN et.wStartDateTime AND et.wEndDateTime)
							)
				BEGIN
					DECLARE @sTripXML NVARCHAR(MAX),
							@pFlowGuid UNIQUEIDENTIFIER = NEWID();

					SET @sTripXML = (   SELECT TOP 1
										et.RowID,
										et.wAgentCodeIn,
										et.wTripTitle,
										et.wLocationGrp,
										et.wStartDateTime,
										DATEADD(HOUR, 24, et.wEndDateTime) AS wEndDateTime,
										et.wType,
										et.wTripType,
										et.wRemark,
										et.wStatus,
										et.wCreateDateTime,
										et.wCreateBy,
										@sUpdBy AS wUpdBy,
										@sNow AS wUpdDt,
										'U' AS RecordState
									FROM RollsMary.dbo.eTrip AS et
									WHERE et.wAgentCodeIn = @sAgentCodeIn AND
											(@sNow BETWEEN et.wEndDateTime AND DATEADD(HOUR, 24, et.wEndDateTime))
											AND et.wStatus <> 'T'
									FOR XML RAW('Record'), ROOT('DataSet')
									);

					EXEC RollsMary.spa.SetTrip
						@pXML = @sTripXML,		   -- xml
						@pMainCompNo = @pMainCompNo,  -- int
						@pFlowGuid = @pFlowGuid,		   -- uniqueidentifier
						@pTestMode = 0,			   -- int
						@pNonceToken = '',		   -- varchar(64)
						@pReturnResultSet = 'N',	   -- char(1)
						@pErrCode = @pErrCode OUTPUT, -- int
						@pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)

					IF ISNULL(@pErrMsg,'') <> ''
					BEGIN
						RAISERROR(@pErrMsg, 11, 1);
					END

				END
			END
			----------------------------------------------------------------------------------------------------------------------
			--2019-03-11 OP#24352 加上場面記錄 Call SetPit
			IF @sIsEnableSCMV3PitTran = 'Y'
			BEGIN	
				PRINT('set pit')
				SET @sXMLStr = (
					SELECT 0 AS RowID,  -- bigint
							@sCompNo AS CompNo, -- int =eCustWinLossTran.wCompNo
							@sCageCodeIn AS CageCodeIn, -- varchar =eCustWinLossTran.wCageCodeIn
							@sPitDate AS PitDate,--要改爲從PitShift取  =eCustWinLossTran.wDate
							@sNow AS CheckInDT, -- =eCustWinLossTran.wStartTime
							NULL AS CheckOutDT, -- = eCustWinLossTran.wEndTime
							@sAgentCodeIn AS AgentCodeIn, -- =eCustWinLossTran.wAgentCodeIn 
							'NONE' AS PitAuthType,-- 2019-03-11 OP#24352 不需要操作人，操作人全部空白就可以了
							'AGENT' AS AgentType, 
							'' AS MDAgentType, -- =eCustWinLossTran.wMDAgentType
							CAST(@sRollTranRID AS VARCHAR(14)) AS RollTranNo,
							ISNULL(@sAgentCName,'') AS AgentStaffName,  -- =eCustWinLossTran.wAgentStaffName
							@sCurrCode AS CurrCode, -- eCustWinLossTran.wCurrCode
							@sChipCode AS ChipCode, --ChipCode從TelebetCompSet取
							'TEL_RM' AS PlayType, -- =eCustWinLossTran.wPlayType
							@sFxRate AS FxRate,-- =eCustWinLossTran.wFxRate
							IIF(ISNULL(@sRefNoOperate,'') <> '','OP','') AS OperateType, -- =eCustWinLossTran.wOperateType
							'' AS RouteUsrID, --=eCustWinLossTran.wRouteUsrID
							'' AS Remark, -- =eCustWinLossTran.wRemark
							'' AS SMSRemark,-- =eCustWinLossTran.wSMSRemark
							@sAdmissionID AS AdmissionID,
							'' AS MacAddress,
							'A' AS RecStatus, --P/A/T 不是直接等，兩者值不同eCustWinLossTran.wStatus O/C
							'SCM' AS InputType,
							0 AS TableRID,-- =eCustWinLossTran.wTableCodeIn, 
							'' AS SeatType, -- =eCustWinLossTran.wSeatType
							'N' AS OccupiedTable,-- =eCustWinLossTran.wOccupiedTable
							0 AS SeatID, -- eCustWinLossDtl.wSeatID
							'N' AS IsTableUp,--eCustWinLossTran.wIsGambleTableUp
							0 AS TableUpAmt,--eCustWinLossTran.wGambleTableUpAmt
							0 AS FollowBy, --PitTran 不需要操作人，操作人全部空白就可以了
							0 AS TableAmt,
							0 AS TmpTableAmt,
							0 AS Rolling,--eCustWinLossTran.wRollingAmt，
							0 AS WinLoss, --eCustWinLossTran.wWinLoss
							@pUpdBy AS UpdBy,
							@sNow AS UpdDT
					FOR XML RAW('Record'),
						ROOT('DataSet')
					);

					--2019-05-13  SUNERP.dbo.PitTranCust加了新Field CustRemark, Set一個 Default tempty Value, Fix 出現 NULL Error
				SELECT @sXMLCustStr = (
					SELECT  0 AS RowID,
							0 AS PitTranRID,
							'TELBCUST' AS CustType,
							@sCustomerRID AS ReferRID,--TELBCUST對應的ReferRID爲
							ISNULL(@sCustName,'') AS CustName, 
							ISNULL(@sCustNickName,'') AS NickName,
							'' AS CustRemark,
							'Y' AS IsCust,
							@pUpdBy AS UpdBy,
							@sNow AS UpdDT, 
							'I' AS RecordState
					FOR XML RAW('Record'),
					ROOT('DataSet')
				);

				--2019-05-20  SCM V3 (OP#28265, [SCM] 電投出碼可以1次出碼, 兩種本金類型), 所以會有兩個Capital, dbo.PitTranCapita(C, M)
	
				--出M/卡錢,  或兩種類型: 卡錢 &  出M 
				SELECT @sXMLCapitalStr = (
						SELECT * FROM (				
								SELECT  0 AS RowID, 
									0 AS PitTranRID,	
									1 AS SeqNo,
									@sPitDate AS PitDate,	--=eCustWinLossRemark.wDate "pitDate":"2018-11-27",
									'CAPITAL' AS RecType, -- =eCustWinLossRemark.wRemarkType, CAPITAL 本金 / LEAVE 離場 
									'' AS 	LeaveAction,-- =eCustWinLossRemark.wAction
									@sAmountC AS Amt,	-- =eCustWinLossRemark.wAmt
									'C'  AS AmtType,	--"amtType":"C", =eCustWinLossRemark.wAmtType
									'Y' AS IsAddCapital,	-- =eCustWinLossRemark.wIsAddCapital
									'A' AS RecStatus,	
									'' AS UUID,	--"UUID":"",
									@pUpdBy AS UpdBy,	
									@sNow  AS UpdDT,	
									'' AS VoidUUID,
									'' AS VoidBy,	-- 0/NULL  ?"VoidBy":0,
									@sNow AS VoidDT,--2019-03-12 正常VoidDT是傳NULL的，但GO Lang不能傳NULL，所以傳值	
									'I' AS RecordState
								WHERE @sAmountC  <> 0 --卡錢 /兩種類型->卡錢
							UNION ALL 
					   			SELECT  0 AS RowID, 
										0 AS PitTranRID,	
										(1 + CASE WHEN  @sAmountC  <> 0 THEN 1 ELSE 0  END) AS SeqNo,
										@sPitDate AS PitDate,	--=eCustWinLossRemark.wDate "pitDate":"2018-11-27",
										'CAPITAL' AS RecType, -- =eCustWinLossRemark.wRemarkType, CAPITAL 本金 / LEAVE 離場 
										'' AS 	LeaveAction,-- =eCustWinLossRemark.wAction
										@sAmountM AS Amt,	-- =eCustWinLossRemark.wAmt
										'M'  AS AmtType,	--"amtType":"C", =eCustWinLossRemark.wAmtType
										'Y' AS IsAddCapital,	-- =eCustWinLossRemark.wIsAddCapital
										'A' AS RecStatus,	
										'' AS UUID,	--"UUID":"",
										@pUpdBy AS UpdBy,	
										@sNow  AS UpdDT,	
										'' AS VoidUUID,
										'' AS VoidBy,	-- 0/NULL  ?"VoidBy":0,
										@sNow AS VoidDT,--2019-03-12 正常VoidDT是傳NULL的，但GO Lang不能傳NULL，所以傳值	
										'I' AS RecordState
									WHERE @sAmountM <> 0 --出M / 兩種類型->出M
								) AS c
						FOR XML RAW('Record'),
						ROOT('DataSet')
					);	

				--Customer不用Param in
				SELECT @sXMLCustomerStr = N'<DataSet></DataSet>';
				SELECT @sXMLCustomerExtStr = N'<DataSet></DataSet>';

				--客人喜好不用Param in
				SELECT @sXMLPreferenceStr = N'<DataSet></DataSet>';

				--Agnet 不用Param In
				SELECT @sXMLAgentStr = N'<DataSet></DataSet>';

							
				EXEC spa.SetPit @pXML = @sXMLStr,                 -- xml
				                @pXMLCust = @sXMLCustStr,             -- xml
				                @pXMLCapital = @sXMLCapitalStr,          -- xml
				                @pXMLCustomer = @sXMLCustomerStr,         -- xml
				                @pXMLPreference = @sXMLPreferenceStr,       -- xml
								@pXMLCustomerExt = @sXMLCustomerExtStr,         -- xml
				                --@pXMLAgent = @sXMLAgentStr,            -- xml
								@pIsBlackList = 'N',
								@pAuthBy = 0,
				                @pMainCompNo = @pMainCompNo,             -- int
				                @pTestMode = @pTestMode,               -- int
				                @pErrCode = @pErrCode OUTPUT, -- int
				                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				
			END --End  @sIsEnableSCMV3PitTran = 'Y'

			--2019-03-11 Call舊的場面記錄eCustWinLossTran
			IF @sIsEnableSCMV3CustWinLossTran = 'Y'
			BEGIN
				EXEC RollsMary.spa.GetRowID @sCompNo,
						'eCustWinLossTran',
						@sCustWinLossRowID OUTPUT;

				SET @sXMLStr = (
					SELECT @sCustWinLossRowID AS RowID, -- bigint
						@sCompNo AS wCompNo, -- int
						@sCageCodeIn AS wCageCodeIn, -- varchar
						CAST(@sRollTranRID AS VARCHAR(14)) AS wRollTranNo, -- varchar
						@sDate AS wDate, -- date
						@sCustName AS wCustName, -- nvarchar
						@sIDNo AS wIDNo, --varchar
						@sIsCertification AS wIsCertification, -- char
						@sIDType AS wIDType, --varchar
						CONCAT(dbo.FormatNumber(@sAmount/10000.0,4,0),IIF(@sIsUsedMarker = 'Y','M','C')) AS wCapitalRemark, -- nvarchar
						N'' AS wLeaveRemark, -- nvarchar
						N'' AS wCustRemark, -- nvarchar
						@sLikeRemark AS wLikeRemark, -- nvarchar
						@sNow AS wStartTime, -- datetime2
						NULL AS wEndTime, -- datetime2
						NULL AS wWinLoss, -- numeric
						NULL AS wTableCodeIn, -- varchar
						NULL AS wRealStartTime, -- datetime2
						NULL AS wRealEndTime, -- datetime2
						'O' AS wStatus, -- char
						NULL AS wRemark, -- nvarchar
						@sUpdBy AS wUpdBy, -- bigint
						@sNow AS wUpdDt, -- datetime2
						NULL AS wCapitalAmt, -- numeric
						@sCustomerRID AS wCustomerRid, -- bigint
						NULL AS wRollingAmt, -- numeric
						NULL AS wBatchNo, -- varchar
						@sCurrCode AS wCurrCode, -- char
						@sFxRate AS wFxRate, -- numeric
						IIF(ISNULL(@sRefNoOperate,'') <> '','OP','') AS wOperateType, -- varchar
						'TEL_RM' AS wPlayType, -- varchar
						NULL AS wRouteUsrID, -- varchar
						NULL AS wRouteSessionID, -- varchar
						'AGENT' AS wAgentType, -- varchar
						NULL AS wSeatID,
						NULL AS wRelateCustWLTranRID, 
						NULL AS wIsShareGame,
						NULL AS wIsGambleTableUp,
						NULL AS wGambleTableUpAmt,
						NULL AS wPotentialSMS,
						NULL AS wSeatType,
						NULL AS wOccupiedTable,
						NULL AS wGunterLogin,
						NULL AS wGunterPassword,
						NULL as wSMSRemark,
						NULL AS wShowSMSRemark,
						@sAgentCName AS wAgentStaffName,
						NULL AS wAgentNickName,
						NULL AS wIpadWinLoss,
						NULL  AS wIpadRemark,
						NULL AS wIpadStatus,
						NULL AS wIpadEndTime,
						NULL AS wIpadCapitalRemark,
						NULL AS wIpadLeaveRemark,
						NULL AS wMDAgentType,
						NULL AS wOpenSMSStatus,
						@sAgentCodeIn AS wAgentCodeIn 
					FOR XML RAW('Record'),
						ROOT('DataSet')
					);

				EXEC [RollsMary].[spa].[SetCustWinLossTran] @sXMLStr,
					'I',
					@pMainCompNo,
					@pNonceToken,
					@pErrCode OUTPUT,
					@pErrMsg OUTPUT

				IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg, 11, 1);
				END
			

				SET @sCustWinLossRemarkXMLStr = (
					SELECT * FROM  (
						  SELECT RowID = 0,
								wCustWinLossTranRID = @sCustWinLossRowID,
								wRemarkType = 'CAPITAL',
								wAction = NULL,
								wAmt = @sAmountC/10000.0,
								wAmtType = 'C',
								wSeqNo = 1,
								wUpdDt = @sNow,
								wDate = @sDate,
								wIsAddCapital = 'Y',
								wInputType = '',
								RecordState = 'I' 
							WHERE @sAmountC <> 0
						UNION ALL
						  	 SELECT RowID = 0,
								wCustWinLossTranRID = @sCustWinLossRowID,
								wRemarkType = 'CAPITAL',
								wAction = NULL,
								wAmt = @sAmountM/10000.0,
								wAmtType = 'M',
								wSeqNo = (1 + CASE WHEN @sAmountC <> 0 THEN 1 ELSE 0 END),
								wUpdDt = @sNow,
								wDate = @sDate,
								wIsAddCapital = 'Y',
								wInputType = '',
								RecordState = 'I' 
							WHERE @sAmountM <> 0
							) AS c
							/* SELECT RowID = 0,
								wCustWinLossTranRID = @sCustWinLossRowID,
								wRemarkType = 'CAPITAL',
								wAction = NULL,
								wAmt = @sAmount/10000.0,
								wAmtType = IIF(@sIsUsedMarker = 'Y','M','C'),
								wSeqNo = 1,
								wUpdDt = @sNow,
								wDate = @sDate,
								wIsAddCapital = 'Y',
								wInputType = '',
								RecordState = 'I' 
							WHERE @sAmountC <> 0
							*/
					FOR XML RAW('Record'),
						ROOT('DataSet')
				);

				EXEC [RollsMary].[spa].[SetCustWinLossRemark] @pXML = @sCustWinLossRemarkXMLStr, --這個用SUNERP db的就好，因為[spa].[SetTelebetChangeZone]也是用這個
						@pMainCompNo = @pMainCompNo, 
						@pNonceToken = @pNonceToken, 
						@pErrCode = @pErrCode OUTPUT,
						@pErrMsg = @pErrMsg OUTPUT 

				IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg, 11, 1);
				END
			END --End  @sIsEnableSCMV3CustWinLossTran = 'Y'
		END --End Not Exists eRollTran wTelbSessionID = @sAdmissionID 
		ELSE
		BEGIN -- Exists eRollTran wTelbSessionID = @sAdmissionID
			--2019-03-12 因爲有ChangeZone轉場，僅是用wTelbSessionID判斷不了，所以加上wCompNo
		

			SELECT @sRollTranRID = rt.RowID
			FROM RollsMary.dbo.eRollTran rt WITH(NOLOCK)
			WHERE rt.wTelbSessionID = @sAdmissionID AND rt.wCompNo = @sCompNo 

			--2019-03-11 OP#24352 加上場面記錄 Call SetPit Part2( Exists eRollTran wTelbSessionID = @sAdmissionID)
			IF @sIsEnableSCMV3PitTran = 'Y'
			BEGIN	
				PRINT('set pit part 2')
				 SELECT @sPitTranRid = pt.RowID  FROM dbo.PitTran pt 
				 WHERE pt.RecStatus IN('P','A') AND  pt.AdmissionID = @sAdmissionID  AND pt.CompNo = @sCompNo  --2019-03-13 注，還要加上客人的Filter
				--已經存在場面記錄，並且是加彩，要Add到本金備註裡面，其他情況暫時不做處理，譬如如下
				--1. E城出碼確認V1 第一次FUND_IN_REQUEST，如果已經存在場面記錄，並且有本金備註了,暫時不做處理
				--2. E城出碼確認V1 第二次FUND_IN_REQUEST，即是加彩， 如果不存在場面記錄，暫時不處理

				IF @sPitTranRid > 0 AND  @sIsAddCapital = 'Y'
				BEGIN
					
					DECLARE @sPitMaxSeqNo INT = 0;

					SELECT @sPitMaxSeqNo = MAX(ptc.SeqNo) 
						FROM dbo.PitTranCapital ptc 
						WHERE ptc.PitTranRID = @sPitTranRid AND ptc.RecType = 'CAPITAL'
						AND ptc.RecStatus = 'A'
						;

					--出M/卡錢,  或兩種類型: 卡錢 &  出M 
					SELECT @sXMLCapitalStr = (
						SELECT *  FROM (
							SELECT  0 AS RowID, 
									@sPitTranRid AS PitTranRID,	
									(ISNULL(@sPitMaxSeqNo,0) + 1) AS SeqNo,
									@sPitDate AS PitDate,	--=eCustWinLossRemark.wDate "pitDate":"2018-11-27",
									'CAPITAL' AS RecType, -- =eCustWinLossRemark.wRemarkType, CAPITAL 本金 / LEAVE 離場 
									'' AS 	LeaveAction,-- =eCustWinLossRemark.wAction
									@sAmountC AS Amt,	-- =eCustWinLossRemark.wAmt
									'C'  AS AmtType,	--"amtType":"C", =eCustWinLossRemark.wAmtType
									'Y' AS IsAddCapital,	-- =eCustWinLossRemark.wIsAddCapital
									'A' AS RecStatus,	
									'' AS UUID,	--"UUID":"",
									@pUpdBy AS UpdBy,	
									@sNow  AS UpdDT,	
									'' AS VoidUUID,
									'' AS VoidBy,	-- 0/NULL  ?"VoidBy":0,
									@sNow AS VoidDT,--2019-03-12 正常VoidDT是傳NULL的，但GO Lang不能傳NULL，所以傳值	
									'I' AS RecordState
								WHERE @sAmountC <> 0 
							UNION ALL
                          		SELECT  0 AS RowID, 
									@sPitTranRid AS PitTranRID,	
									(ISNULL(@sPitMaxSeqNo,0) + 1 + CASE WHEN @sAmountC <> 0 THEN 1 ELSE 0 END) AS SeqNo,
									@sPitDate AS PitDate,	--=eCustWinLossRemark.wDate "pitDate":"2018-11-27",
									'CAPITAL' AS RecType, -- =eCustWinLossRemark.wRemarkType, CAPITAL 本金 / LEAVE 離場 
									'' AS 	LeaveAction,-- =eCustWinLossRemark.wAction
									@sAmountM AS Amt,	-- =eCustWinLossRemark.wAmt
									'M'  AS AmtType,	--"amtType":"C", =eCustWinLossRemark.wAmtType
									'Y' AS IsAddCapital,	-- =eCustWinLossRemark.wIsAddCapital
									'A' AS RecStatus,	
									'' AS UUID,	--"UUID":"",
									@pUpdBy AS UpdBy,	
									@sNow  AS UpdDT,	
									'' AS VoidUUID,
									'' AS VoidBy,	-- 0/NULL  ?"VoidBy":0,
									@sNow AS VoidDT,--2019-03-12 正常VoidDT是傳NULL的，但GO Lang不能傳NULL，所以傳值	
									'I' AS RecordState
								WHERE @sAmountM <> 0 
						) AS c
					/*
						SELECT  0 AS RowID, 
								@sPitTranRid AS PitTranRID,	
								(ISNULL(@sPitMaxSeqNo,0) + 1) AS SeqNo,
								@sPitDate AS PitDate,	--=eCustWinLossRemark.wDate "pitDate":"2018-11-27",
								'CAPITAL' AS RecType, -- =eCustWinLossRemark.wRemarkType, CAPITAL 本金 / LEAVE 離場 
								'' AS 	LeaveAction,-- =eCustWinLossRemark.wAction
								@sAmount AS Amt,	-- =eCustWinLossRemark.wAmt
								IIF(@sIsUsedMarker = 'Y','M','C')  AS AmtType,	--"amtType":"C", =eCustWinLossRemark.wAmtType
								'Y' AS IsAddCapital,	-- =eCustWinLossRemark.wIsAddCapital
								'A' AS RecStatus,	
								'' AS UUID,	--"UUID":"",
								@pUpdBy AS UpdBy,	
								@sNow  AS UpdDT,	
								'' AS VoidUUID,
								'' AS VoidBy,	-- 0/NULL  ?"VoidBy":0,
								@sNow AS VoidDT,--2019-03-12 正常VoidDT是傳NULL的，但GO Lang不能傳NULL，所以傳值	
								'I' AS RecordState
								*/
						FOR XML RAW('Record'),
						ROOT('DataSet')
					);

					EXEC spa.SetPitTranCapital_ByReferID @pXMLCapital = @sXMLCapitalStr,          -- xml
                                     @pInputType = 'SCM',             -- varchar(10)
                                     @pMacAddress = '',            -- varchar(100)
									 @pPitTranRID = @sPitTranRid,  -- 
                                     @pRolling = 0,             -- numeric(18, 4)
                                     @pWinLoss = 0,             -- numeric(18, 4)
									 @pRollPitDate = @sPitDate,
									 @pUpdBy = @pUpdBy,
                                     @pMainCompNo = @sCompNo,             -- int
                                     @pTestMode = 0,               -- int
                                     @pErrCode = @pErrCode OUTPUT, -- int
                                     @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				END --End @sPitTranRid > 0 AND  @sIsAddCapital = 'Y'
				
			END --End  @sIsEnableSCMV3PitTran = 'Y'

			IF  @sIsEnableSCMV3CustWinLossTran = 'Y'
			BEGIN 
				SELECT @sCustWinLossRowID = cwt.RowID
				FROM RollsMary.dbo.eCustWinLossTran cwt WITH(NOLOCK)
				WHERE cwt.wRollTranNo = @sRollTranRID AND
					  cwt.wStatus = 'O' AND
					  cwt.wCustomerRid = @sCustomerRID

				--已經存在場面記錄，並且是加彩，要Add到本金備註裡面，其他情況暫時不做處理，譬如如下
				--1. E城出碼確認V1 第一次FUND_IN_REQUEST，如果已經存在場面記錄，並且有本金備註了,暫時不做處理
				--2. E城出碼確認V1 第二次FUND_IN_REQUEST，即是加彩， 如果不存在場面記錄，暫時不處理
				IF @sCustWinLossRowID > 0 AND @sIsAddCapital = 'Y'
				BEGIN
					SET @sXMLStr = (
						SELECT cwt.RowID, -- bigint
							cwt.wCompNo, -- int
							cwt.wCageCodeIn, -- varchar
							cwt.wRollTranNo, -- varchar
							cwt.wDate, -- date
							cwt.wCustName, -- nvarchar
							@sIDNo AS wIDNo, --varchar
							@sIsCertification AS wIsCertification, -- char
							@sIDType AS wIDType, --varchar
							CONCAT(cwt.wCapitalRemark,'+',dbo.FormatNumber(@sAmount/10000.0,4,0),IIF(@sIsUsedMarker = 'Y','M','C')) AS wCapitalRemark, -- nvarchar
							cwt.wLeaveRemark, -- nvarchar
							cwt.wCustRemark, -- nvarchar
							cwt.wLikeRemark, -- nvarchar
							cwt.wStartTime, -- datetime2
							cwt.wEndTime, -- datetime2
							cwt.wWinLoss, -- numeric
							cwt.wTableCodeIn, -- varchar
							cwt.wRealStartTime, -- datetime2
							cwt.wRealEndTime, -- datetime2
							cwt.wStatus, -- char
							cwt.wRemark, -- nvarchar
							@pUpdBy AS wUpdBy, -- bigint
							@sNow AS wUpdDt, -- datetime2
							cwt.wCapitalAmt, -- numeric
							cwt.wCustomerRid, -- bigint
							cwt.wRollingAmt, -- numeric
							cwt.wBatchNo, -- varchar
							cwt.wCurrCode, -- char
							cwt.wFxRate, -- numeric
							cwt.wOperateType, -- varchar
							cwt.wPlayType, -- varchar
							cwt.wRouteUsrID, -- varchar
							cwt.wRouteSessionID, -- varchar
							cwt.wAgentType, -- varchar
							cwt.wRelateCustWLTranRID, 
							cwt.wIsShareGame,
							cwt.wIsGambleTableUp,
							cwt.wGambleTableUpAmt,
							cwt.wPotentialSMS,
							cwt.wSeatType,
							cwt.wOccupiedTable,
							cwt.wGunterLogin,
							cwt.wGunterPassword,
							cwt.wSMSRemark,
							cwt.wShowSMSRemark,
							cwt.wAgentStaffName,
							cwt.wMDAgentType,
							cwt.wOpenSMSStatus,
							cwt.wAgentCodeIn,
							cwt.wAdmissionID 
						FROM RollsMary.dbo.eCustWinLossTran cwt WITH(NOLOCK)
						WHERE cwt.RowID = @sCustWinLossRowID
						FOR XML RAW('Record'),
							ROOT('DataSet')
						);

					EXEC [RollsMary].[spa].[SetCustWinLossTran] @sXMLStr,
						'U',
						@pMainCompNo,
						@pNonceToken,
						@pErrCode OUTPUT,
						@pErrMsg OUTPUT

					IF ISNULL(@pErrMsg,'') <> ''
					BEGIN
						RAISERROR(@pErrMsg, 11, 1);
					END

					DECLARE @sMaxSeqNo INT = 0

					SELECT @sMaxSeqNo = MAX(cwlr.wSeqNo)
					FROM RollsMary.dbo.eCustWinLossRemark cwlr WITH(NOLOCK)
					WHERE cwlr.wCustWinLossTranRID = @sCustWinLossRowID AND
						  cwlr.wRemarkType = 'CAPITAL'

				 --    2019-05-21  SCM V3 (OP#28265, [SCM] 電投出碼可以1次出碼, 兩種本金類型)  加彩
				 --出M/卡錢，或兩種類型
				   SET @sCustWinLossRemarkXMLStr = (
					   SELECT * FROM (	
							 SELECT  RowID = 0,
							   wCustWinLossTranRID = @sCustWinLossRowID,
							   wRemarkType = 'CAPITAL',
							   wAction = NULL,
							   wAmt = @sAmountC/10000.0,
							   wAmtType = 'C',
							   wSeqNo = (ISNULL(@sMaxSeqNo,0) + 1),
							   wUpdDt = @sNow,
							   wDate = @sDate,
							   wIsAddCapital = 'Y',
							   wInputType = '',
							   RecordState = 'I' 
						     WHERE @sAmountC  <> 0 --兩種類型->卡錢
							UNION ALL
								SELECT  RowID = 0,
								   wCustWinLossTranRID = @sCustWinLossRowID,
								   wRemarkType = 'CAPITAL',
								   wAction = NULL,
								   wAmt = @sAmountM/10000.0,
								   wAmtType = 'M',
								   wSeqNo = (ISNULL(@sMaxSeqNo,0) + 1 + CASE WHEN @sAmountC  <> 0 THEN 1 ELSE 0 END),
								   wUpdDt = @sNow,
								   wDate = @sDate,
								   wIsAddCapital = 'Y',
								   wInputType = '',
								   RecordState = 'I' 
							 WHERE @sAmountM <> 0  --出M / 兩種類型->出M
							 ) AS c
						FOR XML RAW('Record'),
							ROOT('DataSet')
					);				
				
					EXEC [RollsMary].[spa].[SetCustWinLossRemark] @pXML = @sCustWinLossRemarkXMLStr, --這個用SUNERP db的就好，因為[spa].[SetTelebetChangeZone]也是用這個
							@pMainCompNo = @pMainCompNo, 
							@pNonceToken = @pNonceToken, 
							@pErrCode = @pErrCode OUTPUT,
							@pErrMsg = @pErrMsg OUTPUT 

					IF ISNULL(@pErrMsg,'') <> ''
					BEGIN
						RAISERROR(@pErrMsg, 11, 1);
					END
				END
			END ---@sIsEnableSCMV3CustWinLossTran = 'Y'
		END  -- End Exists eRollTran wTelbSessionID = @sAdmissionID

		

		----------------------------------------------------------------------------------------------------------------------

		-- begin update eTripSMSTrace
		-- OP#16169 生成activity/生成, sunpeople 的行程/旅程 的MD Agent 限制拿掉 2018-01-29
		-- 去掉MD Agent限制 --市場部的戶口轉碼卡離場的時候需要update eTripSMSTrace的數據 #36728 2017-08-30
		--IF (SELECT COUNT(1) FROM dbo.fnGetMDAgentLst() WHERE wAgentCodeIn = @sAgentCodeIn) > 0
		--BEGIN

		IF @sIsEnableSCMV3CustWinLossTran = 'Y'
		BEGIN
			IF ISNULL(@sCustWinLossRowID,0) > 0
			BEGIN
				--電投數據追蹤(開場/離場/加彩) SMS
				DECLARE @sLocation VARCHAR(50),
						@sSpParam NVARCHAR(300),
						@sRowID	BIGINT

				SELECT @sLocation = mc.wLocation
				FROM RollsMary.dbo.eCustWinLossTran cwlt WITH(NOLOCK)
				INNER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = cwlt.wCompNo
				WHERE cwlt.RowID = @sCustWinLossRowID
				
				SET @sSpParam = '@pCustWinLossTranRID=''' + CONVERT(VARCHAR(20), @sCustWinLossRowID) + ''''
					+ ', @pLocation=''' + @sLocation  + ''''
					+ ', @pIsAddCapital=''' + @sIsAddCapital  + '''';

				EXEC RollsMary.spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT

				INSERT INTO RollsMary.dbo.eQueProcs
				(
					RowID,
					wCompNo,
					wProcsType,
					wSpName,
					wSpParam,
					wStatus,
					wCrtDt,
					wCrtBy,
					wUpdDt,
					wUpdBy,
					wResponse,
					wPriority
				)
				VALUES
				(   @sRowID,             -- RowID - bigint
					@pMainCompNo,             -- wCompNo - int
					'SCMV3_TELB_DATA_MONITORING_SMS',            -- wProcsType - varchar(50)
					'',            -- wSpName - varchar(50)
					@sSpParam,           -- wSpParam - nvarchar(max)
					'O',            -- wStatus - varchar(1)
					@sNow, -- wCrtDt - datetime2(7)
					@sUpdBy,             -- wCrtBy - bigint
					@sNow, -- wUpdDt - datetime2(7)
					@sUpdBy,             -- wUpdBy - bigint
					N'',           -- wResponse - nvarchar(max)
					5              -- wPriority - int
					)


				--記錄行程
				DECLARE @sTripXMLStr NVARCHAR(MAX) -- 

				SELECT @sTripXMLStr = ( SELECT @sAgentCodeIn AS wAgentCodeIn,'eCustWinLossTran' AS wTableName, IIF(cwltrl.RowID IS  NULL,@sCustWinLossRowID, cwlt.wRelateCustWLTranRID) AS wTableRid,'MARY' AS wFromType,  
										IIF(cwltrl.RowID IS  NULL,ISNULL(cwlt.wRealStartTime,@sNow), ISNULL(cwltrl.wRealStartTime,cwltrl.wStartTime)) AS wStartDateTime,  
										IIF(cwltrl.RowID IS  NULL ,cwlt.wRealEndTime,ISNULL(cwltrl.wRealEndTime,cwltrl.wEndTime)) AS wEndDateTime, 
											'A' AS wStatus, 'I' AS RecordState,
										@sUpdBy AS wUpdBy, @sNow AS wUpdDt,  'SUNERP.spa.SetProcessTelebetNewRollTran' AS wCreateSrc, @sCompNo AS wCompNo
										FROM RollsMary.dbo.eCustWinLossTran AS cwlt  LEFT JOIN
											RollsMary.dbo.eCustWinLossTran  AS cwltrl ON cwlt.wRelateCustWLTranRID = cwltrl.RowID
										WHERE cwlt.RowID = @sCustWinLossRowID
								FOR XML RAW('Record'),ROOT('DataSet'))

				EXEC [RollsMary].[spa].[SetProcessTripActionFlow] @sTripXMLStr,0,0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT

				IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg, 11, 1);
				END
			END

			
		END	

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
