SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[GetSimilarAgent]
/*
	Description:
	************
	This SP is used to look for any similar Agent account(s) that has/have the same values in either CName or IDType, IDNO or DialCode, Tel

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [roli].[GetSimilarAgent] 'Nick', null, null, '852', Null
	*/
    @pCName			NVARCHAR(50) = NULL,
	@pIDType		VARCHAR(50) = NULL,
	@pIDNo			VARCHAR(50) = NULL,
	@pBirthDate		DATE = NULL,
	@pContactNumJson	NVARCHAR(MAX)

AS
BEGIN
    SET NOCOUNT ON;

	/*
	--  Agent 既eUsrSMSTel RECORD可以多於一個 而且可以唔同電話號碼, 暫時 RESULT SET 既 Tel 只會拎 mAgent.wTel (to be discussed and/or changed)
	DECLARE @sResult TABLE (
		RowID		BIGINT,
		AgentCodeIn VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30), -- null
		AgentNameDisplay	NVARCHAR(110), -- null
		IDType				VARCHAR(50), -- null
		IDNo				VARCHAR(50), -- null
        AuthIdentity		VARCHAR(10), -- null
		Tel					NVARCHAR(150), -- null
		Photo				VARBINARY(MAX) -- null
	)
	*/

	DECLARE
		@sCName			NVARCHAR(50) = @pCName,
		@sIDType		VARCHAR(50) = @pIDType,
		@sIDNo			VARCHAR(50) = @pIDNo,
		@sBirthDate     DATE = @pBirthDate;

	DECLARE @vDataSet_ContactNum TABLE(
		DialCode		VARCHAR(5),
		Tel				VARCHAR(20)
	);

	INSERT INTO @vDataSet_ContactNum
	(
	    DialCode,
	    Tel
	)
	SELECT
		DialCode,
		Tel
	FROM OPENJSON(@pContactNumJson) 
	WITH (			 	  
		DialCode VARCHAR(5) '$.DialCode', 
		Tel VARCHAR(20) '$.Tel'			
	);

	IF @sCName = N'' BEGIN
		SET @sCName = NULL
	END

	IF (@sIDType = '' OR @sIDType = N'') AND (@sIDNo = '' OR @sIDNo = N'') BEGIN
		SET @sIDType = NULL
		SET	@sIDNo = NULL 
	END

	-- For Getting Distinct AgentCode
	CREATE TABLE #sUsrSMSTelList(
		RowID		BIGINT  NOT NULL, -- mAgent's RowID
		AgentCodeIn VARCHAR(14)
	)

	-- #sUsrSMSTelList union result from select AgentCodeIn from magent where (Cname = , IDType = , IDNo =)
	CREATE TABLE #sAgentCodeList(
		RowID		BIGINT NOT NULL,
		AgentCodeIn VARCHAR(14)
	)

	CREATE TABLE #sAgentPhoto (
		wRefRID		BIGINT,
		wFileData	VARBINARY(MAX)
	)

	-- first 
	-- SEARCH WITH @sDialCode and @pTel
	INSERT INTO #sUsrSMSTelList
	(
		RowID,
	    AgentCodeIn
	)
	SELECT 
		DISTINCT
		ma.RowID,
		eust.wAgentCodeIn AS AgentCodeIn
	FROM RollsMary.dbo.eUsrSMSTel eust
	INNER JOIN @vDataSet_ContactNum vdscn 
		ON eust.wDialCode = vdscn.DialCode 
		AND eust.wTel = vdscn.Tel
	INNER JOIN RollsMary.dbo.mAgent ma 
		ON ma.wAgentCodeIn = eust.wAgentCodeIn
	WHERE 
		eust.wSMSGrp ='TEL_GRP_TEL'
		AND ma.wStatus <> 'T'
		AND eust.wStatus <> 'T'


	-- next 
	-- search mAgent with @sIDType and @sIDNo and union results with #sUsrSMSTelList

	--入NAME + DATE
	--SHOW 哂 撞同名/撞同名+同生日既人
	--e.g.:
	--- name: tony ,birthdate: 1996-09-12
	--- name: tony ,birthdate: 1996-09-12
	--- name: tony ,birthdate: NULL
	--- name: tony ,birthdate: 1997-04-12

	;WITH cteAgentList AS(
		SELECT 
			ma.RowID,
			wAgentCodeIn AS AgentCodeIn
		FROM RollsMary.dbo.mAgent ma
		WHERE
			ma.wStatus IN ('A', 'I')
			AND
			(
				(@sCName IS NOT NULL AND ma.wCName = @sCName
				AND (ISNULL(ma.wBirthDate, '') = '' OR ma.wBirthDate = @sBirthDate)) -- 撞NAME + 生日
				OR (@sIDType IS NOT NULL AND @sIDNo IS NOT NULL AND ma.wIDType = @sIDType AND ma.wIDNo = @sIDNo) -- 撞 ID
			) 			

		UNION ALL

		SELECT
			RowID,
			AgentCodeIn
		FROM #sUsrSMSTelList
	)
	INSERT INTO #sAgentCodeList
	(
	    RowID,
		AgentCodeIn
	)
	SELECT DISTINCT -- filter potential duplicates here
		cal.RowID,
		cal.AgentCodeIn
	FROM cteAgentList cal

	-- Del Gen owner
	;WITH cteAgent AS (
		SELECT 
			ma.wAgentCodeIn,
			ma.wCName,
			ma.wIDType,
			ma.wIDNo,
			ma.wBirthDate
		FROM #sAgentCodeList sacl
		INNER JOIN Rollsmary.dbo.mAgent ma
			ON sacl.AgentCodeIn = ma.wAgentCodeIn
		WHERE 
			ma.wType = 'AGENT'
	)
	DELETE sacl
	FROM #sAgentCodeList sacl
	INNER JOIN Rollsmary.dbo.mAgent ma
		ON sacl.AgentCodeIn = ma.wAgentCodeIn
	INNER JOIN cteAgent ca
		ON ca.wAgentCodeIn = ma.wUpLvlAgentCodeIn
		AND ca.wCName = ma.wCName
		AND ca.wBirthDate = ma.wBirthDate
		AND ca.wIDNo = ma.wIDNo
		AND ca.wIDType = ma.wIDType
	WHERE 
		ma.wType = 'AUTH'
		AND ma.wAuthIdentity = 'OWNER'


	-- then 
	-- get photos by #sAgentCodeList's RowID
	-- select the latest small-size photo (if any)
	;WITH cteAgentPhotos AS(
		SELECT
			ROW_NUMBER() OVER(PARTITION BY ed.wRefRID ORDER BY ed.wUpdDt DESC) AS RowNum, 
			ed.wRefRID,
			ed.wFileData
		FROM #sAgentCodeList sacl
		INNER JOIN RollsMary_Doc.dbo.eDocument ed
			ON sacl.RowID = ed.wRefRID
			AND ed.wRefTable = 'mAgent'
			AND ed.wType = 'PHOTO'
			AND ed.wCategory = 'AGENT'
			AND ed.wStatus = 'A'
			AND ed.wSizeType = 'S'
	)
	INSERT INTO #sAgentPhoto
	(
	    wRefRID,
	    wFileData
	)
	SELECT
		sacl.RowID AS wRefRID,
		cap.wFileData
	FROM #sAgentCodeList sacl
	LEFT JOIN cteAgentPhotos cap
		ON sacl.RowID = cap.wRefRID
	WHERE RowNum = 1

	-- result set
	;WITH cteUsrSMSTel AS (
		SELECT 
			sacl.AgentCodeIn,
			ISNULL( STRING_AGG( '+' + eust.wDialCode + ' ' + eust.wTel , ','), '') AS Tel
		FROM #sAgentCodeList sacl
		INNER JOIN RollsMary.dbo.eUsrSMSTel eust
			ON sacl.AgentCodeIn = eust.wAgentCodeIn
			AND eust.wSMSGrp = 'TEL_GRP_TEL'
			AND eust.wStatus <> 'T'
		GROUP BY sacl.AgentCodeIn
	)
	SELECT 
		sacl.RowID,
		ma.wAgentCodeIn AS AgentCodeIn,
		ma.wAgentCode_Display AS AgentCodeDisplay,
		ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END AS AgentNameDisplay,
		ma.wIDType AS IDType,
		ma.wIDNo AS IDNo,
		ma.wAuthIdentity AS AuthIdentity,
		ISNULL(cust.Tel,'') AS Tel,
		ma.wAgentLevel AS AgentLevel,
		sap.wFileData AS Photo
	FROM RollsMary.dbo.mAgent ma
	INNER JOIN #sAgentCodeList sacl
		ON ma.wAgentCodeIn = sacl.AgentCodeIn
	LEFT JOIN #sAgentPhoto sap 
		ON sap.wRefRID = sacl.RowID
	LEFT JOIN cteUsrSMSTel cust 
		ON cust.AgentCodeIn = ma.wAgentCodeIn
	

	
	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL 
		DROP TABLE #sAgentLst

	IF OBJECT_ID('tempdb..#sAgentCodeList') IS NOT NULL 
		DROP TABLE #sAgentCodeList

	IF OBJECT_ID('tempdb..#sAgentPhoto') IS NOT NULL 
		DROP TABLE #sAgentPhoto

	IF OBJECT_ID('tempdb..#sUsrSMSTelList') IS NOT NULL 
		DROP TABLE #sUsrSMSTelList
END
GO
