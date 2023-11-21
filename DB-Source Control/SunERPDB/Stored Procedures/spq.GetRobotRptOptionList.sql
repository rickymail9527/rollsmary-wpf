SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRobotRptOptionList]
(
	@pUserRID			BIGINT = 0
)
AS
BEGIN 
	SET NOCOUNT ON;
	DECLARE
		@sUserRID			BIGINT = @pUserRID

	/*
		DECLARE @sResult TABLE (
			RoleRid			BIGINT,
			RoleCd			VARCHAR(15), 
			FunctionCd		VARCHAR(40), 			
			FunctionDesc	NVARCHAR(50)
		)
	--*/

	SELECT 
		mrf.wRoleRid AS RoleRid,
        mu.wRoleCd AS RoleCd,
        mrf.wFunctionCd AS FunctionCd,
		mf.wDesc AS FunctionDesc
    FROM RollsMary.dbo.mUsr mu        
    INNER JOIN RollsMary.dbo.mRole AS mr
        ON mu.wRoleCd = mr.wRoleCd
    INNER JOIN RollsMary.dbo.mRoleFunction AS mrf
        ON mr.RowID = mrf.wRoleRid
    INNER JOIN RollsMary.dbo.mFunction AS mf
        ON mrf.wFunctionCd = mf.wFunctionCd
        AND mrf.wActionType = mf.wActionType
	INNER JOIN RollsMary.dbo.mDepartment md
		ON mu.wDept = md.wCode
		AND mu.wLineGrp = md.wUserLineGrp
	WHERE 
		mf.wParentCd = 'SUNPPL_SUNCHAT'
		AND mf.wActionType = 'EXPORT'
		AND mu.RowID = @sUserRID
		AND mf.wStatus = 'A' 
		AND mrf.wStatus = 'A'
	ORDER BY mf.wSort
END 

GO
