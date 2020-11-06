SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentLabelSnapshot](
	/*
		exec [spq].[GetAgentLabelSnapshot] '', 'CREDITCONTROL', '', '' ,''
		Desc : get agent label 
		OP:36045 戶口一旦出現壞帳標籤, 其他標籤一律無效
		
	*/
	@pAgentCodeIn		varchar(14),
	@pLabelType			varchar(50),
	@pDeptCode			varchar(30),
	@pLineGrp			nvarchar(10),
	@pLang				varchar(5)
)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	DECLARE
	@sAgentCodeIn		varchar(14) = @pAgentCodeIn,
	@sLabelType			varchar(50) = @pLabelType,
	@sDeptCode			varchar(30) = @pDeptCode,
	@sLineGrp			nvarchar(10) = @pLineGrp,
	@sLang				varchar(5) = @pLang

/*
	DECLARE @sResult TABLE (
	AgentCodeIn  VARCHAR(14),
	LabelCode	 varchar(30),
	LabelTitle   nvarchar(100),
	BackgroundColor	VARCHAR(10),
	FontColor		VARCHAR(10),
	DeptCode	 varchar(30),
	LineGrp		 nvarchar(10),
	LabelType	 varchar(50),
	Lang		 varchar(5)
	)	
	--*/
	
	CREATE TABLE #sTmpTable (
	AgentCodeIn  VARCHAR(14),
	LabelCode	 varchar(30),
	LabelCount	 INT,
	LabelTitle   nvarchar(100),
	BackgroundColor	VARCHAR(10),
	FontColor		VARCHAR(10),
	DeptCode	 varchar(30),
	LineGrp		 nvarchar(10),
	LabelType	 varchar(50),
	Lang		 varchar(5)
	)
	SELECT @sLang = 'zh-TW' WHERE ISNULL(@sLang, '') = ''
	
	INSERT INTO #sTmpTable 
	( 
	AgentCodeIn ,
	LabelCode ,
	LabelCount,
	LabelTitle ,
	BackgroundColor ,
	FontColor ,
	DeptCode ,
	LineGrp ,
	LabelType ,
	Lang
	)
	SELECT 
	alss.AgentCodeIn,
	alss.LabelCode,
	alss.LabelCount,
	ll.LabelTitle, 
	ls.BackgroundColor,
	ls.FontColor,
	ld.DeptCode,
	ld.LineGrp,
	ld.LabelType,
	ll.Lang
	FROM dbo.AgentLabelSnapshot alss
	INNER JOIN dbo.LabelSet ls ON
	alss.LabelCode = ls.LabelCode
	INNER JOIN dbo.LabelLang ll ON
    ll.LabelCode = ls.LabelCode
	INNER JOIN dbo.LabelDisplay ld ON
    ld.LabelCode = alss.LabelCode
	WHERE (AgentCodeIn = @sAgentCodeIn OR ISNULL(@sAgentCodeIn, '') = '')
	AND ll.Lang = @sLang
	AND (ld.LabelType = @sLabelType  OR ld.LabelType = '')
	AND (ld.DeptCode = @sDeptCode  OR ld.DeptCode = '')
	AND (ld.LineGrp = @sLineGrp OR ld.LineGrp = '')
	AND (@sLabelType <> '' OR @sDeptCode <> '' OR @sLineGrp <> '')
	UNION ALL
	SELECT 
	alss.AgentCodeIn,
	alss.LabelCode,
	alss.LabelCount,
	ll.LabelTitle,
	ls.BackgroundColor,
	ls.FontColor,
	ld.DeptCode,
	ld.LineGrp,
	ld.LabelType,
	ll.Lang
	FROM dbo.AgentLabelSnapshot alss
	INNER JOIN dbo.LabelSet ls ON
	alss.LabelCode = ls.LabelCode
	INNER JOIN dbo.LabelLang ll ON
    ll.LabelCode = ls.LabelCode
	INNER JOIN dbo.LabelDisplay ld ON
    ld.LabelCode = alss.LabelCode
	WHERE AgentCodeIn = @sAgentCodeIn AND ll.Lang = @sLang AND ld.LabelType = '' AND ld.DeptCode = '' AND ld.LineGrp = ''
	AND @sLabelType = '' AND @sDeptCode = '' AND @sLineGrp = ''
	
	;WITH cteBadDeptList AS
	(
	SELECT AgentCodeIn FROM #sTmpTable
	WHERE LabelCode = 'BADDEBT'
	)	
	
	SELECT stt.AgentCodeIn ,
           stt.LabelCode ,
           stt.LabelTitle + CASE WHEN stt.LabelCount = -1 THEN '' ELSE CAST(stt.LabelCount AS VARCHAR(3)) END AS LabelTitle,
           stt.BackgroundColor ,
           stt.FontColor ,
           stt.DeptCode ,
           stt.LineGrp ,
           stt.LabelType 
		   FROM #sTmpTable stt
	INNER JOIN cteBadDeptList cbdl
	ON stt.AgentCodeIn = cbdl.AgentCodeIn
	WHERE stt.LabelCode NOT IN (
	'30RETURNROLLING',
	'30RETURNNOROLLING',
	'30NORETURNROLLING',
	'30NORETURNNOROLLING',
	'REDUCEM',
	'NEWCREDITEXPIRED',
	'IOU_OVER100DAYS',
	'MTHINTRELATE',
	'REOWEM',
	'60NORETURN'
	)
	UNION ALL
	SELECT stt.AgentCodeIn ,
           stt.LabelCode ,
           CASE WHEN stt.LabelCode = 'NOCHECKINOVERMONTH' THEN CAST(stt.LabelCount AS VARCHAR(3)) + stt.LabelTitle ELSE --XX天沒進場
		   stt.LabelTitle + CASE WHEN stt.LabelCount = -1 THEN '' ELSE CAST(stt.LabelCount AS VARCHAR(3)) END END AS LabelTitle,
           stt.BackgroundColor ,
           stt.FontColor ,
           stt.DeptCode ,
           stt.LineGrp ,
           stt.LabelType 
		   FROM #sTmpTable stt
	LEFT JOIN cteBadDeptList cbdl
	ON stt.AgentCodeIn = cbdl.AgentCodeIn
	WHERE cbdl.AgentCodeIn IS NULL


	IF OBJECT_ID('tempdb..#sTmpTable') IS NOT NULL 
	DROP TABLE #sTmpTable	

END
GO
