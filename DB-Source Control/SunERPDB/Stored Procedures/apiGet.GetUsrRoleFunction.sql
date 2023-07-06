SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[GetUsrRoleFunction]
(
	/*
		exec [apiGet].[GetUsrRoleFunction] 1000000124
	*/
	@pUsrRid			BIGINT
)
AS
BEGIN
	/*
	DECLARE @Result TABLE (
		RoleRid			BIGINT,
		RoleCd			VARCHAR(15),
		UpdateUserRid	BIGINT,
		UpdateUserId	VARCHAR(15),
		FunctionCd		VARCHAR(40),
		ActionType		VARCHAR(15),
		RecStatus		VARCHAR(1),
		AutoCheck		CHAR(1)
	)
	--*/	

	DECLARE
		@sUsrRid	BIGINT	= @pUsrRid

	SELECT 
		mrf.wRoleRid AS RoleRid,
        mu.wRoleCd AS RoleCd,
        mu.RowID AS UpdateUserRid,
        mu.wUsrId AS UpdateUserId,
        mrf.wFunctionCd AS FunctionCd,
        mrf.wActionType AS ActionType,
        CASE
            WHEN mf.wStatus = 'A' AND mrf.wStatus = 'A' 
			THEN
                'A'
            ELSE
                'T'
        END AS RecStatus,
		mu.wAutoCheck_SUNPPL AS AutoCheck
    FROM RollsMary.dbo.mUsr mu        
    INNER JOIN RollsMary.dbo.mRole AS mr
        ON mu.wRoleCd = mr.wRoleCd
    INNER JOIN RollsMary.dbo.mRoleFunction AS mrf
        ON mr.RowID = mrf.wRoleRid
    INNER JOIN RollsMary.dbo.mFunction AS mf
        ON mrf.wFunctionCd = mf.wFunctionCd
        AND mrf.wActionType = mf.wActionType
	WHERE 
		mu.RowID = @pUsrRid
		AND (mf.wParentCd = 'SUNPEOPLE' OR mf.wParentCd LIKE 'SUNPPL%')
END
GO
