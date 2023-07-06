SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[ActionAgentExtMembership] (
      @pXML XML,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64),
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
)
AS
/* Test 
DECLARE @vErrCode INT, @vErrMsg NVARCHAR(200)
EXEC [spa].[ActionAgentExtMembership]
	N'<DataSet><Record wAgentCodeIn="1000010180" wIsNewsSubscripted="Y" wIsIntroSunChat="Y" wIsOnDontDisturbList="Y" wUpdDt="2017-02-20T00:00:00" wUpdBy="1"/></DataSet>',
	'U', 99, '', @vErrCode, @vErrMsg
SELECT @vErrCode, @vErrMsg
*/
BEGIN
	SET NOCOUNT ON;

	DECLARE 
		@vBeginTranCount INT = 0,
		@vNow DATETIME2,
		@vDocHandle INT,
		@vXMLAgentExt NVARCHAR(MAX),
		@vXMLAgent NVARCHAR(MAX)

	SET @vBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0, @pErrMsg = '';
	SET @vNow = dbo.fnUTC8Now();

	 BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pXML;
	    
	    --  
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wAgentCodeIn ) ,
                *
        INTO    #sDataSet_AgentExtMembership
        FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
		WITH (
			wAgentCodeIn VARCHAR(14), 
			wIsNewsSubscripted CHAR(1), wIsIntroSunChat CHAR(1), wIsOnDontDisturbList CHAR(1),
			wUpdDt DATETIME2, wUpdBy BIGINT
		);

		 --better don't put everything within try, for example
	     --getting mSysTable value
	     --getting currency, period, mCompany ...

		IF @vBeginTranCount = 0 BEGIN
			BEGIN TRAN;
		END;

		-- UPDATE AgentExt
		-- PRINT [dbo].[fnGetAllFieldNameInTable]('mAgentExt', 'ae', 'N', '', '', '')
		SET @vXMLAgentExt = (
		SELECT
			ae.wAgentCodeIn, ae.wOutsideCreditRemark, ae.wIntroducerCredit, ae.wStopM, ae.wStopMRecoverCount, ae.wStopSettleTran, ae.wCreditBlackList, ae.wLastSettleDt, ae.wLastOverdueSettleDt, ae.wExpCreditAmt, ae.wStopExp, ae.wExpAutoPay, ae.wMarketLevelType, ae.wAccAppFormData, ae.wAccAppFormSignRID, ae.wSmallAmount, ae.wRollSMSUnderAgent, ae.wDownloadSunCityApp, ae.wSubscribeSunCity, ae.wIntroSunChat, ae.wDoNotDistrubList, ae.wCardValidFrom, ae.wFirstChoiceMessage, ae.wMembershipClubRemark, ae.wInternalUse, ae.wPlaceOfIssue, ae.wBindingSunAppTel, ae.wUpdBy, ae.wUpdDt, ae.wIsSupremacy, ae.wStoreOutPeriodLimit, ae.wStoreOutPeriodLimitAmt, ae.wStoreOutOneTimeLimit, ae.wStoreOutOneTimeLimitAmt, ae.wIsManualAgentType, ae.wIsPatron, ae.wIsMDCount, ae.wMDAdjust, 
			wIsNewsSubscripted = tmp.wIsNewsSubscripted, wIsIntroSunChat = tmp.wIsIntroSunChat, wIsOnDontDisturbList = tmp.wIsOnDontDisturbList, 
			ae.wAgentTypeRemark, ae.wExtGrpProfitRate, ae.wIsExtGrp, ae.wLabelCashSecretPlay, ae.wLabelCreditSecretPlay, ae.wLabelIsFreeMargin, ae.wIsFamous , ae.wSunAppTransferLimit, ae.wIsSunAppTransfer, ae.wIsSpecApprovedCredit , ae.wPlaceOfIssue, ae.wProvinceCode, ae.wCityCode, ae.wCountyCode, ae.wStreetCode, ae.wIsCompRelate, ae.wAgentCodeIn_CompRelate, ae.wIsAgentNameChanged, ae.wIsCFTransfer
		FROM
			dbo.mAgentExt ae
		INNER JOIN
			#sDataSet_AgentExtMembership tmp ON ae.wAgentCodeIn = tmp.wAgentCodeIn
		FOR XML RAW('Record'), ROOT('DataSet'));

		IF	(ISNULL(@vXMLAgent,'')!='')
		BEGIN 
			EXEC spa.SetAgentExt @pXML = @vXMLAgentExt, -- xml
				@pActionType = 'U', -- char(1)
				@pMainCompNo = @pMainCompNo, -- int
				@pRtnTable = 'Y',
				@pNonceToken = @pNonceToken, -- varchar(64)
				@pLogDetail = NULL,
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

			IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE SetAgent Ext ERROR', 16, 1);
			END
		END	

		-- Update Agent
		SET @vXMLAgent = (
			SELECT ma.RowID, ma.wCompNo, ma.wCageCodeIn, ma.wAgentCode, ma.wSubCode, ma.wAgentCodeIn, ma.wCName, ma.wEName,
					ma.wNickName, ma.wSex, ma.wBirthDate, ma.wAddress, ma.wTel, ma.wTelSMS, ma.wTelSMS_Roll, ma.wIDType, ma.wIDNo,
					ma.wNationality, ma.wProvince, ma.wLang1, ma.wLang2, ma.wEmail, ma.wRemark, ma.wGroupRemark, ma.wWebPassword,
					ma.wAgentLevel, ma.wUpLvlAgentCodeIn, ma.wIntroducerCodeIn, ma.wIntroducerCodeIn2, ma.wIntroducerRemark,
					ma.wAllLevelAgentCodeIn, ma.wMemberCardNo, ma.wAuComm, ma.wAuStore, ma.wAuIOU, ma.wAuRoom, ma.wAuTicket,
					ma.wAuExp, ma.wAuStoreBook, ma.wAuOther, ma.wAuOtherRemark, ma.wRelateAgentCodeIn, ma.wAccountType,
					ma.wAccountType1, ma.wCreateDate, ma.wTerminateDate, ma.wLineGrp, ma.wStatus, ma.wCurAgentCodeIn,
					ma.wCurAgentCode, ma.wType, 
					wUpdBy = ae.wUpdBy, 
					wUpdDt = ae.wUpdDt, 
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
					ma.wEliteMember, ma.wOthersIDType, 
					ma.wTelebetCurrCode, ma.wIsSysTelbPw, ma.wTelbCashType, 
					ma.wLvl2CreditContractNo ,
					ma.wGroupID
			FROM dbo.mAgent ma
			INNER JOIN #sDataSet_AgentExtMembership tmp
				ON tmp.wAgentCodeIn = ma.wAgentCodeIn
		FOR XML RAW('Record'), ROOT('DataSet'));
		
		IF	(ISNULL(@vXMLAgent,'')!='')
		BEGIN 
			EXEC spa.SetAgent @pXML = @vXMLAgent, -- xml
				@pActionType = 'U', -- char(1)
				@pMainCompNo = @pMainCompNo, -- int
				@pNonceToken = @pNonceToken, -- varchar(64)
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
				
			IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE SetAgent ERROR', 16, 1);
			END
		END	

	END TRY
	BEGIN CATCH
		DECLARE @vErrorNum INT ,
			@vCatchErrorMessage NVARCHAR(4000) ,
			@xstate INT ,
			@vProcedureName VARCHAR(100) ,
			@vRtnCodeLog INT ,
			@vErrMessageLog NVARCHAR(4000);
		
		SET  @vErrorNum = ERROR_NUMBER();
		SET  @vCatchErrorMessage = ERROR_MESSAGE();
		SET  @xstate = XACT_STATE();
		SET  @vProcedureName = OBJECT_NAME(@@PROCID);
		
		IF ISNULL(@pErrCode, 0) = 0
			BEGIN
				SET @pErrCode = 999;
			END;
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @vErrorNum, ') ',
							  @vCatchErrorMessage);
		
		IF @vBeginTranCount = 0 BEGIN
			IF @xstate != 0
				ROLLBACK;
			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @vProcedureName, @pErrMsg, @vRtnCodeLog OUTPUT, @vErrMessageLog OUTPUT;
		END
		ELSE
			THROW;
	END CATCH
	
	EXEC sp_xml_removedocument @vDocHandle;

	IF OBJECT_ID('tempdb..#sDataSet_AgentExtMembership') IS NOT NULL
		DROP TABLE #sDataSet_AgentExtMembership
END
GO
