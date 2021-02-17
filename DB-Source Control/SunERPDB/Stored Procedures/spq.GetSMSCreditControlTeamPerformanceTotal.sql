SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSCreditControlTeamPerformanceTotal]
AS
BEGIN
	SET NOCOUNT ON;

--DECLARE @sResult TABLE(
--	TeamRid BIGINT, 
--	TeamName NVARCHAR(40), 
--	RecStatus CHAR(1), 
--	Total INT,
--	TotalSolutionExp INT
--)
--SELECT * FROM @sResult
--RETURN


	DECLARE 
		@sToday DATE = CAST(dbo.fnUTC8Now() AS DATE),
		@sMaxTagDate DATE,
		@sFilterTag						VARCHAR(1000);

	SELECT @sMaxTagDate = MAX(ccts.TagDate) FROM dbo.CreditControlTagSnapshot ccts
	SELECT @sFilterTag = CAST(ff.RowID AS VARCHAR(1000)) FROM dbo.FunctionFilter ff WHERE ff.SeqNo = -2


	/*
		待跟進 - W
		已跟進 - T
		跟進中 - P	
	*/

	CREATE TABLE #sTeamList (
		AgentCodeIn				VARCHAR(14),
		TeamRid					BIGINT,
		TeamName				NVARCHAR(100),
		IsDownLine				CHAR(1) DEFAULT 'N'
	)
	CREATE TABLE #sTmpFollowDnAgentList (
		AgentCodeIn			VARCHAR(14),
		LvlAgentCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sCreditControlTagSnapshot (
		TagDate					DATE,
		FunctionFilterRid		BIGINT,
		AgentCodeIn				varchar(14),
		SeqNo					int
	)


	;WITH cteCreditTeam AS (
		SELECT 
			ct.RowID AS TeamRid,
			ct.TeamName,
			ctm.UserRID
		FROM dbo.CreditTeam ct
		INNER JOIN dbo.CreditTeamMember ctm
			ON ctm.TeamRid = ct.RowID
		WHERE 
			ctm.RecStatus = 'A'
			AND ct.RecStatus = 'A'
	)
	INSERT INTO #sTeamList
	(
		AgentCodeIn,
		TeamRid,
		TeamName
	)		
	SELECT 
		DISTINCT
		af.AgentCodeIn,
		ISNULL(ctm.TeamRid, 0),
		ISNULL(ctm.TeamName, '')
	FROM dbo.AgentFollow af	
	INNER JOIN RollsMary.dbo.mDepartment md
		ON md.wUserLineGrp = ''
		AND md.wCode = 'CENTRALCREDIT'
		AND af.DeptRid = md.RowID
	INNER JOIN dbo.AgentFollowDtl afd
		ON afd.AgentFollowRid = af.OrgRID
		AND afd.YearMth = ''
		AND afd.[Status] = 'A'
		AND afd.IsMainInCharge = 'Y'
	INNER JOIN RollsMary.dbo.mUsr mu
		ON afd.UsrRid = mu.RowID
	INNER JOIN cteCreditTeam ctm
		ON ctm.UserRID = mu.RowID
	WHERE 
		af.YearMth = ''
		AND af.[Status] = 'A'

	INSERT INTO #sTmpFollowDnAgentList
	(
		AgentCodeIn,
		LvlAgentCodeIn
	)
	SELECT 
		DISTINCT
			mal.wAgentCodeIn,
			mal.wLvlAgentCodeIn
	FROM #sTeamList sfal
	INNER JOIN Rollsmary.dbo.mAgentLevel mal
		ON sfal.AgentCodeIn = mal.wLvlAgentCodeIn
		AND mal.wAgentCodeIn <> mal.wLvlAgentCodeIn
		AND mal.wExpireYearMth = ''

	-- Del有跟進人既Agent
	;WITH cteDnFollowedAgent AS (
		SELECT af.AgentCodeIn
		FROM dbo.AgentFollow af	
		INNER JOIN RollsMary.dbo.mDepartment md
			ON md.wUserLineGrp = ''
			AND md.wCode = 'CENTRALCREDIT'
			AND af.DeptRid = md.RowID
		INNER JOIN dbo.AgentFollowDtl afd
			ON afd.AgentFollowRid = af.OrgRID
			AND afd.YearMth = ''
			AND afd.[Status] = 'A'
			AND afd.IsMainInCharge = 'Y'
		INNER JOIN #sTmpFollowDnAgentList stfdal
			ON stfdal.AgentCodeIn = af.AgentCodeIn
	)			
	DELETE stfdal
	FROM #sTmpFollowDnAgentList stfdal
	INNER JOIN cteDnFollowedAgent cdf
		ON cdf.AgentCodeIn = stfdal.AgentCodeIn

	INSERT INTO #sTeamList
	(
		AgentCodeIn,
		TeamRid,
		TeamName,
		IsDownLine
	)
	SELECT 
		DISTINCT
		stfdal.AgentCodeIn,
        stl.TeamRid,
        stl.TeamName,
		'Y'
	FROM #sTeamList stl
	INNER JOIN #sTmpFollowDnAgentList stfdal
		ON stfdal.LvlAgentCodeIn = stl.AgentCodeIn


	;WITH cteTagList AS (
				SELECT 
					fs.item AS FunctionFilterRid
				FROM dbo.fnSplit(@sFilterTag, ',') fs
			)
	SELECT 
		   ccts.AgentCodeIn,
		   SUM(CASE WHEN miou.wOverdue = 'Y' THEN ISNULL(miou.wOutstanding, 0) ELSE 0 END) AS wOverdueHKD
		INTO
			#sAgentReqFollowLst
		FROM dbo.CreditControlTagSnapshot ccts
		INNER JOIN RollsMary.dbo.mAgent a 
		ON ccts.AgentCodeIn = a.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mAgentIOU AS miou
		ON miou.wAgentCodeIn = ccts.AgentCodeIn
		   AND miou.wMType <> 'CH'
		INNER JOIN cteTagList ctl
			ON ctl.FunctionFilterRid = ccts.FunctionFilterRid
		WHERE 
			miou.wCheckOutDateTime IS NOT NULL
		AND
			a.wStatus <> 'T'
		AND 
			a.wAgentLevel >= 3
		AND
			ccts.TagDate = @sMaxTagDate
		AND
			EXISTS
				(SELECT 1 FROM #sTeamList tl WHERE tl.AgentCodeIn = ccts.AgentCodeIn)
		GROUP BY
			ccts.AgentCodeIn

	INSERT INTO #sCreditControlTagSnapshot
	(
	    TagDate,
	    FunctionFilterRid,
	    AgentCodeIn,
		SeqNo
	)	
	SELECT 
		DISTINCT
		ccs.TagDate ,
		ccs.FunctionFilterRid ,
		ccs.AgentCodeIn,
		ff.SeqNo
	FROM dbo.CreditControlTagSnapshot ccs
	INNER JOIN dbo.FunctionFilter ff
		ON ccs.FunctionFilterRid = ff.RowID
	INNER JOIN #sAgentReqFollowLst sfal
		ON sfal.AgentCodeIn = ccs.AgentCodeIn
	WHERE 
		TagDate = @sMaxTagDate
		AND ff.IsGenTag = 'Y'

	;WITH cteFollowingStatus AS ( --added on 30/10/2019 
			SELECT 
				ccts.AgentCodeIn, 
				CASE WHEN ccc.NextFollowDate > @sToday THEN 'T'
					WHEN CONVERT(DATE, ccc.UpdDT) >= @sToday THEN 'P' 
					ELSE 'W' 
				END AS RecStatus
			FROM #sCreditControlTagSnapshot ccts	
			LEFT JOIN dbo.CreditControlContact ccc
				ON ccc.AgentCodeIn = ccts.AgentCodeIn
				AND ccc.RecStatus = 'A'
			WHERE
				ccts.SeqNo = -1
		),
	cteData AS
	(
		SELECT 
			   cfs.RecStatus,
			   CASE WHEN ccc.SolutionExpDate = @sToday THEN 1 ELSE 0 END AS TotalSolutionExp,
			   tl.TeamRid, 
			   ISNULL(tl.TeamName, '') AS TeamName,
			   sarfl.AgentCodeIn
		FROM #sAgentReqFollowLst           AS sarfl
		INNER JOIN #sTeamList           AS tl
			ON tl.AgentCodeIn = sarfl.AgentCodeIn
		LEFT JOIN cteFollowingStatus cfs 
			ON cfs.AgentCodeIn = sarfl.AgentCodeIn
		LEFT JOIN dbo.CreditControlContact ccc 
				ON ccc.AgentCodeIn = sarfl.AgentCodeIn
				AND ccc.RecStatus = 'A'
		--WHERE 
		--	(
		--		ISNULL(tl.IsDownLine, 'N') = 'N' 
		--		OR (tl.IsDownLine = 'Y' AND ISNULL(sarfl.wOverdueHKD, 0) <> 0))
	)
	SELECT 
		d.TeamRid, 
		d.TeamName, 
		d.RecStatus,
		COUNT(1) AS Total,
		SUM(d.TotalSolutionExp) AS TotalSolutionExp
	FROM cteData AS d
	GROUP BY 
		d.TeamRid, 
		d.TeamName,
		d.RecStatus
	ORDER BY d.TeamName;

	IF OBJECT_ID('tempdb..#sAgentReqFollowLst') IS NOT NULL
		DROP TABLE #sAgentReqFollowLst;
	
	IF OBJECT_ID('tempdb..#sTeamList') IS NOT NULL
		DROP TABLE #sTeamList;

	IF OBJECT_ID('tempdb..#sTmpFollowDnAgentList') IS NOT NULL
		DROP TABLE #sTmpFollowDnAgentList;

	IF OBJECT_ID('tempdb..#sCreditControlTagSnapshot') IS NOT NULL
		DROP TABLE #sCreditControlTagSnapshot;
END

GO
