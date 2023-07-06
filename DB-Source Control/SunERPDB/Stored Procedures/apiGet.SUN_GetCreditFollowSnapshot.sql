SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetCreditFollowSnapshot]
(
	/*		
		版面: SUNPEOPLE AGENT欠款概況/ DashBoard

		欠款概況   : exec apiGet.SUN_GetCreditFollowSnapshot '2020-02-21', 100000010006 , 'N'
		DashBoard : exec apiGet.SUN_GetCreditFollowSnapshot '', 0 , 'Y'
	
	F: 已跟進
	W: 待審批
	N: 待跟進

	出法d
	普通User: 個人
	審批者 + 唔係組長: 集團 + 所有小組  + 個人(如有)
	審批者 + 小組組長 : 集團 + 自己小組 + 個人(如有)
	部門主管 : 所有小組 + 集團
	總裁 : 所有小組 + 集團

		
	*/
	@pRecDate			DATE,
	@pUsrID				BIGINT,
	@pDashBoard			CHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE 	
	--@pRecDate	DATE = '2020-09-10 00:00:00 +00:00',
	--@pUsrID		BIGINT = 10000000011115,
	--@pDashBoard	CHAR(1) = 'N';
	
	DECLARE 	
	@sRecDate	DATE = @pRecDate,
	@sUsrID		BIGINT = @pUsrID,
	@sDashBoard	CHAR(1) = @pDashBoard;
	
	/*
	    DECLARE @sRtnLst TABLE
    (
		RecType NVARCHAR(100),
		FollowedCount INT ,--已跟進
		ToBeFollowed  INT,--待跟進
		ToBeApproved INT, --待審批
		TeamRID BIGINT,
		UsrRID BIGINT,
		RecDate  DATE,
		RtnAmt NUMERIC(22, 4), --當天回款金額
		RtnPenaltyAmt NUMERIC(22, 4), --當天回息金額
		SolutionFailCount  INT, --方案不達標戶口
		PropOfOweToReturn  NUMERIC(12,4), --欠款和回款比例
		PropOfFailSolution  NUMERIC(12,4), --方案不達標比例
		PropOfOverdue NUMERIC(12,4), --戶口之過期比例
		RecCount INT
	);
	SELECT * FROM @sRtnLst return
	*/


	

	DECLARE 
	@sDataType  VARCHAR(5) = 'DATE',
	@sToday		DATE = dbo.fnUTC8Now()

	SELECT @sDataType = 'LIVE'
	WHERE (@sRecDate = @sToday OR @sDashBoard = 'Y')
	
	CREATE TABLE #sResult (
		RowNum	INT,
		RecType NVARCHAR(100),
		FollowedCount INT ,
		ToBeFollowed  INT,
		ToBeApproved INT, 
		TeamRID BIGINT,
		UsrRID BIGINT,
		RecDate  DATE,
		RtnAmt NUMERIC(22, 4),
		RtnPenaltyAmt NUMERIC(22, 4), 
		SolutionFailCount  INT, 
		PropOfOweToReturn  NUMERIC(12,4), 
		PropOfFailSolution  NUMERIC(12,4), 
		PropOfOverdue NUMERIC(12,4),
		RecCount INT
	)

	CREATE TABLE #sCreditFollowSnapshot(
	RowID bigint ,
	TeamRID BIGINT,
	UsrRID BIGINT,
	RecDate date ,
	AgentCodeIn varchar(14) ,
	CreditTeamRID bigint ,
	CreditFollowRID bigint ,
	RecStatus char(1) ,
	IsSolutionFail char(1) ,
	TranType char(1) ,
	AmtHKD numeric(22, 4) ,
	OverdueAmtHKD numeric(22, 4) ,
	FreezeAmtHKD numeric(22, 4) ,
	PenaltyRtnAmtHKD numeric(22, 4) ,
	DataType varchar(5) 
	)

	CREATE TABLE #sCreditFollowSnapshotTotal 
	(
	RowID bigint ,
	RecType NVARCHAR(100),
	TeamRID BIGINT,
	UsrRID BIGINT,
	RecDate date ,
	AgentCodeIn varchar(14) ,
	CreditTeamRID bigint ,
	CreditFollowRID bigint ,
	RecStatus char(1) ,
	IsSolutionFail char(1) ,
	TranType char(1) ,
	AmtHKD numeric(22, 4) ,
	OverdueAmtHKD numeric(22, 4) ,
	FreezeAmtHKD numeric(22, 4) ,
	PenaltyRtnAmtHKD numeric(22, 4) ,
	DataType varchar(5) 
	)

	
	CREATE TABLE #sTeamList(
	TeamRID BIGINT,
	TeamName NVARCHAR(100)
	)

	CREATE TABLE #sStatusCount (
	RecType NVARCHAR(20),
	RecStatus CHAR(1),
	TeamRID  BIGINT,
	RecCount INT
	)

	CREATE TABLE #sCreditFollowSnapshotByAgentCodeIn ( --對應同一個AGENT, 以下FIELD是相同
	AgentCodeIn VARCHAR(14),
	RecType NVARCHAR(20),
	RecStatus CHAR(1),
	TeamRID  BIGINT,
	IsSolutionFail char(1)
	)

	CREATE TABLE #sRightStatus (
	CreditFollow CHAR(1),
	AllTeam		 CHAR(1),
	CreditFollowGroup CHAR(1),
	Team		 CHAR(1)
	)

	DECLARE @sIsLeader CHAR(1) = 'N',
	@sApproverType VARCHAR(20)
	SELECT @sApproverType = ApproverType FROM dbo.Approver
	WHERE @sUsrID = UserID
	AND RecStatus = 'A'
	AND GroupType = 'CREDITNOTICEV2'

	SELECT @sIsLeader = IsLeader FROM dbo.CreditTeamMember
	WHERE UserRID = @sUsrID 
	AND RecStatus = 'A'

	DECLARE @sRightStatus_CreditFollow CHAR(1) = 'N', --個人
	@sRightStatus_AllTeam CHAR(1) = 'N', --所有TEAM
	@sRightStatus_CreditFollowGroup CHAR(1) = 'N', --集團
	@sRightStatus_Team CHAR(1) = 'N'--自己TEAM
	
	SELECT
	@sRightStatus_CreditFollow = CASE WHEN (@sApproverType IN ('APPROVER', 'READONLY') OR @sApproverType IS NULL ) AND @sDashBoard = 'N' THEN 'Y' ELSE 'N' END, -- CreditFollow - char(1)
	@sRightStatus_AllTeam = CASE WHEN (@sApproverType IN ('PRESIDENT', 'SUPERVISOR') OR (@sApproverType = 'APPROVER' AND @sIsLeader = 'N') OR @sDashBoard = 'Y') THEN 'Y' ELSE 'N' END, -- AllTeam - char(1)
	@sRightStatus_CreditFollowGroup = CASE WHEN ((@sApproverType != 'READONLY' AND @sApproverType IS NOT NULL ) OR @sDashBoard = 'Y' )THEN 'Y' ELSE 'N' END, -- CreditFollowGroup - char(1)
	@sRightStatus_Team = CASE WHEN @sApproverType = 'APPROVER' AND @sIsLeader = 'Y' THEN 'Y' ELSE 'N' END  -- Team - char(1)

	INSERT INTO #sCreditFollowSnapshot
	(
	    RowID,
		TeamRID,
		UsrRID,
	    RecDate,
	    AgentCodeIn,
	    CreditTeamRID,
	    CreditFollowRID,
	    RecStatus,
	    IsSolutionFail,
	    TranType,
	    AmtHKD,
	    OverdueAmtHKD,
	    FreezeAmtHKD,
	    PenaltyRtnAmtHKD,
	    DataType
	)
	SELECT RowID,
		   0,
		   0,
           RecDate,
           AgentCodeIn,
           CreditTeamRID,
           CreditFollowRID,
           RecStatus,
           IsSolutionFail,
           TranType,      
           AmtHKD,
           OverdueAmtHKD,
           FreezeAmtHKD,
           PenaltyRtnAmtHKD,
           DataType FROM dbo.CreditFollowSnapshot
	WHERE 
	((RecDate = @sRecDate AND @sDataType = 'DATE') OR (@sDataType = 'LIVE'))
	AND DataType = @sDataType
	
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
		AND ctm.UserRID = @sUsrID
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
		FROM dbo.CreditTeamMember ctm
		INNER JOIN dbo.CreditTeam ct 
		ON ctm.TeamRID = ct.RowID
		WHERE ctm.RecStatus = 'A' 
		AND ct.RecStatus = 'A'
	END

	INSERT INTO #sCreditFollowSnapshotTotal
	(
	    RowID,
	    RecType,
	    TeamRID,
	    UsrRID,
	    RecDate,
	    AgentCodeIn,
	    CreditTeamRID,
	    CreditFollowRID,
	    RecStatus,
	    IsSolutionFail,
	    TranType,
	    AmtHKD,
	    OverdueAmtHKD,
	    FreezeAmtHKD,
	    PenaltyRtnAmtHKD,
	    DataType
	)
	SELECT RowID,
		   N'集團',
		   0,
		   0,
           RecDate,
           AgentCodeIn,
           CreditTeamRID,
           CreditFollowRID,
           RecStatus,
           IsSolutionFail,
           TranType,      
           AmtHKD,
           OverdueAmtHKD,
           FreezeAmtHKD,
           PenaltyRtnAmtHKD,
           DataType FROM #sCreditFollowSnapshot
		   WHERE @sRightStatus_CreditFollowGroup = 'Y'
		   AND CreditTeamRID <> 0
	UNION ALL
	SELECT RowID,
           N'個人',
		   0,
		   @sUsrID,
           RecDate,
           AgentCodeIn,
           CreditTeamRID,
           CreditFollowRID,
           RecStatus,
           IsSolutionFail,
           TranType,
           AmtHKD,
           OverdueAmtHKD,
           FreezeAmtHKD,
           PenaltyRtnAmtHKD,
           DataType FROM #sCreditFollowSnapshot
		   WHERE CreditFollowRID = @sUsrID
		   AND @sRightStatus_CreditFollow = 'Y'
	UNION ALL
	SELECT scfs.RowID,
           stl.TeamName,
		   stl.TeamRID,
		   0,
           scfs.RecDate,
           scfs.AgentCodeIn,
           scfs.CreditTeamRID,
           scfs.CreditFollowRID,
           scfs.RecStatus,
           scfs.IsSolutionFail,
           scfs.TranType,
           scfs.AmtHKD,
           scfs.OverdueAmtHKD,
           scfs.FreezeAmtHKD,
           scfs.PenaltyRtnAmtHKD,
           scfs.DataType FROM #sTeamList stl
	LEFT JOIN #sCreditFollowSnapshot scfs
	ON stl.TeamRID = scfs.CreditTeamRID

	DECLARE @sCreditFollowCount INT = 0,
	@sCreditGroupCount INT = 0
	SELECT @sCreditFollowCount = COUNT(1)
	FROM #sCreditFollowSnapshotTotal
	WHERE RecType = N'個人' 

	SELECT @sCreditGroupCount = COUNT(1)
	FROM #sCreditFollowSnapshotTotal
	WHERE RecType = N'集團'

	
	
	INSERT INTO #sCreditFollowSnapshotTotal --如果creditFollowSnapshot冇相關DATA, 要出條0 record
	(
	    RowID,
	    RecType,
	    TeamRID,
	    UsrRID,
	    RecDate,
	    AgentCodeIn,
	    CreditTeamRID,
	    CreditFollowRID,
	    RecStatus,
	    IsSolutionFail,
	    TranType,
	    AmtHKD,
	    OverdueAmtHKD,
	    FreezeAmtHKD,
	    PenaltyRtnAmtHKD,
	    DataType
	)
	SELECT 0, N'個人', 0, @sUsrID, @sRecDate, '',0,0,NULL,NULL, NULL, 0, 0, 0, 0, NULL  
	WHERE @sCreditFollowCount = 0 AND @sRightStatus_CreditFollow = 'Y'
	UNION ALL
	SELECT 0, N'集團', 0, 0, @sRecDate, '',0,0,NULL,NULL, NULL, 0, 0, 0, 0, NULL  
	WHERE @sCreditGroupCount = 0 AND @sRightStatus_CreditFollowGroup = 'Y'

	INSERT INTO #sCreditFollowSnapshotByAgentCodeIn --計status以AGENT做單位
	(	AgentCodeIn,
	    RecType,
	    RecStatus,
	    TeamRID,
	    IsSolutionFail
	)
	SELECT DISTINCT AgentCodeIn, RecType, RecStatus, TeamRID, IsSolutionFail FROM #sCreditFollowSnapshotTotal
	
	;WITH cteFollowSnapshotForStatusCount AS ( --唔計IsSolutionFail
		SELECT DISTINCT 
		AgentCodeIn,
	    RecType,
	    RecStatus,
	    TeamRID
		FROM #sCreditFollowSnapshotByAgentCodeIn
	)
	INSERT INTO #sStatusCount
	(	
		RecType,
	    RecStatus,
		TeamRID,
	    RecCount
	)
	SELECT DISTINCT RecType, RecStatus, TeamRID, COUNT(RecStatus) FROM cteFollowSnapshotForStatusCount
	GROUP BY RecStatus, RecType, TeamRID
	
	;WITH cteGroupStatusCount AS (
	SELECT * FROM (
	SELECT RecType,
           RecStatus,
           RecCount,
		   TeamRID FROM #sStatusCount
	) AS SourceTable PIVOT(MAX(RecCount) FOR RecStatus IN(F,W,N)) AS PivotTable
	)
	,
    cteLoan AS (
	SELECT RecType, UsrRID, TeamRID, SUM(AmtHKD) AS Amount , SUM(OverDueAmtHKD) AS OverDueAmt  FROM #sCreditFollowSnapshotTotal
	WHERE TranType = 'O'
	GROUP BY RecType, UsrRID, TeamRID
	),
	cteRtn AS (
	SELECT RecType AS RecType,SUM(PenaltyRtnAmtHKD) AS PenaltyRtnAmt,SUM(AmtHKD) AS RtnAmt , SUM(OverdueAmtHKD) AS OverdueAmt FROM #sCreditFollowSnapshotTotal
	WHERE TranType = 'R'
	GROUP BY RecType
	),
	cteHasFailSolution AS (
	SELECT 
	RecType,
	 CAST(COUNT(1) AS DECIMAL)AS FailSolutionCount
	FROM #sCreditFollowSnapshotByAgentCodeIn AS scfsbaci
	WHERE scfsbaci.IsSolutionFail = 'Y'
	GROUP BY scfsbaci.RecType
	),
	ctePropOfOverdueAgent AS (
	SELECT DISTINCT
	RecType,
	AgentCodeIn
	FROM #sCreditFollowSnapshotTotal
	WHERE OverdueAmtHKD > 0
	),
	ctePropOfOverdue AS (
	SELECT
	RecType,
	CAST(COUNT(1) AS DECIMAL) AS PropOfOverdue
	FROM ctePropOfOverdueAgent
	GROUP BY RecType
	),
	cteRecCount AS (
	SELECT
	RecType,
	COUNT(1) AS RecCount
	FROM #sCreditFollowSnapshotByAgentCodeIn
	WHERE RecStatus IS NOT NULL
	GROUP BY RecType
	)


	INSERT INTO #sResult
	(	RowNum,
	    RecType,
	    FollowedCount,
	    ToBeFollowed,
	    ToBeApproved,
	    TeamRID,
	    UsrRID,
	    RecDate,
	    RtnAmt,
	    RtnPenaltyAmt,
	    SolutionFailCount,
	    PropOfOweToReturn,
	    PropOfFailSolution,
	    PropOfOverdue,
	    RecCount
	)
	SELECT
		ROW_NUMBER() OVER(ORDER BY cgsc.TeamRID),
		cgsc.RecType,
		ISNULL(cgsc.F,0),
		ISNULL(cgsc.N,0),
		ISNULL(cgsc.W,0),
		cgsc.TeamRID,
		@sUsrID,
		@sRecDate,
		ISNULL(cr.RtnAmt, 0) + ISNULL(cr.OverdueAmt, 0),
		ISNULL(cr.PenaltyRtnAmt, 0),
		ISNULL(chfs.FailSolutionCount, 0),
		CASE WHEN (ISNULL(cl.Amount, 0)) != 0 THEN (ISNULL(cr.RtnAmt, 0) + ISNULL(cr.OverdueAmt, 0))/ ISNULL(cl.Amount, 0) * 100 ELSE 0 END,
		CASE WHEN ISNULL(crc.RecCount, 0) = 0 THEN 0 ELSE (ISNULL(chfs.FailSolutionCount, 0) / crc.RecCount) *100 END,
		CASE WHEN ISNULL(crc.RecCount, 0) = 0 THEN 0 ELSE (ISNULL(cpod.PropOfOverdue, 0) / crc.RecCount) *100 END,
		ISNULL(crc.RecCount, 0)
	FROM cteGroupStatusCount cgsc
	LEFT JOIN cteRecCount crc ON crc.RecType = cgsc.RecType
	LEFT JOIN cteRtn cr ON cr.RecType = cgsc.RecType
	LEFT JOIN cteHasFailSolution chfs ON chfs.RecType = cgsc.RecType
	LEFT JOIN ctePropOfOverdue cpod ON cpod.RecType = cgsc.RecType
	LEFT JOIN cteLoan cl ON cl.RecType = cgsc.RecType
	
	UPDATE #sResult
	SET RowNum = 999
	WHERE RecType = N'個人'
	

	SELECT RecType,
           FollowedCount,
           ToBeFollowed,
           ToBeApproved,
           TeamRID,
           UsrRID,
           RecDate,
           RtnAmt,
           RtnPenaltyAmt,
           SolutionFailCount,
           PropOfOweToReturn,
           PropOfFailSolution,
           PropOfOverdue,
           RecCount FROM #sResult
		   ORDER BY RowNum

	IF OBJECT_ID('tempdb..#sCreditFollowSnapshot') IS NOT NULL
	DROP TABLE #sCreditFollowSnapshot

	IF OBJECT_ID('tempdb..#sStatusCount') IS NOT NULL
	DROP TABLE #sStatusCount

	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
	DROP TABLE #sResult

	IF OBJECT_ID('tempdb..#sTeamList') IS NOT NULL
	DROP TABLE #sTeamList
		
	IF OBJECT_ID('tempdb..#sRightStatus') IS NOT NULL
	DROP TABLE #sRightStatus

	IF OBJECT_ID('tempdb..#sCreditFollowSnapshotTotal') IS NOT NULL
	DROP TABLE #sCreditFollowSnapshotTotal
	
	IF OBJECT_ID('tempdb..#sCreditFollowSnapshotByAgentCodeIn') IS NOT NULL
	DROP TABLE #sCreditFollowSnapshotByAgentCodeIn
END
GO
