SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetCreditApplicationListByStatus]
(   
	  @pUserID BIGINT,
	  @pCreditType VARCHAR(10),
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
	--	CurDateTime DATETIME,
	--	AgentCodeIn VARCHAR(14),
	--	AgentCode_Display NVARCHAR(30),
	--	AgentCName NVARCHAR(50),
	--	AgentEName NVARCHAR(40),
	--	AgentNickName NVARCHAR(40),
	--	AgentAccountType VARCHAR(10),
	--	AgentType VARCHAR(15),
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
	DECLARE @sRecStatusKeys VARCHAR(20),
			@sIsReviewer BIT = 0,
			@sIsApprover BIT = 0,
			@sIsReadonly BIT = 0
	SELECT 
		@sIsReviewer = CASE WHEN @sIsReviewer = 1 OR ApproverType = 'REVIEWER' THEN 1 ELSE 0 END,
		@sIsApprover = CASE WHEN @sIsApprover = 1 OR ApproverType = 'APPROVER' THEN 1 ELSE 0 END,
		@sIsReadonly = CASE WHEN @sIsReadonly = 1 OR ApproverType = 'READONLY' THEN 1 ELSE 0 END
	FROM 
		Approver 
	WHERE 
		GroupType = 'CREDITAPPLICATION' 
	AND 
		RecStatus = 'A' 
	AND 
		UserID = @pUserID
	AND
		ApproverType IN ('REVIEWER', 'APPROVER', 'READONLY')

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
	
	DECLARE @sPagingResult TABLE(
		RowID BIGINT,
		CreditTranRID BIGINT,
		RefNo VARCHAR(30),
		CreatedBy BIGINT,
		CreatedByName NVARCHAR(30),
		RecStatus CHAR(1),
		CreditType VARCHAR(10),
		CurDateTime DATETIME2,
		AgentCodeIn VARCHAR(14),
		AgentCode_Display NVARCHAR(30),
		AgentCName NVARCHAR(50),
		AgentEName NVARCHAR(40),
		AgentNickName NVARCHAR(40),
		AgentAccountType VARCHAR(10),
		AgentType VARCHAR(15),
		CurrCode VARCHAR(3),
		AppliedAmt NUMERIC(18,4),
		AppliedBy BIGINT,
		AppliedByName NVARCHAR(30),
		AppliedDt DATETIME2
	)
	INSERT INTO
		@sPagingResult
	SELECT
		cp.RowID,
		CreditTranRID,
		RefNo,
		CreatedBy,
		u.wCName,
		cp.RecStatus,
		CreditType,
		CurDateTime,
		cp.AgentCodeIn,
		wAgentCode_Display AS AgentCode_Display,
		a.wCName AS AgentCName,
		a.wEName AS AgentEName,
		a.wNickName AS AgentNickName,
		a.wAccountType AS AgentAccountType,
		a.wAgentType AS AgentType,
		CurrCode,
		AppliedAmt,
		AppliedBy,
		appliedBy.wCName AS AppliedByName,
		AppliedDt
	FROM
		[dbo].[CreditApplication] cp
	--INNER JOIN
	--	@sAllowedAgentList aal
	--ON cp.AgentCodeIn = aal.AgentCodeIn
	INNER JOIN
		[RollsMary].[dbo].[mAgent] a
	ON cp.AgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] u
	ON cp.CreatedBy = u.RowID
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] appliedBy
	ON cp.AppliedBy = appliedBy.RowID
	WHERE
		(@sRecStatusKeys = '' OR cp.RecStatus IN (SELECT RecStatusKey FROM @selectedRecStatuses))
	AND
		(ISNULL(@pCreditType, '') = '' OR [CreditType] = @pCreditType)
	AND
		(@sKeywords = '' OR (wAgentCode=@pKeywords Or wAgentCode_Old=@pKeywords Or wAgentCode_Src=@pKeywords OR a.wCName LIKE @sKeywords OR a.wNickName LIKE @sKeywords OR cp.RefNo LIKE @sKeywords))
	AND
	(
			cp.CreatedBy = @pUserID
		OR
			((@sIsApprover = 1 OR @sIsReadonly = 1) AND (cp.RecStatus <> 'C' OR cp.AppliedBy IS NOT NULL) AND (@sIsApprover <> 1 OR cp.RecStatus <> 'W'))
		OR
			@sIsReviewer = 1
		OR
			(cp.RecStatus IN ('M', 'T') AND (@sIsApprover = 1 OR @sIsReadonly = 1))
	)
	ORDER BY CurDateTime DESC, a.wCName
	OFFSET @sStartRow ROWS FETCH NEXT @pPageSize ROWS ONLY

	SELECT
		pr.*,
		al2.LabelTitle AS AgentAccountTypeLabelTitle,
		al2.FontColor AS AgentAccountTypeLabelFontColor,
		al2.BackgroundColor AS AgentAccountTypeLabelBackGroundColor,
		al.LabelTitle AS AgentTypeLabelTitle,
		al.FontColor AS AgentTypeLabelFontColor,
		al.BackgroundColor AS AgentTypeLabelBackgroundColor
	FROM
		@sPagingResult pr
	LEFT JOIN 
		[dbo].[AgentLabel] al
	ON pr.AgentType = al.LabelCode AND al.RecStatus = 'A'
	LEFT JOIN 
		[dbo].[AgentLabel] al2
	ON 'ACCTYPE' + pr.AgentAccountType = al2.LabelCode AND al2.RecStatus = 'A'
END
GO
