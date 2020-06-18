SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetCreditApplicationListForAdmin]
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
	  @pStates VARCHAR(100),
	  @pPage INT,
	  @pPageSize INT,
	  @pOrderByFieldName VARCHAR(20) = NULL,
	  @pIsDesc BIT = 1
)
AS
BEGIN
SET NOCOUNT ON
	DECLARE @sRecStatusKeys VARCHAR(20),
			@sAgentCode NVARCHAR(1000),
		    @sAgentName NVARCHAR(1000),
		    @sRefNo VARCHAR(30),
		    @sCreatorName NVARCHAR(1000),
		    @sAppliedReason NVARCHAR(1000),
			@sOrderByFieldName VARCHAR(20),
			@sIsDesc BIT,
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
	SET @sOrderByFieldName = ISNULL(@pOrderByFieldName, '')
	SET @sIsDesc = @pIsDesc
	IF @sOrderByFieldName = 'UpdDt'
	BEGIN
		SET @sOrderByFieldName = ''
	END
	IF @sIsDesc IS NULL
	BEGIN
		SET @sIsDesc = 1
	END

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

	DECLARE @sStartRow INT
	DECLARE @sKeywords NVARCHAR(MAX)
	SET @sStartRow = (@pPage - 1) * @pPageSize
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
		cp.RowID,
		CreditTranRID,
		RefNo,
		CreatedBy,
		u.wCName AS CreatedByName,
		cp.AppliedReason,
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
		cp.EffectiveDate,
		cp.CreditExpiryDate,
		cp.ExaminedBy,
		examiner.wCName AS ExaminerName,
		cp.UpdBy,
		updator.wCName AS UpdByName,
		cp.UpdDt,
		CASE WHEN cp.CreditTranRID IS NOT NULL AND cp.RecStatus = 'A' THEN 'COMPLETED' 
			WHEN cp.RecStatus IN ('W', 'P', 'R', 'C') THEN '-'
			ELSE 'UNCOMPLETED'
		END AS State,
		AppliedBy,
		appliedBy.wCName AS AppliedByName,
		AppliedDt
	FROM
		[dbo].[CreditApplication] cp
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
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] appliedBy
	ON cp.AppliedBy = appliedBy.RowID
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
	ORDER BY
		CASE WHEN (@sOrderByFieldName = '') AND @sIsDesc = 1 
		THEN cp.UpdDt 
		END DESC,		
		CASE WHEN (@sOrderByFieldName = '') AND @sIsDesc = 0 
		THEN cp.UpdDt 
		END ASC,		
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 0
		THEN
			CASE @sOrderByFieldName 
			WHEN 'RefNo' THEN RefNo 
			WHEN 'CreatedByName' THEN u.wCName
			WHEN 'AppliedReason' THEN AppliedReason
			WHEN 'RecStatus' THEN cp.RecStatus
			WHEN 'CreditType' THEN CreditType
			WHEN 'AgentCode_Display' THEN wAgentCode_Display
			WHEN 'AgentCName' THEN a.wCName
			WHEN 'AgentEName' THEN a.wEName
			WHEN 'AgentNickName' THEN a.wNickName
			WHEN 'ExaminerName' THEN examiner.wCName
			WHEN 'UpdByName' THEN updator.wCName
			WHEN 'AppliedByName' THEN appliedBy.wCName
			WHEN 'State' THEN 
				CASE WHEN cp.CreditTranRID IS NOT NULL AND cp.RecStatus = 'A' THEN 'COMPLETED' 
					WHEN cp.RecStatus IN ('R', 'C') THEN '-'
					ELSE 'UNCOMPLETED'
				END 
			END
		END 
		ASC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 0
		THEN
			CASE @sOrderByFieldName 
			WHEN 'AppliedAmt' THEN AppliedAmt
			END
		END ASC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 0
		THEN
			CASE @sOrderByFieldName 
			WHEN 'CurDateTime' THEN CurDateTime
			WHEN 'EffectiveDate' THEN EffectiveDate
			END
		END ASC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 0
		THEN
			CASE @sOrderByFieldName
				WHEN 'EffectiveDate' THEN CreditExpiryDate
			END
		END ASC,
		CASE WHEN @sIsDesc = 0 AND @sOrderByFieldName <> 'AgentCName' THEN a.wCName END ASC,

		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 1
		THEN
			CASE @sOrderByFieldName 
			WHEN 'RefNo' THEN RefNo 
			WHEN 'CreatedByName' THEN u.wCName
			WHEN 'AppliedReason' THEN AppliedReason
			WHEN 'RecStatus' THEN cp.RecStatus
			WHEN 'CreditType' THEN CreditType
			WHEN 'AgentCode_Display' THEN wAgentCode_Display
			WHEN 'AgentCName' THEN a.wCName
			WHEN 'AgentEName' THEN a.wEName
			WHEN 'AgentNickName' THEN a.wNickName
			WHEN 'ExaminerName' THEN examiner.wCName
			WHEN 'UpdByName' THEN updator.wCName
			WHEN 'AppliedByName' THEN appliedBy.wCName
			WHEN 'State' THEN 
				CASE WHEN cp.CreditTranRID IS NOT NULL AND cp.RecStatus = 'A' THEN 'COMPLETED' 
					WHEN cp.RecStatus IN ('R', 'C') THEN '-'
					ELSE 'UNCOMPLETED'
				END 
			END
		END 
		DESC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 1
		THEN
			CASE @sOrderByFieldName 
			WHEN 'AppliedAmt' THEN AppliedAmt
			END
		END DESC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 1
		THEN
			CASE @sOrderByFieldName 
			WHEN 'CurDateTime' THEN CurDateTime
			WHEN 'EffectiveDate' THEN EffectiveDate
			END
		END DESC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 1
		THEN
			CASE @sOrderByFieldName
				WHEN 'EffectiveDate' THEN CreditExpiryDate
			END
		END DESC,
		CASE WHEN @sIsDesc = 1 AND @sOrderByFieldName <> 'AgentCName' THEN a.wCName END DESC
	OFFSET @sStartRow ROWS FETCH NEXT @pPageSize ROWS ONLY
END
GO
