SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPreferenceCustList]
(
	@pAgentCodeIn    VARCHAR(50)='2800022901',
	@pCustName       NVARCHAR(50)='',
	@pCustType       VARCHAR(20)='apiauth'
	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

/*	
	DECLARE @sResult TABLE (
		RefRID		    BIGINT,
	    RefTable        VARCHAR(50),
		CustomerID		VARCHAR(14),
		CName			NVARCHAR(50),
		Sex				CHAR(1),
		BirthDate       DATE, 
		Nationality     VARCHAR(3),
		Lang			VARCHAR(10),
		LangCName		NVARCHAR(20),
		CustType		VARCHAR(20),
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
		RefRID		    BIGINT,
		RefTable        VARCHAR(50),
		CustomerID		VARCHAR(14),
		CName			NVARCHAR(50),
		Sex				CHAR(1),
		BirthDate       DATE, 
		Nationality     VARCHAR(3),             
		Lang			VARCHAR(10),
		LangCName		NVARCHAR(20),
		CustType		VARCHAR(20),
		Photo			VARBINARY(MAX)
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
		    RefRID,
			RefTable,
		    CustomerID,
		    CName,
			Sex,
		    BirthDate, 
		    Nationality,
		    Lang,
		    LangCName,
			CustType,
			Photo
		)
		SELECT 
			ma.RowID,
			'mAgent' AS RefTable,
			'' AS CustomerID,
			ma.wCName AS CName,
			ma.wSex AS Sex,
			ma.wBirthDate AS BirthDate,
			ma.wNationality AS Nationality,
			ISNULL(ma.wLang1, '') AS Lang,
			ISNULL(mal.wCName, '') AS LangCName,
			ma.wAuthIdentity,
			ed.wFileData		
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
		WHERE 
			(ma.wUpLvlAgentCodeIn = @pAgentCodeIn)
			AND ma.wType = 'AUTH'
			AND ma.wStatus = 'A'
			AND 
			(
				ma.wAuthIdentity = @pCustType OR 
				(@pCustType = 'APIAUTH' AND ma.wAuthIdentity IN ('OWNER', 'BOSS', 'AUTH'))) 
		    AND (ISNULL(@pCustName,'') = '' OR (@pCustName<>'' AND ma.wCName LIKE '%'+ @pCustName +'%'))
	END
	
	IF (@pCustType = 'CUST' OR @pCustType = '') 
	BEGIN
		INSERT INTO #sCustList
		(
		    RefRID,
			RefTable,
		    CustomerID,
		    CName,
			Sex,
		    BirthDate, 
		    Nationality,
		    Lang,
		    LangCName,
			CustType,
			Photo
		)
		SELECT 
			c.RowID,
			'Customer',
			c.CustomerID,
			c.CustName,
            c.Sex,
			c.BirthDate,
			c.Nationality,
			c.Lang,
			ISNULL(mal.wCName, '') AS LangCName,
			'CUST',
			NULL
		FROM dbo.CustomerRelate cr
		INNER JOIN dbo.Customer c
			ON cr.CustomerRID = c.RowID
		LEFT JOIN RollsMary.dbo.mAgentLang mal
			ON mal.wLangCode = c.Lang
		WHERE 
			cr.RecStatus = 'A'
			AND (cr.AgentCodeIn = @pAgentCodeIn)
			AND (ISNULL(@pCustName,'') = '' OR (@pCustName<>'' AND c.CustName LIKE '%'+ @pCustName +'%'))
		
	
		 
	END
		
	SELECT 
		scl.RefRID,
		scl.RefTable,
        scl.CustomerID,
        scl.CName,
        scl.Sex,
	    scl.BirthDate,
		scl.Nationality,
        scl.Lang,
        scl.LangCName,
        scl.CustType,
        scl.Photo 
	FROM #sCustList scl

	IF OBJECT_ID('tempdb..#sCustList') IS NOT NULL 
		DROP TABLE #sCustList
END
GO
