SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessAgentSetting]
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- FOR DBML
	-- SELECT CAST(0 AS BIGINT) RowID
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount	INT = 0,
			@sLoopStart			INT = 1,
			@sRefNo				VARCHAR(15) = '', 
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sJson				 NVARCHAR(MAX),
			@sNonceToken		VARCHAR(64),
			@sXMLmAgentExt NVARCHAR(MAX) = '',
			@sXMLmAgent NVARCHAR(MAX) = '',
			@sUpdBy BIGINT=0;
	


     CREATE TABLE #sDataSet_SetProcessAgentSetting(
			RowNum INT,
			AgentCodeIn	varchar(14)	not NULL,
			RollSMSUnderAgent	char(1)	not NULL,
			IsAgentNameChanged	char(1)	not NULL,
			LabelCashSecretPlay	char(1)	not NULL,
			LabelCreditSecretPlay	char(1)	not NULL,
			LabelIsFreeMargin	char(1)	not NULL,
			IsExtGrp	char(1)	not NULL,
			IsSunAppTransfer	varchar(1)	not NULL,
			SunAppTransferLimit	numeric(18, 4)	not NULL,
			StoreLock	char(1)	not NULL,
			StoreNoInt	varchar(1)	not NULL,
			NoIVR	varchar(1)	NULL,
			FreeHandlingFee	char(1)	not NULL,
			StoreNegative	char(1)	not NULL,
			StoreNegativeAmt	decimal(18, 4)	NULL,
			InternalUse	char(1)	not NULL,
			StoreOutPeriodLimit	char(1)	not NULL,
			StoreOutPeriodLimitAmt	numeric(18, 4)	not NULL,
			StoreOutOneTimeLimit	char(1)	not NULL,
			StoreOutOneTimeLimitAmt	numeric(18, 4)	not NULL,
			UpdBy bigint,
			UpdDt datetime2(7),
			RecordState VARCHAR(1)
	)

	CREATE TABLE #baseInputDatatable(
			TestMode INT, 
			NonceToken VARCHAR(64),
			UpdBy bigint,
			UpdDt datetime2(7)
	)

	INSERT INTO #baseInputDatatable(
			TestMode, 
			NonceToken,
			UpdBy,
			UpdDt
	)
	SELECT 
		TestMode,
		NonceToken,
		UpdBy,
		UpdDt
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken',
		UpdBy BIGINT '$.UpdBy',
		UpdDt datetime2(7)'$.UpdDt'
	);


	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, ''),
				@sUpdBy= ISNULL(b.UpdBy, 0),
				@sUpdDt= ISNULL(b.UpdDt,dbo.fnUTC8Now())
			FROM #baseInputDatatable b
		END

		INSERT INTO #sDataSet_SetProcessAgentSetting
		(
		    RowNum,
		    AgentCodeIn,
		    RollSMSUnderAgent,
		    IsAgentNameChanged,
		    LabelCashSecretPlay,
		    LabelCreditSecretPlay,
		    LabelIsFreeMargin,
		    IsExtGrp,
		    IsSunAppTransfer,
		    SunAppTransferLimit,
		    StoreLock,
		    StoreNoInt,
		    NoIVR,
		    FreeHandlingFee,
		    StoreNegative,
		    StoreNegativeAmt,
		    InternalUse,
		    StoreOutPeriodLimit,
		    StoreOutPeriodLimitAmt,
		    StoreOutOneTimeLimit,
		    StoreOutOneTimeLimitAmt,
		    UpdBy,
		    UpdDt,
			RecordState
		)		
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY AgentCodeIn ),		
				AgentCodeIn,
				RollSMSUnderAgent,
				IsAgentNameChanged,
				LabelCashSecretPlay,
				LabelCreditSecretPlay,
				LabelIsFreeMargin,
				IsExtGrp,
				IsSunAppTransfer,
				SunAppTransferLimit,
				StoreLock,
				StoreNoInt,
				NoIVR,
				FreeHandlingFee,
				StoreNegative,
				StoreNegativeAmt,
				InternalUse,
				StoreOutPeriodLimit,
				StoreOutPeriodLimitAmt,
				StoreOutOneTimeLimit,
				StoreOutOneTimeLimitAmt,
				UpdBy,
				UpdDt,
				'U'
        FROM OPENJSON(@pJson) WITH (	
			AgentCodeIn	varchar(14)	'$.AgentCodeIn',
			RollSMSUnderAgent	char(1) '$.RollSMSUnderAgent',
			IsAgentNameChanged	char(1)	'$.IsAgentNameChanged',
			LabelCashSecretPlay	char(1)'$.LabelCashSecretPlay',
			LabelCreditSecretPlay	char(1)	'$.LabelCreditSecretPlay',
			LabelIsFreeMargin	char(1)'$.LabelIsFreeMargin',
			IsExtGrp	char(1) '$.IsExtGrp', 
			IsSunAppTransfer	varchar(1)	'$.IsSunAppTransfer',
			SunAppTransferLimit	numeric(18, 4)	'$.SunAppTransferLimit',
			StoreLock	char(1)'$.StoreLock',
			StoreNoInt	varchar(1)	'$.StoreNoInt',
			NoIVR	varchar(1)	'$.NoIVR',
			FreeHandlingFee	char(1)	'$.FreeHandlingFee',
			StoreNegative	char(1)	'$.StoreNegative',
			StoreNegativeAmt	decimal(18, 4)'$.StoreNegativeAmt',
			InternalUse	char(1)	'$.InternalUse',
			StoreOutPeriodLimit	char(1)	'$.StoreOutPeriodLimit',
			StoreOutPeriodLimitAmt	numeric(18, 4)	'$.StoreOutPeriodLimitAmt',
			StoreOutOneTimeLimit	char(1)	'$.StoreOutOneTimeLimit',
			StoreOutOneTimeLimitAmt	numeric(18, 4)	'$.StoreOutOneTimeLimitAmt',
			UpdBy bigint '$.UpdBy',
			UpdDt datetime2(7) '$.UpdDt'
		)

		 

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetProcessAgentSetting))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetProcessAgentSetting WHERE RowNum = @sLoopStart) = 'I' BEGIN
					 SET @pErrCode = 1;
					RAISERROR ('Insert operation is not allowed', 16, 1);
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetProcessAgentSetting WHERE RowNum = @sLoopStart) = 'U' BEGIN
								

				SET @sXMLmAgentExt = ''

				SET @sXMLmAgentExt = 
					(SELECT 
						ae.wAgentCodeIn ,
						ae.wOutsideCreditRemark ,
						ae.wIntroducerCredit ,
						ae.wUpdBy ,
						ae.wUpdDt ,
						ae.wStopM ,
						ae.wStopMRecoverCount,
						ae.wStopSettleTran ,
						ae.wCreditBlackList ,
						ae.wLastSettleDt ,
						ae.wLastOverdueSettleDt ,
						ae.wExpCreditAmt ,
						ae.wStopExp ,
						ae.wExpAutoPay ,
						ae.wMarketLevelType ,
						ae.wAccAppFormData ,
						ae.wAccAppFormSignRID ,
						ae.wSmallAmount ,
						dsspas.RollSMSUnderAgent AS wRollSMSUnderAgent,
						ae.wDownloadSunCityApp,
						ae.wSubscribeSunCity,
						ae.wIntroSunChat,
						ae.wDoNotDistrubList,
						ae.wCardValidFrom,
						ae.wFirstChoiceMessage,
						ae.wMembershipClubRemark,
						dsspas.InternalUse AS wInternalUse,
						ae.wPlaceOfIssue,
						ae.wBindingSunAppTel,
						ae.wIsSupremacy,
						dsspas.StoreOutPeriodLimit AS wStoreOutPeriodLimit,
						dsspas.StoreOutPeriodLimitAmt AS wStoreOutPeriodLimitAmt,
						dsspas.StoreOutOneTimeLimit AS wStoreOutOneTimeLimit,
						dsspas.StoreOutOneTimeLimitAmt AS wStoreOutOneTimeLimitAmt,
						ae.wIsManualAgentType,
						ae.wIsPatron,
						ae.wIsMDCount,
						ae.wMDAdjust,
						ae.wIsNewsSubscripted,
						ae.wIsIntroSunChat,
						ae.wIsOnDontDisturbList,
						ae.wAgentTypeRemark,
						ae.wExtGrpProfitRate,
						dsspas.IsExtGrp AS wIsExtGrp,
						dsspas.LabelCashSecretPlay AS wLabelCashSecretPlay,
						dsspas.LabelCreditSecretPlay AS wLabelCreditSecretPlay,
						dsspas.LabelIsFreeMargin AS wLabelIsFreeMargin,
						ae.wIsFamous,
						dsspas.SunAppTransferLimit AS wSunAppTransferLimit,
						dsspas.IsSunAppTransfer AS wIsSunAppTransfer,
						ae.wIsSpecApprovedCredit,
						ae.wProvinceCode,
						ae.wCityCode,
						ae.wCountyCode,
						ae.wStreetCode,
						ae.wIsCompRelate,
						ae.wAgentCodeIn_CompRelate,
						dsspas.IsAgentNameChanged AS wIsAgentNameChanged,
						dsspas.FreeHandlingFee AS wFreeHandlingFee
					FROM
						#sDataSet_SetProcessAgentSetting dsspas
					INNER JOIN
						mAgentExt ae ON dsspas.AgentCodeIn = ae.wAgentCodeIn
		
						FOR XML  RAW('Record'), ROOT('DataSet')
					)
					
					IF	(ISNULL(@sXMLmAgentExt,'')!='')
					BEGIN   
						EXEC RollsMary.spa.SetAgentExt @sXMLmAgentExt, 'U', @pMainCompNo, 'Y', @sNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT

						IF @pErrCode > 0 BEGIN			
						RAISERROR ('UPDATE Agent Ext ERROR', 16, 1);
						END            
					END


					
					SET @sXMLmAgent = (
						SELECT ma.RowID, ma.wCompNo, ma.wCageCodeIn, ma.wAgentCode, ma.wSubCode, ma.wAgentCodeIn, ma.wCName, ma.wEName,
								ma.wNickName, ma.wSex, ma.wBirthDate, ma.wAddress, ma.wTel, ma.wTelSMS, ma.wTelSMS_Roll, ma.wIDType, ma.wIDNo,
								ma.wNationality, ma.wProvince, ma.wLang1, ma.wLang2, ma.wEmail, ma.wRemark, ma.wGroupRemark, ma.wWebPassword,
								ma.wAgentLevel, ma.wUpLvlAgentCodeIn, ma.wIntroducerCodeIn, ma.wIntroducerCodeIn2, ma.wIntroducerRemark,
								ma.wAllLevelAgentCodeIn, ma.wMemberCardNo, ma.wAuComm, ma.wAuStore, ma.wAuIOU, ma.wAuRoom, ma.wAuTicket,
								ma.wAuExp, ma.wAuStoreBook, ma.wAuOther, ma.wAuOtherRemark, ma.wRelateAgentCodeIn, ma.wAccountType,
								ma.wAccountType1, ma.wCreateDate, ma.wTerminateDate, ma.wLineGrp, ma.wStatus, ma.wCurAgentCodeIn,
								ma.wCurAgentCode, ma.wType, 
								wUpdBy = @sUpdBy, 
								wUpdDt = @sUpdDt, 
								ma.wTelSMS_IOU, dsspas.StoreLock AS wStoreLock, dsspas.StoreNegative AS wStoreNegative, ma.wSort1,
								ma.wSort2, ma.wSort3, ma.wShareJoinDate, ma.wIsShareGrp, ma.wShareLevel, ma.wStoreAmt, dsspas.StoreNoInt AS wStoreNoInt,
								ma.wTelSMS_Exp, ma.wSmsSingleRoom, ma.wTelOther, ma.wIntroducerStaff, ma.wAuthIdentity, ma.wCity, ma.wAuthBy,
								ma.wInternalRemark, ma.wGroupNo, ma.wAgentNo, ma.wAgentCode_Src, ma.wAgentCode_Old, ma.wShareGrp,
								ma.wAgentCode_Display, ma.wInternalUse, ma.wAcctType, ma.wAppliedBy, ma.wTitle, ma.wTitleOther, ma.wLastName,
								ma.wFirstName, ma.wPinyin, ma.wPhoneOthers, ma.wPhoneSameAsSms, ma.wSmsTested, ma.wWeibo, ma.wQQ, ma.wFacebook,
								ma.wOtherSocialMedia, ma.wPostalCode, ma.wStaffReferral, ma.wSpokenLang, ma.wSpokenOther, ma.wWrittenLang,
								ma.wContactMethod, ma.wHasNameCard, ma.wDtCrt, ma.wDtApproved, ma.wCountry, ma.wTempAppId, ma.wPassptExpiry,
								ma.wApprovedby, ma.wCrtby, ma.wCanBeElite, ma.wIsInterestedInGoft, ma.wIsBindingMobileSunApps,
								ma.wIsNameCardProvided, ma.wOverseasVIPExp, ma.wOverseasVIPExpDtl, ma.wAgentType, ma.wLevelType,
								ma.wHoldStoreCashChip, ma.wOperateAppsPwd, ma.wFailCnt, ma.wOperateAppsDeviceID, ma.wTelSMS_OpIntroducer,
								dsspas.StoreNegativeAmt AS wStoreNegativeAmt, ma.wIVRPwd, ma.wOccupation, ma.wAssetsReport, ma.wOverseasTimes, ma.wOverseasArea,
								ma.wOverseasFrequency, ma.wOtherCageCredit, ma.wOtherCage, ma.wOtherCageType, ma.wPost, ma.wAuShopping,
								ma.wTelSMS_Foreign, ma.wCounty, ma.wIOUContractNo, ma.wCashIOUContractNo, ma.wRelation, ma.wRelativeName,
								ma.wRelativeDepartment, ma.wAgentCreateAmt, ma.wOperateBidPwd, ma.wPercentAgent, ma.wPercentPlayer,
								ma.wIsDirectCreditAcc, dsspas.NoIVR AS wNoIVR, ma.wImportRid, ma.wFormNumber, ma.wViewGrp, ma.wWeChat, ma.wIDExpireDate,
								ma.wExpTerminate, ma.wExpAutoTransfer, ma.wSMS_Remark, ma.wWhatsapp, ma.wLine, ma.wExpireDatetime,
								ma.wEliteMember, ma.wOthersIDType, ma.wTelebetCurrCode, ma.wIsSysTelbPw, ma.wTelbCashType,
								ma.wLvl2CreditContractNo ,
								ma.wGroupID
						FROM dbo.mAgent ma
						INNER JOIN #sDataSet_SetProcessAgentSetting dsspas
							ON dsspas.AgentCodeIn = ma.wAgentCodeIn
					FOR XML RAW('Record'), ROOT('DataSet'));

					IF	(ISNULL(@sXMLmAgent,'')!='')
					BEGIN 
						EXEC RollsMary.spa.SetAgent @pXML = @sXMLmAgent, -- xml
							@pActionType = 'U', -- char(1)
							@pMainCompNo = @pMainCompNo, -- int
							@pNonceToken = @sNonceToken, -- varchar(64)
							@pErrCode = @pErrCode OUTPUT, -- int
							@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

						IF @pErrCode > 0 BEGIN
						RAISERROR ('UPDATE SetAgent ERROR', 16, 1);
						END
					END	

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetProcessAgentSetting where RowNum = @sLoopStart) = 'D' BEGIN
					 SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
			
				END


				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID
			FROM #sDataSet_SetProcessAgentSetting		
		END
		

       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;
	END TRY
    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
			
        END;
        ELSE
            THROW;
    END CATCH;
	
		
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL
        DROP TABLE #baseInputDatatable;

	IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentSetting') IS NOT NULL
        DROP TABLE #sDataSet_SetProcessAgentSetting;
END
GO
