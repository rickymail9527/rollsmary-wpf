SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditFollowSnapshotBar]
/*
	Description:
	************
	信貸v4	跟進歷史記錄 bar 
	普通User: 個人
	審批者 + 唔係組長: 集團 + 所有小組  + 個人(如有)
	審批者 + 小組組長 : 集團 + 自己小組 + 個人(如有)
	部門主管 : 所有小組 + 集團
	總裁 : 所有小組 + 集團
	Remarks: 
	********
	       
	Example Execution:
	******************
	exec [spq].[GetCreditFollowSnapshotBar] 1000001693
  exec [spq].[GetCreditFollowSnapshotBar] 100000010000

	*/
	
    @pUsrRID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	-- /*

	/*
	DECLARE @sResult TABLE
	(
		TeamRID				BIGINT, -- 0: 集團
		TeamName			NVARCHAR(100), 
		FollowedCount		INT, -- 已跟進 Count
		WaitingCount		INT, -- 待審批 Count
		NotFollowedCount	INT, -- 待跟進 Count
		RecordCount			INT -- 集團/ 小組 Count
	)
	select * from @sResult 
	-- */

	DECLARE
	@sUsrRID BIGINT = @pUsrRID;

	CREATE TABLE #sTeamList(
	TeamRID BIGINT,
	TeamName NVARCHAR(100)
	)

	CREATE TABLE #sResult (
	RowNum     BIGINT  PRIMARY KEY,
	TeamRID				BIGINT, -- 0: 集團
	TeamName			NVARCHAR(100), 
	FollowedCount		INT, -- 已跟進 Count
	WaitingCount		INT, -- 待審批 Count
	NotFollowedCount	INT, -- 待跟進 Count
	RecordCount			INT -- 集團/ 小組 Count

	)
	CREATE TABLE #sStatusCount (
	RecType NVARCHAR(20),
	RecStatus CHAR(1),
	RecCount INT,
	TeamRID  BIGINT
	)
	
	CREATE TABLE #sCreditFollowSnapshot(
	TeamRID BIGINT,
	CreditFollowRID BIGINT,
	AgentCodeIn VARCHAR(14),
	RecStatus char(1) 
	)


	
	DECLARE @sIsLeader CHAR(1) = 'N',
	@sApproverType VARCHAR(20)
	SELECT @sApproverType = ApproverType FROM dbo.Approver
	WHERE @sUsrRID = UserID
	AND RecStatus = 'A'
	AND GroupType = 'CREDITNOTICEV2'

	SELECT @sIsLeader = IsLeader FROM dbo.CreditTeamMember
	WHERE UserRID = @sUsrRID 
	AND RecStatus = 'A'

	DECLARE @sRightStatus_CreditFollow CHAR(1) = 'N', --個人
	@sRightStatus_AllTeam CHAR(1) = 'N', --所有TEAM
	@sRightStatus_CreditFollowGroup CHAR(1) = 'N', --集團
	@sRightStatus_Team CHAR(1) = 'N'--自己TEAM
	
	SELECT
	@sRightStatus_CreditFollow = CASE WHEN (@sApproverType IN ('APPROVER', 'READONLY') OR @sApproverType IS NULL ) THEN 'Y' ELSE 'N' END, -- CreditFollow - char(1)
	@sRightStatus_AllTeam = CASE WHEN (@sApproverType IN ('PRESIDENT', 'SUPERVISOR') OR (@sApproverType = 'APPROVER' AND @sIsLeader = 'N')) THEN 'Y' ELSE 'N' END, -- AllTeam - char(1)
	@sRightStatus_CreditFollowGroup = CASE WHEN (@sApproverType != 'READONLY' AND @sApproverType IS NOT NULL ) THEN 'Y' ELSE 'N' END, -- CreditFollowGroup - char(1)
	@sRightStatus_Team = CASE WHEN @sApproverType = 'APPROVER' AND @sIsLeader = 'Y' THEN 'Y' ELSE 'N' END  -- Team - char(1)

	INSERT INTO #sCreditFollowSnapshot
	(
	    TeamRID,
	    CreditFollowRID,
		AgentCodeIn,
	    RecStatus
	)
	SELECT DISTINCT
	    CreditTeamRID,
		CreditFollowRID,
		AgentCodeIn,
	    RecStatus
	FROM dbo.CreditFollowSnapshot
	WHERE DataType = 'LIVE'


		IF @sRightStatus_Team = 'Y'
	BEGIN
		INSERT INTO #sTeamList
		(
			TeamRID,
			TeamName
		)
		SELECT DISTINCT
		ctm.TeamRID,
		ct.TeamName
		FROM dbo.CreditTeamMember ctm
		INNER JOIN dbo.CreditTeam ct 
		ON ctm.TeamRID = ct.RowID
		WHERE ctm.RecStatus = 'A' 
		AND ctm.UserRID = @sUsrRID
		AND ct.RecStatus = 'A'
		AND ctm.IsLeader = 'Y'
	END
	IF @sRightStatus_AllTeam = 'Y'
	BEGIN
		INSERT INTO #sTeamList
		(
			TeamRID,
			TeamName
		)
		SELECT DISTINCT
		ctm.TeamRID,
		ct.TeamName
		FROM dbo.CreditTeam ct
		INNER JOIN dbo.CreditTeamMember ctm 
		ON ctm.TeamRID = ct.RowID
		WHERE ctm.RecStatus = 'A' 
		AND ct.RecStatus = 'A'
	END

	;WITH cteFollowSnapshot AS (
	SELECT
	N'個人' AS RecType,
	0 AS RecCount,
	0 AS TeamRID
	UNION 
	SELECT
	N'集團' AS RecType,
	0 AS RecCount,
	0 AS TeamRID
	)
	INSERT INTO #sStatusCount
	(	RecType,
	    RecStatus,
	    RecCount,
		TeamRID
	)
	SELECT cfss.RecType, scfss.RecStatus, COUNT(scfss.RecStatus) , 0 
	FROM cteFollowSnapshot cfss
	LEFT JOIN #sCreditFollowSnapshot scfss
	ON scfss.CreditFollowRID = @sUsrRID	
	WHERE @sRightStatus_CreditFollow = 'Y'
	AND cfss.RecType = N'個人'
	GROUP BY scfss.RecStatus, cfss.RecType
	UNION ALL 
	SELECT cfss.RecType, scfss.RecStatus, COUNT(scfss.RecStatus) , 0 
	FROM cteFollowSnapshot cfss 
	LEFT JOIN #sCreditFollowSnapshot scfss 
	ON scfss.TeamRID <> 0
	WHERE @sRightStatus_CreditFollowGroup = 'Y'
	AND cfss.RecType = N'集團'
	GROUP BY scfss.RecStatus, cfss.RecType
	UNION ALL 
	SELECT stl.TeamName, scfss.RecStatus, COUNT(scfss.RecStatus), stl.TeamRID FROM #sTeamList stl
	LEFT JOIN #sCreditFollowSnapshot scfss
	ON stl.TeamRID = scfss.TeamRID
	GROUP BY scfss.RecStatus, stl.TeamName, stl.TeamRID

	;WITH cteGroupStatusCount AS (
	SELECT * FROM (
	SELECT RecType,
           RecStatus,
           RecCount,
		   TeamRID FROM #sStatusCount
	) AS SourceTable PIVOT(MAX(RecCount) FOR RecStatus IN(F,W,N)) AS PivotTable
	),
	cteRecCount AS (
	SELECT RecType, SUM(RecCount) AS Total FROM #sStatusCount
	GROUP BY RecType
	)
	INSERT INTO #sResult
	(	RowNum,
	    TeamRID,
	    TeamName,
	    FollowedCount,
	    WaitingCount,
	    NotFollowedCount,
	    RecordCount
	)
	SELECT 
	ROW_NUMBER() OVER(ORDER BY cgsc.TeamRID),
	cgsc.TeamRID,
	cgsc.RecType AS TeamName,
	ISNULL(cgsc.F, 0) AS FollowedCount,
	ISNULL(cgsc.W, 0) AS WaitingCount,
	ISNULL(cgsc.N, 0) AS NotFollowedCount,
	ISNULL(crc.Total, 0) AS RecordCount
	FROM cteGroupStatusCount cgsc
	LEFT JOIN cteRecCount crc 
	ON cgsc.RecType = crc.RecType
	

	UPDATE #sResult
	SET RowNum = 999
	WHERE TeamName = N'個人'

	SELECT 
           TeamRID,
           TeamName,
           FollowedCount,
           WaitingCount,
           NotFollowedCount,
           RecordCount FROM #sResult
		   ORDER BY RowNum


	IF OBJECT_ID('tempdb..#sTeamList') IS NOT NULL
	DROP TABLE #sTeamList

	IF OBJECT_ID('tempdb..#sStatusCount') IS NOT NULL
	DROP TABLE #sStatusCount

	IF OBJECT_ID('tempdb..#sCreditFollowSnapshot') IS NOT NULL
	DROP TABLE #sCreditFollowSnapshot

	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
	DROP TABLE #sResult


END
GO
