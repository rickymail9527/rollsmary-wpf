SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMDCommFollow]
	/*
	版面:報表 MD報表 業績歸屬報表
	 exec [spq].[GetRptMDCommFollow] '201807'
	*/
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pUsrID varchar(15),
	@pUsrCName nvarchar(30)
AS
BEGIN
	SET NOCOUNT ON;

	IF (SELECT MAX(wYearMth) FROM mAgentFollow) < @pYearMth BEGIN
		SET @pYearMth = ''
	END

	SELECT maf.wTeamRid AS wTeamRid, 
		mt.wName AS wTeamName, 
		mafd.wUsrRid AS wUsrRid, 
		mu.wUsrId  AS wUsrId, 
		mu.wCName AS wUsrName, 
		maf.wAgentCodeIn, 
		ma.wAgentCode_Display, 
		ma.wCName AS wAgentName, 
		mafd.wStatus, 
		mafd.wIsComm
	FROM dbo.mAgentFollowDtl mafd
	INNER JOIN dbo.mAgentFollow maf ON maf.wOrgRID = mafd.wAgentFollowRid AND maf.wYearMth = mafd.wYearMth
	INNER JOIN dbo.mTeam mt ON maf.wTeamRid = mt.RowId
	INNER JOIN dbo.mUsr mu ON mafd.wUsrRid = mu.RowID
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = maf.wAgentCodeIn
	WHERE (mafd.wIsComm = 'Y' OR mafd.wStatus = 'A') AND mafd.wYearMth = @pYearMth AND maf.wDeptRid = 28
	AND ((ISNULL(@pAgentCodeIn,'') = '') OR maf.wAgentCodeIn = @pAgentCodeIn)
	AND ((ISNULL(@pUsrID,'') = '') OR mafd.wUsrRid = @pUsrID)
	AND ((ISNULL(@pUsrCName,'') = '') OR mu.wCName = @pUsrCName)
	ORDER BY mt.wName, mu.wName, ma.wAgentCode_Display
END

GO
