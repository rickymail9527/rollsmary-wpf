SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetAgentFollowByIsComm] (
	/*
		版面: MD週期跟進管理

		select * FROM mAgentFollow maf
		select * from mDepartment
		select * from mAgentFollowDtl
		exec   [spq].[GetAgentFollowByIsComm] '201803' , 0,'','N', 'ACCOUNT'

	*/	
	@pYearMth varchar(6),
   	@pTeamRID BigInt ,
	@pStatus varchar(1),
	@pIsComm varchar(1), 
	@pDeptCode VARCHAR(30)
	)
AS
BEGIN			            

			WITH Summary AS (SELECT 
			ROW_NUMBER() OVER(PARTITION BY maf.wTeamRid,maf.wAgentCodeIn,mafd.wUsrRid ORDER BY mafd.wUpdDt DESC) AS RowNo ,
			mafd.RowID ,
			maf.wTeamRid AS wTeamRid, 
			mt.wName AS wTeamName, 
			mafd.wUsrRid AS wUsrRid, 
			mu.wUsrId  AS wUsrId, 
			mu.wCName AS wUsrName, 
			maf.wAgentCodeIn, 
			ma.wAgentCode_Display, 
			ma.wCName AS wAgentName, 
 			mafd.wStatus,	
			mafd.wIsComm,
			mafd.wYearMth,			
			mafd.wAgentFollowRid,
			maf.wDeptRid,
			DP.wCName
			FROM mAgentFollow maf
			INNER JOIN mDepartment dp
			ON dp.RowID = maf.wDeptRid
			INNER JOIN dbo.mTeam mt ON maf.wTeamRid = mt.RowId
			INNER JOIN  mAgentFollowDtl mafd ON maf.wOrgRID = mafd.wAgentFollowRid AND maf.wYearMth = mafd.wYearMth
			INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = maf.wAgentCodeIn
			INNER JOIN dbo.mUsr mu ON mu.RowID = mafd.wUsrRid
			--WHERE dp.wCode=@pDeptCode  
			--AND (mafd.wStatus =  @pStatus OR @pStatus='') AND mafd.wYearMth = @pYearMth AND (mafd.wIsComm = @pIsComm OR @pIsComm='')AND (maf.wTeamRid=@pTeamRID OR @pTeamRID=0)
			)
			SELECT RowID,wAgentFollowRid,wTeamRid,wTeamName,wUsrRid,wUsrId,wUsrName,wAgentCodeIn,wAgentCode_Display,wAgentName,wStatus,wIsComm,wYearMth,wDeptRid
			FROM  Summary WHERE RowNo=1  
			ORDER BY wAgentCodeIn 
			
END


GO
