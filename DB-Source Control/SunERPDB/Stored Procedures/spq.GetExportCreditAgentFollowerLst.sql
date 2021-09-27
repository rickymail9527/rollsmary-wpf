SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE pROCEDURE [spq].[GetExportCreditAgentFollowerLst] (	
	@pAgentCodeIn VARCHAR(14)='',	
	@pUsrId      VARCHAR(15)='',
	@pLangCd      VARCHAR(10)
	/*
		跟進人名單匯出
	*/
	)	
AS
BEGIN

     SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

	;WITH cteAgentLabel AS (	
		SELECT ma.wAgentCodeIn,
			   mae.wStopM,
			   ma.wIsDirectCreditAcc,
			   mae.wCreditBlackList,
			   CASE WHEN SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * ISNULL(cp.wFxRate, 1))>0 THEN 'Y'ELSE 'N'END IsShare
		FROM RollsMary.dbo.mAgent ma
		LEFT JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mAgentBal ab ON ab.wAgentCodeIn=ma.wAgentCodeIn
	    LEFT JOIN RollsMary.dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp ON ab.wCurrCode = cp.wCurr
		GROUP BY ma.wAgentCodeIn,
			   mae.wStopM,
			   ma.wIsDirectCreditAcc,
			   mae.wCreditBlackList
	 ),	cteAgentFollow AS (
		SELECT DISTINCT 
			ma.wAgentCodeIn AS AgentCodeIn,
			ma.wAgentCode_Display AS AgentCode_Display,
			ma.wCName AS Agent_CName,						
			agentfollower.wCName AS FollowUsrName,
			mu.wCName AS UpdByName,
			maf.UpdDt AS UpdDate,		
            cteal.wStopM AS IsStopM,
            cteal.wIsDirectCreditAcc AS IsDirectCreditAcc,
            cteal.wCreditBlackList AS IsBadDebt ,
            cteal.IsShare		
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
	    LEFT JOIN cteAgentLabel cteal ON cteal.wAgentCodeIn=ma.wAgentCodeIn
		WHERE (maf.AgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')	AND
              (agentfollower.wUsrId=@pUsrId OR @pUsrId='')
	)
	SELECT  maf.AgentCodeIn,
           maf.AgentCode_Display,
           maf.Agent_CName,
		   maf.IsStopM,
           maf.IsDirectCreditAcc,
           maf.IsBadDebt,
           maf.IsShare,
           maf.FollowUsrName    
	FROM cteAgentFollow AS maf		
	

END



GO
