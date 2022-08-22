SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranCustList]
	--EXEC [spq].[GetPitTranCustList] 0,'','','1000010180'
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
		NickName		NVARCHAR(40),
		NameDisplay		NVARCHAR(100),
		CustRemark		NVARCHAR(500),
		MemberClubNo	VARCHAR(50),
		Lang			VARCHAR(10),
		LangCName		NVARCHAR(20),
		CustType		VARCHAR(20),
		HaveIVR			CHAR(1),
		BirthDate		DATE,
		Photo			VARBINARY(MAX), -- null
		CustomerIDJson	NVARCHAR(MAX)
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
		NickName		NVARCHAR(40),
		NameDisplay		NVARCHAR(100),
		CustRemark		NVARCHAR(500), -- added on 14/05/2019
		MemberClubNo	VARCHAR(50),
		Lang			VARCHAR(10),
		LangCName		NVARCHAR(20),
		CustType		VARCHAR(20),
		HaveIVR			CHAR(1),
		BirthDate		DATE,
		Photo			VARBINARY(MAX),
		CustomerIDJson	NVARCHAR(MAX)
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
			'' AS CustomerIDJson
		FROM dbo.CustomerRelate cr
		INNER JOIN dbo.Customer c
			ON cr.CustomerRID = c.RowID
		LEFT JOIN RollsMary.dbo.mAgentLang mal
			ON mal.wLangCode = c.Lang
		WHERE 
			cr.RecStatus = 'A'
			AND cr.AgentCodeIn = @pAgentCodeIn
		


		
		;WITH cteCustomer AS (
			SELECT
			ci.CustomerRID,
			CAST((SELECT 
			ci.iDType, 
			ci.iDNo 
			FOR JSON PATH) AS NVARCHAR(MAX)) AS CustomerIDJson
			FROM #sCustList AS scl
			INNER JOIN dbo.CustomerID AS ci
				ON ci.CustomerRID = scl.ReferRID
			WHERE 
			ci.RecStatus = 'A'
			AND
			scl.CustType = 'CUST'
			GROUP BY ci.CustomerRID, ci.IDType, ci.IDNo
		)
		UPDATE scl
		SET 
		scl.CustomerIDJson = cc.CustomerIDJson
		FROM #sCustList AS scl
		INNER JOIN cteCustomer cc
			ON cc.CustomerRID = scl.ReferRID
			AND scl.CustType = 'CUST'
			
	
		 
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
		ISNULL(scl.CustomerIDJson , N'') AS CustomerIDJson
	FROM #sCustList scl

	IF OBJECT_ID('tempdb..#sCustList') IS NOT NULL 
		DROP TABLE #sCustList
END



GO
