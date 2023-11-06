SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spa].[SetAgentNation]
	@pMainCompNo			INT,
	@pXML					XML,	
	@pNonceToken			VARCHAR(64), 
	@pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT

As
BEGIN
	SET NOCOUNT ON;

	DECLARE 
		@sBeginTranCount		INT = 0,
        @sDocHandle				INT,
		@sAgentCodeIn			VARCHAR(14),
		@sProvinceCode			VARCHAR(14),
		@sCountyCode			VARCHAR(14),
		@sCityCode				VARCHAR(14),
		@sCountyCode_Check		VARCHAR(14),
		@sCityCode_Check		VARCHAR(14),
		@sUpdBy                 BIGINT,
		@sAuthBy                BIGINT,
		@sUpdDt					DATETIME2(7),
		@sActionType			VARCHAR(1),
		@sRollCompNo			INT,
		@sRollTranDtlRID		BIGINT,
		@sAgentExtXmlNew		NVARCHAR(MAX),
		@sAgentExtXMLOrg		NVARCHAR(MAX),
		@sAgentXml				NVARCHAR(MAX),
		@sIsNationNotMatch		CHAR(1);

	
	DECLARE @sRtn TABLE (
	    wAgentCodeIn		VARCHAR(14)
	)
	--SELECT * FROM @sRtn; RETURN;
	
	Create table #sAgentSet
	(
		wAgentCodeIn varchar(14)
	);

	SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';


	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	SELECT
    	*
    INTO
    	#sDataSet_Nation
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wAgentCodeIn VARCHAR(14), wProvinceCode VARCHAR(14), wCountyCode VARCHAR(14), wCityCode VARCHAR(14), 
		wUpdBy BIGINT, wAuthBy BIGINT, wUpdDt DATETIME2(7), wActionType VARCHAR(1), wRollCompNo INT, wRollTranDtlRID BIGINT
	)
	SELECT 
		@sAgentCodeIn = wAgentCodeIn, 
		@sProvinceCode = wProvinceCode, 
		@sCountyCode = wCountyCode, 
		@sCityCode = wCityCode, 
		@sUpdBy = wUpdBy,
		@sAuthBy = wAuthBy,
		@sUpdDt = wUpdDt,
		@sActionType = wActionType,
		@sRollCompNo = wRollCompNo,
		@sRollTranDtlRID = wRollTranDtlRID
	FROM #sDataSet_Nation

	IF (SELECT ma.wNationality FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn) <> 'CHN'
	BEGIN
		RETURN;
	END 

	-- Check Level 2
	SELECT @sCityCode_Check = mcd.wCountryDtlCode 
	FROM dbo.mCountryDtl mcd
	WHERE mcd.wCountryDtlCode = @sCityCode
		AND mcd.wLevel = 2
		AND mcd.wRefRID = @sProvinceCode

	IF (ISNULL(@sCityCode_Check, '') <> @sCityCode) BEGIN
		SET @sCityCode = ''
		SET @sCountyCode = ''
		SET @sIsNationNotMatch = 'Y';
	END 

	IF (@sCountyCode <> '') BEGIN
		-- Check Level 3
		SELECT @sCountyCode_Check = mcd.wCountryDtlCode 
		FROM dbo.mCountryDtl mcd
		WHERE mcd.wCountryDtlCode = @sCountyCode
			AND mcd.wLevel = 3
			AND mcd.wRefRID = @sCityCode
		
		IF (ISNULL(@sCountyCode_Check, '') <> @sCountyCode) BEGIN			
			SET @sCountyCode = ''
			SET @sIsNationNotMatch = 'Y'
		END 

	END 

	IF (@sIsNationNotMatch = 'Y')
		RETURN;
	
	BEGIN TRY

		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		SET @sAgentExtXMLOrg =
					(SELECT TOP 1 * 
						FROM [dbo].[mAgentExt]
						WHERE wAgentCodeIn = @sAgentCodeIn
							FOR XML RAW('Record'), ROOT('DataSet'));

	
		SET @sAgentExtXmlNew = (
			SELECT 
				mae.wAgentCodeIn, 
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
				mae.wExpAutoPay, 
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
				@sUpdBy AS wUpdBy, 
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
				mae.wIsNewsSubscripted, 
				mae.wIsIntroSunChat,
				mae.wIsOnDontDisturbList, 
				mae.wAgentTypeRemark, 
				mae.wExtGrpProfitRate, 
				mae.wIsExtGrp, 
				mae.wLabelCashSecretPlay,
				mae.wLabelCreditSecretPlay, 
				mae.wLabelIsFreeMargin, 
				mae.wIsFamous, 
				mae.wSunAppTransferLimit,
				mae.wIsSunAppTransfer,
				mae.wIsSpecApprovedCredit, 
				@sProvinceCode AS wProvinceCode, 
				@sCityCode AS wCityCode, 
				@sCountyCode AS wCountyCode, 
				mae.wStreetCode, 
				mae.wIsCompRelate,
				mae.wAgentCodeIn_CompRelate,
				@sRollCompNo AS wRollCompNo,
				@sRollTranDtlRID AS wRollTranDtlRID,
				@sAuthBy AS wAuthBy,
				mae.wIsAgentNameChanged,
				mae.wIsCFTransfer
			FROM dbo.mAgentExt mae
			WHERE mae.wAgentCodeIn = @sAgentCodeIn
			FOR XML RAW('Record'), ROOT('DataSet')
		);

		IF	(ISNULL(@sAgentExtXmlNew,'')!='')
		BEGIN
			INSERT INTO #sAgentSet
			EXEC [spa].[SetAgentExt] @sAgentExtXmlNew, 'U', @pMainCompNo, 'Y', '',NULL, @pErrCode OUT, @pErrMsg OUT

			IF (@pErrCode != 0)
			begin
				RAISERROR (@pErrMsg, 11, 1)
			END
		END

		SET @sAgentXml = (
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
					ma.wTelSMS_IOU, ma.wStoreLock, ma.wStoreNegative, ma.wSort1,
					ma.wSort2, ma.wSort3, ma.wShareJoinDate, ma.wIsShareGrp, ma.wShareLevel, ma.wStoreAmt, ma.wStoreNoInt,
					ma.wTelSMS_Exp, ma.wSmsSingleRoom, ma.wTelOther, ma.wIntroducerStaff, ma.wAuthIdentity, ma.wCity, ma.wAuthBy,
					ma.wInternalRemark, ma.wGroupNo, ma.wAgentNo, ma.wAgentCode_Src, ma.wAgentCode_Old, ma.wShareGrp,
					ma.wAgentCode_Display, ma.wInternalUse, ma.wAcctType, ma.wAppliedBy, ma.wTitle, ma.wTitleOther, ma.wLastName,
					ma.wFirstName, ma.wPinyin, ma.wPhoneOthers, ma.wPhoneSameAsSms, ma.wSmsTested, ma.wWeibo, ma.wQQ, ma.wFacebook,
					ma.wOtherSocialMedia, ma.wPostalCode, ma.wStaffReferral, ma.wSpokenLang, ma.wSpokenOther, ma.wWrittenLang,
					ma.wContactMethod, ma.wHasNameCard, ma.wDtCrt, ma.wDtApproved, ma.wCountry, ma.wTempAppId, ma.wPassptExpiry,
					ma.wApprovedby, ma.wCrtby, ma.wCanBeElite, ma.wIsInterestedInGoft, ma.wIsBindingMobileSunApps,
					ma.wIsNameCardProvided, ma.wOverseasVIPExp, ma.wOverseasVIPExpDtl, ma.wAgentType, ma.wLevelType,
					ma.wHoldStoreCashChip, ma.wOperateAppsPwd, ma.wFailCnt, ma.wOperateAppsDeviceID, ma.wTelSMS_OpIntroducer,
					ma.wStoreNegativeAmt, ma.wIVRPwd, ma.wOccupation, ma.wAssetsReport, ma.wOverseasTimes, ma.wOverseasArea,
					ma.wOverseasFrequency, ma.wOtherCageCredit, ma.wOtherCage, ma.wOtherCageType, ma.wPost, ma.wAuShopping,
					ma.wTelSMS_Foreign, ma.wCounty, ma.wIOUContractNo, ma.wCashIOUContractNo, ma.wRelation, ma.wRelativeName,
					ma.wRelativeDepartment, ma.wAgentCreateAmt, ma.wOperateBidPwd, ma.wPercentAgent, ma.wPercentPlayer,
					ma.wIsDirectCreditAcc, ma.wNoIVR, ma.wImportRid, ma.wFormNumber, ma.wViewGrp, ma.wWeChat, ma.wIDExpireDate,
					ma.wExpTerminate, ma.wExpAutoTransfer, ma.wSMS_Remark, ma.wWhatsapp, ma.wLine, ma.wExpireDatetime,
					ma.wEliteMember, ma.wOthersIDType, ma.wTelebetCurrCode, ma.wIsSysTelbPw, ma.wTelbCashType,
					ma.wLvl2CreditContractNo,
					ma.wGroupID
			FROM dbo.mAgent ma
			WHERE ma.wAgentCodeIn = @sAgentCodeIn
			FOR XML RAW('Record'), ROOT('DataSet')
		);

		IF	(ISNULL(@sAgentXml,'')!='')
		BEGIN
			INSERT INTO #sAgentSet 
			EXEC spa.SetAgent 
				@pXML = @sAgentXml, -- xml
				@pActionType = 'U', -- char(1)
				@pMainCompNo = @pMainCompNo, -- int
				@pNonceToken = @pNonceToken, -- varchar(64)
				@pErrCode = @pErrCode OUT, -- int
				@pErrMsg = @pErrMsg OUT -- nvarchar(200)

			IF (@pErrCode != 0)
			begin
				RAISERROR (@pErrMsg, 11, 1)
			END
		END	 


		EXEC [spa].[ProcessTranLog] 'eRollTran', NULL, @sActionType, @sAgentExtXmlNew, @sAgentExtXMLOrg, @pErrCode OUTPUT, @pErrMsg OUTPUT;

		SELECT DISTINCT sas.wAgentCodeIn FROM #sAgentSet sas

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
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

		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#sAgentSet') IS NOT NULL
		DROP TABLE #sAgentSet 
END
GO
