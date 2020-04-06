SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--EXEC [spq].[GetEAgentMDLst] '1000010180','','','','','','','','',''
CREATE PROCEDURE [spq].[GetEAgentLastRecord]
(
	@pAgentCodeIn	varchar(14),
	@pIDNo		varchar(50)
	--@pAgentType		varchar(15),
	--@pMarketLevelType varchar(20),
	--@pNationality	varchar(3),
	--@pSex			varchar(1),	
	--@pIsMDAgent		varchar(1)

)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	
	SELECT TOP 1 eam.RowID, eam.AgentCodeIn AS wAgentCodeIn,eam.DeptRid AS wDeptRid,eam.TeamRid AS wTeamRid,eam.FollowBy AS wFollowBy,eam.FollowDt AS wFollowDt
		,mu.wPrivateTel
	FROM SUNERP.dbo.AgentMD eam
	LEFT JOIN dbo.mUsr mu ON eam.FollowBy = mu.RowID
	WHERE ((eam.AgentCodeIn = @pAgentCodeIn) 
	OR (ISNULL(@pAgentCodeIn,'') = '' AND @pIDNo = eam.IDNo)
	)
	AND eam.RecStatus = 'C'
	ORDER BY eam.CurDateTime DESC
	
END

GO
