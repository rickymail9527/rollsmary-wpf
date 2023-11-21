SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentInsert]
    /* 戶口>戶口列表 
	   2019-07-12 同步推廣信息設定到app個人化設定
	   2019-07-15 fix bug, 同步推廣信息設定到app個人化設定
	   2019-09-12 16:00:14 OP#33553 FEATURE 鉅星V線戶口特別處理 
	*/
    @pSessionInfo NVARCHAR(255) = ''
  , @pRtnCode INT OUTPUT
  , @pErrMessage NVARCHAR(2000) OUTPUT
  , @pRowCompNo INT
  , @pMAgent XML
  , @pIsSyncOthLineGrp BIT = 0 --- 0 
                               --@mAgentTT [dbo].mAgent_TT readonly
  , @pUsrSMSTel XML
  , @pUsrSMSGroupSet XML
  , @pLogDetail XML
AS
    SET NOCOUNT ON;

    BEGIN TRY
        DECLARE @vProc VARCHAR(50) = 'spa.SetAgentInsert';
        DECLARE @sSync_IMMEDIATE VARCHAR(1) = 'N'; --APP 新增授權人需要即時SEND OUT
        DECLARE @sBeginTranCount INT = @@TranCount; --OP#17353 && OP#17113_Fixbug 20180321 
        DECLARE
            @vKey   BIGINT
          , @vCheck INT;
        DECLARE
            @vAllowCreate INT
          , @vAllowRead   INT
          , @vAllowUpdate INT
          , @vAllowDelete INT
          , @wRecordState VARCHAR(10);
        DECLARE
            @vToken          VARCHAR(50)
          , @vServerId       VARCHAR(50)
          , @vSessionUserId  INT
          , @vSessionTime    DATETIME
          , @vSessionCulture VARCHAR(10);
        DECLARE
            @key    INT
          , @vCount INT;
        DECLARE @keyList TABLE
        (
            wKeyCol BIGINT
        );
        DECLARE
            @RowID                BIGINT
          , @wCompNo              INT
          , @wCageCodeIn          VARCHAR(14)
          , @wAgentCode           NVARCHAR(20)
          , @wSubCode             NVARCHAR(2)
          , @wAgentCodeIn         VARCHAR(14)
          , @wCName               NVARCHAR(50)
          , @wEName               NVARCHAR(40)
          , @wNickName            NVARCHAR(40)
          , @wSex                 VARCHAR(1)
          , @wBirthDate           DATETIME
          , @wAddress             NVARCHAR(200)
          , @wTel                 NVARCHAR(150)
          , @wTelSMS              NVARCHAR(200)
          , @wTelSMS_Roll         NVARCHAR(200)
          , @wIDType              VARCHAR(50)
          , @wOthersIDType        NVARCHAR(50)
          , @wIDNo                VARCHAR(50)
          , @wIDExpireDate        DATE
          , @wNationality         VARCHAR(50)
          , @wProvince            VARCHAR(30)
          , @wLang1               VARCHAR(50)
          , @wLang2               VARCHAR(50)
          , @wEmail               NVARCHAR(50)
          , @wRemark              NVARCHAR(500)
          , @wGroupRemark         NVARCHAR(2000)
          , @wWebPassword         VARCHAR(64)
          , @wAgentLevel          INT
          , @wUpLvlAgentCodeIn    VARCHAR(14)
          , @wIntroducerCodeIn    VARCHAR(14)
          , @wIntroducerCodeIn2   VARCHAR(14)
          , @wIntroducerRemark    NVARCHAR(200)
          , @wAllLevelAgentCodeIn NVARCHAR(200)
          , @wMemberCardNo        NVARCHAR(20)
          , @wAuComm              VARCHAR(1)
          , @wAuStore             VARCHAR(1)
          , @wAuIOU               VARCHAR(1)
          , @wAuRoom              VARCHAR(1)
          , @wAuTicket            VARCHAR(1)
          , @wAuExp               VARCHAR(1)
          , @wAuStoreBook         VARCHAR(1)
          , @wAuShopping          VARCHAR(1)
          , @wAuOther             VARCHAR(1)
          , @wAuOtherRemark       NVARCHAR(100)
          , @wRelateAgentCodeIn   VARCHAR(14)
          , @wAccountType         NVARCHAR(15)
          , @wAccountType1        NVARCHAR(15)
          , @wCreateDate          DATETIME
          , @wTerminateDate       DATETIME
          , @wLineGrp             NVARCHAR(10)
          , @wStatus              VARCHAR(1)
          , @wCurAgentCodeIn      VARCHAR(14)
          , @wCurAgentCode        NVARCHAR(20)
          , @wType                VARCHAR(50)
          , @wUpdBy               BIGINT
          , @wUpdDt               DATETIME
          , @wTelSMS_IOU          NVARCHAR(200)
          , @wStoreLock           VARCHAR(1)
          , @wStoreNegative       VARCHAR(1)
          , @wStoreNegativeAmt    NUMERIC(18, 4)
          , @wSort1               NVARCHAR(20)
          , @wSort2               NVARCHAR(20)
          , @wSort3               NVARCHAR(20)
          , @wShareJoinDate       DATETIME
          , @wIsShareGrp          VARCHAR(1)
          , @wShareLevel          INT
          , @wStoreAmt            NUMERIC(18, 6)
          , @wStoreNoInt          VARCHAR(1)
          , @wTelSMS_Exp          NVARCHAR(200)
          , @wSmsSingleRoom       VARCHAR(1)
          , @wTelOther            NVARCHAR(200)
          , @wIntroducerStaff     NVARCHAR(50)
          , @wCity                NVARCHAR(20)
          , @wAuthBy              BIGINT
          , @wAuthIdentity        VARCHAR(10);

        DECLARE
            @wGroupNo           NVARCHAR(15)
          , @wAgentNo           NVARCHAR(20)
          , @wAgentCode_Src     NVARCHAR(20)
          , @wAgentCode_Old     NVARCHAR(20)
          , @wShareGrp          NVARCHAR(10)
          , @wAgentCode_Display NVARCHAR(30)
          , @wIsDirectCreditAcc VARCHAR(1)
          , @wNoIVR             VARCHAR(1)
          , @wLineGrp_CompCName NVARCHAR(40)
          , @wGroupID           NVARCHAR(20);

        DECLARE
            @vCurrYearMth           VARCHAR(6)
          , @vAgentLevelRowID       BIGINT
          , @vAgentLevelRowTot      INT
          , @vAgentLevelRowReserved INT;
        DECLARE
            @vSettleSetLevelRowID       BIGINT
          , @vSettleSetLevelRowTot      INT
          , @vSettleSetLevelRowReserved INT;
        DECLARE --@vPeriodCodeIn varchar(14), 
            @vShareLevel           INT
          , @wIOUContractNo        VARCHAR(50)
          , @wLvl2CreditContractNo VARCHAR(50);

        DECLARE
            @vSortCount   INT
          , @vSortLen     INT
          , @vSortSwitch  INT
          , @vSortCurType INT
          , @vSortGetType INT;
        DECLARE
            @vSort1    NVARCHAR(20)
          , @vSort2    NVARCHAR(20)
          , @vSort3    NVARCHAR(20)
          , @vPartChar NVARCHAR(1);
        DECLARE
            @vDocHandle                INT
          , @vDocHandle_UsrSMSTel      INT
          , @vDocHandle_UsrSMSGroupSet INT;
        DECLARE
            @vSync_ErrCode INT
          , @vSync_ErrMsg  NVARCHAR(200);

        DECLARE
            @wAcctType         VARCHAR(30)
          , @wAppliedBy        NVARCHAR(30)
          , @wTitle            NVARCHAR(30)
          , @wTitleOther       NVARCHAR(30)
          , @wLastName         NVARCHAR(30)
          , @wFirstName        NVARCHAR(30)
          , @wPinyin           NVARCHAR(30)
          , @wPhoneOthers      NVARCHAR(30)
          , @wPhoneSameAsSms   NVARCHAR(30)
          , @wSmsTested        VARCHAR(10)
          , @wWeibo            NVARCHAR(30)
          , @wWeChat           NVARCHAR(30)
          , @wQQ               VARCHAR(30)
          , @wFacebook         NVARCHAR(30)
          , @wSMS_Remark       NVARCHAR(50)
          , @wWhatsapp         VARCHAR(50)
          , @wLine             VARCHAR(50)
          , @wOtherSocialMedia NVARCHAR(30)
          , @wPostalCode       VARCHAR(30)
          , @wCounty           NVARCHAR(50)
          , @wStaffReferral    NVARCHAR(30)
          , @wSpokenLang       VARCHAR(50)
          , @wSpokenOther      NVARCHAR(50)
          , @wWrittenLang      VARCHAR(50)
          , @wContactMethod    VARCHAR(50)
          , @wHasNameCard      BIT
          , @wCrtby            BIGINT
          , @wApprovedby       BIGINT
          , @wCountry          NVARCHAR(50)
          , @wPassptExpiry     DATETIME
          , @wDtCrt            DATETIME
          , @wDtApproved       DATETIME;

        DECLARE
            @wCanBeElite             VARCHAR(1)
          , @wIsInterestedInGoft     VARCHAR(1)
          , @wIsBindingMobileSunApps VARCHAR(1)
          , @wIsNameCardProvided     VARCHAR(1)
          , @wOverseasVIPExp         VARCHAR(1)
          , @wOverseasVIPExpDtl      NVARCHAR(50)
          , @wRelation               NVARCHAR(50)
          , @wRelativeName           NVARCHAR(30)
          , @wRelativeDepartment     NVARCHAR(50);

        DECLARE
            @wAgentType         VARCHAR(15)
          , @wLevelType         VARCHAR(50)
          , @wHoldStoreCashChip NUMERIC(18, 6);
        DECLARE @wIVRPwd VARCHAR(64);
        DECLARE
            @wOccupation        NVARCHAR(50)
          , @wPost              NVARCHAR(50)
          , @wAssetsReport      NVARCHAR(100)
          , @wOverseasTimes     NVARCHAR(50)
          , @wOverseasArea      NVARCHAR(200)
          , @wOverseasFrequency NVARCHAR(30)
          , @wOtherCageCredit   NVARCHAR(50)
          , @wOtherCage         NVARCHAR(200)
          , @wOtherCageType     VARCHAR(50)
          , @wAgentCreateAmt    NVARCHAR(20)
          , @wPercentAgent      NVARCHAR(20)
          , @wPercentPlayer     NVARCHAR(20);

        DECLARE
            @wExpTerminate    CHAR(1)
          , @wExpAutoTransfer CHAR(1)
          , @wEliteMember     VARCHAR(15);
        DECLARE @wViewGrp NVARCHAR(10);

        DECLARE
            @wImportRid           BIGINT
          , @wFormNumber          VARCHAR(20)
          , @wTelebetCurrCode     VARCHAR(3)
          , @wIsSysTelbPw         CHAR(1)
          , @wTelbCashType        VARCHAR(10)
          , @wBindingSunAppTel    NVARCHAR(300)
          , @wSunAppTransferLimit NUMERIC(18, 4)
          , @wIsSunAppTransfer    VARCHAR(1)
          , @wIsCFTransfer        VARCHAR(1);

        EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pMAgent;
        EXEC sp_xml_preparedocument @vDocHandle_UsrSMSTel OUTPUT, @pUsrSMSTel;
        EXEC sp_xml_preparedocument
            @vDocHandle_UsrSMSGroupSet OUTPUT
          , @pUsrSMSGroupSet;

        SELECT
            @RowID                   = RowID
          , @wCompNo                 = wCompNo
          , @wCageCodeIn             = wCageCodeIn
          , @wAgentCode              = wAgentCode
          , @wSubCode                = wSubCode
          , @wAgentCodeIn            = wAgentCodeIn
          , @wCName                  = wCName
          , @wEName                  = wEName
          , @wNickName               = wNickName
          , @wSex                    = wSex
          , @wBirthDate              = wBirthDate
          , @wAddress                = wAddress
          , @wTel                    = SUBSTRING(   wTel
                                                  , 0
                                                  , CASE
                                                        WHEN CHARINDEX( '*', wTel ) = 0 THEN
                                                            LEN( wTel ) + 1
                                                        ELSE
                                                            CHARINDEX( '*', wTel )
                                                    END
                                                )
          , @wTelSMS                 = wTelSMS
          , @wTelSMS_Roll            = wTelSMS_Roll
          , @wIDType                 = wIDType
          , @wOthersIDType           = wOthersIDType
          , @wIDNo                   = wIDNo
          , @wIDExpireDate           = wIDExpireDate
          , @wNationality            = wNationality
          , @wProvince               = wProvince
          , @wLang1                  = wLang1
          , @wLang2                  = wLang2
          , @wEmail                  = wEmail
          , @wRemark                 = wRemark
          , @wGroupRemark            = wGroupRemark
          , @wWebPassword            = wWebPassword
          , @wAgentLevel             = wAgentLevel
          , @wUpLvlAgentCodeIn       = wUpLvlAgentCodeIn
          , @wIntroducerCodeIn       = wIntroducerCodeIn
          , @wIntroducerCodeIn2      = wIntroducerCodeIn2
          , @wIntroducerRemark       = wIntroducerRemark
          , @wAllLevelAgentCodeIn    = wAllLevelAgentCodeIn
          , @wMemberCardNo           = wMemberCardNo
          , @wAuComm                 = wAuComm
          , @wAuStore                = wAuStore
          , @wAuIOU                  = wAuIOU
          , @wAuRoom                 = wAuRoom
          , @wAuTicket               = wAuTicket
          , @wAuExp                  = wAuExp
          , @wAuStoreBook            = wAuStoreBook
          , @wAuShopping             = wAuShopping
          , @wAuOther                = wAuOther
          , @wAuOtherRemark          = wAuOtherRemark
          , @wRelateAgentCodeIn      = wRelateAgentCodeIn
          , @wAccountType            = wAccountType
          , @wAccountType1           = wAccountType1
          , @wCreateDate             = wCreateDate
          , @wTerminateDate          = wTerminateDate
          , @wLineGrp                = wLineGrp
          , @wStatus                 = wStatus
          , @wCurAgentCodeIn         = wCurAgentCodeIn
          , @wCurAgentCode           = wCurAgentCode
          , @wType                   = wType
          , @wUpdBy                  = wUpdBy
          , @wUpdDt                  = wUpdDt
          , @wTelSMS_IOU             = wTelSMS_IOU
          , @wStoreLock              = wStoreLock
          , @wStoreNegative          = wStoreNegative
          , @wSort1                  = wSort1
          , @wSort2                  = wSort2
          , @wSort3                  = wSort3
          , @wShareJoinDate          = wShareJoinDate
          , @wIsShareGrp             = wIsShareGrp
          , @wShareLevel             = wShareLevel
          , @wIOUContractNo          = wIOUContractNo
          , @wLvl2CreditContractNo   = wLvl2CreditContractNo
          , @wStoreAmt               = wStoreAmt
          , @wStoreNoInt             = wStoreNoInt
          , @wTelSMS_Exp             = wTelSMS_Exp
          , @wSmsSingleRoom          = wSmsSingleRoom
          , @wTelOther               = wTelOther
          , @wIntroducerStaff        = wIntroducerStaff
          , @wCity                   = wCity
          , @wAuthBy                 = wAuthBy
          , @wAuthIdentity           = wAuthIdentity
          , @wGroupNo                = wGroupNo
          , @wAgentNo                = wAgentNo
          , @wAgentCode_Src          = wAgentCode_Src
          , @wAgentCode_Old          = wAgentCode_Old
          , @wShareGrp               = wShareGrp
          , @wAgentCode_Display      = wAgentCode_Display
          , @wRecordState            = wRecordState
          , @wAcctType               = wAcctType
          , @wAppliedBy              = wAppliedBy
          , @wTitle                  = wTitle
          , @wTitleOther             = wTitleOther
          , @wLastName               = wLastName
          , @wFirstName              = wFirstName
          , @wPinyin                 = wPinyin
          , @wPhoneOthers            = wPhoneOthers
          , @wPhoneSameAsSms         = wPhoneSameAsSms
          , @wSmsTested              = wSmsTested
          , @wWeibo                  = wWeibo
          , @wWeChat                 = wWeChat
          , @wQQ                     = wQQ
          , @wFacebook               = wFacebook
          , @wSMS_Remark             = wSMS_Remark
          , @wWhatsapp               = wWhatsapp
          , @wLine                   = wLine
          , @wOtherSocialMedia       = wOtherSocialMedia
          , @wPostalCode             = wPostalCode
          , @wCounty                 = wCounty
          , @wStaffReferral          = wStaffReferral
          , @wSpokenLang             = wSpokenLang
          , @wSpokenOther            = wSpokenOther
          , @wWrittenLang            = (CASE
                                            WHEN wType = 'AGENT' THEN
          (CASE
               WHEN ISNULL( wWrittenLang, '' ) NOT IN
            (
                SELECT wCode FROM dbo.mLookUp WHERE wType = 'ACCT_WRITTEN'
            ) THEN
                   'HKG'
               ELSE
                   wWrittenLang
           END
          )
                                            ELSE
                                                wWrittenLang
                                        END
                                       )
          -- @wWrittenLang = wWrittenLang ,
          , @wContactMethod          = wContactMethod
          , @wHasNameCard            = wHasNameCard
          , @wCrtby                  = wCrtby
          , @wApprovedby             = wApprovedby
          , @wCountry                = wCountry
          , @wPassptExpiry           = wPassptExpiry
          , @wDtCrt                  = wDtCrt
          , @wDtApproved             = wDtApproved
          , @wCanBeElite             = wCanBeElite
          , @wIsInterestedInGoft     = wIsInterestedInGoft
          , @wIsBindingMobileSunApps = wIsBindingMobileSunApps
          , @wIsNameCardProvided     = wIsNameCardProvided
          , @wOverseasVIPExp         = wOverseasVIPExp
          , @wOverseasVIPExpDtl      = wOverseasVIPExpDtl
          , @wRelation               = wRelation
          , @wRelativeName           = wRelativeName
          , @wRelativeDepartment     = wRelativeDepartment
          , @wAgentType              = (CASE
                                            WHEN @wLineGrp NOT IN
                                                (
                                                    'A', 'E', 'J', 'O', 'X', 'Z'
                                                ) THEN
                                                CASE
                                                    WHEN ISNULL( wAgentType, '' ) = '' THEN
                                                        'AGENT'
                                                    ELSE
                                                        wAgentType
                                                END
                                            ELSE
          (CASE
               WHEN wType = 'AGENT' THEN
          (CASE
               WHEN ISNULL( wAgentType, 'GAMBLERS' ) = 'AGENT' THEN
                   wAgentType
               ELSE
                   'GAMBLERS'
           END
          )
               ELSE
                   wAgentType
           END
          )
                                        END
                                       )
          -- OP#28895, 當有一個新客人的時候, 他們會第一時間被選定為 "尊華會" 但是那個期間, 他們的身份會暫時是"代理"身份.
          -- 2019-05-27 跟返舊wo ~
          --@wAgentType = 'AGENT',
          , @wLevelType              = wLevelType
          , @wHoldStoreCashChip      = wHoldStoreCashChip
          , @wStoreNegativeAmt       = wStoreNegativeAmt
          , @wIVRPwd                 = wIVRPwd
          , @wOccupation             = wOccupation
          , @wPost                   = wPost
          , @wAssetsReport           = wAssetsReport
          , @wOverseasTimes          = wOverseasTimes
          , @wOverseasArea           = wOverseasArea
          , @wOverseasFrequency      = wOverseasFrequency
          , @wOtherCageCredit        = wOtherCageCredit
          , @wOtherCage              = wOtherCage
          , @wOtherCageType          = wOtherCageType
          , @wAgentCreateAmt         = wAgentCreateAmt
          , @wPercentAgent           = wPercentAgent
          , @wPercentPlayer          = wPercentPlayer
          , @wIsDirectCreditAcc      = wIsDirectCreditAcc
          , @wNoIVR                  = wNoIVR
          , @wImportRid              = wImportRid
          , @wFormNumber             = wFormNumber
          , @wExpTerminate           = wExpTerminate
          , @wExpAutoTransfer        = wExpAutoTransfer
          , @wEliteMember            = wEliteMember
          , @wViewGrp                = wViewGrp
          , @wTelebetCurrCode        = wTelebetCurrCode
          , @wIsSysTelbPw            = wIsSysTelbPw
          , @wTelbCashType           = wTelbCashType
          , @wBindingSunAppTel       = N''
          , @sSync_IMMEDIATE         = wSync_IMMEDIATE
          , @wSunAppTransferLimit    = ISNULL( wSunAppTransferLimit, 0 )
          , @wIsSunAppTransfer       = ISNULL( wIsSunAppTransfer, 'Y' )
          , @wIsCFTransfer           = ISNULL( wIsCFTransfer, 'N' )
        FROM
            OPENXML( @vDocHandle, 'DataSet/Record', 1 )
                WITH
                    (
                        RowID BIGINT '@RowID'
                      , wCompNo INT '@wCompNo'
                      , wCageCodeIn VARCHAR( 14 ) '@wCageCodeIn'
                      , wAgentCode NVARCHAR( 20 ) '@wAgentCode'
                      , wSubCode NVARCHAR( 2 ) '@wSubCode'
                      , wAgentCodeIn VARCHAR( 14 ) '@wAgentCodeIn'
                      , wCName NVARCHAR( 50 ) '@wCName'
                      , wEName NVARCHAR( 40 ) '@wEName'
                      , wNickName NVARCHAR( 40 ) '@wNickName'
                      , wSex VARCHAR( 1 ) '@wSex'
                      , wBirthDate DATETIME '@wBirthDate'
                      , wAddress NVARCHAR( 200 ) '@wAddress'
                      , wTel NVARCHAR( 150 ) '@wTel'
                      , wTelSMS NVARCHAR( 200 ) '@wTelSMS'
                      , wTelSMS_Roll NVARCHAR( 200 ) '@wTelSMS_Roll'
                      , wIDType VARCHAR( 50 ) '@wIDType'
                      , wOthersIDType NVARCHAR( 50 ) '@wOthersIDType'
                      , wIDNo VARCHAR( 50 ) '@wIDNo'
                      , wIDExpireDate DATE '@wIDExpireDate'
                      , wNationality VARCHAR( 50 ) '@wNationality'
                      , wProvince NVARCHAR( 30 ) '@wProvince'
                      , wLang1 VARCHAR( 50 ) '@wLang1'
                      , wLang2 VARCHAR( 50 ) '@wLang2'
                      , wEmail NVARCHAR( 50 ) '@wEmail'
                      , wRemark NVARCHAR( 500 ) '@wRemark'
                      , wGroupRemark NVARCHAR( 2000 ) '@wGroupRemark'
                      , wWebPassword VARCHAR( 64 ) '@wWebPassword'
                      , wAgentLevel INT '@wAgentLevel'
                      , wUpLvlAgentCodeIn VARCHAR( 14 ) '@wUpLvlAgentCodeIn'
                      , wIntroducerCodeIn VARCHAR( 14 ) '@wIntroducerCodeIn'
                      , wIntroducerCodeIn2 VARCHAR( 14 ) '@wIntroducerCodeIn2'
                      , wIntroducerRemark NVARCHAR( 200 ) '@wIntroducerRemark'
                      , wAllLevelAgentCodeIn NVARCHAR( 200 ) '@wAllLevelAgentCodeIn'
                      , wMemberCardNo NVARCHAR( 20 ) '@wMemberCardNo'
                      , wAuComm VARCHAR( 1 ) '@wAuComm'
                      , wAuStore VARCHAR( 1 ) '@wAuStore'
                      , wAuIOU VARCHAR( 1 ) '@wAuIOU'
                      , wAuRoom VARCHAR( 1 ) '@wAuRoom'
                      , wAuTicket VARCHAR( 1 ) '@wAuTicket'
                      , wAuExp VARCHAR( 1 ) '@wAuExp'
                      , wAuStoreBook VARCHAR( 1 ) '@wAuStoreBook'
                      , wAuShopping VARCHAR( 1 ) '@wAuShopping'
                      , wAuOther VARCHAR( 1 ) '@wAuOther'
                      , wAuOtherRemark NVARCHAR( 100 ) '@wAuOtherRemark'
                      , wRelateAgentCodeIn VARCHAR( 14 ) '@wRelateAgentCodeIn'
                      , wAccountType NVARCHAR( 15 ) '@wAccountType'
                      , wAccountType1 NVARCHAR( 15 ) '@wAccountType1'
                      , wCreateDate DATETIME '@wCreateDate'
                      , wTerminateDate DATETIME '@wTerminateDate'
                      , wLineGrp NVARCHAR( 10 ) '@wLineGrp'
                      , wStatus VARCHAR( 1 ) '@wStatus'
                      , wCurAgentCodeIn VARCHAR( 14 ) '@wCurAgentCodeIn'
                      , wCurAgentCode NVARCHAR( 20 ) '@wCurAgentCode'
                      , wType VARCHAR( 50 ) '@wType'
                      , wUpdBy BIGINT '@wUpdBy'
                      , wUpdDt DATETIME '@wUpdDt'
                      , wTelSMS_IOU NVARCHAR( 200 ) '@wTelSMS_IOU'
                      , wStoreLock VARCHAR( 1 ) '@wStoreLock'
                      , wStoreNegative VARCHAR( 1 ) '@wStoreNegative'
                      , wSort1 NVARCHAR( 20 ) '@wSort1'
                      , wSort2 NVARCHAR( 20 ) '@wSort2'
                      , wSort3 NVARCHAR( 20 ) '@wSort3'
                      , wShareJoinDate DATETIME '@wShareJoinDate'
                      , wIsShareGrp VARCHAR( 1 ) '@wIsShareGrp'
                      , wShareLevel INT '@wShareLevel'
                      , wIOUContractNo VARCHAR( 50 ) '@wIOUContractNo'
                      , wLvl2CreditContractNo VARCHAR( 50 ) '@wLvl2CreditContractNo'
                      , wStoreAmt NUMERIC( 18, 6 ) '@wStoreAmt'
                      , wStoreNoInt VARCHAR( 1 ) '@wStoreNoInt'
                      , wTelSMS_Exp NVARCHAR( 200 ) '@wTelSMS_Exp'
                      , wSmsSingleRoom VARCHAR( 1 ) '@wSmsSingleRoom'
                      , wTelOther NVARCHAR( 200 ) '@wTelOther'
                      , wIntroducerStaff NVARCHAR( 50 ) '@wIntroducerStaff'
                      , wCity NVARCHAR( 20 )
                      , wAuthBy BIGINT
                      , wAuthIdentity VARCHAR( 10 )
                      , wGroupNo NVARCHAR( 15 )
                      , wAgentNo NVARCHAR( 20 )
                      , wAgentCode_Src NVARCHAR( 20 )
                      , wAgentCode_Old NVARCHAR( 20 )
                      , wShareGrp NVARCHAR( 10 )
                      , wAgentCode_Display NVARCHAR( 30 )
                      , wRecordState INT '@wRecordState'
                      , wAcctType VARCHAR( 30 ) '@wAcctType'
                      , wAppliedBy NVARCHAR( 30 ) '@wAppliedBy'
                      , wTitle NVARCHAR( 30 ) '@wTitle'
                      , wTitleOther NVARCHAR( 30 ) '@wTitleOther'
                      , wLastName NVARCHAR( 30 ) '@wLastName'
                      , wFirstName NVARCHAR( 30 ) '@wFirstName'
                      , wPinyin NVARCHAR( 30 ) '@wPinyin'
                      , wPhoneOthers NVARCHAR( 30 ) '@wPhoneOthers'
                      , wPhoneSameAsSms NVARCHAR( 30 ) '@wPhoneSameAsSms'
                      , wSmsTested VARCHAR( 10 ) '@wSmsTested'
                      , wWeibo NVARCHAR( 30 ) '@wWeibo'
                      , wWeChat NVARCHAR( 30 ) '@wWeChat'
                      , wQQ VARCHAR( 30 ) '@wQQ'
                      , wFacebook NVARCHAR( 30 ) '@wFacebook'
                      , wSMS_Remark NVARCHAR( 50 ) '@wSMS_Remark'
                      , wWhatsapp NVARCHAR( 50 ) '@wWhatsapp'
                      , wLine VARCHAR( 50 ) '@wLine'
                      , wOtherSocialMedia NVARCHAR( 30 ) '@wOtherSocialMedia'
                      , wPostalCode VARCHAR( 30 ) '@wPostalCode'
                      , wCounty NVARCHAR( 30 ) '@wCounty'
                      , wStaffReferral NVARCHAR( 30 ) '@wStaffReferral'
                      , wSpokenLang VARCHAR( 50 ) '@wSpokenLang'
                      , wSpokenOther NVARCHAR( 50 ) '@wSpokenOther'
                      , wWrittenLang VARCHAR( 50 ) '@wWrittenLang'
                      , wContactMethod VARCHAR( 50 ) '@wContactMethod'
                      , wHasNameCard BIT '@wHasNameCard'
                      , wCrtby BIGINT '@wCrtby'
                      , wApprovedby BIGINT '@wApprovedby'
                      , wCountry NVARCHAR( 50 ) '@wCountry'
                      , wDtCrt DATETIME '@wDtCrt'
                      , wPassptExpiry DATETIME '@wPassptExpiry'
                      , wDtApproved DATETIME '@wDtApproved'
                      , wCanBeElite VARCHAR( 1 ) '@wCanBeElite'
                      , wIsInterestedInGoft VARCHAR( 1 ) '@wIsInterestedInGoft'
                      , wIsBindingMobileSunApps VARCHAR( 1 ) '@wIsBindingMobileSunApps'
                      , wIsNameCardProvided VARCHAR( 1 ) '@wIsNameCardProvided'
                      , wOverseasVIPExp VARCHAR( 1 ) '@wOverseasVIPExp'
                      , wOverseasVIPExpDtl NVARCHAR( 50 ) '@wOverseasVIPExpDtl'
                      , wRelation NVARCHAR( 50 ) '@wRelation'
                      , wRelativeName NVARCHAR( 30 ) '@wRelativeName'
                      , wRelativeDepartment NVARCHAR( 50 ) '@wRelativeDepartment'
                      , wAgentType VARCHAR( 15 ) '@wAgentType'
                      , wLevelType VARCHAR( 50 ) '@wLevelType'
                      , wHoldStoreCashChip NUMERIC( 18, 6 ) '@wHoldStoreCashChip'
                      , wStoreNegativeAmt NUMERIC( 18, 4 ) '@wStoreNegativeAmt'
                      , wIVRPwd VARCHAR( 64 ) '@wIVRPwd'
                      , wOccupation NVARCHAR( 50 ) '@wOccupation'
                      , wPost NVARCHAR( 50 ) '@wPost'
                      , wAssetsReport NVARCHAR( 100 ) '@wAssetsReport'
                      , wOverseasTimes NVARCHAR( 50 ) '@wOverseasTimes'
                      , wOverseasArea NVARCHAR( 200 ) '@wOverseasArea'
                      , wOverseasFrequency NVARCHAR( 30 ) '@wOverseasFrequency'
                      , wOtherCageCredit NVARCHAR( 50 ) '@wOtherCageCredit'
                      , wOtherCage NVARCHAR( 200 ) '@wOtherCage'
                      , wOtherCageType VARCHAR( 50 ) '@wOtherCageType'
                      , wAgentCreateAmt NVARCHAR( 20 ) '@wAgentCreateAmt'
                      , wPercentAgent NVARCHAR( 20 ) '@wPercentAgent'
                      , wPercentPlayer NVARCHAR( 20 ) '@wPercentPlayer'
                      , wIsDirectCreditAcc VARCHAR( 1 ) '@wIsDirectCreditAcc'
                      , wNoIVR VARCHAR( 1 )
                      , wImportRid BIGINT '@wImportRid'
                      , wFormNumber VARCHAR( 20 ) '@wFormNumber'
                      , wExpTerminate CHAR( 1 ) '@wExpTerminate'
                      , wExpAutoTransfer CHAR( 1 ) '@wExpAutoTransfer'
                      , wEliteMember VARCHAR( 15 ) '@wEliteMember'
                      , wViewGrp NVARCHAR( 10 ) '@wViewGrp'
                      , wTelebetCurrCode VARCHAR( 3 ) '@wTelebetCurrCode'
                      , wIsSysTelbPw VARCHAR( 1 ) '@wIsSysTelbPw'
                      , wTelbCashType VARCHAR( 10 ) '@wTelbCashType'
                      , wSync_IMMEDIATE VARCHAR( 1 ) '@wSync_IMMEDIATE'
                      , wSunAppTransferLimit NUMERIC( 18, 4 )
                      , wIsSunAppTransfer VARCHAR( 1 )
                      , wIsCFTransfer VARCHAR( 1 )
                    );

        -- temp
        IF (@RowID = 0 AND @wAccountType = '1')
            BEGIN
                SET @wAccountType = N'N01';
            END;

        --  SetUsrSMSGroupSet
        SELECT
            wRowNum = ROW_NUMBER() OVER (ORDER BY RowID)
          , *
        INTO
            #sDataSet_SetUsrSMSGroupSet_Tmp
        FROM
            OPENXML( @vDocHandle_UsrSMSGroupSet, 'DataSet/Record', 1 )
                WITH
                    (
                        RowID BIGINT
                      , wSMSGrp VARCHAR( 50 )
                      , wAgentCodeIn VARCHAR( 14 )
                      , wCustomerRid BIGINT
                      , wOutputType VARCHAR( 10 )
                      , wStatus CHAR( 1 )
                      , wUpdBy BIGINT
                      , wUpdDt DATETIME2( 7 )
                      , RecordState VARCHAR( 1 )
                    );

        --  Set_SetUsrSMSTel
        SELECT
            wRowNum = ROW_NUMBER() OVER (ORDER BY RowID)
          , *
        INTO
            #sDataSet_SetUsrSMSTel_Tmp
        FROM
            OPENXML( @vDocHandle_UsrSMSTel, 'DataSet/Record', 1 )
                WITH
                    (
                        RowID BIGINT
                      , wAgentCodeIn VARCHAR( 14 )
                      , wCustomerRid VARCHAR( 14 )
                      , wType VARCHAR( 10 )
                      , wUserLineGrp NVARCHAR( 10 )
                      , wDialCode VARCHAR( 5 )
                      , wTel VARCHAR( 20 )
                      , wSMSGrp VARCHAR( 50 )
                      , wSeq INT
                      , wCountryCode CHAR( 3 )
                      , wSunBinding CHAR( 1 )
                      , wUpdBy BIGINT
                      , wUpdDt DATETIME2( 7 )
                      , wStatus CHAR( 1 )
                      , RecordState VARCHAR( 1 )
                    );

        /*
   		declare vRecCursor CURSOR LOCAL FAST_FORWARD for 
			SELECT RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, wSex, wBirthDate, 
				wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wIDNo, wNationality, wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, 
				wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, wAllLevelAgentCodeIn, wMemberCardNo, wAuComm, wAuStore, 
				wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuShopping, wAuOther, wAuOtherRemark, wRelateAgentCodeIn, wAccountType, wAccountType1, wTerminateDate, wLineGrp, wStatus, 
				wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy, wUpdDt, wTelSMS_IOU, wStoreLock, wStoreNegative, wSort1, wSort2, wSort3, wShareJoinDate, 
				wIsShareGrp, wShareLevel, wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wRecordState
			from @mAgentTT Order by wRecordNum;

    
		open vRecCursor
		fetch next from vRecCursor into @RowID,@wCompNo,@wCageCodeIn,@wAgentCode,@wSubCode,@wAgentCodeIn,@wCName,@wEName,@wNickName,@wSex,@wBirthDate,
			@wAddress,@wTel,@wTelSMS,@wTelSMS_Roll,@wIDType,@wIDNo,@wNationality,@wProvince,@wLang1,@wLang2,@wEmail,@wRemark,@wGroupRemark,@wWebPassword,
			@wAgentLevel,@wUpLvlAgentCodeIn,@wIntroducerCodeIn,@wIntroducerCodeIn2,@wIntroducerRemark,@wAllLevelAgentCodeIn,@wMemberCardNo,@wAuComm,@wAuStore,
			@wAuIOU,@wAuRoom,@wAuTicket,@wAuExp,@wAuStoreBook,@wAuShopping,@wAuOther,@wAuOtherRemark,@wRelateAgentCodeIn,@wAccountType,@wAccountType1,@wTerminateDate,@wLineGrp,@wStatus,
			@wCurAgentCodeIn,@wCurAgentCode,@wType,@wUpdBy,@wUpdDt,@wTelSMS_IOU,@wStoreLock,@wStoreNegative,@wSort1,@wSort2,@wSort3,@wShareJoinDate,
			@wIsShareGrp,@wShareLevel,@wStoreAmt,@wStoreNoInt,@wTelSMS_Exp,@wSmsSingleRoom,@wTelOther,@wIntroducerStaff,@wRecordState
		close vRecCursor
		deallocate vRecCursor
	*/

        -- OP#17353 && OP#17113_Fixbug 20180321 
        IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

        IF @wImportRid IS NULL
            BEGIN
                SET @wCreateDate = @wUpdDt;
            END;

        SET @wHasNameCard = CASE
                                WHEN @wHasNameCard = 'True' THEN
                                    1
                                ELSE
                                    0
                            END;
        SET @wUpdDt = GETDATE();

        -- Get Upper Information (Checking LineGrp, Share Group)
        DECLARE
            @sAgentCode_GroupFormat   NVARCHAR(50)
          , @sAgentCode_SrcFormat     NVARCHAR(50)
          , @sAgentCode_DisplayFormat NVARCHAR(50)
          , @sCheckLineGrp            NVARCHAR(10);
        SET @sCheckLineGrp = N'';
        IF
            (
                SELECT
                    COUNT( * )
                FROM
                    RollsMary.dbo.mCompanyLineGrp
                WHERE
                    wExpireYearMth = ''
                    AND wLineGrp = @wLineGrp
            ) > 0
            BEGIN
                SET @sCheckLineGrp = @wLineGrp;
            END;

        -- OP#42939  [Rolipad] 於開戶IPAD加回V線開戶隨機20個戶口號碼選擇 ,  V 線任何情況都要用番 mSysTable 個 VALUE 去拎 @sAgentCode_xxxFormat, 唔再睇mCompanyLineGrp
        IF @wLineGrp = 'V'
            BEGIN
                SET @sCheckLineGrp = @wLineGrp;
            END;

        ---	
        SET @wShareGrp = N'';
        IF (@wIsShareGrp != 'Y')
            BEGIN

                SELECT
                    @wShareGrp = m2.wShareGrp
                FROM
                    mAgent          m
                    INNER JOIN
                        mAgentLevel v
                            ON
                        v.wAgentCodeIn = m.wAgentCodeIn
                    INNER JOIN
                        mAgent      m2
                            ON
                        m2.wAgentCodeIn = v.wLvlAgentCodeIn
                WHERE
                    m.wAgentCodeIn = @wUpLvlAgentCodeIn
                    AND m.wShareLevel = v.wShareLevel
                    AND v.wExpireYearMth = ''
                    AND v.wIsShareGrp = 'Y';
            END;
        ELSE
            BEGIN
                SET @wShareGrp = (CASE
                                      WHEN ISNULL( @wAgentCode_Old, '' ) = '' THEN
                                          @wAgentCode
                                      ELSE
                                          ISNULL( @wAgentCode_Old, '' )
                                  END
                                 );
            END;
        SET @wShareGrp = ISNULL( @wShareGrp, '' );

        ----------------------------------------------------------------------------------------------
        --- Check the upper agent is belong Comp Relate or not 
        IF
            (
                SELECT
                    COUNT( * )
                FROM
                    mAgentLevel
                WHERE
                    wExpireYearMth = ''
                    AND wAgentCodeIn = @wUpLvlAgentCodeIn
                    AND wLvlAgentCodeIn IN
                            (
                                SELECT wAgentCodeIn FROM mAgentCompRelate WHERE wIsWithOutDnLine = 'Y'
                            )
            ) > 0
            BEGIN
                SET @pRtnCode = 1;
                SET @pErrMessage = N'不能在 公司相關戶口 (Comp Relate) 下, 新增戶口';
                RAISERROR( @pErrMessage, 11, 1 );
            END;

        --- Check Special Role Control (CS Role only can Add/Edit JJ3 And EO3)	
        DECLARE @sRoleCd VARCHAR(15);
        SELECT
            @sRoleCd = wRoleCd
        FROM
            mUsr
        WHERE
            RowID = @wUpdBy;
        IF (ISNULL( @sRoleCd, '' ) != '')
            BEGIN
                IF
                    (
                        SELECT
                            COUNT( * )
                        FROM
                            dbo.fnSplit((
                                            SELECT
                                                wValue
                                            FROM
                                                mSysTable s
                                            WHERE
                                                s.wItemCode = 'ROLE_AGENTLINE_ALLOW' + '_' + @sRoleCd
                                        )
                                      , ','
                                       )
                        WHERE
                            item != ''
                    ) > 0
                    BEGIN
                        IF
                            (
                                SELECT
                                    COUNT( * )
                                FROM
                                    mAgentLevel v
                                WHERE
                                    v.wExpireYearMth = ''
                                    AND v.wLvlAgentCodeIn IN
                                            ((
                                                 SELECT
                                                     item
                                                 FROM
                                                     dbo.fnSplit(
                                                         (
                                                             SELECT
                                                                 wValue
                                                             FROM
                                                                 mSysTable s
                                                             WHERE
                                                                 s.wItemCode = 'ROLE_AGENTLINE_ALLOW' + '_' + @sRoleCd
                                                         )
                                                       , ','
                                                                )
                                                 WHERE
                                                     item != ''
                                             )
                                            )
                                    AND
                                        (
                                            @wAgentCodeIn = v.wAgentCodeIn
                                            OR @wUpLvlAgentCodeIn = v.wAgentCodeIn
                                        )
                            ) = 0
                            BEGIN

                                SET @pRtnCode = 1;
                                SET @pErrMessage = 'This Role Not Allow to Add/Update this Agent Line';
                                RAISERROR( @pErrMessage, 11, 1 );
                            END;
                    END;
            END;

        --- Check AAAAG AgentNo OP#13804
        DECLARE @sIsHoldNo VARCHAR(1);
        SELECT
            @sIsHoldNo = mst.wValue
        FROM
            dbo.mSysTable mst
        WHERE
            mst.wItemCode = 'IS_AAAAG_HOLD';
        IF (@wShareGrp = 'AAAAG')
            BEGIN
                IF (
                       @sIsHoldNo = 'Y'
                       AND @wAgentNo IN
                               (
                                   '2'
                                 , '3'
                                 , '4'
                                 , '5'
                                 , '7'
                                 , '8'
                                 , '9'
                                 , '11'
                                 , '44'
                                 , '88'
                                 , '111'
                                 , '333'
                                 , '555'
                                 , '666'
                                 , '777'
                                 , '888'
                                 , '1111'
                                 , '2222'
                                 , '3333'
                                 , '4444'
                                 , '9999'
                                 , '11111'
                                 , '22222'
                                 , '33333'
                                 , '44444'
                                 , '55555'
                                 , '66666'
                                 , '77777'
                                 , '88888'
                                 , '99999'
                                 , '111111'
                                 , '222222'
                                 , '333333'
                                 , '444444'
                                 , '555555'
                                 , '666666'
                                 , '777777'
                                 , '888888'
                                 , '999999'
                               )
                   )
                    BEGIN
                        SET @pRtnCode = 1;
                        SET @pErrMessage = N'戶口號碼不能選擇';
                        RAISERROR( @pErrMessage, 11, 1 );
                    END;
            END;

        ----------------------------------------------------------------------------------------------
        -- **** For wAgentCode_Old *****
        -- wGroupNo != '' (SunCity lineGrp) And wIsShareGrp='N' And wAgentCode_Old = '', then generate the AgentCode_Old
        IF (
               ISNULL( @wGroupNo, '' ) != ''
               AND ISNULL( @wAgentCode_Old, '' ) = ''
               AND @wIsShareGrp != 'Y'
           )
            BEGIN
                IF @wShareGrp IS NOT NULL
                    BEGIN
                        SET @wAgentCode_Old = @wShareGrp + @wAgentNo;
                    END;
            END;
        SET @wAgentCode_Old = (CASE
                                   WHEN @wAgentCode_Old IS NULL THEN
                                       ''
                                   ELSE
                                       @wAgentCode_Old
                               END
                              );
        ----------------------------------------------------------------------------------------------
        -- **** For wAgentCode *****	
        IF (@wType IN ( 'AGENT', 'STORE', 'STOREC' ))
            BEGIN
                SELECT
                    @sAgentCode_GroupFormat = wValue
                FROM
                    mSysTable
                WHERE
                    wType = 'COMP_CTRL'
                    AND wItemCode IN
                            (
                                'AGENTCODE_FORMAT_GROUP' + (CASE
                                                                WHEN @sCheckLineGrp <> '' THEN
                                                                    '_' + @sCheckLineGrp
                                                                ELSE
                                                                    ''
                                                            END
                                                           )
                            );
				--PRINT 'line:985 agent code format:'+ @sAgentCode_GroupFormat;
                IF (
                       @sAgentCode_GroupFormat IS NULL
                       OR @wType != 'AGENT'
                       OR ISNULL( @wGroupNo, '' ) = ''
                   )
                    BEGIN
                        SET @sAgentCode_GroupFormat = N'<wGroupNo><wAgentNo>';
                    END;
                --PRINT 'line:994 agent code format:'+ @sAgentCode_GroupFormat;
                SET @wAgentCode
                    = REPLACE(
                                 REPLACE(
                                            REPLACE( @sAgentCode_GroupFormat, '<wGroupNo>', @wGroupNo )
                                          , '<wAgentNo>'
                                          , @wAgentNo
                                        )
                               , '<wShareGrp>'
                               , @wShareGrp
                             );

            END;

        ----------------------------------------------------------------------------------------------
        -- **** For wAgentCode_Src *****	
        IF (@wType IN ( 'AGENT', 'STORE', 'STOREC' ))
            BEGIN
                SELECT
                    @sAgentCode_SrcFormat = wValue
                FROM
                    mSysTable
                WHERE
                    wType = 'COMP_CTRL'
                    AND wItemCode IN
                            (
                                'AGENTCODE_FORMAT_SRC' + (CASE
                                                              WHEN @sCheckLineGrp <> '' THEN
                                                                  '_' + @sCheckLineGrp
                                                              ELSE
                                                                  ''
                                                          END
                                                         )
                            );
                IF (@sAgentCode_SrcFormat IS NULL OR @wType != 'AGENT')
                    BEGIN
                        SET @sAgentCode_SrcFormat = N'<wGroupNo><wAgentNo>';
                    END;
                SET @wAgentCode_Src
                    = REPLACE(
                                 REPLACE(
                                            REPLACE( @sAgentCode_SrcFormat, '<wGroupNo>', @wGroupNo )
                                          , '<wAgentNo>'
                                          , @wAgentNo
                                        )
                               , '<wShareGrp>'
                               , @wShareGrp
                             );
            END;
        ----------------------------------------------------------------------------------------------
        -- **** For wAgentCode_Display [(<wShareGrp>) <wAgentCode>] *****	
        IF (@wType IN ( 'AGENT', 'STORE', 'STOREC' ))
            BEGIN
                SELECT
                    @sAgentCode_DisplayFormat = wValue
                FROM
                    mSysTable
                WHERE
                    wType = 'COMP_CTRL'
                    AND wItemCode IN
                            (
                                'AGENTCODE_FORMAT_DISPLAY' + (CASE
                                                                  WHEN @sCheckLineGrp <> '' THEN
                                                                      '_' + @sCheckLineGrp
                                                                  ELSE
                                                                      ''
                                                              END
                                                             )
                            );
                IF (@sAgentCode_DisplayFormat IS NULL OR @wType != 'AGENT')
                    BEGIN
                        SET @sAgentCode_DisplayFormat = N'<wAgentCode>';
                    END;
                SET @wAgentCode_Display
                    = REPLACE(
                                 REPLACE( @sAgentCode_DisplayFormat, '<wShareGrp>', @wShareGrp )
                               , '<wAgentCode>'
                               , @wAgentCode
                             );
            END;

        ----------------------------------------------------------------------------------------------
        --- Check wGroupNo+wAgentNo And wAgentCode_Old exist or not
        IF @wType IN
               (
                   'AGENT', 'STORE', 'STOREC'
               )
            BEGIN
                -- Check wGroupNo+wAgentNo
				PRINT 'line:1083 AgentCode:'+@wAgentCode
                IF EXISTS
                    (
                        SELECT
                            RowID
                        FROM
                            mAgent
                        WHERE
                            (
                                wAgentCode = @wAgentCode
                                OR wAgentCode_Old = @wAgentCode
                            )
                            AND wStatus IN
                                    (
                                        'A', 'I'
                                    )
                            AND wType IN
                                    (
                                        'AGENT', 'STORE', 'STOREC'
                                    )
                    )
                    BEGIN
                        SET @pRtnCode = 1;
                        SET @pErrMessage = 'Agent Code Already Exists';
                        RAISERROR( @pErrMessage, 11, 1 );
                    END;
                -- Check wAgentCode_Old
                IF ISNULL( @wAgentCode_Old, '' ) != ''
                    BEGIN
                        IF EXISTS
                            (
                                SELECT
                                    RowID
                                FROM
                                    mAgent
                                WHERE
                                    (
                                        wAgentCode = @wAgentCode_Old
                                        OR wAgentCode_Old = @wAgentCode_Old
                                    )
                                    AND wStatus IN
                                            (
                                                'A', 'I'
                                            )
                                    AND wType IN
                                            (
                                                'AGENT', 'STORE', 'STOREC'
                                            )
                            )
                            BEGIN
                                SET @pRtnCode = 1;
                                SET @pErrMessage = 'AgentCode_Old Already Exists';
                                RAISERROR( @pErrMessage, 11, 1 );
                            END;
                    END;
            END;
        -----------------------------------------------------------
        SET @vCurrYearMth = ISNULL((
                                       SELECT
                                           TOP 1
                                           p.wYear + p.wMonth
                                       FROM
                                           (
                                               SELECT
                                                   TOP 1
                                                   wCompNo
                                                 , wCageCodeIn
                                                 , wDate
                                                 , wShift
                                               FROM
                                                   eCompShift
                                               WHERE
                                                   wCompNo = @wCompNo
                                                   AND wCageCodeIn = @wCageCodeIn
                                               ORDER BY
                                                   wDate DESC
                                                 , wShift DESC
                                           )                 e
                                           LEFT JOIN
                                               mSettlePeriod p
                                                   ON
                                               p.wCompNo = e.wCompNo
                                               AND p.wCageCodeIn = e.wCageCodeIn
                                               AND e.wDate
                                               BETWEEN p.wStartDate AND p.wEndDate
                                       ORDER BY
                                           wUpdDt
                                   )
                                 , ''
                                  );

        IF @vCurrYearMth = ''
            BEGIN
                SET @pRtnCode = 2;
                SET @pErrMessage = 'Current Period Not Found';
                RAISERROR( @pErrMessage, 11, 1 );
            END;

        -- get RowId for mAgent
        IF @RowID = 0
            BEGIN
                EXEC spa.GetRowID @pRowCompNo, 'mAgent', @RowID OUTPUT;
                SET @wAgentCodeIn = @RowID;
            END;

        -- get RowId for mAgentLevel
        SET @vAgentLevelRowReserved = 1 +
                                          (
                                              SELECT
                                                  COUNT( * )
                                              FROM
                                                  mAgentLevel
                                              WHERE
                                                  wAgentCodeIn = @wUpLvlAgentCodeIn
                                                  AND wExpireYearMth = ''
                                          );
        DECLARE @pReturnRID BIGINT;
        EXEC spa.GetRowID_MutV2
            @pRowCompNo
          , 'mAgentLevel'
          , @vAgentLevelRowReserved
          , @vAgentLevelRowID OUTPUT;
        SET @vAgentLevelRowID -= @vAgentLevelRowReserved - 1;

        -- get RowId for eSettleItemSetlevel
        SET @vSettleSetLevelRowReserved = @vAgentLevelRowReserved;
        EXEC spa.GetRowID_MutV2
            @pRowCompNo
          , 'eSettleItemSetlevel'
          , @vSettleSetLevelRowReserved
          , @vSettleSetLevelRowID OUTPUT;
        SET @vSettleSetLevelRowID -= @vSettleSetLevelRowReserved - 1;

        -- initial the columns value for mAgent record
        SET @wCurAgentCodeIn = '';
        SET @wCurAgentCode = N'';
        SET @wSubCode = N'';
        SET @wEName = ISNULL( @wEName, '' );
        SET @wNickName = ISNULL( @wNickName, '' );
        SET @wAddress = ISNULL( @wAddress, '' );
        SET @wTel = ISNULL( @wTel, '' );
        SET @wTelSMS = ISNULL( @wTelSMS, '' );
        SET @wTelSMS_Roll = ISNULL( @wTelSMS_Roll, '' );
        SET @wIDNo = ISNULL( @wIDNo, '' );
        SET @wNationality = ISNULL( @wNationality, '' );
        SET @wProvince = ISNULL( @wProvince, '' );
        SET @wRemark = ISNULL( @wRemark, '' );
        SET @wGroupRemark = ISNULL( @wGroupRemark, '' );
        SET @wWebPassword = ISNULL( @wWebPassword, '' );
        SET @wIntroducerCodeIn = ISNULL( @wIntroducerCodeIn, '' );
        SET @wIntroducerCodeIn2 = ISNULL( @wIntroducerCodeIn2, '' );
        SET @wMemberCardNo = ISNULL( @wMemberCardNo, '' );
        SET @wAuOtherRemark = ISNULL( @wAuOtherRemark, '' );
        SET @wAccountType = ISNULL( @wAccountType, '' );
        SET @wAccountType1 = ISNULL( @wAccountType1, '' );
        SET @wIsShareGrp = ISNULL( @wIsShareGrp, '' );

        -- get the top level group using Upper Level to search 'Level 1' (lineGroup eg. A, B, X....)
        SELECT
            @wLineGrp = m.wLineGrp
        FROM
            mAgentLevel v
            INNER JOIN
                mAgent  m
                    ON
                m.wAgentCodeIn = v.wLvlAgentCodeIn
        WHERE
            v.wAgentCodeIn = @wUpLvlAgentCodeIn
            AND v.wAgentLevel = 1
            AND v.wExpireYearMth = '';

        SELECT
            @wViewGrp = m.wViewGrp
        FROM
            mAgent m
        WHERE
            m.wAgentCodeIn = @wUpLvlAgentCodeIn;

        --  SELECT
        -- @wViewGrp = m.wViewGrp
        --  FROM
        -- mAgentLevel v
        -- INNER JOIN mAgent m
        -- ON m.wAgentCodeIn = v.wLvlAgentCodeIn
        --  WHERE v.wAgentCodeIn = @wUpLvlAgentCodeIn
        --AND v.wAgentLevel = @wAgentLevel - 1
        --AND v.wExpireYearMth = ''


        -- get All Level AgentCodeIn, Share Level From Upper Level
        SELECT
            @wAllLevelAgentCodeIn = ISNULL( wAllLevelAgentCodeIn, '' )
          , @vShareLevel          = wShareLevel
        FROM
            mAgent
        WHERE
            wAgentCodeIn = @wUpLvlAgentCodeIn;
        IF @wAllLevelAgentCodeIn = ''
           OR @wAllLevelAgentCodeIn IS NULL
            BEGIN
                SET @wAllLevelAgentCodeIn = N'|';
            END;
        SET @wAllLevelAgentCodeIn += @wAgentCodeIn + N'|';
        --
        IF @wIsShareGrp = 'Y'
           AND @vShareLevel IS NULL
            BEGIN
                SET @vShareLevel = 1;
            END;
        ELSE
            BEGIN
                IF @wIsShareGrp = 'Y'
                   AND @vShareLevel IS NOT NULL
                    BEGIN
                        SET @vShareLevel = @vShareLevel + 1;
                    END;
            END;
        SET @wShareLevel = @vShareLevel;

        -- get Agent Sort1, Sort2, Sort3
        SET @vSortCount = 0;
        SET @vSortLen = LEN( @wAgentNo );
        SET @vSortSwitch = 0;
        SET @vSortCurType = 0;
        SET @vSortGetType = 0;
        SET @vSort1 = N'';
        SET @vSort2 = N'';
        SET @vSort3 = N'';
        SET @vPartChar = N'';
        --
        IF (@wGroupNo != '')
            BEGIN
                -- SET @sSort1 = isnull(@sShareGrp,'') + @sGroupNo;  -- if want to use wAgentCode_Display for sorting
                SET @vSort1 = @wGroupNo;
                SET @vSortSwitch = 1;
            END;
        -- Set Switch
        WHILE @vSortCount <= @vSortLen
            BEGIN
                SET @vSortCount = @vSortCount + 1;
                SET @vPartChar = SUBSTRING( @wAgentNo, @vSortCount, 1 );
                -- Compare the Type Change
                SET @vSortCurType = (CASE
                                         WHEN @vPartChar
                                              BETWEEN 'a' AND 'z' THEN
                                             1
                                         WHEN @vPartChar
                                              BETWEEN '0' AND '9' THEN
                                             2
                                         ELSE
                                             3
                                     END
                                    );
                IF @vSortGetType <> @vSortCurType
                    BEGIN
                        SET @vSortGetType = @vSortCurType;
                        SET @vSortSwitch = @vSortSwitch + 1;
                    END;
                -- Base on Switch No to assign value to field
                IF (@vSortSwitch = 1)
                    BEGIN
                        SET @vSort1 = @vSort1 + @vPartChar;
                    END;
                ELSE
                    BEGIN
                        IF (@vSortSwitch = 2)
                            BEGIN
                                SET @vSort2 = @vSort2 + @vPartChar;
                            END;
                        ELSE
                            BEGIN
                                IF (@vSortSwitch >= 3)
                                    BEGIN
                                        SET @vSort3 = @vSort3 + @vPartChar;
                                    END;
                            END;
                    END;
            END;
        SET @wSort1 = dbo.fnFillZero_Opt( @vSort1, 10, 'Y' );
        SET @wSort2 = dbo.fnFillZero_Opt( @vSort2, 10, 'Y' );
        SET @wSort3 = dbo.fnFillZero_Opt( @vSort3, 10, 'Y' );

        -- get wLineGrp_CompCName (外團廳名, OP#15729)
        SET @wLineGrp_CompCName = N'';
        IF (@wLineGrp != '')
            BEGIN
                IF (@wType = 'AGENT')
                    BEGIN
                        SET @wLineGrp_CompCName = ISNULL((
                                                             SELECT
                                                                 wCompCName_Agent
                                                             FROM
                                                                 dbo.mCompanyLineGrp
                                                             WHERE
                                                                 wExpireYearMth = ''
                                                                 AND wLineGrp = @wLineGrp
                                                                 AND wCompNo = @wCompNo
                                                         )
                                                       , ''
                                                        );
                    END;
                ELSE IF (@wType = 'AUTH')
                    BEGIN
                        SET @wLineGrp_CompCName = ISNULL((
                                                             SELECT
                                                                 wLineGrp_CompCName
                                                             FROM
                                                                 dbo.mAgent a
                                                             WHERE
                                                                 a.wType = 'AGENT'
                                                                 AND a.wAgentCodeIn = @wUpLvlAgentCodeIn
                                                         )
                                                       , ''
                                                        );
                    END;
            END;

        -- get GroupID (OP#15921)
        SET @wGroupID = ISNULL((
                                   SELECT
                                       wGroupID
                                   FROM
                                       dbo.mAgent ma
                                   WHERE
                                       ma.wAgentCodeIn = @wUpLvlAgentCodeIn
                               )
                             , ''
                              );
        -----------------------------------------------------------

        IF @wType = 'AGENT'
           AND @wLineGrp = 'V'
            BEGIN
                IF @wGroupNo NOT LIKE 'V[0-9][0-9][0-9]'
                    BEGIN
                        SET @pRtnCode = 1;
                        SET @pErrMessage = N'資料未能符合要求 - 戶口號碼 (V線組)';
                        RAISERROR( @pErrMessage, 11, 1 );
                    END;

                IF @wAgentLevel = 2
                    BEGIN
                        IF @wAgentNo LIKE '%[0-9]%'
                            BEGIN
                                SET @pRtnCode = 1;
                                SET @pErrMessage = N'資料未能符合要求 - 戶口號碼 (V線組)';
                                RAISERROR( @pErrMessage, 11, 1 );
                            END;
                    END;
                ELSE
                    BEGIN
                        IF @wAgentNo NOT LIKE '[A-Z]%[0-9]%'
                            BEGIN
                                SET @pRtnCode = 1;
                                SET @pErrMessage = N'資料未能符合要求 - 戶口號碼 (V線組)';
                                RAISERROR( @pErrMessage, 11, 1 );
                            END;
                    END;

                IF ISNULL( @wAgentCode_Old, '' ) = ''
                    BEGIN
                        SET @pRtnCode = 1;
                        SET @pErrMessage = N'資料未能符合要求 - 原戶口號碼不正確';
                        RAISERROR( @pErrMessage, 11, 1 );
                    END;

                /*
		2019-09-12 16:00:14 OP#33553 FEATURE 鉅星V線戶口特別處理 
		1. RoliPad and Rollsmary 開鉅星V線戶口時需要加入檢查, 符合下列其中一個條件需要return error "不能重複於太陽城開戶"
		(A)戶主名稱存在於Rollsmary 外團線以外戶口 戶主 名稱+證件類型+證件編號
		OR
		(B)戶主名稱存在於Rollsmary 外團線以外戶口 戶主 名稱+出生日期
		2. 如出現上面情況需要有log 該戶口資料明細 (sql query)
		上面checking 需要加ON/OFF

		*/

                DECLARE
                    @sOnAgentCreateCheckVLineAccount VARCHAR(1) = 'N' --Check ON/OFF
                  , @sCntVLineAccount                INT        = 0;

                SELECT
                    @sOnAgentCreateCheckVLineAccount = st.wValue
                FROM
                    RollsMary.dbo.mSysTable st
                WHERE
                    st.wItemCode = 'ON_AGENT_CREATE_CHECK_V_LINE_ACCOUNT';

                IF ISNULL( @sOnAgentCreateCheckVLineAccount, '' ) = 'Y'
                    BEGIN
                        SELECT
                            @sCntVLineAccount = COUNT( 1 )
                        FROM
                            dbo.mAgent a
                        WHERE
                            a.wLineGrp NOT IN
                                (
                                    SELECT
                                        DISTINCT
                                        wLineGrp
                                    FROM
                                        dbo.mCompanyLineGrp
                                    WHERE
                                        wExpireYearMth = ''
                                        AND wLineGrp <> ''
                                )
                            AND a.wStatus IN
                                    (
                                        'A', 'I'
                                    )
                            AND a.wType IN
                                    (
                                        'AGENT', 'AUTH'
                                    )
                            AND
                                (
                                    (
                                        ISNULL( a.wCName, '' ) <> ''
                                        AND ISNULL( a.wIDType, '' ) <> ''
                                        AND ISNULL( a.wIDNo, '' ) <> ''
                                        AND a.wCName = @wCName
                                        AND a.wIDType = @wIDType
                                        AND a.wIDNo = @wIDNo
                                    )
                                    OR --@wCName 名稱+ @wIDType 證件類型+ @wIDNo證件編號
                                        (
                                            ISNULL( a.wCName, '' ) <> ''
                                            AND a.wBirthDate IS NOT NULL
                                            AND a.wCName = @wCName
                                            AND a.wBirthDate = @wBirthDate
                                        )
                                );
                        IF @sCntVLineAccount > 0
                            BEGIN
                                SET @pRtnCode = 329999;
                                SET @pErrMessage = N'不能重複於太陽城開戶';
                                RAISERROR( @pErrMessage, 11, 1 );
                            END;

                    END;


            END;

        IF (@wType = 'AUTH')
            BEGIN
                IF
                    (
                        SELECT
                            COUNT( 1 )
                        FROM
                            dbo.mAgentIdentity mai
                        WHERE
                            mai.wAgentCodeIn = @wUpLvlAgentCodeIn
                            AND mai.wType = 'CF_INACTIVE'
                            AND mai.wValue = 'Y'
                    ) > 0
                    OR
                        (
                            SELECT
                                COUNT( 1 )
                            FROM
                                dbo.mAgent ma
                            WHERE
                                ma.wAgentCodeIn = @wUpLvlAgentCodeIn
                                AND ma.wStatus <> 'A'
                        ) > 0
                    BEGIN
                        SET @pRtnCode = 1;
                        RAISERROR( N'戶口不活躍不能修改', 16, 1 );
                    END;
            END;

        DECLARE
            @sAuthCheckCount  INT
          , @sAgentCheckCount INT
          , @sXmlCheckCount   INT;

        -- Auth
        SELECT
            @sAuthCheckCount = COUNT( ma.wAgentCodeIn )
        FROM
            dbo.mAgent ma
        WHERE
            ma.wUpLvlAgentCodeIn = @wUpLvlAgentCodeIn --OP#17353 && OP#17113_Fixbug 20180321  CASE WHEN @wType = 'AGENT' THEN @wAgentCodeIn ELSE @wUpLvlAgentCodeIn END
            AND ma.wAgentCodeIn != @wAgentCodeIn
            AND (@wNickName = ma.wCName)
            AND ma.wNickName != ''
            AND ma.wType = 'AUTH'; --OP#17353 && OP#17113_Fixbug 20180321 


        -- Agent
        SELECT
            @sAgentCheckCount = COUNT( ma.wAgentCodeIn )
        FROM
            dbo.mAgent ma
        WHERE
            --ma.wAgentCodeIn = CASE WHEN @wType = 'AGENT' THEN @wAgentCodeIn ELSE @wUpLvlAgentCodeIn END OP#17353 && OP#17113_Fixbug 20180321 
            ma.wAgentCodeIn = CASE
                                  WHEN @wType = 'AGENT' THEN
                                      @wUpLvlAgentCodeIn
                                  ELSE
                                      @wAgentCodeIn
                              END
            AND ma.wAgentCodeIn != @wAgentCodeIn
            AND (@wNickName = ma.wCName)
            AND ma.wNickName != '';

        -- 對自己
        SELECT
            @sXmlCheckCount = CASE
                                  WHEN @wNickName = @wCName THEN
                                      1
                                  ELSE
                                      0
                              END;

        --OP#17353 && OP#17113_Fixbug 20180321 
        --IF (ISNULL(@sAuthCheckCount, 0) + ISNULL(@sAgentCheckCount, 0) + ISNULL(@sXmlCheckCount, 0)) > 0
        --BEGIN
        --	RAISERROR (N'暱稱不能與[戶主]或[授權人] 其中一個名稱相同', 16, 1); 
        --END

        --OP#17353 && OP#17113_Fixbug 20180321 
        IF (ISNULL( @sAuthCheckCount, 0 )) > 0
            BEGIN
                SET @pRtnCode = 1;
                SET @pErrMessage = N'暱稱不能與[授權人]或[幕後老闆]或[幕佬 - MD提供] 名稱相同';
                RAISERROR( @pErrMessage, 16, 1 );
            END;

        --OP#17353 && OP#17113_Fixbug 20180321 
        IF (ISNULL( @sAgentCheckCount, 0 )) > 0
            BEGIN
                --RAISERROR (N'暱稱不能與[戶主]或[授權人] 其中一個名稱相同', 16, 1); OP#17353 && OP#17113_Fixbug 20180321 
                SET @pRtnCode = 1;
                SET @pErrMessage = N'暱稱不能與[上線]名稱相同';
                RAISERROR( @pErrMessage, 16, 1 );
            END;

        --OP#17353 && OP#17113_Fixbug 20180321 
        IF (ISNULL( @sXmlCheckCount, 0 )) > 0
            BEGIN
                --RAISERROR (N'暱稱不能與[戶主]或[授權人] 其中一個名稱相同', 16, 1); OP#17353 && OP#17113_Fixbug 20180321 
                SET @pRtnCode = 1;
                SET @pErrMessage = N'暱稱不能與[戶主]名稱相同';
                RAISERROR( @pErrMessage, 16, 1 );
            END;

        --
        --OP#17353 && OP#17113_Fixbug 20180321 
        --BEGIN TRANSACTION
        INSERT INTO
            [dbo].[mAgent]
        (
            RowID
          , wCompNo
          , wCageCodeIn
          , wAgentCode
          , wSubCode
          , wAgentCodeIn
          , wCName
          , wEName
          , wNickName
          , wSex
          , wBirthDate
          , wAddress
          , wTel
          , wTelSMS
          , wTelSMS_Roll
          , wIDType
          , wOthersIDType
          , wIDNo
          , wIDExpireDate
          , wNationality
          , wProvince
          , wLang1
          , wLang2
          , wEmail
          , wRemark
          , wGroupRemark
          , wWebPassword
          , wAgentLevel
          , wUpLvlAgentCodeIn
          , wIntroducerCodeIn
          , wIntroducerCodeIn2
          , wIntroducerRemark
          , wAllLevelAgentCodeIn
          , wMemberCardNo
          , wAuComm
          , wAuStore
          , wAuIOU
          , wAuRoom
          , wAuTicket
          , wAuExp
          , wAuStoreBook
          , wAuShopping
          , wAuOther
          , wAuOtherRemark
          , wRelateAgentCodeIn
          , wAccountType
          , wAccountType1
          , wCreateDate
          , wTerminateDate
          , wLineGrp
          , wStatus
          , wCurAgentCodeIn
          , wCurAgentCode
          , wType
          , wUpdBy
          , wUpdDt
          , wTelSMS_IOU
          , wStoreLock
          , wStoreNegative
          , wSort1
          , wSort2
          , wSort3
          , wShareJoinDate
          , wIsShareGrp
          , wShareLevel
          , wIOUContractNo
          , wLvl2CreditContractNo
          , wStoreAmt
          , wStoreNoInt
          , wTelSMS_Exp
          , wSmsSingleRoom
          , wTelOther
          , wIntroducerStaff
          , wCity
          , wAuthBy
          , wAuthIdentity
          , wGroupNo
          , wAgentNo
          , wAgentCode_Src
          , wAgentCode_Old
          , wShareGrp
          , wAgentCode_Display
          , wAcctType
          , wAppliedBy
          , wTitle
          , wTitleOther
          , wLastName
          , wFirstName
          , wPinyin
          , wPhoneOthers
          , wPhoneSameAsSms
          , wSmsTested
          , wWeibo
          , wWeChat
          , wQQ
          , wFacebook
          , wSMS_Remark
          , wWhatsapp
          , wLine
          , wOtherSocialMedia
          , wPostalCode
          , wCounty
          , wStaffReferral
          , wSpokenLang
          , wSpokenOther
          , wWrittenLang
          , wContactMethod
          , wHasNameCard
          , wCrtby
          , wApprovedby
          , wCountry
          , wPassptExpiry
          , wDtCrt
          , wDtApproved
          , wCanBeElite
          , wIsInterestedInGoft
          , wIsBindingMobileSunApps
          , wIsNameCardProvided
          , wOverseasVIPExp
          , wOverseasVIPExpDtl
          , wRelation
          , wRelativeName
          , wRelativeDepartment
          , wAgentType
          , wLevelType
          , wHoldStoreCashChip
          , wStoreNegativeAmt
          , wIVRPwd
          , wOccupation
          , wPost
          , wAssetsReport
          , wOverseasTimes
          , wOverseasArea
          , wOverseasFrequency
          , wOtherCageCredit
          , wOtherCage
          , wOtherCageType
          , wAgentCreateAmt
          , wPercentAgent
          , wPercentPlayer
          , wIsDirectCreditAcc
          , wNoIVR
          , wImportRid
          , wFormNumber
          , wExpTerminate
          , wExpAutoTransfer
          , wEliteMember
          , wViewGrp
          , wTelebetCurrCode
          , wIsSysTelbPw
          , wTelbCashType
          , wLineGrp_CompCName
          , wGroupID
        )
        VALUES
        (
            @RowID
          , @wCompNo
          , @wCageCodeIn
          , @wAgentCode
          , @wSubCode
          , @wAgentCodeIn
          , @wCName
          , @wEName
          , @wNickName
          , @wSex
          , @wBirthDate
          , @wAddress
          , @wTel
          , @wTelSMS
          , @wTelSMS_Roll
          , @wIDType
          , @wOthersIDType
          , @wIDNo
          , @wIDExpireDate
          , @wNationality
          , @wProvince
          , @wLang1
          , @wLang2
          , @wEmail
          , @wRemark
          , @wGroupRemark
          , @wWebPassword
          , @wAgentLevel
          , @wUpLvlAgentCodeIn
          , @wIntroducerCodeIn
          , @wIntroducerCodeIn2
          , @wIntroducerRemark
          , @wAllLevelAgentCodeIn
          , @wMemberCardNo
          , @wAuComm
          , @wAuStore
          , @wAuIOU
          , @wAuRoom
          , @wAuTicket
          , @wAuExp
          , @wAuStoreBook
          , @wAuShopping
          , @wAuOther
          , @wAuOtherRemark
          , @wRelateAgentCodeIn
          , @wAccountType
          , @wAccountType1
          , ISNULL( @wCreateDate, @wUpdDt )
          , @wTerminateDate
          , @wLineGrp
          , @wStatus
          , @wCurAgentCodeIn
          , @wCurAgentCode
          , @wType
          , @wUpdBy
          , @wUpdDt
          , @wTelSMS_IOU
          , @wStoreLock
          , @wStoreNegative
          , @wSort1
          , @wSort2
          , @wSort3
          , @wShareJoinDate
          , @wIsShareGrp
          , @wShareLevel
          , @wIOUContractNo
          , @wLvl2CreditContractNo
          , @wStoreAmt
          , @wStoreNoInt
          , @wTelSMS_Exp
          , @wSmsSingleRoom
          , @wTelOther
          , @wIntroducerStaff
          , @wCity
          , @wAuthBy
          , @wAuthIdentity
          , @wGroupNo
          , @wAgentNo
          , @wAgentCode_Src
          , @wAgentCode_Old
          , @wShareGrp
          , @wAgentCode_Display
          , @wAcctType
          , @wAppliedBy
          , @wTitle
          , @wTitleOther
          , @wLastName
          , @wFirstName
          , @wPinyin
          , @wPhoneOthers
          , @wPhoneSameAsSms
          , @wSmsTested
          , @wWeibo
          , @wWeChat
          , @wQQ
          , @wFacebook
          , @wSMS_Remark
          , @wWhatsapp
          , @wLine
          , @wOtherSocialMedia
          , @wPostalCode
          , @wCounty
          , @wStaffReferral
          , @wSpokenLang
          , @wSpokenOther
          , @wWrittenLang
          , @wContactMethod
          , @wHasNameCard
          , @wCrtby
          , @wApprovedby
          , @wCountry
          , @wPassptExpiry
          , @wDtCrt
          , @wDtApproved
          , @wCanBeElite
          , @wIsInterestedInGoft
          , @wIsBindingMobileSunApps
          , @wIsNameCardProvided
          , @wOverseasVIPExp
          , @wOverseasVIPExpDtl
          , @wRelation
          , @wRelativeName
          , @wRelativeDepartment
          , @wAgentType
          , @wLevelType
          , @wHoldStoreCashChip
          , @wStoreNegativeAmt
          , @wIVRPwd
          , @wOccupation
          , @wPost
          , @wAssetsReport
          , @wOverseasTimes
          , @wOverseasArea
          , @wOverseasFrequency
          , @wOtherCageCredit
          , @wOtherCage
          , @wOtherCageType
          , @wAgentCreateAmt
          , @wPercentAgent
          , @wPercentPlayer
          , [dbo].[fnCheckIsDirectCreditAcc](
                                                @wAgentCodeIn
                                              , @wShareGrp
                                              , @wShareLevel
                                              , @wType
                                              , @wAgentLevel
                                              , @wIOUContractNo
                                            )
          --(CASE WHEN ((@wShareGrp IN ('AA', 'XX', 'ZZ', 'EO', 'JJ', 'XBD') AND @wType = 'AGENT' AND @wAgentLevel = 3) OR @wIOUContractNo <> '') THEN 'Y' ELSE 'N' END), 
          , @wNoIVR
          , @wImportRid
          , @wFormNumber
          , @wExpTerminate
          , @wExpAutoTransfer
          , @wEliteMember
          , @wViewGrp
          , @wTelebetCurrCode
          , @wIsSysTelbPw
          , @wTelbCashType
          , @wLineGrp_CompCName
          , @wGroupID
        );

        DECLARE
            @dExtDataXml  XML
          , @sSnapshotXML XML;

        SET @dExtDataXml =
            (
                SELECT
                    @wAgentCodeIn         AS wAgentCodeIn
                  , @wBindingSunAppTel    AS wBindingSunAppTel
                  , @wSunAppTransferLimit AS wSunAppTransferLimit
                  , @wIsSunAppTransfer    AS wIsSunAppTransfer
                  , @wIsCFTransfer        AS wIsCFTransfer
                  , @wUpdBy               AS wUpdBy
                  , @wUpdDt               AS wUpdDt
                FOR XML RAW( 'Record' ), ROOT( 'DataSet' )
            );
        EXEC [spa].[SetAgentExt]
            @dExtDataXml
          , 'I'
          , @pRowCompNo
          , 'N'
          , ''
          , NULL
          , @pRtnCode OUTPUT
          , @pErrMessage OUTPUT;

        IF (@pRtnCode != 0)
            BEGIN
                RAISERROR( @pErrMessage, 11, 1 );
            END;

        -- 新開戶加入新會籍Snapshot, 當佢轉 尊盈 / 尊悅 再update同月份既Snapshot
        SELECT
            @sSnapshotXML =
            (
                SELECT
                    @wAgentCodeIn AS AgentCodeIn
                  , @vCurrYearMth AS YearMth
                  , 'N01'         AS AccountType
                  , @wUpdDt       AS UpdDT
                  , 'I'           AS RecordState
                FOR XML RAW( 'Record' ), ROOT( 'DataSet' )
            );

        EXEC SUNERP.spa.SetAgentAccTypeSnapshot
            @pXML = @sSnapshotXML           -- xml
          , @pMainCompNo = @wCompNo         -- int
          , @pTestMode = 0                  -- int
          , @pNonceToken = NULL             -- varchar(64)
          , @pErrCode = @pRtnCode OUTPUT    -- int
          , @pErrMsg = @pErrMessage OUTPUT; -- nvarchar(200)

        IF (@pRtnCode != 0)
            BEGIN
                RAISERROR( @pErrMessage, 11, 1 );
            END;


        -- New Logic: 如果申請人身份係戶主的時候, 會自動新增戶主授權人
        IF (@wAppliedBy = 'HOLDER')
            BEGIN
                DECLARE
                    @Auth_RowID       BIGINT
                  , @Auth_AgentCodeIn VARCHAR(14);

                BEGIN
                    EXEC spa.GetRowID @pRowCompNo, 'mAgent', @Auth_RowID OUTPUT;
                    SET @Auth_AgentCodeIn = @Auth_RowID;
                END;

                INSERT INTO
                    [dbo].[mAgent]
                (
                    RowID
                  , wCompNo
                  , wCageCodeIn
                  , wAgentCode
                  , wSubCode
                  , wAgentCodeIn
                  , wCName
                  , wEName
                  , wNickName
                  , wSex
                  , wBirthDate
                  , wAddress
                  , wTel
                  , wTelSMS
                  , wTelSMS_Roll
                  , wIDType
                  , wOthersIDType
                  , wIDNo
                  , wIDExpireDate
                  , wNationality
                  , wProvince
                  , wLang1
                  , wLang2
                  , wEmail
                  , wRemark
                  , wGroupRemark
                  , wWebPassword
                  , wAgentLevel
                  , wUpLvlAgentCodeIn
                  , wIntroducerCodeIn
                  , wIntroducerCodeIn2
                  , wIntroducerRemark
                  , wAllLevelAgentCodeIn
                  , wMemberCardNo
                  , wAuComm
                  , wAuStore
                  , wAuIOU
                  , wAuRoom
                  , wAuTicket
                  , wAuExp
                  , wAuStoreBook
                  , wAuShopping
                  , wAuOther
                  , wAuOtherRemark
                  , wRelateAgentCodeIn
                  , wAccountType
                  , wAccountType1
                  , wCreateDate
                  , wTerminateDate
                  , wLineGrp
                  , wStatus
                  , wCurAgentCodeIn
                  , wCurAgentCode
                  , wType
                  , wUpdBy
                  , wUpdDt
                  , wTelSMS_IOU
                  , wStoreLock
                  , wStoreNegative
                  , wSort1
                  , wSort2
                  , wSort3
                  , wShareJoinDate
                  , wIsShareGrp
                  , wShareLevel
                  , wIOUContractNo
                  , wLvl2CreditContractNo
                  , wStoreAmt
                  , wStoreNoInt
                  , wTelSMS_Exp
                  , wSmsSingleRoom
                  , wTelOther
                  , wIntroducerStaff
                  , wCity
                  , wAuthBy
                  , wAuthIdentity
                  , wGroupNo
                  , wAgentNo
                  , wAgentCode_Src
                  , wAgentCode_Old
                  , wShareGrp
                  , wAgentCode_Display
                  , wAcctType
                  , wAppliedBy
                  , wTitle
                  , wTitleOther
                  , wLastName
                  , wFirstName
                  , wPinyin
                  , wPhoneOthers
                  , wPhoneSameAsSms
                  , wSmsTested
                  , wWeibo
                  , wWeChat
                  , wQQ
                  , wFacebook
                  , wSMS_Remark
                  , wWhatsapp
                  , wLine
                  , wOtherSocialMedia
                  , wPostalCode
                  , wCounty
                  , wStaffReferral
                  , wSpokenLang
                  , wSpokenOther
                  , wWrittenLang
                  , wContactMethod
                  , wHasNameCard
                  , wCrtby
                  , wApprovedby
                  , wCountry
                  , wPassptExpiry
                  , wDtCrt
                  , wDtApproved
                  , wCanBeElite
                  , wIsInterestedInGoft
                  , wIsBindingMobileSunApps
                  , wIsNameCardProvided
                  , wOverseasVIPExp
                  , wOverseasVIPExpDtl
                  , wRelation
                  , wRelativeName
                  , wRelativeDepartment
                  , wAgentType
                  , wLevelType
                  , wHoldStoreCashChip
                  , wStoreNegativeAmt
                  , wIVRPwd
                  , wOccupation
                  , wPost
                  , wAssetsReport
                  , wOverseasTimes
                  , wOverseasArea
                  , wOverseasFrequency
                  , wOtherCageCredit
                  , wOtherCage
                  , wOtherCageType
                  , wAgentCreateAmt
                  , wPercentAgent
                  , wPercentPlayer
                  , wIsDirectCreditAcc
                  , wNoIVR
                  , wImportRid
                  , wFormNumber
                  , wExpTerminate
                  , wExpAutoTransfer
                  , wEliteMember
                  , wViewGrp
                  , wTelebetCurrCode
                  , wIsSysTelbPw
                  , wTelbCashType
                  , wLineGrp_CompCName
                  , wGroupID
                )
                SELECT
                    RowID                   = @Auth_RowID
                  , wCompNo                 = @wCompNo
                  , wCageCodeIn             = @wCageCodeIn
                  , wAgentCode              = @wAgentCode
                  , wSubCode                = @wSubCode
                  , wAgentCodeIn            = @Auth_AgentCodeIn
                  , wCName                  = @wCName
                  , wEName                  = ''
                  , wNickName               = ''
                  , wSex                    = @wSex
                  , wBirthDate              = @wBirthDate
                  , wAddress                = ''
                  , wTel                    = @wTel
                  , wTelSMS                 = ''
                  , wTelSMS_Roll            = ''
                  , wIDType                 = @wIDType
                  , wOthersIDType           = @wOthersIDType
                  , wIDNo                   = @wIDNo
                  , wIDExpireDate           = @wIDExpireDate
                  , wNationality            = @wNationality
                  , wProvince               = @wProvince
                  , wLang1                  = @wLang1
                  , wLang2                  = @wLang2
                  , wEmail                  = @wEmail
                  , wRemark                 = @wRemark
                  , wGroupRemark            = @wGroupRemark
                  , wWebPassword            = @wWebPassword
                  , wAgentLevel             = @wAgentLevel
                  , wUpLvlAgentCodeIn       = @wAgentCodeIn
                  , wIntroducerCodeIn       = @wIntroducerCodeIn
                  , wIntroducerCodeIn2      = @wIntroducerCodeIn2
                  , wIntroducerRemark       = @wIntroducerRemark
                  , wAllLevelAgentCodeIn    = @wAllLevelAgentCodeIn
                  , wMemberCardNo           = @wMemberCardNo
                  , wAuComm                 = @wAuComm
                  , wAuStore                = @wAuStore
                  , wAuIOU                  = @wAuIOU
                  , wAuRoom                 = @wAuRoom
                  , wAuTicket               = @wAuTicket
                  , wAuExp                  = @wAuExp
                  , wAuStoreBook            = @wAuStoreBook
                  , wAuShopping             = @wAuShopping
                  , wAuOther                = @wAuOther
                  , wAuOtherRemark          = @wAuOtherRemark
                  , wRelateAgentCodeIn      = @wRelateAgentCodeIn
                  , wAccountType            = @wAccountType
                  , wAccountType1           = @wAccountType1
                  , wCreateDate             = ISNULL( @wCreateDate, @wUpdDt )
                  , wTerminateDate          = @wTerminateDate
                  , wLineGrp                = @wLineGrp
                  , wStatus                 = @wStatus
                  , wCurAgentCodeIn         = @wCurAgentCodeIn
                  , wCurAgentCode           = @wCurAgentCode
                  , wType                   = 'AUTH'
                  , wUpdBy                  = @wUpdBy
                  , wUpdDt                  = @wUpdDt
                  , wTelSMS_IOU             = ''
                  , wStoreLock              = @wStoreLock
                  , wStoreNegative          = @wStoreNegative
                  , wSort1                  = @wSort1
                  , wSort2                  = @wSort2
                  , wSort3                  = @wSort3
                  , wShareJoinDate          = @wShareJoinDate
                  , wIsShareGrp             = @wIsShareGrp
                  , wShareLevel             = @wShareLevel
                  , wIOUContractNo          = @wIOUContractNo
                  , wLvl2CreditContractNo   = @wLvl2CreditContractNo
                  , wStoreAmt               = @wStoreAmt
                  , wStoreNoInt             = @wStoreNoInt
                  , wTelSMS_Exp             = ''
                  , wSmsSingleRoom          = @wSmsSingleRoom
                  , wTelOther               = @wTelOther
                  , wIntroducerStaff        = @wIntroducerStaff
                  , wCity                   = @wCity
                  , wAuthBy                 = NULL
                  , wAuthIdentity           = 'OWNER'
                  , wGroupNo                = @wGroupNo
                  , wAgentNo                = @wAgentNo
                  , wAgentCode_Src          = @wAgentCode_Src
                  , wAgentCode_Old          = @wAgentCode_Old
                  , wShareGrp               = @wShareGrp
                  , wAgentCode_Display      = @wAgentCode_Display
                  , wAcctType               = NULL
                  , wAppliedBy              = NULL
                  , wTitle                  = @wTitle
                  , wTitleOther             = @wTitleOther
                  , wLastName               = @wLastName
                  , wFirstName              = @wFirstName
                  , wPinyin                 = @wPinyin
                  , wPhoneOthers            = @wPhoneOthers
                  , wPhoneSameAsSms         = @wPhoneSameAsSms
                  , wSmsTested              = NULL
                  , wWeibo                  = @wWeibo
                  , wWeChat                 = @wWeChat
                  , wQQ                     = @wQQ
                  , wFacebook               = @wFacebook
                  , wSMS_Remark             = @wSMS_Remark
                  , wWhatsapp               = @wWhatsapp
                  , wLine                   = @wLine
                  , wOtherSocialMedia       = @wOtherSocialMedia
                  , wPostalCode             = NULL
                  , wCounty                 = NULL
                  , wStaffReferral          = @wStaffReferral
                  , wSpokenLang             = @wSpokenLang
                  , wSpokenOther            = @wSpokenOther
                  , wWrittenLang            = NULL
                  , wContactMethod          = NULL
                  , wHasNameCard            = @wHasNameCard
                  , wCrtby                  = @wCrtby
                  , wApprovedby             = @wApprovedby
                  , wCountry                = NULL
                  , wPassptExpiry           = @wPassptExpiry
                  , wDtCrt                  = @wDtCrt
                  , wDtApproved             = @wDtApproved
                  , wCanBeElite             = @wCanBeElite
                  , wIsInterestedInGoft     = @wIsInterestedInGoft
                  , wIsBindingMobileSunApps = NULL
                  , wIsNameCardProvided     = NULL
                  , wOverseasVIPExp         = @wOverseasVIPExp
                  , wOverseasVIPExpDtl      = @wOverseasVIPExpDtl
                  , wRelation               = @wRelation
                  , wRelativeName           = @wRelativeName
                  , wRelativeDepartment     = @wRelativeDepartment
                  , wAgentType              = @wAgentType
                  , wLevelType              = @wLevelType
                  , wHoldStoreCashChip      = @wHoldStoreCashChip
                  , wStoreNegativeAmt       = @wStoreNegativeAmt
                  , wIVRPwd                 = @wIVRPwd
                  , wOccupation             = NULL
                  , wPost                   = NULL
                  , wAssetsReport           = NULL
                  , wOverseasTimes          = @wOverseasTimes
                  , wOverseasArea           = @wOverseasArea
                  , wOverseasFrequency      = @wOverseasFrequency
                  , wOtherCageCredit        = @wOtherCageCredit
                  , wOtherCage              = @wOtherCage
                  , wOtherCageType          = @wOtherCageType
                  , wAgentCreateAmt         = NULL
                  , wPercentAgent           = @wPercentAgent
                  , wPercentPlayer          = @wPercentPlayer
                  , wIsDirectCreditAcc      = NULL
                  , wNoIVR                  = @wNoIVR
                  , wImportRid              = @wImportRid
                  , wFormNumber             = @wFormNumber
                  , wExpTerminate           = @wExpTerminate
                  , wExpAutoTransfer        = @wExpAutoTransfer
                  , wEliteMember            = @wEliteMember
                  , wViewGrp                = @wViewGrp
                  , wTelebetCurrCode        = NULL
                  , wIsSysTelbPw            = @wIsSysTelbPw
                  , wTelbCashType           = @wTelbCashType
                  , wLineGrp_CompCName      = @wLineGrp_CompCName
                  , wGroupID                = @wGroupID;

                ------------------------------------------------------------------------------------------------

                DECLARE @dAuthExtDataXml XML;

                SET @dAuthExtDataXml =
                    (
                        SELECT
                            @Auth_AgentCodeIn  AS wAgentCodeIn
                          , @wBindingSunAppTel AS wBindingSunAppTel
                          , @wUpdBy            AS wUpdBy
                          , @wUpdDt            AS wUpdDt
                        FOR XML RAW( 'Record' ), ROOT( 'DataSet' )
                    );

                EXEC [spa].[SetAgentExt]
                    @dAuthExtDataXml
                  , 'I'
                  , @pRowCompNo
                  , 'N'
                  , ''
                  , NULL
                  , @pRtnCode
                  , @pErrMessage;

                IF (@pRtnCode != 0)
                    BEGIN
                        RAISERROR( @pErrMessage, 11, 1 );
                    END;

                /* Move to sp [spa].[SynRecToOtherParties] 
		------------------------------------------------------------------------------------------------
		declare @zSyncUOUrl nvarchar(3000)
		declare @zSyncRefRowID bigint
		declare @zErrCode int
		declare @zErrMsg  nvarchar(200)
		declare	@zApiName				AS varchar(50) = 'UOAppAgent',
				@zDataXml				AS xml,								
				@zDataStr				AS nvarchar(max) = ''

		--set @zSyncUOUrl = N'http://10.200.63.11/account.php?r=CustomerData/CustomerInformation'
		SET @zSyncUOUrl = ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_UOAPP_URL'), '') + 'CustomerData/CustomerInformation';
		set @zErrCode =0
		set @zErrMsg =''
		SET @zSyncRefRowID = @Auth_RowID

		-- Sync To UOApp
		SET @zDataXml = (Select 
							m.wAgentCodeIn as acsid,
							m.wType as AgentType,
							m.wAgentCode as AgentCode,
							'' AS CardNo,
							m.wCName as AgentCName,
							m.wEName AS AgentEName,
							convert(varchar(1), m.wSex) AS Sex,
							m.wNationality AS Nationality,
							'' AS AccountTypeName,
							CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END AS BirthDate,
							'' AS Tel,
							m.wIDNo AS IdCardNo,
							m.wIDType AS IdCardType,
							'I' AS ActionType,
							CASE WHEN m.wStatus = 'A' THEN 'A' ELSE 'D' END AS Status
							FROM 
							dbo.mAgent m
							where 
							m.RowID=@zSyncRefRowID  AND ISNULL(m.wAuthIdentity,'') <> 'MDBOSS'
							FOR XML PATH ('agent')
						)
		SET @zDataStr= dbo.fn_XmlToJson(@zDataXml)
		EXEC [spa].[WriteApiLog] 
						@pCompNo = @wCompNo,
						@pApiName = @zApiName,
						@pQueryStr = @zSyncUOUrl,
						@pPostData = @zDataStr,
						@pTranType = 'O',
						@pSrc = 'RollsMary',
						@pResponse = '',
						@pFailCnt = 0,
						@pReferRID = @zSyncRefRowID,
						@pStatus = 'O',
						@pActionDt = NULL,
						@pType = '',
						@pRtnCode = @zErrCode OUTPUT,
						@pErrMsg = @zErrMsg OUTPUT							
		
		-------------
		-- Boss Tel
		;WITH cteLineGrpOutside AS (
		SELECT 
    		wLineGrp
		FROM
    		mCompanyLineGrp clg
		WHERE
    		clg.wExpireYearMth = '' and wLineGrp != ''
		GROUP BY
    		wLIneGrp
		), cteBossAndOwnerTel AS (
			SELECT
    			a.wAgentCodeIn,
    			wBossTel = isnull((
    				SELECT STUFF((
					SELECT ',' + ISNULL(wTel, '')
    				FROM dbo.mAgent WITH(NOLOCK)
        			WHERE wType = 'AUTH' AND wAuthIdentity IN ('BOSS','OWNER') AND wStatus='A' AND wAgentCode=a.wAgentCode
					FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
				),'')
			FROM 
				dbo.mAgent a WITH (NOLOCK)
			LEFT JOIN
    			cteLineGrpOutside lgo ON a.wLineGrp = lgo.wLineGrp
			WHERE 
				(a.wType = 'AGENT') AND (a.wAgentLevel >= 2) AND (a.wIsShareGrp != 'Y')
			AND
    			lgo.wLineGrp IS NULL
		) ,cteView 
		AS(
			SELECT  
					a.RowID, a.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Old, a.wCName, a.wEName, a.wSex, a.wNationality, 
					a.wBirthDate, a.wIDType, a.wIDNo, a.wStatus, a.wType, a.wUpdDt, a.wTel, ac.wCardNo, ct.wCapitalAmt,
					a.wAccountType,
					ISNULL(mLookUp.wTitle, N'') as wAccountTypeName,
					a.wLineGrp, wViewGrp = ISNULL(a.wViewGrp, ''),
					isnull(aBoss.wBossTel,'') as wBossTel
			FROM    dbo.mAgent AS a LEFT OUTER JOIN
					dbo.eCreditTran AS ct ON ct.wStatus = 'O' AND ct.wCapitalAmt > 0 AND 
					ct.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
					dbo.mAgentCard AS ac ON a.wAgentCodeIn = ac.wAgentCodeIn AND ac.wStatus = 'A' AND ac.wType = 30
			LEFT JOIN
				cteBossAndOwnerTel aBoss ON a.wAgentCodeIn = aBoss.wAgentCodeIn
			LEFT JOIN
				mLookUp on mLookUp.wCode = a.wAccountType
			WHERE          (a.wType IN ('AGENT', 'AUTH')) AND (a.wAgentLevel >= 2) AND (a.wIsShareGrp <> 'Y') AND mLookUp.wType = 'AGENT_ACCT_TYPE'
		)
   		SELECT TOP 1 RowID, wAgentCodeIn, wAgentCode, wAgentCode_Old, wCName, wEName, wSex, wNationality, wBirthDate, wIDType, wIDNo, wStatus, wType, wUpdDt, wTel, wCardNo, wCapitalAmt
			,wAccountType, wAccountTypeName, wLineGrp, wViewGrp, wBossTel
		INTO #uoApp_Agent
		FROM cteView 
		WHERE 
			(wAgentCode = @wAgentCode AND wStatus = 'A' AND wType = 'AGENT') 
		ORDER BY wAgentCode;

		IF (SELECT COUNT(*) FROM #uoApp_Agent) > 0 BEGIN
			SET @zDataStr = ''

			-- Sync To UOApp
			SET @zDataXml = (Select 
								m.wAgentCodeIn as acsid,
								m.wType as AgentType,
								m.wAgentCode as AgentCode,
								m.wCardNo AS CardNo,
								m.wCName as AgentCName,
								m.wEName AS AgentEName,
								convert(varchar(1), m.wSex) AS Sex,
								m.wNationality AS Nationality,
								m.wAccountTypeName AS AccountTypeName,
								CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END AS BirthDate,
								CASE WHEN m.wLineGrp IN ('V', 'U', 'Q') OR m.wViewGrp IN ('JO') THEN '' ELSE m.wBossTel END AS Tel,
								m.wIDNo AS IdCardNo,
								m.wIDType AS IdCardType,
								'U' AS ActionType,
								CASE WHEN m.wStatus = 'A' THEN 'A' ELSE 'D' END AS Status,
								CASE WHEN m.wCapitalAmt > 0 THEN 'Y' ELSE 'N' END AS IsShareHolder
								FROM 
								#uoApp_Agent m
								FOR XML PATH ('agent')
							)
			SET @zDataStr= dbo.fn_XmlToJson(@zDataXml)
			EXEC [spa].[WriteApiLog] 
							@pCompNo = @wCompNo,
							@pApiName = @zApiName,
							@pQueryStr = @zSyncUOUrl,
							@pPostData = @zDataStr,
							@pTranType = 'O',
							@pSrc = 'RollsMary',
							@pResponse = '',
							@pFailCnt = 0,
							@pReferRID = @zSyncRefRowID,
							@pStatus = 'O',
							@pActionDt = NULL,
							@pType = '',
							@pRtnCode = @zErrCode OUTPUT,
							@pErrMsg = @zErrMsg OUTPUT
		
        END

		--Sync to SUNAPP Setting-------------------------------------------------------
		declare @zSyncSUNUrl nvarchar(3000),
				@zApiName_SUN			AS varchar(50) = 'SUNAppAgent',
				@zDataXml_SUN			AS XML,
				@zDataStr_SUN			AS nvarchar(max) = '',
				@zErrCode_SUN			AS INT,
				@zErrMsg_SUN			AS NVARCHAR(200)

		SET @zSyncSUNUrl = ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SUNAPP_URL'), '');
		-------------------------------------------------------------------------------

		--Sync to SUNAPP--------------------------------------------------------------------------------------------------------------

		--;WITH cteTel AS (
		--	SELECT eust.wDialCode,eust.wTel
		--	FROM dbo.eUsrSMSTel eust 
		--	WHERE eust.wAgentCodeIn = @RowID
		--	AND eust.wType = 'TEL_GRP_TEL'
		--)

		--SELECT * INTO #tmpTelLst FROM cteTel

		--Sync Holder------------------------------------------------------------	

		SET @zDataXml_SUN = (SELECT 
							'create' AS [action],
							m.wAgentCodeIn as acsid,
							m.wType as agent_type,
							m.wAgentCodeIn as agent_code_in,
							m.wAgentCode_Old as old_agent_code,
							m.wAgentCode as agent_code,
							m.wCName as agent_cn_name,
							m.wEName AS agent_en_name,
							convert(varchar(1), m.wSex) AS sex,
							ISNULL(mlu.wTitle,'') AS account_type_name,
							m.wNationality AS nationality,
							CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END AS birth_date,
							m.wIDNo AS id_card_no,
							m.wIDType AS id_card_type,
							'I' AS action_type,
							--(SELECT  t.wDialCode + ',' 
							--	FROM 
							--		(SELECT e.wDialCode FROM #tmpTelLst e) AS t FOR XML PATH('') 
							--) AS  wDialCode,
							--(SELECT  t.wTel  + ',' 
							--	FROM 
							--		(SELECT e.wTel FROM #tmpTelLst e) AS t FOR XML PATH('')
							--) AS  wTel,
							'' AS tel_code,
							'' AS tel,
							[dbo].[fnCountryCodeToLangCode](m.wWrittenLang) AS SMS_Language,
							m.wStatus AS status
							FROM 
							dbo.mAgent m
							INNER JOIN dbo.mLookUp mlu
							ON mlu.wType = 'AGENT_ACCT_TYPE'
							AND mlu.wCode = m.wAccountType
							where 
							m.RowID=@Auth_RowID  FOR XML PATH ('agent')
						)
		SET @zDataStr_SUN = dbo.fn_XmlToJson(@zDataXml_SUN)

		EXEC [spa].[WriteApiLog] 
						@pCompNo = @wCompNo,
						@pApiName = @zApiName_SUN,
						@pQueryStr = @zSyncSUNUrl,
						@pPostData = @zDataStr_SUN,
						@pTranType = 'O',
						@pSrc = 'RollsMary',
						@pResponse = '',
						@pFailCnt = 0,
						@pReferRID = @Auth_RowID,
						@pStatus = 'O',
						@pActionDt = NULL,
						@pType = '',
						@pRtnCode = @zErrCode_SUN OUTPUT,
						@pErrMsg = @zErrMsg_SUN OUTPUT

		--END Sync to SUNAPP--------------------------------------------------------------------------------------------------------------


		-- Insert mAgent to Smartsoft Push API
		SET @zDataXml = NULL
		SET @zDataStr = NULL
		SELECT @zDataXml=
			(SELECT @pRowCompNo		AS pCompMainNo,
					'mAgent'		AS pTableName,
					@zSyncRefRowID	AS pRowId,
					'I'				AS pActionType,
					@wLineGrp		AS pAgentLineGrp,
					'DEFAULT'		AS pSyncType,
					0				AS pIsPostNow
			FOR XML RAW('Record'), ROOT('DataSet'))
		
		IF ISNULL(@wAuthIdentity,'') <> 'MDBOSS' BEGIN
			EXEC [spa].[SetQueProcs] 'SYOTHGRP', @zDataXml,@zErrCode OUTPUT, @zErrMsg OUTPUT
		END
		*/
                ------------------------------------------------------------------------------------------------

                DECLARE
                    @SMSTelRowID_Auth BIGINT = '10000000010000'
                  , @sSMSTelCount     INT    = 0;

                SELECT
                    @sSMSTelCount = COUNT( * )
                FROM
                    #sDataSet_SetUsrSMSTel_Tmp sdssustt
                WHERE
                    sdssustt.wSMSGrp IN
                        (
                            'TEL_GRP_TEL', 'TEL_GRP_OTHERS'
                        );

                EXEC spa.GetRowID_Mut
                    @pCompNo = @wCompNo                     -- int
                  , @pTableName = 'eUsrSMSTel'              -- varchar(50)
                  , @pRecNum = @sSMSTelCount                -- bigint
                  , @pReturnRID = @SMSTelRowID_Auth OUTPUT; -- bigint
                SET @SMSTelRowID_Auth = @SMSTelRowID_Auth - @sSMSTelCount;


                INSERT INTO
                    dbo.eUsrSMSTel
                (
                    RowID
                  , wAgentCodeIn
                  , wCustomerRid
                  , wType
                  , wUserLineGrp
                  , wDialCode
                  , wTel
                  , wSMSGrp
                  , wManageLvlAgentCodeIn
                  , wSeq
                  , wCountryCode
                  , wSunBinding
                  , wUpdBy
                  , wUpdDt
                  , wStatus
                )
                SELECT
                    @SMSTelRowID_Auth + ROW_NUMBER() OVER (ORDER BY RowID)
                  , @Auth_AgentCodeIn AS wAgentCodeIn
                  , sdssustt.wCustomerRid
                  , 'AUTH'            AS wType
                  , sdssustt.wUserLineGrp
                  , sdssustt.wDialCode
                  , sdssustt.wTel
                  , sdssustt.wSMSGrp
                  , NULL              AS wManageLvlAgentCodeIn
                  , sdssustt.wSeq
                  , sdssustt.wCountryCode
                  , sdssustt.wSunBinding
                  , @wUpdBy           AS wUpdBy
                  , @wUpdDt           AS wUpdDt
                  , 'A'               AS wStatus
                FROM
                    #sDataSet_SetUsrSMSTel_Tmp sdssustt
                WHERE
                    sdssustt.wSMSGrp IN
                        (
                            'TEL_GRP_TEL', 'TEL_GRP_OTHERS'
                        );

            END;

        --Tran Log
        DECLARE @sAgentLogNewXml XML;
        SELECT
            @sAgentLogNewXml =
            (
                SELECT
                    a.*
                  , @pLogDetail AS LogDetail
                FROM
                    [dbo].[mAgent] AS a
                WHERE
                    RowID = @RowID
                FOR XML RAW( 'Record' ), ROOT( 'DataSet' )
            );

        EXEC [spa].[ProcessTranLog]
            'mAgent'
          , @RowID
          , 'I'
          , @sAgentLogNewXml
          , NULL
          , @pRtnCode OUTPUT
          , @pErrMessage OUTPUT;

        IF @wType = 'agent'
            BEGIN
                -- check if reserved rows is enough for adding mAgentLevel records 
                SET @vAgentLevelRowTot = 1 +
                                             (
                                                 SELECT
                                                     COUNT( * )
                                                 FROM
                                                     mAgentLevel
                                                 WHERE
                                                     wAgentCodeIn = @wUpLvlAgentCodeIn
                                                     AND wExpireYearMth = ''
                                             );
                IF @vAgentLevelRowTot > @vAgentLevelRowReserved
                    BEGIN
                        EXEC spa.GetRowID_MutV2
                            @pRowCompNo
                          , 'mAgentLevel'
                          , @vAgentLevelRowTot
                          , @vAgentLevelRowID OUTPUT;
                        SET @vAgentLevelRowID -= @vAgentLevelRowTot - 1;
                    END;
                -- add records to mAgentLevel for Upper Level
                INSERT INTO
                    mAgentLevel
                (
                    RowID
                  , wAgentCodeIn
                  , wAgentLevel
                  , wLvlAgentCodeIn
                  , wEffectYearMth
                  , wExpireYearMth
                  , wType
                  , wIsShareGrp
                  , wShareLevel
                  , wGroupHasCapital
                )
                SELECT
                    ROW_NUMBER() OVER (ORDER BY wAgentLevel) + @vAgentLevelRowID - 1
                  , @wAgentCodeIn
                  , wAgentLevel
                  , wLvlAgentCodeIn
                  , @vCurrYearMth
                  , N''
                  , N'AGENT'
                  , wIsShareGrp
                  , wShareLevel
                  , wGroupHasCapital
                FROM
                    mAgentLevel
                WHERE
                    wAgentCodeIn = @wUpLvlAgentCodeIn
                    AND wExpireYearMth = '';

                DECLARE @sGroupHasCapital BIT = 0;

                SELECT
                    @sGroupHasCapital = wGroupHasCapital
                FROM
                    mAgentLevel
                WHERE
                    wAgentCodeIn = @wUpLvlAgentCodeIn
                    AND wAgentCodeIn = wLvlAgentCodeIn
                    AND wExpireYearMth = '';
                -- add record to mAgentLevel for Current Level
                INSERT INTO
                    mAgentLevel
                (
                    RowID
                  , wAgentCodeIn
                  , wAgentLevel
                  , wLvlAgentCodeIn
                  , wEffectYearMth
                  , wExpireYearMth
                  , wType
                  , wIsShareGrp
                  , wShareLevel
                  , wGroupHasCapital
                )
                VALUES
                (
                    @vAgentLevelRowID + @vAgentLevelRowReserved - 1
                  , @wAgentCodeIn
                  , CAST(@wAgentLevel AS INT)
                  , @wAgentCodeIn
                  , @vCurrYearMth
                  , N''
                  , N'AGENT'
                  , @wIsShareGrp
                  , @wShareLevel
                  , @sGroupHasCapital
                );


                -- 2017-07-20 #1 Nick: Skip insert record to Settlement Item Set, change to insert after Rolling
                -- add record to Settlement Item Set 
                -- (no need to create commission setting if agent level is 1 or is share group)
                --SET @vPeriodCodeIn = CAST(@wCompNo AS VARCHAR(2)) + '_' + @vCurrYearMth + '_00'
                -- IF (@wAgentLevel != 1 AND @wIsShareGrp != 'Y')
                -- BEGIN
                ---- Change to pass @vCurrYearMth, no more @vPeriodCodeIn, PeriodCodeIn Format Change
                --EXEC spa.SettleItemSetCreate @pRtnCode OUTPUT, @pErrMessage, @pRowCompNo, @vCurrYearMth, @wAgentCodeIn, @wUpdBy, @wUpdDt
                -- END
                --select @wAgentCode, @wAgentLevel, @wIsShareGrp, @pRowCompNo, @vPeriodCodeIn, @wAgentCodeIn, @wUpdBy, @wUpdDt	

                -- add record to Settlement Item Level
                -- check if reserved rows is enough for adding eSettleItemSetLevel records		
                IF @vAgentLevelRowTot > @vAgentLevelRowReserved
                    BEGIN
                        EXEC spa.GetRowID_MutV2
                            @pRowCompNo
                          , 'eSettleItemSetLevel'
                          , @vAgentLevelRowTot
                          , @vSettleSetLevelRowID OUTPUT;
                        SET @vSettleSetLevelRowID -= @vAgentLevelRowTot - 1;
                    END;
                INSERT INTO
                    eSettleItemSetLevel
                (
                    RowID
                  , wAgentCodeIn
                  , wLvlAgentCodeIn
                  , wAgentLevel
                  , wEffectYearMth
                  , wExpireYearMth
                  , wType
                  , wIsShareGrp
                  , wShareLevel
                )
                SELECT
                    ROW_NUMBER() OVER (ORDER BY wAgentLevel) + @vSettleSetLevelRowID - 1
                  , wAgentCodeIn
                  , wLvlAgentCodeIn
                  , wAgentLevel
                  , @vCurrYearMth
                  , N''
                  , wType
                  , wIsShareGrp
                  , wShareLevel
                FROM
                    mAgentLevel
                WHERE
                    wAgentCodeIn = @wAgentCodeIn
                    AND wLvlAgentCodeIn <> ''
                ORDER BY
                    wAgentLevel;


                -- UPDATE AgentLevel Staging table
                DECLARE @sAgentLevelRtnMsg VARCHAR(200);
                EXEC spaUpdLevListSummary @wAgentCodeIn, @sAgentLevelRtnMsg;


            END;

        --SELECT * FROM #sDataSet_SetUsrSMSTel_Tmp
        --SELECT * FROM #sDataSet_SetUsrSMSGroupSet_Tmp

        IF
            (
                SELECT COUNT( 1 )FROM #sDataSet_SetUsrSMSTel_Tmp
            ) > 0
            BEGIN
                --UPDATE AgentCodeIn First
                UPDATE
                    #sDataSet_SetUsrSMSTel_Tmp
                SET
                    wAgentCodeIn = @wAgentCodeIn;
                SET @pUsrSMSTel =
                    (
                        SELECT
                            *
                        FROM
                            #sDataSet_SetUsrSMSTel_Tmp
                        FOR XML RAW( 'Record' ), ROOT( 'DataSet' )
                    );

                -- Update eUsrSMSTel             
                EXEC spa.SetUsrSMSTel
                    @pUsrSMSTel
                  , @pRowCompNo
                  , NULL
                  , @pRtnCode OUTPUT
                  , @pErrMessage OUTPUT
                  , 'N';

                IF @pRtnCode <> 0
                    BEGIN
                        RAISERROR( @pErrMessage, 16, 1 );
                    END;
            END;

        IF
            (
                SELECT COUNT( 1 )FROM #sDataSet_SetUsrSMSGroupSet_Tmp
            ) > 0
            BEGIN
                --UPDATE AgentCodeIn First
                UPDATE
                    #sDataSet_SetUsrSMSGroupSet_Tmp
                SET
                    wAgentCodeIn = @wAgentCodeIn;
                SET @pUsrSMSGroupSet =
                    (
                        SELECT
                            *
                        FROM
                            #sDataSet_SetUsrSMSGroupSet_Tmp
                        FOR XML RAW( 'Record' ), ROOT( 'DataSet' )
                    );

                -- Update eUsrSMSGroupSet             
                EXEC spa.SetUsrSMSGroupSet
                    @pUsrSMSGroupSet
                  , @pRowCompNo
                  , NULL
                  , @pRtnCode OUTPUT
                  , @pErrMessage OUTPUT
                  , 'N';

                IF @pRtnCode <> 0
                    BEGIN
                        RAISERROR( @pErrMessage, 16, 1 );
                    END;


                --2019-07-12 同步推廣信息設定到app個人化設定
                IF (SUNERP.[dbo].[fnGetAgentIsShare]( @wAgentCodeIn, 'Y' ) = 'Y')
                   OR (SUNERP.[dbo].[fnGetAgentIsShare]( @wAgentCodeIn, 'N' ) = 'Y')
                    BEGIN
                        ;WITH
                             cteDownSet
                         AS
                             (
                                 SELECT
                                     ISNULL( ap.RowID, 0 )                            AS RowID
                                   , ma.wAgentCodeIn                                  AS AgentCodeIn
                                   , IIF(ISNULL( ap.IsDefaultSetting, 'Y' ) = 'Y'
                                       , ISNULL( aplvl.IsReceivePromoSMS, 'N' )
                                       , ISNULL( ap.IsReceivePromoSMS, 'N' ))         AS IsReceivePromoSMS
                                   , ISNULL( ap.IsDefaultSetting, 'Y' )               AS IsDefaultSetting
                                   , ISNULL( ap.IsBeforeMarkerNotify, 'N' )           AS IsBeforeMarkerNotify
                                   , ISNULL( ap.IsHoldCredit, 'N' )                   AS IsHoldCredit
                                   , IIF(ISNULL( ap.IsDefaultSetting, 'Y' ) = 'Y'
                                         , ISNULL( aplvl.MarkerReturnDay, 0 )
                                         , ISNULL( ap.MarkerReturnDay, 0 ))           AS MarkerReturnDay
                                   , IIF(ISNULL( ap.IsDefaultSetting, 'Y' ) = 'Y'
                                       , ISNULL( aplvl.IsMappingAssistantContact, 'N' )
                                       , ISNULL( ap.IsMappingAssistantContact, 'N' )) AS IsMappingAssistantContact
                                   , ISNULL( ap.IsChipIOrCashNotify, 'N' )            AS IsChipIOrCashNotify
                                   , IIF(ISNULL( ap.IsDefaultSetting, 'Y' ) = 'Y'
                                       , ISNULL( aplvl.IsReceiveCashCheckInSMS, 'N' )
                                       , ISNULL( ap.IsReceiveCashCheckInSMS, 'N' ))   AS IsReceiveCashCheckInSMS
                                 FROM
                                     RollsMary.dbo.mAgent                    ma WITH (NOLOCK)
                                     LEFT JOIN
                                         SUNERP.dbo.AgentProfileConditionSet ap WITH (NOLOCK)
                                             ON
                                         ap.AgentCodeIn = ma.wAgentCodeIn
                                         AND ap.RecStatus = 'A'
                                         AND ap.ProfileTranType = 'I'
                                     LEFT JOIN
                                         SUNERP.dbo.AgentProfileConditionSet aplvl WITH (NOLOCK)
                                             ON
                                         aplvl.AgentCodeIn = ma.wUpLvlAgentCodeIn
                                         AND aplvl.RecStatus = 'A'
                                         AND aplvl.ProfileTranType = 'D'
                                 WHERE
                                     ma.wAgentCodeIn = @wAgentCodeIn
                             )
                           ,
                             cteSMSGroupSet
                         AS
                             (
                                 SELECT
                                     wAgentCodeIn = @wAgentCodeIn
                                   , wStatus      = MAX(   CASE
                                                               WHEN ISNULL( us1.wStatus, 'T' ) = 'T'
                                                                    AND ISNULL( us2.wStatus, 'T' ) = 'T' THEN
                                                                   'T'
                                                               ELSE
                                                                   'A'
                                                           END
                                                       )
                                 FROM
                                     (SELECT wAgentCodeIn = @wAgentCodeIn) ma
                                     LEFT JOIN
                                         [RollsMary].dbo.eUsrSMSGroupSet   us1
                                             ON
                                         ma.wAgentCodeIn = us1.wAgentCodeIn
                                         AND us1.wSMSGrp = 'SMS_GRP_PROMO'
                                         AND us1.wOutputType = 'APP_UO'
                                     LEFT JOIN
                                         [RollsMary].dbo.eUsrSMSGroupSet   us2
                                             ON
                                         ma.wAgentCodeIn = us2.wAgentCodeIn
                                         AND us2.wSMSGrp = 'SMS_GRP_PROMO'
                                         AND us2.wOutputType = 'SMS_UO'
                             )
                        SELECT
                            ds.RowID
                          , ds.AgentCodeIn
                          , ProfileTranType   = 'I'
                          , IsDefaultSetting  = 'N'
                          , ds.IsBeforeMarkerNotify
                          , ds.IsHoldCredit
                          , ds.MarkerReturnDay
                          , ds.IsMappingAssistantContact
                          , ds.IsChipIOrCashNotify
                          , ds.IsReceiveCashCheckInSMS
                          , IsReceivePromoSMS = (CASE
                                                     WHEN us.wStatus = 'A' THEN
                                                         'Y'
                                                     ELSE
                                                         'N'
                                                 END
                                                )
                          , RecStatus         = 'A'
                          , UpdBy             = @wUpdBy
                          , RecordState       = CASE
                                                    WHEN ds.RowID = 0 THEN
                                                        'I'
                                                    ELSE
                                                        'U'
                                                END
                        INTO
                            #SetAgentUpdate_AgentProfileConditionSetTemp
                        FROM
                            cteDownSet         ds
                            INNER JOIN
                                cteSMSGroupSet us
                                    ON
                                ds.AgentCodeIn = us.wAgentCodeIn
                        WHERE
                            ds.IsReceivePromoSMS <> (CASE
                                                         WHEN us.wStatus = 'A' THEN
                                                             'Y'
                                                         ELSE
                                                             'N'
                                                     END
                                                    );

                        IF EXISTS (SELECT 1 FROM #SetAgentUpdate_AgentProfileConditionSetTemp)
                            BEGIN
                                DECLARE
                                    @sProcessJson NVARCHAR(MAX)
                                  , @sBaseJson    NVARCHAR(MAX)
                                    = N'{
											"TestMode": "0",
											"NonceToken": "",
											"LastUpdDT": ""
											}';
                                SELECT
                                    @sProcessJson =
                                    (
                                        SELECT
                                            *
                                          , CreditAction = 'SYNC'
                                        FROM
                                            #SetAgentUpdate_AgentProfileConditionSetTemp
                                        FOR JSON PATH
                                    );

                                EXEC SUNERP.[spa].[SetProcessAgentProfileConditionSet]
                                    @sBaseJson
                                  , @sProcessJson
                                  , 0
                                  , 'N'
                                  , @pRtnCode OUTPUT
                                  , @pErrMessage OUTPUT;

                                IF @pRtnCode <> 0
                                    BEGIN
                                        RAISERROR( @pErrMessage, 16, 1 );
                                    END;
                            END;
                    END;
            END;

        --PersonProfile & Relation
        --SELECT 'SetCreatePersonRelation', @wAgentCodeIn, @pRowCompNo
        EXEC SUNERP.spa.SetCreatePersonRelation
            @pRefTable = 'mAgent'           -- varchar(20)
          , @pRefRid = @wAgentCodeIn        -- bigint
          , @pMainCompNo = @pRowCompNo      -- int
          , @pErrCode = @pRtnCode OUTPUT    -- int
          , @pErrMsg = @pErrMessage OUTPUT; -- nvarchar(200)

        --SELECT '1696', @pRtnCode, @pErrMessage



        ---Poker(R#62459, APP新會員註冊)
        /*
	IF @wType = 'AGENT'
	BEGIN

		DECLARE 	@sPokerAgent XML;

		--DECLARE @vRtnPokerAgentRID TABLE (
		--	RowID BIGINT
		--)

		DECLARE @vDataSet_SetPokerAgent  TABLE
		(
			RowNum      BIGINT,
			[RowID]     BIGINT,
			[AgentCodeIn] [varchar] (14),
			[PokerNickName] [nvarchar] (50),
			[IsActivatePoker] [char] (1),
			IsInsurePoker [char] (1)  ,
			IsPokerMNotic [char] (1)  ,
			[ExcludePokerComm] [char] (1),
			[PokerShowWinPercent] [char] (1),
			[ProfilePic] [varchar] (50) ,
			[PreferLang] [varchar] (50),
			[ChatID] [varchar] (64),
			[ChatPW] [varchar] (50),
			[ChatToken] [varchar] (255),
			[ChatAuth] [varchar] (255),
			[IsActivateAgent] [char] (1)  ,
			[UserId] [varchar] (64),
			[Password] [varchar] (50),
			[Tel] [nvarchar] (50),
			[PassportName] [nvarchar] (50),
			[PassportId] [varchar] (64),
			[BirthDate] DATE,
			[UpdBy] [BIGINT],
			[UpdDT] datetime2(7),
			RecordState VARCHAR(1)
		);

		;WITH cteCheckTempPokerAgent AS(
			SELECT TOP 1 pa.RowID 
			FROM SUNERP.dbo.PokerAgent pa
			INNER JOIN dbo.eUsrSMSTel eust 
			ON eust.wAgentCodeIn = @wAgentCodeIn AND pa.Tel = (eust.wDialCode + '-' + eust.wTel) AND eust.wSMSGrp = 'TEL_GRP_TEL'
			WHERE pa.AgentCodeIn = '' AND eust.wStatus <> 'T'
		),cteUpdatePokerAgent AS (
			SELECT pa.RowID,
				@wAgentCodeIn AS AgentCodeIn,
				pa.PokerNickName,
				pa.IsActivatePoker,
				pa.IsInsurePoker,
				pa.IsPokerMNotic,
				pa.ExcludePokerComm,
				pa.PokerShowWinPercent,
				pa.ProfilePic,
				pa.PreferLang,
				pa.ChatID,
				pa.ChatPW,
				pa.ChatToken,
				pa.ChatAuth,
				'Y' AS IsActivateAgent,
				pa.UserId,
				pa.[Password],
				pa.Tel,
				pa.PassportName,
				pa.PassportId,
				pa.BirthDate,
				@wUpdBy AS UpdBy,
				@wUpdDt AS UpdDT,
				'U' AS RecordState
			FROM SUNERP.dbo.PokerAgent pa 
			INNER JOIN  cteCheckTempPokerAgent cctpa ON cctpa.RowID = pa.RowID	   
		)	
		INSERT INTO @vDataSet_SetPokerAgent
		(		  
		    RowID,
		    AgentCodeIn,
		    PokerNickName,
		    IsActivatePoker,
		    IsInsurePoker,
		    IsPokerMNotic,
		    ExcludePokerComm,
		    PokerShowWinPercent,
		    ProfilePic,
		    PreferLang,
		    ChatID,
		    ChatPW,
		    ChatToken,
		    ChatAuth,
		    IsActivateAgent,
		    UserId,
		    Password,
		    Tel,
		    PassportName,
		    PassportId,
		    BirthDate,
		    UpdBy,
		    UpdDT,
		    RecordState
		)
		SELECT cteupa.RowID,
			cteupa.AgentCodeIn,
			cteupa.PokerNickName,
			cteupa.IsActivatePoker,
			cteupa.IsInsurePoker,
			cteupa.IsPokerMNotic,
			cteupa.ExcludePokerComm,
			cteupa.PokerShowWinPercent,
			cteupa.ProfilePic,
			cteupa.PreferLang,
			cteupa.ChatID,
			cteupa.ChatPW,
			cteupa.ChatToken,
			cteupa.ChatAuth,
			cteupa.IsActivateAgent,
			cteupa.UserId,
			cteupa.Password,
			cteupa.Tel,
			cteupa.PassportName,
			cteupa.PassportId,
			cteupa.BirthDate,
			cteupa.UpdBy,
			cteupa.UpdDT,
			cteupa.RecordState 
		FROM cteUpdatePokerAgent cteupa

		IF (SELECT COUNT(1) 
			FROM @vDataSet_SetPokerAgent dspa WHERE dspa.AgentCodeIn = @wAgentCodeIn) < 1 BEGIN
				
				INSERT INTO @vDataSet_SetPokerAgent
				(		  
				    RowID,
				    AgentCodeIn,
				    PokerNickName,
				    IsActivatePoker,
				    IsInsurePoker,
				    IsPokerMNotic,
				    ExcludePokerComm,
				    PokerShowWinPercent,
				    ProfilePic,
				    PreferLang,
				    ChatID,
				    ChatPW,
				    ChatToken,
				    ChatAuth,
				    IsActivateAgent,
				    UserId,
				    [Password],
				    Tel,
				    PassportName,
				    PassportId,
				    BirthDate,
				    UpdBy,
				    UpdDT,
				    RecordState
				) VALUES
				(
					0,
					@wAgentCodeIn,
					'',-- AS PokerNickName,          --admin
					'Y',-- AS IsActivatePoker,
					'N',-- AS IsInsurePoker,
					'N',-- AS IsPokerMNotic,
					'N',-- AS ExcludePokerComm,
					'N',-- AS PokerShowWinPercent,
					'',-- AS ProfilePic,             --admin
					'',-- AS PreferLang,			--admin
					'',-- AS ChatID,				--admin
					'',-- AS ChatPW,				--admin
					'',-- AS ChatToken,			--admin
					'',-- AS ChatAuth,				--admin
					'Y',-- AS IsActivateAgent,
					'',-- AS UserId,				--admin
					'',-- AS [Password],
					'',-- AS Tel,
					'',-- AS PassportName,
					'',-- AS PassportId,
					'',-- AS BirthDate,
					@wUpdBy,-- AS UpdBy,
					@wUpdDt,-- AS UpdDT,
					'I' --AS RecordState
				)

		END 
			 
		SELECT @sPokerAgent = (  
			SELECT dspa.RowID,
				dspa.AgentCodeIn,
				dspa.PokerNickName,
				dspa.IsActivatePoker,
				dspa.IsInsurePoker,
				dspa.IsPokerMNotic,
				dspa.ExcludePokerComm,
				dspa.PokerShowWinPercent,
				dspa.ProfilePic,
				dspa.PreferLang,
				dspa.ChatID,
				dspa.ChatPW,
				dspa.ChatToken,
				dspa.ChatAuth,
				dspa.IsActivateAgent,
				dspa.UserId,
				dspa.Password,
				dspa.Tel,
				dspa.PassportName,
				dspa.PassportId,
				dspa.BirthDate,
				dspa.UpdBy,
				dspa.UpdDT,
				dspa.RecordState
			FROM @vDataSet_SetPokerAgent AS dspa
			FOR XML RAW('Record'), ROOT('DataSet')
		)

		--INSERT INTO @vRtnPokerAgentRID	
		EXEC SUNERP.spa.SetPokerAgent @pXML = @sPokerAgent,                 -- xml
			@pMainCompNo = @wCompNo,             -- int
			@pTestMode = 0,               -- int
			@pReturnResult = 'N',			-- char(1)
			@pNonceToken = '',            -- varchar(64)
			@pErrCode = @pRtnCode OUTPUT, -- int
			@pErrMsg = @pErrMessage OUTPUT    -- nvarchar(200)

		IF @pRtnCode <> 0 BEGIN
			RAISERROR(@pErrMessage,16,1);
		END
	END
	*/
        -- OP#17353 && OP#17113_Fixbug 20180321 
        --COMMIT
        IF @sBeginTranCount = 0
           AND @@TranCount > 0
            BEGIN
                COMMIT;
            --ROLLBACK
            END;

        /************************************************/
        -- send Email when create agent
        --  DECLARE @sRecipients VARCHAR(MAX)
        --  DECLARE @sSubject NVARCHAR(100)
        --  DECLARE @sMessage NVARCHAR(200)
        --  BEGIN TRY
        --  SELECT
        --	@sRecipients = wValue
        --  FROM mSysTable
        --  WHERE wItemCode = 'NOTIFY_AG_CHG'
        --AND wType = 'EMAIL'
        --  IF @sRecipients != ''
        -- AND ISNULL(@wAuthIdentity, '') != 'ASSISTANT'
        -- AND ISNULL(@wAuthIdentity, '') != 'BOSS'
        -- AND ISNULL(@wAuthIdentity, '') != 'MDBOSS'
        --  BEGIN
        --	 SET @sSubject = N'新開戶口 ' + @wAgentCode
        --	 SET @sMessage = N'新開戶口 : (' + @wAgentCode + N') ' + @wCName
        --	 EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients = @sRecipients,
        --	 @subject = @sSubject,
        --	 @body = @sMessage,
        --	 @body_format = 'TEXT';
        --  END
        --  END TRY
        --  BEGIN CATCH
        --  END CATCH
        /************************************************/

        --DECLARE @sActionName varchar(100) =  CASE WHEN @sSync_IMMEDIATE = 'Y' THEN 'AGENT_IMMEDIATE' ELSE N'AGENT' END 

        ---- Process Sync Api
        --IF (@wAppliedBy = 'HOLDER') BEGIN
        --	EXEC [spa].[SynRecToOtherParties]
        --			@pCompMainNo = @pRowCompNo,
        --			@pActionName = @sActionName,
        --			@pSyncRefRowID = @Auth_RowID,
        --			@pSyncData = NULL,
        --			@pActionType = N'I',
        --			@pErrCode = @vSync_ErrCode OUTPUT,
        --			@pErrMsg = @vSync_ErrMsg OUTPUT	
        --END	
        --EXEC [spa].[SynRecToOtherParties]
        --		@pCompMainNo = @pRowCompNo,
        --		@pActionName = @sActionName,
        --		@pSyncRefRowID = @RowID,
        --		@pSyncData = NULL,
        --		@pActionType = N'I',
        --		@pErrCode = @vSync_ErrCode OUTPUT,
        --		@pErrMsg = @vSync_ErrMsg OUTPUT	

        /* Move to sp [spa].[SynRecToOtherParties] 
	/************************************************/
	-- BTM Agent AccountType
    IF @wType = 'AGENT' BEGIN
		DECLARE 
			@sPostData NVARCHAR(500),
			@sURLBTM NVARCHAR(200)

		SELECT @sURLBTM = wValue FROM mSysTable WHERE wItemCode = 'URL_BTM_AGENT_ACCOUNT_TYPE';
		-- BTM Card
        SET @sPostData = CONCAT('system_id=ACSRollex&license_key=42e1b32782cf58bc453499d5177c6c7d&agent_code_id=', @wAgentCodeIn, '&agent_code=', @wAgentCode, '&new_level=', @wAccountType, '&old_level=', @wAccountType);
		-- UAT &license_key=testing123456
		-- LIVE &license_key=42e1b32782cf58bc453499d5177c6c7d
        EXEC [spa].[WriteApiLog]
			@pCompNo = @wCompNo,
			@pApiName = N'BTMAgentAccType',
			--UAT
			--@pQueryStr = 'http://202.175.173.218:12288/rest/agent_level_change.php',
			--LIVE
			@pQueryStr = @sURLBTM,
			@pPostData = @sPostData,
			@pTranType = 'O',
			@pSrc = 'SQL',
			@pResponse = N'',
			@pFailCnt = 0,
			@pReferRID = @wAgentCodeIn,
			@pStatus = 'O',
			@pActionDt = NULL,
			@pType = ''
	/************************************************/
	END

	/*************************************************/
	/******* Sync to CRM API                         */
	/************************************************/
	IF @wType IN ('AGENT', 'AUTH')  AND ISNULL(@wAuthIdentity,'') <> 'MDBOSS' BEGIN
		declare @dAgentCodeIn varchar(14)
		declare @dSyncCRMUrl nvarchar(3000)
		declare @dSyncUrl nvarchar(3000)		
		declare @dXmlRowId bigint
		declare @pErrCode int
		declare @pErrMsg  nvarchar(200)
		declare @pActionType varchar(1)
		declare @dCurDt					AS datetime = GETDATE(),
				@dCurYearMth			AS varchar(6),
				@dSettleExcludeLineGrp	AS nvarchar(40),									
				@dPushVerNo				AS nvarchar(100),
				@dCRMLicKey				AS varchar(40) = '',
				@dApiName				AS varchar(50) = 'CRM_API_',
				@dDataXml				AS xml,								
				@dDataStr				AS nvarchar(max) = ''
		set @dXmlRowId=@RowID
		set @dSyncCRMUrl =null
		set @pErrCode =0
		set @pErrMsg =''
		set @pActionType='A'
		set @dSyncCRMUrl =null
		set @dCRMLicKey  =null
		SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
		SELECT TOP 1 @dCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
		IF @dSyncCRMUrl IS NOT NULL	and @dCRMLicKey is not null
		BEGIN
			if @wType='AUTH'
			begin
				Select Top 1 
					@dAgentCodeIn = wAgentCodeIn,
					@dXmlRowId = RowID 
				from 
					dbo.mAgent 
				where wAgentCode =@wAgentCode 
					and wType='AGENT' 
					and wStatus ='A'
			end				
			else			 				
				SET @dAgentCodeIn=@wAgentCodeIn;

			--SELECT TOP 1 @dAgentCodeIn=wAgentCodeIn FROM dbo.mAgent WHERE RowID = @dXmlRowId
			
			SET @dSyncUrl = @dSyncCRMUrl + '/api/updateAgent'+'?key='+@dCRMLicKey	
			SET @dApiName = @dApiName + 'Agent'
			--SET @dDataStr = 'AgentId='+@dAgentCodeIn
			SET @dDataStr = '{"AgentId":"'+@dAgentCodeIn+'"}'				
			EXEC [spa].[WriteApiLog] 
				@pCompNo = @pRowCompNo,
				@pApiName = @dApiName,
				@pQueryStr = @dSyncUrl,
				@pPostData = @dDataStr,
				@pTranType = 'O',
				@pSrc = 'MARY',
				@pResponse = '',
				@pFailCnt = 0,
				@pReferRID = @dXmlRowId,
				@pStatus = 'O',
				@pActionDt = NULL,
				@pType = 'SYNC',
				@pRtnCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT
		END
	END
	/**********************************************************/
	-- @2014-6-25 Insert mAgent to Smartsoft Push API
	IF @wType IN('AGENT','AUTH','STORE') AND @pIsSyncOthLineGrp = 1 AND ISNULL(@wAuthIdentity,'') <> 'MDBOSS'
	BEGIN
	   EXEC spa.SynRecToOthLineGrp
		--(
			@pCompMainNo	 = @pRowCompNo,
			@pTableName		 = 'mAgent',
			@pRowId			 = @RowID,
			@pActionType	 = 'I', -- I/U/D
			@pAgentLineGrp	 = @wLineGrp,
			@pSyncType		 = 'AGENTONLY',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
			@pIsPostNow		 = 0,
			@pErrCode		 = @pRtnCode OUTPUT,
			@pErrMsg		 = @pErrMessage OUTPUT
		--)
	END
	IF @pRtnCode <> 0 RAISERROR (@pErrMessage, 16, 1);
	*/

        -- VIP(OP#20718 生日系統需要拎mary 最新數據，Mary update 資料時要call 下 CRM SP)
        EXEC [CRM].[spa].[SetVIPPersonForAgent] @wAgentCodeIn;

        SET @pRtnCode = 0;
        SET @pErrMessage = 'OK';



        --------------------NEW AUTH SMS-------------------------------------------------------------------------------
		--OP#530 原本註解掉了，因需要新增授權人SMS移除註解
        IF @wType = 'AUTH'
        BEGIN
        	DECLARE @sJsonSMSQueRequest NVARCHAR(4000), 
        			@sXML_RelatedAgentSMSQue XML;

        	SET @sJsonSMSQueRequest
				-- OP#530 新增授權人，增加CompNo
        		= CONCAT('{"pSMSType":"AGENT_NEW_AUTH","pAgentCodeIn":"',@wAgentCodeIn,'","pUpdDT":"',GETDATE(),'","pAuthBy":',@wAuthBy,',"pUpdBy":', @wUpdBy,',"pCompNo":',@pRowCompNo,'}') 
				-- = CONCAT('{"pSMSType":"AGENT_NEW_AUTH","pAgentCodeIn":"',@wAgentCodeIn,'","pUpdDT":"',GETDATE(),'","pAuthBy":',@wAuthBy,',"pUpdBy":', @wUpdBy,'}')

        	SET @sXML_RelatedAgentSMSQue =
        	(
        		SELECT --TOP 1
        			0								AS RowID,
        			@pRowCompNo						AS CompNo, -- OP#530 新增授權人，原先為95
        			'AGENT_NEW_AUTH'				AS SMSType,
        			@wAgentCodeIn					AS ReferRID,
        			''								AS UUID,
        			@sJsonSMSQueRequest				AS JsonRequest,
        			''								AS JsonContent,
        			'O'								AS RecStatus,
        			GETDATE()						AS CrtDT,
        			0								AS CrtBy,
        			GETDATE()						AS UpdDT,
        			0								AS UpdBy,
        			''								AS Response,
        			5								AS Priority,
        			GETDATE()						AS ActionDT
        		FOR XML RAW('Record'), ROOT('DataSet')
        	);

        	EXEC SUNERP.spa.SetSMSQueProcs
        		@pXML = @sXML_RelatedAgentSMSQue,
        		@pActionType = 'I',
        		@pMainCompNo = 99,
        		@pTestMode = 0,
        		@pIsReturnRID = 'N',
        		@pNonceToken = '',
        		@pErrCode = 0,
        		@pErrMsg = '';
        END 
        --------------------NEW AUTH SMS-------------------------------------------------------------------------------

        /* RESULT */
        SELECT
            a.RowID
          , a.wCompNo
          , a.wCageCodeIn
          , a.wAgentCode
          , a.wGroupNo
          , a.wAgentNo
          , a.wAgentCode_Src
          , a.wAgentCode_Old
          , a.wShareGrp
          , a.wAgentCode_Display
          , a.wSubCode
          , a.wAgentCodeIn
          , a.wCName
          , a.wEName
          , a.wNickName
          , a.wSex
          , a.wBirthDate
          , a.wAddress
          , a.wTel
          , a.wTelSMS
          , a.wTelSMS_Roll
          , a.wIDType
          , a.wOthersIDType
          , a.wIDNo
          , a.wIDExpireDate
          , a.wNationality
          , a.wProvince
          , a.wLang1
          , a.wLang2
          , a.wEmail
          , a.wRemark
          , a.wGroupRemark
          , a.wWebPassword
          , a.wAgentLevel
          , a.wUpLvlAgentCodeIn
          , a.wIntroducerCodeIn
          , a.wIntroducerCodeIn2
          , a.wIntroducerRemark
          , a.wAllLevelAgentCodeIn
          , a.wMemberCardNo
          , a.wAuComm
          , a.wAuStore
          , a.wAuIOU
          , a.wAuRoom
          , a.wAuTicket
          , a.wAuExp
          , a.wAuStoreBook
          , a.wAuShopping
          , a.wAuOther
          , a.wAuOtherRemark
          , a.wRelateAgentCodeIn
          , a.wAccountType
          , a.wAccountType1
          , a.wCreateDate
          , a.wTerminateDate
          , a.wLineGrp
          , a.wStatus
          , a.wCurAgentCodeIn
          , a.wCurAgentCode
          , a.wType
          , a.wUpdBy
          , a.wUpdDt
          , a.wTelSMS_IOU
          , a.wStoreLock
          , a.wStoreNegative
          , a.wSort1
          , a.wSort2
          , a.wSort3
          , a.wShareJoinDate
          , a.wIsShareGrp
          , a.wShareLevel
          , a.wStoreAmt
          , a.wStoreNoInt
          , a.wTelSMS_Exp
          , a.wSmsSingleRoom
          , a.wTelOther
          , a.wIntroducerStaff
          , a.wAcctType
          , a.wAppliedBy
          , a.wTitle
          , a.wTitleOther
          , a.wLastName
          , a.wFirstName
          , a.wPinyin
          , a.wPhoneOthers
          , a.wPhoneSameAsSms
          , a.wSmsTested
          , a.wWeibo
          , a.wWeChat
          , a.wQQ
          , a.wFacebook
          , a.wSMS_Remark
          , a.wWhatsapp
          , a.wLine
          , a.wOtherSocialMedia
          , a.wPostalCode
          , a.wStaffReferral
          , a.wSpokenLang
          , a.wSpokenOther
          , a.wWrittenLang
          , a.wContactMethod
          , a.wHasNameCard
          , a.wCrtby
          , a.wApprovedby
          , a.wCountry
          , a.wDtCrt
          , a.wPassptExpiry
          , a.wDtApproved
          , a.wCanBeElite
          , a.wIsInterestedInGoft
          , a.wIsBindingMobileSunApps
          , a.wIsNameCardProvided
          , a.wOverseasVIPExp
          , a.wOverseasVIPExpDtl
          , a.wRelation
          , a.wRelativeName
          , a.wRelativeDepartment
          , a.wAgentType
          , a.wLevelType
          , a.wHoldStoreCashChip
          , a.wStoreNegativeAmt
          , a.wExpTerminate
          , a.wExpAutoTransfer
          , a.wEliteMember
          , a.wViewGrp
        FROM
            [dbo].[mAgent] AS a
        WHERE
            RowID = @RowID;

        /* use in Rollsmary
	IF @wType IN('AGENT','AUTH','STORE') 
	BEGIN
	   EXEC spa.SynRecToOthLineGrp
		@pCompMainNo	 = @pRowCompNo,
		@pTableName		 = 'mAgent',
	    @pRowId			 = @RowID,
		@pActionType	 = 'I', -- I/U/D
		@pAgentLineGrp	 = @wLineGrp,
		@pSyncType		 = 'AGENTONLY',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
		@pIsPostNow		 = 0,
		@pErrCode		 = @pRtnCode OUTPUT,
		@pErrMsg		 = @pErrMessage OUTPUT
	END
	IF @pRtnCode <> 0 RAISERROR (@pErrMessage, 16, 1);
	*/


        SET @pRtnCode = 0;
        SET @pErrMessage = 'OK';
        EXEC sp_xml_removedocument @vDocHandle;

        RETURN 0;

    END TRY
    BEGIN CATCH
        --OP#17353 && OP#17113_Fixbug 20180321 
        --If @@trancount <> 0 rollback TRAN


        DECLARE
            @sErrorNum          INT
          , @sCatchErrorMessage NVARCHAR(4000)
          , @xstate             INT
          , @sProcedureName     VARCHAR(100)
          , @sRtnCodeLog        INT
          , @sErrMessageLog     NVARCHAR(4000);

        SELECT
            @sErrorNum          = ERROR_NUMBER()
          , @sCatchErrorMessage = ERROR_MESSAGE()
          , @xstate             = XACT_STATE()
          , @sProcedureName     = OBJECT_NAME( @@ProcId );

        --OP#17353 && OP#17113_Fixbug 20180321 
        IF @sBeginTranCount = 0
           AND
               (
                   @xstate = 1
                   OR @xstate = -1
               )
            BEGIN
                -- transaction created within this sp		
                ROLLBACK;
            END;
        PRINT (@pRtnCode);
        BEGIN
            --OP#335533
            IF @pRtnCode = 329999
                BEGIN
                    PRINT (N'------save----');
                    DECLARE @sVLingLogData NVARCHAR(MAX);
                    SET @sVLingLogData = CAST(@pMAgent AS NVARCHAR(MAX));
                    -- spa.mAgentInsert @pSrcPlatform =  'ROLIPAD', spa.SetAgentInsert  @pSrcPlatform =  'ROLLSMARY'				
                    EXEC [spa].[SetVLineFailCreateLog]
                        @pSrcPlatform = 'ROLLSMARY'
                      , @pData = @sVLingLogData         -- nvarchar(max)
                      , @pUpdBy = @wUpdBy               -- bigint
                      , @pAuthBy = @wAuthBy             -- bigint
                      , @pErrCode = @pRtnCode OUTPUT    -- int
                      , @pErrMsg = @pErrMessage OUTPUT; -- nvarchar(4000)
                    PRINT (@pRtnCode);
                    PRINT (@pErrMessage);
                END;

        END;

        BEGIN /* Prepare Login Info */
            DECLARE @vLogInfo NVARCHAR(MAX);
            SET @vLogInfo
                = N'<SessionInfo: ' + fns.ToString( @pSessionInfo ) + N'>' + N'<RowID:' + fns.ToString( @RowID ) + N'>'
                  + N'<wCompNo:' + fns.ToString( @wCompNo ) + N'>' + N'<wCageCodeIn:' + fns.ToString( @wCageCodeIn )
                  + N'>' + N'<wGroupNo:' + fns.ToString( @wGroupNo ) + N'>' + N'<wAgentNo:' + fns.ToString( @wAgentNo )
                  + N'>' + N'<wAgentCode:' + fns.ToString( @wAgentCode ) + N'>' + N'<wAgentCode_Src:'
                  + fns.ToString( @wAgentCode_Src ) + N'>' + N'<wAgentCode_Old:' + fns.ToString( @wAgentCode_Old )
                  + N'>' + N'<wAgentCode_Display:' + fns.ToString( @wAgentCode_Display ) + N'>' + N'<wShareGrp:'
                  + fns.ToString( @wShareGrp ) + N'>' + N'<wSubCode:' + fns.ToString( @wSubCode ) + N'>'
                  + N'<wAgentCodeIn:' + fns.ToString( @wAgentCodeIn ) + N'>' + N'<wCName:' + fns.ToString( @wCName )
                  + N'>' + N'<wEName:' + fns.ToString( @wEName ) + N'>' + N'<wNickName:' + fns.ToString( @wNickName )
                  + N'>' + N'<wSex:' + fns.ToString( @wSex ) + N'>' + N'<wBirthDate:' + fns.ToString( @wBirthDate )
                  + N'>' + N'<wAddress:' + fns.ToString( @wAddress ) + N'>' + N'<wTel:' + fns.ToString( @wTel ) + N'>'
                  + N'<wTelSMS:' + fns.ToString( @wTelSMS ) + N'>' + N'<wTelSMS_Roll:' + fns.ToString( @wTelSMS_Roll )
                  + N'>' + N'<wIDType:' + fns.ToString( @wIDType ) + N'>' + N'<wOthersIDType:'
                  + fns.ToString( @wOthersIDType ) + N'>' + N'<wIDNo:' + fns.ToString( @wIDNo ) + N'>'
                  + N'<wIDExpireDate:' + fns.ToString( @wIDExpireDate ) + N'>' + N'<wNationality:'
                  + fns.ToString( @wNationality ) + N'>' + N'<wProvince:' + fns.ToString( @wProvince ) + N'>'
                  + N'<wLang1:' + fns.ToString( @wLang1 ) + N'>' + N'<wLang2:' + fns.ToString( @wLang2 ) + N'>'
                  + N'<wEmail:' + fns.ToString( @wEmail ) + N'>' + N'<wRemark:' + fns.ToString( @wRemark ) + N'>'
                  + N'<wGroupRemark:' + fns.ToString( @wGroupRemark ) + N'>' + N'<wWebPassword:'
                  + fns.ToString( @wWebPassword ) + N'>' + N'<wAgentLevel:' + fns.ToString( @wAgentLevel ) + N'>'
                  + N'<wUpLvlAgentCodeIn:' + fns.ToString( @wUpLvlAgentCodeIn ) + N'>' + N'<wIntroducerCodeIn:'
                  + fns.ToString( @wIntroducerCodeIn ) + N'>' + N'<wIntroducerCodeIn2:'
                  + fns.ToString( @wIntroducerCodeIn2 ) + N'>' + N'<wIntroducerRemark:'
                  + fns.ToString( @wIntroducerRemark ) + N'>' + N'<wAllLevelAgentCodeIn:'
                  + fns.ToString( @wAllLevelAgentCodeIn ) + N'>' + N'<wMemberCardNo:' + fns.ToString( @wMemberCardNo )
                  + N'>' + N'<wAuComm:' + fns.ToString( @wAuComm ) + N'>' + N'<wAuStore:' + fns.ToString( @wAuStore )
                  + N'>' + N'<wAuIOU:' + fns.ToString( @wAuIOU ) + N'>' + N'<wAuRoom:' + fns.ToString( @wAuRoom )
                  + N'>' + N'<wAuTicket:' + fns.ToString( @wAuTicket ) + N'>' + N'<wAuExp:' + fns.ToString( @wAuExp )
                  + N'>' + N'<wAuStoreBook:' + fns.ToString( @wAuStoreBook ) + N'>' + N'<wAuShopping:'
                  + fns.ToString( @wAuShopping ) + N'>' + N'<wAuOther:' + fns.ToString( @wAuOther ) + N'>'
                  + N'<wAuOtherRemark:' + fns.ToString( @wAuOtherRemark ) + N'>' + N'<wRelateAgentCodeIn:'
                  + fns.ToString( @wRelateAgentCodeIn ) + N'>' + N'<wAccountType:' + fns.ToString( @wAccountType )
                  + N'>' + N'<wAccountType1:' + fns.ToString( @wAccountType1 ) + N'>' + N'<wCreateDate:'
                  + fns.ToString( @wCreateDate ) + N'>' + N'<wTerminateDate:' + fns.ToString( @wTerminateDate ) + N'>'
                  + N'<wLineGrp:' + fns.ToString( @wLineGrp ) + N'>' + N'<wStatus:' + fns.ToString( @wStatus ) + N'>'
                  + N'<wCurAgentCodeIn:' + fns.ToString( @wCurAgentCodeIn ) + N'>' + N'<wCurAgentCode:'
                  + fns.ToString( @wCurAgentCode ) + N'>' + N'<wType:' + fns.ToString( @wType ) + N'>' + N'<wUpdBy:'
                  + fns.ToString( @wUpdBy ) + N'>' + N'<wUpdDt:' + fns.ToString( @wUpdDt ) + N'>' + N'<wTelSMS_IOU:'
                  + fns.ToString( @wTelSMS_IOU ) + N'>' + N'<wStoreLock:' + fns.ToString( @wStoreLock ) + N'>'
                  + N'<wStoreNegative:' + fns.ToString( @wStoreNegative ) + N'>' + N'<wSort1:'
                  + fns.ToString( @wSort1 ) + N'>' + N'<wSort2:' + fns.ToString( @wSort2 ) + N'>' + N'<wSort3:'
                  + fns.ToString( @wSort3 ) + N'>' + N'<wShareJoinDate:' + fns.ToString( @wShareJoinDate ) + N'>'
                  + N'<wIsShareGrp:' + fns.ToString( @wIsShareGrp ) + N'>' + N'<wShareLevel:'
                  + fns.ToString( @wShareLevel ) + N'>' + N'<wStoreAmt:' + fns.ToString( @wStoreAmt ) + N'>'
                  + N'<wStoreNoInt:' + fns.ToString( @wStoreNoInt ) + N'>' + N'<wTelSMS_Exp:'
                  + fns.ToString( @wTelSMS_Exp ) + N'>' + N'<wSmsSingleRoom:' + fns.ToString( @wSmsSingleRoom ) + N'>'
                  + N'<wTelOther:' + fns.ToString( @wTelOther ) + N'>' + N'<wIntroducerStaff:'
                  + fns.ToString( @wIntroducerStaff ) + N'>' + N'<wCity:' + fns.ToString( @wCity ) + N'>'
                  + N'<wAuthBy:' + fns.ToString( @wAuthBy ) + N'>' + N'<wAcctType:' + fns.ToString( @wAcctType ) + N'>'
                  + N'<wAppliedBy:' + fns.ToString( @wAppliedBy ) + N'>' + N'<wTitle:' + fns.ToString( @wTitle ) + N'>'
                  + N'<wTitleOther:' + fns.ToString( @wTitleOther ) + N'>' + N'<wPinyin:' + fns.ToString( @wPinyin )
                  + N'>' + N'<wPhoneOthers:' + fns.ToString( @wPhoneOthers ) + N'>' + N'<wPhoneSameAsSms:'
                  + fns.ToString( @wPhoneSameAsSms ) + N'>' + N'<wSmsTested:' + fns.ToString( @wSmsTested ) + N'>'
                  + N'<wWeibo:' + fns.ToString( @wWeibo ) + N'>' + N'<wWeChat:' + fns.ToString( @wWeChat ) + N'>'
                  + N'<wQQ:' + fns.ToString( @wQQ ) + N'>' + N'<wFacebook:' + fns.ToString( @wFacebook ) + N'>'
                  + N'<wSMS_Remark:' + fns.ToString( @wSMS_Remark ) + N'>' + N'<wWhatsapp:'
                  + fns.ToString( @wWhatsapp ) + N'>' + N'<wLine:' + fns.ToString( @wLine ) + N'>'
                  + N'<wOtherSocialMedia:' + fns.ToString( @wOtherSocialMedia ) + N'>' + N'<wPostalCode:'
                  + fns.ToString( @wPostalCode ) + N'>' + N'<wCounty:' + fns.ToString( @wCounty ) + N'>'
                  + N'<wStaffReferral:' + fns.ToString( @wStaffReferral ) + N'>' + N'<wSpokenLang:'
                  + fns.ToString( @wSpokenLang ) + N'>' + N'<wSpokenOther:' + fns.ToString( @wSpokenOther ) + N'>'
                  + N'<wWrittenLang:' + fns.ToString( @wWrittenLang ) + N'>' + N'<wContactMethod:'
                  + fns.ToString( @wContactMethod ) + N'>' + N'<wHasNameCard:' + fns.ToString( @wHasNameCard ) + N'>'
                  + N'<wCrtby:' + fns.ToString( @wCrtby ) + N'>' + N'<wApprovedby:' + fns.ToString( @wApprovedby )
                  + N'>' + N'<wCountry:' + fns.ToString( @wCountry ) + N'>' + N'<wPassptExpiry:'
                  + fns.ToString( @wPassptExpiry ) + N'>' + N'<wDtCrt:' + fns.ToString( @wDtCrt ) + N'>'
                  + N'<wDtApproved:' + fns.ToString( @wDtApproved ) + N'>' + N'<wCanBeElite:'
                  + fns.ToString( @wCanBeElite ) + N'>' + N'<wIsInterestedInGoft:'
                  + fns.ToString( @wIsInterestedInGoft ) + N'>' + N'<wIsBindingMobileSunApps:'
                  + fns.ToString( @wIsBindingMobileSunApps ) + N'>' + N'<wIsNameCardProvided:'
                  + fns.ToString( @wIsNameCardProvided ) + N'>' + N'<wOverseasVIPExp:'
                  + fns.ToString( @wOverseasVIPExp ) + N'>' + N'<wOverseasVIPExpDtl:'
                  + fns.ToString( @wOverseasVIPExpDtl ) + N'>' + N'<wRelation:' + fns.ToString( @wRelation ) + N'>'
                  + N'<wRelativeName:' + fns.ToString( @wRelativeName ) + N'>' + N'<wRelativeDepartment:'
                  + fns.ToString( @wRelativeDepartment ) + N'>' + N'<wAgentType:' + fns.ToString( @wAgentType ) + N'>'
                  + N'<wLevelType:' + fns.ToString( @wLevelType ) + N'>' + N'<wHoldStoreCashChip:'
                  + fns.ToString( @wHoldStoreCashChip ) + N'>' + N'<wStoreNegativeAmt:'
                  + fns.ToString( @wStoreNegativeAmt ) + N'>' + N'<wOccupation:' + fns.ToString( @wOccupation ) + N'>'
                  + N'<wPost:' + fns.ToString( @wPost ) + N'>' + N'<wAssetsReport:' + fns.ToString( @wAssetsReport )
                  + N'>' + N'<wOverseasTimes:' + fns.ToString( @wOverseasTimes ) + N'>' + N'<wOverseasArea:'
                  + fns.ToString( @wOverseasArea ) + N'>' + N'<wOverseasFrequency:'
                  + fns.ToString( @wOverseasFrequency ) + N'>' + N'<wOtherCageCredit:'
                  + fns.ToString( @wOtherCageCredit ) + N'>' + N'<wOtherCage:' + fns.ToString( @wOtherCage ) + N'>'
                  + N'<wOtherCageType:' + fns.ToString( @wOtherCageType ) + N'>' + N'<wAgentCreateAmt:'
                  + fns.ToString( @wAgentCreateAmt ) + N'>' + N'<wPercentAgent:' + fns.ToString( @wPercentAgent )
                  + N'>' + N'<wPercentPlayer:' + fns.ToString( @wPercentPlayer ) + N'>' + N'<wIsDirectCreditAcc:'
                  + fns.ToString( @wIsDirectCreditAcc ) + N'>' + N'<wNoIVR:' + fns.ToString( @wNoIVR ) + N'>'
                  + N'<wImportRid:' + fns.ToString( @wImportRid ) + N'>' + N'<wFormNumber:'
                  + fns.ToString( @wFormNumber ) + N'>' + N'<wExpTerminate:' + fns.ToString( @wExpTerminate ) + N'>'
                  + N'<wExpAutoTransfer:' + fns.ToString( @wExpAutoTransfer ) + N'>' + N'<wEliteMember:'
                  + fns.ToString( @wEliteMember ) + N'>' + N'<wViewGrp:' + fns.ToString( @wViewGrp ) + N'>'
                  + N'<wTelebetCurrCode:' + fns.ToString( @wTelebetCurrCode ) + N'>' + N'<wIsSysTelbPw:'
                  + fns.ToString( @wIsSysTelbPw ) + N'>' + N'<wTelbCashType:' + fns.ToString( @wTelbCashType ) + N'>';

        END;

        SET @pRtnCode = -1;
        --OP#17353 && OP#17113_Fixbug 20180321 
        --EXEC spa.WriteErrorLog @pRowCompNo, @wCompNo, @vProc, @vLogInfo, @pRtnCode OUTPUT, @pErrMessage OUTPUT
        EXEC spa.WriteErrorLog
            @pRowCompNo
          , @wCompNo
          , @vLogInfo
          , @pErrMessage
          , @sRtnCodeLog OUTPUT
          , @sErrMessageLog OUTPUT;




        EXEC sp_xml_removedocument @vDocHandle;
        EXEC sp_xml_removedocument @vDocHandle_UsrSMSTel;
        EXEC sp_xml_removedocument @vDocHandle_UsrSMSGroupSet;

        IF @sBeginTranCount = 0
           AND
               (
                   @xstate = 1
                   OR @xstate = -1
               )
            BEGIN
                -- transaction created within this sp		
                --ROLLBACK;
                RETURN -1;
            END;
        ELSE
            THROW;

    --RETURN -1

    END CATCH;
    --ENDREGION

    IF OBJECT_ID( 'tempdb..#sDataSet_SetUsrSMSGroupSet_Tmp' ) IS NOT NULL
        DROP TABLE #sDataSet_SetUsrSMSGroupSet_Tmp;

    IF OBJECT_ID( 'tempdb..#sDataSet_SetUsrSMSTel_Tmp' ) IS NOT NULL
        DROP TABLE #sDataSet_SetUsrSMSTel_Tmp;

    IF OBJECT_ID( 'tempdb..#SetAgentUpdate_AgentProfileConditionSetTemp' ) IS NOT NULL
        DROP TABLE #SetAgentUpdate_AgentProfileConditionSetTemp;





GO
