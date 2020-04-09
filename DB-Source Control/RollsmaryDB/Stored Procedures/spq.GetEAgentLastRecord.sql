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
	
	SELECT TOP 1 eam.RowID, eam.wAgentCodeIn,eam.wDeptRid,eam.wTeamRid,eam.wFollowBy,eam.wFollowDt
		,mu.wPrivateTel
	FROM dbo.eAgentMD eam
	LEFT JOIN dbo.mUsr mu ON eam.wFollowBy = mu.RowID
	WHERE ((eam.wAgentCodeIn = @pAgentCodeIn) 
	OR (ISNULL(@pAgentCodeIn,'') = '' AND @pIDNo = eam.wIDNo)
	)
	AND eam.wStatus = 'C'
	ORDER BY eam.wCurDateTime DESC
	
END

GO
