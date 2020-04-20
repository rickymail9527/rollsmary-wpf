SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptAccAppForm]
	/* 貴賓會申請表 (開戶表) */
	@pAgentCodeIn varchar(14)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	DECLARE 
		@sAccAppFormData xml, 
		@sAccAppFormSignRID bigint, 
		@sDocHandle INT,
		@sDbName VARCHAR(100),
		@sSql NVARCHAR(MAX)

	DECLARE @sRtn TABLE (		
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wUpLvlAgentCodeIn  varchar(14),
		wUpAgentCode nvarchar(20),
		wCreateDate datetime,
		wCompNo int,
		wCompCName nvarchar(30),
		wIntroducerStaff nvarchar(50),
		wFollowStaff nvarchar(50),
		wAcctType varchar(30),
		wAcctTypeCName nvarchar(50),
		wAppliedBy nvarchar(30),
		wAppliedByCName nvarchar(50),
		wCName nvarchar(30),
		wPinyin nvarchar(30),
		wNationality varchar(3),
		wNationalityCName nvarchar(100),
		wIDType varchar(50),
		wIDTypeCName nvarchar(50),
		wIDNo varchar(50),
		wPassptExpiry date,
		wTel nvarchar(150),
		wTelSMS_Roll varchar(200),
		wTelSMS varchar(200),
		wTelSMS_IOU varchar(200),
		wTelSMS_Exp varchar(200),
		wHandledByName NVARCHAR(200),
		wHandledByID VARCHAR(15),
		wApprovedByName NVARCHAR(200),
		wApprovedByID VARCHAR(15),
		wSignRID bigint,

		
		wAgentCodeIn_Auth varchar(14),
		wCName_Auth nvarchar(30),
		wPinyin_Auth nvarchar(30),
		wNationality_Auth varchar(3),
		wNationalityCName_Auth Nvarchar(100),
		wIDType_Auth varchar(50),
		wIDTypeCName_Auth nvarchar(50),
		wIDNo_Auth varchar(50),
		wPassptExpiry_Auth date,
		wTel_Auth nvarchar(150),
		wTelSMS_Roll_Auth nvarchar(150),
		wTelSMS_Auth nvarchar(150),
		wTelSMS_IOU_Auth nvarchar(150),
		wTelSMS_Exp_Auth nvarchar(150),
		wAuthIdentity_Auth varchar(10),
		wSignRID_Auth bigint,
		
		wAuComm char(1),
		wAuExp char(1),
		wAuIOU char(1),
		wAuRoom char(1),
		wAuStore char(1),
		wAuTicket char(1),
		wAuShopping char(1),
		wAuOther char(1)
	)
	--select * from @sRtn return

	select 
		@sAccAppFormData = wAccAppFormData,
		@sAccAppFormSignRID = wAccAppFormSignRID
	from mAgentExt where wAgentCodeIn = @pAgentCodeIn

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @sAccAppFormData

	SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wAgentCode nvarchar(20),wSubCode nvarchar(5),
	                    wAgentCodeIn varchar(14),wCName nvarchar(30),wEName nvarchar(40),wNickName nvarchar(40),wSex char(1),
	                    wBirthDate date,wAddress nvarchar(200),wTel nvarchar(150),wTelSMS varchar(200),wTelSMS_Roll varchar(200),
	                    wIDType varchar(50),wIDNo varchar(50),wNationality varchar(50),wProvince varchar(50),wLang1 varchar(50),
	                    wLang2 varchar(50),wEmail nvarchar(50),wRemark nvarchar(500),wGroupRemark nvarchar(2000),wWebPassword varchar(64),
	                    wAgentLevel int,wUpLvlAgentCodeIn varchar(14),wIntroducerCodeIn varchar(14),wIntroducerCodeIn2 varchar(14),wIntroducerRemark nvarchar(200),
	                    wAllLevelAgentCodeIn varchar(200),wMemberCardNo varchar(50),wAuComm char(1),wAuStore char(1),wAuIOU char(1),
	                    wAuRoom char(1),wAuTicket char(1),wAuExp char(1),wAuStoreBook char(1),wAuOther char(1),
	                    wAuOtherRemark nvarchar(100),wRelateAgentCodeIn varchar(14),wAccountType varchar(10),wAccountType1 varchar(10),wCreateDate datetime2(7),
	                    wTerminateDate datetime2(7),wLineGrp varchar(50),wStatus char(1),wCurAgentCodeIn varchar(14),wCurAgentCode nvarchar(20),
	                    wType varchar(50),wUpdBy bigint,wUpdDt datetime2(7),wTelSMS_IOU varchar(200),wStoreLock char(1),
	                    wStoreNegative char(1),wSort1 nvarchar(20),wSort2 nvarchar(20),wSort3 nvarchar(20),wShareJoinDate datetime2(7),
	                    wIsShareGrp char(1),wShareLevel int,wStoreAmt numeric(18, 6),wStoreNoInt char(10),wTelSMS_Exp varchar(200),
	                    wSmsSingleRoom char(1),wTelOther varchar(200),wIntroducerStaff nvarchar(50),wAuthIdentity varchar(10),wCity nvarchar(20),
	                    wAuthBy bigint,wInternalRemark nvarchar(200),wGroupNo nvarchar(15),wAgentNo nvarchar(20),wAgentCode_Src nvarchar(20),
	                    wAgentCode_Old nvarchar(20),wShareGrp varchar(50),wAgentCode_Display nvarchar(30),wInternalUse char(1),wAcctType varchar(30),
	                    wAppliedBy nvarchar(30),wTitle nvarchar(30),wTitleOther nvarchar(30),wLastName nvarchar(30),wFirstName nvarchar(30),
	                    wPinyin nvarchar(30),wPhoneOthers nvarchar(30),wPhoneSameAsSms nvarchar(30),wSmsTested varchar(10),wWeibo nvarchar(30),
	                    wQQ varchar(30),wFacebook nvarchar(30),wOtherSocialMedia nvarchar(30),wPostalCode varchar(50),wStaffReferral nvarchar(30),
	                    wSpokenLang varchar(50),wSpokenOther varchar(50),wWrittenLang varchar(50),wContactMethod varchar(50),wHasNameCard bit,
	                    wDtCrt datetime2(7),wDtApproved datetime2(7),wCountry nvarchar(50),wTempAppId int,wPassptExpiry date,
	                    wApprovedby bigint,wCrtby bigint,wCanBeElite char(1),wIsInterestedInGoft char(1),wIsBindingMobileSunApps char(1),
	                    wIsNameCardProvided char(1),wOverseasVIPExp char(1),wOverseasVIPExpDtl nvarchar(50),wAgentType varchar(15),wLevelType varchar(50),
	                    wHoldStoreCashChip numeric(18, 6),wOperateAppsPwd varchar(64),wFailCnt smallint,wOperateAppsDeviceID varchar(64),wTelSMS_OpIntroducer varchar(200),
	                    wStoreNegativeAmt decimal(18, 4),wIVRPwd varchar(64),wOccupation nvarchar(50),wAssetsReport nvarchar(100),wOverseasTimes varchar(50),
	                    wOverseasArea nvarchar(200),wOverseasFrequency nvarchar(30),wOtherCageCredit nvarchar(50),wOtherCage nvarchar(200),wOtherCageType varchar(50),
	                    wPost nvarchar(50),wAuShopping char(1),wTelSMS_Foreign varchar(200),wCounty nvarchar(50),wIOUContractNo varchar(50),
	                    wCashIOUContractNo varchar(50),wRelation nvarchar(50),wRelativeName nvarchar(30),wRelativeDepartment nvarchar(50),wAgentCreateAmt nvarchar(20),
	                    wOperateBidPwd varchar(64),wPercentAgent nvarchar(20),wPercentPlayer nvarchar(20),wIsDirectCreditAcc char(1),wNoIVR char(10),
	                    wImportRid bigint,wFormNumber varchar(20),wViewGrp varchar(50),wWeChat nvarchar(30),wIDExpireDate date,
	                    wExpTerminate char(1),wExpAutoTransfer char(1),wSMS_Remark nvarchar(50),wWhatsapp varchar(50),wLine varchar(50),
	                    wExpireDatetime datetime2(7),wEliteMember varchar(15)
	    )


	--select * from #sDataSet return

	;with cteAuthAgent as (
	select 
		ma.wUpLvlAgentCodeIn,
		ma.wAgentCodeIn,
		ma.wCName,
		ma.wPinyin,
		ma.wNationality,
		ma.wIDType,
		ma.wIDNo,
		ma.wPassptExpiry,
		ma.wTel,
		ma.wTelSMS_Roll, -- 轉碼號碼
		ma.wTelSMS, -- 短信號碼
		ma.wTelSMS_IOU, -- 貨款號碼
		ma.wTelSMS_Exp, -- 消費號碼
		ma.wAuthIdentity,

		ma.wAuComm,
		ma.wAuExp,
		ma.wAuIOU,
		ma.wAuRoom,
		ma.wAuStore,
		ma.wAuTicket,
		ma.wAuShopping,
		ma.wAuOther,

		mae.wAccAppFormSignRID,

		case when wAuthIdentity = 'BOSS' then 1 else 0 end as wSort
	from #sDataSet ma
	LEFT JOIN dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	where 
		wUpLvlAgentCodeIn = @pAgentCodeIn
		and wAuthIdentity <> 'OWNER'
	), 
	cteAppliedBy as (
		select 
			wType,
			wCode,
			wTitle 
		from mLookUp 
		where 
		wType = 'ACCT_APPLIEDBY'
	), 
	cteAppType as (
		select 
			wType,
			wCode,
			wTitle 
		from mLookUp 
		where 
		wType = 'ACCT_APPTYPE'
	), 
	ctePassptType as (
		select 
			wType,
			wCode,
			wTitle
		from mLookUp 
		where 
		wType = 'ACCT_PASSPTTYPE'
	)
	select 
		ma.wAgentCodeIn,
		ma.wAgentCode, -- 戶口號碼
		ma.wUpLvlAgentCodeIn,
		ua.wAgentCode as wUpAgentCode, -- 上線戶口號碼
		ma.wCreateDate, -- 開戶日期
		ma.wCompNo,
		mc.wCName as wCompCName, -- 開戶場館
		ma.wIntroducerStaff, -- 介紹員工及員工號碼
		ISNULL(mu.wCName, mae.wFollowByUsrID) AS wFollowStaff, -- 已接受消費自動轉賬
		ma.wAcctType, -- 申請類型
		cat.wTitle as wAcctTypeCName, -- 申請類型
		ma.wAppliedBy, -- 申請人身份
		cab.wTitle as wAppliedByCName, -- 申請人身份
		ma.wCName, -- 姓名
		ma.wPinyin, -- 英文拼音
		ma.wNationality, -- 國籍
		c.wCName as wNationalityCName, -- 國籍
		ma.wIDType, -- 證件類型
		cpt.wTitle as wIDTypeCName, -- 證件類型
		ma.wIDNo, -- 證件號碼
		ma.wPassptExpiry, -- 有效日期
		ma.wTel, -- 聯絡電話
		ma.wTelSMS_Roll, -- 轉碼號碼
		ma.wTelSMS, -- 短信號碼
		ma.wTelSMS_IOU, -- 貨款號碼
		ma.wTelSMS_Exp, -- 消費號碼
		hu.wCName AS wHandledByName,
		hu.wUsrId AS wHandledByID,
		au.wCName AS wApprovedByName,
		au.wUsrId AS wApprovedByID,

		@sAccAppFormSignRID as wSignRID,
		
		ctea.wAgentCodeIn as wAgentCodeIn_Auth,
		ctea.wCName as wCName_Auth,
		ctea.wPinyin as wPinyin_Auth,
		ctea.wNationality as wNationality_Auth,
		c2.wCName as wNationalityCName_Auth,
		ctea.wIDType as wIDType_Auth,
		cpt2.wTitle as wIDTypeCName_Auth,
		ctea.wIDNo as wIDNo_Auth,
		ctea.wPassptExpiry as wPassptExpiry_Auth,
		ctea.wTel as wTel_Auth,
		ctea.wTelSMS_Roll AS wTelSMS_Roll_Auth, -- 轉碼號碼
		ctea.wTelSMS AS wTelSMS_Auth, -- 短信號碼
		ctea.wTelSMS_IOU AS wTelSMS_IOU_Auth, -- 貨款號碼
		ctea.wTelSMS_Exp AS wTelSMS_Exp_Auth, -- 消費號碼
		ctea.wAuthIdentity as wAuthIdentity_Auth,
		ctea.wAccAppFormSignRID AS wSignRID_Auth,
		
		ISNULL(ctea.wAuComm, '') as wAuComm, -- 取佣
		ISNULL(ctea.wAuExp, '') as wAuExp, -- 簽單
		ISNULL(ctea.wAuIOU, '') as wAuIOU, -- 簽貸款
		ISNULL(ctea.wAuRoom, '') as wAuRoom, -- 取房
		ISNULL(ctea.wAuStore, '') as wAuStore, -- 取存碼
		ISNULL(ctea.wAuTicket, '') as wAuTicket, -- 取票
		ISNULL(ctea.wAuShopping, '') as wAuShopping, -- 購物
		ISNULL(ctea.wAuOther, '') as wAuOther -- 其他
	from #sDataSet ma
	INNER JOIN dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	left join mAgent ua
		on ua.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	inner join mCompany mc
		on mc.wCompNo = ma.wCompNo
	left join cteAuthAgent ctea
		on ctea.wUpLvlAgentCodeIn = ma.wAgentCodeIn
	left join mCountry c
		on c.wCountryCode = ma.wNationality
	left join cteAppliedBy cab
		on cab.wCode = ma.wAppliedBy
	left join cteAppType cat
		on cat.wCode = ma.wAcctType
	left join ctePassptType cpt
		on cpt.wCode = ma.wIDType
	left join ctePassptType cpt2
		on cpt2.wCode = ctea.wIDType
	left join mCountry c2
		on c2.wCountryCode = ctea.wNationality
	LEFT JOIN dbo.mUsr hu
		ON hu.RowID = ma.wUpdBy
	LEFT JOIN dbo.mUsr au
		ON au.RowID = ma.wApprovedby
	LEFT JOIN dbo.mUsr mu
		ON mu.wUsrId = mae.wFollowByUsrID
	where 
		ma.wAgentCodeIn = @pAgentCodeIn
	order by 
		ctea.wSort

	EXEC sp_xml_removedocument @sDocHandle
	
	IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
		DROP TABLE #sDataSet
END



GO
