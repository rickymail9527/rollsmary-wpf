SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetCreditApplicationTotalForAdmin]
(   
	  @pUserID BIGINT,
	  @pAgentCode NVARCHAR(1000),
	  @pAgentName NVARCHAR(1000),
	  @pCreditType VARCHAR(10),
	  @pRefNo VARCHAR(30),
	  @pAppliedAmtMin numeric(18, 4),
	  @pAppliedAmtMax numeric(18, 4),
	  @pEffectiveDate Date,
	  @pCreditExpiryDate Date,
	  @pCreatorName NVARCHAR(1000),
	  @pAppliedReason NVARCHAR(1000),
	  @pRecStatusKeys VARCHAR(20),
	  @pStates VARCHAR(100)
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
			@sAgentCode NVARCHAR(1000),
			@sAgentName NVARCHAR(1000),
			@sRefNo VARCHAR(30),
			@sCreatorName NVARCHAR(1000),
			@sAppliedReason NVARCHAR(1000),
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

	SET @sAgentCode = ISNULL(@pAgentCode, '')
	SET @sAgentName = ISNULL(@pAgentName, '')
	SET @sRefNo = ISNULL(@pRefNo, '')
	SET @sCreatorName = ISNULL(@pCreatorName, '')
	SET @sAppliedReason = ISNULL(@pAppliedReason, '')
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

	DECLARE @selectedStates TABLE(
		State VARCHAR(20)
	)
	IF @pStates <> ''
	BEGIN
	INSERT INTO
		@selectedStates
	SELECT item FROM dbo.fnSplit(@pStates,'|') WHERE item <> ''
	END
	DECLARE @sStateUncompletedIncluded BIT = 0,
		 @sStateCompletedIncluded BIT = 0,
		  @sStateFailIncluded BIT = 0;
	IF EXISTS(SELECT 1 FROM @selectedStates WHERE State = 'UNCOMPLETED')
	BEGIN
		SET @sStateUncompletedIncluded = 1
	END
	IF EXISTS(SELECT 1 FROM @selectedStates WHERE State = 'COMPLETED')
	BEGIN
		SET @sStateCompletedIncluded = 1
	END
	IF EXISTS(SELECT 1 FROM @selectedStates WHERE State = '-')
	BEGIN
		SET @sStateFailIncluded = 1
	END

	IF @sAgentName <> ''
	BEGIN
		SET @sAgentName = '%' + @sAgentName + '%'
	END
	IF @sRefNo <> ''
	BEGIN
		SET @sRefNo = '%' + @sRefNo + '%'
	END
	IF @sCreatorName <> ''
	BEGIN
		SET @sCreatorName = '%' + @sCreatorName + '%'
	END
	IF @sAppliedReason <> ''
	BEGIN
		SET @sAppliedReason = '%' + @sAppliedReason + '%'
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
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] u
	ON cp.CreatedBy = u.RowID
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] examiner
	ON cp.ExaminedBy = examiner.RowID
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] updator
	ON cp.UpdBy = updator.RowID
	WHERE
		(@sRecStatusKeys = '' OR cp.RecStatus IN (SELECT RecStatusKey FROM @selectedRecStatuses))
	AND (
			(@pEffectiveDate IS NULL AND @pCreditExpiryDate IS NULL)
		OR
			(@pEffectiveDate IS NOT NULL AND (cp.EffectiveDate >= @pEffectiveDate OR cp.CreditExpiryDate >= @pEffectiveDate) AND (@pCreditExpiryDate IS NULL OR cp.EffectiveDate <= @pCreditExpiryDate))
		OR
			(@pCreditExpiryDate IS NOT NULL AND (cp.CreditExpiryDate IS NULL OR cp.CreditExpiryDate <= @pCreditExpiryDate OR cp.EffectiveDate <= @pCreditExpiryDate) AND (@pEffectiveDate IS NULL OR cp.CreditExpiryDate >= @pEffectiveDate))
	)
	AND
		(@pAppliedAmtMin IS NULL OR cp.AppliedAmt >= @pAppliedAmtMin)
	AND
		(@pAppliedAmtMax IS NULL OR cp.AppliedAmt <= @pAppliedAmtMax)
	AND
		(ISNULL(@pCreditType, '') = '' OR [CreditType] = @pCreditType)
	AND
		(@sAgentCode = '' OR (wAgentCode = @pAgentCode Or wAgentCode_Old = @pAgentCode Or wAgentCode_Src = @pAgentCode))
	AND
		(@sAgentName = '' OR (a.wCName LIKE @sAgentName OR a.wNickName LIKE @sAgentName))
	AND
		(@sRefNo = '' OR cp.RefNo LIKE @sRefNo)
	AND
		(@sCreatorName = '' OR (u.wCName LIKE @sCreatorName OR u.wCName LIKE @sCreatorName OR u.wNickName LIKE @sCreatorName))
	AND
		(@sAppliedReason = '' OR cp.AppliedReason LIKE @sAppliedReason)
	AND
		(ISNULL(@pStates, '') = '' 
		OR 
			(cp.CreditTranRID IS NOT NULL AND cp.RecStatus = 'A' AND @sStateCompletedIncluded = 1)
		OR
			(cp.RecStatus IN ('R', 'C') AND @sStateFailIncluded = 1)
		OR
			(((cp.CreditTranRID IS NULL AND cp.RecStatus = 'A') OR cp.RecStatus = 'P') AND @sStateUncompletedIncluded = 1)
		)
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
GO
