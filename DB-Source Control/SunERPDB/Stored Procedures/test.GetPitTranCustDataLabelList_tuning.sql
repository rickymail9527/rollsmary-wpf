SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetPitTranCustDataLabelList_tuning] (
	/*
	版面：iPad場面平面圖客人List

	EXEC [spq].[GetPitTranCustDataLabelList] 10, '1000000001', 0, 'N'


	*/
	@pCompNo			INT = 0,
	@pCageCodeIn		VARCHAR(14) = '',
	@pFollowBy			BIGINT = 0,
	@pIsShiftCut		CHAR(1) = 'N'		-- 'Y' - 圍數用, 'N' - 平時用
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sCompNo			INT = @pCompNo,
	@sCageCodeIn		VARCHAR(14) = @pCageCodeIn,
	@sFollowBy			BIGINT = @pFollowBy,
	@sIsShiftCut		CHAR(1) = @pIsShiftCut		-- 'Y' - 圍數用, 'N' - 平時用

	/*
	DECLARE @sResult TABLE (
		AgentCodeIn			VARCHAR(14),
		LabelCode			VARCHAR(20),
		LabelName			NVARCHAR(50),
		TagColor			VARCHAR(15),
		FontColor			VARCHAR(15),
	)
	--*/

	DECLARE 
		@sXML				XML = N'',
		@sPitAgentLabelXML	XML = N'',
		@sShiftStartTime	DATETIME2(7)
	
	CREATE TABLE #sDataList (	
		AgentCodeIn			VARCHAR(14),		
		TableRID			BIGINT		
	)

	--CREATE TABLE #sAgentRollLst (
	--	AgentCodeIn			VARCHAR(14),
	--	RollTranNo			VARCHAR(14),
	--	RollTranStatus		CHAR(1)
	--)
	--CREATE CLUSTERED INDEX idx_sAgentRollLst ON #sAgentRollLst(AgentCodeIn)

	DECLARE @sPitTranList TABLE (
		PitTranRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		RollTranNo			VARCHAR(14),
		TableRID			BIGINT,
		PitStatus			CHAR(1)
	)


	DECLARE @sFollowList TABLE (
		TableRID		BIGINT
	)

	-- new temp tables
	CREATE TABLE #sGetAgentLabel(
		AgentCodeIn			VARCHAR(14),
		LabelCode			VARCHAR(20),
		LabelName			NVARCHAR(50),
		TagColor			VARCHAR(15),
		FontColor			VARCHAR(15)
	)

	CREATE TABLE #sGetPitAgentLabel(
		AgentCodeIn			VARCHAR(14),
		LabelCode			VARCHAR(20),
		LabelName			NVARCHAR(50),
		TagColor			VARCHAR(15),
		FontColor			VARCHAR(15)
	)

	-- added on 22/05/2019
	-- this temp table stores all agentcodeins with NEWAGENT Label that are retrieved from spq.GetAgentLabel
	--CREATE TABLE #sNewAgentFilterList (	
	--	AgentCodeIn			VARCHAR(14)
	--)

	DECLARE @ldtShiftCurrEndDT DATETIME2(7) = [dbo].[fnShiftCurrEndDT]()

	SELECT 
		@sShiftStartTime = ps.StartDT 
	FROM dbo.PitShift ps
	WHERE 
		ps.CompNo = @sCompNo
		AND ps.CageCodeIn = @sCageCodeIn
		AND ps.EndDT = @ldtShiftCurrEndDT
	



	-- 拎PitTran Data
	INSERT INTO @sPitTranList
	(
	    PitTranRID,
	    AgentCodeIn,
	    RollTranNo,
		TableRID,
		PitStatus
	)
	SELECT 
		pts.PitTranRID,
		pt.AgentCodeIn,	
		pt.RollTranNo,
		pts.TableRID,
		pt.RecStatus AS PitStatus
	FROM dbo.PitTran pt
	INNER JOIN dbo.PitTranSeat pts
		ON pts.PitTranRID = pt.RowID
		AND pts.RecStatus IN ('A', 'P')
	WHERE 
		(
			pt.RecStatus = 'A'
			OR (pt.RecStatus = 'T' AND pt.CheckOutDT >= @sShiftStartTime))
		AND pt.CompNo = @sCompNo
		AND pt.CageCodeIn = @sCageCodeIn


	;WITH cteCustFollowList AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY pttf.TableRID ORDER BY pttf.CrtTimestamp DESC) AS RowNum,
			pttf.CrtTimestamp,
			pttf.TableRID,
			pttf.RecStatus
		FROM dbo.PitTranTableFollow pttf
		WHERE 
			pttf.CompNo = @sCompNo
			AND pttf.CageCodeIn = @sCageCodeIn
			AND pttf.FollowBy = @sFollowBy		
		GROUP BY 
				pttf.CrtTimestamp,
				pttf.TableRID,
				pttf.RecStatus
	)
	INSERT INTO @sFollowList
	(
	    TableRID
	)
	SELECT 
		ccf.TableRID
	FROM cteCustFollowList ccf
	WHERE 
		ccf.RowNum = 1
		AND ccf.RecStatus = 'A'
	
	-- 在場客人
	INSERT INTO #sDataList
	(
	    AgentCodeIn,		
		TableRID
	)
	SELECT 
        sptl.AgentCodeIn,
		sptl.TableRID
	FROM @sPitTranList sptl	


	IF (@sIsShiftCut = 'N') BEGIN
		-- 轉碼卡入場客人
		--INSERT INTO #sAgentRollLst
		--(
		--	AgentCodeIn,
		--	RollTranNo,
		--	RollTranStatus
		--)
		--SELECT 
		--	DISTINCT
		--	ert.wAgentCodeIn,
		--	ert.wTranNo,
		--	ert.wStatus
		--FROM RollsMary.dbo.eRollTran ert
		--WHERE 
		--	--(ISNULL(ert.wStatus_SMS, '') = ''
		--	--OR ISNULL(ert.wStatus_Place, '') = '')
		--	--AND 
		--	ert.wCompNo = @sCompNo
		--	AND (@sCageCodeIn = '' OR ert.wCageCodeIn = @sCageCodeIn)

		INSERT INTO #sDataList
		(		
			AgentCodeIn,
			TableRID
		)
		SELECT 
			sarl.wAgentCodeIn,
			0 AS TableRID
		FROM (
			SELECT 
				DISTINCT
				ert.wAgentCodeIn,
				ert.wTranNo,
				ert.wStatus
			FROM RollsMary.dbo.eRollTran ert
			WHERE 
				(ISNULL(ert.wStatus_SMS, '') = ''
				OR ISNULL(ert.wStatus_Place, '') = '')
				AND ert.wCompNo = @sCompNo
				AND (@sCageCodeIn = '' OR ert.wCageCodeIn = @sCageCodeIn)
			)	sarl
		LEFT JOIN @sPitTranList sptl
			ON sptl.AgentCodeIn = sarl.wAgentCodeIn
			AND sptl.RollTranNo = sarl.wTranNo
		WHERE 
			sptl.PitTranRID IS NULL
			AND sarl.wStatus = 'O'

	END
	
	SET @sXML = (
		SELECT 
			DISTINCT sr.AgentCodeIn	 
		FROM #sDataList sr
		LEFT JOIN @sFollowList sfl
			ON sfl.TableRID = sr.TableRID
		WHERE
			(@sIsShiftCut = 'N' OR 
			(@sIsShiftCut = 'Y' AND sfl.TableRID IS NOT NULL))
		 for xml raw('Record'),root('DataSet'))  

		 
	INSERT INTO #sGetAgentLabel
	(
	    AgentCodeIn,
	    LabelCode,
	    LabelName,
	    TagColor,
	    FontColor
	)
	EXEC spq.GetAgentLabel @pXML = @sXML -- xml

	
	-- get a list of agents that doesn't not have NEWAGENT label in spq.GetAgentLabel
	-- #sNewAgentFilterList
	-- temp table for filtering out NEWAGENT
	--INSERT INTO #sNewAgentFilterList
	--(
	--    AgentCodeIn
	--)
	--SELECT
	--	AgentCodeIn
	--FROM #sGetAgentLabel sgal
	--WHERE sgal.LabelCode = 'NEWAGENT'

	-- prepare xml for spq.GetPitAgentLabel
	SET @sPitAgentLabelXML = (
		SELECT 
			DISTINCT sr.AgentCodeIn	 
		FROM #sDataList sr
		LEFT JOIN @sFollowList sfl
			ON sfl.TableRID = sr.TableRID
		LEFT JOIN #sGetAgentLabel snafl
		ON snafl.AgentCodeIn = sr.AgentCodeIn AND snafl.LabelCode = 'NEWAGENT'
		WHERE
			(@sIsShiftCut = 'N' OR 
			(@sIsShiftCut = 'Y' AND sfl.TableRID IS NOT NULL))
			AND snafl.AgentCodeIn IS NULL -- this means only agents with no NEWAGENT label is selected
		for xml raw('Record'),root('DataSet'))  
		

	INSERT INTO #sGetPitAgentLabel
	(
	    AgentCodeIn,
	    LabelCode,
	    LabelName,
	    TagColor,
	    FontColor
	)
	EXEC test.GetPitAgentLabel_tuning @pXML = @sPitAgentLabelXML , @pCompNo = @sCompNo , @pCageCodeIn = @sCageCodeIn

	---- delete some unwanted agent labels if GetAgentLabel has NewAgent label
	--DELETE #sGetPitAgentLabel
	--FROM  #sGetPitAgentLabel sgpal
	--INNER JOIN #sGetAgentLabel sgal
	--ON 
	--sgpal.AgentCodeIn = sgal.AgentCodeIn 
	--WHERE 
	--sgal.LabelCode = 'NEWAGENT' 
	--AND 
	--(sgpal.LabelCode = 'FIRSTCHECKINIOU' OR sgpal.LabelCode = 'FIRSTCHECKININPIT' OR sgpal.LabelCode = 'FIRSTCHECKIN' )


	SELECT
		AgentCodeIn,
		LabelCode,
		LabelName,
		TagColor,
		FontColor 
	FROM
	#sGetPitAgentLabel
	UNION ALL
	SELECT
		AgentCodeIn,
		LabelCode,
		LabelName,
		TagColor,
		FontColor 
	FROM
	#sGetAgentLabel



	--IF OBJECT_ID('tempdb..#sAgentRollLst') IS NOT NULL 
	--	DROP TABLE #sAgentRollLst

	--IF OBJECT_ID('tempdb..#sPitTranList') IS NOT NULL 
	--	DROP TABLE #sPitTranList

	IF OBJECT_ID('tempdb..#sDataList') IS NOT NULL 
		DROP TABLE #sDataList

	--IF OBJECT_ID('tempdb..#sFollowList') IS NOT NULL 
	--	DROP TABLE #sFollowList

	--IF OBJECT_ID('tempdb..#sNewAgentFilterList') IS NOT NULL 
	--	DROP TABLE #sNewAgentFilterList

	IF OBJECT_ID('tempdb..#sGetAgentLabel') IS NOT NULL 
		DROP TABLE #sGetAgentLabel
	IF OBJECT_ID('tempdb..#sGetPitAgentLabel') IS NOT NULL 
		DROP TABLE #sGetPitAgentLabel

END



GO
