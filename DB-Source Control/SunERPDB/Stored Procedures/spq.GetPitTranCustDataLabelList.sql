SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPitTranCustDataLabelList] (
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
	@sIsShiftCut		CHAR(1) = @pIsShiftCut,		-- 'Y' - 圍數用, 'N' - 平時用
	@sAgentJson			NVARCHAR(MAX)

	/*
	DECLARE @sResult TABLE (
		AgentCodeIn			VARCHAR(14),
		LabelCode			VARCHAR(30),
		LabelName			NVARCHAR(100),
		TagColor			VARCHAR(10),
		FontColor			VARCHAR(10),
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

	CREATE TABLE #sPitTranList (
		PitTranRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		RollTranNo			VARCHAR(14),
		TableRID			BIGINT,
		PitStatus			CHAR(1)
	)


	CREATE TABLE #sFollowList (
		TableRID		BIGINT
	)

	-- new temp tables
	--CREATE TABLE #sGetAgentLabel(
	--	AgentCodeIn			VARCHAR(14),
	--	LabelCode			VARCHAR(20),
	--	LabelName			NVARCHAR(50),
	--	TagColor			VARCHAR(15),
	--	FontColor			VARCHAR(15)
	--)

	--CREATE TABLE #sGetPitAgentLabel(
	--	AgentCodeIn			VARCHAR(14),
	--	LabelCode			VARCHAR(20),
	--	LabelName			NVARCHAR(50),
	--	TagColor			VARCHAR(15),
	--	FontColor			VARCHAR(15)
	--)

	-- added on 22/05/2019
	-- this temp table stores all agentcodeins with NEWAGENT Label that are retrieved from spq.GetAgentLabel
	CREATE TABLE #sNewAgentFilterList (	
		AgentCodeIn			VARCHAR(14)
	)



	SELECT 
		@sShiftStartTime = ps.StartDT 
	FROM dbo.PitShift ps
	WHERE 
		ps.CompNo = @sCompNo
		AND ps.CageCodeIn = @sCageCodeIn
		AND ps.EndDT = [dbo].[fnShiftCurrEndDT]()
	



	-- 拎PitTran Data
	INSERT INTO #sPitTranList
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
		pt.RecStatus = 'A'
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
	INSERT INTO #sFollowList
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
	FROM #sPitTranList sptl	


	IF (@sIsShiftCut = 'N') BEGIN
		-- 轉碼卡入場客人
		;WITH cteRollTran AS (
			SELECT 
				DISTINCT
				ert.wAgentCodeIn AS AgentCodeIn,
				ert.wTranNo AS RollTranNo,
				ert.wStatus
			FROM RollsMary.dbo.eRollTran ert			
			WHERE 
				(
					ISNULL(ert.wStatus_SMS, '') = ''
					OR ISNULL(ert.wStatus_Place, '') = '')
				AND ert.wCompNo = @sCompNo
				AND (@sCageCodeIn = '' OR ert.wCageCodeIn = @sCageCodeIn)
				AND ert.wStatus = 'O'

			UNION ALL
        
			SELECT 
				DISTINCT
				ert.wAgentCodeIn AS AgentCodeIn,
				ert.wTranNo AS RollTranNo,
				ert.wStatus
			FROM RollsMary.dbo.eRollTran ert			
			WHERE 
				(
					ISNULL(ert.wStatus_SMS, '') = ''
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
			sarl.AgentCodeIn,
			0 AS TableRID
		FROM cteRollTran sarl
		LEFT JOIN #sPitTranList sptl
			ON sptl.AgentCodeIn = sarl.AgentCodeIn
			AND sptl.RollTranNo = sarl.RollTranNo
		WHERE 
			sptl.PitTranRID IS NULL
	END
	

	SET @sAgentJson = (
					SELECT DISTINCT 
						AgentCodeIn AS AgentCodeIn						
					FROM #sDataList sr
						LEFT JOIN #sFollowList sfl
						ON sfl.TableRID = sr.TableRID
					WHERE
						(@sIsShiftCut = 'N' OR 
						(@sIsShiftCut = 'Y' AND sfl.TableRID IS NOT NULL))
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



	IF OBJECT_ID('tempdb..#sPitTranList') IS NOT NULL 
		DROP TABLE #sPitTranList

	IF OBJECT_ID('tempdb..#sDataList') IS NOT NULL 
		DROP TABLE #sDataList

	IF OBJECT_ID('tempdb..#sFollowList') IS NOT NULL 
		DROP TABLE #sFollowList

	IF OBJECT_ID('tempdb..#sNewAgentFilterList') IS NOT NULL 
		DROP TABLE #sNewAgentFilterList



END



GO
