SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetAgentApplicationListForAdmin]
(   
	  @pUserID BIGINT,
	  @pAgentCode NVARCHAR(1000),
	  @pAgentName NVARCHAR(1000),
	  @pSubRecTypes VARCHAR(500),
	  @pMainTypes VARCHAR(1000),
	  @pSubTypes VARCHAR(1000),
	  @pRefNo VARCHAR(30),
	  @pAppliedAmtMin numeric(18, 4),
	  @pAppliedAmtMax numeric(18, 4),
	  @pAppliedQuantityMin INT,
	  @pAppliedQuantityMax INT,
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
	DECLARE @sSubRecTypes VARCHAR(500),
			@sMainTypes VARCHAR(1000),
			@sSubTypes VARCHAR(1000),
			@sRecStatusKeys VARCHAR(20),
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

	SET @sSubRecTypes = ISNULL(@pSubRecTypes, '')
	SET @sMainTypes = ISNULL(@pMainTypes, '')
	SET @sSubTypes = ISNULL(@pSubTypes, '')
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

	DECLARE @selectedSubRecTypes TABLE(
		SubRecType VARCHAR(30)
	)
	IF @sSubRecTypes <> ''
	BEGIN
	INSERT INTO
		@selectedSubRecTypes
	SELECT item FROM dbo.fnSplit(@pSubRecTypes,'|') WHERE item <> ''
	END

	DECLARE @selectedMainTypes TABLE(
		MainType VARCHAR(30)
	)
	IF @sMainTypes <> ''
	BEGIN
	INSERT INTO
		@selectedMainTypes
	SELECT item FROM dbo.fnSplit(@pMainTypes,'|') WHERE item <> ''
	END

	DECLARE @selectedSubTypes TABLE(
		SubType VARCHAR(30)
	)
	IF @sSubTypes <> ''
	BEGIN
	INSERT INTO
		@selectedSubTypes
	SELECT item FROM dbo.fnSplit(@pSubTypes,'|') WHERE item <> ''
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


	;WITH cteAllApplications AS (
		SELECT
			aga.RowID,
			aga.RefNo,
			aga.RecStatus,
			aga.AgentCodeIn,
			aga.CreatedBy,
			aga.CrtTimestamp,
			aga.AppliedBy,
			aga.AppliedDt,
			aga.AppliedReason,
			aga.UpdBy,
			aga.UpdDt,
			aga.ExaminedBy,
			aga.ExaminedDt,
			aga.SubRecType,
			STRING_AGG(ISNULL(dtlMainType.Title, aad.MainType), ', ') AS MainTypeList,
			STRING_AGG(ISNULL(dtlSubType.Title, aad.SubType), ', ') AS SubTypeList,
			NULL AS AppliedAmtList,
			NULL AS CurrCodeList,
			NULL AS CreditExpiryDate,
			NULL AS QuantityList,
			NULL AS TranRID
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[AccountApplication] aa
		ON
			aga.RecType = 'ACCOUNT_APP' AND aga.AppRID = aa.RowID
		INNER JOIN
			[dbo].[AccountApplicationDtl] aad
		ON aad.RefRID = aa.RowID AND aad.RecStatus = 'A'
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'ACCOUNT_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND aad.MainType = dtlMainType.RecCode
		LEFT JOIN
			dbo.LookUpItem dtlSubType
		ON dtlSubType.RecType = 'ACCOUNT_APP_SUB_TYPE' AND dtlSubType.RecStatus = 'A' AND aad.SubType = dtlSubType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		AND
			(@sMainTypes = '' OR EXISTS(SELECT 1 FROM @selectedMainTypes WHERE MainType = aad.MainType))
		AND
			(@sSubTypes = '' OR EXISTS(SELECT 1 FROM @selectedSubTypes WHERE SubType = aad.SubType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecStatus,
			aga.AgentCodeIn,
			aga.CreatedBy,
			aga.CrtTimestamp,
			aga.AppliedBy,
			aga.AppliedDt,
			aga.AppliedReason,
			aga.UpdBy,
			aga.UpdDt,
			aga.ExaminedBy,
			aga.ExaminedDt,
			aga.SubRecType

		UNION ALL

		SELECT
			aga.RowID,
			aga.RefNo,
			aga.RecStatus,
			aga.AgentCodeIn,
			aga.CreatedBy,
			aga.CrtTimestamp,
			aga.AppliedBy,
			aga.AppliedDt,
			aga.AppliedReason,
			aga.UpdBy,
			aga.UpdDt,
			aga.ExaminedBy,
			aga.ExaminedDt,
			aga.SubRecType,
			STRING_AGG(ISNULL(dtlMainType.Title, cad.MainType), ', ') AS MainTypeList,
			STRING_AGG(ISNULL(dtlSubType.Title, cad.SubType), ', ') AS SubTypeList,
			CAST(cp.AppliedAmt AS VARCHAR(23)) AS AppliedAmtList,
			cp.CurrCode AS CurrCodeList,
			cp.CreditExpiryDate,
			NULL AS QuantityList,
			cp.CreditTranRID AS TranRID
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[CreditApplication] cp
		ON
			aga.RecType = 'CREDIT_APP' AND aga.AppRID = cp.RowID
		INNER JOIN
			[dbo].[CreditApplicationDtl] cad
		ON cad.RefRID = cp.RowID AND cad.RecStatus = 'A'
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON ((aga.SubRecType = 'CREDIT_LONG_APP' AND dtlMainType.RecType = 'CREDIT_APP_LONG_MAIN_TYPE')
				OR (aga.SubRecType = 'CREDIT_TEMP_APP' AND dtlMainType.RecType = 'CREDIT_APP_TEMP_MAIN_TYPE'))
			AND dtlMainType.RecStatus = 'A' AND cad.MainType = dtlMainType.RecCode
		LEFT JOIN
			dbo.LookUpItem dtlSubType
		ON aga.SubRecType = 'CREDIT_LONG_APP' AND dtlSubType.RecType = 'CREDIT_APP_LONG_SUB_TYPE' AND dtlSubType.RecStatus = 'A' AND cad.SubType = dtlSubType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		AND
			(@sMainTypes = '' OR EXISTS(SELECT 1 FROM @selectedMainTypes WHERE MainType = cad.MainType))
		AND
			(@sSubTypes = '' OR EXISTS(SELECT 1 FROM @selectedSubTypes WHERE SubType = cad.SubType))
		AND
			(
				@pCreditExpiryDate IS NULL
			OR
				cp.CreditExpiryDate IS NULL 
			OR 
				cp.CreditExpiryDate <= @pCreditExpiryDate
			)
		AND
			(@pAppliedAmtMin IS NULL OR cp.AppliedAmt >= @pAppliedAmtMin)
		AND
			(@pAppliedAmtMax IS NULL OR cp.AppliedAmt <= @pAppliedAmtMax)
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecStatus,
			aga.AgentCodeIn,
			aga.CreatedBy,
			aga.CrtTimestamp,
			aga.AppliedBy,
			aga.AppliedDt,
			aga.AppliedReason,
			aga.UpdBy,
			aga.UpdDt,
			aga.ExaminedBy,
			aga.ExaminedDt,
			aga.SubRecType,
			cp.AppliedAmt,
			cp.CurrCode,
			cp.CreditExpiryDate,
			cp.CreditTranRID

		UNION ALL

		SELECT
			aga.RowID,
			aga.RefNo,
			aga.RecStatus,
			aga.AgentCodeIn,
			aga.CreatedBy,
			aga.CrtTimestamp,
			aga.AppliedBy,
			aga.AppliedDt,
			aga.AppliedReason,
			aga.UpdBy,
			aga.UpdDt,
			aga.ExaminedBy,
			aga.ExaminedDt,
			aga.SubRecType,
			STRING_AGG(ISNULL(dtlMainType.Title, pad.MainType), ', ') AS MainTypeList,
			NULL AS SubTypeList,
			string_agg(pad.AppliedAmt, '|') AS AppliedAmtList,
			STRING_AGG(pad.CurrCode, '|') AS CurrCodeList,
			NULL AS CreditExpiryDate,
			NULL AS QuantityList,
			NULL AS TranRID
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[PenaltyApplication] pa
		ON aga.SubRecType = 'PENALTY_APP' AND aga.AppRID = pa.RowID
		INNER JOIN
			[dbo].[PenaltyApplicationDtl] pad
		ON pad.RefRID = pa.RowID AND pad.RecStatus = 'A'
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'PENALTY_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND pad.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		AND
			(@sMainTypes = '' OR EXISTS(SELECT 1 FROM @selectedMainTypes WHERE MainType = pad.MainType))
		AND
			(@pAppliedAmtMin IS NULL OR pad.AppliedAmt >= @pAppliedAmtMin)
		AND
			(@pAppliedAmtMax IS NULL OR pad.AppliedAmt <= @pAppliedAmtMax)
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecStatus,
			aga.AgentCodeIn,
			aga.CreatedBy,
			aga.CrtTimestamp,
			aga.AppliedBy,
			aga.AppliedDt,
			aga.AppliedReason,
			aga.UpdBy,
			aga.UpdDt,
			aga.ExaminedBy,
			aga.ExaminedDt,
			aga.SubRecType
		
		UNION ALL

		SELECT
			aga.RowID,
			aga.RefNo,
			aga.RecStatus,
			aga.AgentCodeIn,
			aga.CreatedBy,
			aga.CrtTimestamp,
			aga.AppliedBy,
			aga.AppliedDt,
			aga.AppliedReason,
			aga.UpdBy,
			aga.UpdDt,
			aga.ExaminedBy,
			aga.ExaminedDt,
			aga.SubRecType,
			STRING_AGG(ISNULL(dtlMainType.Title, sad.MainType), ', ') AS MainTypeList,
			NULL AS SubTypeList,
			NULL AS AppliedAmtList,
			NULL AS CurrCodeList,
			NULL AS CreditExpiryDate,
			STRING_AGG(sad.Quantity, '|') AS QuantityList,
			NULL AS TranRID
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[ShareApplication] sa
		ON
			aga.SubRecType = 'SHARE_APP' AND aga.AppRID = sa.RowID
		INNER JOIN
			[dbo].[ShareApplicationDtl] sad
		ON sad.RefRID = sa.RowID AND sad.RecStatus = 'A'
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'SHARE_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND sad.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		AND
			(@sMainTypes = '' OR EXISTS(SELECT 1 FROM @selectedMainTypes WHERE MainType = sad.MainType))
		AND
			(@pAppliedQuantityMin IS NULL OR sad.Quantity >= @pAppliedQuantityMin)
		AND
			(@pAppliedQuantityMax IS NULL OR sad.Quantity <= @pAppliedQuantityMax)
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecStatus,
			aga.AgentCodeIn,
			aga.CreatedBy,
			aga.CrtTimestamp,
			aga.AppliedBy,
			aga.AppliedDt,
			aga.AppliedReason,
			aga.UpdBy,
			aga.UpdDt,
			aga.ExaminedBy,
			aga.ExaminedDt,
			aga.SubRecType

		UNION ALL

		SELECT
			aga.RowID,
			aga.RefNo,
			aga.RecStatus,
			aga.AgentCodeIn,
			aga.CreatedBy,
			aga.CrtTimestamp,
			aga.AppliedBy,
			aga.AppliedDt,
			aga.AppliedReason,
			aga.UpdBy,
			aga.UpdDt,
			aga.ExaminedBy,
			aga.ExaminedDt,
			aga.SubRecType,
			STRING_AGG(ISNULL(dtlMainType.Title, pad.MainType), ', ') AS MainTypeList,
			STRING_AGG(ISNULL(dtlSubType.Title, pad.SubType), ', ') AS SubTypeList,
			string_agg(pad.AppliedAmt, '|') AS AppliedAmtList,
			STRING_AGG(pad.CurrCode, '|') AS CurrCodeList,
			NULL AS CreditExpiryDate,
			NULL AS Quantity,
			NULL AS TranRID
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[PointApplication] pa
		ON aga.SubRecType = 'POINT_APP' AND aga.AppRID = pa.RowID
		INNER JOIN
			[dbo].[PointApplicationDtl] pad
		ON pad.RefRID = pa.RowID AND pad.RecStatus = 'A'
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'POINT_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND pad.MainType = dtlMainType.RecCode
		LEFT JOIN
			dbo.LookUpItem dtlSubType
		ON dtlSubType.RecType = 'POINT_APP_SUB_TYPE' AND dtlSubType.RecStatus = 'A' AND pad.SubType = dtlSubType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		AND
			(@sMainTypes = '' OR EXISTS(SELECT 1 FROM @selectedMainTypes WHERE MainType = pad.MainType))
		AND
			(@sSubTypes = '' OR EXISTS(SELECT 1 FROM @selectedSubTypes WHERE MainType = pad.SubType))
		AND
			(@pAppliedAmtMin IS NULL OR pad.AppliedAmt >= @pAppliedAmtMin)
		AND
			(@pAppliedAmtMax IS NULL OR pad.AppliedAmt <= @pAppliedAmtMax)
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecStatus,
			aga.AgentCodeIn,
			aga.CreatedBy,
			aga.CrtTimestamp,
			aga.AppliedBy,
			aga.AppliedDt,
			aga.AppliedReason,
			aga.UpdBy,
			aga.UpdDt,
			aga.ExaminedBy,
			aga.ExaminedDt,
			aga.SubRecType
	),
	cteResult AS (
		SELECT
			aga.RowID,
			aga.TranRID,
			aga.RefNo,
			aga.CreatedBy,
			u.wCName AS CreatedByName,
			aga.AppliedReason,
			aga.RecStatus,
			ISNULL(recType.Title, aga.SubRecType) AS SubRecType,
			aga.MainTypeList,
			aga.SubTypeList,
			aga.CrtTimestamp,
			aga.AgentCodeIn,
			wAgentCode_Display AS AgentCode_Display,
			a.wCName AS AgentCName,
			a.wEName AS AgentEName,
			a.wNickName AS AgentNickName,
			a.wAccountType AS AgentAccountType,
			a.wAgentType AS AgentType,
			aga.CurrCodeList,
			aga.AppliedAmtList,
			aga.CreditExpiryDate,
			aga.ExaminedBy,
			examiner.wCName AS ExaminerName,
			aga.UpdBy,
			updator.wCName AS UpdByName,
			aga.UpdDt,
			CASE WHEN aga.TranRID IS NOT NULL AND aga.RecStatus = 'A' THEN 'COMPLETED' 
				WHEN aga.RecStatus IN ('W', 'P', 'R', 'C') THEN '-'
				ELSE 'UNCOMPLETED'
			END AS State,
			aga.AppliedBy,
			appliedBy.wCName AS AppliedByName,
			aga.AppliedDt
		FROM
			cteAllApplications aga
		INNER JOIN
			[RollsMary].[dbo].[mAgent] a
		ON aga.AgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			dbo.LookUpItem recType
		ON recType.RecType = 'AGENT_APP_SUB_REC_TYPE' AND recType.RecStatus = 'A' AND aga.SubRecType = recType.RecCode	
		LEFT JOIN
			[RollsMary].[dbo].[mUsr] u
		ON aga.CreatedBy = u.RowID
		LEFT JOIN
			[RollsMary].[dbo].[mUsr] examiner
		ON aga.ExaminedBy = examiner.RowID
		LEFT JOIN
			[RollsMary].[dbo].[mUsr] updator
		ON aga.UpdBy = updator.RowID
		LEFT JOIN
			[RollsMary].[dbo].[mUsr] appliedBy
		ON aga.AppliedBy = appliedBy.RowID
		WHERE
			(@sRecStatusKeys = '' OR aga.RecStatus IN (SELECT RecStatusKey FROM @selectedRecStatuses))
		AND
			(@sRefNo = '' OR aga.RefNo LIKE @sRefNo)
		AND
			(@sAgentCode = '' OR (wAgentCode = @pAgentCode Or wAgentCode_Old = @pAgentCode Or wAgentCode_Src = @pAgentCode))
		AND
			(@sAgentName = '' OR (a.wCName LIKE @sAgentName OR a.wNickName LIKE @sAgentName))
		AND
			(@sCreatorName = '' OR (u.wCName LIKE @sCreatorName OR u.wCName LIKE @sCreatorName OR u.wNickName LIKE @sCreatorName))
		AND
			(@sAppliedReason = '' OR aga.AppliedReason LIKE @sAppliedReason)
		AND
			(ISNULL(@pStates, '') = '' 
			OR 
				(aga.TranRID IS NOT NULL AND aga.RecStatus = 'A' AND @sStateCompletedIncluded = 1)
			OR
				(aga.RecStatus IN ('R', 'C') AND @sStateFailIncluded = 1)
			OR
				(((aga.TranRID IS NULL AND aga.RecStatus = 'A') OR aga.RecStatus = 'P') AND @sStateUncompletedIncluded = 1)
			)
		AND
		(
				aga.CreatedBy = @pUserID
			OR
				((@sIsApprover = 1 OR @sIsReadonly = 1) AND (aga.RecStatus <> 'C' OR aga.AppliedBy IS NOT NULL) AND (@sIsApprover <> 1 OR aga.RecStatus <> 'W'))
			OR
				@sIsReviewer = 1
			OR
				(aga.RecStatus IN ('M', 'T') AND (@sIsApprover = 1 OR @sIsReadonly = 1))
		)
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
		cteResult, cteCount
	ORDER BY
		CASE WHEN (@sOrderByFieldName = '') AND @sIsDesc = 1 
		THEN UpdDt 
		END DESC,		
		CASE WHEN (@sOrderByFieldName = '') AND @sIsDesc = 0 
		THEN UpdDt 
		END ASC,		
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 0
		THEN
			CASE @sOrderByFieldName 
			WHEN 'RefNo' THEN RefNo 
			WHEN 'CreatedByName' THEN CreatedByName
			WHEN 'AppliedReason' THEN AppliedReason
			WHEN 'RecStatus' THEN RecStatus
			WHEN 'AgentCode_Display' THEN AgentCode_Display
			WHEN 'AgentCName' THEN AgentCName
			WHEN 'AgentEName' THEN AgentEName
			WHEN 'AgentNickName' THEN AgentNickName
			WHEN 'ExaminerName' THEN ExaminerName
			WHEN 'UpdByName' THEN UpdByName
			WHEN 'AppliedByName' THEN AppliedByName
			WHEN 'State' THEN 
				CASE WHEN TranRID IS NOT NULL AND RecStatus = 'A' THEN 'COMPLETED' 
					WHEN RecStatus IN ('R', 'C') THEN '-'
					ELSE 'UNCOMPLETED'
				END 
			END
		END 
		ASC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 0
		THEN
			CASE @sOrderByFieldName 
			WHEN 'AppliedAmt' THEN AppliedAmtList
			END
		END ASC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 0
		THEN
			CASE @sOrderByFieldName 
			WHEN 'CrtTimestamp' THEN CrtTimestamp
			END
		END ASC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 0
		THEN
			CASE @sOrderByFieldName
				WHEN 'CreditExpiryDate' THEN CreditExpiryDate
			END
		END ASC,
		CASE WHEN @sIsDesc = 0 AND @sOrderByFieldName <> 'AgentCName' THEN AgentCName END ASC,

		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 1
		THEN
			CASE @sOrderByFieldName 
			WHEN 'RefNo' THEN RefNo 
			WHEN 'CreatedByName' THEN CreatedByName
			WHEN 'AppliedReason' THEN AppliedReason
			WHEN 'RecStatus' THEN RecStatus
			WHEN 'AgentCode_Display' THEN AgentCode_Display
			WHEN 'AgentCName' THEN AgentCName
			WHEN 'AgentEName' THEN AgentEName
			WHEN 'AgentNickName' THEN AgentNickName
			WHEN 'ExaminerName' THEN ExaminerName
			WHEN 'UpdByName' THEN UpdByName
			WHEN 'AppliedByName' THEN AppliedByName
			WHEN 'State' THEN 
				CASE WHEN TranRID IS NOT NULL AND RecStatus = 'A' THEN 'COMPLETED' 
					WHEN RecStatus IN ('R', 'C') THEN '-'
					ELSE 'UNCOMPLETED'
				END 
			END
		END 
		DESC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 1
		THEN
			CASE @sOrderByFieldName 
			WHEN 'AppliedAmt' THEN AppliedAmtList
			END
		END DESC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 1
		THEN
			CASE @sOrderByFieldName 
			WHEN 'CrtTimestamp' THEN CrtTimestamp
			END
		END DESC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 1
		THEN
			CASE @sOrderByFieldName
				WHEN 'CreditExpiryDate' THEN CreditExpiryDate
			END
		END DESC,
		CASE WHEN @sIsDesc = 1 AND @sOrderByFieldName <> 'AgentCName' THEN AgentCName END DESC
	OFFSET @sStartRow ROWS FETCH NEXT @pPageSize ROWS ONLY
END
GO
