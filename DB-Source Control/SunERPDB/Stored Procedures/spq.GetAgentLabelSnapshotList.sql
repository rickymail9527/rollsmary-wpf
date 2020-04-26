SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentLabelSnapshotList](
	/*
		exec [spq].[GetAgentLabelSnapshotList] '[{"AgentCodeIn":"10000000010112"},{"AgentCodeIn":"1000048719"}]', 'PROGRAM', '', '' ,''
		Desc : get agent label 
		** BADDEBT使唔使HANDLE??

		
	*/
	@pJson				NVARCHAR(MAX)	,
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

--DECLARE
--	@pJson				NVARCHAR(MAX) = N'[{"AgentCodeIn":"10000000010112"},{"AgentCodeIn":"1000048719"}]',
--	@pLabelType			varchar(50) = 'PROGRAM',
--	@pDeptCode			varchar(30) = '',
--	@pLineGrp			nvarchar(10)= '',
--	@pLang				varchar(5) = ''



	DECLARE	
	@sJson				NVARCHAR(MAX) = @pJson,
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
	
	
	CREATE TABLE #sAgentCodeInList (
        AgentCodeIn				VARCHAR(14)
    );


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
	
	INSERT INTO #sAgentCodeInList
	(
	    AgentCodeIn	
	)
	SELECT
		AgentCodeIn
	FROM OPENJSON(@pJson) 
	WITH (			 	  
		AgentCodeIn NVARCHAR(14) '$.AgentCodeIn'		
	);

	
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
	INNER JOIN #sAgentCodeInList vdsx ON
    vdsx.AgentCodeIn = alss.AgentCodeIn
	INNER JOIN dbo.LabelSet ls ON
	alss.LabelCode = ls.LabelCode
	INNER JOIN dbo.LabelLang ll ON
    ll.LabelCode = ls.LabelCode
	INNER JOIN dbo.LabelDisplay ld ON
    ld.LabelCode = alss.LabelCode
	WHERE 
	ll.Lang = @sLang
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
	INNER JOIN #sAgentCodeInList vdsx ON
    vdsx.AgentCodeIn = alss.AgentCodeIn
	INNER JOIN dbo.LabelSet ls ON
	alss.LabelCode = ls.LabelCode
	INNER JOIN dbo.LabelLang ll ON
    ll.LabelCode = ls.LabelCode
	INNER JOIN dbo.LabelDisplay ld ON
    ld.LabelCode = alss.LabelCode
	WHERE ll.Lang = @sLang AND ld.LabelType = '' AND ld.DeptCode = '' AND ld.LineGrp = ''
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
           stt.LabelType ,
		   stt.Lang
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
           stt.LabelTitle + CASE WHEN stt.LabelCount = -1 THEN '' ELSE CAST(stt.LabelCount AS VARCHAR(3)) END AS LabelTitle,
           stt.BackgroundColor ,
           stt.FontColor ,
           stt.DeptCode ,
           stt.LineGrp ,
           stt.LabelType ,
		   stt.Lang
		   FROM #sTmpTable stt
	LEFT JOIN cteBadDeptList cbdl
	ON stt.AgentCodeIn = cbdl.AgentCodeIn
	WHERE cbdl.AgentCodeIn IS NULL


	IF OBJECT_ID('tempdb..#sTmpTable') IS NOT NULL 
	DROP TABLE #sTmpTable	
	IF OBJECT_ID('tempdb..#sAgentCodeInList') IS NOT NULL 
	DROP TABLE #sAgentCodeInList	
	
END
GO
