SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetCreditApplicationTotalByStatus]
(   
	  @pUserID BIGINT,
	  @pCreditType VARCHAR(10),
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

	SET @pIsOnlyApproverRole = CASE WHEN @sIsApprover = 1 AND @sIsReadonly = 0 AND @sIsReviewer = 0 THEN 1 ELSE 0 END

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

	IF ISNULL(@pKeywords, '') <> ''
	BEGIN
		DECLARE @sKeywords NVARCHAR(MAX)
		SET @sKeywords = ISNULL(@pKeywords, '')
		IF @sKeywords <> ''
		BEGIN
			SET @sKeywords = '%' + @sKeywords + '%'
		END
	SELECT
		RecStatus,
		COUNT(1) AS Total
	FROM
		[dbo].[CreditApplication] cp
	--INNER JOIN
	--	@sAllowedAgentList aal
	--ON cp.AgentCodeIn = aal.AgentCodeIn
	INNER JOIN
		[RollsMary].[dbo].[mAgent] a
	ON cp.AgentCodeIn = a.wAgentCodeIn
	WHERE
		(@sRecStatusKeys = '' OR cp.RecStatus IN (SELECT RecStatusKey FROM @selectedRecStatuses))
	AND
		(ISNULL(@pCreditType, '') = '' OR [CreditType] = @pCreditType)
	AND
		(wAgentCode=@pKeywords Or wAgentCode_Old=@pKeywords Or wAgentCode_Src=@pKeywords OR a.wCName LIKE @sKeywords OR a.wNickName LIKE @sKeywords OR cp.RefNo LIKE @sKeywords)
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
	GROUP BY
		RecStatus
	END
	ELSE
	BEGIN
	SELECT
		RecStatus,
		COUNT(1) AS Total
	FROM
		[dbo].[CreditApplication] cp
	--INNER JOIN
	--	@sAllowedAgentList aal
	--ON cp.AgentCodeIn = aal.AgentCodeIn
	WHERE
		(@sRecStatusKeys = '' OR cp.RecStatus IN (SELECT RecStatusKey FROM @selectedRecStatuses))
	AND
		(ISNULL(@pCreditType, '') = '' OR [CreditType] = @pCreditType)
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
	GROUP BY
		RecStatus
	END
END
GO
