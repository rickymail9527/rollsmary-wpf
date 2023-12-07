SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [apiGet].[SUN_GetAgentApplicationTotalByStatus]
(   
	  @pUserID BIGINT,
	  @pSubRecTypes VARCHAR(500),
	  @pRecStatusKeys VARCHAR(20),
	  @pKeywords NVARCHAR(MAX),
	  @pIsOnlyApproverRole BIT OUTPUT
)
AS
BEGIN
SET NOCOUNT ON
	--DECLARE @result TABLE(
	--	RecStatus CHAR(1),
	--	Total INT
	--)
	--SELECT * FROM @result
	--RETURN

	--DECLARE @sAllowedAgentList TABLE(
	--	AgentCodeIn VARCHAR(14)
	--)
	--INSERT INTO
	--	@sAllowedAgentList
	--SELECT [dbo].[fnGetUserFollowedAgentCodeIns] (@pUserID)
	DECLARE @sSubRecTypes VARCHAR(500),
			@sRecStatusKeys VARCHAR(20),
			@sIsApprover BIT,
			@sIsReviewer BIT,
			@sIsReadonly BIT

	SET @sSubRecTypes = ISNULL(@pSubRecTypes, '')
	DECLARE @selectedSubRecTypes TABLE(
		SubRecType VARCHAR(30)
	)
	IF @sSubRecTypes <> ''
	BEGIN
	INSERT INTO
		@selectedSubRecTypes
	SELECT item FROM dbo.fnSplit(@pSubRecTypes,'|') WHERE item <> ''
	END

	SET @sRecStatusKeys = ISNULL(@pRecStatusKeys, '')
	DECLARE @selectedRecStatuses TABLE(
		RecStatusKey CHAR(1)
	)
	IF @sRecStatusKeys <> ''
	BEGIN
	INSERT INTO
		@selectedRecStatuses
	SELECT item FROM dbo.fnSplit(@pRecStatusKeys,'|') WHERE item <> ''
	END

	DECLARE @sSelectedTypeMapping TABLE (
		RecType VARCHAR(30),
		ApproverGroupType VARCHAR(20)
	)
	INSERT INTO
		@sSelectedTypeMapping
	SELECT 
		m.ParentCode, m.RecCode 
	FROM 
		dbo.LookUpItem m
	WHERE
		RecType = 'APPROVER_TYPE_AGA_GRP_TYPE'
	AND
		m.RecStatus = 'A'
	AND
		EXISTS(
			SELECT 
				1 
			FROM 
				dbo.LookUpItem subRecType WITH(NOLOCK)
			INNER JOIN
				dbo.LookUpItem recType WITH(NOLOCK)
			ON
				recType.RecStatus = 'A' AND subRecType.ParentCode = recType.RecCode AND recType.RecType = 'AGENT_APPLICATION_REC_TYPE'
			WHERE
				subRecType.RecStatus = 'A' AND subRecType.RecType = 'AGENT_APPLICATION_SUB_REC_TYPE'
			AND
				(@sSubRecTypes = '' OR EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = subRecType.RecCode))
			AND
				recType.RecCode = m.ParentCode)

	DECLARE @sUserRoles TABLE(
		GroupType VARCHAR(20),
		IsReviewer INT,
		IsApprover INT,
		IsReadOnly INT,
		IsReadCreator INT
	)

	INSERT INTO
		@sUserRoles
	SELECT 
		a.GroupType,
		SUM(CASE WHEN ApproverType = 'REVIEWER' THEN 1 ELSE 0 END) AS IsReviewer,
		SUM(CASE WHEN ApproverType = 'APPROVER' THEN 1 ELSE 0 END) AS IsApprover,
		SUM(CASE WHEN ApproverType = 'READONLY' THEN 1 ELSE 0 END) AS IsReadOnly,
		SUM(CASE WHEN ApproverType = 'READCREATOR' THEN 1 ELSE 0 END) AS IsReadCreator
	FROM 
		Approver a
	WHERE 
		(@sSubRecTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedTypeMapping WHERE ApproverGroupType = a.GroupType))
	AND 
		RecStatus = 'A' 
	AND 
		UserID = @pUserID
	AND
		ApproverType IN ('REVIEWER', 'APPROVER', 'READONLY', 'READCREATOR')
	GROUP BY
		a.GroupType

	SELECT
		@pIsOnlyApproverRole = 1
	FROM 
		@sUserRoles
	WHERE
		IsReadOnly <= 0
	AND
		IsReviewer <= 0
	AND 
		IsReadCreator <= 0
	AND 
		IsApprover > 0

	IF @pIsOnlyApproverRole IS NULL
	BEGIN
		SET @pIsOnlyApproverRole = 0
	END

	IF ISNULL(@pKeywords, '') <> ''
	BEGIN
		DECLARE @sKeywords NVARCHAR(MAX)
		SET @sKeywords = ISNULL(@pKeywords, '')
		IF @sKeywords <> ''
		BEGIN
			SET @sKeywords = '%' + @sKeywords + '%'
		END
	SELECT
		aga.RecStatus,
		COUNT(1) AS Total
	FROM
		[dbo].[AgentApplication] aga
	INNER JOIN
		[RollsMary].[dbo].[mAgent] a
	ON aga.AgentCodeIn = a.wAgentCodeIn
	LEFT JOIN @sSelectedTypeMapping map
	ON aga.RecType = map.RecType
	LEFT JOIN @sUserRoles approver
	ON map.ApproverGroupType = approver.GroupType
	WHERE
		(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
	AND
		(@sRecStatusKeys = '' OR EXISTS(SELECT 1 FROM @selectedRecStatuses WHERE RecStatusKey = aga.RecStatus))
	AND
		(@sKeywords = '' OR (wAgentCode=@pKeywords Or wAgentCode_Old=@pKeywords Or wAgentCode_Src=@pKeywords OR a.wCName LIKE @sKeywords OR a.wNickName LIKE @sKeywords OR aga.RefNo LIKE @sKeywords))
	AND
	(
			aga.CreatedBy = @pUserID
		OR
			((approver.IsApprover > 0) AND (aga.RecStatus <> 'C' OR aga.AppliedBy IS NOT NULL) AND (approver.IsApprover IS NULL OR approver.IsApprover <= 0 OR aga.RecStatus <> 'W'))
		OR
			approver.IsReviewer > 0
		OR 
			approver.IsReadOnly > 0
		OR 
			approver.IsReadCreator > 0
		OR
			(aga.RecStatus IN ('M', 'T') AND (approver.IsApprover > 0))
	)
	GROUP BY
		aga.RecStatus
	END
	ELSE
	BEGIN
	SELECT
		aga.RecStatus,
		COUNT(1) AS Total
	FROM
		[dbo].[AgentApplication] aga
	LEFT JOIN @sSelectedTypeMapping map
	ON aga.RecType = map.RecType
	LEFT JOIN @sUserRoles approver
	ON map.ApproverGroupType = approver.GroupType
	WHERE
		(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
	AND
		(@sRecStatusKeys = '' OR EXISTS(SELECT 1 FROM @selectedRecStatuses WHERE RecStatusKey = aga.RecStatus))
	AND
	(
			aga.CreatedBy = @pUserID
		OR
			((approver.IsApprover > 0) AND (aga.RecStatus <> 'C' OR aga.AppliedBy IS NOT NULL) AND (approver.IsApprover IS NULL OR approver.IsApprover <= 0 OR aga.RecStatus <> 'W'))
		OR
			approver.IsReviewer > 0
		OR 
			approver.IsReadOnly > 0
		OR 
			approver.IsReadCreator > 0
		OR
			(aga.RecStatus IN ('M', 'T') AND (approver.IsApprover > 0))
	)
	GROUP BY
		aga.RecStatus
	END
END
GO
