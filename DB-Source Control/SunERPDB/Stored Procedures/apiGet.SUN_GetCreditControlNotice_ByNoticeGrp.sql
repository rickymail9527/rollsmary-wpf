SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetCreditControlNotice_ByNoticeGrp]
(
	/*		
		版面: SUN APP 通報審批

		exec apiGet.SUN_GetCreditControlNotice_ByNoticeGrp '=bw5GT', 1000000261 , '' , N'' , 1, 20
		
	*/
	@pNoticeGrp			VARCHAR(10),
	@pUsrID				BIGINT,
	@pApproveStatusKeys VARCHAR(10),
	@pKeywords  NVARCHAR(100),
	@pPage    INT,
	@pPageSize INT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 	
	@sNoticeGrp	    varchar(10) = @pNoticeGrp,
	@sUsrID BIGINT = @pUsrID,
	@sApproveStatusKeys VARCHAR(10) = @pApproveStatusKeys,
	@sKeywords  NVARCHAR(100) = @pKeywords,
	@sPageSize INT = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
	@sPage INT = CASE WHEN ISNULL(@pPage , 0) <= 0 THEN 1 ELSE @pPage END;
	
 --   DECLARE @sRtnLst TABLE
 --   (
	--	RowID					BIGINT,
	--	CompNo					INT, 
	--	CageCodeIn				VARCHAR(14), 
	--	CrtTimestamp			DATETIME2(7),
 --   	AgentCodeIn				VARCHAR(14),
	--	NoticeGrp				VARCHAR(10),
	--	NoticeGrpCName			NVARCHAR(50),
 --       Notice					nvarchar(max), -- 通報紀錄
	--	NoticeDate				DATE,	-- 日期
	--	ApprovalRemark			NVARCHAR(1000), -- 核批備註
	--	ApprovalStatus			CHAR(1), -- 審批狀態
	--	ApprovedBy				BIGINT,
	--	ApproByCName			nvarchar(30), -- 審批人
	--	UpdBy					BIGINT,
	--	UpdByCName				nvarchar(30), -- 經手人		
	--	CreditFollower			NVARCHAR(100),		-- 信貸跟進人
	--	Label					NVARCHAR(MAX),
	--	UpdDT					DATETIME2(7),
	--	IsUpdate				CHAR(1), --是否有權力做UPDATE
	--	AgentCode_Display		NVARCHAR(30),
	--	AgentCName				NVARCHAR(50),
	--	AgentEName				NVARCHAR(40),
		
	--	RecordCount						INT

        
	--);
	--SELECT * FROM @sRtnLst return
	

	CREATE TABLE #sResult (
	RowID					BIGINT,
	CompNo					INT, 
	CageCodeIn				VARCHAR(14), 
	CrtTimestamp			DATETIME2(7),
    AgentCodeIn				VARCHAR(14),
	NoticeGrp				VARCHAR(10),
	NoticeGrpCName			NVARCHAR(50),
    Notice					nvarchar(max), -- 通報紀錄
	NoticeDate				DATE,	-- 日期
	ApprovalRemark			NVARCHAR(1000), -- 核批備註
	ApprovalStatus			CHAR(1), -- 審批狀態
	ApprovedBy				BIGINT,
	ApproByCName			nvarchar(30), -- 審批人
	UpdBy					BIGINT,
	UpdByCName				nvarchar(30), -- 經手人
	CreditFollower			NVARCHAR(100),-- 信貸跟進人
	Label					NVARCHAR(MAX),
	UpdDT					DATETIME2(7),
	IsUpdate				CHAR(1)
	)

	CREATE TABLE #sTeamList (
		AgentCodeIn				VARCHAR(14),
		TeamRid					BIGINT,
		TeamName				NVARCHAR(100),
		UsrRid					BIGINT,
		UsrName					NVARCHAR(30)
	)

	CREATE TABLE #sLabelList (
	AgentCodeIn		VARCHAR(14),
    LabelCode		varchar(30),
    LabelTitle		nvarchar(100),
    BackgroundColor varchar(10),
    FontColor		varchar(10)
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

	INSERT INTO #sResult ( RowID ,
	                       CompNo ,
	                       CageCodeIn ,
	                       CrtTimestamp ,
	                       AgentCodeIn ,
	                       NoticeGrp ,
	                       NoticeGrpCName ,
	                       Notice ,
	                       NoticeDate ,
	                       ApprovalRemark ,
	                       ApprovalStatus ,
	                       ApprovedBy ,
	                       ApproByCName ,
	                       UpdBy ,
	                       UpdByCName ,
	                       CreditFollower ,
						   Label,
	                       UpdDT ,
	                       IsUpdate )

	SELECT 
		ccn.RowID,
		ccn.CompNo,
		ccn.CageCodeIn,
		ccn.CrtTimestamp,
		ccn.AgentCodeIn,          
		ccn.NoticeGrp,
		lui.Title,
		ccn.Notice,
		ccn.NoticeDate,
		ccn.ApprovalRemark,
		ccn.ApprovalStatus,
		ccn.ApprovedBy,
		ISNULL(usr2.wCName, N'') AS ApproByCName,
		ccn.UpdBy,
		ISNULL(usr.wCName, '') AS UpdByCName,
		ISNULL(stl.UsrName, N''),
		N'',
		ccn.UpdDT, 		
		'N' AS IsUpdate	   
	FROM dbo.CreditControlNotice ccn
	LEFT JOIN RollsMary.dbo.mUsr usr
		ON ccn.UpdBy = usr.RowID  
	INNER JOIN dbo.LookUpItem lui
		ON lui.RecCode = ccn.NoticeGrp
	INNER JOIN dbo.creditcontrol cc ON cc.AgentCodeIn = ccn.AgentCodeIn
	LEFT JOIN RollsMary.dbo.musr usr2
		ON ccn.ApprovedBy = usr2.RowID 
	LEFT JOIN #sTeamList stl 
		ON stl.AgentCodeIn = ccn.AgentCodeIn
	WHERE (ISNULL(@sNoticeGrp,'') = '' OR @sNoticeGrp = ccn.NoticeGrp)
	AND lui.RecType = 'CREDIT_NOTICE_GRP'
	

	UPDATE sr
	SET sr.IsUpdate = 'Y' FROM #sResult sr 
	--INNER JOIN dbo.Approver a ON a.UserID = @sUsrID
	--WHERE a.GroupType = 'CREDITNOTICE' AND a.RecStatus = 'A'

	--update label

	INSERT INTO #sLabelList ( 
	AgentCodeIn ,
	LabelCode ,
	LabelTitle ,
	BackgroundColor ,
	FontColor 
	)
	SELECT 
	sr.AgentCodeIn,
	ass.LabelCode ,
	ll.LabelTitle ,
	ls.BackgroundColor ,
	ls.FontColor
	FROM   dbo.AgentLabelSnapshot ass
	INNER JOIN #sResult sr ON sr.AgentCodeIn = ass.AgentCodeIn
	INNER JOIN dbo.LabelLang ll ON ll.LabelCode = ass.LabelCode
	INNER JOIN dbo.LabelSet ls ON ls.LabelCode = ass.LabelCode
	WHERE  ass.AgentCodeIn = sr.AgentCodeIn
	AND ll.Lang = 'zh-TW';
							
	CREATE TABLE #sLabelJsonList (
	AgentCodeIn		VARCHAR(14),
	LabelJson		NVARCHAR(MAX)
	)

	INSERT INTO #sLabelJsonList ( AgentCodeIn ,
	                              LabelJson )
	SELECT sl.AgentCodeIn,
	(SELECT DISTINCT
            sl2.LabelCode ,
            sl2.LabelTitle ,
            sl2.BackgroundColor ,
            sl2.FontColor FROM #sLabelList sl2 WHERE sl.AgentCodeIn = sl2.AgentCodeIn FOR JSON AUTO)  AS LabelJson
	FROM #sLabelList sl
	GROUP BY sl.AgentCodeIn

	UPDATE sr 
	SET sr.Label = ISNULL(sljl.LabelJson, '') FROM #sResult sr
	INNER JOIN #sLabelJsonList sljl ON sr.AgentCodeIn = sljl.AgentCodeIn


	;WITH
	cteResultTable AS (
		SELECT sr.RowID ,
           sr.CompNo ,
           sr.CageCodeIn ,
           sr.CrtTimestamp ,
           sr.AgentCodeIn ,
           sr.NoticeGrp ,
           sr.NoticeGrpCName ,
           sr.Notice ,
           sr.NoticeDate ,
           sr.ApprovalRemark ,
           sr.ApprovalStatus ,
           sr.ApprovedBy ,
           sr.ApproByCName ,
           sr.UpdBy ,
           sr.UpdByCName ,
           sr.CreditFollower ,
		   sr.Label,
           sr.UpdDT ,
           sr.IsUpdate,
		   ma.wAgentCode_Display AS AgentCode_Display,
		   ma.wCName AS AgentCName,
		   ma.wEName AS AgentEName
		   FROM #sResult sr
		   INNER JOIN RollsMary.dbo.mAgent ma
		   ON ma.wAgentCodeIn = sr.AgentCodeIn
		   WHERE 
		   ( 
			   @sApproveStatusKeys = '' 
			   OR 
			   sr.ApprovalStatus = CASE WHEN @sApproveStatusKeys = 'PENDING' THEN 'P'
										WHEN @sApproveStatusKeys = 'APPROVED' THEN 'A' 
										WHEN @sApproveStatusKeys = 'REJECTED' THEN 'R' 
										END

		   )
		   AND -- keywords
		   (
				-- search ALL
				@sKeywords = N''
				OR
				-- 1) 戶口
				ma.wAgentCode_Old LIKE N'%' + @sKeywords + N'%' OR  ma.wCName LIKE N'%' + @sKeywords + N'%' OR ma.wEName LIKE N'%' + @sKeywords + N'%'
				OR
				-- 2) 信貸跟進人
				sr.CreditFollower LIKE N'%' + @sKeywords + N'%'
				OR
				-- 3) 通報群組
				sr.NoticeGrpCName LIKE N'%' + @sKeywords + N'%'
				OR 
				-- 4) 通報內容
				sr.Notice LIKE N'%' + @sKeywords + N'%'
				OR 
				-- 5) 經手人
				sr.UpdByCName LIKE  N'%' +  @sKeywords + N'%'
		   )
	),
	rCount AS (SELECT
		COUNT(*) AS RecordCount FROM cteResultTable 
	)
	SELECT 
		crt.RowID ,
		crt.CompNo ,
		crt.CageCodeIn ,
		crt.CrtTimestamp ,
		crt.AgentCodeIn ,
		crt.NoticeGrp ,
		crt.NoticeGrpCName ,
		crt.Notice ,
		crt.NoticeDate ,
		crt.ApprovalRemark ,
		crt.ApprovalStatus ,
		crt.ApprovedBy ,
		crt.ApproByCName ,
		crt.UpdBy ,
		crt.UpdByCName ,
		crt.CreditFollower ,
		crt.Label,
		crt.UpdDT ,
		crt.IsUpdate,
		crt.AgentCode_Display,
		crt.AgentCName,
		crt.AgentEName,
		rc.RecordCount 
	FROM cteResultTable crt, rCount rc
	ORDER BY
	crt.CrtTimestamp DESC
	OFFSET @sPageSize * ( @sPage - 1 ) ROWS
	FETCH NEXT @sPageSize ROWS ONLY;


		IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult

		IF OBJECT_ID('tempdb..#sTeamList') IS NOT NULL
		DROP TABLE #sTeamList

		IF OBJECT_ID('tempdb..#sLabelList') IS NOT NULL
		DROP TABLE #sLabelList
		
		IF OBJECT_ID('tempdb..#sLabelJsonList') IS NOT NULL
		DROP TABLE #sLabelJsonList
		
END









GO
