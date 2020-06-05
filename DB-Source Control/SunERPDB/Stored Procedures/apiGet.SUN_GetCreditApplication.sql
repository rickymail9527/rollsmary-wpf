SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetCreditApplication]
(   
	  @pRowID BIGINT,
	  @pUserID BIGINT
)
AS
BEGIN
SET NOCOUNT ON
	--DECLARE @result TABLE(
	--	RowID BIGINT,
	--	CanBeCancelled BIT,
	--	CanBeReviewed BIT,
	--	CanBeApproved BIT,
	--	CreditTranRID BIGINT,
	--	RefNo VARCHAR(30),
	--	CreatedBy BIGINT,
	--	CreatedByName NVARCHAR(30),
	--	AgentCodeIn VARCHAR(14),
	--	AgentCode_Display NVARCHAR(30),
	--	AgentCName NVARCHAR(50),
	--	AgentEName NVARCHAR(40),
	--	AgentNickName NVARCHAR(40),
	--	RecStatus CHAR(1),
	--	CreditType VARCHAR(10),
	--	EffectiveDate DATE,
	--	CreditExpiryDate DATE,
	--	AppliedAmt NUMERIC(18,4),
	--	CurrCode VARCHAR(3),
	--	AppliedReason NVARCHAR(MAX),
	--	ExaminedReason NVARCHAR(MAX),
	--	ExaminedDt DATETIME2(7),
	--	ExaminedBy BIGINT,
	--	ExaminerName NVARCHAR(50),
	--	CurDateTime DATETIME2(7),		
	--	UpdDt DATETIME2(7),
	--	UpdBy BIGINT,
	--	UpdByName NVARCHAR(30),
	--	AppliedBy BIGINT,
	--	AppliedByName NVARCHAR(30),
	--	AppliedDt DATETIME2
	--)
	--SELECT * FROM @result
	DECLARE @sIsReviewer BIT = 0,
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

	DECLARE @sOneDayInMilli BIGINT = 86400000
	DECLARE @sNow				DATETIME2 = dbo.fnUTC8Now()
	SELECT
		cp.RowID,
		CASE WHEN (cp.RecStatus IN ('W', 'P') AND (cp.CreatedBy = @pUserID OR @sIsReviewer = 1)) THEN 1 ELSE 0 END AS CanBeCancelled,
		CASE WHEN cp.RecStatus = 'W' AND @sIsReviewer = 1 THEN 1 ELSE 0 END AS CanBeReviewed,
		CASE WHEN cp.RecStatus = 'P' AND cp.CreatedBy <> @pUserID AND @sIsApprover = 1 THEN 1 ELSE 0 END AS CanBeApproved,
		CASE WHEN cp.CreatedBy = @pUserID AND ((cp.RecStatus = 'R' AND cp.ExaminedDt IS NOT NULL AND DATEDIFF_BIG(millisecond, cp.ExaminedDt, @sNow) <= @sOneDayInMilli) OR (cp.RecStatus = 'T' AND cp.CageDt IS NOT NULL AND DATEDIFF_BIG(millisecond, cp.CageDt, @sNow) <= @sOneDayInMilli)) THEN 1 ELSE 0 END AS CanBeResubmitted,
		CreditTranRID,
		RefNo,
		CreatedBy,
		creator.wUsrId AS CreatedByUsrID,
		creator.wCName AS CreatedByName,
		cp.AgentCodeIn,
		wAgentCode_Display AS AgentCode_Display,
		a.wCName AS AgentCName,
		a.wEName AS AgentEName,
		a.wNickName AS AgentNickName,
		cp.RecStatus,
		CreditType,
		EffectiveDate,
		CreditExpiryDate,
		AppliedAmt,
		CurrCode,
		AppliedReason,
		ExaminedReason,
		ExaminedDt,
		ExaminedBy,
		examiner.wCName AS ExaminerName,
		CageRemark,
		CageDt,
		CageBy,
		cager.wCName AS CagerName,
		CurDateTime,		
		cp.UpdDt,
		cp.UpdBy,
		updator.wCName AS UpdByName,
		AppliedBy,
		appliedBy.wUsrId AS AppliedByUsrID,
		appliedBy.wCName AS AppliedByName,
		AppliedDt,
		cp.NoticeGrp
	FROM
		[dbo].[CreditApplication] cp
	INNER JOIN
		[RollsMary].[dbo].[mAgent] a
	ON cp.AgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] creator
	ON cp.CreatedBy = creator.RowID
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] examiner
	ON cp.ExaminedBy = examiner.RowID
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] updator
	ON cp.UpdBy = updator.RowID
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] appliedBy
	ON cp.AppliedBy = appliedBy.RowID
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] cager
	ON cp.CageBy = cager.RowID
	WHERE
		cp.RowID = @pRowID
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
END
GO
