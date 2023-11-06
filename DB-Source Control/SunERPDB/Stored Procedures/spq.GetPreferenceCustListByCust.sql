SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPreferenceCustListByCust]	
	@pCompNo			INT=10,
	@pCageCodeIn		VARCHAR(14),
	@pCustType			NVARCHAR(10) = 'OWNER',
	@pAgentCodeIn		VARCHAR(14) = '1000010180'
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
		IDType			VARCHAR(10), -- added on 07/02/2020
		IDNo			VARCHAR(30),
		MemberClubNo	VARCHAR(50),
		Lang			VARCHAR(10),
		LangCName		NVARCHAR(20),
		CustType		VARCHAR(20),
		HaveIVR			CHAR(1),
		Photo			VARBINARY(MAX) -- null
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
		CustRemark		NVARCHAR(500), 
		IDType			VARCHAR(10), 
		IDNo			VARCHAR(30),
		Sex				CHAR(1),
		BirthDate     DATE, 
		Nationality   VARCHAR(3),
		MemberClubNo	VARCHAR(50),
		Lang			VARCHAR(10),
		LangCName		NVARCHAR(20),
		CustType		VARCHAR(20),
		HaveIVR			CHAR(1),
		Photo			VARBINARY(MAX),
		PersonProfileRID	BIGINT,
		AgentCodeDisplay	NVARCHAR(50)
	)

	IF (@pCustType <> 'CUST') BEGIN
	
		;WITH cteDocument AS (
				SELECT  ROW_NUMBER() OVER (PARTITION BY  wRefRID,ed.wRefTable 	ORDER BY ed.wUpdDt DESC ) AS RowNum,
						ed.wFileData,
						wRefRID,
						wRefTable,
						wType,
						wCategory,
						wStatus,
						wSizeType					  
			  FROM  RollsMary_Doc.dbo.eDocument ed
				WHERE
				 ed.wRefTable = 'mAgent'
				AND ed.wType = 'PHOTO'
				AND ed.wCategory = 'AGENT'
				AND ed.wStatus = 'A'
				AND ed.wSizeType = 'M'		
			
		)
		INSERT INTO #sCustList
		(
		    ReferRID,
		    CustomerID,
		    CName,
		    NickName,
		    NameDisplay,
			CustRemark, -- added on 14/05/2019
		    IDType, -- added on 07/02/2020
			IDNo,
			Sex,
			BirthDate,
			Nationality,
			MemberClubNo,
		    Lang,
		    LangCName,
			CustType,
			HaveIVR,
			Photo,
			PersonProfileRID,
			AgentCodeDisplay
		)
		SELECT 
			ma.RowID,
			'' AS CustomerID,
			ma.wCName AS CName,
			ma.wNickName AS NickName,
			ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE ''END,
			'' AS CustRemark, -- NO CustRemark for Agents
			'' AS IDType, -- added on 07/02/2020
			'' AS IDNo,
			ma.wSex   AS Sex,
			ma.wBirthDate AS BirthDate,
			ma.wNationality AS Nationality,
			'' AS MemberClubNo,
			ISNULL(ma.wLang1, '') AS Lang,
			ISNULL(mal.wCName, '') AS LangCName,
			ma.wAuthIdentity,
			CASE WHEN ISNULL(ma.wIVRPwd, '') = '' THEN 'N' ELSE 'Y' END,
			ed.wFileData,
			ISNULL(r.PersonProfileRID, 0) AS PersonProfileRID,
			ISNULL(ma.wAgentCode_Display, '') AS AgentCodeDisplay
		FROM RollsMary.dbo.mAgent ma
		LEFT JOIN RollsMary.dbo.mAgentLang mal
			ON mal.wLangCode = ma.wLang1
		LEFT JOIN cteDocument ed
			ON ma.RowID = ed.wRefRID
			AND ed.wRefTable = 'mAgent'
			AND ed.wType = 'PHOTO'
			AND ed.wCategory = 'AGENT'
			AND ed.wStatus = 'A'
			AND ed.wSizeType = 'M'
			AND ed.RowNum=1
		LEFT JOIN SUNERP.dbo.RelationDtl rdtl ON rdtl.RefTable = 'mAgent' AND rdtl.RefRid = ma.RowID 
		LEFT JOIN SUNERP.dbo.Relation r ON r.RowID = rdtl.RelationRid 
		WHERE 
			ma.wUpLvlAgentCodeIn = @pAgentCodeIn
			AND ma.wType = 'AUTH'
			AND ma.wStatus = 'A'
			AND 
			(
				ma.wAuthIdentity = @pCustType OR 
				(@pCustType = '' AND ma.wAuthIdentity IN ('OWNER', 'BOSS', 'AUTH')))
			AND rdtl.RecStatus <> 'T'
			AND r.RecStatus <> 'T'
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
			IDType,-- added on 07/02/2020
		    IDNo,
			Sex,
			BirthDate,
			Nationality,
			MemberClubNo,
		    Lang,
		    LangCName,
			CustType,
			HaveIVR,
			Photo,
			PersonProfileRID,
			AgentCodeDisplay
		)
		SELECT 
			c.RowID,
			c.CustomerID,
			c.CustName,
			c.NickName,
			c.CustName + CASE WHEN c.NickName <> '' THEN ' (' + c.NickName + ')' ELSE ''END,
			c.CustRemark,
			'', -- added on 07/02/2020
			'',
			c.Sex,
			c.BirthDate,
			c.Nationality,		
			'',				
			c.Lang,
			ISNULL(mal.wCName, '') AS LangCName,
			'CUST',
			'N',
			NULL,
			ISNULL(r.PersonProfileRID, 0) AS PersonProfileRID,
			agent.wAgentCode_Display
		FROM dbo.CustomerRelate cr
		INNER JOIN dbo.Customer c
			ON cr.CustomerRID = c.RowID
		LEFT JOIN RollsMary.dbo.mAgent agent ON agent.wAgentCodeIn = cr.AgentCodeIn
		LEFT JOIN RollsMary.dbo.mAgentLang mal
			ON mal.wLangCode = c.Lang
		LEFT JOIN SUNERP.dbo.RelationDtl rdtl ON rdtl.RefTable = 'Customer' AND rdtl.RefRid = c.RowID
		LEFT JOIN SUNERP.dbo.Relation r ON r.RowID = rdtl.RelationRid
		WHERE 
			cr.RecStatus = 'A'
			AND cr.AgentCodeIn = @pAgentCodeIn
			AND rdtl.RecStatus <> 'T'
			AND r.RecStatus <> 'T'
		
		;WITH cteLastID AS (
			SELECT 
				ci.CustomerRID,
				MAX(ci.CrtTimestamp) AS CrtTimestamp		
			FROM dbo.CustomerID ci
			INNER JOIN #sCustList scl
				ON scl.ReferRID = ci.CustomerRID
			WHERE 
				ci.RecStatus = 'A'
			GROUP BY 
				ci.CustomerRID
		)
		UPDATE scl
		SET 
		scl.IDType = ci.IDType, -- added on 07/02/2020
		scl.IDNo = ci.IDNo
		FROM dbo.CustomerID ci
		INNER JOIN cteLastID cli
			ON cli.CustomerRID = ci.CustomerRID
			AND cli.CrtTimestamp = ci.CrtTimestamp
		INNER JOIN #sCustList scl
			ON scl.ReferRID = ci.CustomerRID
		 
	END
		
	SELECT 
		scl.ReferRID,
        scl.CustomerID,
        scl.CName,
        scl.NickName,
        scl.NameDisplay,
		scl.CustRemark, -- added on 14/05/2019
		scl.IDType, -- added on 07/02/2020
        scl.IDNo,
		scl.Sex,
		scl.BirthDate,
		scl.Nationality,
        scl.MemberClubNo,
        scl.Lang,
        scl.LangCName,
        scl.CustType,
        scl.HaveIVR,
        scl.Photo,
		scl.PersonProfileRID,
		scl.AgentCodeDisplay
	FROM #sCustList scl

	IF OBJECT_ID('tempdb..#sCustList') IS NOT NULL 
		DROP TABLE #sCustList
END



GO
