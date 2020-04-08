SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [test].[GetPitAgentLabel_tuning]
	@pXML				XML,
	@pCompNo			INT = 0,
	@pCageCodeIn		VARCHAR(14) = ''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	 --EXEC spq.GetPitAgentLabel @pXML = N'<DataSet><Record AgentCodeIn="1000010180"></Record><Record AgentCodeIn="1000048719"></Record><Record AgentCodeIn="1000048718"></Record><Record AgentCodeIn="1000048634"></Record><Record AgentCodeIn="1000048634"></Record></DataSet>' -- xml

	DECLARE 
	@sXML				XML = @pXML,
	@sCompNo			INT = @pCompNo,
	@sCageCodeIn		VARCHAR(14) = @pCageCodeIn
	DECLARE @sNow DATE  = dbo.fnUTC8Now()
	
	/*
	DECLARE @sResult TABLE (
		AgentCodeIn			VARCHAR(14),
		LabelCode			VARCHAR(20),
		LabelName			NVARCHAR(50),
		TagColor			VARCHAR(15),
		FontColor			VARCHAR(15),
	)
	--*/

	DECLARE @vDataSet_XML TABLE(
        AgentCodeIn				VARCHAR(14)
    );

	--CREATE TABLE #sDataLabelList (
	--	AgentCodeIn			VARCHAR(14),
	--	LabelCode			VARCHAR(100),
	--	LabelName			NVARCHAR(50),
	--	TagColor			VARCHAR(15),
	--	FontColor			VARCHAR(15)
	--)	

	CREATE TABLE #sTmpDataList (
	AgentCodeIn			VARCHAR(14),
	LabelCode			VARCHAR(100),
	DaysSinceLastVisit				INT,
	)

	--CREATE TABLE #sAgentLabel (
	--	AgentCodeIn				VARCHAR(14),
	--	AgentCheckInCode		VARCHAR(20), -- old: IsNewAgentCode -> new: AgentCheckInCode 
	--	-- new col: DaysSinceLastVisit (added on 08/05/2019)
	--	DaysSinceLastVisitCode VARCHAR(20),
	--	DaysSinceLastVisit				INT	
	--)

	-- this temp table stores the number of records existed in PitTran Table for each AgentCodeIn from the XML input confined by cageCodeIn
	-- 儲底 AGENT 在本館開工 既COUNT (FOR 戶口首次在本館開工), 因為QUERY 會INNERJOIN dbo.PitTran 既關係, 有些AGENT 未必係呢個TEMP TABLE
	-- for left join in last 
	--CREATE TABLE #sAgentPitCountLst (
	--	AgentCodeIn			VARCHAR(14),
	--	PitCount			INT
	--)

	-- this temp table stores the number of records existed in any cage from PitTran Table for each AgentCodeIn from the XML input
	-- 儲底 AGENT 在集團任何館開工 既COUNT (FOR 首次在集團任何館開工)
	--CREATE	TABLE #sAgentTotalPitCountLst (
	--	AgentCodeIn			VARCHAR(14),
	--	TotalPitCount		INT
	--)

	-- this temp table stores all first time checkins in a cage that has a record in  RollsMary.dbo.eRollTranDtlIOU
	-- for 批額本廳 - 使用批額首次在本館開館
	--CREATE	TABLE	#sAgentFirstTimeIOUInCageLst (
	--	AgentCodeIn			VARCHAR(14),
	--)

	-- temp table for max 

	-- temp table for storing day difference from last checkOutDT for (30 天或以上沒有進場)
	--CREATE TABLE #sAgentDaysSinceLastVisitLst (
	--	AgentCodeIn			VARCHAR(14),
	--	DaysSinceLastVisit	INT
	--)

	INSERT INTO @vDataSet_XML
	(
	    AgentCodeIn
	
	)
	SELECT DISTINCT AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')
	FROM @sXML.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@AgentCodeIn', 'VARCHAR(14)') IS NOT NULL;


	-- #sAgentPitCountLst: a list of PitTran count for matched AgentCodeIn in the inputted cage
		-- for 本廳 - 戶口首次在本館開工 count 
		--INSERT INTO #sAgentPitCountLst (
		--	AgentCodeIn,
		--	PitCount
		--)
		--SELECT
		--	vdsx.AgentCodeIn,  COUNT(*) AS PitCount   
		--FROM @vDataSet_XML vdsx
		--INNER JOIN dbo.PitTran pt
		--ON pt.AgentCodeIn = vdsx.AgentCodeIn 
		--WHERE pt.CompNo = @sCompNo AND pt.CageCodeIn = @sCageCodeIn
		--GROUP BY vdsx.AgentCodeIn
		--HAVING COUNT(*) = 1  -- added on 15/05/2019

		-- #sAgentTotalPitCountLst :  a list of total PitTran count for matched AgentCodeIn in all cages
		-- for 集團 - 首次在集團任何館開工 count
		--INSERT INTO #sAgentTotalPitCountLst (
		--	AgentCodeIn,
		--	TotalPitCount
		--)
		--SELECT 
		--vdsx.AgentCodeIn,  COUNT(*) AS TotalPitCount 
		--FROM @vDataSet_XML vdsx
		--INNER JOIN 
		--dbo.PitTran pt ON pt.AgentCodeIn = vdsx.AgentCodeIn 
		--GROUP BY vdsx.AgentCodeIn
		--HAVING COUNT(*) = 1  -- added on 15/05/2019

		-- #sAgentFirstTimeIOUInCageLst
		-- 批額本廳
		-- use cte temp table to find the PitTran Records with count 1 
		--;WITH cteFirstTimeCheckIn AS (
		--	SELECT   
		--		vdsx.AgentCodeIn,
		--		COUNT(*) AS WorkCount   
		--	FROM @vDataSet_XML vdsx 
		--	INNER JOIN dbo.PitTran pt
		--	ON pt.AgentCodeIn = vdsx.AgentCodeIn
		--	WHERE 
		--		pt.CompNo = @sCompNo 
		--		AND 
		--		pt.CageCodeIn = @sCageCodeIn
		--	GROUP BY vdsx.AgentCodeIn
		--	HAVING COUNT(*) = 1 
		--), cteFirstTimeCheckInWithRollTranNo AS(
		--	-- the inner join pitTran again to get RollTranNo
		--	SELECT 
		--		cftci.AgentCodeIn,
		--		pt.RollTranNo
		--	FROM 
		--	cteFirstTimeCheckIn cftci 
		--	INNER JOIN dbo.PitTran pt
		--	ON pt.AgentCodeIn = cftci.AgentCodeIn
		--	WHERE
		--		pt.CompNo = @sCompNo 
		--		AND 
		--		pt.CageCodeIn = @sCageCodeIn
		--)
		-- use new table's RollTranNo to Find match in dbo.eRollTranDtlIOU DISDINCT match is enough
		--INSERT INTO #sAgentFirstTimeIOUInCageLst (
		--	AgentCodeIn
		--)
		--SELECT DISTINCT 
		--	cftciwrtn.AgentCodeIn
		--FROM cteFirstTimeCheckInWithRollTranNo cftciwrtn INNER JOIN 
		--RollsMary.dbo.eRollTranDtlIOU ertdi
		--ON cftciwrtn.RollTranNo = ertdi.wTranNo 

		-- #sAgentDaysSinceLastVisitLst
		-- for 30 天或以上沒有進場

		-- reference to spq.GetEditShiftSumList
		--;WITH cteMaxCheckinDT AS (
		--	SELECT 
		--	ROW_NUMBER() OVER(PARTITION BY pt.AgentCodeIn ORDER BY pt.CheckInDT DESC) AS RowNum, -- gen rowNum here
		--	pt.RowID,
		--	vdsx.AgentCodeIn,
		--	pt.CheckInDT,
		--	pt.CheckOutDT
		--	FROM @vDataSet_XML vdsx 
		--	INNER JOIN dbo.PitTran pt 
		--	ON pt.AgentCodeIn = vdsx.AgentCodeIn 
		--	WHERE pt.CompNo = @sCompNo AND pt.CageCodeIn = @sCageCodeIn
		--), ctelastCheckOutRec AS(
		--	SELECT 
		--	AgentCodeIn,
		--	cmcid.CheckOutDT
		--	FROM cteMaxCheckinDT cmcid
		--	WHERE cmcid.RowNum = 1
		--)
		--INSERT INTO #sAgentDaysSinceLastVisitLst (
		--	AgentCodeIn,
		--	DaysSinceLastVisit
		--) 
		--SELECT 
		--	clcor.AgentCodeIn,
		--	CASE WHEN clcor.CheckOutDT IS NOT NULL THEN DATEDIFF(DAY, clcor.CheckOutDT, @sNow)  ELSE 0 END 
		--FROM ctelastCheckOutRec clcor
		-- the CASE above handles last records that are not checked Out in the current state
	
	--	INSERT INTO #sAgentLabel
	--(
	--    AgentCodeIn,
	--    AgentCheckInCode, 
	--	DaysSinceLastVisitCode,
	--	DaysSinceLastVisit
	--)
	--SELECT
	--	vdsx.AgentCodeIn,
	--	CASE 
	--		WHEN saftiicl.AgentCodeIn = vdsx.AgentCodeIn THEN 'FIRSTCHECKINIOU'
	--		WHEN sapcl.AgentCodeIn = vdsx.AgentCodeIn THEN 'FIRSTCHECKININPIT'
	--		WHEN satpcl.AgentCodeIn = vdsx.AgentCodeIn THEN 'FIRSTCHECKIN'
	--		ELSE '' END,
	--		CASE WHEN sadslvl.DaysSinceLastVisit >= 30 THEN 'NOCHECKINOVERMONTH' ELSE '' END,
	--		ISNULL(sadslvl.DaysSinceLastVisit, 0)

	--FROM @vDataSet_XML vdsx
	--LEFT JOIN #sAgentPitCountLst sapcl
	--ON sapcl.AgentCodeIn = vdsx.AgentCodeIn
	--LEFT JOIN #sAgentTotalPitCountLst satpcl
	--ON satpcl.AgentCodeIn = vdsx.AgentCodeIn
	--LEFT JOIN #sAgentFirstTimeIOUInCageLst saftiicl
	--ON saftiicl.AgentCodeIn = vdsx.AgentCodeIn
	--LEFT JOIN #sAgentDaysSinceLastVisitLst sadslvl
	--ON sadslvl.AgentCodeIn = vdsx.AgentCodeIn
	;WITH cteFirstTimeCheckIn AS (
		SELECT   
			vdsx.AgentCodeIn,
			COUNT(*) AS WorkCount   
		FROM @vDataSet_XML vdsx 
		INNER JOIN dbo.PitTran pt
		ON pt.AgentCodeIn = vdsx.AgentCodeIn
		WHERE 
			pt.CompNo = @sCompNo 
			AND 
			pt.CageCodeIn = @sCageCodeIn
		GROUP BY vdsx.AgentCodeIn
		HAVING COUNT(*) = 1 
	), cteFirstTimeCheckInWithRollTranNo AS(
		-- the inner join pitTran again to get RollTranNo
		SELECT 
			cftci.AgentCodeIn,
			pt.RollTranNo
		FROM 
		cteFirstTimeCheckIn cftci 
		INNER JOIN dbo.PitTran pt
		ON pt.AgentCodeIn = cftci.AgentCodeIn
		WHERE
			pt.CompNo = @sCompNo 
			AND 
			pt.CageCodeIn = @sCageCodeIn
	), cteMaxCheckinDT AS (
			SELECT 
			ROW_NUMBER() OVER(PARTITION BY pt.AgentCodeIn ORDER BY pt.CheckInDT DESC) AS RowNum, -- gen rowNum here
			pt.RowID,
			vdsx.AgentCodeIn,
			pt.CheckInDT,
			pt.CheckOutDT
			FROM @vDataSet_XML vdsx 
			INNER JOIN dbo.PitTran pt 
			ON pt.AgentCodeIn = vdsx.AgentCodeIn 
			WHERE pt.CompNo = @sCompNo AND pt.CageCodeIn = @sCageCodeIn
	)
	INSERT INTO #sTmpDataList
	(
	    AgentCodeIn,
	    LabelCode,
		DaysSinceLastVisit-- lastcheckin count 
	)
	SELECT t.AgentCodeIn, t.LabelCode, t.DaysSinceLastVisit
	FROM (
		SELECT
			vdsx.AgentCodeIn,
		CASE 
			WHEN saftiicl.AgentCodeIn = vdsx.AgentCodeIn THEN 'FIRSTCHECKINIOU'
			WHEN sapcl.AgentCodeIn = vdsx.AgentCodeIn THEN 'FIRSTCHECKININPIT'
			WHEN satpcl.AgentCodeIn = vdsx.AgentCodeIn THEN 'FIRSTCHECKIN'
			ELSE NULL END AS AgentCheckInCode,
			CASE WHEN sadslvl.DaysSinceLastVisit >= 30 THEN 'NOCHECKINOVERMONTH' ELSE NULL END AS DaysSinceLastVisitCode,
			ISNULL(sadslvl.DaysSinceLastVisit, 0) AS DaysSinceLastVisit
		FROM @vDataSet_XML vdsx
		LEFT JOIN (
			SELECT
				vdsx.AgentCodeIn,  COUNT(*) AS PitCount   
			FROM @vDataSet_XML vdsx
			INNER JOIN dbo.PitTran pt
			ON pt.AgentCodeIn = vdsx.AgentCodeIn 
			WHERE pt.CompNo = @sCompNo AND pt.CageCodeIn = @sCageCodeIn
			GROUP BY vdsx.AgentCodeIn
			HAVING COUNT(*) = 1  -- added on 15/05/2019
		) sapcl
		ON sapcl.AgentCodeIn = vdsx.AgentCodeIn
		LEFT JOIN (
			SELECT 
			vdsx.AgentCodeIn,  COUNT(*) AS TotalPitCount 
			FROM @vDataSet_XML vdsx
			INNER JOIN 
			dbo.PitTran pt ON pt.AgentCodeIn = vdsx.AgentCodeIn 
			GROUP BY vdsx.AgentCodeIn
			HAVING COUNT(*) = 1  -- added on 15/05/2019
		) satpcl
		ON satpcl.AgentCodeIn = vdsx.AgentCodeIn
		LEFT JOIN (
			SELECT DISTINCT 
				cftciwrtn.AgentCodeIn
			FROM cteFirstTimeCheckInWithRollTranNo cftciwrtn INNER JOIN 
			RollsMary.dbo.eRollTranDtlIOU ertdi
			ON cftciwrtn.RollTranNo = ertdi.wTranNo 
		) saftiicl
		ON saftiicl.AgentCodeIn = vdsx.AgentCodeIn
		LEFT JOIN (
		SELECT 
			cmcid.AgentCodeIn,
			CASE WHEN cmcid.CheckOutDT IS NOT NULL THEN DATEDIFF(DAY, cmcid.CheckOutDT, @sNow)  ELSE 0 END AS DaysSinceLastVisit
		FROM cteMaxCheckinDT cmcid
		WHERE cmcid.RowNum = 1
		) sadslvl
		ON sadslvl.AgentCodeIn = vdsx.AgentCodeIn
	) agentLabel
	CROSS APPLY (
		VALUES
			(AgentCodeIn, AgentCheckInCode, DaysSinceLastVisit),
			(AgentCodeIn, DaysSinceLastVisitCode, DaysSinceLastVisit)
	) t(AgentCodeIn, LabelCode, DaysSinceLastVisit)

	--INSERT INTO #sDataLabelList
	--(
	--    AgentCodeIn,
	--	LabelCode,
	--    LabelName,
	--    TagColor,
	--    FontColor
	--)
	--SELECT A.AgentCodeIn,
	--Split.a.value('.', 'VARCHAR(100)'),
	--CASE WHEN  Split.a.value('.', 'VARCHAR(100)') = 'NOCHECKINOVERMONTH' THEN A.DaysSinceLastVisit ELSE N'' END, -- CASE WHEN  Split.a.value('.', 'VARCHAR(100)') = 'NOCHECKINOVERMONTH' THEN A.DaysSinceLastVisit ELSE N'' END
	--'',
	--''
	--FROM
	--(
	--	SELECT AgentCodeIn,
	--	CAST('<M>' + REPLACE(stdl.LabelCodeDisplay, ',', '</M><M>') + '</M>' AS XML) AS LabelCode,
	--	CASE WHEN stdl.DaysSinceLastVisit >= 30 THEN CAST(stdl.DaysSinceLastVisit AS NVARCHAR(50)) ELSE NULL END AS DaysSinceLastVisit
	--	FROM #sTmpDataList stdl
	--) AS A
	--   CROSS APPLY LabelCode.nodes('/M') AS Split(a)

	--   UPDATE sdl 
	--   SET 
	--   sdl.LabelName = CASE WHEN sdl.LabelCode = 'NOCHECKINOVERMONTH'
	--   THEN sdl.LabelName + al.LabelTitle ELSE al.LabelTitle END,
	--   sdl.TagColor = al.BackgroundColor,
	--   sdl.FontColor = al.FontColor 
	--   FROM #sDataLabelList sdl
	--	INNER JOIN dbo.AgentLabel al ON al.LabelCode = sdl.LabelCode
	--	AND al.RecStatus = 'A'

	   SELECT
	   sal.AgentCodeIn,
	   al.LabelCode,
	   CASE WHEN sal.LabelCode = 'NOCHECKINOVERMONTH'
	   THEN CAST(DaysSinceLastVisit AS varchar) + al.LabelTitle ELSE al.LabelTitle END AS LabelName,
	   al.BackgroundColor AS TagColor,
	   al.FontColor 
	   FROM #sTmpDataList sal
		INNER JOIN dbo.AgentLabel al 
		ON al.LabelCode  = sal.LabelCode
		AND al.RecStatus = 'A'

	--SELECT sdl.AgentCodeIn,
 --         sdl.LabelCode,
 --         sdl.LabelName,
 --         sdl.TagColor,
 --         sdl.FontColor 
	--FROM #sDataLabelList sdl
	--WHERE LabelName <> ''





	--IF OBJECT_ID('tempdb..#sAgentLabel') IS NOT NULL 
	--	DROP TABLE #sAgentLabel

	IF OBJECT_ID('tempdb..#sTmpDataList') IS NOT NULL 
		DROP TABLE #sTmpDataList

	--IF OBJECT_ID('tempdb..#sDataLabelList') IS NOT NULL 
	--	DROP TABLE #sDataLabelList

	--IF OBJECT_ID('tempdb..#sAgentPitCountLst') IS NOT NULL 
	--	DROP TABLE #sAgentPitCountLst

	--IF OBJECT_ID('tempdb..#sAgentTotalPitCountLst') IS NOT NULL 
	--	DROP TABLE #sAgentTotalPitCountLst	

	--IF OBJECT_ID('tempdb..#sAgentFirstTimeIOUInCageLst') IS NOT NULL 
	--	DROP TABLE #sAgentFirstTimeIOUInCageLst	


	--IF OBJECT_ID('tempdb..#sAgentDaysSinceLastVisitLst') IS NOT NULL 
	--	DROP TABLE #sAgentDaysSinceLastVisitLst		








END

GO
