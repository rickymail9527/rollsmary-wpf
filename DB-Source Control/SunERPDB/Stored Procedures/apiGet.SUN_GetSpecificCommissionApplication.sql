SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROC [apiGet].[SUN_GetSpecificCommissionApplication]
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
	--	SpecificCommissionTranRID BIGINT,
	--	RefNo VARCHAR(30),
	--	CreatedBy BIGINT,
	--	CreatedByName NVARCHAR(30),
	--	AgentCodeIn VARCHAR(14),
	--	AgentCode_Display NVARCHAR(30),
	--	AgentCName NVARCHAR(50),
	--	AgentEName NVARCHAR(40),
	--	AgentNickName NVARCHAR(40),
	--	RecStatus CHAR(1),
	--	SpecificCommissionType VARCHAR(10),
	--	EffectiveDate DATE,
	--	SpecificCommissionExpiryDate DATE,
	--	AppliedAmt NUMERIC(18,4),
	--	CurrCode VARCHAR(3),
	--	AppliedReason NVARCHAR(MAX),
	--	ExaminedReason NVARCHAR(MAX),
	--	ExaminedDt DATETIME2(7),
	--	ExaminedBy BIGINT,
	--	ExaminerName NVARCHAR(50),
	--	CrtTimestamp DATETIME2(7),		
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
			@sIsReadonly BIT = 0,
			@sIsReadCreator BIT = 0,
			@sOneDayInMilli BIGINT,
			@sRollSourceTypeRIDList NVARCHAR(4000),
			@sRollSourceTypeList VARCHAR(8000),
			@sNow DATETIME2
	IF @pUserID IS NOT NULL
	BEGIN
		SET @sOneDayInMilli = 86400000
		SET @sNow = dbo.fnUTC8Now()
		SELECT 
			@sIsReviewer = CASE WHEN @sIsReviewer = 1 OR ApproverType = 'REVIEWER' THEN 1 ELSE 0 END,
			@sIsApprover = CASE WHEN @sIsApprover = 1 OR ApproverType = 'APPROVER' THEN 1 ELSE 0 END,
			@sIsReadonly = CASE WHEN @sIsReadonly = 1 OR ApproverType = 'READONLY' THEN 1 ELSE 0 END,
			@sIsReadCreator = CASE WHEN @sIsReadCreator = 1 OR ApproverType = 'READCREATOR' THEN 1 ELSE 0 END
		FROM 
			Approver 
		WHERE 
			GroupType = 'SPECCOMMAPPLICATION' 
		AND 
			RecStatus = 'A' 
		AND 
			UserID = @pUserID
		AND
			ApproverType IN ('REVIEWER', 'APPROVER', 'READONLY', 'READCREATOR')
	END

	SELECT
		@sRollSourceTypeRIDList = string_agg(scars.RowID, '|'),
		@sRollSourceTypeList = string_agg(scars.RollSourceType, '|')
	FROM
		[dbo].[AgentApplication] aga
	INNER JOIN
		[dbo].[SpecificCommissionApplication] sca
	ON aga.AppRID = sca.RowID
	LEFT JOIN
		[dbo].[SpecificCommissionApplicationRollSource] scars
	ON scars.RefRID = sca.RowID AND scars.RecStatus = 'A'
	WHERE aga.RowID = @pRowID
	
	SELECT
		aga.RowID,
		aga.SubRecType,
		@sRollSourceTypeRIDList AS RollSourceTypeRIDList,
		@sRollSourceTypeList AS RollSourceTypeList,
		CASE WHEN (aga.RecStatus IN ('W', 'P') AND aga.CreatedBy = @pUserID) THEN 1 ELSE 0 END AS CanBeCancelled,
		CASE WHEN aga.RecStatus = 'W' AND @sIsReviewer = 1 THEN 1 ELSE 0 END AS CanBeReviewed,
		CASE WHEN aga.RecStatus = 'P' AND aga.CreatedBy <> @pUserID AND @sIsApprover = 1 THEN 1 ELSE 0 END AS CanBeApproved,
		CASE WHEN aga.CreatedBy = @pUserID AND ((aga.RecStatus = 'R' AND aga.ExaminedDt IS NOT NULL AND DATEDIFF_BIG(millisecond, aga.ExaminedDt, @sNow) <= @sOneDayInMilli) OR (aga.RecStatus = 'T' AND aga.DeptDt IS NOT NULL AND DATEDIFF_BIG(millisecond, aga.DeptDt, @sNow) <= @sOneDayInMilli)) THEN 1 ELSE 0 END AS CanBeResubmitted,
		RefNo,
		aga.CreatedBy,
		creator.wUsrId AS CreatedByUsrID,
		MAX(CONCAT(
                     md.wCName,
                     ' - ',
                     creator.wCName,
                     IIF(
                         (
                             ISNULL(creator.wPrivateTelCountryCode, '') = ''
                             OR ISNULL(creator.wPrivateTel, '') = ''
                         ),
                         '',
                         CONCAT(' (', '+', creator.wPrivateTelCountryCode, '-', creator.wPrivateTel, ')'))
                 ))                       AS CreatedByName,
		aga.AgentCodeIn,
		wAgentCode_Display AS AgentCode_Display,
		a.wCName AS AgentCName,
		a.wEName AS AgentEName,
		ISNULL(a.wNickName, '') AS AgentNickName,
		aga.RecStatus,
		string_agg(scad.RowID, '|') AS DtlRIDList,
		string_agg(scad.MainType, '|') AS MainTypeList,
		string_agg(scad.SubType, '|') AS SubTypeList,
		string_agg(ISNULL(CAST(scad.AppliedAmt AS VARCHAR(23)), ''), '|') AS AppliedAmtList,
		string_agg(ISNULL(scad.CurrCode, ''), '|') AS CurrCodeList,
		string_agg(ISNULL(CAST(scad.ExtraPoint AS VARCHAR(23)), ''), '|') AS ExtraPointList,
		AppliedReason,
		ExaminedReason,
		ExaminedDt,
		ExaminedBy,
		examiner.wCName AS ExaminerName,
		DeptRemark,
		DeptDt,
		DeptBy,
		dept.wCName AS DeptName,
		aga.CrtTimestamp,		
		aga.UpdDt,
		aga.UpdBy,
		updator.wCName AS UpdByName,
		AppliedBy,
		appliedBy.wUsrId AS AppliedByUsrID,
		appliedBy.wCName AS AppliedByName,
		AppliedDt,
		NoticeGrp,
		agid.wTitle AS AgentIdentityStr
	FROM
		[dbo].[AgentApplication] aga
	INNER JOIN
		[dbo].[SpecificCommissionApplication] sca
	ON aga.AppRID = sca.RowID
	LEFT JOIN
		[dbo].[SpecificCommissionApplicationDtl] scad
	ON scad.RefRID = sca.RowID AND scad.RecStatus = 'A'
	INNER JOIN
		[RollsMary].[dbo].[mAgent] a
	ON aga.AgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] creator
	ON aga.CreatedBy = creator.RowID
	LEFT JOIN 
		RollsMary.dbo.mDepartment AS md
	ON md.wCode = creator.wDept AND md.wUserLineGrp = ''
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] examiner
	ON aga.ExaminedBy = examiner.RowID
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] updator
	ON aga.UpdBy = updator.RowID
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] appliedBy
	ON aga.AppliedBy = appliedBy.RowID
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] dept
	ON aga.DeptBy = dept.RowID
	CROSS APPLY RollsMary.dbo.fnGetAgentIdentity(aga.AgentCodeIn) AS fgai
	LEFT JOIN 
		RollsMary.dbo.mLookUp AS agid 
	ON agid.wType = 'AGENTIDENTITY' AND agid.wCode = fgai.wAgentIdentity
	WHERE
		aga.RowID = @pRowID
	AND
		(
			@pUserID IS NULL
		OR
			aga.CreatedBy = @pUserID
		OR
			((@sIsApprover = 1) AND (aga.RecStatus <> 'C' OR aga.AppliedBy IS NOT NULL) AND (@sIsApprover <> 1 OR aga.RecStatus <> 'W'))
		OR
			@sIsReviewer = 1
		OR 
			@sIsReadonly = 1
		OR 
			@sIsReadCreator = 1
		OR
			(aga.RecStatus IN ('M', 'T') AND (@sIsApprover = 1))
		)
	GROUP BY
		aga.RowID,
		aga.SubRecType,
		aga.RecStatus,
		RefNo,
		aga.CreatedBy,
		creator.wUsrId,
		creator.wCName,
		aga.AgentCodeIn,
		wAgentCode_Display,
		a.wCName,
		a.wEName,
		a.wNickName,
		AppliedReason,
		ExaminedReason,
		ExaminedDt,
		ExaminedBy,
		examiner.wCName,
		DeptRemark,
		DeptDt,
		DeptBy,
		dept.wCName,
		aga.CrtTimestamp,		
		aga.UpdDt,
		aga.UpdBy,
		updator.wCName,
		AppliedBy,
		appliedBy.wUsrId,
		appliedBy.wCName,
		AppliedDt,
		NoticeGrp,
		agid.wTitle
END
GO
