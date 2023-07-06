SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


-- =============================================
-- Description:	授權人List 
-- =============================================

CREATE PROCEDURE [spq].[GetCreditControl_AgentAuth] (
	--Exec [spq].[GetCreditControl_AgentAuth] '1000010180','AUTH',1,2
	--exec [spq].[GetCreditControl_AgentAuth] '4000029818','',1,10
	@pAgentCodeIn VARCHAR(14),
	@pType VARCHAR(10) = '',
	@pPageNum INT,
	@pPageSize INT
	)
AS
BEGIN
	SET NOCOUNT ON



	DECLARE 
	@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn ,
	@sType VARCHAR(10) = ISNULL(@pType, ''),
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

	/*
    DECLARE @sRtnLst TABLE
    (
    	RowID		BIGINT,
		CName		nvarchar(50), -- 授權人
		EName		nvarchar(40) ,
		Tel			varchar(20), -- 電話 (from RollsMary.dbo.eUsrSMSTel)
		AgentTel    NVARCHAR(150), -- 電話 (from RollsMary.dbo.mAgent-> wTel) -- added on 07/09/2020
		Lang1		varchar(50),
		AuComm		char(1), -- 取佣
		AuStore		char(1), -- 取存碼
		AuIOU		char(1), -- 簽貸款
		IsIVRPw		char(1), -- 密碼
		AuthIdentity nvarchar(50), -- 身份
		LangName	nvarchar(20), -- 語言
		Record		INT,
		AgentCodeIn VARCHAR(14),
		RecordCount	INT
	);
	SELECT * FROM @sRtnLst return
	--*/

	IF (@sType NOT IN ('CHIP', 'IOU'))
		SET @sType = '';

	;WITH cteMAgentList AS (
	SELECT 
	RowID, 
	wAgentCodeIn, 
	wType, 
	wCName, 
	wEName, 
	wLang1, 
	wAuthIdentity, 
	wIVRPwd, 
	wStatus, 
	wAuStoreBook, 
	wUpLvlAgentCodeIn,
	wTel
	FROM RollsMary.dbo.mAgent
	WHERE wType = 'AUTH'
		AND wStatus = 'A'
		AND wUpLvlAgentCodeIn = @sAgentCodeIn
		AND (wAuthIdentity != 'ASSISTANT' and wAuthIdentity != 'MARKETNG' AND wAuthIdentity != 'DIRECTOR')) 
	,cteAuthAccess AS (
		SELECT maaa.wAgentCodeIn,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_COMM') THEN maaa.wValue END), 'N') AS wAuComm,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_IOU') THEN maaa.wValue END), 'N') AS wAuIOU,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_STORE') THEN maaa.wValue END), 'N') AS wAuStore,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_SHOPPING') THEN maaa.wValue END), 'N') AS wAuShopping
		FROM cteMAgentList cml 
		LEFT JOIN RollsMary.dbo.mAgentAuthAccess maaa
			ON cml.wAgentCodeIn = maaa.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mLookUp mlu
			ON maaa.wAuTypeCode = mlu.wCode	AND mlu.wType = 'AG_AUTH_ACCESS'	
		GROUP BY maaa.wAgentCodeIn
	)
	,cteUsrSMSTel AS (
		SELECT 
			a.wAgentCodeIn,
			STRING_AGG(ISNULL(eusmst.wDialCode + CASE WHEN eusmst.wTel IS NULL THEN '' ELSE '-' END + eusmst.wTel, '' ),',') AS wTel
		FROM RollsMary.[dbo].[mAgent] a
		INNER JOIN RollsMary.dbo.eUsrSMSTel eusmst ON eusmst.wAgentCodeIn = a.wAgentCodeIn AND eusmst.wSMSGrp = 'TEL_GRP_TEL' AND eusmst.wStatus <> 'T' ---電話no轉用eUsrSMSTel 22/8/2019
		WHERE
		 a.wType = 'AUTH'
		AND a.wStatus = 'A'
		AND wUpLvlAgentCodeIn = @sAgentCodeIn
		AND (wAuthIdentity != 'ASSISTANT' and wAuthIdentity != 'MARKETNG' AND wAuthIdentity != 'DIRECTOR')
		GROUP BY a.wAgentCodeIn
	), 	tResult AS (
	SELECT a.RowID,		
		ISNULL(a.wCName, '') AS CName,
		ISNULL(a.wEName, '') AS EName,
		ISNULL(eusmst.wTel, '') AS Tel,
		ISNULL(a.wTel, '') AS AgentTel,
		ISNULL(a.wLang1, '') AS Lang1,
		ISNULL(caa.wAuComm, 'N') AS AuComm,
		ISNULL(caa.wAuStore, 'N') AS AuStore,
		ISNULL(caa.wAuIOU, 'N') AS AuIOU,

		CASE WHEN ISNULL(wIVRPwd,'')!= '' THEN 'Y' ELSE 'N' END AS IsIVRPw,
		ISNULL(ml.wTitle, '') AS AuthIdentity,
		ISNULL(al.wCName, '') AS LangName,
		CASE WHEN ISNULL(caa.wAuComm,'') = 'Y' THEN 1 ELSE 0 END  + CASE WHEN ISNULL(caa.wAuStore,'N') = 'Y' THEN 1 ELSE 0 END + CASE WHEN ISNULL(caa.wAuIOU,'N') = 'Y' THEN 1 ELSE 0 END AS Record,
		a.wAgentCodeIn AS AgentCodeIn
	FROM cteMAgentList a
	LEFT JOIN cteAuthAccess caa
		ON caa.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN RollsMary.[dbo].[mAgentLang] al
	ON a.wLang1 = al.wLangCode
	LEFT JOIN RollsMary.dbo.mLookUp ml ON a.wAuthIdentity = ml.wCode AND ml.wType = 'ACCT_AUTHTYPE'
	LEFT JOIN cteUsrSMSTel eusmst ON eusmst.wAgentCodeIn = a.wAgentCodeIn
	WHERE 
		 (
			(
				@sType = 'CHIP'
				AND (
					ISNULL(caa.wAuStore, 'N') = 'Y'
					OR wAuStoreBook = 'Y'
					)
				)
			OR (
				@sType = 'IOU'
				AND ISNULL(caa.wAuIOU, 'N') = 'Y'
				)
			OR @sType = ''
			)
			
			
		),
		 tCount AS (
			SELECT COUNT(*) AS RecordCount FROM tResult
		)
		Select 
		tr.RowID,
        tr.CName,
        tr.EName,
        tr.Tel,
		tr.AgentTel,
        tr.Lang1,
        tr.AuComm,
        tr.AuStore,
        tr.AuIOU,
        tr.IsIVRPw,
        tr.AuthIdentity,
        tr.LangName,
        tr.Record,
        tr.AgentCodeIn,
        tcnt.RecordCount 
		FROM tResult tr, tCount tcnt
		ORDER BY Record DESC
		OFFSET @sPageSize * (@sPageNum - 1) ROWS
		FETCH NEXT @sPageSize ROWS ONLY
END





GO
