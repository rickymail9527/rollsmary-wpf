SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [test].[GetPitAgentLabel]
	@pXML				XML,
	@pCompNo			INT = 0,
	@pCageCodeIn		VARCHAR(14) = ''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	 --EXEC spq.GetPitAgentLabel @pXML = N'<DataSet><Record AgentCodeIn="5200021198"></Record><Record AgentCodeIn="1000048719"></Record><Record AgentCodeIn="1000048718"></Record><Record AgentCodeIn="1000010180"></Record><Record AgentCodeIn="1000048634"></Record></DataSet>' -- xml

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

	CREATE TABLE #sPitTranList_Label (
		RowID				BIGINT,
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		AgentCodeIn			VARCHAR(14),
		RollTranNo			VARCHAR(14),
		CheckInDT			DATETIME2(7),
		CheckOutDT			DATETIME2(7),
		RecStatus           CHAR(1)
	)	

	CREATE TABLE #sDataLabelList (
		AgentCodeIn			VARCHAR(14),
		LabelCode			VARCHAR(100),
		LabelName			NVARCHAR(50),
		TagColor			VARCHAR(15),
		FontColor			VARCHAR(15)
	)	


	CREATE TABLE #sAgentLabel (
		AgentCodeIn				VARCHAR(14),
		AgentCheckInCode		VARCHAR(20), -- old: IsNewAgentCode -> new: AgentCheckInCode 
		-- new col: DaysSinceLastVisit (added on 08/05/2019)
		DaysSinceLastVisitCode VARCHAR(20),
		DaysSinceLastVisit				INT	
	)

	-- this temp table stores the number of records existed in PitTran Table for each AgentCodeIn from the XML input confined by cageCodeIn
	-- 儲底 AGENT 在本館開工 既COUNT (FOR 戶口首次在本館開工), 因為QUERY 會INNERJOIN dbo.PitTran 既關係, 有些AGENT 未必係呢個TEMP TABLE
	-- for left join in last 
	CREATE TABLE #sAgentPitCountLst (
		AgentCodeIn			VARCHAR(14),
		PitCount			INT
	)

	-- this temp table stores the number of records existed in any cage from PitTran Table for each AgentCodeIn from the XML input
	-- 儲底 AGENT 在集團任何館開工 既COUNT (FOR 首次在集團任何館開工)
	CREATE	TABLE #sAgentTotalPitCountLst (
		AgentCodeIn			VARCHAR(14),
		TotalPitCount		INT
	)

	-- this temp table stores all first time checkins in a cage that has a record in  RollsMary.dbo.eRollTranDtlIOU
	-- for 批額本廳 - 使用批額首次在本館開館
	CREATE	TABLE	#sAgentFirstTimeIOUInCageLst (
		AgentCodeIn			VARCHAR(14),
	)

	-- temp table for max 

	-- temp table for storing day difference from last checkOutDT for (30 天或以上沒有進場)
	CREATE TABLE #sAgentDaysSinceLastVisitLst (
		AgentCodeIn			VARCHAR(14),
		DaysSinceLastVisit	INT
	)

	INSERT INTO @vDataSet_XML
	(
	    AgentCodeIn
	
	)
	SELECT DISTINCT AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')
	FROM @sXML.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@AgentCodeIn', 'VARCHAR(14)') IS NOT NULL;

	-- temp table #sPitTranList_Label

	INSERT INTO #sPitTranList_Label
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    AgentCodeIn,
		RollTranNo,
		CheckInDT,
		CheckOutDT,
		RecStatus
	)
	SELECT 
		pt.RowID,
		pt.CompNo,
		pt.CageCodeIn,
		pt.AgentCodeIn,
		pt.RollTranNo,
		pt.CheckInDT,
		pt.CheckOutDT,
		pt.RecStatus
	FROM dbo.PitTran pt 
	INNER JOIN @vDataSet_XML vdsx
	ON pt.AgentCodeIn = vdsx.AgentCodeIn
	WHERE pt.RecStatus <> 'D'
	

	-- #sAgentPitCountLst: a list of PitTran count for matched AgentCodeIn in the inputted cage
		-- for 本廳 - 戶口首次在本館開工 count 
		INSERT INTO #sAgentPitCountLst (
			AgentCodeIn,
			PitCount
		)
		SELECT
			vdsx.AgentCodeIn,  COUNT(*) AS PitCount   
		FROM @vDataSet_XML vdsx
		INNER JOIN #sPitTranList_Label sptl
		ON sptl.AgentCodeIn = vdsx.AgentCodeIn 
		WHERE sptl.CompNo = @sCompNo AND sptl.CageCodeIn = @sCageCodeIn
		GROUP BY vdsx.AgentCodeIn
		HAVING COUNT(*) = 1  -- added on 15/05/2019

		-- #sAgentTotalPitCountLst :  a list of total PitTran count for matched AgentCodeIn in all cages
		-- for 集團 - 首次在集團任何館開工 count
		INSERT INTO #sAgentTotalPitCountLst (
			AgentCodeIn,
			TotalPitCount
		)
		SELECT 
		vdsx.AgentCodeIn,  COUNT(*) AS TotalPitCount 
		FROM @vDataSet_XML vdsx
		INNER JOIN 
		#sPitTranList_Label sptl ON sptl.AgentCodeIn = vdsx.AgentCodeIn 
		GROUP BY vdsx.AgentCodeIn
		HAVING COUNT(*) = 1  -- added on 15/05/2019

		-- #sAgentFirstTimeIOUInCageLst
		-- 批額本廳
		-- use cte temp table to find the PitTran Records with count 1 or 0

		;WITH cteFirstTimeCheckIn AS (
			SELECT   
				vdsx.AgentCodeIn,
				ISNULL(SUM(CASE WHEN sptl.AgentCodeIn IS NOT NULL THEN 1 ELSE 0 END),0) AS WorkCount  
			FROM @vDataSet_XML vdsx 
			LEFT JOIN #sPitTranList_Label sptl
			ON sptl.AgentCodeIn = vdsx.AgentCodeIn
				AND 
				sptl.CompNo = @sCompNo
				AND 
				sptl.CageCodeIn = @sCageCodeIn
			GROUP BY vdsx.AgentCodeIn
			HAVING ISNULL(SUM(CASE WHEN sptl.AgentCodeIn IS NOT NULL THEN 1 ELSE 0 END),0)  <= 1 
		)
		, cteFirstTimeCheckInWithRollTranNo AS(
			-- the inner join pitTran again to get RollTranNo
			SELECT 
				cftci.AgentCodeIn,
				sptl.RollTranNo
			FROM 
			cteFirstTimeCheckIn cftci 
			INNER JOIN #sPitTranList_Label sptl
			ON sptl.AgentCodeIn = cftci.AgentCodeIn
			WHERE
				sptl.CompNo = @sCompNo 
				AND 
				sptl.CageCodeIn = @sCageCodeIn
		)
		-- use new table's RollTranNo to Find match in dbo.eRollTranDtlIOU DISDINCT match is enough
		INSERT INTO #sAgentFirstTimeIOUInCageLst (
			AgentCodeIn
		)
		SELECT DISTINCT 
			cftciwrtn.AgentCodeIn
		FROM cteFirstTimeCheckInWithRollTranNo cftciwrtn INNER JOIN 
		RollsMary.dbo.eRollTranDtlIOU ertdi
		ON cftciwrtn.RollTranNo = ertdi.wTranNo 


		-- #sAgentDaysSinceLastVisitLst
		-- for 30 天或以上沒有進場

		-- new logic added on 10/12/2019
		-- 入左場照出, 直到離左場
		-- 分左客的話, 是但1條離左場就唔出

		-- ROW_NUMBER(): reference to spq.GetEditShiftSumList
		;WITH cteMaxCheckinDT AS (
			SELECT 
			ROW_NUMBER() OVER(PARTITION BY sptl.AgentCodeIn ORDER BY sptl.CheckInDT DESC) AS RowNum, -- gen rowNum here
			sptl.RowID,
			vdsx.AgentCodeIn,
			sptl.RollTranNo,
			sptl.CheckInDT,
			sptl.CheckOutDT,
			sptl.RecStatus
			FROM @vDataSet_XML vdsx 
			INNER JOIN #sPitTranList_Label sptl 
			ON sptl.AgentCodeIn = vdsx.AgentCodeIn 
			WHERE RecStatus = 'T' -- 只拎離左場既RECORDS
			--WHERE pt.CompNo = @sCompNo AND pt.CageCodeIn = @sCageCodeIn -- removed on 27/08/2019 for new logic: 按集團入場數計算
		), 
		cteStillInPitAgent AS ( -- TEMP TABLE儲低仲在場既人
			SELECT DISTINCT
			sptl.AgentCodeIn,
			sptl.RollTranNo -- for cteSplitCust
			FROM #sPitTranList_Label sptl
			WHERE sptl.RecStatus = 'A'
		),
		cteSuspendList AS (
			SELECT 
			ert.wTranNo AS RollTranNo
			FROM Rollsmary.dbo.eRollingCentreDtl rcd
			INNER JOIN Rollsmary.dbo.eRollTran ert
				ON ert.RowID = rcd.wRefNo
			WHERE 
				wType = 'R_SUSPEND'
				AND rcd.wStatus = 'O'
		),
		cteTmpRollTran AS (
			SELECT 
				DISTINCT
				ert.wAgentCodeIn AS AgentCodeIn
				,ert.wTranNo AS RollTranNo
				FROM @vDataSet_XML vdsx
				INNER JOIN RollsMary.dbo.eRollTran ert
					 ON vdsx.AgentCodeIn = ert.wAgentCodeIn
				INNER JOIN RollsMary.dbo.eRollTranDtl ertd
					ON ertd.wTranNo = ert.wTranNo
				LEFT JOIN cteSuspendList sl 
					ON ert.RowID = sl.RollTranNo
				LEFT JOIN dbo.pittran pt 
					ON ertd.wAgentCodeIn = pt.AgentCodeIn
					AND ertd.wTranNo = pt.RollTranNo
					AND ertd.wSection = pt.RollTranSection
				WHERE 
					 (ISNULL(ert.wStatus_SMS, '') = ''
					OR ISNULL(ert.wStatus_Place, '') = '')
					AND ert.wStatus = 'O'
					AND pt.RollTranNo IS NULL --以防較早的section 已離埸但出現在此轉碼卡入場客人LIST
					AND sl.RollTranNo IS NULL --以防做左暫離既record出現在此轉碼卡入場客人LIST
		),
		cteRollTranCheckin AS (
			SELECT DISTINCT
			sarl.AgentCodeIn
			--,sarl.RollTranNo
			FROM cteTmpRollTran sarl
			LEFT JOIN #sPitTranList_Label sptl
				ON sptl.AgentCodeIn = sarl.AgentCodeIn
				AND sptl.RollTranNo = sarl.RollTranNo
			WHERE 
				sptl.RowID IS NULL
		),
		cteSplitCust AS(
			SELECT 
			sptl.RollTranNo,
			SUM(CASE WHEN sptl.RecStatus = 'T' THEN 1 ELSE 0 END) AS LeaveCount -- 是但1條分客離左場 => + count
			FROM #sPitTranList_Label sptl INNER JOIN cteStillInPitAgent csipa 
			ON sptl.RollTranNo = csipa.RollTranNo
			GROUP BY sptl.RollTranNo
		),
		cteStillInPitSplitCut AS (
			SELECT DISTINCT
			csipa.AgentCodeIn
			FROM cteStillInPitAgent csipa
			INNER JOIN 
			cteSplitCust csc
			ON csc.RollTranNo = csipa.RollTranNo
			WHERE LeaveCount = 0
		)
		,
		ctelastCheckOutRec AS(
			SELECT 
			cmcid.AgentCodeIn,
			cmcid.CheckOutDT
			FROM cteMaxCheckinDT cmcid
			LEFT JOIN cteStillInPitSplitCut csipsc
			ON csipsc.AgentCodeIn = cmcid.AgentCodeIn
			LEFT JOIN cteRollTranCheckin crtc
			ON cmcid.AgentCodeIn = crtc.AgentCodeIn
			WHERE 
				cmcid.RowNum = 1
				AND
				(
				csipsc.AgentCodeIn IS NOT NULL -- 只拎而家仲在場的AGENT而又有MAX CheckOutDT, 又冇是但1條分客離左場 
				OR 
				crtc.AgentCodeIn IS NOT NULL) -- 在場客人/ 轉碼卡入場客人
		)
		INSERT INTO #sAgentDaysSinceLastVisitLst (
			AgentCodeIn,
			DaysSinceLastVisit
		) 
		SELECT 
			clcor.AgentCodeIn,
			CASE WHEN clcor.CheckOutDT IS NOT NULL THEN DATEDIFF(DAY, clcor.CheckOutDT, @sNow)  ELSE 0 END 
		FROM ctelastCheckOutRec clcor
		-- the CASE above handles last records that are not checked Out in the current state
	
	-------------------------------------------------------------------------------------------------------------------------------------------------------------
	CREATE TABLE #sTempAgentLabelList (
		AgentCodeIn			VARCHAR(14),
		LabelCode			VARCHAR(100),
		ExtCount			INT
	)

	-- 1. insert from #sAgentFirstTimeIOUInCageLst
	INSERT INTO #sTempAgentLabelList (
		AgentCodeIn,
		LabelCode,
		ExtCount
	)
	SELECT 
	vdsx.AgentCodeIn,
	'FIRSTCHECKINIOU' AS LabelCode,
	0
	FROM @vDataSet_XML vdsx
	INNER JOIN #sAgentFirstTimeIOUInCageLst saftiicl
	ON saftiicl.AgentCodeIn = vdsx.AgentCodeIn
	
	-- 2. insert into from #sAgentPitCountLst
	INSERT INTO #sTempAgentLabelList (
		AgentCodeIn,
		LabelCode,
		ExtCount
	)
	SELECT 
	vdsx.AgentCodeIn,
	'FIRSTCHECKININPIT' AS LabelCode,
	0
	FROM @vDataSet_XML vdsx
	INNER JOIN #sAgentPitCountLst sapcl
	ON sapcl.AgentCodeIn = vdsx.AgentCodeIn
	LEFT JOIN 
	#sTempAgentLabelList stall
	ON stall.AgentCodeIn = vdsx.AgentCodeIn 
	WHERE 
	stall.AgentCodeIn IS NULL

	-- 3. insert from #sAgentTotalPitCountLst
	INSERT INTO #sTempAgentLabelList
	(
	    AgentCodeIn,
	    LabelCode,
	    ExtCount
	)
	SELECT 
	vdsx.AgentCodeIn,
	'FIRSTCHECKIN' AS LabelCode,
	0
	FROM @vDataSet_XML vdsx
	INNER JOIN 
	#sAgentTotalPitCountLst satpcl
	ON satpcl.AgentCodeIn = vdsx.AgentCodeIn
	LEFT JOIN 
	#sTempAgentLabelList stall
	ON stall.AgentCodeIn = vdsx.AgentCodeIn 
	WHERE 
	stall.AgentCodeIn IS NULL

	-- 4.  insert from ##sAgentDaysSinceLastVisitLst

	INSERT INTO #sTempAgentLabelList
	(
	    AgentCodeIn,
	    LabelCode,
	    ExtCount
	)
	SELECT 
	vdsx.AgentCodeIn,
	'NOCHECKINOVERMONTH' AS LabelCode,
	sadslvl.DaysSinceLastVisit AS ExtCount
	FROM @vDataSet_XML vdsx
	INNER JOIN #sAgentDaysSinceLastVisitLst sadslvl
	ON sadslvl.AgentCodeIn = vdsx.AgentCodeIn
	WHERE 
	sadslvl.DaysSinceLastVisit >= 30
	-----------------------------------------------------------------------------------------------------------------------------------------------------------


	INSERT INTO #sDataLabelList
	(
	    AgentCodeIn,
		LabelCode,
	    LabelName,
	    TagColor,
	    FontColor
	)
	SELECT 
	stall.AgentCodeIn,
	stall.LabelCode,
	CASE WHEN stall.LabelCode = 'NOCHECKINOVERMONTH' THEN 
		CAST(stall.ExtCount AS NVARCHAR(50)) + al.LabelTitle  
		ELSE al.LabelTitle END
		AS LabelName,
	al.BackgroundColor AS TagColor,
	al.FontColor AS FontColor
	FROM #sTempAgentLabelList stall
	INNER JOIN dbo.AgentLabel al 
	ON al.LabelCode = stall.LabelCode
		AND al.RecStatus = 'A'

	SELECT sdl.AgentCodeIn,
          sdl.LabelCode,
          sdl.LabelName,
          sdl.TagColor,
          sdl.FontColor 
	FROM #sDataLabelList sdl
	WHERE LabelName <> ''


	IF OBJECT_ID('tempdb..#sPitTranList_Label') IS NOT NULL 
		DROP TABLE #sPitTranList_Label

	IF OBJECT_ID('tempdb..#sAgentLabel') IS NOT NULL 
		DROP TABLE #sAgentLabel

	IF OBJECT_ID('tempdb..#sTmpDataList') IS NOT NULL 
		DROP TABLE #sTmpDataList

	IF OBJECT_ID('tempdb..#sDataLabelList') IS NOT NULL 
		DROP TABLE #sDataLabelList

	IF OBJECT_ID('tempdb..#sAgentPitCountLst') IS NOT NULL 
		DROP TABLE #sAgentPitCountLst

	IF OBJECT_ID('tempdb..#sAgentTotalPitCountLst') IS NOT NULL 
		DROP TABLE #sAgentTotalPitCountLst	

	IF OBJECT_ID('tempdb..#sAgentFirstTimeIOUInCageLst') IS NOT NULL 
		DROP TABLE #sAgentFirstTimeIOUInCageLst	


	IF OBJECT_ID('tempdb..#sAgentDaysSinceLastVisitLst') IS NOT NULL 
		DROP TABLE #sAgentDaysSinceLastVisitLst		

	IF OBJECT_ID('tempdb..#sTempAgentLabelList') IS NOT NULL 
		DROP TABLE #sTempAgentLabelList	
		








END


GO
