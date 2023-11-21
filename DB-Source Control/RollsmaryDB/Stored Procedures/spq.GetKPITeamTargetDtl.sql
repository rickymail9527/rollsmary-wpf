SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetKPITeamTargetDtl]
(
    @pYearMth VARCHAR(6) = NULL,
    @pDeptRID BIGINT = 0
)
AS
BEGIN
    SELECT tt.RowID,
           tt.wCurDateTime,
           tt.wDeptRid,
           tt.wTeamRid,
           tt.wYearMth,
           tt.wGroupID,
           tt.wType,
           tt.wTarget,
           tt.wPoint,
		   tt.wAmount,
           tt.wStatus,
           tt.wUpdBy,
           tt.wUpdDt,
           tt.wKPIType,
           u.wCName AS wUpdByName
    FROM dbo.eTeamTarget AS tt
    INNER JOIN dbo.mUsr AS u
        ON tt.wUpdBy = u.RowID
    WHERE tt.wKPIType = 'RollComm_MD'
          AND tt.wStatus = 'A'
          AND tt.wYearMth = @pYearMth
          AND tt.wDeptRid = @pDeptRID
	ORDER BY tt.wType, tt.wTeamRid, tt.wTarget;

END;
GO
