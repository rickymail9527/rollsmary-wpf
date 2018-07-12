SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNMD_GetAgentFollowList] (
	/*
		SUN MD 1.1 GetAgentFollowList

		EXEC [apiGet].[SUNMD_GetAgentFollowList] '1000013712'
	*/
	@pUsrId AS VARCHAR(30)
	)
AS
BEGIN
	DECLARE @sUsrRid BIGINT

	SELECT @sUsrRid = mu.RowID
	FROM dbo.mUsr mu
	WHERE mu.wUsrId = @pUsrId

	SELECT ma.wAgentCodeIn,
		ma.wAgentCode_Display,
		ma.wCName AS wAgentCName
	FROM dbo.mAgentFollowDtl mafd
	INNER JOIN dbo.mAgentFollow maf
		ON maf.RowID = mafd.wAgentFollowRid
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = maf.wAgentCodeIn
	WHERE mafd.wUsrRid = @sUsrRid
		AND mafd.wStatus = 'A'
		AND maf.wStatus = 'A'
		--AND mafd.wIsMainInCharge = 'Y'   --OP#15804  API : ApiSUNMD 的 GetAgentFollowList 把isMainIncharge 的checking 拿掉
		AND mafd.wYearMth = ''
	GROUP BY  ma.wAgentCodeIn,
		ma.wAgentCode_Display,
		ma.wCName
	ORDER BY ma.wAgentCode_Display;

END
GO
