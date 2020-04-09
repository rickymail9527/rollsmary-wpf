SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlAgentFollowDtl_ByAgentCodeIn] (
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
		mafd.AgentFollowRid AS wAgentFollowRid,
		mafd.UsrRid AS wUsrRid,
		mu.wCName,
		mu.wPrivateTelCountryCode + '-' + mu.wPrivateTel AS wTel,
		mafd.Status AS wStatus,
		mafd.IsMainInCharge AS wIsMainInCharge,
		mafd.UpdBy AS wUpdBy,
		mu2.wCName AS wUpdByCName,
		mafd.UpdDt AS wUpdDt
	FROM SUNERP.dbo.AgentFollow maf 
	INNER JOIN SUNERP.dbo.AgentFollowDtl mafd
	ON mafd.AgentFollowRid = maf.RowID
	INNER JOIN dbo.mUsr mu
		ON mu.RowID = mafd.UsrRid
	INNER JOIN dbo.mDepartment md ON md.RowID = maf.DeptRid AND md.wCode='CENTRALCREDIT'
	LEFT JOIN dbo.mUsr mu2
		ON mafd.UpdBy = mu2.RowID
	WHERE (
			maf.AgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND mafd.YearMth = ''
		AND (
			mafd.Status = @pStatus
			OR @pStatus IS NULL
			)
END

GO
