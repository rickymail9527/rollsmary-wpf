SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessTelebetNewRollTran] (
	/*
	版面：電投-->電投確認整個流程確認完， 需要GEN轉碼卡，場面記錄， 參考sp: [RollsMary].[spa].[SetWinLoss_PLACE] 和 [SUNERP].[spa].[SetProcessTelebetAdjustRolling] 

	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);

	EXEC spa.SetProcessTelebetNewRollTran 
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
	
	DECLARE @sCustomerRID BIGINT
	DECLARE @sCustName NVARCHAR(30)
	DECLARE @sFeatureRemark NVARCHAR(200)
	DECLARE @sLikeRemark NVARCHAR(200)
	DECLARE @sIDNo VARCHAR(30)
	DECLARE @sIsCertification CHAR(1)
	DECLARE @sIDType VARCHAR(30)
	DECLARE @sAgentType VARCHAR(15)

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

		SELECT @sAdmissionID = ttd.AdmissionID
		FROM dbo.TelebetTranDtl ttd WITH(NOLOCK)
		WHERE ttd.RowID = @pTelebetTranDtlRID

		SELECT @sCompNo = tt.CompNo,
			@sCageCodeIn = tt.CageCodeIn,
			@sAgentCodeIn = tt.AgentCodeIn,
			@sCurrCode = tt.CurrCode, 
			@sShowType = IIF(tt.Ratio = 0, 'E', 'BE'),
			@sCustomerRID = tt.CustomerRID
		FROM dbo.TelebetTran tt WITH(NOLOCK)
		WHERE tt.AdmissionID = @sAdmissionID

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
			   @sIDNo = mc.wIDNo, @sIsCertification = mc.wIsCertification, @sIDType = mc.wIDType
		FROM RollsMary.dbo.mCustomer mc WITH(NOLOCK)
		WHERE mc.RowID = @sCustomerRID --不確定

		SELECT @sAgentType = ma.wAgentType
		FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
		WHERE ma.wAgentCodeIn = @sAgentCodeIn

		-------------------------------------------------------------------------------------------------------------------------

		IF EXISTS(SELECT 1
				  FROM RollsMary.dbo.eRollTran rt WITH(NOLOCK)
				  WHERE rt.wTelbSessionID = @sAdmissionID)
		BEGIN
			SET @pErrCode = 1003
			SET @pErrMsg = 'ERR_ADMISSIONID_ROLLTRAN_EXISTS'
			RAISERROR(@pErrMsg,16,1)
		END
		ELSE
		BEGIN
			EXEC RollsMary.spa.GetRowID @pCompNo = @sCompNo,                    -- int
						  @pTableName = 'eRollTran',                -- varchar(50)
						  @pReturnRID = @sRollTranRID OUTPUT -- bigint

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
				'EB',
				@sAgentCodeIn,
				@sCurrCode,
				N'',
				0.0000,
				0.0000,
				NULL,
				'O',
				NULL,
				NULL,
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
		END

		----------------------------------------------------------------------------------------------------------------------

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
			----------------------------------------------------------------------------------------------------------------------

			DECLARE @sXMLStr NVARCHAR(MAX)
			 
			EXEC RollsMary.spa.GetRowID @sCompNo,
					'eCustWinLossTran',
					@sCustWinLossRowID OUTPUT;

			SET @sXMLStr = (
				SELECT *
				FROM (
					SELECT @sCustWinLossRowID AS RowID, -- bigint
						@sCompNo AS wCompNo, -- int
						@sCageCodeIn AS wCageCodeIn, -- varchar
						CAST(@sRollTranRID AS VARCHAR(14)) AS wRollTranNo, -- varchar
						@sDate AS wDate, -- date
						@sCustName AS wCustName, -- nvarchar
						@sIDNo AS wIDNo, --varchar
						@sIsCertification AS wIsCertification, -- char
						@sIDType AS wIDType, --varchar
						N'' AS wCapitalRemark, -- nvarchar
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
						NULL AS wOperateType, -- varchar
						'TEL' AS wPlayType, -- varchar
						NULL AS wRouteUsrID, -- varchar
						NULL AS wRouteSessionID, -- varchar
						@sAgentType AS wAgentType, -- varchar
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
						N'' AS wAgentStaffName,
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
					) AS tempXML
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

			----------------------------------------------------------------------------------------------------------------------

			-- begin update eTripSMSTrace
			-- OP#16169 生成activity/生成, sunpeople 的行程/旅程 的MD Agent 限制拿掉 2018-01-29
			-- 去掉MD Agent限制 --市場部的戶口轉碼卡離場的時候需要update eTripSMSTrace的數據 #36728 2017-08-30
			--IF (SELECT COUNT(1) FROM dbo.fnGetMDAgentLst() WHERE wAgentCodeIn = @sAgentCodeIn) > 0
			--BEGIN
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
		END;

		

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
