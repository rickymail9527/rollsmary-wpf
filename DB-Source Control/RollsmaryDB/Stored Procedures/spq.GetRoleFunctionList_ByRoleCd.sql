SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRoleFunctionList_ByRoleCd](
	@pRoleRid	AS BIGINT,
	@dRoleCd	AS VARCHAR(15),
	@pMsg		AS VARCHAR(100) OUTPUT
)AS
BEGIN TRY
	SET NOCOUNT ON;
	SET @pMsg = 'OK';

	WITH rTemp AS (
	SELECT wFunctionCd,wActionType,MIN(wStatus) AS wStatus
		FROM mRoleFunction
		WHERE wRoleRid = @pRoleRid
		GROUP BY wFunctionCd,wActionType
	)
	SELECT ISNULL(r.wStatus,'T') AS wRoleStatus,f.wFunctionCd, f.wParentCd, f.wNamespace, f.wActionType, f.wStatus, f.wDllName, f.wSort, 
			f.wChkStaffCard, f.wChkActionCode, f.wChkAuthStaffCard, f.wChkAuthActionCode, f.wChkIVR, f.wIsKeepLog, f.wDesc
		FROM mFunction AS f LEFT OUTER JOIN	
			rTemp AS r ON f.wFunctionCd = r.wFunctionCd AND f.wActionType = r.wActionType
		WHERE f.wStatus = 'A';

END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';
END CATCH

GO
