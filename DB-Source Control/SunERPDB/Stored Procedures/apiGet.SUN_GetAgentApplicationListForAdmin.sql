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
	  @pRefNo VARCHAR(30),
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
			@sRecStatusKeys VARCHAR(20),
			@sAgentCode NVARCHAR(1000),
		    @sAgentName NVARCHAR(1000),
		    @sRefNo VARCHAR(30),
		    @sCreatorName NVARCHAR(1000),
		    @sAppliedReason NVARCHAR(1000),
			@sOrderByFieldName VARCHAR(20),
			@sIsDesc BIT

	SET @sSubRecTypes = ISNULL(@pSubRecTypes, '')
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

	;WITH cteAllApplications AS (
		SELECT
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			STRING_AGG(ISNULL(dtlMainType.Title, mainType.MainType), ', ') AS MainTypeList,
			NULL AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[AccountApplication] aa
		ON
			aga.RecType = 'ACCOUNT_APP' AND aga.AppRID = aa.RowID
		LEFT JOIN
			(SELECT
				DISTINCT aad.RefRID, aad.MainType
			FROM
				[dbo].[AccountApplicationDtl] aad
			WHERE
				aad.RecStatus = 'A') mainType
		ON mainType.RefRID = aa.RowID 
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'ACCOUNT_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND mainType.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			NULL AS MainTypeList,
			STRING_AGG(ISNULL(dtlSubType.Title, subType.SubType), ', ') AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[AccountApplication] aa
		ON
			aga.RecType = 'ACCOUNT_APP' AND aga.AppRID = aa.RowID
		LEFT JOIN
			(SELECT
				DISTINCT aad.RefRID, aad.SubType
			FROM
				[dbo].[AccountApplicationDtl] aad
			WHERE
				aad.RecStatus = 'A') subType
		ON subType.RefRID = aa.RowID
		LEFT JOIN
			dbo.LookUpItem dtlSubType
		ON dtlSubType.RecType = 'ACCOUNT_APP_SUB_TYPE' AND dtlSubType.RecStatus = 'A' AND subType.SubType = dtlSubType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			STRING_AGG(ISNULL(dtlMainType.Title, mainType.MainType), ', ') AS MainTypeList,
			NULL AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[CreditApplication] cp
		ON
			aga.RecType = 'CREDIT_APP' AND aga.AppRID = cp.RowID
		LEFT JOIN
			(SELECT
				DISTINCT cad.RefRID, cad.MainType
			FROM
				[dbo].[CreditApplicationDtl] cad
			WHERE
				cad.RecStatus = 'A') mainType
		ON mainType.RefRID = cp.RowID 
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON ((aga.SubRecType = 'CREDIT_LONG_APP' AND dtlMainType.RecType = 'CREDIT_APP_LONG_MAIN_TYPE')
				OR (aga.SubRecType = 'CREDIT_TEMP_APP' AND dtlMainType.RecType = 'CREDIT_APP_TEMP_MAIN_TYPE'))
			AND dtlMainType.RecStatus = 'A' AND mainType.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			NULL AS MainTypeList,
			STRING_AGG(ISNULL(dtlSubType.Title, subType.SubType), ', ') AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[CreditApplication] cp
		ON
			aga.RecType = 'CREDIT_APP' AND aga.AppRID = cp.RowID
		LEFT JOIN
			(SELECT
				DISTINCT cad.RefRID, cad.SubType
			FROM
				[dbo].[CreditApplicationDtl] cad
			WHERE
				cad.RecStatus = 'A') subType
		ON subType.RefRID = cp.RowID 
		LEFT JOIN
			dbo.LookUpItem dtlSubType
		ON aga.SubRecType = 'CREDIT_LONG_APP' AND dtlSubType.RecType = 'CREDIT_APP_LONG_SUB_TYPE' AND dtlSubType.RecStatus = 'A' AND subType.SubType = dtlSubType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			STRING_AGG(ISNULL(dtlMainType.Title, mainType.MainType), ', ') AS MainTypeList,
			NULL AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[PenaltyApplication] pa
		ON aga.SubRecType = 'PENALTY_APP' AND aga.AppRID = pa.RowID
		LEFT JOIN
			(SELECT
				DISTINCT pad.RefRID, pad.MainType
			FROM
				[dbo].[PenaltyApplicationDtl] pad
			WHERE
				pad.RecStatus = 'A') mainType
		ON mainType.RefRID = pa.RowID 
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'PENALTY_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND mainType.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			STRING_AGG(ISNULL(dtlMainType.Title, mainType.MainType), ', ') AS MainTypeList,
			NULL AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[ShareApplication] sa
		ON
			aga.SubRecType = 'SHARE_APP' AND aga.AppRID = sa.RowID
		LEFT JOIN
			(SELECT
				DISTINCT sad.RefRID, sad.MainType
			FROM
				[dbo].[ShareApplicationDtl] sad
			WHERE
				sad.RecStatus = 'A') mainType
		ON mainType.RefRID = sa.RowID 
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'SHARE_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND mainType.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			STRING_AGG(ISNULL(dtlMainType.Title, mainType.MainType), ', ') AS MainTypeList,
			NULL AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[PointApplication] pa
		ON aga.SubRecType = 'POINT_APP' AND aga.AppRID = pa.RowID
		LEFT JOIN
			(SELECT
				DISTINCT pad.RefRID, pad.MainType
			FROM
				[dbo].[PointApplicationDtl] pad
			WHERE
				pad.RecStatus = 'A') mainType
		ON mainType.RefRID = pa.RowID
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'POINT_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND mainType.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			NULL AS MainTypeList,
			STRING_AGG(ISNULL(dtlSubType.Title, subType.SubType), ', ') AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[PointApplication] pa
		ON aga.SubRecType = 'POINT_APP' AND aga.AppRID = pa.RowID
		LEFT JOIN
			(SELECT
				DISTINCT pad.RefRID, pad.SubType
			FROM
				[dbo].[PointApplicationDtl] pad
			WHERE
				pad.RecStatus = 'A') subType
		ON subType.RefRID = pa.RowID
		LEFT JOIN
			dbo.LookUpItem dtlSubType
		ON dtlSubType.RecType = 'POINT_APP_SUB_TYPE' AND dtlSubType.RecStatus = 'A' AND subType.SubType = dtlSubType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			STRING_AGG(ISNULL(dtlMainType.Title, mainType.MainType), ', ')  AS MainTypeList,
			NULL AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[SpecificCommissionApplication] sca
		ON aga.SubRecType = 'SPECIFICCOMM_APP' AND aga.AppRID = sca.RowID
		LEFT JOIN
			(SELECT
				DISTINCT scad.RefRID, scad.MainType
			FROM
				[dbo].[SpecificCommissionApplicationDtl] scad
			WHERE
				scad.RecStatus = 'A') mainType
		ON mainType.RefRID = sca.RowID
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'SPECIFIC_COMM_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND mainType.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			NULL AS MainTypeList,
			STRING_AGG(ISNULL(dtlSubType.Title, subType.SubType), ', ') AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[SpecificCommissionApplication] sca
		ON aga.SubRecType = 'SPECIFICCOMM_APP' AND aga.AppRID = sca.RowID
		LEFT JOIN
			(SELECT
				DISTINCT scad.RefRID, scad.SubType
			FROM
				[dbo].[SpecificCommissionApplicationDtl] scad
			WHERE
				scad.RecStatus = 'A') subType
		ON subType.RefRID = sca.RowID
		LEFT JOIN
			dbo.LookUpItem dtlSubType
		ON dtlSubType.RecType = 'SPECIFIC_COMM_SUB_TYPE' AND dtlSubType.RecStatus = 'A' AND subType.SubType = dtlSubType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			NULL AS MainTypeList,
			NULL AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[ReturnedCommissionApplication] rca
		ON aga.SubRecType = 'RETURNCOMM_APP' AND aga.AppRID = rca.RowID
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))

		
		UNION ALL

		SELECT
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			STRING_AGG(ISNULL(dtlMainType.Title, mainType.MainType), ', ')  AS MainTypeList,
			NULL AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[AgentLabelApplication] sca
		ON aga.SubRecType = 'AGLABEL_APP' AND aga.AppRID = sca.RowID
		LEFT JOIN
			(SELECT
				DISTINCT scad.RefRID, scad.MainType
			FROM
				[dbo].[AgentLabelApplicationDtl] scad
			WHERE
				scad.RecStatus = 'A') mainType
		ON mainType.RefRID = sca.RowID
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'AGLABEL_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND mainType.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			STRING_AGG(ISNULL(dtlMainType.Title, mainType.MainType), ', ')  AS MainTypeList,
			NULL AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[RollingApplication] sca
		ON aga.SubRecType = 'ROLLING_APP' AND aga.AppRID = sca.RowID
		LEFT JOIN
			(SELECT
				DISTINCT scad.RefRID, scad.MainType
			FROM
				[dbo].[RollingApplicationDtl] scad
			WHERE
				scad.RecStatus = 'A') mainType
		ON mainType.RefRID = sca.RowID
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'ROLLING_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND mainType.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			STRING_AGG(ISNULL(dtlMainType.Title, mainType.MainType), ', ') AS MainTypeList,
			NULL AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[AccountInfoApplication] aa
		ON
			aga.RecType = 'ACCTINFO_APP' AND aga.AppRID = aa.RowID
		LEFT JOIN
			(SELECT
				DISTINCT aad.RefRID, aad.MainType
			FROM
				[dbo].[AccountInfoApplicationDtl] aad
			WHERE
				aad.RecStatus = 'A') mainType
		ON mainType.RefRID = aa.RowID 
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'ACCTINFO_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND mainType.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			NULL AS MainTypeList,
			STRING_AGG(ISNULL(dtlSubType.Title, subType.SubType), ', ') AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[AccountInfoApplication] aa
		ON
			aga.RecType = 'ACCTINFO_APP' AND aga.AppRID = aa.RowID
		LEFT JOIN
			(SELECT
				DISTINCT aad.RefRID, aad.SubType
			FROM
				[dbo].[AccountInfoApplicationDtl] aad
			WHERE
				aad.RecStatus = 'A') subType
		ON subType.RefRID = aa.RowID
		LEFT JOIN
			dbo.LookUpItem dtlSubType
		ON dtlSubType.RecType = 'ACCTINFO_APP_SUB_TYPE' AND dtlSubType.RecStatus = 'A' AND subType.SubType = dtlSubType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			STRING_AGG(ISNULL(dtlMainType.Title, mainType.MainType), ', ')  AS MainTypeList,
			NULL AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[RebateApplication] ra
		ON aga.SubRecType = 'REBATE_APP' AND aga.AppRID = ra.RowID
		LEFT JOIN
			(SELECT
				DISTINCT rad.RefRID, rad.MainType
			FROM
				[dbo].[RebateApplicationDtl] rad
			WHERE
				rad.RecStatus = 'A') mainType
		ON mainType.RefRID = ra.RowID
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'REBATE_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND mainType.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			STRING_AGG(ISNULL(dtlMainType.Title, mainType.MainType), ', ') AS MainTypeList,
			NULL AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[CreditControlApplication] cca
		ON
			aga.RecType = 'CREDITCONTROL_APP' AND aga.AppRID = cca.RowID
		LEFT JOIN
			(SELECT
				DISTINCT ccad.RefRID, ccad.MainType
			FROM
				[dbo].[CreditControlApplicationDtl] ccad
			WHERE
				ccad.RecStatus = 'A') mainType
		ON mainType.RefRID = cca.RowID
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'CREDIT_CONTROL_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND mainType.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			NULL AS MainTypeList,
			STRING_AGG(ISNULL(dtlSubType.Title, subType.SubType), ', ') AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[CreditControlApplication] cca
		ON
			aga.RecType = 'CREDITCONTROL_APP' AND aga.AppRID = cca.RowID
		LEFT JOIN
			(SELECT
				DISTINCT ccad.RefRID, ccad.SubType
			FROM
				[dbo].[CreditControlApplicationDtl] ccad
			WHERE
				ccad.RecStatus = 'A') subType
		ON subType.RefRID = cca.RowID
		LEFT JOIN
			dbo.LookUpItem dtlSubType
		ON dtlSubType.RecType = 'CREDIT_CONTROL_APP_SUB_TYPE' AND dtlSubType.RecStatus = 'A' AND subType.SubType = dtlSubType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			aga.RecType,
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
			STRING_AGG(ISNULL(dtlMainType.Title, mainType.MainType), ', ')  AS MainTypeList,
			NULL AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[InstantRebateApplication] ira
		ON aga.SubRecType = 'INSREBATE_APP' AND aga.AppRID = ira.RowID
		LEFT JOIN
			(SELECT
				DISTINCT irad.RefRID, irad.MainType
			FROM
				[dbo].[InstantRebateApplicationDtl] irad
			WHERE
				irad.RecStatus = 'A') mainType
		ON mainType.RefRID = ira.RowID
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'INSREBATE_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND mainType.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
		-- OP#44264 現金客設定
		UNION ALL
		SELECT
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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
			STRING_AGG(ISNULL(dtlMainType.Title, mainType.MainType), ', ')  AS MainTypeList,
			NULL AS SubTypeList
		FROM 
			[dbo].[AgentApplication] aga
		INNER JOIN
			[dbo].[MthEndCommissionApplication] meca
		ON aga.SubRecType = 'MTHENDCOMM_APP' AND aga.AppRID = meca.RowID
		LEFT JOIN
			(SELECT
				DISTINCT mecad.RefRID, mecad.MainType
			FROM 
				[dbo].[MthEndCommissionApplicationDtl] AS mecad
			WHERE
				mecad.RecStatus = 'A') mainType
		ON mainType.RefRID = meca.RowID
		LEFT JOIN
			dbo.LookUpItem dtlMainType
		ON dtlMainType.RecType = 'MTHENDCOMM_APP_MAIN_TYPE' AND dtlMainType.RecStatus = 'A' AND mainType.MainType = dtlMainType.RecCode
		WHERE
			(@sSubRecTypes = '' OR  EXISTS(SELECT 1 FROM @selectedSubRecTypes WHERE SubRecType = aga.SubRecType))
		GROUP BY
			aga.RowID,
			aga.RefNo,
			aga.RecType,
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

	), cteResult AS (
		SELECT
			aga.RowID,
			aga.RefNo,
			aga.CreatedBy,
			u.wCName AS CreatedByName,
			aga.AppliedReason,
			aga.RecStatus,
			ISNULL(subRecType.Title, aga.SubRecType) AS SubRecType,
			STRING_AGG(aga.MainTypeList, ', ') AS MainTypeList,
			STRING_AGG(aga.SubTypeList, ', ') AS SubTypeList,
			aga.CrtTimestamp,
			aga.AgentCodeIn,
			wAgentCode_Display AS AgentCode_Display,
			a.wCName AS AgentCName,
			a.wEName AS AgentEName,
			ISNULL(a.wNickName, '') AS AgentNickName,
			a.wAccountType AS AgentAccountType,
			a.wAgentType AS AgentType,
			aga.ExaminedBy,
			examiner.wCName AS ExaminerName,
			aga.UpdBy,
			updator.wCName AS UpdByName,
			aga.UpdDt,
			CASE WHEN aga.RecStatus = 'M' THEN 'COMPLETED' 
				WHEN aga.RecStatus IN ('W', 'P', 'R', 'C', 'T') THEN '-'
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
			dbo.LookUpItem subRecType
		ON subRecType.RecType = 'AGENT_APP_SUB_REC_TYPE' AND subRecType.RecStatus = 'A' AND aga.SubRecType = subRecType.RecCode	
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
		LEFT JOIN @sSelectedTypeMapping map
		ON aga.RecType = map.RecType
		LEFT JOIN (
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
		) approver
		ON map.ApproverGroupType = approver.GroupType
		WHERE
			(@sRecStatusKeys = '' OR aga.RecStatus IN (SELECT RecStatusKey FROM @selectedRecStatuses))
		AND
			(@sRefNo = '' OR aga.RefNo LIKE @sRefNo)
		AND
			(@sAgentCode = '' OR (wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode OR wAgentCode_Src = @pAgentCode))
		AND
			(@sAgentName = '' OR (a.wCName LIKE @sAgentName OR a.wNickName LIKE @sAgentName))
		AND
			(@sCreatorName = '' OR (u.wCName LIKE @sCreatorName OR u.wCName LIKE @sCreatorName OR u.wNickName LIKE @sCreatorName))
		AND
			(@sAppliedReason = '' OR aga.AppliedReason LIKE @sAppliedReason)
		AND
			(ISNULL(@pStates, '') = '' 
			OR 
				(aga.RecStatus = 'M' AND @sStateCompletedIncluded = 1)
			OR
				(aga.RecStatus IN ('R', 'C', 'T') AND @sStateFailIncluded = 1)
			OR
				(((aga.RecStatus IN ('A', 'F')) OR aga.RecStatus = 'P') AND @sStateUncompletedIncluded = 1)
			)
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
		aga.RowID,
			aga.RefNo,
			aga.CreatedBy,
			u.wCName,
			aga.AppliedReason,
			aga.RecStatus,
			subRecType.Title, aga.SubRecType,
			aga.CrtTimestamp,
			aga.AgentCodeIn,
			wAgentCode_Display,
			a.wCName,
			a.wEName,
			ISNULL(a.wNickName, ''),
			a.wAccountType,
			a.wAgentType,
			aga.ExaminedBy,
			examiner.wCName,
			aga.UpdBy,
			updator.wCName,
			aga.UpdDt,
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
				CASE WHEN RecStatus = 'M' THEN 'COMPLETED' 
					WHEN RecStatus IN ('W', 'P', 'R', 'C', 'T') THEN '-'
					ELSE 'UNCOMPLETED'
				END 
			END
		END 
		ASC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 0
		THEN
			CASE @sOrderByFieldName 
			WHEN 'CrtTimestamp' THEN CrtTimestamp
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
				CASE WHEN RecStatus = 'M' THEN 'COMPLETED' 
					WHEN RecStatus IN ('W', 'P', 'R', 'C', 'T') THEN '-'
					ELSE 'UNCOMPLETED'
				END 
			END
		END 
		DESC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 1
		THEN
			CASE @sOrderByFieldName 
			WHEN 'CrtTimestamp' THEN CrtTimestamp
			END
		END DESC,
		CASE WHEN @sIsDesc = 1 AND @sOrderByFieldName <> 'AgentCName' THEN AgentCName END DESC
	OFFSET @sStartRow ROWS FETCH NEXT @pPageSize ROWS ONLY
END
GO
