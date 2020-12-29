SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Finance_SetAgentInsert]
(
/*
	Finance App



    版面: OP#36912, Finance APPS API, 戶口新增授權人

	/*
		EXEC [apiSet].[Finance_SetAgentInsert] 
		'', '97',
		N'[{"wSync_IMMEDIATE":"Y","RowID":0,"wCompNo":97,"wCageCodeIn":"9700000001","wAgentCode":"001組 9999","wSubCode":null,"wAgentCodeIn":"97000000010084","wCName":"HongAlex_20181224","wEName":null,"wNickName":null,"wSex":"M","wBirthDate":null,"wAddress":null,"wTel":null,"wTelSMS":null,"wTelSMS_Roll":null,"wIDType":"","wIDNo":"","wNationality":null,"wProvince":null,"wLang1":"CN","wLang2":"EN","wEmail":null,"wRemark":null,"wGroupRemark":null,"wWebPassword":null,"wAgentLevel":3,"wUpLvlAgentCodeIn":"1000031235","wIntroducerCodeIn":null,"wIntroducerCodeIn2":null,"wIntroducerRemark":null,"wAllLevelAgentCodeIn":null,"wMemberCardNo":null,"wAuComm":null,"wAuStore":null,"wAuIOU":null,"wAuRoom":null,"wAuTicket":null,"wAuExp":null,"wAuStoreBook":null,"wAuOther":null,"wAuOtherRemark":null,"wRelateAgentCodeIn":"","wAccountType":"1","wAccountType1":null,"wCreateDate":"2020-07-30T00:00:00+08:00","wTerminateDate":null,"wLineGrp":"U","wStatus":"A","wCurAgentCodeIn":null,"wCurAgentCode":null,"wType":"AUTH","wUpdBy":1000000000,"wUpdDt":null,"wTelSMS_IOU":null,"wStoreLock":"N","wStoreNegative":"N","wSort1":null,"wSort2":null,"wSort3":null,"wShareJoinDate":null,"wIsShareGrp":"N","wShareLevel":1,"wStoreAmt":null,"wStoreNoInt":"N","wTelSMS_Exp":null,"wSmsSingleRoom":null,"wTelOther":null,"wIntroducerStaff":null,"wAuthIdentity":"APPSAUTH","wCity":null,"wAuthBy":null,"wInternalRemark":null,"wGroupNo":"001","wAgentNo":"9999","wAgentCode_Src":"0019999","wAgentCode_Old":"UEAA9999","wShareGrp":"UEAA","wAgentCode_Display":"(UEAA) 001組 9999","wInternalUse":null,"wAcctType":null,"wAppliedBy":null,"wTitle":null,"wTitleOther":null,"wLastName":null,"wFirstName":null,"wPinyin":null,"wPhoneOthers":null,"wPhoneSameAsSms":null,"wSmsTested":null,"wWeibo":null,"wQQ":null,"wFacebook":null,"wOtherSocialMedia":null,"wPostalCode":null,"wStaffReferral":null,"wSpokenLang":"","wSpokenOther":"","wWrittenLang":"","wContactMethod":"","wHasNameCard":null,"wDtCrt":null,"wDtApproved":null,"wCountry":null,"wTempAppId":null,"wPassptExpiry":null,"wApprovedby":null,"wCrtby":null,"wCanBeElite":" ","wIsInterestedInGoft":" ","wIsBindingMobileSunApps":" ","wIsNameCardProvided":" ","wOverseasVIPExp":" ","wOverseasVIPExpDtl":"","wAgentType":"AUTH","wLevelType":"","wHoldStoreCashChip":0.0,"wOperateAppsPwd":null,"wFailCnt":null,"wOperateAppsDeviceID":null,"wTelSMS_OpIntroducer":null,"wStoreNegativeAmt":0.0,"wIVRPwd":null,"wOccupation":null,"wAssetsReport":null,"wOverseasTimes":null,"wOverseasArea":null,"wOverseasFrequency":null,"wOtherCageCredit":null,"wOtherCage":null,"wOtherCageType":null,"wPost":null,"wAuShopping":null,"wTelSMS_Foreign":null,"wCounty":null,"wIOUContractNo":"","wCashIOUContractNo":"","wRelation":null,"wRelativeName":null,"wRelativeDepartment":null,"wAgentCreateAmt":null,"wOperateBidPwd":null,"wPercentAgent":null,"wPercentPlayer":null,"wIsDirectCreditAcc":"N","wNoIVR":"N","wImportRid":null,"wFormNumber":null,"wViewGrp":null,"wWeChat":null,"wIDExpireDate":null,"wExpTerminate":null,"wExpAutoTransfer":null,"wSMS_Remark":null,"wWhatsapp":null,"wLine":null,"wExpireDatetime":null,"wEliteMember":"","wOthersIDType":null,"wTelebetCurrCode":"CNY","wIsSysTelbPw":null,"wTelbCashType":"CREDIT","wLvl2CreditContractNo":null}]', 
		true,
		N'[{"RowID":0,"wAgentCodeIn":"","wCustomerRid":null,"wType":"AUTH","wUserLineGrp":null,"wDialCode":"852","wTel":"12345678","wSMSGrp":"TEL_GRP_TEL","wManageLvlAgentCodeIn":null,"wSeq":0,"wCountryCode":"HKG","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wAgentCodeIn":"","wCustomerRid":null,"wType":"AUTH","wUserLineGrp":null,"wDialCode":"853","wTel":"12345678","wSMSGrp":"TEL_GRP_TEL","wManageLvlAgentCodeIn":null,"wSeq":0,"wCountryCode":"CHN","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"}]', 
		N'[{"RowID":0,"wSMSGrp":"SMS_GRP_ACCOUNT","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"SMS_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_ACCOUNT","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"APP_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_IOU","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"SMS_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_IOU","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"APP_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_ROLLING","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"SMS_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_ROLLING","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"APP_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_COMMISSION","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"SMS_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_COMMISSION","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"APP_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_STORE","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"SMS_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_STORE","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"APP_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_EXPENSE","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"SMS_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_EXPENSE","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"APP_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_BOOKING","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"SMS_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_BOOKING","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"APP_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_TELEBET","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"SMS_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_TELEBET","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"APP_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_PROMO","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"SMS_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_PROMO","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"APP_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_OTHER","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"SMS_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"},{"RowID":0,"wSMSGrp":"SMS_GRP_OTHER","wAgentCodeIn":null,"wCustomerRid":null,"wOutputType":"APP_UO","wStatus":"A","RecordState":"I","wUpdBy":1000000000,"wUpdDt":"2020-07-30T11:22:23.8999073Z"}]', 
		0,'ee'
	*/
*/
	@pSessionInfo			NVARCHAR(255) = '',
	@pRowCompNo				INT,
	@pMAgentJson			NVARCHAR(MAX),
	@pIsSyncOthLineGrp		BIT = 0,  --- 0 
	@pUsrSMSTelJson			NVARCHAR(MAX),
	@pUsrSMSGroupSetJson	NVARCHAR(MAX),

	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sMAgentXMLStr				XML,
			@sUsrSMSTelXMLStr			XML,
			@sUsrSMSGroupSetXMLStr		XML;

	DECLARE @sBeginTranCount		INT = 0,
	        @sMainCompNo			INT = 33;

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	-- MAgent
	SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
	*
	INTO  #sDataSet_MAgent
	FROM OPENJSON(@pMAgentJson) 
	WITH (
			RowID						BIGINT,
			wStatus						VARCHAR(1),
			wType						VARCHAR(50),
			wCompNo						INT, 
			wSex						VARCHAR(1),
			wLang1						VARCHAR(50),
			wLang2						VARCHAR(50),
			wCageCodeIn					VARCHAR(14),
			wGroupNo					NVARCHAR(15),
			wAgentNo					NVARCHAR(20),
			wAgentCodeIn				VARCHAR(14),
			wUpLvlAgentCodeIn			VARCHAR(14),
			wAgentLevel					INT,
			wRelateAgentCodeIn			varchar(14),
			wAccountType				NVARCHAR(15),
			wStoreLock					VARCHAR(1),
			wStoreNegative				VARCHAR(1),
			wStoreNoInt					VARCHAR(1),
			wCreateDate					DATETIME2,
			wIsShareGrp					VARCHAR(1),
			wShareLevel					INT,
			wShareGrp					NVARCHAR(10),
			wLineGrp					NVARCHAR(10),
			wCanBeElite					VARCHAR(1),
			wIsInterestedInGoft			VARCHAR(1),
			wIsBindingMobileSunApps		VARCHAR(1),
			wIsNameCardProvided			VARCHAR(1),
			wOverseasVIPExp				VARCHAR(1),
			wOverseasVIPExpDtl			NVARCHAR(50),
			wSpokenLang					VARCHAR(50),
			wSpokenOther				NVARCHAR(50),
			wWrittenLang				VARCHAR(50),
			wContactMethod				VARCHAR(50),
			wLevelType					VARCHAR(50),
			wHoldStoreCashChip			numeric(18, 6),
			wStoreNegativeAmt			NUMERIC(18, 4),
			wIOUContractNo				VARCHAR(50),
			wCashIOUContractNo			VARCHAR(1),
			wIsDirectCreditAcc			VARCHAR(1),
			wNoIVR						VARCHAR(1),
			wTelebetCurrCode			VARCHAR(3),
			wTelbCashType				VARCHAR(10),
			wCName						NVARCHAR(50),
			wAuthIdentity				VARCHAR(10),
			wAgentType					VARCHAR(15),
			wIDType						VARCHAR(50),
			wIDNo						VARCHAR(50),
			wUpdBy						BIGINT,
			wSync_IMMEDIATE				VARCHAR(1),
			wPassptExpiry				DATETIME2,
			--wType						VARCHAR(50) ,
			--wGroupNo					NVARCHAR(15),
			--wAgentNo					NVARCHAR(20), 
			wAgentCode					NVARCHAR(20) ,
			wAgentCode_Src				NVARCHAR(20),
			wAgentCode_Old				NVARCHAR(20),
			wAgentCode_Display			NVARCHAR(30), 
			--wUpLvlAgentCodeIn			VARCHAR(14),
			--wAgentLevel					INT,
			--wStoreLock					VARCHAR(1),
			--wStoreNegative				VARCHAR(1),
			--wIsShareGrp					VARCHAR(1),
			wEliteMember				VARCHAR(15),
			wNickName					NVARCHAR(40)

	);     
	
	-- UsrSMSTel
	SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
	*
	INTO  #sDataSet_UsrSMSTel
	FROM OPENJSON(@pUsrSMSTelJson) 
	WITH (
		RowID BIGINT, 
		wAgentCodeIn VARCHAR(14), 
		wCustomerRid VARCHAR(14), 
		wType VARCHAR(10), 
		wUserLineGrp NVARCHAR(10),
		wDialCode VARCHAR(5), 
		wTel VARCHAR(20), 
		wSMSGrp VARCHAR(50), 
		wSeq INT, 
		wCountryCode CHAR(3),
		wSunBinding char(1),
		wUpdBy BIGINT,
		wUpdDt DATETIME2,
		wStatus CHAR(1),
		RecordState VARCHAR(1)
	);        


	SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
	*
	INTO  #sDataSet_UsrSMSGroupSet
	FROM OPENJSON(@pUsrSMSGroupSetJson) 
	WITH (
			RowID BIGINT, 
			wSMSGrp VARCHAR(50), 
			wAgentCodeIn VARCHAR(14), 
			wCustomerRid BIGINT, 
			wOutputType VARCHAR(10), 
			wStatus CHAR(1),
			wUpdBy BIGINT,
			wUpdDt DATETIME2, 
			RecordState VARCHAR(1)
	);        

	----------result set-----------
	--SELECT * FROM  Rollsmary.[dbo].[mAgent]
	--return
	---------end result set--------

	BEGIN TRY
		BEGIN
			


			--SELECT * FROM #sDataSet_MAgent;
			--SELECT * FROM #sDataSet_UsrSMSTel ;
			--SELECT * FROM #sDataSet_UsrSMSGroupSet ;

			SET @sMAgentXMLStr = (SELECT (SELECT * FROM #sDataSet_MAgent FOR XML RAW('Record'), TYPE) FOR XML PATH('DataSet'));
			SET @sUsrSMSTelXMLStr = (SELECT (SELECT * FROM #sDataSet_UsrSMSTel FOR XML RAW('Record'), TYPE) FOR XML PATH('DataSet'));
			SET @sUsrSMSGroupSetXMLStr = (SELECT (SELECT * FROM #sDataSet_UsrSMSGroupSet FOR XML RAW('Record'), TYPE) FOR XML PATH('DataSet'));
			
			--SELECT @sMAgentXMLStr;
			--SELECT @sUsrSMSTelXMLStr;
			--SELECT @sUsrSMSGroupSetXMLStr;



			DECLARE @pSPErrCode INT = 0, @pSPErrMsg NVARCHAR(200) = '';

			EXEC Rollsmary.spa.SetAgentInsert @pSessionInfo = @pSessionInfo,                -- nvarchar(255)
			                                  @pRtnCode = @pSPErrCode OUTPUT,       -- int
			                                  @pErrMessage = @pSPErrMsg OUTPUT, -- nvarchar(2000)
			                                  @pRowCompNo = @pRowCompNo,                    -- int
			                                  @pMAgent = @sMAgentXMLStr,                    -- xml
			                                  @pIsSyncOthLineGrp = @pIsSyncOthLineGrp,          -- bit
			                                  @pUsrSMSTel = @sUsrSMSTelXMLStr,                 -- xml
			                                  @pUsrSMSGroupSet = @sUsrSMSGroupSetXMLStr             -- xml
			
			IF (@pSPErrCode <> 0 OR (ISNULL(@pSPErrMsg, '') <> '' AND @pSPErrMsg <> 'OK'))
			BEGIN
				SET @pErrCode = 9026;
				SET @pErrMsg = 'ERR_SET_AGENT_OR_AUTH_FAIL (' + @pSPErrMsg + ')'
			END
			
		
	
		END 

    END TRY
	BEGIN CATCH
			DECLARE @sErrorNum			INT,
					@sCatchErrorMessage NVARCHAR(4000),
					@xstate				INT,
					@sProcedureName		VARCHAR(100),
					@sRtnCodeLog		INT,
					@sErrMessageLog		NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	 END CATCH

	 IF object_id('tempdb..#sDataSet_MAgent') IS NOT NULL
		DROP TABLE #sDataSet_MAgent
		
	 IF object_id('tempdb..#sDataSet_UsrSMSTel') IS NOT NULL
		DROP TABLE #sDataSet_UsrSMSTel
		
	 IF object_id('tempdb..#sDataSet_UsrSMSGroupSet') IS NOT NULL
		DROP TABLE #sDataSet_UsrSMSGroupSet
END

--SELECT 'Finance_SetAgentInsert', @pErrMsg, @pErrCode



GO
