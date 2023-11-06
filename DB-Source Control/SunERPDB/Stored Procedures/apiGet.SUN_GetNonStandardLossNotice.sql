SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetNonStandardLossNotice]
(   
	  @pRowID BIGINT,
	  @pUserID BIGINT
)
AS
BEGIN
SET NOCOUNT ON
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

	SELECT
	nsln.RowID,
		nsln.CompNo,
		nsln.AgentCodeIn,
		nsln.RefNo,
		nsln.Title,
		nsln.Reason,
		nsln.RecType,
		nsln.RecDate,
		nsln.RecStatus,
		nsln.CrtTimestamp,
		nsln.CrtBy,
		crtBy.wCName AS CrtByCName,
		crtBy.wUsrId AS CrtByUsrID,
		nsln.UpdDT,
		nsln.UpdBy,
		updBy.wCName AS UpdByCName,
		nsln.SubmittedDT,
		wAgentCode_Display AS AgentCode_Display,
		a.wCName AS AgentCName,
		a.wEName AS AgentEName,
		a.wNickName AS AgentNickName
	FROM
		[dbo].[NonStandardLossNotice] nsln
	INNER JOIN
		[RollsMary].[dbo].[mAgent] a
	ON nsln.AgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] crtBy
	ON nsln.CrtBy = crtBy.RowID
	LEFT JOIN
		[RollsMary].[dbo].[mUsr] updBy
	ON nsln.UpdBy = updBy.RowID
	WHERE
		nsln.RowID = @pRowID
	AND
		(nsln.CrtBy = @pUserID OR @sViewOthersAllowed = 1)
END
GO
