SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	-- Level 1
	Declare @sAgentXml xml = N'<DataSet><Record 
		wLineGrp="#" 
		wUpLvlAgentCode="" 
		wNewAgentCode="#" 
		wNewAgentCName="Testing Agent Line C #" 
		wNewAgentEName="Testing Agent Line E #" 
		wNewAgentLevel="1"/></DataSet>'
	EXEC [qa].[SetTestingAgentLine] @sAgentXml

	-- Level 2 (1線)
	Declare @sAgentXml xml = N'<DataSet><Record 
		wLineGrp="#" 
		wUpLvlAgentCode="#" 
		wNewAgentCode="#B" 
		wNewAgentCName="Agent #B C" 
		wNewAgentEName="Agent #B E"
		wNewAgentLevel="2"
		wNewShareGrp="#B" 
		wNewGroupNo="#19" 
		wNewAgentNo=""
		wNewAgentTelNo="86-91255000"
		wNewAgentSMSTelNo="86-91234560"
		wNewShareGrpLevel = "1" /></DataSet>'
	EXEC [qa].[SetTestingAgentLine] @sAgentXml

	-- Level 4 (2線)
	Declare @sAgentXml xml = N'<DataSet><Record 
		wLineGrp="#" 
		wUpLvlAgentCode="#A1" 
		wNewAgentCode="#AD" 
		wNewAgentCName="Agent #AD C" 
		wNewAgentEName="Agent #AD E"
		wNewAgentLevel="4"
		wNewShareGrp="#AD" 
		wNewGroupNo="#21" 
		wNewAgentNo=""
		wNewAgentTelNo="86-91255000"
		wNewAgentSMSTelNo="86-91234560"
		wNewShareGrpLevel = "2" /></DataSet>'
	EXEC [qa].[SetTestingAgentLine] @sAgentXml

	-- Level 3
	Declare @sAgentXml xml = N'<DataSet><Record 
		wLineGrp="#" 
		wUpLvlAgentCode="#A" 
		wNewAgentCode="#A123" 
		wNewAgentCName="Agent #A123 C" 
		wNewAgentEName="Agent #A123 E"
		wNewAgentLevel="3"
		wNewAgentNo="123"
		wNewAgentTelNo="86-91255111"
		wNewAgentSMSTelNo="86-91234761" /></DataSet>'
	EXEC [qa].[SetTestingAgentLine] @sAgentXml
*/

CREATE PROCEDURE [qa].[SetTestingAgentLine] (
	@pAgentXml XML
)
AS 
	SET NOCOUNT ON;
	SET XACT_ABORT ON  

BEGIN
	BEGIN TRY
		DECLARE @sBeginTranCount INT;
		DECLARE @sProcedureName NVARCHAR(2000) = OBJECT_NAME(@@PROCID);
		DECLARE @sMainCompNo INT, @sRowID BIGINT, @sCageCodeIn VARCHAR(14), @sCurrentDt DATETIME2
		DECLARE @sRtnCode INT, @sRtnMessage NVARCHAR(2000);
		DECLARE @vDocHandle INT
		DECLARE @sLineGrp NVARCHAR(10), @sUpLvlAgentCode NVARCHAR(20), @sNewAgentCode NVARCHAR(40), @sNewAgentCName NVARCHAR(100), @sNewAgentEName NVARCHAR(80), @sNewAgentLevel INT,
				@sNewShareGrp NVARCHAR(10), @sNewGroupNo NVARCHAR(10), @sNewAgentNo NVARCHAR(20), @sIsNewShareGrp VARCHAR(1)
		DECLARE @sNewAgentTelDialCode VARCHAR(5), @sNewAgentTelNo VARCHAR(20), @sNewAgentSMSTelDialCode VARCHAR(5), @sNewAgentSMSTelNo VARCHAR(20)
		DECLARE @sNewAgentCodeIn VARCHAR(14), @sUpLvlAgentCodeIn VARCHAR(14), @sNewAgentCodeInStr VARCHAR(100)
		DECLARE @sMAgentXml XML, @sUsrSMSTelXml XML, @sUsrSMSGroupSetXml XML, @sAgentCreditXml XML
		DECLARE @p4 INT, @p5 NVARCHAR(2000), @p11 INT
						
		SET @sBeginTranCount = @@trancount;
		SET @sMainCompNo = 10;
		SET @sCageCodeIn = '1000000001';
		SET @sCurrentDt = GETDATE();

		-- xml to table
		EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pAgentXml

		--INSERT INTO #sCreateAgent 
		--	(wLineGrp, wUpLvlAgentCode, wNewAgentCode, wNewAgentCName, wNewAgentEName, wNewAgentLevel, wNewShareGrp, wNewGroupNo)
		SELECT	@sLineGrp = wLineGrp, 
				@sUpLvlAgentCode = wUpLvlAgentCode, 
				@sNewAgentCode = wNewAgentCode, 
				@sNewAgentCName = ISNULL(wNewAgentCName, wNewAgentCode + ' CName'), 
				@sNewAgentEName = ISNULL(wNewAgentEName, wNewAgentCode + ' EName'),  
				@sNewAgentLevel = wNewAgentLevel, 
				@sNewShareGrp = ISNULL(wNewShareGrp, ''), 
				@sNewGroupNo = ISNULL(wNewGroupNo, ''),
				@sNewAgentNo = ISNULL(wNewAgentNo, ''),
				@sNewAgentTelDialCode = ISNULL(SUBSTRING(wNewAgentTelNo, 0,  CHARINDEX('-', wNewAgentTelNo)), ''),
				@sNewAgentTelNo = ISNULL(SUBSTRING(wNewAgentTelNo, CHARINDEX('-', wNewAgentTelNo)+1, 20), ''),
				@sNewAgentSMSTelDialCode =  ISNULL(SUBSTRING(wNewAgentSMSTelNo, 0,  CHARINDEX('-', wNewAgentSMSTelNo)), ''),
				@sNewAgentSMSTelNo = ISNULL(SUBSTRING(wNewAgentSMSTelNo, CHARINDEX('-', wNewAgentSMSTelNo)+1, 20), '')
        FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
		WITH (
			wLineGrp NVARCHAR(10), wUpLvlAgentCode NVARCHAR(20), wNewAgentCode NVARCHAR(40), wNewAgentCName NVARCHAR(100), wNewAgentEName NVARCHAR(80), wNewAgentLevel INT,
			wNewShareGrp NVARCHAR(10), wNewGroupNo NVARCHAR(10), wNewAgentNo NVARCHAR(20), wNewAgentTelNo VARCHAR(20), wNewAgentSMSTelNo VARCHAR(20)
		);

		IF (@sLineGrp = '') BEGIN
			SET @sRtnCode = 101
			SET @sRtnMessage = N'LineGrp必需輸入'
			RAISERROR (@sRtnMessage, 15, 1)
		END
		IF (@sNewShareGrp != '' AND @sNewGroupNo = '') BEGIN
			SET @sRtnCode = 105
			SET @sRtnMessage = N'NewGroupNo必需輸入 (Is ShareGrp)'
			RAISERROR (@sRtnMessage, 15, 1)
		END
		IF (@sNewAgentCode = '') BEGIN
			SET @sRtnCode = 102
			SET @sRtnMessage = N'新戶口必需輸入'
			RAISERROR (@sRtnMessage, 15, 1)
		END		
		IF EXISTS(SELECT TOP 1 * FROM dbo.mAgent WHERE wType = 'Agent' AND wStatus IN ('A', 'I') AND wAgentCode_Old=@sNewAgentCode) BEGIN
			SET @sRtnCode = 103
			SET @sRtnMessage = N'新戶口已存左 - ' + @sNewAgentCode
			RAISERROR (@sRtnMessage, 15, 1)
		END
		IF @sUpLvlAgentCode <> '' AND NOT EXISTS(SELECT TOP 1 * FROM dbo.mAgent WHERE wType = 'Agent' AND wStatus IN ('A', 'I') AND wAgentCode_Old=@sUpLvlAgentCode) BEGIN
			SET @sRtnCode = 104
			SET @sRtnMessage = N'上線戶口不存左 - ' + @sUpLvlAgentCode
			RAISERROR (@sRtnMessage, 15, 1)
		END

		-- Update LineGrp, New Agent Level, ShareGrp, Group No
		SET @sIsNewShareGrp = 'N'
		IF (@sUpLvlAgentCode = '') BEGIN -- Level 1
			SET @sNewAgentLevel = 1;
		END
		ELSE IF (@sNewShareGrp <> '') BEGIN	-- Share Grp (Level 2, 4)
			SET @sIsNewShareGrp = 'Y';
			SET @sNewAgentNo = '';
			SELECT @sLineGrp = wLineGrp, @sUpLvlAgentCodeIn = wAgentCodeIn, @sNewAgentLevel = wAgentLevel + 1 
			FROM dbo.mAgent 
			WHERE wType = 'Agent' AND wStatus IN ('A', 'I') AND wAgentCode_Old = @sUpLvlAgentCode
		END
		ELSE BEGIN
			SELECT @sLineGrp = wLineGrp, @sUpLvlAgentCodeIn = wAgentCodeIn, @sNewAgentLevel = wAgentLevel + 1, @sNewShareGrp = wShareGrp, @sNewGroupNo = wGroupNo
			FROM dbo.mAgent 
			WHERE wType = 'Agent' AND wStatus IN ('A', 'I') AND wAgentCode_Old = @sUpLvlAgentCode
		END		

SELECT @sLineGrp, @sUpLvlAgentCode, @sNewAgentCode, @sNewAgentCName, @sNewAgentEName, @sNewAgentLevel, @sNewShareGrp, @sNewGroupNo, @sNewAgentNo, @sNewAgentTelDialCode, @sNewAgentTelNo, @sNewAgentSMSTelDialCode, @sNewAgentSMSTelNo

		/* Begin Tran */
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END

		/* Handle Agent Level 1*/
		IF @sNewAgentLevel = 1 BEGIN
			/* mAgent, mAgentExt, mAgentLevel */
			IF EXISTS (SELECT * FROM dbo.mAgent m WHERE m.wLineGrp =@sLineGrp)
			BEGIN
				SET @sRtnCode = 201
				SET @sRtnMessage = N'Line already existed'
				RAISERROR (@sRtnMessage, 11, 1)
			END
			
			SET @sNewAgentCode = @sLineGrp;	

			EXEC spa.GetRowID  @sMainCompNo,   'mAgent',   @sRowID OUTPUT;
			SET @sNewAgentCodeIn = CAST(@sRowID AS VARCHAR(14));

			INSERT INTO [dbo].[mAgent]
				(
				RowID,  wCompNo,  wCageCodeIn,   wAgentCode,   wSubCode,  wAgentCodeIn,  wCName,    wEName,
				wNickName,   wSex,  wBirthDate,   wAddress,   wTel,
				wTelSMS,  wTelSMS_Roll,  wIDType,  wIDNo,   wNationality,   wProvince,
				wLang1, wLang2, wEmail,wRemark,  wGroupRemark, wWebPassword, wAgentLevel,
				wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2,  wIntroducerRemark,wAllLevelAgentCodeIn, wMemberCardNo, wAuComm,  wAuStore,  wAuIOU,
				wAuRoom,  wAuTicket, wAuExp, wAuStoreBook,  wAuOther,  wAuOtherRemark,  wRelateAgentCodeIn,  wAccountType,  wAccountType1,
				wCreateDate,  wTerminateDate, wLineGrp, wStatus,  wCurAgentCodeIn,  wCurAgentCode,  wType,   wUpdBy,
				wUpdDt,  wTelSMS_IOU,  wStoreLock,  wStoreNegative,  wSort1, wSort2, wSort3,  wShareJoinDate,  wIsShareGrp,
				wShareLevel, wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom,
				wTelOther, wIntroducerStaff, wAuthIdentity,  wCity, wAuthBy,
				wInternalRemark, wGroupNo,  wAgentNo, wAgentCode_Src, wAgentCode_Old,wShareGrp,
				wAgentCode_Display,wInternalUse,  wAcctType, wAppliedBy,  wTitle, wTitleOther,  wLastName,
				wFirstName,  wPinyin,  wPhoneOthers,  wPhoneSameAsSms,  wSmsTested,  wWeibo,  wQQ,
				wFacebook, wOtherSocialMedia,  wPostalCode,  wStaffReferral,  wSpokenLang,   wSpokenOther,
				wWrittenLang, wContactMethod, wHasNameCard, wDtCrt, wDtApproved,
				wCountry, wTempAppId,  wPassptExpiry,  wApprovedby,  wCrtby,  wCanBeElite, wIsInterestedInGoft,wIsBindingMobileSunApps, wIsNameCardProvided,   wOverseasVIPExp,
				wOverseasVIPExpDtl,  wAgentType,  wLevelType,   wHoldStoreCashChip,  wOperateAppsPwd,  wFailCnt,  wOperateAppsDeviceID,  wTelSMS_OpIntroducer,  wStoreNegativeAmt,
				wIVRPwd,  wOccupation, wAssetsReport,  wOverseasTimes,
				wOverseasArea, wOverseasFrequency, wOtherCageCredit,  wOtherCage,  wOtherCageType, wPost, wAuShopping,
				wTelSMS_Foreign,  wCounty, wIOUContractNo,   wCashIOUContractNo,   wRelation,
				wRelativeName, wRelativeDepartment, wAgentCreateAmt, wOperateBidPwd,  wPercentAgent,
				wPercentPlayer,  wIsDirectCreditAcc, wNoIVR, wImportRid,  wFormNumber, wViewGrp, wWeChat,  wIDExpireDate,
				wExpTerminate, wExpAutoTransfer, wSMS_Remark, wWhatsapp,
				wLine, wExpireDatetime,  wEliteMember,  wLvl2CreditContractNo,  wLineGrp_CompCName, wGroupID 
				)
            
			SELECT 
						   RowID					= @sRowID,
						   wCompNo					= @sMainCompNo,
						   wCageCodeIn				= @sCageCodeIn,
						   wAgentCode				= @sNewAgentCode,
						   wSubCode					= '',
						   wAgentCodeIn				= @sNewAgentCodeIn,
						   wCName					= @sNewAgentCName,
						   wEName					= @sNewAgentEName,
						   wNickName				= @sNewAgentCName,
						   wSex						= 'M',
						   wBirthDate				= @sCurrentDt,
						   wAddress					= '',
						   wTel						= '+85312312312',
						   wTelSMS					= '+85323423423',
						   wTelSMS_Roll				= '+85334534534',
						   wIDType					= '',
						   wIDNo					= '',
						   wNationality				= '',
						   wProvince				= '',
						   wLang1					= '',
						   wLang2					= '',
						   wEmail					= '',
						   wRemark					= '',
						   wGroupRemark				= '',
						   wWebPassword				= '',
						   wAgentLevel				= 1,
						   wUpLvlAgentCodeIn		= '',
						   wIntroducerCodeIn		= '',
						   wIntroducerCodeIn2		= '',
						   wIntroducerRemark		= '',
						   wAllLevelAgentCodeIn		= '|' + @sNewAgentCodeIn + '|',
						   wMemberCardNo			= '',
						   wAuComm					= 0,
						   wAuStore					= 0,
						   wAuIOU					= 0,
						   wAuRoom					= 0,
						   wAuTicket				= 0,
						   wAuExp					= 0,
						   wAuStoreBook				= 0,
						   wAuOther					= 0,
						   wAuOtherRemark			= '',
						   wRelateAgentCodeIn		= '',
						   wAccountType				= '1',
						   wAccountType1			= '',
						   wCreateDate				= @sCurrentDt,
						   wTerminateDate			= null,
						   wLineGrp					= @sLineGrp,
						   wStatus					= 'A',
						   wCurAgentCodeIn			= '',
						   wCurAgentCode			= '',
						   wType					= 'AGENT',
						   wUpdBy					= 1000000000,
						   wUpdDt					= @sCurrentDt,
						   wTelSMS_IOU				= '+85311223344',
						   wStoreLock				= '',
						   wStoreNegative			= 'N',
						   wSort1					= @sLineGrp,
						   wSort2					= '',
						   wSort3					= '',
						   wShareJoinDate			= null,
						   wIsShareGrp				= '',
						   wShareLevel				= null,
						   wStoreAmt				= 0,
						   wStoreNoInt				= 'N',
						   wTelSMS_Exp				= '+85355577788',
						   wSmsSingleRoom			= '',
						   wTelOther				= '',
						   wIntroducerStaff			= '',
						   wAuthIdentity			= '',
						   wCity					= '',
						   wAuthBy					= 1000000000,
						   wInternalRemark			= '',
						   wGroupNo					= '',
						   wAgentNo					= @sLineGrp,
						   wAgentCode_Src			= @sLineGrp,
						   wAgentCode_Old			= @sLineGrp,
						   wShareGrp				= null,
						   wAgentCode_Display		= @sLineGrp,
						   wInternalUse				= '',
						   wAcctType				= '',
						   wAppliedBy				= '',
						   wTitle					= '',
						   wTitleOther				= '',
						   wLastName				= '',
						   wFirstName				= '',
						   wPinyin					= '',
						   wPhoneOthers				= '',
						   wPhoneSameAsSms			= '',
						   wSmsTested				= '',
						   wWeibo					= '',
						   wQQ						= '',
						   wFacebook				= '',
						   wOtherSocialMedia		= '',
						   wPostalCode				= '',
						   wStaffReferral			= '',
						   wSpokenLang				= '',
						   wSpokenOther				= '',
						   wWrittenLang				= 'HKG',
						   wContactMethod			= '',
						   wHasNameCard				= 0,
						   wDtCrt					= null,
						   wDtApproved				= null,
						   wCountry					= '',
						   wTempAppId				= 0,
						   wPassptExpiry			= null,
						   wApprovedby				= 0,
						   wCrtby					= 0,
						   wCanBeElite				= ' ',
						   wIsInterestedInGoft		= ' ',
						   wIsBindingMobileSunApps	= ' ',
						   wIsNameCardProvided		= ' ',
						   wOverseasVIPExp			= ' ',
						   wOverseasVIPExpDtl		= 'N',
						   wAgentType				= 'AGENT',
						   wLevelType				= '',
						   wHoldStoreCashChip		= 0,
						   wOperateAppsPwd			= '',
						   wFailCnt					= null,
						   wOperateAppsDeviceID		= '',
						   wTelSMS_OpIntroducer		= '+85315786546',
						   wStoreNegativeAmt		= 0,
						   wIVRPwd					= null,
						   wOccupation				= '',
						   wAssetsReport			= '',
						   wOverseasTimes			= '',
						   wOverseasArea			= '',
						   wOverseasFrequency		= '',
						   wOtherCageCredit			= '',
						   wOtherCage				= '',
						   wOtherCageType			= '',
						   wPost					= '',
						   wAuShopping				= ' ',
						   wTelSMS_Foreign			= '',
						   wCounty					= '',
						   wIOUContractNo			= '',
						   wCashIOUContractNo		= '',
						   wRelation				= '',
						   wRelativeName			= '',
						   wRelativeDepartment		= '',
						   wAgentCreateAmt			= 0,
						   wOperateBidPwd			= '',
						   wPercentAgent			= '',
						   wPercentPlayer			= '',
						   wIsDirectCreditAcc		= 'N',
						   wNoIVR					= '',
						   wImportRid				= null,
						   wFormNumber				= '',
						   wViewGrp					= '',
						   wWeChat					= '',
						   wIDExpireDate			= null,
						   wExpTerminate			= null,
						   wExpAutoTransfer			= null,
						   wSMS_Remark				= '',
						   wWhatsapp				= '',
						   wLine					= '',
						   wExpireDatetime			= null,
						   wEliteMember				= '',
						   wLvl2CreditContractNo	= '',
						   wLineGrp_CompCName		= '',
						   wGroupID					= ''

			INSERT INTO [dbo].[mAgentExt]
				(
					wAgentCodeIn, wStopM, wStopMRecoverCount,  wStopSettleTran,  wCreditBlackList,
					wExpCreditAmt,   wStopExp, wExpAutoPay,   wMarketLevelType,  wAccAppFormData, wSmallAmount,
					wRollSMSUnderAgent, wDownloadSunCityApp,  wSubscribeSunCity,  wIntroSunChat,  wDoNotDistrubList,
					wFirstChoiceMessage,  wMembershipClubRemark,  wInternalUse,
					wPlaceOfIssue,  wBindingSunAppTel,  wUpdBy,  wUpdDt, wIsSupremacy, wStoreOutPeriodLimit,
					wStoreOutPeriodLimitAmt,  wStoreOutOneTimeLimit, wStoreOutOneTimeLimitAmt,  wIsManualAgentType, wIsPatron,
					wIsMDCount,   wMDAdjust,  wIsNewsSubscripted, wIsIntroSunChat, wIsOnDontDisturbList,  wAgentTypeRemark,
					wExtGrpProfitRate,  wIsExtGrp, wLabelCashSecretPlay,
					wLabelCreditSecretPlay,  wLabelIsFreeMargin, wIsFamous, wSunAppTransferLimit,  wIsSpecApprovedCredit,  wProvinceCode,  wCityCode, wCountyCode,  wStreetCode,
					wIsCompRelate, wAgentCodeIn_CompRelate, wFollowByUsrID,  wIsSpecialCreateAcct,  wSpecialCreateDept,wSpecialCreateContent,  wIsSpecialCreateQualified,    wOtherLineGrpStoreNegative,
					wOtherLineGrpStoreNegativeAmt,   wPokerNickName,  wIsActivatePoker, wIsInsurePoker, wIsPokerMNotic)
   
			   SELECT
							wAgentCodeIn                  = CAST(@sRowID AS VARCHAR(14)),
							wStopM                        = 'N',
							wStopMRecoverCount            = 0,
							wStopSettleTran               = 'N',
							wCreditBlackList              = 'N',
							wExpCreditAmt                 = 0.0000,
							wStopExp                      = 'N',
							wExpAutoPay                   = 'N',
							wMarketLevelType              = 'EMPTY',
							wAccAppFormData               = '',
							wSmallAmount                  = 'N',
							wRollSMSUnderAgent            = 'N',
							wDownloadSunCityApp           = 'N',
							wSubscribeSunCity             = 'N',
							wIntroSunChat                 = 'N',
							wDoNotDistrubList             = 'N',
							wFirstChoiceMessage           = 0,
							wMembershipClubRemark         = '',
							wInternalUse                  = 'N',
							wPlaceOfIssue                 = '',
							wBindingSunAppTel             = '',
							wUpdBy                        = 1000000000,
							wUpdDt                        = @sCurrentDt,
							wIsSupremacy                  = 'N',
							wStoreOutPeriodLimit          = 'N',
							wStoreOutPeriodLimitAmt       = 0.0000,
							wStoreOutOneTimeLimit         = 'N',
							wStoreOutOneTimeLimitAmt      = 0.0000,
							wIsManualAgentType            = '',
							wIsPatron                     = 'N',
							wIsMDCount                    = 'Y',
							wMDAdjust                     = 0,
							wIsNewsSubscripted            = 'N',
							wIsIntroSunChat               = 'N',
							wIsOnDontDisturbList          = 'N',
							wAgentTypeRemark              = '',
							wExtGrpProfitRate             = 0,
							wIsExtGrp                     = 'N',
							wLabelCashSecretPlay          = 'N',
							wLabelCreditSecretPlay        = 'N',
							wLabelIsFreeMargin            = 'N',
							wIsFamous                     = 'N',
							wSunAppTransferLimit          = 0,
							wIsSpecApprovedCredit         = 'N',
							wProvinceCode                 = '',
							wCityCode                     = '',
							wCountyCode                   = '',
							wStreetCode                   = '',
							wIsCompRelate                 = 'N',
							wAgentCodeIn_CompRelate       = '',
							wFollowByUsrID                = '',
							wIsSpecialCreateAcct          = 'N',
							wSpecialCreateDept            = '',
							wSpecialCreateContent         = '',
							wIsSpecialCreateQualified     = 'I',
							wOtherLineGrpStoreNegative    = 'N',
							wOtherLineGrpStoreNegativeAmt = 0,
							wPokerNickName                = '',
							wIsActivatePoker              = 'N',
							wIsInsurePoker                = 'N',
							wIsPokerMNotic                = 'N';

				
			-- Agent Level
			declare @sAgentLvl1_RowID bigint
			EXEC spa.GetRowID  @sMainCompNo,  'mAgentLevel',  @sAgentLvl1_RowID OUTPUT;

			insert into dbo.mAgentLevel
				(
					RowID,  wAgentCodeIn,  wAgentLevel,  wLvlAgentCodeIn,  wType, wEffectYearMth,  wExpireYearMth,  wIsShareGrp,  wShareLevel,  wGroupHasCapital )
  
			  SELECT
							RowID             = @sAgentLvl1_RowID,
							wAgentCodeIn,
							wAgentLevel,
							wUpLvlAgentCodeIn = @sNewAgentCodeIn,
							wType,
							wEffectYearMth    = '201510',
							wExpireYearMth    = '',
							wIsShareGrp       = '',
							wShareLevel       = null,
							wGroupHasCapital  = 0
						from
							dbo.mAgent
						where
							wAgentCodeIn = @sNewAgentCodeIn
							and wAgentLevel = 1;

			-- Checking
			PRINT 'NewAgentCodeIn: ' + ISNULL(@sNewAgentCodeIn, '')
			SELECT 'mAgent', * FROM dbo.mAgent WHERE  wAgentCodeIn IN (@sNewAgentCodeIn);
			SELECT 'mAgentExt', * FROM dbo.mAgentExt WHERE wAgentCodeIn IN (@sNewAgentCodeIn);
			SELECT 'mAgentLevel', * FROM dbo.mAgentLevel WHERE  wAgentCodeIn IN (@sNewAgentCodeIn);
			/*
				DELETE FROM dbo.mAgent WHERE  wAgentCodeIn IN ('xxx');
				DELETE FROM dbo.mAgentExt WHERE wAgentCodeIn IN ('xxx');
				DELETE FROM dbo.mAgentLevel WHERE  wAgentCodeIn IN ('xxx');
			*/
		END
		/* Handle Agent Level 2, 4 (IsShareGrp)*/
		ELSE IF @sIsNewShareGrp = 'Y' BEGIN
			/* mAgent, mAgentExt, mAgentLevel, eSettleItemSetLevel, eSettleItemSet, eUsrSMSGroupSet, eUsrSMSTel */
			IF EXISTS(SELECT TOP 1 * FROM dbo.mAgent WHERE wType = 'Agent' AND wStatus IN ('A', 'I') AND wGroupNo=@sNewGroupNo) BEGIN
				SET @sRtnCode = 103
				SET @sRtnMessage = N'新GroupNo已存左 - ' + @sNewAgentCode
				RAISERROR (@sRtnMessage, 15, 1)
			END

			-- Create Agent
			SET @sMAgentXml = CONVERT(xml,
				N'<DataSet><Record 
					RowID="0" wCompNo="' + CAST(@sMainCompNo AS VARCHAR) +'" wCageCodeIn="' + @sCageCodeIn +'" wAgentCode="' + @sNewGroupNo + @sNewAgentNo + '" wAgentCodeIn="." wCName="' + @sNewAgentCName + '" wEName="' + @sNewAgentEName + '" wSex="M" 
					wTelSMS="+' + @sNewAgentTelDialCode + @sNewAgentTelNo + '" wTelSMS_Roll="+' + @sNewAgentSMSTelDialCode + @sNewAgentSMSTelNo +'" wIDType="ID" wNationality="" wLang1="CN" wLang2="EN" wWebPassword="W/lNBHfPkKZHUKUzhO/nNA==" 
					wAgentLevel="' + CAST(@sNewAgentLevel AS  VARCHAR) + '" wUpLvlAgentCodeIn="' + @sUpLvlAgentCodeIn + '" wAccountType="1" wCreateDate="' + CONVERT(VARCHAR(30), @sCurrentDt, 121) + '" wLineGrp="' + @sLineGrp + '" wStatus="A" 
					wType="AGENT" wUpdBy="1000000000" wUpdDt="' + CONVERT(VARCHAR(30), @sCurrentDt, 121) + '" wTelSMS_IOU="" wStoreLock="N" wStoreNegative="N" wIsShareGrp="Y" wStoreNoInt="N" wTelSMS_Exp="" wAuthBy="0" 
					wGroupNo="' + @sNewGroupNo + '" wAgentNo="' + @sNewAgentNo + '" wAgentCode_Old="' + @sNewAgentCode + '" wShareGrp="' + @sNewShareGrp + '" wSpokenLang=""
					wSpokenOther="" wWrittenLang="" wContactMethod="" wCanBeElite=" " wIsInterestedInGoft=" " wIsBindingMobileSunApps=" " wIsNameCardProvided=" " wOverseasVIPExp=" " wOverseasVIPExpDtl="" wAgentType="" wLevelType="" 
					wHoldStoreCashChip="0" wStoreNegativeAmt="0" wOverseasArea="" wIOUContractNo="" wCashIOUContractNo="" wIsDirectCreditAcc="N" wNoIVR="N" wEliteMember="" wTelebetCurrCode="CNY" wIsSysTelbPw="Y" wTelbCashType="CREDIT" 
					wNationalityDesc=""/>
				</DataSet>')

			SET @sUsrSMSTelXml = CONVERT(xml,
				N'<DataSet>
					<Record RowID="0" wAgentCodeIn="." wType="AGENT" wDialCode="' + @sNewAgentSMSTelDialCode + '" wTel="' + @sNewAgentSMSTelNo + '" wSMSGrp="SMS_GRP_ACCOUNT" wSeq="0" wCountryCode="CHN" RecordState="I"/>
					<Record RowID="0" wAgentCodeIn="." wType="AGENT" wDialCode="' + @sNewAgentTelDialCode + '" wTel="' + @sNewAgentTelNo + '" wSMSGrp="TEL_GRP_TEL" wSeq="0" wCountryCode="CHN" wSunBinding="N" RecordState="I"/>
				</DataSet>')

			SET @sUsrSMSGroupSetXml = CONVERT(xml,
				N'<DataSet>
					<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_IOU" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_IOU" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_ROLLING" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_ROLLING" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_STORE" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_STORE" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_EXPENSE" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_EXPENSE" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_PROMO" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_PROMO" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_OTHER" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_OTHER" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
				</DataSet>')

			SET @p4=0			
			SET @p5=N'OK'			
			SET @p11=0
			EXEC sp_executesql N'EXEC @RETURN_VALUE = [spa].[SetAgentInsert] 
					@pSessionInfo = @p0, @pRtnCode = @p1 OUTPUT, @pErrMessage = @p2 OUTPUT, @pRowCompNo = @p3, @pMAgent = @p4, @pIsSyncOthLineGrp = @p5, @pUsrSMSTel = @p6, @pUsrSMSGroupSet = @p7',
					N'@p0 nvarchar(4000),@p1 int output,@p2 nvarchar(2000) output,@p3 int,@p4 xml,@p5 bit,@p6 xml,@p7 xml,@RETURN_VALUE int output',
					@p0=N'', @p1=@p4 OUTPUT, @p2=@p5 OUTPUT, @p3=@sMainCompNo, @p4=@sMAgentXml, @p5=1, @p6=@sUsrSMSTelXml, @p7=@sUsrSMSGroupSetXml, @RETURN_VALUE=@p11 OUTPUT
			--SELECT @p4, @p5, @p11
			
			IF @p4 <> 0 BEGIN
				SET @sRtnCode = @p4
				SET @sRtnMessage = @p5
				RAISERROR (@sRtnMessage, 15, 1)
			END

			-- Get Created Agent List
			SET @sNewAgentCodeIn = ISNULL((SELECT wAgentCodeIn FROM dbo.mAgent WHERE wType='AGENT' AND wStatus IN ('A', 'I') AND wAgentCode_Old=@sNewAgentCode), '')

			-- Checking		
			SELECT wAgentCodeIn 
			INTO #sCreateAgentList
			FROM dbo.mAgent 
			WHERE (wType='AGENT' AND wAgentCodeIn=@sNewAgentCodeIn) OR (wType<>'AGENT' AND wUpLvlAgentCodeIn=@sNewAgentCodeIn)

			SET @sNewAgentCodeInStr = (SELECT ',' + wAgentCodeIn FROM #sCreateAgentList GROUP BY wAgentCodeIn FOR XML PATH(''))

			PRINT 'NewAgentCodeIn: ' + @sNewAgentCodeInStr
			SELECT 'mAgent', * FROM dbo.mAgent WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList)
			SELECT 'mAgentExt', * FROM dbo.mAgentExt WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList)
			SELECT 'mAgentLevel', * FROM dbo.mAgentLevel WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList)
			SELECT 'eSettleItemSetLevel', * FROM dbo.eSettleItemSetLevel WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList)
			SELECT 'eSettleItemSetLevel', * FROM dbo.eSettleItemSetLevel WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList)
			SELECT 'eUsrSMSGroupSet', * FROM dbo.eUsrSMSGroupSet WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList)
			SELECT 'eUsrSMSTel', * FROM dbo.eUsrSMSTel WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList)
			SELECT 'eCreditTran', * FROM dbo.eCreditTran WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList)
		END
		/* Handle Agent Level >3 And Is Not ShareGrp */
		ELSE BEGIN

			-- Create Agent
			SET @sMAgentXml = CONVERT(xml,
				N'<DataSet><Record 
					RowID="0" wCompNo="' + CAST(@sMainCompNo AS VARCHAR) +'" wCageCodeIn="' + @sCageCodeIn +'" wAgentCode="' + @sNewGroupNo + @sNewAgentNo + '" wAgentCodeIn="." wCName="' + @sNewAgentCName + '" wEName="' + @sNewAgentEName + '" wSex="M" 
					wTelSMS="+' + @sNewAgentTelDialCode + @sNewAgentTelNo + '" wTelSMS_Roll="+' + @sNewAgentSMSTelDialCode + @sNewAgentSMSTelNo +'" wIDType="ID" wNationality="" wLang1="CN" wLang2="EN" wWebPassword="PIhUT5Zgsq4q0Go+ouzrQA==" 
					wAgentLevel="' + CAST(@sNewAgentLevel AS  VARCHAR) + '" wUpLvlAgentCodeIn="' + @sUpLvlAgentCodeIn + '" wAccountType="1" wCreateDate="' + CONVERT(VARCHAR(30), @sCurrentDt, 121) + '" wLineGrp="' + @sLineGrp + '" wStatus="A" 
					wType="AGENT" wUpdBy="1000000000" wUpdDt="' + CONVERT(VARCHAR(30), @sCurrentDt, 121) + '" wTelSMS_IOU="+' + @sNewAgentSMSTelDialCode + @sNewAgentSMSTelNo +'" wStoreLock="N" wStoreNegative="N" 
					wIsShareGrp=" " wStoreNoInt="N" wTelSMS_Exp="+' + @sNewAgentSMSTelDialCode + @sNewAgentSMSTelNo +'" wAuthBy="0" 
					wGroupNo="' + @sNewGroupNo + '" wAgentNo="' + @sNewAgentNo + '" wAgentCode_Old="' + @sNewAgentCode + '" wShareGrp="' + @sNewShareGrp + '" wSpokenLang="" 
					wSpokenOther="" wWrittenLang="" wContactMethod="" wCanBeElite=" " wIsInterestedInGoft=" " wIsBindingMobileSunApps=" " wIsNameCardProvided=" " wOverseasVIPExp=" " wOverseasVIPExpDtl="" wAgentType="" wLevelType="" 
					wHoldStoreCashChip="0" wStoreNegativeAmt="0" wOverseasArea="" wIOUContractNo="" wCashIOUContractNo="" wIsDirectCreditAcc="N" wNoIVR="N" wEliteMember="" wTelebetCurrCode="CNY" wIsSysTelbPw="Y" wTelbCashType="CREDIT" 
					wNationalityDesc=""/>
				</DataSet>')

			SET @sUsrSMSTelXml = CONVERT(xml,
				N'<DataSet>
					<Record RowID="0" wAgentCodeIn="." wType="AGENT" wDialCode="' + @sNewAgentSMSTelDialCode + '" wTel="' + @sNewAgentSMSTelNo + '" wSMSGrp="SMS_GRP_ACCOUNT" wSeq="0" wCountryCode="CHN" RecordState="I"/>
					<Record RowID="0" wAgentCodeIn="." wType="AGENT" wDialCode="' + @sNewAgentSMSTelDialCode + '" wTel="' + @sNewAgentSMSTelNo + '" wSMSGrp="SMS_GRP_COMMISSION" wSeq="0" wCountryCode="CHN" RecordState="I"/>
					<Record RowID="0" wAgentCodeIn="." wType="AGENT" wDialCode="' + @sNewAgentSMSTelDialCode + '" wTel="' + @sNewAgentSMSTelNo + '" wSMSGrp="SMS_GRP_EXPENSE" wSeq="0" wCountryCode="CHN" RecordState="I"/>
					<Record RowID="0" wAgentCodeIn="." wType="AGENT" wDialCode="' + @sNewAgentSMSTelDialCode + '" wTel="' + @sNewAgentSMSTelNo + '" wSMSGrp="SMS_GRP_IOU" wSeq="0" wCountryCode="CHN" RecordState="I"/>
					<Record RowID="0" wAgentCodeIn="." wType="AGENT" wDialCode="' + @sNewAgentSMSTelDialCode + '" wTel="' + @sNewAgentSMSTelNo + '" wSMSGrp="SMS_GRP_OTHER" wSeq="0" wCountryCode="CHN" RecordState="I"/>
					<Record RowID="0" wAgentCodeIn="." wType="AGENT" wDialCode="' + @sNewAgentSMSTelDialCode + '" wTel="' + @sNewAgentSMSTelNo + '" wSMSGrp="SMS_GRP_ROLLING" wSeq="0" wCountryCode="CHN" RecordState="I"/>
					<Record RowID="0" wAgentCodeIn="." wType="AGENT" wDialCode="' + @sNewAgentSMSTelDialCode + '" wTel="' + @sNewAgentSMSTelNo + '" wSMSGrp="SMS_GRP_STORE" wSeq="0" wCountryCode="CHN" RecordState="I"/>
					<Record RowID="0" wAgentCodeIn="." wType="AGENT" wDialCode="' + @sNewAgentSMSTelDialCode + '" wTel="' + @sNewAgentSMSTelNo + '" wSMSGrp="SMS_GRP_TELEBET" wSeq="0" wCountryCode="CHN" RecordState="I"/>
					<Record RowID="0" wAgentCodeIn="." wType="AGENT" wDialCode="' + @sNewAgentSMSTelDialCode + '" wTel="' + @sNewAgentSMSTelNo + '" wSMSGrp="SMS_GRP_PROMO" wSeq="0" wCountryCode="CHN" RecordState="I"/>
					<Record RowID="0" wAgentCodeIn="." wType="AGENT" wDialCode="' + @sNewAgentTelDialCode + '" wTel="' + @sNewAgentTelNo + '" wSMSGrp="TEL_GRP_TEL" wSeq="0" wCountryCode="CHN" wSunBinding="N" RecordState="I"/>
				</DataSet>')

			SET @sUsrSMSGroupSetXml = CONVERT(xml,
				N'<DataSet>
					<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_ACCOUNT" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_IOU" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_IOU" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_ROLLING" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_ROLLING" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_COMMISSION" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_STORE" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_STORE" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_EXPENSE" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_EXPENSE" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_TELEBET" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_PROMO" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_PROMO" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_OTHER" wOutputType="SMS_UO" wStatus="A" RecordState="I"/>
					<Record RowID="0" wSMSGrp="SMS_GRP_OTHER" wOutputType="APP_UO" wStatus="A" RecordState="I"/>
				</DataSet>')

			SET @p4=0
			SET @p5=N'OK'
			SET @p11=0
			EXEC sp_executesql N'EXEC @RETURN_VALUE = [spa].[SetAgentInsert] 
					@pSessionInfo = @p0, @pRtnCode = @p1 OUTPUT, @pErrMessage = @p2 OUTPUT, @pRowCompNo = @p3, @pMAgent = @p4, @pIsSyncOthLineGrp = @p5, @pUsrSMSTel = @p6, @pUsrSMSGroupSet = @p7',
					N'@p0 nvarchar(4000),@p1 int output,@p2 nvarchar(2000) output,@p3 int,@p4 xml,@p5 bit,@p6 xml,@p7 xml,@RETURN_VALUE int output',
					@p0=N'', @p1=@p4 OUTPUT, @p2=@p5 OUTPUT, @p3=@sMainCompNo, @p4=@sMAgentXml, @p5=1, @p6=@sUsrSMSTelXml, @p7=@sUsrSMSGroupSetXml, @RETURN_VALUE=@p11 OUTPUT

			IF @p4 <> 0 BEGIN
				SET @sRtnCode = @p4
				SET @sRtnMessage = @p5
				RAISERROR (@sRtnMessage, 15, 1)
			END

			-- Get Created Agent List
			SET @sNewAgentCodeIn = ISNULL((SELECT wAgentCodeIn FROM dbo.mAgent WHERE wType='AGENT' AND wStatus IN ('A', 'I') AND wAgentCode_Old=@sNewAgentCode), '')
			
			-- AgentCredit
			SET @sAgentCreditXml = CONVERT(xml,
				N'<DataSet><Record 
					RowID="0" wCompNo="' + CAST(@sMainCompNo AS VARCHAR) +'" wCageCodeIn="' + @sCageCodeIn +'" wCurDateTime="' + CONVERT(VARCHAR(30), @sCurrentDt, 121) + 
					'" wAgentCodeIn="' + @sNewAgentCodeIn + '" wType="LONGTERM" wCreditAmt="0" wCashLoanAmt="0" wCapitalAmt="0" 
					wCreditCapitalAmt="0" wCreditCapitalPresetAmt="0" wMthInterestAmt="0" wStoreCashChip="0" wMasterCasinoCreditAmt="0" wGuarantorCodeIn="' + @sUpLvlAgentCodeIn +  
					'" wCreateDate="' + CONVERT(VARCHAR(30), @sCurrentDt, 121) + '" wStatus="O" wUpdBy="1000000000" wUpdDt="' + CONVERT(VARCHAR(30), @sCurrentDt, 121) +  
					'" wURemark="" wAgentCode="X" wCName="X" wEName="X" wAllLevelAgentCodeIn="X" wLineGrp="X" wCreditForeign_Type="1" wCreditYellow_Type="1" 
					wCreditAmtDiff="0" wCapitalAmtDiff="0" wMthInterestAmtDiff="0" wCreditCapitalAmtDiff="0" wMasterCasinoCreditAmtDiff="0" wCashLoanAmtDiff="0" 
					wCreditAmtYellowDiff="0" wCreditAmtForeignDiff="0" wIOUContractNo="" wAuthBy="0" wLocationGrp="mac01" wCurrCode="HKD" wForeignCapitalAmt="0" 
					wForeignCapitalAmtDiff="0" wCreditDay="15" wPercent="0" wExtGrpCreditAmt="0" wExtGrpCreditAmtDiff="0" wCreditPresetAmt="0" wPokerCreditAmt="0" 
					wPokerCreditAmtDiff="0" wCreditAmtOrg="0" wCreditCapitalAmtOrg="0" wCapitalAmtOrg="0" wMthInterestAmtOrg="0" wCreditAmtYellowOrg="0" wCreditAmtForeignOrg="0" 
					wCashLoanAmtOrg="0" wMasterCasinoCreditAmtOrg="0" wForeignCapitalAmtOrg="0" wExtGrpCreditAmtOrg="0" wPokerCreditAmtOrg="0" wTotalAmt="0"/>
				</DataSet>')

			declare @p7_cr int
			set @p7_cr=0
			declare @p8_cr nvarchar(200)
			set @p8_cr=N'OK'
			declare @p9_cr int
			set @p9_cr=0
			exec sp_executesql N'EXEC @RETURN_VALUE = [spa].[SetAgentCreditInsert] 
				@pXML = @p0, @pActionType = @p1, @pMainCompNo = @p2, @pNonceToken = @p3, @pErrCode = @p4 OUTPUT, @pErrMsg = @p5 OUTPUT',
				N'@p0 xml,@p1 char(1),@p2 int,@p3 varchar(8000),@p4 int output,@p5 nvarchar(200) output,@RETURN_VALUE int output',
				@p0=@sAgentCreditXml,@p1='I',@p2=@sMainCompNo,@p3=NULL,@p4=@p7_cr output,@p5=@p8_cr output,@RETURN_VALUE=@p9_cr output
			--select @p7_cr, @p8_cr, @p9_cr
			
			IF @p7_cr <> 0 BEGIN
				SET @sRtnCode = @p7_cr
				SET @sRtnMessage = @p8_cr
				RAISERROR (@sRtnMessage, 15, 1)
			END		

			-- create 會員白卡列表
			/* No Need */

			-- Checking			
			SELECT wAgentCodeIn 
			INTO #sCreateAgentList2
			FROM dbo.mAgent 
			WHERE (wType='AGENT' AND wAgentCodeIn=@sNewAgentCodeIn) OR (wType<>'AGENT' AND wUpLvlAgentCodeIn=@sNewAgentCodeIn)

			SET @sNewAgentCodeInStr = (SELECT ',' + wAgentCodeIn FROM #sCreateAgentList2 GROUP BY wAgentCodeIn FOR XML PATH(''))

			--PRINT 'NewAgentCodeIn: ' + @sNewAgentCodeInStr
			SELECT 'mAgent', * FROM dbo.mAgent WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList2)
			SELECT 'mAgentExt', * FROM dbo.mAgentExt WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList2)
			SELECT 'mAgentLevel', * FROM dbo.mAgentLevel WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList2)
			SELECT 'eSettleItemSetLevel', * FROM dbo.eSettleItemSetLevel WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList2)
			SELECT 'eSettleItemSetLevel', * FROM dbo.eSettleItemSetLevel WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList2)
			SELECT 'eUsrSMSGroupSet', * FROM dbo.eUsrSMSGroupSet WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList2)
			SELECT 'eUsrSMSTel', * FROM dbo.eUsrSMSTel WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList2)
			SELECT 'eCreditTran', * FROM dbo.eCreditTran WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sCreateAgentList2)
		END

		/* Commit Tran */
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			--COMMIT
			ROLLBACK
		END

		SELECT @sRtnCode=0, @sRtnMessage='Successful';
		SELECT @sProcedureName AS wProcedureName , @sRtnCode AS wReturn , @sRtnMessage AS wMessage   
		RETURN 0	

	END TRY

	BEGIN CATCH	
		DECLARE	@sErrorNum INT,
				@sCatchErrorMessage NVARCHAR(4000),
				@xstate INT,
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000);
	        
		SELECT
			@sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE()		
	
		--SELECT @xstate   ;
		IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp		
			ROLLBACK;
		END
		PRINT @sCatchErrorMessage
		SET @sRtnMessage = ISNULL(@sRtnMessage, '') + @sCatchErrorMessage
		SELECT @sProcedureName AS wProcedureName , @sRtnCode AS wReturn , @sRtnMessage AS wMessage 

	   RETURN -1
  
	END CATCH
	
	EXEC sp_xml_removedocument @vDocHandle;

	IF OBJECT_ID('tempdb..#sCreateAgentList') IS NOT NULL
		DROP TABLE #sCreateAgentList
	IF OBJECT_ID('tempdb..#sCreateAgentList2') IS NOT NULL
		DROP TABLE #sCreateAgentList2	
END


/****** Testing ******/
/*
SELECT wGroupNo, wAgentCode_Old, wShareLevel, * FROM dbo.mAgent
WHERE wType='agent' AND wGroupNo LIKE '%#%'
*/

-- Level 1
/*
	Declare @sAgentXml xml = N'<DataSet><Record 
		wLineGrp="@" 
		wUpLvlAgentCode="" 
		wNewAgentCode="@" 
		wNewAgentCName="Testing Agent Line C #" 
		wNewAgentEName="Testing Agent Line E #" 
		wNewAgentLevel="1"/></DataSet>'
	EXEC [qa].[SetTestingAgentLine] @sAgentXml
*/	
/*
	SELECT * FROM dbo.mAgent WHERE  wAgentCodeIn IN ('10000000010139');
	SELECT * FROM dbo.mAgentExt WHERE wAgentCodeIn IN ('10000000010139');
	SELECT * FROM dbo.mAgentLevel WHERE  wAgentCodeIn IN ('10000000010139');
	/*
		DELETE FROM dbo.mAgent WHERE  wAgentCodeIn IN ('10000000010139');
		DELETE FROM dbo.mAgentExt WHERE wAgentCodeIn IN ('10000000010139');
		DELETE FROM dbo.mAgentLevel WHERE  wAgentCodeIn IN ('10000000010139');	
	*/
*/

-- Level 2, 4
/*
	Declare @sAgentXml xml = N'<DataSet><Record 
		wLineGrp="#" 
		wUpLvlAgentCode="#" 
		wNewAgentCode="#B" 
		wNewAgentCName="Agent #B C" 
		wNewAgentEName="Agent #B E"
		wNewAgentLevel="2"
		wNewShareGrp="#B"
		wNewGroupNo="#19" 
		wNewAgentNo=""
		wNewAgentTelNo="86-91255000"
		wNewAgentSMSTelNo="86-91234560" 
		wNewShareGrpLevel = "1" /></DataSet>'
	EXEC [qa].[SetTestingAgentLine] @sAgentXml

	Declare @sAgentXml xml = N'<DataSet><Record 
		wLineGrp="#" 
		wUpLvlAgentCode="#A1" 
		wNewAgentCode="#AD" 
		wNewAgentCName="Agent #AD C" 
		wNewAgentEName="Agent #AD E"
		wNewAgentLevel="4"
		wNewShareGrp="#AD" 
		wNewGroupNo="#21" 
		wNewAgentNo=""
		wNewAgentTelNo="86-91255000"
		wNewAgentSMSTelNo="86-91234560"
		wNewShareGrpLevel = "2" /></DataSet>'
	EXEC [qa].[SetTestingAgentLine] @sAgentXml
*/
/*
	SELECT 'mAgent', * FROM dbo.mAgent WHERE wAgentCodeIn IN ('1000050320')
	SELECT 'mAgentExt', * FROM dbo.mAgentExt WHERE wAgentCodeIn IN ('1000050320')
	SELECT 'mAgentLevel', * FROM dbo.mAgentLevel WHERE wAgentCodeIn IN ('1000050320')
	SELECT 'eSettleItemSetLevel', * FROM dbo.eSettleItemSetLevel WHERE wAgentCodeIn IN ('1000050320')
	SELECT 'eSettleItemSetLevel', * FROM dbo.eSettleItemSetLevel WHERE wAgentCodeIn IN ('1000050320')
	SELECT 'eUsrSMSGroupSet', * FROM dbo.eUsrSMSGroupSet WHERE wAgentCodeIn IN ('1000050320')
	SELECT 'eUsrSMSTel', * FROM dbo.eUsrSMSTel WHERE wAgentCodeIn IN ('1000050320')
	SELECT 'eCreditTran', * FROM dbo.eCreditTran WHERE wAgentCodeIn IN ('1000050320')
	/*
		DELETE FROM dbo.mAgent WHERE wAgentCodeIn IN ('1000050320')
		DELETE FROM dbo.mAgentExt WHERE wAgentCodeIn IN ('1000050320')
		DELETE FROM dbo.mAgentLevel WHERE wAgentCodeIn IN ('1000050320')
		DELETE FROM dbo.eSettleItemSetLevel WHERE wAgentCodeIn IN ('1000050320')
		DELETE FROM dbo.eSettleItemSetLevel WHERE wAgentCodeIn IN ('1000050320')
		DELETE FROM dbo.eUsrSMSGroupSet WHERE wAgentCodeIn IN ('1000050320')
		DELETE FROM dbo.eUsrSMSTel WHERE wAgentCodeIn IN ('1000050320')
		DELETE FROM dbo.mAgentCredit WHERE wAgentCodeIn IN ('1000050320')	
	*/
*/

-- Level 3
/*
	Declare @sAgentXml xml = N'<DataSet><Record 
		wLineGrp="#" 
		wUpLvlAgentCode="#A" 
		wNewAgentCode="#A123" 
		wNewAgentCName="Agent #A123 C" 
		wNewAgentEName="Agent #A123 E"
		wNewAgentLevel="3"
		wNewAgentNo="123"
		wNewAgentTelNo="86-91255111"
		wNewAgentSMSTelNo="86-91234761" /></DataSet>'
	EXEC [qa].[SetTestingAgentLine] @sAgentXml
*/
/*
	SELECT 'mAgent', * FROM dbo.mAgent WHERE wAgentCodeIn IN ('1000050320')
	SELECT 'mAgentExt', * FROM dbo.mAgentExt WHERE wAgentCodeIn IN ('1000050320')
	SELECT 'mAgentLevel', * FROM dbo.mAgentLevel WHERE wAgentCodeIn IN ('1000050320')
	SELECT 'eSettleItemSetLevel', * FROM dbo.eSettleItemSetLevel WHERE wAgentCodeIn IN ('1000050320')
	SELECT 'eSettleItemSetLevel', * FROM dbo.eSettleItemSetLevel WHERE wAgentCodeIn IN ('1000050320')
	SELECT 'eUsrSMSGroupSet', * FROM dbo.eUsrSMSGroupSet WHERE wAgentCodeIn IN ('1000050320')
	SELECT 'eUsrSMSTel', * FROM dbo.eUsrSMSTel WHERE wAgentCodeIn IN ('1000050320')
	SELECT 'eCreditTran', * FROM dbo.eCreditTran WHERE wAgentCodeIn IN ('1000050320')
	/*
		DELETE FROM dbo.mAgent WHERE wAgentCodeIn IN ('1000050320')
		DELETE FROM dbo.mAgentExt WHERE wAgentCodeIn IN ('1000050320')
		DELETE FROM dbo.mAgentLevel WHERE wAgentCodeIn IN ('1000050320')
		DELETE FROM dbo.eSettleItemSetLevel WHERE wAgentCodeIn IN ('1000050320')
		DELETE FROM dbo.eSettleItemSetLevel WHERE wAgentCodeIn IN ('1000050320')
		DELETE FROM dbo.eUsrSMSGroupSet WHERE wAgentCodeIn IN ('1000050320')
		DELETE FROM dbo.eUsrSMSTel WHERE wAgentCodeIn IN ('1000050320')
		DELETE FROM dbo.mAgentCredit WHERE wAgentCodeIn IN ('1000050320')	
	*/
*/
GO
