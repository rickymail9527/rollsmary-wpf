SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentFollowDtl_ByAgentCodeIn] (
	/*
		版面: 代理跟進管理, 代理跟進記錄
	*/
	@pAgentCodeIn VARCHAR(14),
	@pStatus CHAR(1)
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
		mu.wPrivateTelCountryCode + '-' + mu.wPrivateTel AS wTel,
		mafd.wStatus,
		mafd.wIsMainInCharge,
		mafd.wUpdBy,
		mu2.wCName AS wUpdByCName,
		mafd.wUpdDt
	FROM dbo.mAgentFollow maf
	INNER JOIN dbo.mAgentFollowDtl mafd
	ON mafd.wAgentFollowRid = maf.RowID
	INNER JOIN dbo.mUsr mu
		ON mu.RowID = mafd.wUsrRid
	LEFT JOIN dbo.mUsr mu2
		ON mafd.wUpdBy = mu2.RowID
	WHERE (
			maf.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND mafd.wYearMth = ''
		AND (
			mafd.wStatus = @pStatus
			OR @pStatus IS NULL
			)
END
GO
