SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRoleFunctionList_ByFunctionCd]
(
	@pCompNo INT = 0,
	@pCageCodeIn VARCHAR(14) = '',
	@pLineGrp NVARCHAR(10),
	@pParentCd	VARCHAR(40) = '',
	@pFunctionCd  VARCHAR(40),
	@pActionType  VARCHAR(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dUserGrp varchar(50);

	SELECT TOP 1
		@dUserGrp = wUserGrp
	FROM
		[dbo].[mCompany]
		INNER JOIN dbo.mCage AS mc ON mc.wCompNo = mCompany.wCompNo
	WHERE
		mc.wCompNo = @pCompNo
		AND mc.wCageCodeIn = @pCageCodeIn;

	SET @pParentCd = ISNULL(@pParentCd,'');
	SET @pActionType = ISNULL(@pActionType,'');

	SELECT
		rf.wRoleRid,
		rf.wCompNo,
		rf.wCageCodeIn,
		rf.wRoleCd,
		rf.wFunctionCd,
		rf.wActionType,
		rf.wStatus AS wRoleStatus,
		r.wTitle AS wRoleTitle,
		r.wLineGrp,
		c.wUserGrp
	FROM
		[dbo].[mRoleFunction] AS rf
		INNER JOIN [dbo].[mFunction] AS f ON f.wFunctionCd = rf.wFunctionCd
											 AND f.wActionType = rf.wActionType
		LEFT JOIN [dbo].[mCompany] c ON c.wCompNo = rf.wCompNo
		INNER JOIN [dbo].[mRole] AS r ON r.RowID = rf.wRoleRid
	WHERE
		wUserGrp = @dUserGrp
		AND ISNULL(wLineGrp, '') = @pLineGrp
		AND rf.wStatus = 'A'
		AND f.wStatus = 'A'
		AND rf.wFunctionCd = @pFunctionCd
		AND ( @pParentCd = ''
			  OR f.wParentCd = @pParentCd )
		AND ( @pActionType = ''
			  OR rf.wActionType = @pActionType );

END
GO
