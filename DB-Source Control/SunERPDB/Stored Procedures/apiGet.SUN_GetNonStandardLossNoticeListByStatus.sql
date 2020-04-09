SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetNonStandardLossNoticeListByStatus]
(   
	  @pUserID BIGINT,
	  @pRecTypeKeys VARCHAR(300),
	  @pRecStatusKeys VARCHAR(20),
	  @pKeywords NVARCHAR(MAX),
	  @pPage INT,
	  @pPageSize INT
)
AS
BEGIN
SET NOCOUNT ON
	--DECLARE @sResult TABLE(
	--	RowID BIGINT,
	--	CompNo INT,
	--	AgentCodeIn VARCHAR(14),
	--	RefNo VARCHAR(30),
	--	Title NVARCHAR(200),
	--	Reason NVARCHAR(4000),
	--	RecType VARCHAR(50),
	--	RecTypeName NVARCHAR(50),
	--	RecDate DATE,
	--	RecStatus CHAR(1),
	--	RecStatusName NVARCHAR(50),
	--	CrtTimestamp DATETIME2,
	--	CrtBy BIGINT,
	--	CrtByCName NVARCHAR(30),
	--  CrtByUsrID VARCHAR(15),
	--	UpdDT DATETIME2,
	--	UpdBy BIGINT,
	--	UpdByCName NVARCHAR(30),
	--	SubmittedDT DATETIME2,
	--	AgentCode_Display NVARCHAR(30),
	--	AgentCName NVARCHAR(50),
	--	AgentEName NVARCHAR(40),
	--	AgentNickName NVARCHAR(40),
	--	AgentAccountType VARCHAR(10),
	--	AgentType VARCHAR(15),
	--	AgentAccountTypeLabelTitle NVARCHAR(50),
	--	AgentAccountTypeLabelFontColor VARCHAR(20),
	--	AgentAccountTypeLabelBackGroundColor VARCHAR(20),
	--	AgentTypeLabelTitle NVARCHAR(50),
	--	AgentTypeLabelFontColor VARCHAR(20),
	--	AgentTypeLabelBackgroundColor VARCHAR(20),
	--	RecordCount INT
	--)
	--SELECT * FROM @sResult

	DECLARE @sRecTypeKeys VARCHAR(20)
	SET @sRecTypeKeys = ISNULL(@pRecTypeKeys, '')
	DECLARE @selectedRecTypees TABLE(
		RecTypeKey VARCHAR(30)
	)
	IF @sRecTypeKeys <> ''
	BEGIN
	INSERT INTO
		@selectedRecTypees
	SELECT item FROM dbo.fnSplit(@pRecTypeKeys,'|') WHERE item <> ''
	END

	DECLARE @sRecStatusKeys VARCHAR(20)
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

	DECLARE @sViewOthersAllowed BIT
	DECLARE @sUsrID VARCHAR(15)
	SELECT @sUsrID = wUsrId FROM RollsMary.dbo.mUsr WHERE RowID = @pUserID
	IF ISNULL(@sUsrID, '') <> ''
	BEGIN
		DECLARE @sFunctionPermission TABLE
		(
			ParentCd VARCHAR(40),
			FunctionCd VARCHAR(40),
			FuncNamespace VARCHAR(100),
			ActionType VARCHAR(15),
			DllName VARCHAR(30),
			Sort INT,
			ChkStaffCard CHAR(1),
			ChkActionCode CHAR(1),
			ChkAuthStaffCard CHAR(1),
			ChkAuthActionCode CHAR(1),
			ChkIVR CHAR(1),
			IsKeepLog CHAR(1),
			RoleRid BIGINT,
			CompNo INT,
			CageCodeIn VARCHAR(14),
			RoleCd VARCHAR(15),
			RoleFuncStatus CHAR(1),
			CrtBy BIGINT,
			CrtDt DATETIME2,
			UpdBy BIGINT,
			UpdDt DATETIME2,
			ReqAgentLock CHAR(1)
		)

		INSERT INTO
			@sFunctionPermission
		EXEC spq.GetRoleFunctionList @sUsrID, ''

		IF EXISTS(SELECT 1 FROM @sFunctionPermission WHERE FunctionCd = 'NON_STANDARD_LOSS_NOTICE' AND ActionType = 'VIEW')
		BEGIN
			SET @sViewOthersAllowed = 1
		END
	END
	--DECLARE @sAllowedAgentList TABLE(
	--	AgentCodeIn VARCHAR(14)
	--)
	--INSERT INTO
	--	@sAllowedAgentList
	--SELECT [dbo].[fnGetUserFollowedAgentCodeIns (@pUserID)

	DECLARE @sPagingResult TABLE(
		RowID BIGINT,
		CompNo INT,
		AgentCodeIn VARCHAR(14),
		RefNo VARCHAR(30),
		Title NVARCHAR(200),
		Reason NVARCHAR(4000),
		RecType VARCHAR(50),
		RecTypeName NVARCHAR(50),
		RecDate DATE,
		RecStatus CHAR(1),
		RecStatusName NVARCHAR(50),
		CrtTimestamp DATETIME2,
		CrtBy BIGINT,
		CrtByCName NVARCHAR(30),
		CrtByUsrID VARCHAR(15),
		UpdDT DATETIME2,
		UpdBy BIGINT,
		UpdByCName NVARCHAR(30),
		SubmittedDT DATETIME2,
		AgentCode_Display NVARCHAR(30),
		AgentCName NVARCHAR(50),
		AgentEName NVARCHAR(40),
		AgentNickName NVARCHAR(40),
		AgentAccountType VARCHAR(10),
		AgentType VARCHAR(15),
		RecordCount INT
	)
	;WITH tResult AS (
	SELECT
		nsln.RowID,
		nsln.CompNo,
		nsln.AgentCodeIn,
		nsln.RefNo,
		nsln.Title,
		nsln.Reason,
		nsln.RecType,
		recTypeLui.Title AS RecTypeName,
		nsln.RecDate,
		nsln.RecStatus,
		recStatusLui.Title AS RecStatusName,
		nsln.CrtTimestamp,
		nsln.CrtBy,
		crtBy.wCName AS CrtByCName,
		crtBy.wUsrId AS CrtByUsrID,
		nsln.UpdDT,
		nsln.UpdBy,
		updBy.wCName AS UpdByCName,
		nsln.SubmittedDT,
		wAgentCode_Display AS AgentCode_Display,
		a.wCName AS AgentCName,
		a.wEName AS AgentEName,
		a.wNickName AS AgentNickName,
		a.wAccountType AS AgentAccountType,
		a.wAgentType AS AgentType
	FROM
		[dbo].[NonStandardLossNotice] nsln
	--INNER JOIN
	--	@sAllowedAgentList aal
	--ON nsln.AgentCodeIn = aal.AgentCodeIn
	INNER JOIN
		[RollsMary].[dbo].[mAgent] a
	ON nsln.AgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		dbo.LookUpItem recTypeLui
	ON recTypeLui.RecType = 'NSLN_REC_TYPE' AND nsln.RecType = recTypeLui.RecCode
	LEFT JOIN
		dbo.LookUpItem recStatusLui
	ON recStatusLui.RecType = 'NSLN_REC_STATUS' AND nsln.RecStatus = recStatusLui.RecCode
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] crtBy
	ON nsln.CrtBy = crtBy.RowID
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] updBy
	ON nsln.UpdBy = updBy.RowID
	LEFT JOIN
		[RollsMary].[dbo].[mCompany] c
	ON nsln.CompNo = c.wCompNo AND nsln.CompNo > 0
	WHERE
		(@sRecTypeKeys = '' OR EXISTS (SELECT RecTypeKey FROM @selectedRecTypees WHERE RecTypeKey = nsln.RecType))
	AND
		(@sRecStatusKeys = '' OR EXISTS (SELECT RecStatusKey FROM @selectedRecStatuses WHERE RecStatusKey = nsln.RecStatus))
	AND
		(@sKeywords = '' OR (a.wAgentCode_Old = @pKeywords Or a.wCName LIKE @sKeywords OR c.wCName LIKE @sKeywords  OR c.wEName LIKE @sKeywords OR nsln.RefNo LIKE @sKeywords OR nsln.Title LIKE @sKeywords))
	AND
		(nsln.CrtBy = @pUserID OR @sViewOthersAllowed = 1)
	),tCount AS (
		SELECT RecordCount = COUNT(1) FROM tResult
	)
	INSERT INTO
		@sPagingResult
	SELECT tResult.*, RecordCount
			FROM tResult, tCount
	ORDER BY tResult.CrtTimestamp, tResult.AgentCName
	OFFSET @sStartRow ROWS FETCH NEXT @pPageSize ROWS ONLY

	SELECT
		pr.RowID,
		pr.CompNo,
		pr.AgentCodeIn,
		pr.RefNo,
		pr.Title,
		pr.Reason,
		pr.RecType,
		pr.RecTypeName,
		pr.RecDate,
		pr.RecStatus,
		pr.RecStatusName,
		pr.CrtTimestamp,
		pr.CrtBy,
		pr.CrtByCName,
		pr.CrtByUsrID,
		pr.UpdDT,
		pr.UpdBy,
		pr.UpdByCName,
		pr.SubmittedDT,
		pr.AgentCode_Display,
		pr.AgentCName,
		pr.AgentEName,
		pr.AgentNickName,
		pr.AgentAccountType,
		pr.AgentType,
		al2.LabelTitle AS AgentAccountTypeLabelTitle,
		al2.FontColor AS AgentAccountTypeLabelFontColor,
		al2.BackgroundColor AS AgentAccountTypeLabelBackGroundColor,
		al.LabelTitle AS AgentTypeLabelTitle,
		al.FontColor AS AgentTypeLabelFontColor,
		al.BackgroundColor AS AgentTypeLabelBackgroundColor,
		pr.RecordCount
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
