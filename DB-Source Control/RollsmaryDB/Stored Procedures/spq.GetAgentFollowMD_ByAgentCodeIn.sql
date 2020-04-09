SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentFollowMD_ByAgentCodeIn] (
	/*
		版面: 代理跟進管理, 代理跟進記錄
	*/
	@pAgentCodeIn VARCHAR(14)
	/*
		exec [spq].[GetAgentFollowDtl_ByAgentCodeIn]  '1000010180', 'A'
	*/
	)
AS
BEGIN
	SELECT mafd.RowID,
		mafd.wAgentFollowRid,
		mafd.wUsrRid,
		mu.wCName,
		mafd.wIsMainInCharge
	FROM dbo.mAgentFollow maf
	INNER JOIN dbo.mAgentFollowDtl mafd
	ON mafd.wAgentFollowRid = maf.RowID
	INNER JOIN dbo.mUsr mu
		ON mu.RowID = mafd.wUsrRid
	LEFT JOIN dbo.mUsr mu2
		ON mafd.wUpdBy = mu2.RowID
	WHERE
		maf.wAgentCodeIn = @pAgentCodeIn
		AND mafd.wYearMth = ''
		AND maf.wStatus = 'A' AND mafd.wStatus = 'A'
END
GO
