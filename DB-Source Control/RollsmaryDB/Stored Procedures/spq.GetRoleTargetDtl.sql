SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRoleTargetDtl] (
    @pDeptRid BIGINT,
    @pRole    VARCHAR(30),
    @pYearMth VARCHAR(6),
    @pGroupID VARCHAR(10)
/*
	   EXEC spq.GetRoleTargetDtl 22, 'LEADER', '201510', 'AGENT'
    */
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DISTINCT
	   ert.RowID,
	   ert.wCurDateTime,
	   ert.wDeptRid,
	   md.wCName AS wDeptName,
	   ert.wRole,
	   ert.wYearMth,
	   ert.wType,
	   ert.wTarget,
	   ert.wPoint,
	   ert.wGroupID,
	   ert.wStatus,
	   ert.wUpdBy,
	   ert.wUpdDt,
	   mu.wCName AS wUpdByName
    FROM dbo.eRoleTarget AS ert
    INNER JOIN dbo.mDepartment AS md ON md.RowID = ert.wDeptRid
    INNER JOIN dbo.mUsr AS mu ON mu.RowID = ert.wUpdBy
    WHERE ert.wStatus = 'A'
		AND (   ISNULL(@pDeptRid, 0) = 0
			   OR @pDeptRid = ert.wDeptRid
		    )
		AND (   ISNULL(@pRole, '') = ''
			   OR @pRole = ert.wRole
		    )
		AND (   ISNULL(@pYearMth, '') = ''
			   OR @pYearMth = ert.wYearMth
		    )
		AND (   ISNULL(@pGroupID, '') = ''
			   OR @pGroupID = ert.wGroupID
		    );
END;

GO
