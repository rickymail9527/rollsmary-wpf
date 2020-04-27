SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProgramCustList]
/*
	Description:
	************
	This SP is used to get cust list for program

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetProgramCustList] '1000010180'

	*/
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
		IDType			VARCHAR(10), -- added on 01/02/2020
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

	DECLARE 
	@sAgentCodeIn		VARCHAR(14) = @pAgentCodeIn;
	
	CREATE TABLE #sCustList (
		ReferRID		BIGINT,
		CustomerID		VARCHAR(14),
		CName			NVARCHAR(50),
		NickName		NVARCHAR(40),
		NameDisplay		NVARCHAR(100),
		CustRemark		NVARCHAR(500), -- added on 14/05/2019
		IDType			VARCHAR(10), -- added on 01/02/2020
		IDNo			VARCHAR(30),
		MemberClubNo	VARCHAR(50),
		Lang			VARCHAR(10),
		LangCName		NVARCHAR(20),
		CustType		VARCHAR(20),
		HaveIVR			CHAR(1),
		Photo			VARBINARY(MAX)
	)


	INSERT INTO #sCustList
	(
		ReferRID,
		CustomerID,
		CName,
		NickName,
		NameDisplay,
		CustRemark,
		IDType,
		IDNo,
		MemberClubNo,
		Lang,
		LangCName,
		CustType,
		HaveIVR,
		Photo
	)
	SELECT 
		c.RowID,
		c.CustomerID,
		c.CustName,
		c.NickName,
		c.CustName + CASE WHEN c.NickName <> '' THEN ' (' + c.NickName + ')' ELSE ''END,
		c.CustRemark,
		'',
		'',
		'',
		c.Lang,
		ISNULL(mal.wCName, '') AS LangCName,
		'CUST',
		'N',
		NULL
	FROM dbo.CustomerRelate cr
	INNER JOIN dbo.Customer c
		ON cr.CustomerRID = c.RowID
	LEFT JOIN RollsMary.dbo.mAgentLang mal
		ON mal.wLangCode = c.Lang
	WHERE 
		cr.RecStatus = 'A'
		AND cr.AgentCodeIn = @pAgentCodeIn
		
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
	scl.IDType = ci.IDType,
	scl.IDNo = ci.IDNo
	
	FROM dbo.CustomerID ci
	INNER JOIN cteLastID cli
		ON cli.CustomerRID = ci.CustomerRID
		AND cli.CrtTimestamp = ci.CrtTimestamp
	INNER JOIN #sCustList scl
		ON scl.ReferRID = ci.CustomerRID


	SELECT 
		scl.ReferRID,
        scl.CustomerID,
        scl.CName,
        scl.NickName,
        scl.NameDisplay,
		scl.CustRemark,
		scl.IDType,
        scl.IDNo,
        scl.MemberClubNo,
        scl.Lang,
        scl.LangCName,
        scl.CustType,
        scl.HaveIVR,
        scl.Photo 
	FROM #sCustList scl

	IF OBJECT_ID('tempdb..#sCustList') IS NOT NULL 
		DROP TABLE #sCustList
END
GO
