SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetNonStandardLossNoticeTotalByStatus]
(   
	  @pUserID BIGINT,
	  @pRecTypeKeys VARCHAR(300),
	  @pRecStatusKeys VARCHAR(20),
	  @pKeywords NVARCHAR(MAX)
)
AS
BEGIN
SET NOCOUNT ON
	--DECLARE @sResult TABLE(
	--	RecStatus CHAR(1),
	--	Total INT
	--)
	--SELECT * FROM @sResult
	--RETURN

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
			[dbo].[NonStandardLossNotice] nsln
		INNER JOIN
			[RollsMary].[dbo].[mAgent] a
		ON nsln.AgentCodeIn = a.wAgentCodeIn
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
		GROUP BY
			RecStatus
	END
	ELSE
	BEGIN
		SELECT
			RecStatus,
			COUNT(1) AS Total
		FROM
			[dbo].[NonStandardLossNotice] nsln
		WHERE
			(@sRecTypeKeys = '' OR EXISTS (SELECT RecTypeKey FROM @selectedRecTypees WHERE RecTypeKey = nsln.RecType))
		AND
			(@sRecStatusKeys = '' OR EXISTS (SELECT RecStatusKey FROM @selectedRecStatuses WHERE RecStatusKey = nsln.RecStatus))
		AND
			(nsln.CrtBy = @pUserID OR @sViewOthersAllowed = 1)
		GROUP BY
			RecStatus
	END
END
GO
