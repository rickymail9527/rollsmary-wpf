SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetRptPitContact]
	/*
		exec [test].[GetRptPitContact] 80 ,'8000000001', '2019-02-01 10:00:00.0000000', '2019-08-27 10:00:00.0000000'
	*/
	@pCompNo			INT = 0,
	@pCageCodeIn		varchar(14) = '',
	@pStartDT			DATETIME2(7) = NULL,
	@pEndDT				DATETIME2(7) = NULL
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	
	/*
	0.1  declare variables
	0.2  declare tables

	1.1  find @sStartPitDate , @sEndPitDate
	1.2  拎PITTRAN
	1.3  拎 PitContactLog
	1.4  ContactCode 對番TITLE
	1.5  Join 埋 #sTmpPitTran, #sTmpPitContact , #sTmpContactCode , INSERT 去 #sTmpResult
	1.6  拎本金DISPLAY
	1.7  拎AGENT LABEL
	1.8  出RESULT

	*/
	
	SET NOCOUNT ON;

	-- 0.1  declare variables
	DECLARE
	@sCompNo			INT = @pCompNo,
	@sCageCodeIn		VARCHAR(14) = @pCageCodeIn,
	@sStartDT			DATETIME2(7) = @pStartDT,
	@sEndDT				DATETIME2(7) = ISNULL(@pEndDT, dbo.fnUTC8Now())


	--DECLARE @sRtn TABLE
	--(	
	--		RowID				BIGINT,
	--		PitTranRID			BIGINT,
	--		PitDate				DATE,
	--		CheckInDT			DATETIME2(7),
	--		CheckOutDT			DATETIME2(7),
	--		CrtTimestamp		DATETIME2(7),
	--		AgentCodeIn			VARCHAR(14),
	--		AgentCodeDisplay	NVARCHAR(30),
	--		AgentCName			nvarchar(1000),
	--		CapitalDisplay      NVARCHAR(2000),
	--		ContactCodeDisplay	NVARCHAR(1000),
	--      Step				INT,
	--		ContactDetail		NVARCHAR(1000),
	--		UpdByCName			nvarchar(50),
	--		AgentType			varchar(15),
	--		LabelName			NVARCHAR(1000),
	--		PitAuthType			NVARCHAR(5),
	--		ContactCustName		nvarchar(50),
	--		PrimaryContact		char(1)
	--)
	--SELECT *
	--FROM @sRtn;
	--RETURN;
	
	-- 0.2  declare tables
	CREATE TABLE #sTmpPitTran (
		RowID BIGINT,
		PitDate DATE,
		CheckInDT DATETIME2(7),
		CheckOutDT DATETIME2(7),
		AgentCodeIn VARCHAR(14),
		AgentType VARCHAR(15),
		RecStatus CHAR(1)
	)
	
	CREATE TABLE #sTmpResult (
		RowID				BIGINT,
		PitTranRID			BIGINT,
		PitDate				DATE,
		CheckInDT			DATETIME2(7),
		CheckOutDT			DATETIME2(7),
		CrtTimestamp		DATETIME2(7),
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),
		AgentCName			nvarchar(200),
		CapitalDisplay      NVARCHAR(2000),
		ContactCodeDisplay	NVARCHAR(1000),
		Step				INT,  -- added on 25/03/2020
		ContactDetail		NVARCHAR(1000),
		UpdByCName			nvarchar(50),
		AgentType			varchar(15),
		PitAuthType			NVARCHAR(5),
		ContactCustName		nvarchar(50),
		PrimaryContact		char(1)

	)

	CREATE TABLE #sGetAgentLabel(
		AgentCodeIn			VARCHAR(14),
		LabelCode			VARCHAR(20),
		LabelName			NVARCHAR(50),
		TagColor			VARCHAR(15),
		FontColor			VARCHAR(15)
	)

	CREATE TABLE #sAggAgentLabel(
		AgentCodeIn			VARCHAR(14),		
		LabelName			NVARCHAR(50)
	)

	CREATE TABLE #sTmpPitContact (
	PitTranRID		BIGINT, 
	PitContactRID   BIGINT, -- added on 25/03/2020
	RowID			BIGINT,
	CrtTimestamp	DATETIME2(7),
	Step			INT,  -- added on 25/03/2020
	ContactCode		NVARCHAR(1000),
	ContactDetail	NVARCHAR(1000),
	PitAuthType			varchar(10),
	ContactCustName		nvarchar(50),
	PrimaryContact		char(1),
	UpdBy			BIGINT
	)

	CREATE TABLE #sPitCapital (
		PitTranRID				BIGINT,
		CapitalDisplay			NVARCHAR(1000)
	)


	CREATE TABLE #sTmpContactCode
	(
	PitContactRID BIGINT,
	Step		  INT,
	ContactCode   NVARCHAR(1000)
	)
	CREATE TABLE #sPitShift(
		CompNo  INT,
		CageCodeIn VARCHAR(14),
		PitDate	 DATE,
		StartDT	DATETIME2(7),
		EndDT	DATETIME2(7)
	)

	CREATE TABLE #sStartPitDate(
		CompNo  INT,
		CageCodeIn VARCHAR(14),
		StartPitDate	 DATE
	)

	CREATE TABLE #sEndPitDate(
		CompNo  INT,
		CageCodeIn VARCHAR(14),
		EndPitDate	 DATE
	)


	-- 1.1 find @sStartPitDate , @sEndPitDate
	
	INSERT INTO #sPitShift
	(
	    CompNo,
		CageCodeIn,
		PitDate,
	    StartDT,
	    EndDT
	)
	SELECT
	ps.CompNo,
	ps.CageCodeIn,
	ps.PitDate,
	ps.StartDT,
	ps.EndDT
	FROM dbo.PitShift ps
	WHERE
		(@sCompNo = 0  OR ps.CompNo = @sCompNo)
		AND 
		(@sCageCodeIn = '' OR ps.CageCodeIn = @sCageCodeIn)
		AND
		((ps.StartDT <= @sEndDT AND ps.EndDT > @sEndDT)
		OR
		(@sStartDT IS NULL OR (ps.StartDT <= @sStartDT AND ps.EndDT > @sStartDT) ))

	IF @sStartDT IS NULL
	BEGIN
		-- 冇下限就用個個場最細PITDATE
		INSERT INTO #sStartPitDate
			(
				CompNo,
				CageCodeIn,
				StartPitDate
			)
			SELECT
			ps.CompNo,
			ps.CageCodeIn,
			MIN(ps.PitDate) AS StartPitDate
			FROM #sPitShift ps
			GROUP BY
			ps.CompNo, ps.CageCodeIn

	END
	ELSE
    BEGIN
		INSERT INTO #sStartPitDate
			(
				CompNo,
				CageCodeIn,
				StartPitDate
			)
			SELECT
			ps.CompNo,
			ps.CageCodeIn,
			ps.PitDate AS StartPitDate
			FROM #sPitShift ps
			WHERE
				ps.StartDT <= @sStartDT AND ps.EndDT > @sStartDT
	
	END

	INSERT INTO #sEndPitDate
	(
	    CompNo,
	    CageCodeIn,
	    EndPitDate
	)
	SELECT
	ps.CompNo,
	ps.CageCodeIn,
	ps.PitDate AS EndPitDate
	FROM #sPitShift ps
	WHERE
		StartDT <= @sEndDT AND EndDT > @sEndDT


	-- 1.2 拎PITTRAN
	INSERT INTO #sTmpPitTran
	(
	    RowID,
	    PitDate,
	    CheckInDT,
	    CheckOutDT,
	    AgentCodeIn,
	    AgentType,
		RecStatus
	)
	SELECT
		pt.RowID,
	    pt.PitDate,
	    pt.CheckInDT,
	    pt.CheckOutDT,
	    pt.AgentCodeIn,
	    pt.AgentType,
		pt.RecStatus
	FROM dbo.PitTran pt
	INNER JOIN #sStartPitDate sspd
	ON sspd.CompNo = pt.CompNo AND sspd.CageCodeIn = pt.CageCodeIn
	INNER JOIN #sEndPitDate sepd
	ON sepd.CompNo = pt.CompNo AND sepd.CageCodeIn = pt.CageCodeIn
	WHERE (pt.CompNo = @sCompNo OR @sCompNo = 0 ) --集團=0
	   AND (pt.CageCodeIn = @sCageCodeIn OR @sCageCodeIn = '') 
	   AND 
	   (
			-- 本更入場 
			(pt.PitDate >= sspd.StartPitDate
			AND 
			pt.PitDate <= sepd.EndPitDate)
		OR 
			-- 不是 @sStartPitDate, @sEndPitDate 內入場, 但 @sStartPitDate, @sEndPitDate 內 仍然在場 (avoid D status, pitdate > sepd.EndPitDate)
			( pt.RecStatus = 'A' AND pt.PitDate <= sepd.EndPitDate) -- RecStatus = 'A' implies pt.CheckOutPitDate IS NULL
		OR 
			( pt.PitDate < sspd.StartPitDate AND pt.CheckOutPitDate > sepd.EndPitDate  AND pt.RecStatus = 'T' )
		OR
			-- 不是startDT, endDT 內入場/ 不是本更離場, 但 @sStartPitDate, @sEndPitDate 內 離場
			(pt.CheckOutPitDate >=  sspd.StartPitDate
			AND
			pt.CheckOutPitDate <= sepd.EndPitDate)
		)
		
	-- 1.3 拎 PitContactLog
	INSERT INTO #sTmpPitContact 
	( 
		PitTranRID,
		PitContactRID, --
		RowID ,
		CrtTimestamp ,
		Step,
		ContactCode,
		ContactDetail ,
		PitAuthType ,
		ContactCustName ,
		PrimaryContact ,
		UpdBy 
	)
	SELECT 
		pc.PitTranRID,
		pc.PitContactRID, --
		pc.RowID,
		pc.CrtTimestamp, 
		pc.Step,
		pc.ContactCode, -- 
		pc.ContactDetail,
		pc.PitAuthType,
		pc.CustName AS ContactCustName,
		pc.PrimaryContact,
		pc.UpdBy
	FROM dbo.PitContactLog pc
	INNER JOIN #sTmpPitTran
	ON #sTmpPitTran.RowID = pc.PitTranRID
		  

	-- 1.4  ContactCode 對番TITLE
	;WITH cteContactCode AS (
		SELECT
		PitContactRID,
		Step,
		value AS ContactCode
		FROM #sTmpPitContact
		CROSS APPLY STRING_SPLIT(ContactCode, ',')
	)
	INSERT INTO #sTmpContactCode
	(
	    PitContactRID,
		Step, -- 
	    ContactCode
	)
	SELECT 
	PitContactRID, 
	Step,
	STRING_AGG(lui.Title, ',')  
	FROM cteContactCode stpc 
	LEFT JOIN dbo.LookUpItem lui ON lui.RecCode = stpc.ContactCode 
	WHERE  
	lui.RecType = 'PIT_CONTACT_TYPE'
	--AND
 --   lui.RecStatus = 'A'
	GROUP BY stpc.PitContactRID, stpc.Step
	

	-- 1.5  Join 埋 #sTmpPitTran, #sTmpPitContact , #sTmpContactCode , INSERT 去 #sTmpResult
	INSERT INTO #sTmpResult ( 
		RowID ,
		PitTranRID ,
		PitDate ,
		CheckInDT ,
		CheckOutDT ,
		CrtTimestamp ,
		AgentCodeIn ,
		AgentCodeDisplay ,
		AgentCName ,
		CapitalDisplay ,
		ContactCodeDisplay ,
		Step,
		ContactDetail ,
		UpdByCName ,
		AgentType ,
		PitAuthType ,
		ContactCustName ,
		PrimaryContact
	)
	SELECT stpc.RowID,
		   stpc.PitTranRID,
		   pt.PitDate,
		   pt.CheckInDT,
		   pt.CheckOutDT,
           stpc.CrtTimestamp,
		   pt.AgentCodeIn,
		   ma.wAgentCode_Display,
		   ma.wCName + CASE WHEN ISNULL(ma.wNickName, '') != '' THEN '(' + ma.wNickName + ')' ELSE '' END ,
		   '' AS CapitalRemark,
		   ISNULL(stcc.ContactCode, N'') AS ContactCodeDisplay,
		   stpc.Step,
           stpc.ContactDetail, 
		   mu.wCName,
		   pt.AgentType,
		   CASE WHEN stpc.PitAuthType = 'CUST' THEN N'客人' 
				WHEN stpc.PitAuthType = 'OWNER' THEN N'戶主'
				WHEN stpc.PitAuthType =  'BOSS' THEN N'幕老'
				WHEN stpc.PitAuthType =  'AUTH' THEN N'授權人'
				ELSE N'' END AS PitAuthType,
		   stpc.ContactCustName ,
		   stpc.PrimaryContact
	FROM #sTmpPitContact stpc 
	INNER JOIN #sTmpPitTran pt ON pt.RowID = stpc.PitTranRID 
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pt.AgentCodeIn
	LEFT JOIN #sTmpContactCode stcc ON stcc.PitContactRID = stpc.PitContactRID AND stcc.Step = stpc.Step
	LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = stpc.UpdBy


	-- 1.6  拎本金DISPLAY
	;WITH cteCapitalRemark AS (		
		SELECT DISTINCT
			ptc.PitTranRID,
			ptc.Amt,
			CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui.Title, '')  AS AmtDisplay
		FROM dbo.PitTranCapital ptc
		INNER JOIN #sTmpResult st
			ON st.PitTranRID = ptc.PitTranRID
		LEFT JOIN dbo.LookUpItem lui
			ON lui.RecCode = ptc.AmtType
			AND lui.RecType = 'PIT_CAPITAL_TYPE'
		WHERE 
			ptc.RecStatus = 'A'
			AND ptc.RecType = 'CAPITAL'
	)			
	INSERT INTO #sPitCapital
	(
		PitTranRID,
		CapitalDisplay
	)
	SELECT 
		clr.PitTranRID,
		STRING_AGG(clr.AmtDisplay, N' + ')
	FROM cteCapitalRemark clr
	GROUP BY clr.PitTranRID

	-- 1.7  拎AGENT LABEL
	DECLARE @sAgentLabelXML XML;
	SET @sAgentLabelXML = (
	SELECT 
		DISTINCT st.AgentCodeIn	 
	FROM #sTmpResult st
		for xml raw('Record'),root('DataSet'))  

	INSERT INTO #sGetAgentLabel
	(
	    AgentCodeIn,
	    LabelCode,
	    LabelName,
	    TagColor,
	    FontColor
	)
	EXEC spq.GetAgentLabel @pXML = @sAgentLabelXML -- xml

	INSERT INTO #sAggAgentLabel
	(
	    AgentCodeIn,
	    LabelName
	)
	SELECT AgentCodeIn,
           STRING_AGG(LabelName, ',') 
		   FROM #sGetAgentLabel
		   GROUP BY AgentCodeIn


	-- 1.8 出RESULT
	SELECT st.RowID,
           st.PitTranRID,
           st.PitDate,
           st.CheckInDT,
		   st.CheckOutDT,
           st.CrtTimestamp,
           st.AgentCodeIn,
           st.AgentCodeDisplay,
           st.AgentCName,
           ISNULL(spt.CapitalDisplay, N'') AS CapitalDisplay,
           st.ContactCodeDisplay,
           st.Step,
		   st.ContactDetail,
           st.UpdByCName,
           st.AgentType,
		   saal.LabelName,
		   st.PitAuthType,
		   st.ContactCustName,
		   st.PrimaryContact
	FROM #sTmpResult st
	INNER JOIN #sAggAgentLabel saal
		ON st.AgentCodeIn = saal.AgentCodeIn
	LEFT JOIN #sPitCapital spt
		ON spt.PitTranRID = st.PitTranRID
	ORDER BY st.PitTranRID, st.Step

IF OBJECT_ID('tempdb..#sTmpPitTran') IS NOT NULL 
	DROP TABLE #sTmpPitTran


IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL 
DROP TABLE #sTmpResult	

IF OBJECT_ID('tempdb..#sPitCapital') IS NOT NULL 
DROP TABLE #sPitCapital	

IF OBJECT_ID('tempdb..#sTmpPitContact') IS NOT NULL 
DROP TABLE #sTmpPitContact	

IF OBJECT_ID('tempdb..#sTmpContactCode') IS NOT NULL 
DROP TABLE #sTmpContactCode	

IF OBJECT_ID('tempdb..#sGetAgentLabel') IS NOT NULL 
DROP TABLE #sGetAgentLabel	

IF OBJECT_ID('tempdb..#sAggAgentLabel') IS NOT NULL 
DROP TABLE #sAggAgentLabel	

IF OBJECT_ID('tempdb..#sPitShift') IS NOT NULL 
DROP TABLE #sPitShift

IF OBJECT_ID('tempdb..#sStartPitDate') IS NOT NULL 
DROP TABLE #sStartPitDate

IF OBJECT_ID('tempdb..#sEndPitDate') IS NOT NULL 
DROP TABLE #sEndPitDate





END










GO
