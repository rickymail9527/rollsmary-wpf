SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[SetAgentUpdateAction]
	@pXML			XML,
	@pUpdBy			BIGINT ,
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE     
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sAgentRowID			BIGINT = 0,	
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sXML_Agent				XML,
		@sXML_AgentExt			XML

	DECLARE @vDataSet_SetAgentUpdate TABLE(
	wAgentCodeIn VARCHAR(14),
	wOccupation  NVARCHAR(50),
	wPost  NVARCHAR(50),
	wAssetsReport NVARCHAR(100),
	wAgentCreateAmt  NVARCHAR(20),
	wCounty  NVARCHAR(50),
	wCity NVARCHAR(20),
	wIsNameCardProvided CHAR(1),
	wExpAutoPay CHAR(1),
	wIsNewsSubscripted CHAR(1),
	wIsIntroSunChat CHAR(1),
	wIsOnDontDisturbList CHAR(1),
	wRelation NVARCHAR(50),
	wRelativeName NVARCHAR(30),
	wRelativeDepartment NVARCHAR(50),
	wProfessionCode VARCHAR(30), -- added on 05/10/2020 (OP 40782)
	wProfessionRemark NVARCHAR(1000), -- added on 05/10/2020 (OP 40782)
	wProfessionPosition NVARCHAR(100), -- added on 05/10/2020 (OP 40782)
	wSourceOfFundCode VARCHAR(30), -- added on 05/10/2020 (OP 40782)
	wSourceOfFundRemark NVARCHAR(1000) -- added on 05/10/2020 (OP 40782)

	);

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


		INSERT INTO @vDataSet_SetAgentUpdate
	(	wAgentCodeIn,
		wOccupation,
		wPost,
		wAssetsReport,
		wAgentCreateAmt,
		wCounty,
		wCity,
		wIsNameCardProvided,
		wExpAutoPay,
		wIsNewsSubscripted,
		wIsIntroSunChat,
		wIsOnDontDisturbList,
		wRelation,
		wRelativeName,
		wRelativeDepartment,
		wProfessionCode, -- added on 05/10/2020 (OP 40782)
		wProfessionRemark, -- added on 05/10/2020 (OP 40782)
		wProfessionPosition, -- added on 05/10/2020 (OP 40782)
		wSourceOfFundCode, -- added on 05/10/2020 (OP 40782)
		wSourceOfFundRemark -- added on 05/10/2020 (OP 40782)
	)
	SELECT  wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)'),
			wOccupation = T.tmp.value('@wOccupation', 'NVARCHAR(50)'),
			wPost = T.tmp.value('@wPost', 'NVARCHAR(50)'),
			wAssetsReport = T.tmp.value('@wAssetsReport', 'NVARCHAR(100)'),
			wAgentCreateAmt = T.tmp.value('@wAgentCreateAmt', 'nvarchar(20)'),
			wCounty = T.tmp.value('@wCounty', ' nvarchar(50)'),
			wCity = T.tmp.value('@wCity', 'nvarchar(20)'),
			wIsNameCardProvided = T.tmp.value('@wIsNameCardProvided', ' CHAR(1)'),
			wExpAutoPay = T.tmp.value('@wExpAutoPay', 'CHAR(1)'),
			wIsNewsSubscripted = T.tmp.value('@wIsNewsSubscripted', 'CHAR(1)'),
			wIsIntroSunChat = T.tmp.value('@wIsIntroSunChat', 'CHAR(1)'),
			wIsOnDontDisturbList = T.tmp.value('@wIsOnDontDisturbList', 'CHAR(1)'),
			wRelation = T.tmp.value('@wRelation', 'NVARCHAR(50)'),
			wRelativeName = T.tmp.value('@wRelativeName', 'nvarchar(30)'),
			wRelativeDepartment = T.tmp.value('@wRelativeDepartment', 'nvarchar(50)'),
			wProfessionCode = T.tmp.value('@wProfessionCode', 'VARCHAR(30)'), -- added on 05/10/2020 (OP 40782)
			wProfessionRemark = T.tmp.value('@wProfessionRemark', 'NVARCHAR(1000)'), -- added on 05/10/2020 (OP 40782)
			wProfessionPosition = T.tmp.value('@wProfessionPosition', 'NVARCHAR(100)'), -- added on 05/10/2020 (OP 40782)
			wSourceOfFundCode = T.tmp.value('@wSourceOfFundCode', 'VARCHAR(30)'), -- added on 05/10/2020 (OP 40782)
			wSourceOfFundRemark = T.tmp.value('@wSourceOfFundRemark', 'NVARCHAR(1000)') -- added on 05/10/2020 (OP 40782)
	FROM @pXML.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)') IS NOT NULL;

	SELECT @sAgentRowID = CAST(wAgentCodeIn AS BIGINT) FROM @vDataSet_SetAgentUpdate

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

			-- 職業和資金來源選項 CHECKING 
			IF (SELECT COUNT(1) FROM @vDataSet_SetAgentUpdate AS vdssau WHERE vdssau.wProfessionCode = 'OTHERS' AND vdssau.wProfessionRemark = '') > 0 BEGIN
				SET @pErrCode = 1;
				SET @pErrMsg = N'職業選其他時, 備註必選填寫'; 
				RAISERROR(@pErrMsg, 11, 1);
			END

			IF (SELECT COUNT(1) FROM @vDataSet_SetAgentUpdate AS vdssau WHERE vdssau.wSourceOfFundCode = 'OTHERS' AND vdssau.wSourceOfFundRemark = '') > 0 BEGIN
				SET @pErrCode = 2;
				SET @pErrMsg = N'資金來源選其他時, 備註必選填寫'; 
				RAISERROR(@pErrMsg, 11, 1);
			END

			SET @sXML_Agent = '';
			SELECT @sXML_Agent = (
				 SELECT 
				 ma.RowID,
				 ma.wCompNo,
				 ma.wCageCodeIn,
				 ma.wAgentCode,
				 ma.wSubCode,
				 vdssau.wAgentCodeIn,
				 ma.wCName,
				 ma.wEName,
				 ma.wNickName,
				 ma.wSex,
				 ma.wBirthDate,
				 ma.wAddress,
				 ma.wTel,
				 ma.wTelSMS,
				 ma.wTelSMS_Roll,
				 ma.wIDType,
				 ma.wIDNo,
				 ma.wNationality,
				 ma.wProvince,
				 ma.wLang1,
				 ma.wLang2,
				 ma.wEmail,
				 ma.wRemark,
				 ma.wGroupRemark,
				 ma.wWebPassword,
				 ma.wAgentLevel,
				 ma.wUpLvlAgentCodeIn,
				 ma.wIntroducerCodeIn,
				 ma.wIntroducerCodeIn2,
				 ma.wIntroducerRemark,
				 ma.wAllLevelAgentCodeIn,
				 ma.wMemberCardNo,
				 ma.wAuComm,
				 ma.wAuStore,
				 ma.wAuIOU,
				 ma.wAuRoom,
				 ma.wAuTicket,
				 ma.wAuExp,
				 ma.wAuStoreBook,
				 ma.wAuOther,
				 ma.wAuOtherRemark,
				 ma.wRelateAgentCodeIn,
				 ma.wAccountType,
				 ma.wAccountType1,
				 ma.wCreateDate,
				 ma.wTerminateDate,
				 ma.wLineGrp,
				 ma.wStatus,
				 ma.wCurAgentCodeIn,
				 ma.wCurAgentCode,
				 ma.wType,
				 @pUpdBy AS wUpdBy,
				 @sUpdDt AS wUpdDt,
				 ma.wTelSMS_IOU,
				 ma.wStoreLock,
				 ma.wStoreNegative,
				 ma.wSort1,
				 ma.wSort2,
				 ma.wSort3,
				 ma.wShareJoinDate,
				 ma.wIsShareGrp,
				 ma.wShareLevel,
				 ma.wStoreAmt,
				 ma.wStoreNoInt,
				 ma.wTelSMS_Exp,
				 ma.wSmsSingleRoom,
				 ma.wTelOther,
				 ma.wIntroducerStaff,
				 ma.wAuthIdentity,
				 CASE WHEN ISNULL(vdssau.wCity, '') = '' THEN ma.wCity ELSE vdssau.wCity END AS wCity,
				 ma.wAuthBy,
				 ma.wInternalRemark,
				 ma.wGroupNo,
				 ma.wAgentNo,
				 ma.wAgentCode_Src,
				 ma.wAgentCode_Old,
				 ma.wShareGrp,
				 ma.wAgentCode_Display,
				 ma.wInternalUse,
				 ma.wAcctType,
				 ma.wAppliedBy,
				 ma.wTitle,
				 ma.wTitleOther,
				 ma.wLastName,
				 ma.wFirstName,
				 ma.wPinyin,
				 ma.wPhoneOthers,
				 ma.wPhoneSameAsSms,
				 ma.wSmsTested,
				 ma.wWeibo,
				 ma.wQQ,
				 ma.wFacebook,
				 ma.wOtherSocialMedia,
				 ma.wPostalCode,
				 ma.wStaffReferral,
				 ma.wSpokenLang,
				 ma.wSpokenOther,
				 ma.wWrittenLang,
				 ma.wContactMethod,
				 ma.wHasNameCard,
				 ma.wDtCrt,
				 ma.wDtApproved,
				 ma.wCountry,
				 ma.wTempAppId,
				 ma.wPassptExpiry,
				 ma.wApprovedby,
				 ma.wCrtby,
				 ma.wCanBeElite,
				 ma.wIsInterestedInGoft,
				 ma.wIsBindingMobileSunApps,
				 CASE WHEN ISNULL(vdssau.wIsNameCardProvided, '') = '' THEN ma.wIsNameCardProvided ELSE vdssau.wIsNameCardProvided END AS wIsNameCardProvided,
				 ma.wOverseasVIPExp,
				 ma.wOverseasVIPExpDtl,
				 ma.wAgentType,
				 ma.wLevelType,
				 ma.wHoldStoreCashChip,
				 ma.wOperateAppsPwd,
				 ma.wFailCnt,
				 ma.wOperateAppsDeviceID,
				 ma.wTelSMS_OpIntroducer,
				 ma.wStoreNegativeAmt,
				 ma.wIVRPwd,
				 CASE WHEN ISNULL(vdssau.wOccupation, '') = '' THEN ma.wOccupation ELSE vdssau.wOccupation END AS wOccupation,
				 CASE WHEN ISNULL(vdssau.wAssetsReport, '') = '' THEN ma.wAssetsReport ELSE vdssau.wAssetsReport END AS wAssetsReport,
				 ma.wOverseasTimes,
				 ma.wOverseasArea,
				 ma.wOverseasFrequency,
				 ma.wOtherCageCredit,
				 ma.wOtherCage,
				 ma.wOtherCageType,
				 CASE WHEN ISNULL(vdssau.wPost, '') = '' THEN ma.wPost ELSE vdssau.wPost END AS wPost,
				 ma.wAuShopping,
				 ma.wTelSMS_Foreign,
				 CASE WHEN ISNULL(vdssau.wCounty, '') = '' THEN ma.wCounty ELSE vdssau.wCounty END AS wCounty,
				 ma.wIOUContractNo,
				 ma.wCashIOUContractNo,
				 CASE WHEN ISNULL(vdssau.wRelation, '') = '' THEN NULL ELSE vdssau.wRelation END AS wRelation,
				 CASE WHEN ISNULL(vdssau.wRelativeName, '') = '' THEN NULL ELSE vdssau.wRelativeName END AS wRelativeName,
				 CASE WHEN ISNULL(vdssau.wRelativeDepartment, '') = '' THEN NULL ELSE vdssau.wRelativeDepartment END AS wRelativeDepartment,
				 CASE WHEN ISNULL(vdssau.wAgentCreateAmt, '') = '' THEN ma.wAgentCreateAmt ELSE vdssau.wAgentCreateAmt END AS wAgentCreateAmt,
				 ma.wOperateBidPwd,
				 ma.wPercentAgent,
				 ma.wPercentPlayer,
				 ma.wIsDirectCreditAcc,
				 ma.wNoIVR,
				 ma.wImportRid,
				 ma.wFormNumber,
				 ma.wViewGrp,
				 ma.wWeChat,
				 ma.wIDExpireDate,
				 ma.wExpTerminate,
				 ma.wExpAutoTransfer,
				 ma.wSMS_Remark,
				 ma.wWhatsapp,
				 ma.wLine,
				 ma.wExpireDatetime,
				 ma.wEliteMember,
				 ma.wOthersIDType,
				 ma.wTelebetCurrCode,
				 ma.wIsSysTelbPw,
				 ma.wTelbCashType,
				 ma.wLvl2CreditContractNo,
				 ma.wLineGrp_CompCName,
				 ma.wGroupID 
				 FROM RollsMary.dbo.mAgent ma
				 INNER JOIN @vDataSet_SetAgentUpdate vdssau ON vdssau.wAgentCodeIn = ma.wAgentCodeIn
				 FOR XML RAW('Record'), ROOT('DataSet')
			);

			SET @sXML_AgentExt = '';
			SELECT @sXML_AgentExt = (
				SELECT 
				vdssau.wAgentCodeIn,
                mae.wOutsideCreditRemark,
                mae.wIntroducerCredit,
                mae.wStopM,
                mae.wStopMRecoverCount,
                mae.wStopSettleTran,
                mae.wCreditBlackList,
                mae.wLastSettleDt,
                mae.wLastOverdueSettleDt,
                mae.wExpCreditAmt,
                mae.wStopExp,
                CASE WHEN ISNULL(vdssau.wExpAutoPay, '') = '' THEN mae.wExpAutoPay ELSE vdssau.wExpAutoPay END AS wExpAutoPay,
                mae.wMarketLevelType,
                mae.wAccAppFormData,
                mae.wAccAppFormSignRID,
                mae.wSmallAmount,
                mae.wRollSMSUnderAgent,
                mae.wDownloadSunCityApp,
                mae.wSubscribeSunCity,
                mae.wIntroSunChat,
                mae.wDoNotDistrubList,
                mae.wCardValidFrom,
                mae.wFirstChoiceMessage,
                mae.wMembershipClubRemark,
                mae.wInternalUse,
                mae.wPlaceOfIssue,
                mae.wBindingSunAppTel,
                @pUpdBy AS wUpdBy,
                @sUpdDt AS wUpdDt,
                mae.wIsSupremacy,
                mae.wStoreOutPeriodLimit,
                mae.wStoreOutPeriodLimitAmt,
                mae.wStoreOutOneTimeLimit,
                mae.wStoreOutOneTimeLimitAmt,
                mae.wIsManualAgentType,
                mae.wIsPatron,
                mae.wIsMDCount,
                mae.wMDAdjust,
				CASE WHEN ISNULL(vdssau.wIsNewsSubscripted, '') = '' THEN mae.wIsNewsSubscripted ELSE vdssau.wIsNewsSubscripted END AS wIsNewsSubscripted,
				CASE WHEN ISNULL(vdssau.wIsIntroSunChat, '') = '' THEN mae.wIsIntroSunChat ELSE vdssau.wIsIntroSunChat END AS wIsIntroSunChat,
				CASE WHEN ISNULL(vdssau.wIsOnDontDisturbList, '') = '' THEN mae.wIsOnDontDisturbList ELSE vdssau.wIsOnDontDisturbList END AS wIsOnDontDisturbList,
                mae.wAgentTypeRemark,
                mae.wExtGrpProfitRate,
                mae.wIsExtGrp,
                mae.wLabelCashSecretPlay,
                mae.wLabelCreditSecretPlay,
                mae.wLabelIsFreeMargin,
                mae.wIsFamous,
                mae.wSunAppTransferLimit,
                mae.wIsSpecApprovedCredit,
                mae.wProvinceCode,
                mae.wCityCode,
                mae.wCountyCode,
                mae.wStreetCode,
				mae.wIsCompRelate,
                mae.wAgentCodeIn_CompRelate,
                mae.wStatusRecoverCount,
                mae.wFollowByUsrID,
                mae.wAuRemark,
                mae.wAuRemarkValue,
                mae.wIsSpecialCreateAcct,
                mae.wSpecialCreateDept,
                mae.wSpecialCreateContent,
                mae.wIsSpecialCreateQualified,
                mae.wOtherLineGrpStoreNegative,
                mae.wOtherLineGrpStoreNegativeAmt,
				mae.wIsAgentNameChanged,
				vdssau.wProfessionCode AS wProfessionCode,
				vdssau.wProfessionRemark AS wProfessionRemark,
				vdssau.wProfessionPosition AS wProfessionPosition,
				vdssau.wSourceOfFundCode AS wSourceOfFundCode,
				vdssau.wSourceOfFundRemark AS wSourceOfFundRemark
				FROM RollsMary.dbo.mAgentExt mae INNER JOIN @vDataSet_SetAgentUpdate vdssau ON vdssau.wAgentCodeIn = mae.wAgentCodeIn
				FOR XML RAW('Record'), ROOT('DataSet')
			);
					EXEC RollsMary.spa.SetAgent @pXML = @sXML_Agent,                 -- xml
					                            @pActionType = 'U',            -- char(1)
					                            @pMainCompNo = @pMainCompNo,             -- int
					                            @pNonceToken = '',            -- varchar(64)
					                            @pErrCode = @pErrCode OUTPUT, -- int
					                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;

	
		EXEC RollsMary.spa.SetAgentExt @pXML = @sXML_AgentExt,                 -- xml
		                               @pActionType = 'U',            -- char(1)
		                               @pMainCompNo = @pMainCompNo,             -- int
		                               @pRtnTable = '',              -- char(1)
		                               @pNonceToken = '',            -- varchar(64)
									   @pLogDetail = NULL,
		                               @pErrCode = @pErrCode OUTPUT, -- int
		                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;
		
		EXEC RollsMary.spa.SynRecToOtherParties @pCompMainNo = @pMainCompNo,             -- int
		                                        @pActionName = 'AGENT',            -- varchar(100)
		                                        @pSyncRefRowID = @sAgentRowID,           -- bigint
		                                        @pSyncData = NULL,            -- xml
		                                        @pActionType = 'I',            -- varchar(10)
		                                        @pErrCode = @pErrCode OUTPUT, -- int
		                                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;
		
			
					
       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		
    END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH


END
GO
