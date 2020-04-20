SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



--USE [RollsMary]
--GO
--/****** Object:  StoredProcedure [spq].[GetAgentFollow]    Script Date: 26/6/2018 14:07:38 ******/
--SET ANSI_NULLS ON
--GO
--SET QUOTED_IDENTIFIER ON
--GO



CREATE PROCEDURE [spq].[GetAgentFollowByDeptCode] (

	
	@pDeptCode varchar(15)
	
	/*
		exec [spq].[GetAgentFollow] '',10,'','A',1,99999
		
	*/
	)
	
AS
BEGIN
	--SELECT maf.RowID ,
 --          maf.wCurDateTime ,
        SELECT DISTINCT  maf.wAgentCodeIn --,
           --ma.wAgentCode_Display ,
           --maf.wDeptRid ,
           --dp.wCode AS wDepartmentCode ,
           --maf.wTeamRid ,
           --mt.wName AS wTeamName ,
           --maf.wStatus ,
           --maf.wUpdBy ,
           --mu.wCName AS wUpdByCName ,
           --maf.wUpdDt 
	FROM mAgentFollow maf
	INNER JOIN mDepartment dp
	ON dp.RowID = maf.wDeptRid
	--INNER JOIN mAgentFollowDtl mafd
	--ON maf.RowID = mafd.wAgentFollowRid AND mafd.wStatus = 'A' AND mafd.wYearMth = ''
	--INNER JOIN dbo.mAgent ma
	--ON ma.wAgentCodeIn = maf.wAgentCodeIn
	--LEFT JOIN dbo.mTeam mt
	--ON mt.RowID = maf.wTeamRid AND mt.wYearMth = ''
	--LEFT JOIN dbo.mUsr mu
 --   ON maf.wUpdBy = mu.RowID
	WHERE dp.wCode = @pDeptCode AND maf.wStatus = 'A' AND maf.wYearMth = ''
	
	
END


GO
