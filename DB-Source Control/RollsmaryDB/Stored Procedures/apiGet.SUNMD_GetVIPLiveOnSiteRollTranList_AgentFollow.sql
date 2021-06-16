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

CREATE PROCEDURE [apiGet].[SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollow] (
	
	
	@pCompNo INT = 0,
	@pUsrId BIGINT,
	@pRollTranNo VARCHAR(20)

	
	/*
		exec [apiGet].[SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollow] 10,0
		
	*/
	)
	
AS
BEGIN
	----DBML
	/*
	DECLARE @rtn TABLE (
		wAgentCodeIn VARCHAR(14), 
		wCName NVARCHAR(20), 
		wName VARCHAR(30), 
		wIsMainInCharge CHAR(1),  
		wTeamName NVARCHAR(20),
		wUsrId VARCHAR(15),
		wADAccount VARCHAR(40)

		)

	SELECT *
	FROM @rtn r

	RETURN
	--*/

	

	CREATE TABLE #sVIPAgent (
		wAgentCodeIn VARCHAR(14)
	 );
	
	INSERT INTO #sVIPAgent
	EXEC [spq].[GetAgentFollowByDeptCode] 'HOUSEKEEPER'


	;WITH cteRollTran AS(
		SELECT rt.wAgentCodeIn,
			rt.wTranNo,
			rt.wInDateTime,
			rt.wOutDateTime,
			rt.wCompNo,
			rt.wRollingKey,
			rt.wCurrCode,
			rt.wStatus
		FROM eRollTran rt
		INNER JOIN #sVIPAgent md
		ON md.wAgentCodeIN = rt.wAgentCodeIn
		WHERE  (
				rt.wCompNo = @pCompNo
				OR ISNULL(@pCompNo, 0) = 0
				)
			AND (
				rt.wTranNo = @pRollTranNo
				OR ISNULL(@pRollTranNo , '') = ''
				)
			AND 
				rt.wStatus = 'O'
	)
	
		SELECT DISTINCT rt.wAgentCodeIn, mu.wCName, mu.wName, mafd.wIsMainInCharge,  mt.wName AS wTeamName, mu.wUsrId, mu.wADAccount
		FROM 
		cteRollTran rt
		INNER JOIN dbo.mAgentFollow maf
		ON maf.wAgentCodeIn = rt.wAgentCodeIn
		INNER JOIN mAgentFollowDtl mafd
		ON maf.RowID = mafd.wAgentFollowRid AND mafd.wStatus = 'A' AND mafd.wYearMth = ''
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = maf.wAgentCodeIn		
		INNER JOIN dbo.mDepartment md
			ON md.RowID = maf.wDeptRid
		INNER JOIN dbo.mTeam mt
			ON mt.RowID = maf.wTeamRid
			AND mt.wYearMth = ''
		INNER JOIN dbo.mUsr mu
			ON mafd.wUsrRid = mu.RowID
		WHERE 
			 maf.wStatus = 'A'
			AND maf.wYearMth = ''
			AND md.wCode ='HOUSEKEEPER'
	
	IF OBJECT_ID('tempdb..#sVIPAgent') IS NOT NULL
	DROP TABLE #sVIPAgent
END



GO
