SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPitTranLabelList] (
	/*
	版面：MARY agent label 身份級別

	EXEC [spq].[GetPitTranLabelList] 10, '1000000001', '', ''


	*/
	@pCompNo			INT = 0,
	@pCageCodeIn		VARCHAR(14) = '',
	@pPitDate			DATE,
	@pLineGrp			nvarchar(10)
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE
	--@pCompNo			INT = 10,
	--@pCageCodeIn		VARCHAR(14) = '1000000001',
	--@pPitDate			DATE = '',
	--@pLineGrp			nvarchar(10) = ''
	DECLARE
	@sCompNo			INT = @pCompNo,
	@sCageCodeIn		VARCHAR(14) = @pCageCodeIn,
	@sPitDate			DATE = @pPitDate,
	@sLineGrp			nvarchar(10) = @pLineGrp,
	@sAgentJson			NVARCHAR(MAX)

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

	CREATE TABLE #sAgentLabelSnapshotRtnList (	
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
	SELECT DISTINCT
		sarl.wAgentCodeIn,
		0 AS TableRID
	FROM cteRollTran sarl
	LEFT JOIN @sPitTranList sptl
		ON sptl.AgentCodeIn = sarl.wAgentCodeIn
		AND sptl.RollTranNo = sarl.wTranNo
	WHERE 
		sptl.PitTranRID IS NULL

	SET @sAgentJson = (
					SELECT DISTINCT 
						AgentCodeIn AS AgentCodeIn						
					FROM #sDataList
					FOR JSON AUTO, INCLUDE_NULL_VALUES
					);
					
	INSERT INTO #sAgentLabelSnapshotRtnList
	(
	    AgentCodeIn,
	    LabelCode,
	    LabelTitle,
	    BackgroundColor,
	    FontColor,
	    DeptCode,
	    LineGrp,
	    LabelType,
		Lang
	)

		EXEC spq.GetAgentLabelSnapshotList @pJson = @sAgentJson,     -- nvarchar(max)
									        @pLabelType = 'PIT', -- varchar(50)
									        @pDeptCode = '',  -- varchar(30)
									        @pLineGrp = N'',  -- nvarchar(10)
									        @pLang = '',       -- varchar(5)
											@pCompNo = @sCompNo


	-- OP# 44543 場面系統新增現金客標籤
	INSERT INTO #sAgentLabelSnapshotRtnList
	(
	    AgentCodeIn,
	    LabelCode,
	    LabelTitle,
	    BackgroundColor,
	    FontColor,
	    DeptCode,
	    LineGrp,
	    LabelType,
		Lang
	)
	EXEC spq.GetCashCustLabelList @pJson = @sAgentJson -- nvarchar(max)
					   
	SELECT DISTINCT
		salsrl.AgentCodeIn,
		salsrl.LabelCode,
		salsrl.LabelTitle AS LabelName,
		salsrl.BackgroundColor AS TagColor,
		salsrl.FontColor 
	FROM #sAgentLabelSnapshotRtnList AS salsrl




	IF OBJECT_ID('tempdb..#sDataList') IS NOT NULL 
		DROP TABLE #sDataList
	IF OBJECT_ID('tempdb..#sGetAgentLabel') IS NOT NULL 
		DROP TABLE #sGetAgentLabel
	IF OBJECT_ID('tempdb..#sGetPitAgentLabel') IS NOT NULL 
		DROP TABLE #sGetPitAgentLabel
	IF OBJECT_ID('tempdb..#sAgentLabelSnapshotRtnList') IS NOT NULL 
		DROP TABLE #sAgentLabelSnapshotRtnList

END
GO
