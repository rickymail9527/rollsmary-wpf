SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetPitTranLabelList] (
	/*
	版面：MARY agent label 身份級別

	EXEC [test].[GetPitTranLabelList] 80, '8000000001', '', ''


	*/
	@pCompNo			INT = 0,
	@pCageCodeIn		VARCHAR(14) = '',
	@pPitDate			DATE,
	@pLineGrp			nvarchar(10)
)
AS
BEGIN
	SET NOCOUNT ON;


	DECLARE
	@sCompNo			INT = @pCompNo,
	@sCageCodeIn		VARCHAR(14) = @pCageCodeIn,
	@sPitDate			DATE = @pPitDate,
	@sLineGrp			nvarchar(10) = @pLineGrp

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
		@sShiftStartTime	DATETIME2(7),
		@sShiftEndTime			DATETIME2(7),
		@sCurShiftEndDT			DATETIME2(7)
	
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


	SELECT @sCurShiftEndDT = dbo.fnShiftCurrEndDT()  
	--如果冇入@pPitDate, 拎現更
	IF @sPitDate = ''
	BEGIN
		SELECT 
			@sPitDate = PitDate
		FROM dbo.PitShift ps
		WHERE 
			ps.CompNo = @sCompNo
			AND ps.CageCodeIn = @sCageCodeIn
			AND ((ps.EndDT = @sCurShiftEndDT)
			OR (ps.PitDate = @sPitDate AND @sPitDate <> ''))
	END

		SELECT 		
		@sShiftStartTime = ps.StartDT,
		@sShiftEndTime = ps.EndDT
	FROM dbo.PitShift ps
	WHERE 
		ps.CompNo = @sCompNo
		AND ps.CageCodeIn = @sCageCodeIn
		AND ps.PitDate = @sPitDate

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
	INNER JOIN RollsMary.dbo.mAgent ma ON pt.AgentCodeIn = ma.wAgentCodeIn 
	WHERE 
		(@sLineGrp = '' OR @sLineGrp = ma.wLineGrp OR @sLineGrp = ma.wViewGrp)
		AND pt.CompNo = @sCompNo
		AND pt.CageCodeIn = @sCageCodeIn
				AND (
			pt.RecStatus = 'A' 
			AND (
				pt.CheckInDT <= @sShiftEndTime -- 個更完結前入場
				OR pt.IsNextShiftCheckIn = 'Y' AND pt.PitDate = @sPitDate)
			OR (pt.RecStatus = 'T' AND 
				((pt.CheckOutDT >= @sShiftStartTime AND pt.CheckOutDT <= @sShiftEndTime) -- 當日離場
				OR (pt.CheckInDT <= @sShiftStartTime AND pt.CheckOutDT > @sShiftEndTime) -- 已離場 + 當日在場
				OR (pt.CheckInDT >= @sShiftStartTime AND pt.CheckInDT <= @sShiftEndTime) -- 已離場 + 當日入場
				OR (pt.IsNextShiftCheckOut = 'Y' AND pt.CheckOutPitDate = @sPitDate)	-- 已離場 + 跨更離場, added on 27/05/2019
					)
				)
			)

	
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


	;WITH cteRollTran AS (
		SELECT 
			DISTINCT
			ert.wAgentCodeIn,
			ert.wTranNo,
			ert.wStatus
		FROM RollsMary.dbo.eRollTran ert
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = ert.wAgentCodeIn 
		WHERE 
			(@sLineGrp = '' OR @sLineGrp = ma.wLineGrp OR @sLineGrp = ma.wViewGrp)
			AND (ISNULL(ert.wStatus_SMS, '') = ''
			OR ISNULL(ert.wStatus_Place, '') = '')
			AND ert.wCompNo = @sCompNo
			AND (@sCageCodeIn = '' OR ert.wCageCodeIn = @sCageCodeIn)
			AND ert.wStatus = 'O'

		UNION ALL
        
		SELECT 
			DISTINCT
			ert.wAgentCodeIn,
			ert.wTranNo,
			ert.wStatus
		FROM RollsMary.dbo.eRollTran ert
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = ert.wAgentCodeIn 
		WHERE 
			(@sLineGrp = '' OR @sLineGrp = ma.wLineGrp OR @sLineGrp = ma.wViewGrp)
			AND (ISNULL(ert.wStatus_SMS, '') = ''
			OR ISNULL(ert.wStatus_Place, '') = '')
			AND ert.wCompNo = @sCompNo
			AND (@sCageCodeIn = '' OR ert.wCageCodeIn = @sCageCodeIn)
			AND ert.wStatus = 'C'
			AND ert.wOutDateTime >= DATEADD(HOUR, -1, dbo.fnUTC8Now())
	)
	INSERT INTO #sDataList
	(		
		AgentCodeIn,
		TableRID
	)
	SELECT 
		sarl.wAgentCodeIn,
		0 AS TableRID
	FROM cteRollTran sarl
	LEFT JOIN @sPitTranList sptl
		ON sptl.AgentCodeIn = sarl.wAgentCodeIn
		AND sptl.RollTranNo = sarl.wTranNo
	WHERE 
		sptl.PitTranRID IS NULL

	
	SET @sXML = (
		SELECT 
			DISTINCT sr.AgentCodeIn	 
		FROM #sDataList sr
		LEFT JOIN @sFollowList sfl
			ON sfl.TableRID = sr.TableRID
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

	


	-- prepare xml for spq.GetPitAgentLabel
	--SET @sPitAgentLabelXML = (
	--	SELECT 
	--		DISTINCT sr.AgentCodeIn	 
	--	FROM #sDataList sr
	--	LEFT JOIN @sFollowList sfl
	--		ON sfl.TableRID = sr.TableRID
	--	LEFT JOIN #sGetAgentLabel snafl
	--	ON snafl.AgentCodeIn = sr.AgentCodeIn AND snafl.LabelCode = 'NEWAGENT'
	--	--WHERE
	--	--	(@sIsShiftCut = 'N' OR 
	--	--	(@sIsShiftCut = 'Y' AND sfl.TableRID IS NOT NULL))
	--		AND snafl.AgentCodeIn IS NULL -- this means only agents with no NEWAGENT label is selected
	--	for xml raw('Record'),root('DataSet'))  
		

	--INSERT INTO #sGetPitAgentLabel
	--(
	--    AgentCodeIn,
	--    LabelCode,
	--    LabelName,
	--    TagColor,
	--    FontColor
	--)
	--EXEC spq.GetPitAgentLabel @pXML = @sPitAgentLabelXML , @pCompNo = @sCompNo , @pCageCodeIn = @sCageCodeIn




	--SELECT
	--	AgentCodeIn,
	--	LabelCode,
	--	LabelName,
	--	TagColor,
	--	FontColor 
	--FROM
	--#sGetPitAgentLabel
	--UNION ALL
	SELECT
		AgentCodeIn,
		LabelCode,
		LabelName,
		TagColor,
		FontColor 
	FROM
	#sGetAgentLabel



	IF OBJECT_ID('tempdb..#sDataList') IS NOT NULL 
		DROP TABLE #sDataList

	IF OBJECT_ID('tempdb..#sGetAgentLabel') IS NOT NULL 
		DROP TABLE #sGetAgentLabel
	IF OBJECT_ID('tempdb..#sGetPitAgentLabel') IS NOT NULL 
		DROP TABLE #sGetPitAgentLabel

END






GO
