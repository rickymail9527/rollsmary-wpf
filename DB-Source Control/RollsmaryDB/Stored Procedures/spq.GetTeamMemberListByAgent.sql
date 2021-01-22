SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTeamMemberListByAgent] (
	@pAgentCodeIn VARCHAR(14),
	@pDeptRid BIGINT,
	@pTeamRid BIGINT
	/*
		exec [spq].[GetTeamMemberListByAgent] '', 0, 0
	*/
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	-- Insert statements for procedure here
	SELECT mafd.RowID ,
           maf.wCurDateTime ,
           maf.wAgentCodeIn ,
           maf.wDeptRid ,
           maf.wTeamRid ,
           mafd.wAgentFollowRid ,
           mafd.wUsrRid ,
           mafd.wStatus ,
		   mafd.wIsMainInCharge,
		   mafd.wIsComm,
		   mu.wCName,
           mafd.wUpdBy ,
           mafd.wUpdDt
	FROM dbo.mAgentFollow maf
	INNER JOIN dbo.mAgentFollowDtl mafd
		ON mafd.wAgentFollowRid = maf.RowID
		AND mafd.wYearMth  = ''
	INNER JOIN dbo.mUsr mu
		ON mu.RowID = mafd.wUsrRid
	WHERE (
			maf.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			maf.wDeptRid = @pDeptRid
			OR @pDeptRid = 0
			)
		AND (
			maf.wTeamRid = @pTeamRid
			OR @pTeamRid = 0
			)
		AND maf.wStatus = 'A'
		AND mafd.wStatus = 'A'
		AND maf.wYearMth = ''
END
GO
