SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentFollowDtl] (
	/*
		版面: 代理跟進管理, 代理跟進記錄
	*/
	@pAgentFollowRid BIGINT,
	@pStatus CHAR(1)
	/*
		exec [spq].[GetAgentFollowDtl] 0, NULL
	*/
	)
AS
BEGIN
	SELECT mafd.RowID,
		mafd.wAgentFollowRid,
		mafd.wUsrRid,
		mu.wCName,
		mafd.wStatus,
		mafd.wIsMainInCharge,
		mafd.wIsComm,
		'N' AS wIsNewComm,
		mu.wADAccount,
		mafd.wUpdBy,
		mu2.wCName AS wUpdByCName,
		mafd.wUpdDt
	FROM dbo.mAgentFollowDtl mafd
	INNER JOIN dbo.mUsr mu
		ON mu.RowID = mafd.wUsrRid
	LEFT JOIN dbo.mUsr mu2
		ON mafd.wUpdBy = mu2.RowID
	WHERE (
			mafd.wAgentFollowRid = @pAgentFollowRid
			OR @pAgentFollowRid = 0
			)
		AND mafd.wYearMth = ''
		AND (
			mafd.wStatus = @pStatus
			OR @pStatus IS NULL
			)
END
GO
