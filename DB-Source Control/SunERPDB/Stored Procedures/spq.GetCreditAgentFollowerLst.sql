SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditAgentFollowerLst] (
	/*
		版面: 代理跟進管理, 代理跟進記錄

	*/	
	@pAgentCodeIn VARCHAR(14)='',	
	@pUsrId      VARCHAR(15)='',
	@pLangCd      VARCHAR(10)
	/*
		exec [spq].[GetAgentFollow] '1000049270',10,'','A',1,20		
	*/
	)	
AS
BEGIN

     SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

	;WITH cteAgentFollow AS (
		SELECT DISTINCT maf.RowID,			
			ma.wAgentCode_Display AS AgentCode_Display,
			ma.wCName AS AgentCode_Name,						
			agentfollower.wCName AS FollowUsrName,
			mu.wCName AS UpdByName,
			maf.UpdDt AS UpdDate
	
		FROM dbo.AgentFollow maf
		INNER JOIN dbo.AgentFollowDtl mafd
		ON maf.RowID = mafd.AgentFollowRid AND mafd.[Status] = 'A' AND mafd.YearMth = ''
		INNER JOIN RollsMary.dbo.mAgent ma
			ON ma.wAgentCodeIn = maf.AgentCodeIn	
		INNER JOIN RollsMary.dbo.mUsr agentfollower ON mafd.UsrRid=agentfollower.RowID			
		LEFT JOIN RollsMary.dbo.mDepartment md
			ON md.RowID = maf.DeptRid
		LEFT JOIN RollsMary.dbo.mTeam mt
			ON mt.RowID = maf.TeamRid
			AND mt.wYearMth = ''
		LEFT JOIN RollsMary.dbo.mUsr mu
			ON maf.UpdBy = mu.RowID
		WHERE (maf.AgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')	AND
              (agentfollower.wUsrId=@pUsrId OR @pUsrId='')
	)
	SELECT maf.RowID ,
           maf.AgentCode_Display ,
		   maf.AgentCode_Name,
		   maf.FollowUsrName,		  
		   maf.UpdByName,
           maf.UpdDate       
	FROM cteAgentFollow AS maf		
	

END



GO
