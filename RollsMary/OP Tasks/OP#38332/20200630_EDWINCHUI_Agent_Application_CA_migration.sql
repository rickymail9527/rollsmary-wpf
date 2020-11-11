/****** Script for SelectTopNRows command from SSMS  ******/
BEGIN TRAN
	DECLARE @sCASnapshot TABLE(
		RowNum INT,
		RowID BIGINT,
		RefNo VARCHAR(30),
		CreditType VARCHAR(10),
		CrtTimestamp DATETIME2(7),
		CreatedBy BIGINT,
		AgentCodeIn VARCHAR(14),
		RecStatus CHAR(1),
		AppliedReason NVARCHAR(MAX),
		ExaminedReason NVARCHAR(MAX),
		ExaminedDt DATETIME2(7),
		ExaminedBy BIGINT,
		UpdDt DATETIME2(7),
		UpdBy BIGINT,
		AppliedDt DATETIME2(7),
		AppliedBy BIGINT,
		DeptRemark NVARCHAR(MAX),
		DeptBy BIGINT,
		DeptDt DATETIME2(7),
		NoticeGrp VARCHAR(10)
	)

	INSERT INTO @sCASnapshot
	SELECT
		RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
		RowID,
		RefNo,
		ca.CreditType,
		ca.CurDateTime,
		CreatedBy,
		AgentCodeIn,
		RecStatus,
		AppliedReason,
		ExaminedReason,
		ExaminedDt,
		ExaminedBy,
		UpdDt,
		UpdBy,
		AppliedDt,
		AppliedBy,
		CageRemark,
		CageBy,
		CageDt,
		NoticeGrp
	FROM [SUNERP].[dbo].[CreditApplication] ca 
	WHERE 
		NOT EXISTS(SELECT 1 FROM dbo.AgentApplication WHERE AppRID = ca.RowID AND RecType = 'CREDIT_APP')

	DECLARE @sRowID BIGINT,
			@sAppRID BIGINT,
			@sRefNo VARCHAR(30),
			@sCreditType VARCHAR(10),
			@sCrtTimestamp DATETIME2(7),
			@sCreatedBy BIGINT,
			@sAgentCodeIn VARCHAR(14),
			@sRecStatus CHAR(1),
			@sAppliedReason NVARCHAR(MAX),
			@sExaminedReason NVARCHAR(MAX),
			@sExaminedDt DATETIME2(7),
			@sExaminedBy BIGINT,
			@sUpdDt DATETIME2(7),
			@sUpdBy BIGINT,
			@sAppliedDt DATETIME2(7),
			@sAppliedBy BIGINT,
			@sDeptRemark NVARCHAR(MAX),
			@sDeptBy BIGINT,
			@sDeptDt DATETIME2(7),
			@sNoticeGrp VARCHAR(10),
			@sMainCompNo INT,
			@sTotalPendingUpdatedRecords INT,
			@sLoopStart INT = 1
	SELECT * FROM @sCASnapshot ORDER BY RowID
	SELECT @sTotalPendingUpdatedRecords = COUNT(1) FROM @sCASnapshot

	DECLARE  @sThisTableName	VARCHAR(50) = 'AgentApplication'
	WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
	BEGIN
			SELECT
				@sAppRID = RowID,
				@sMainCompNo = CAST(LEFT(RowID, 2) AS INT),
				@sRefNo = RefNo,
				@sCreditType = CreditType,
				@sCrtTimestamp  = CrtTimestamp,
				@sCreatedBy = CreatedBy,
				@sAgentCodeIn = AgentCodeIn,
				@sRecStatus = RecStatus,
				@sAppliedReason = AppliedReason,
				@sExaminedReason = ExaminedReason,
				@sExaminedDt = ExaminedDt,
				@sExaminedBy = ExaminedBy,
				@sUpdDt = UpdDt,
				@sUpdBy = UpdBy,
				@sAppliedDt = AppliedDt,
				@sAppliedBy = AppliedBy,
				@sDeptRemark = DeptRemark,
				@sDeptBy = DeptBy,
				@sDeptDt = DeptDt,
				@sNoticeGrp = NoticeGrp
			FROM
				@sCASnapshot 
			WHERE 
				RowNum = @sLoopStart
		EXEC spa.GetRowID @sMainCompNo, @sThisTableName, @sRowID OUTPUT;

		INSERT INTO
		dbo.AgentApplication
		(
			RowID,
			AppRID,
			RefNo,
			RecType,
			SubRecType,
			CrtTimestamp,
			CreatedBy,
			AgentCodeIn,
			RecStatus,
			AppliedReason,
			ExaminedReason,
			ExaminedDt,
			ExaminedBy,
			UpdDt,
			UpdBy,
			AppliedDt,
			AppliedBy,
			DeptRemark,
			DeptBy,
			DeptDt,
			NoticeGrp
		)
		VALUES
		(   @sRowID,             -- RowID - bigint
			@sAppRID,             -- AppRID - bigint
			@sRefNo,            -- RefNo - varchar(30)
			'CREDIT_APP',            -- RecType - varchar(30)
			CASE @sCreditType WHEN 'LONGTERM' THEN 'CREDIT_LONG_APP' WHEN 'TEMP' THEN 'CREDIT_TEMP_APP' ELSE '' END,            -- SubRecType - varchar(30)
			@sCrtTimestamp, -- CrtTimestamp - datetime2(7)
			@sCreatedBy,             -- CreatedBy - bigint
			@sAgentCodeIn,            -- AgentCodeIn - varchar(14)
			@sRecStatus,            -- RecStatus - char(1)
			@sAppliedReason,           -- AppliedReason - nvarchar(max)
			@sExaminedReason,           -- ExaminedReason - nvarchar(max)
			@sExaminedDt, -- ExaminedDt - datetime2(7)
			@sExaminedBy,             -- ExaminedBy - bigint
			@sUpdDt, -- UpdDt - datetime2(7)
			@sUpdBy,             -- UpdBy - bigint
			@sAppliedDt, -- AppliedDt - datetime2(7)
			@sAppliedBy,             -- AppliedBy - bigint
			@sDeptRemark,           -- DeptRemark - nvarchar(max)
			@sDeptBy,             -- DeptBy - bigint
			@sDeptDt, -- DeptDt - datetime2(7)
			@sNoticeGrp             -- NoticeGrp - varchar(10)
			)
		SET @sLoopStart = @sLoopStart + 1
	END
	SELECT * FROM dbo.AgentApplication WHERE RecType = 'CREDIT_APP' AND EXISTS (SELECT 1 FROM @sCASnapshot WHERE RowID = AppRID) ORDER BY AppRID
	
	DECLARE @sCADtlSnapshot TABLE(
		RowNum INT,
		RefRID BIGINT,
		SubRecType VARCHAR(30)
	)
	DECLARE @sSubRecType VARCHAR(30)
	INSERT INTO @sCADtlSnapshot
	SELECT
		RowNum = ROW_NUMBER() OVER ( ORDER BY ca.RowID ),
		ca.RowID,
		aga.SubRecType
	FROM [SUNERP].[dbo].[CreditApplication] ca 
	INNER JOIN
		[SUNERP].[dbo].[AgentApplication] aga
	ON
		ca.RowID = aga.AppRID
	WHERE 
		aga.RecType = 'CREDIT_APP'
	AND
		NOT EXISTS(SELECT 1 FROM dbo.CreditApplicationDtl WHERE RefRID = ca.RowID)
	SELECT * FROM @sCADtlSnapshot
	SELECT dtl.* FROM dbo.CreditApplicationDtl dtl INNER JOIN @sCADtlSnapshot tmp ON dtl.RefRID = tmp.RefRID

	SET @sLoopStart = 1
	SELECT @sTotalPendingUpdatedRecords = COUNT(1) FROM @sCADtlSnapshot
	DECLARE  @sThisDtlTableName	VARCHAR(50) = 'CreditApplicationDtl'
	WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
	BEGIN
			SELECT
				@sAppRID = RefRID,
				@sSubRecType = SubRecType
			FROM
				@sCADtlSnapshot 
			WHERE 
				RowNum = @sLoopStart
		EXEC spa.GetRowID @sMainCompNo, @sThisDtlTableName, @sRowID OUTPUT;

		INSERT INTO
		dbo.CreditApplicationDtl
		(
		    RowID,
		    RefRID,
		    MainType,
		    SubType,
		    RecStatus,
		    CrtTimestamp,
		    CreatedBy,
		    UpdDt,
		    UpdBy
		)
		VALUES
		(   @sRowID,             -- RowID - bigint
		    @sAppRID,             -- RefRID - bigint
		    'INCREASE',            -- MainType - varchar(30)
		    CASE @sSubRecType WHEN 'CREDIT_LONG_APP' THEN 'CIOU' ELSE '' END,            -- SubType - varchar(30)
		    'A',            -- RecStatus - char(1)
		    @sCrtTimestamp, -- CrtTimestamp - datetime2(7)
		    @sCreatedBy,             -- CreatedBy - bigint
		    @sUpdDt, -- UpdDt - datetime2(7)
		    @sUpdBy              -- UpdBy - bigint
		)
		
		SET @sLoopStart = @sLoopStart + 1
	END
	SELECT dtl.* FROM dbo.CreditApplicationDtl dtl INNER JOIN @sCADtlSnapshot tmp ON dtl.RefRID = tmp.RefRID
ROLLBACK TRAN