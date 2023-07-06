SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetLookUp]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	WITH cteAllOperateCompCredit AS (
	   SELECT eocc.wCreditBalHKD, eocc.wOperateCompRID, eocc.wStatus FROM dbo.eOperateCompCredit AS eocc
	   --UNION ALL
	   --SELECT vocc.wCreditBalHKD, vocc.wOperateCompRID, vocc.wStatus FROM arch.vwOperateCompCredit AS vocc
	),
	cteOperateComp
	AS(
	    select 
			oc.RowID, oc.wCName as wCompCName, oc.wStatus, oc.wCreateDateTime, oc.wRemark, 
			oc.wTerminatedDateTime, oc.wMain, oc.wCompGrp, oc.wCompGrpMain, oc.wCommRate, 
			oc.wAppBidTakeRest, oc.wIsOutside, oc.wUpdBy, oc.wUpdDt, oc.wCredit, 
			oc.wCompGroup, oc.wIsCheckCredit, oc.wIsCheckCreditAddCapital, oc.wCreditHoldMultiple,
			wCreditBalHKD = ISNULL(occ.wCreditBalHKD, 0),
			p.wCName as wUpdCName, p.wName as wUpdEName, 'N' as wIsSystem, oc.wIsMainComp
			From 
    			dbo.mOperateComp oc
			LEFT JOIN
				cteAllOperateCompCredit occ ON oc.RowID = occ.wOperateCompRID AND occ.wStatus = 'O'
			Left Join 
    			dbo.mUsr p on p.RowID = oc.wUpdBy
		UNION ALL
		Select 
			99998, N'營運部', 'O', getdate(), '' as wRemark, 
			wTerminatedDateTime = null, wMain = isnull(convert(bit, 1), convert(bit,0)), wCompGrp = '', wCompGrpMain = isnull(convert(bit, 1), convert(bit,0)), 0 as wCommRate, 
			wAppBidTakeRest = 'Y', 'N', null, dbo.fnUTC8Now(), 0.0,
			wCompGroup = '', wIsCheckCredit = 'N', wIsCheckCreditAddCapital = 'N', wCreditHoldMultiple = 1,
			wCreditBalHKD = 0,
			wUpdCName = '', '' as wUpdEName, 'Y' as wIsSystem, 'N' AS wIsMainComp
		UNION ALL
		Select 
			99999, N'海外部', 'O', getdate(), '' as wRemark, 
			wTerminatedDateTime = null, isnull(convert(bit, 1), convert(bit,0)) as wMain, '' as wCompGrp, isnull(convert(bit, 1), convert(bit,0)) as wCompGrpMain, 0 as wCommRate, 
			wAppBidTakeRest = 'Y', 'N', null, dbo.fnUTC8Now(), 0.0,
			wCompGroup = '', wIsCheckCredit = 'N', wIsCheckCreditAddCapital = 'N', wCreditHoldMultiple = 1,
			wCreditBalHKD = 0,
			wUpdCName = '', '' as wUpdEName, 'Y' as wIsSystem, 'N' AS wIsMainComp
	),cteForeignGameSite
	AS(
		SELECT fg.RowID,l2.wTitle AS wGameSiteCName,fg.wGameSiteCode
		FROM dbo.mForeignGameSite fg
			 LEFT JOIN dbo.mLookUp l2 ON fg.wGameSiteCode = l2.wCode
			 LEFT JOIN dbo.mCurrency m ON fg.wCurrCode = m.wCurrCode
			 LEFT JOIN dbo.mUsr p ON p.RowID = fg.wUpdBy
		WHERE l2.wType = 'F_GAMESITE'
	)

	SELECT	lup.wType,lup.wCode,ISNULL(lup.wSeqNo,0) AS wSeqNo, ISNULL(ll.wTitle, lup.wTitle) AS wTitle, ISNULL(ll.wLang, 'CHN_T') AS wLang, lup.wUserLineGrp,lup.wDescr, lup.wCanEdit, lup.wCanSelect
		FROM dbo.mLookUp AS lup
			 LEFT OUTER JOIN dbo.mLookUpLang AS ll ON lup.wType = ll.wType and lup.wCode = ll.wCode
		WHERE	lup.wActive = 'Y'

	---- sunerp lookupItem
	UNION
	SELECT 
           lui.RecType AS wType, lui.RecCode AS wCode, lui.SeqNo AS wSeqNo, lui.Title AS wTitle, 'CHN_T' AS wLang, lui.UserLineGrp AS wUserLineGrp, lui.RecDesc AS wDescr, lui.CanEdit AS wCanEdit, lui.CanSelect AS wCanSelect
	FROM sunerp.dbo.LookUpItem lui
	WHERE 
		lui.RecType IN (
		'ROLI_PROFESSION', -- Rolipad 職業
		'ROLI_SOURCE_OF_FUND' -- Rolipad 資金來源
		)
		AND lui.RecStatus = 'A'

	----Currcode
	UNION SELECT 'CURRCODE' AS wType, wCurrCode AS wCode,ROW_NUMBER() OVER(ORDER BY wCurrCode) AS wSeqNo, wCName AS wTitle, 'CHN_T' AS wLang,CAST(NULL  AS varchar(10)) AS wUserLineGrp,CAST(NULL  AS varchar(10)) AS wDescr,CAST('N'  AS char(1)) AS wCanEdit ,CAST('Y'  AS char(1)) AS wCanSelect  FROM dbo.mCurrency
	UNION SELECT 'CURRCODE' AS wType, wCurrCode AS wCode,ROW_NUMBER() OVER(ORDER BY wCurrCode) AS wSeqNo, wEName AS wTitle, 'ENG' AS wLang, CAST(NULL  AS varchar(10)) AS wUserLineGrp,CAST(NULL  AS varchar(10)) AS wDescr ,CAST('N'  AS char(1)) AS wCanEdit ,CAST('Y'  AS char(1)) AS wCanSelect FROM dbo.mCurrency
	UNION SELECT 'MCHIP' AS wType, wChipCode AS wCode,ROW_NUMBER() OVER(ORDER BY wChipCode) AS wSeqNo, MIN(wCName) AS wTitle, 'CHN_T' AS wLang, CAST(NULL  AS varchar(10)) AS wUserLineGrp,CAST(NULL  AS varchar(10)) AS wDescr ,CAST('N'  AS char(1)) AS wCanEdit ,CAST('Y'  AS char(1)) AS wCanSelect FROM dbo.mChip WHERE wStatus = 'A' GROUP BY wChipCode 
	UNION SELECT 'MCHIP' AS wType, wChipCode AS wCode,ROW_NUMBER() OVER(ORDER BY wChipCode) AS wSeqNo, MIN(wCName) AS wTitle, 'ENG' AS wLang, CAST(NULL  AS varchar(10)) AS wUserLineGrp,CAST(NULL  AS varchar(10)) AS wDescr ,CAST('N'  AS char(1)) AS wCanEdit ,CAST('Y'  AS char(1)) AS wCanSelect FROM dbo.mChip WHERE wStatus = 'A' GROUP BY wChipCode 

	----Agent Lang
	UNION SELECT 'AGENTLANG' AS wType, wLangCode AS wCode,ROW_NUMBER() OVER(ORDER BY wLangCode) AS wSeqNo, wCName AS wTitle, 'CHN_T' AS wLang,CAST(NULL  AS varchar(10)) AS wUserLineGrp,CAST(NULL  AS varchar(10)) AS wDescr ,CAST('N'  AS char(1)) AS wCanEdit ,CAST('Y'  AS char(1)) AS wCanSelect FROM dbo.mAgentLang
	UNION SELECT 'AGENTLANG' AS wType, wLangCode AS wCode,ROW_NUMBER() OVER(ORDER BY wLangCode) AS wSeqNo, wEName AS wTitle, 'ENG' AS wLang,CAST(NULL  AS varchar(10)) AS wUserLineGrp,CAST(NULL  AS varchar(10)) AS wDescr ,CAST('N'  AS char(1)) AS wCanEdit ,CAST('Y'  AS char(1)) AS wCanSelect FROM dbo.mAgentLang


		----BPlayCompany
	UNION SELECT 'BPLAYCOMPANY' AS wType, CAST(mc.wCompNo AS varchar(10)) AS wCode,ROW_NUMBER() OVER(ORDER BY mc.wSortSeq) AS wSeqNo, mc.wCName AS wTitle, 'CHN_T' AS wLang,CAST(NULL  AS varchar(10)) AS wUserLineGrp,CAST(NULL  AS varchar(10)) AS wDescr ,CAST('N'  AS char(1)) AS wCanEdit ,CAST('Y'  AS char(1)) AS wCanSelect FROM dbo.mCompany mc 
	INNER JOIN
	(SELECT wCompNo
	FROM dbo.mBPlaySet
	WHERE wExpireDate IS NULL
	GROUP BY wCompNo) Bmc
	ON mc.wCompNo = Bmc.wCompNo

	UNION SELECT 'BPLAYCOMPANY' AS wType, CAST(mc.wCompNo AS varchar(10)) AS wCode,ROW_NUMBER() OVER(ORDER BY mc.wSortSeq) AS wSeqNo, mc.wEName AS wTitle, 'ENG' AS wLang,CAST(NULL  AS varchar(10)) AS wUserLineGrp,CAST(NULL  AS varchar(10)) AS wDescr ,CAST('N'  AS char(1)) AS wCanEdit ,CAST('Y'  AS char(1)) AS wCanSelect FROM dbo.mCompany mc 
	INNER JOIN
	(SELECT wCompNo
	FROM dbo.mBPlaySet
	WHERE wExpireDate IS NULL
	GROUP BY wCompNo) Bmc
	ON mc.wCompNo = Bmc.wCompNo

	UNION SELECT 'OPERATECOMP' AS wType, CAST(mc.RowID AS varchar(14)) AS wCode,ROW_NUMBER() OVER(ORDER BY mc.RowID) AS wSeqNo, mc.wCompCName AS wTitle, 'CHN_T' AS wLang,CAST(NULL  AS varchar(10)) AS wUserLineGrp,CAST(NULL  AS varchar(10)) AS wDescr ,CAST('N'  AS char(1)) AS wCanEdit ,CAST('Y'  AS char(1)) AS wCanSelect FROM cteOperateComp mc WHERE mc.wStatus='O'

	UNION SELECT 'FOREIGNGAMESITE' AS wType, CAST(mc.RowID AS varchar(14)) AS wCode,ROW_NUMBER() OVER(ORDER BY mc.wGameSiteCode) AS wSeqNo, mc.wGameSiteCName AS wTitle, 'CHN_T' AS wLang,CAST(NULL  AS varchar(10)) AS wUserLineGrp,CAST(NULL  AS varchar(10)) AS wDescr ,CAST('N'  AS char(1)) AS wCanEdit ,CAST('Y'  AS char(1)) AS wCanSelect FROM cteForeignGameSite mc

	UNION SELECT 'KeyF2' AS wType, CAST(mc.RowID AS varchar(14)) AS wCode,ROW_NUMBER() OVER(ORDER BY mc.RowID) AS wSeqNo, mc.wValue AS wTitle, 'CHN_T' AS wLang,CAST(NULL  AS varchar(10)) AS wUserLineGrp,CAST(NULL  AS varchar(10)) AS wDescr ,CAST('N'  AS char(1)) AS wCanEdit ,CAST('Y'  AS char(1)) AS wCanSelect FROM dbo.mSysTable mc WHERE mc.wType = 'KeyF2'

	UNION SELECT 'SMSTYPE_AGENT' AS wType, CAST(sms.wSMSGrp AS varchar(50)) AS wCode,ROW_NUMBER() OVER(ORDER BY MAX(sms.wSeq)) AS wSeqNo, sms.wSMSGrp AS wTitle, 'CHN_T' AS wLang,CAST(NULL  AS varchar(10)) AS wUserLineGrp,CAST(NULL  AS varchar(10)) AS wDescr ,CAST('N'  AS char(1)) AS wCanEdit ,CAST('Y'  AS char(1)) AS wCanSelect FROM dbo.mUsrSMSGroup sms WHERE sms.wType = 'AGENT' GROUP BY sms.wSMSGrp

	UNION SELECT 'SMSTYPE_CUST' AS wType, CAST(sms.wSMSGrp AS varchar(50)) AS wCode,ROW_NUMBER() OVER(ORDER BY sms.wSeq) AS wSeqNo, sms.wSMSGrp AS wTitle, 'CHN_T' AS wLang,CAST(NULL  AS varchar(10)) AS wUserLineGrp,CAST(NULL  AS varchar(10)) AS wDescr ,CAST('N'  AS char(1)) AS wCanEdit ,CAST('Y'  AS char(1)) AS wCanSelect FROM dbo.mUsrSMSGroup sms WHERE sms.wType = 'CUST' GROUP BY sms.wSMSGrp,sms.wSeq

	UNION SELECT 'CRMBAR_SPECIAL_RIGHT' AS wType, CAST(mc.wValue AS varchar(50)) AS wCode,ROW_NUMBER() OVER(ORDER BY mc.wValue) AS wSeqNo, mc.wType AS wTitle, 'CHN_T' AS wLang,CAST(NULL  AS varchar(10)) AS wUserLineGrp,CAST(NULL  AS varchar(10)) AS wDescr ,CAST('N'  AS char(1)) AS wCanEdit ,CAST('N'  AS char(1)) AS wCanSelect FROM dbo.mAgentCategory mc WHERE mc.wType = 'CRMBAR_SPECIAL_RIGHT' 
END

GO
