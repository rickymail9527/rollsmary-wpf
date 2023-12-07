SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranCustList]
	--EXEC [spq].[GetPitTranCustList] 0,'','','1000031235'
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14),
	@pCustType			NVARCHAR(10) = '',
	@pAgentCodeIn		VARCHAR(14) = ''

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

/*	
	DECLARE @sResult TABLE (
		ReferRID		BIGINT,
		CustomerID		VARCHAR(14),
		CName			NVARCHAR(50),
		NickName		NVARCHAR(50),
		NameDisplay		NVARCHAR(150),
		CustRemark		NVARCHAR(500),
		MemberClubNo	VARCHAR(50),
		Lang			VARCHAR(10),
		LangCName		NVARCHAR(20),
		CustType		VARCHAR(20),
		HaveIVR			CHAR(1),
		BirthDate		DATE,
		Photo			VARBINARY(MAX), -- null
		Remark			NVARCHAR(500),
		CustomerIDJson	NVARCHAR(MAX),
		IsFullAuth		CHAR(1) -- 全授權人FLAG  (CUST 一定DEFAULT 'N', AUTH 就睇) -- OP#44318 added on 10/11/2021
	)

	SELECT * FROM @sResult
	--*/

	/*
		OWNER	-	戶主 
		BOSS	-	幕老
		AUTH	-	授權人 (網名伙記)
		CUST	-	實名客人
		WALKIN  -	街客
		
	*/
	
	


	CREATE TABLE #sCustList (
		ReferRID		BIGINT,
		CustomerID		VARCHAR(14),
		CName			NVARCHAR(50),
		NickName		NVARCHAR(50),
		NameDisplay		NVARCHAR(150),
		CustRemark		NVARCHAR(500), -- added on 14/05/2019
		MemberClubNo	VARCHAR(50),
		Lang			VARCHAR(10),
		LangCName		NVARCHAR(20),
		CustType		VARCHAR(20),
		HaveIVR			CHAR(1),
		BirthDate		DATE,
		Photo			VARBINARY(MAX),
		Remark			NVARCHAR(500),
		CustomerIDJson	NVARCHAR(MAX)
	)

	CREATE TABLE #sAuthAccess (
		AgentCodeIn		VARCHAR(14),
		wAuComm			CHAR(1), -- 取佣
		wAuStore		CHAR(1), -- 取存碼
		wAuIOU			CHAR(1) -- 簽貸款
	)


	IF (@pCustType <> 'CUST') BEGIN
		INSERT INTO #sCustList
		(
		    ReferRID,
		    CustomerID,
		    CName,
		    NickName,
		    NameDisplay,
			CustRemark, -- added on 14/05/2019
			MemberClubNo,
		    Lang,
		    LangCName,
			CustType,
			HaveIVR,
			BirthDate,
			Photo,
			Remark,
			CustomerIDJson
		)
		SELECT 
			ma.RowID,
			'' AS CustomerID,
			ma.wCName AS CName,
			ma.wNickName AS NickName,
			ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE ''END,
			'' AS CustRemark, -- NO CustRemark for Agents
			'' AS MemberClubNo,
			ISNULL(ma.wLang1, '') AS Lang,
			ISNULL(mal.wCName, '') AS LangCName,
			ma.wAuthIdentity,
			CASE WHEN ISNULL(ma.wIVRPwd, '') = '' THEN 'N' ELSE 'Y' END,
			NULL,
			ed.wFileData,
			'' AS Remark,
			'' AS CustomerIDJson
		FROM RollsMary.dbo.mAgent ma
		LEFT JOIN RollsMary.dbo.mAgentLang mal
			ON mal.wLangCode = ma.wLang1
		LEFT JOIN RollsMary_Doc.dbo.eDocument ed
			ON ma.RowID = ed.wRefRID
			AND ed.wRefTable = 'mAgent'
			AND ed.wType = 'PHOTO'
			AND ed.wCategory = 'AGENT'
			AND ed.wStatus = 'A'
			AND ed.wSizeType = 'S'
		WHERE 
			ma.wUpLvlAgentCodeIn = @pAgentCodeIn
			AND ma.wType = 'AUTH'
			AND ma.wStatus = 'A'
			AND 
			(
				ma.wAuthIdentity = @pCustType OR 
				(@pCustType = '' AND ma.wAuthIdentity IN ('OWNER', 'BOSS', 'AUTH'))) 
	END

	-- OP#44318 added on 10/11/2021
	INSERT INTO #sAuthAccess
	(
	    AgentCodeIn,
	    wAuComm,
	    wAuStore,
	    wAuIOU
	)
	SELECT
	maaa.wAgentCodeIn AS AgentCodeIn,
	ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_COMM') THEN maaa.wValue END), 'N') AS wAuComm,
	ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_STORE') THEN maaa.wValue END), 'N') AS wAuStore,
	ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_IOU') THEN maaa.wValue END), 'N') AS wAuIOU
	FROM RollsMary.dbo.mLookUp mlu
	LEFT JOIN RollsMary.dbo.mAgentAuthAccess maaa
		ON maaa.wAuTypeCode = mlu.wCode
	LEFT JOIN #sCustList AS scl
		ON CAST(scl.ReferRID AS VARCHAR(14)) = maaa.wAgentCodeIn
	WHERE 
	mlu.wType = 'AG_AUTH_ACCESS'
	AND mlu.wCode IN ('AU_COMM', 'AU_IOU', 'AU_STORE')
	AND scl.CustType = 'AUTH'
	GROUP BY maaa.wAgentCodeIn


	--SELECT * FROM #sCustList AS scl
	--SELECT
 --   * FROM #sAuthAccess

	
	IF (@pCustType = 'CUST' OR @pCustType = '') 
	BEGIN
		INSERT INTO #sCustList
		(
		    ReferRID,
		    CustomerID,
		    CName,
		    NickName,
		    NameDisplay,
			CustRemark,
			MemberClubNo,
		    Lang,
		    LangCName,
			CustType,
			HaveIVR,
			BirthDate,
			Photo,
			Remark,
			CustomerIDJson
		)
		SELECT 
			c.RowID,
			c.CustomerID,
			c.CustName,
			c.NickName,
			c.CustName + CASE WHEN c.NickName <> '' THEN ' (' + c.NickName + ')' ELSE ''END,
			c.CustRemark,
			'',
			c.Lang,
			ISNULL(mal.wCName, '') AS LangCName,
			'CUST',
			'N',
			c.BirthDate,
			NULL,
			c.Remark,
			'' AS CustomerIDJson
		FROM dbo.CustomerRelate cr
		INNER JOIN dbo.Customer c
			ON cr.CustomerRID = c.RowID
		LEFT JOIN RollsMary.dbo.mAgentLang mal
			ON mal.wLangCode = c.Lang
		WHERE 
			cr.RecStatus = 'A'
			AND cr.AgentCodeIn = @pAgentCodeIn
		
		-- 
	
		;WITH cteTmpCustomerIDList AS (
			SELECT 			
				scl.ReferRID AS CustomerRID, 
				(SELECT cid.IDType AS iDType, cid.IDNo AS iDNo FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS CustomerIDJson
			FROM #sCustList scl 
			INNER JOIN dbo.CustomerID cid
				ON cid.CustomerRID = scl.ReferRID 		
			WHERE 
				scl.CustType = 'CUST'
				AND 
				cid.RecStatus = 'A'
			GROUP BY 
				scl.ReferRID, cid.IDType, cid.IDNo
		),
		cteCustomerIDList as (
			SELECT 
				ccl.CustomerRID,
				STRING_AGG(ccl.CustomerIDJson, ',') AS CustomerIDJson
			FROM cteTmpCustomerIDList ccl
			GROUP BY ccl.CustomerRID
		)
		UPDATE scl
		SET 
			scl.CustomerIDJson = '[' + ccil.CustomerIDJson + ']'
		FROM #sCustList AS scl
		INNER JOIN cteCustomerIDList ccil
			ON ccil.CustomerRID = scl.ReferRID
		WHERE
			scl.CustType = 'CUST'
		
			
	
		 
	END
		
	SELECT 
		scl.ReferRID,
        scl.CustomerID,
        scl.CName,
        scl.NickName,
        scl.NameDisplay,
		scl.CustRemark, -- added on 14/05/2019
        scl.MemberClubNo,
        scl.Lang,
        scl.LangCName,
        scl.CustType,
        scl.HaveIVR,
		scl.BirthDate,
        scl.Photo,
		scl.Remark,
		ISNULL(scl.CustomerIDJson , N'') AS CustomerIDJson,
		-- 有 **取佣, 取存碼, 簽貸款** 權限之授權人為全授權
		-- OP#44318 added on 10/11/2021
		CASE 
			WHEN ISNULL(saa.wAuComm, 'N') = 'Y' AND  ISNULL(saa.wAuStore, 'N') = 'Y' AND ISNULL(saa.wAuIOU, 'N') = 'Y'
			THEN 'Y'
			ELSE 'N'
		END AS IsFullAuth 
	FROM #sCustList scl
	LEFT JOIN #sAuthAccess AS saa
	ON CAST(scl.ReferRID AS VARCHAR(14)) = saa.AgentCodeIn
		AND scl.CustType = 'AUTH'
	

	IF OBJECT_ID('tempdb..#sCustList') IS NOT NULL 
		DROP TABLE #sCustList
	IF OBJECT_ID('tempdb..#sAuthAccess') IS NOT NULL 
		DROP TABLE #sAuthAccess
		
END



GO
