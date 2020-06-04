SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	
CREATE PROCEDURE [apiGet].[SUN_GetCreditControlNoticeAndApproverLst_ByRowID](
	/*
		
		EXEC apiGet.SUN_GetCreditControlNoticeAndApproverLst_ByRowID 80000000010000, 0
		ApprovalStatus IN ('P','S','C') --> 出approverLst
		待審批  P
		已審批  A
		已拒絕  R
		待主管建議 S 
		待總裁建議 C 
	*/
	@pRowID BIGINT,
	@pUsrRID BIGINT
)
   
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	DECLARE @sRowID BIGINT = @pRowID,
	@sUsrRID BIGINT = @pUsrRID

	/*
	
		DECLARE @sresultTable TABLE
			(
				RowID					bigint,
				CompNo					int,
				CageCodeIn				varchar(14),
				CrtTimestamp			datetime2(7),
				AgentCodeIn				varchar(14),
				NoticeGrp				varchar(10),
				Notice					nvarchar(max),
				NoticeDate				Date,
				ApprovalRemark			nvarchar(1000),
				ApprovalStatus			char(1),
				ApprovalStatusTitle		NVARCHAR(30), -- 審批狀態
				ApprovedBy				bigint,
				ApprovedByCName			nvarchar(30),
				UpdBy					bigint,
				UpdByCName				nvarchar(30),
				UpdDT					datetime2(7),
				AgentCode_Display		NVARCHAR(30), -- added on 22/10/2019
				AgentCName				NVARCHAR(50), -- added on 22/10/2019
				AgentEName				NVARCHAR(40), -- added on 22/10/2019
				CreditFollower			NVARCHAR(30),
				NoticeTitle				varchar(30),
				NoticeTitleCH			nvarchar(50),
				ApproverSuggestion		nvarchar(1000),
				SupervisorSuggestion	nvarchar(1000),
				SupervisorStatus		char(1),
				PresidentSuggestion		nvarchar(1000),
				SmsText					NVARCHAR(1000), -- added on 09/04/2020
				ApproverLst				NVARCHAR(1000)
			)

			SELECT * FROM @sresultTable st
			RETURN
	--*/
		
		CREATE TABLE #sTmpResult (
			RowID					BIGINT,
			CompNo					INT,
			CageCodeIn				VARCHAR(14),
			CrtTimestamp			DATETIME2(7),
			AgentCodeIn				VARCHAR(14),
			NoticeGrp				VARCHAR(10),
			Notice					NVARCHAR(max),
			NoticeDate				DATE,
			ApprovalRemark			NVARCHAR(1000),
			ApprovalStatus			CHAR(1),
			ApprovalStatusTitle		NVARCHAR(30), 
			ApprovedBy				BIGINT,
			ApprovedByCName			NVARCHAR(30),
			UpdBy					BIGINT,
			UpdByCName				NVARCHAR(30),			
			AgentCode_Display		NVARCHAR(30), 
			AgentCName				NVARCHAR(50),
			AgentNickName			NVARCHAR(40), -- added on 09/04/2020 -- null 
			AgentEName				NVARCHAR(40), 
			UpdDT					DATETIME2(7),
			CreditFollower			NVARCHAR(30),			
			NoticeTitle				VARCHAR(30),
			NoticeTitleCH			NVARCHAR(50),
			ApproverSuggestion		nvarchar(1000),
			SupervisorSuggestion	nvarchar(1000),
			SupervisorStatus		CHAR(1),
			PresidentSuggestion		nvarchar(1000),
		)

		CREATE TABLE #sApproverLst (
			UserID				BIGINT,
			CName				NVARCHAR(30),
			ApproverType		VARCHAR(20)
		)

		CREATE TABLE #sTeamList (
			AgentCodeIn				VARCHAR(14),
			TeamRid					BIGINT,
			TeamName				NVARCHAR(100),
			UsrRid					BIGINT,
			UsrName					NVARCHAR(30)
		)
	
		INSERT INTO #sTeamList
			(
				AgentCodeIn,
				TeamRid,
				TeamName,
				UsrRid,
				UsrName
			)
		SELECT 
			DISTINCT
			af.AgentCodeIn,
			ct.RowID,
			ct.TeamName,
			afd.UsrRid,
			mu.wCName AS UserName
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
		INNER JOIN dbo.CreditTeamMember ctm
			ON ctm.UserRID = mu.RowID
			AND ctm.RecStatus = 'A'
		INNER JOIN dbo.CreditTeam ct
			ON ctm.TeamRid = ct.RowID
			AND ct.RecStatus = 'A'
		WHERE 
			af.YearMth = ''
			AND af.[Status] = 'A'
		
		INSERT INTO #sTmpResult ( RowID ,
		                          CompNo ,
		                          CageCodeIn ,
		                          CrtTimestamp ,
		                          AgentCodeIn ,
		                          NoticeGrp ,
		                          Notice ,
		                          NoticeDate ,
		                          ApprovalRemark ,
		                          ApprovalStatus ,
								  ApprovalStatusTitle,
		                          ApprovedBy ,
		                          ApprovedByCName ,
		                          UpdBy ,
		                          UpdByCName ,
		                          AgentCode_Display ,
		                          AgentCName ,
								  AgentNickName , -- added on 09/04/2020 -- null
		                          AgentEName ,
								  UpdDT,
		                          CreditFollower ,
								  NoticeTitle,
		                          NoticeTitleCH ,
		                          ApproverSuggestion ,
		                          SupervisorSuggestion ,
		                          SupervisorStatus ,
		                          PresidentSuggestion  )
		SELECT ccn.RowID,
           ccn.CompNo,
           ccn.CageCodeIn,
           ccn.CrtTimestamp,
           ccn.AgentCodeIn,
           ccn.NoticeGrp,
           ccn.Notice,
           ccn.NoticeDate,
           ccn.ApprovalRemark,
           ccn.ApprovalStatus,
		   lui2.Title,
           ccn.ApprovedBy,
		   ISNULL(u2.wCName, N'') AS ApprovedByCName,
           ccn.UpdBy,	   	  
		   ISNULL(u1.wCName,N'') AS UpdByCName,
		   ma.wAgentCode_Display AS AgentCode_Display,
		   ma.wCName AS AgentCName,
		   ma.wNickName AS AgentNickName , -- added on 09/04/2020 
		   ma.wEName AS AgentEName,
		    ccn.UpdDT,
		   ISNULL(stl.UsrName, N'') CreditFollower,
		   ccn.NoticeTitle,
		   ISNULL(lui.Title, ''),
		   ccn.ApproverSuggestion,
		   ccn.SupervisorSuggestion,
		   ccn.SupervisorStatus,
		   ccn.PresidentSuggestion
		FROM dbo.CreditControlNotice ccn
		LEFT JOIN dbo.LookUpItem lui
		ON lui.RecCode = ccn.NoticeTitle
		AND lui.RecType = 'CREDIT_NOTICE_TITLE' AND lui.RecStatus = 'A'
		INNER JOIN dbo.LookUpItem lui2
		ON lui2.RecCode = ccn.ApprovalStatus
		AND lui2.RecType = 'CREDIT_NOTICE_APPROVAL_STATUS'
		LEFT JOIN RollsMary.dbo.mUsr u1
				ON ccn.UpdBy = u1.RowID  
		LEFT JOIN RollsMary.dbo.musr u2
				ON ccn.ApprovedBy = u2.RowID 
		INNER JOIN RollsMary.dbo.mAgent ma
				ON ma.wAgentCodeIn = ccn.AgentCodeIn
		LEFT JOIN #sTeamList stl 
			ON stl.AgentCodeIn = ccn.AgentCodeIn
		WHERE ccn.RowID = @sRowID
		ORDER BY ccn.NoticeDate desc
    
	DECLARE @sApprovalStatus CHAR(1) = '',
	@sApproverJson NVARCHAR(MAX);
	
	SELECT TOP 1 @sApprovalStatus = ApprovalStatus FROM #sTmpResult

	SET @sApproverJson = '';

	INSERT INTO #sApproverLst
	(
	    UserID,
	    CName,
	    ApproverType
	)
	SELECT ap.UserID, mu.wCName AS CName, ap.ApproverType FROM dbo.Approver ap
	INNER JOIN RollsMary.dbo.mUsr mu ON ap.UserID = mu.RowID
	WHERE ap.ApproverType = CASE WHEN @sApprovalStatus = 'C' THEN 'PRESIDENT' WHEN @sApprovalStatus = 'P' THEN 'APPROVER' WHEN @sApprovalStatus = 'S' THEN 'SUPERVISOR' ELSE ''END
	AND ap.RecStatus = 'A' AND @sApprovalStatus IN ('C', 'P', 'S') AND ap.GroupType = 'CREDITNOTICEV2'

	SET @sApproverJson = (
	SELECT UserID,
           CName,
           ApproverType FROM #sApproverLst
	FOR JSON AUTO, INCLUDE_NULL_VALUES, WITHOUT_ARRAY_WRAPPER 
	)

	SELECT 
	sr.RowID ,
    sr.CompNo ,
    sr.CageCodeIn ,
    sr.CrtTimestamp ,
    sr.AgentCodeIn ,
    sr.NoticeGrp ,
    sr.Notice ,
    sr.NoticeDate ,
    sr.ApprovalRemark ,
    sr.ApprovalStatus ,
	sr.ApprovalStatusTitle,
    sr.ApprovedBy ,
    sr.ApprovedByCName ,
    sr.UpdBy ,
    sr.UpdByCName ,
    sr.UpdDT ,
    sr.AgentCode_Display ,
    sr.AgentCName ,
    sr.AgentEName ,
    sr.CreditFollower ,
	sr.NoticeTitle,
    sr.NoticeTitleCH ,
    sr.ApproverSuggestion ,
    sr.SupervisorSuggestion ,
    sr.SupervisorStatus ,
    sr.PresidentSuggestion,
	-- SMS Col
	N'[待信貸回覆](css://text?sp_text_color=#FF0000&sp_text_style=bold)' + CHAR(10) + CHAR(10) +
	N'通報審批: [' + CAST(sr.RowID AS VARCHAR(14)) + N'](assistant://credit_control_notice?rowid=' + CAST(sr.RowID AS VARCHAR(14)) + N'&status=PENDING)' + CHAR(10) + CHAR(10) +
	N'戶口：['+ sr.AgentCode_Display + N'](rollsmary://'+ sr.AgentCodeIn + N') ' +  sr.AgentCName + CASE WHEN ISNULL(sr.AgentNickName, '') != '' THEN '(' + sr.AgentNickName + ')' ELSE '' END AS  SmsText, -- added on 08/04/2020
	@sApproverJson AS ApproverLst 
	FROM #sTmpResult sr
	
		IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL
		DROP TABLE #sTmpResult

		IF OBJECT_ID('tempdb..#sTeamList') IS NOT NULL
		DROP TABLE #sTeamList
		
		IF OBJECT_ID('tempdb..#sApproverLst') IS NOT NULL
		DROP TABLE #sApproverLst
END


GO
