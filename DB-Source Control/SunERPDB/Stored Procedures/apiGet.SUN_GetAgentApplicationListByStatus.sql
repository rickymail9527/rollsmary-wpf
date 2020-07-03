SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetAgentApplicationListByStatus]
(   
	  @pUserID BIGINT,
	  @pSubRecTypes VARCHAR(500),
	  @pRecStatusKeys VARCHAR(20),
	  @pKeywords NVARCHAR(MAX),
	  @pPage INT,
	  @pPageSize INT
)
AS
BEGIN
SET NOCOUNT ON
	--DECLARE @result TABLE(
	--	RowID BIGINT,
	--	CreditTranRID BIGINT,
	--	RefNo VARCHAR(30),
	--	CreatedBy BIGINT,
	--	CreatedByName NVARCHAR(30),
	--	RecStatus CHAR(1),
	--	CreditType VARCHAR(10),
	--	CrtTimestamp DATETIME,
	--	AgentCodeIn VARCHAR(14),
	--	AgentCode_Display NVARCHAR(30),
	--	AgentCName NVARCHAR(50),
	--	AgentEName NVARCHAR(40),
	--	AgentNickName NVARCHAR(40),
	--	AgentAccountType VARCHAR(10),
	--	AgentType VARCHAR(15),
	--	SubType VARCHAR(30),
	--	Category VARCHAR(30),
	--	CurrCode VARCHAR(3),
	--	AppliedAmt NUMERIC(18,4),
	--	AppliedBy BIGINT,
	--	AppliedByName NVARCHAR(30),
	--	AppliedDt DATETIME2,
	--	AgentAccountTypeLabelTitle NVARCHAR(50),
	--	AgentAccountTypeLabelFontColor VARCHAR(20),
	--	AgentAccountTypeLabelBackGroundColor VARCHAR(20),
	--	AgentTypeLabelTitle NVARCHAR(50),
	--	AgentTypeLabelFontColor VARCHAR(20),
	--	AgentTypeLabelBackgroundColor VARCHAR(20)
	--)
	--SELECT * FROM @result
	DECLARE @sSubRecTypes VARCHAR(500),
			@sRecStatusKeys VARCHAR(20)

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

	DECLARE @sStartRow INT
	DECLARE @sKeywords NVARCHAR(MAX)
	SET @sKeywords = ISNULL(@pKeywords, '')
	SET @sStartRow = (@pPage - 1) * @pPageSize
	IF @sKeywords <> ''
	BEGIN
		SET @sKeywords = '%' + @sKeywords + '%'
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

	;WITH cteResult AS (
		SELECT
			aga.RowID,
			aga.RefNo,
			aga.CreatedBy,
			u.wCName AS CreatedByName,
			aga.RecStatus,
			ISNULL(subRecType.Title, aga.SubRecType) AS SubRecType,
			aga.CrtTimestamp,
			aga.AgentCodeIn,
			wAgentCode_Display AS AgentCode_Display,
			a.wCName AS AgentCName,
			a.wEName AS AgentEName,
			a.wNickName AS AgentNickName,
			a.wAccountType AS AgentAccountType,
			a.wAgentType AS AgentType,
			aga.AppliedBy,
			appliedBy.wCName AS AppliedByName,
			aga.AppliedDt,
			string_agg(al2.LabelTitle, '|') AS AgentAccountTypeLabelTitleList,
			string_agg(al2.FontColor, '|') AS AgentAccountTypeLabelFontColorList,
			string_agg(al2.BackgroundColor, '|') AS AgentAccountTypeLabelBackgroundColorList,
			string_agg(al.LabelTitle, '|') AS AgentTypeLabelTitleList,
			string_agg(al.FontColor, '|') AS AgentTypeLabelFontColorList,
			string_agg(al.BackgroundColor, '|') AS AgentTypeLabelBackgroundColorList
		FROM
			[dbo].[AgentApplication] aga
		INNER JOIN
			[RollsMary].[dbo].[mAgent] a
		ON aga.AgentCodeIn = a.wAgentCodeIn
		LEFT JOIN @sSelectedTypeMapping map
		ON aga.RecType = map.RecType
		LEFT JOIN (
			SELECT 
				a.GroupType,
				SUM(CASE WHEN ApproverType = 'REVIEWER' THEN 1 ELSE 0 END) AS IsReviewer,
				SUM(CASE WHEN ApproverType = 'APPROVER' THEN 1 ELSE 0 END) AS IsApprover,
				SUM(CASE WHEN ApproverType = 'READONLY' THEN 1 ELSE 0 END) AS IsReadOnly
			FROM 
				Approver a
			WHERE 
				(@sSubRecTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedTypeMapping WHERE ApproverGroupType = a.GroupType))
			AND 
				RecStatus = 'A' 
			AND 
				UserID = @pUserID
			AND
				ApproverType IN ('REVIEWER', 'APPROVER', 'READONLY')
			GROUP BY
				a.GroupType
		) approver
		ON map.ApproverGroupType = approver.GroupType
		LEFT JOIN
			dbo.LookUpItem subRecType
		ON subRecType.RecType = 'AGENT_APPLICATION_SUB_REC_TYPE' AND subRecType.RecStatus = 'A' AND aga.SubRecType = subRecType.RecCode
		LEFT JOIN
			[RollsMary].[dbo].[mUsr] u
		ON aga.CreatedBy = u.RowID
		LEFT JOIN
			[RollsMary].[dbo].[mUsr] appliedBy
		ON aga.AppliedBy = appliedBy.RowID
		LEFT JOIN 
			[dbo].[AgentLabel] al
		ON a.wAgentType = al.LabelCode AND al.RecStatus = 'A'
		LEFT JOIN 
			[dbo].[AgentLabel] al2
		ON 'ACCTYPE' + a.wAccountType = al2.LabelCode AND al2.RecStatus = 'A'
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
				((approver.IsApprover > 0 OR approver.IsReadOnly > 0) AND (aga.RecStatus <> 'C' OR aga.AppliedBy IS NOT NULL) AND (approver.IsApprover IS NULL OR approver.IsApprover <= 0 OR aga.RecStatus <> 'W'))
			OR
				approver.IsReviewer > 0
			OR
				(aga.RecStatus IN ('M', 'T') AND (approver.IsApprover > 0 OR approver.IsReadOnly > 0))
		)
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.CreatedBy,
			u.wCName,
			aga.RecStatus,
			subRecType.Title, 
			aga.SubRecType,
			aga.CrtTimestamp,
			aga.AgentCodeIn,
			wAgentCode_Display,
			a.wCName,
			a.wEName,
			a.wNickName,
			a.wAccountType,
			a.wAgentType,
			aga.AppliedBy,
			appliedBy.wCName,
			aga.AppliedDt
	),
	cteCount AS (
		SELECT 
			COUNT(1) AS Total
		FROM
			cteResult
	)
	SELECT
		*
	FROM
		cteResult rst, cteCount
	ORDER BY rst.CrtTimestamp DESC, rst.AgentCName
	OFFSET @sStartRow ROWS FETCH NEXT @pPageSize ROWS ONLY

END
GO
