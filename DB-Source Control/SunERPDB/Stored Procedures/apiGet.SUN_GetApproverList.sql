SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetApproverList]
(   
	  @pUserRID			BIGINT,
	  @pUserName		NVARCHAR(30),
	  @pUserDept		VARCHAR(15),
	  @pGroupTypes		VARCHAR(1000),
	  @pApproverTypes	VARCHAR(20),
	  @pPage			INT,
	  @pPageSize		INT	  
)
AS
BEGIN
SET NOCOUNT ON
	--DECLARE @result TABLE(
	--	RowID BIGINT,
	--	GroupType VARCHAR(20),
	--	GroupID VARCHAR(20),
	--	GroupName NVARCHAR(100),
	--	UserID BIGINT,
	--	UserName NVARCHAR(50),
	--  RecStatus CHAR(1),
	--	UpdDt DATETIME2(7),
	--	UpdBy BIGINT,
	--	UpdByName NVARCHAR(50),
	--	ApproverType VARCHAR(20),
	--	ApproverTypeTitle NVARCHAR(50)
	--)
	--SELECT * FROM @result
	DECLARE 
	  @sUserRID			BIGINT,
	  @sUserName		NVARCHAR(30),
	  @sUserDept		VARCHAR(15),
	  @sGroupTypes		VARCHAR(20),
	  @sApproverTypes	VARCHAR(20) 

	SET @sUserRID = @pUserRID
	SET @sUserName = ISNULL(@pUserName, '')
	SET @sUserDept = ISNULL(@pUserDept, '')
	SET @sGroupTypes = ISNULL(@pGroupTypes, '')
	SET @sApproverTypes = ISNULL(@pApproverTypes, '')

	IF @sUserName <> ''
	BEGIN
		SET @sUserName = '%' + @sUserName + '%'
	END

	DECLARE @selectedGroupTypes TABLE(
		GroupType VARCHAR(20)
	)
	IF @sGroupTypes <> ''
	BEGIN
	INSERT INTO
		@selectedGroupTypes
	SELECT item FROM dbo.fnSplit(@pGroupTypes,'|') WHERE item <> ''
	END

	DECLARE @selectedApproverTypes TABLE(
		GroupType VARCHAR(20)
	)
	IF @sApproverTypes <> ''
	BEGIN
	INSERT INTO
		@selectedApproverTypes
	SELECT item FROM dbo.fnSplit(@pApproverTypes,'|') WHERE item <> ''
	END

	;WITH tResult AS (
		SELECT
			apr.RowID,
			GroupType,
			apr.UserID AS UserRID,
			u.wUsrId AS UserID,
			u.wCName AS UserName,
			u.wDept AS UserDept,
			md.wCName AS UserDeptCName,
			apr.RecStatus,
			apr.UpdDt,
			apr.UpdBy,
			ISNULL(upd.wCName, '') AS UpdByName,
			ApproverType,
			lui.Title AS ApproverTypeTitle
		FROM
			[dbo].[Approver] apr
		INNER JOIN
			[RollsMary].[dbo].[mUsr] u
		ON apr.UserID = u.RowID
		LEFT JOIN
			[RollsMary].[dbo].[mUsr] upd
		ON apr.UpdBy = upd.RowID
		LEFT JOIN
			[dbo].[LookUpItem] lui
		ON lui.RecType = 'APPROVER_TYPE' AND apr.ApproverType = lui.RecCode
		LEFT JOIN
			[RollsMary].[dbo].mDepartment md
		ON md.wCode = u.wDept AND md.wActive = 'A' AND md.wUserLineGrp = '' 
		WHERE
			(apr.UserID = @sUserRID OR ISNULL(@sUserRID,0)=0) AND
			(@sUserName = '' OR u.wCName LIKE @sUserName) AND
			(@sUserDept = '' OR md.wCode = @sUserDept) AND
			((@sGroupTypes = '' OR EXISTS(SELECT GroupType FROM @selectedGroupTypes selectedGT WHERE selectedGT.GroupType = apr.GroupType)) AND apr.GroupType <> 'CREDITNOTICE' AND apr.GroupType <> 'CREDITNOTICEV2') AND
			(@sApproverTypes = '' OR EXISTS(SELECT ApproverType FROM @selectedApproverTypes selectedAppT WHERE selectedAppT.GroupType = apr.ApproverType))
	), tCount AS (
		SELECT COUNT(1) AS TotalCount
		FROM tResult
	)

	SELECT * FROM tResult, tCount
	ORDER BY tResult.UpdDt DESC
	OFFSET @pPageSize * ( @pPage - 1 ) ROWS 
	FETCH NEXT @pPageSize ROWS ONLY	
END
GO
