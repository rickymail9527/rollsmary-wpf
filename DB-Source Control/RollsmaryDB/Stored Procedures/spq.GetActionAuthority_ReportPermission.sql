SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- Stored Procedure

CREATE PROCEDURE [spq].[GetActionAuthority_ReportPermission]
    /*
		版面: Report Check session permission
	*/
--DECLARE 
    @pFunctionCd VARCHAR(40) = 'RMDWINLOSSRPTV5',
    @pUsrRID BIGINT --= 1000000124
AS
BEGIN

    /*
Special pFunctionCd != 'PROFILE' Expiry Day - 14

*/

    SET NOCOUNT ON;

	SELECT mrf.wFunctionCd
	FROM dbo.mUsr AS mu
	INNER JOIN dbo.mRole AS mr ON mr.wRoleCd = mu.wRoleCd
	INNER JOIN dbo.mRoleFunction AS mrf ON mr.RowID = mrf.wRoleRid AND mrf.wActionType = 'PRINT' AND mrf.wStatus = 'A'
	INNER JOIN dbo.mFunction AS mf ON mf.wParentCd = @pFunctionCd AND mrf.wFunctionCd = mf.wFunctionCd AND mf.wStatus = 'A' AND mf.wActionType = mrf.wActionType
	WHERE mu.RowID = @pUsrRID

END;




GO
