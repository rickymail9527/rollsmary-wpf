SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetApproverList]
(   
	  @pGroupTypes VARCHAR(1000)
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
	DECLARE @sGroupTypes VARCHAR(20)
	SET @sGroupTypes = ISNULL(@pGroupTypes, '')
	DECLARE @selectedGroupTypees TABLE(
		GroupType VARCHAR(20)
	)
	IF @sGroupTypes <> ''
	BEGIN
	INSERT INTO
		@selectedGroupTypees
	SELECT item FROM dbo.fnSplit(@pGroupTypes,'|') WHERE item <> ''
	END

	SELECT
		apr.RowID,
		GroupType,
		apr.UserID AS UserRID,
		u.wUsrId AS UserID,
		u.wCName AS UserName,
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
	WHERE
		(@sGroupTypes = '' OR EXISTS(SELECT GroupType FROM @selectedGroupTypees selectedGT WHERE selectedGT.GroupType = apr.GroupType))
	ORDER BY apr.GroupType, apr.ApproverType, apr.UpdDt DESC
END
GO
