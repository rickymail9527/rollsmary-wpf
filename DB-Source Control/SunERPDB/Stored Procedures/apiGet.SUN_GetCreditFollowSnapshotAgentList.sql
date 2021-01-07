SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetCreditFollowSnapshotAgentList]
(
	/*		
		版面: SUN APP 通報審批狀態列表數

		exec apiGet.SUN_GetCreditFollowSnapshotAgentList '2020-02-21', 100000010006 , 0
		
	*/
	@pRecDate			DATE,
	@pUsrID				BIGINT,
	@pTeamRID			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE
	--@pRecDate			DATE = '2020-02-21',
	--@pUsrID				BIGINT = 100000010006,
	--@pTeamRID			BIGINT = 0



	
	DECLARE 	
	@sRecDate	DATE = @pRecDate,
	@sUsrID		BIGINT = @pUsrID,
	@sTeamRID	BIGINT = @pTeamRID
	
	DECLARE 
	@sRecCount  INT = 0,
	@sDataType  VARCHAR(5) = 'DATE',
	@sToday		DATE = dbo.fnUTC8Now();
	SELECT @sDataType = 'LIVE'
	WHERE @sRecDate = @sToday


	 /*
	    DECLARE @sRtnLst TABLE
    (
		AgentCodeIn VARCHAR(14),
		AgentCodeDisplay NVARCHAR(70), 
		RecStatus CHAR(1),
		TeamRID BIGINT,
		UsrRID BIGINT,
		RecDate  DATE,
		Amount NUMERIC(22, 4), --借貸 
		OverDueAmt NUMERIC(22, 4), --過期欠款
		FreezeAmt NUMERIC(22, 4), --已凍結欠款
		PenaltyRtnAmt NUMERIC(22, 4), --當天回息金額
		CreditFollowRID BIGINT,
		CreditFollowCName NVARCHAR(30),
		CreditControlNoticeRID BIGINT,
		IsDirectCreditAcc	CHAR(1), --直接授信標籤
		RecCount INT
	);
	SELECT * FROM @sRtnLst return
	--*/
	

	CREATE TABLE #sTmpRtn (
		AgentCodeIn VARCHAR(14),
		AgentCodeDisplay NVARCHAR(70), --(AgentCode_OLD + CNAME)
		RecStatus CHAR(1),
		TeamRID BIGINT,
		UsrRID BIGINT,
		RecDate  DATE,
		Amount NUMERIC(22, 4), --借貸 
		OverDueAmt NUMERIC(22, 4), --過期欠款
		FreezeAmt NUMERIC(22, 4), --已凍結欠款
		PenaltyRtnAmt NUMERIC(22, 4), --當天回息金額
		CreditFollowRID BIGINT,
		CreditFollowCName NVARCHAR(30),
		CreditControlNoticeRID BIGINT,
		IsDirectCreditAcc	CHAR(1)
	)

	
	CREATE TABLE #sCreditFollowSnapshot (
		AgentCodeIn VARCHAR(14),
		AgentCodeDisplay NVARCHAR(70), --(AgentCode_OLD + CNAME)
		RecStatus CHAR(1),
		TeamRID BIGINT,
		UsrRID BIGINT,
		RecDate  DATE,
		Amount NUMERIC(22, 4), --借貸 
		OverDueAmt NUMERIC(22, 4), --過期欠款
		FreezeAmt NUMERIC(22, 4), --已凍結欠款
		PenaltyRtnAmt NUMERIC(22, 4), --當天回息金額
		CreditFollowRID BIGINT,
		CreditFollowCName NVARCHAR(30),
		CreditControlNoticeRID BIGINT,
		TranType	 char(1)
	)

	INSERT INTO #sCreditFollowSnapshot
	(
	    AgentCodeIn,
	    AgentCodeDisplay,
	    RecStatus,
	    TeamRID,
	    UsrRID,
	    RecDate,
	    Amount,
	    OverDueAmt,
	    FreezeAmt,
	    PenaltyRtnAmt,
	    CreditFollowRID,
	    CreditFollowCName,
	    CreditControlNoticeRID,
	    TranType
	)
	SELECT 
		cfss.AgentCodeIn,
		ma.wAgentCode_Display + ' | ' + ma.wCName,
		cfss.RecStatus,
		cfss.CreditTeamRID,
		cfss.CreditFollowRID,
		cfss.RecDate,
		cfss.AmtHKD,
		cfss.OverdueAmtHKD,
		cfss.FreezeAmtHKD,
		cfss.PenaltyRtnAmt,
		cfss.CreditFollowRID,
		mu.wCName,
		0,
		cfss.TranType
	FROM dbo.CreditFollowSnapshot  cfss
	INNER JOIN RollsMary.dbo.mAgent ma
		ON cfss.AgentCodeIn = ma.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mUsr mu
		ON cfss.CreditFollowRID = mu.RowID
	WHERE 
		((cfss.RecDate = @sRecDate AND @sDataType = 'DATE')	OR (@sDataType = 'LIVE'))
		AND cfss.DataType = @sDataType
		AND (cfss.CreditFollowRID = @sUsrID OR @sUsrID = 0)
		AND (cfss.CreditTeamRID = @sTeamRID OR @sTeamRID = 0)
	


	INSERT INTO #sTmpRtn
	(
	    AgentCodeIn,
	    AgentCodeDisplay,
	    RecStatus,
	    TeamRID,
	    UsrRID,
	    RecDate,
	    Amount,
	    OverDueAmt,
	    FreezeAmt,
	    PenaltyRtnAmt,
	    CreditFollowRID,
	    CreditFollowCName,
	    CreditControlNoticeRID,
		IsDirectCreditAcc
	)
	SELECT DISTINCT 
		   AgentCodeIn,
           AgentCodeDisplay,
           RecStatus,
           TeamRID,
           UsrRID,
           RecDate,
           0,
		   0,
		   0,
		   0,
           CreditFollowRID,
           CreditFollowCName,
           CreditControlNoticeRID,
		   ma.wIsDirectCreditAcc
           FROM #sCreditFollowSnapshot scfss
		   INNER JOIN RollsMary.dbo.mAgent AS ma
		   ON scfss.AgentCodeIn = ma.wAgentCodeIn
		   WHERE 
		   ma.wType IN ('AGENT', 'STORE')
		   AND ma.wStatus IN ('A', 'I')

	;WITH CteLoan AS (
	SELECT AgentCodeIn,SUM(Amount) AS Amount , SUM(OverDueAmt) AS OverDueAmt, SUM(FreezeAmt) AS FreezeAmt  FROM #sCreditFollowSnapshot
	WHERE TranType = 'O'
	GROUP BY AgentCodeIn
	),
	cteRtn AS (
	SELECT AgentCodeIn,SUM(PenaltyRtnAmt) AS PenaltyRtnAmt FROM #sCreditFollowSnapshot
	WHERE TranType = 'R'
	GROUP BY AgentCodeIn
	)

	UPDATE st 
	SET st.Amount = ISNULL(cl.Amount,0),
	st.OverDueAmt = ISNULL(cl.OverDueAmt, 0),
	st.FreezeAmt = ISNULL(cl.FreezeAmt, 0),
	st.PenaltyRtnAmt = ISNULL(cr.PenaltyRtnAmt, 0)
	FROM #sTmpRtn st
	LEFT JOIN CteLoan cl
	ON cl.AgentCodeIn = st.AgentCodeIn
	LEFT JOIN cteRtn cr
	ON cr.AgentCodeIn = st.AgentCodeIn
	
	;WITH cteNotice AS (
	SELECT st.AgentCodeIn, ROW_NUMBER() OVER (PARTITION BY ccn.AgentCodeIn ORDER BY ccn.UpdDT DESC) AS RowNum,ccn.RowID 
	FROM dbo.CreditControlNotice ccn
	INNER JOIN #sTmpRtn st
	ON ccn.AgentCodeIn = st.AgentCodeIn
	WHERE ccn.ApprovalStatus = 'P' --待審批
	)


	UPDATE st 
	SET st.CreditControlNoticeRID = cn.RowID
	FROM #sTmpRtn st
	LEFT JOIN cteNotice cn
	ON cn.AgentCodeIn = st.AgentCodeIn
	WHERE cn.RowNum = 1
	
	
	SELECT @sRecCount = COUNT(1) FROM #sTmpRtn

	SELECT AgentCodeIn,
           AgentCodeDisplay,
           RecStatus,
           TeamRID,
           UsrRID,
           RecDate,
           Amount,
           OverDueAmt,
           FreezeAmt,
           PenaltyRtnAmt,
           CreditFollowRID,
           CreditFollowCName,
           CreditControlNoticeRID,
		   IsDirectCreditAcc,
           @sRecCount AS RecCount FROM #sTmpRtn




	IF OBJECT_ID('tempdb..#sTmpRtn') IS NOT NULL
	DROP TABLE #sTmpRtn
		
	IF OBJECT_ID('tempdb..#sCreditFollowSnapshot') IS NOT NULL
	DROP TABLE #sCreditFollowSnapshot
		
		
END
GO
