SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetAgentLabel_PITTRAN] 
	/*
		
		LABEL List--
			Select * from LabelSet where SPName = 'SetAgentLabel_PITTRAN'

		
			批額本廳：FIRSTCHECKINIOU
			集團：	 FIRSTCHECKIN
			XX天沒進場: NOCHECKINOVERMONTH	
			生日:    BIRTHDAY	

		
		OP:28589 場面v3] 新增5類客人標籤
		新開戶 > 批額本廳 > 集團   這四個標籤是群組 只會同時顯示一個

		Trigger table--
			PitTran 

		exec [util].[SetAgentLabel_PITTRAN] '', 'N', 0 ,''

		
	*/

	@pAgentCodeIn	VARCHAR(14) = '',
	@pIsUpdate		CHAR(1) = 'N',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) = '' OUTPUT
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	--DECLARE
	
	--@pAgentCodeIn	VARCHAR(14) = '',
	--@pIsUpdate		CHAR(1) = 'N',
	--@pErrCode		INT = 0 ,
 --   @pErrMsg		NVARCHAR(200) = '' 

	DECLARE
		@sAgentCodeIn		VARCHAR(14),
		@sBeginTranCount	INT = 0,
		@sJson				NVARCHAR(MAX),
		@sBaseJson			NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}';

	DECLARE @sNow DATE  = dbo.fnUTC8Now()

	SET @sAgentCodeIn = @pAgentCodeIn

	CREATE TABLE #sPitTranList (
		RowID				BIGINT,
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		AgentCodeIn			VARCHAR(14),
		RollTranNo			VARCHAR(14),
		CheckInDT			DATETIME2(7),
		CheckOutDT			DATETIME2(7),
		RecStatus           CHAR(1)
	)	


	CREATE TABLE #sAgentLabel (
		AgentCodeIn				VARCHAR(14),
		AgentCheckInCode		VARCHAR(20), -- old: IsNewAgentCode -> new: AgentCheckInCode 
		-- new col: DaysSinceLastVisit (added on 08/05/2019)
		DaysSinceLastVisitCode VARCHAR(20),
		DaysSinceLastVisit				INT	
	)

	-- temp table for storing day difference from last checkOutDT for (30 天或以上沒有進場)
	CREATE TABLE #sAgentDaysSinceLastVisitLst (
		AgentCodeIn			VARCHAR(14),
		DaysSinceLastVisit	INT
	)
	----------------------------------------------------------------------
	CREATE TABLE #LabelList (
		AgentCodeIn		VARCHAR(14),
		LabelCode		VARCHAR(30),
		LabelCount		INT,
		RecordState		VARCHAR(1)
	)

	CREATE TABLE #CurrLabelList (
		AgentCodeIn		VARCHAR(14),
		LabelCode		VARCHAR(30),
		LabelCount		INT
	)

	CREATE TABLE #ShowLabel (
		LabelCode		VARCHAR(30),
		RecType			VARCHAR(20)
	)

	-- Get相關Label
	INSERT INTO #ShowLabel
	(
	    LabelCode,
		RecType
	)
	SELECT ls.LabelCode, ls.RecType FROM dbo.LabelSet ls
	WHERE ls.SPName = 'SetAgentLabel_PITTRAN'
	BEGIN


	INSERT INTO #sPitTranList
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
	WHERE 
	(AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
	AND pt.RecStatus <> 'D'



	-- 新開戶(埸面新開戶) --OP#36569 新開戶標籤更改為 只保留1日, 只會影響 場面V3的標籤, 不要更改查數易內的 "新開戶"標籤, updated by 2020/09/07

		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount
		)
		SELECT DISTINCT
			ma.wAgentCodeIn,
			'NEWAGENT_PIT',
			-1
		FROM RollsMary.dbo.mAgent ma
		WHERE 
		(ma.wAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
		AND ma.wType IN ('AGENT', 'STORE')
		AND ma.wStatus IN ('A', 'I')
		AND (ma.wAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
		AND DATEDIFF(DAY,ma.wCreateDate, dbo.fnUTC8Now()) = 0
		

	-- 批額本廳
	-- use cte temp table to find the PitTran Records with count 1 or 0

	;WITH cteFirstTimeCheckIn AS (
		SELECT   
			sptl.AgentCodeIn,
			ISNULL(SUM(CASE WHEN sptl.AgentCodeIn IS NOT NULL THEN 1 ELSE 0 END),0) AS WorkCount,
			sptl.CompNo
		FROM #sPitTranList sptl
		GROUP BY sptl.AgentCodeIn, sptl.CompNo
		HAVING ISNULL(SUM(CASE WHEN sptl.AgentCodeIn IS NOT NULL THEN 1 ELSE 0 END),0)  <= 1 
	)
	, cteFirstTimeCheckInWithRollTranNo AS(
		-- the inner join pitTran again to get RollTranNo
		SELECT 
			cftci.AgentCodeIn,
			sptl.RollTranNo,
			cftci.CompNo
		FROM 
		cteFirstTimeCheckIn cftci 
		INNER JOIN #sPitTranList sptl
		ON sptl.AgentCodeIn = cftci.AgentCodeIn
		
	)
	-- use new table's RollTranNo to Find match in dbo.eRollTranDtlIOU DISDINCT match is enough
	INSERT INTO #CurrLabelList
	(
		AgentCodeIn,
		LabelCode,
		LabelCount
	)
	SELECT DISTINCT 
	cftciwrtn.AgentCodeIn,
	'FIRSTCHECKINIOU_' + CAST(cftciwrtn.CompNo AS VARCHAR(3)),
	-1
	FROM cteFirstTimeCheckInWithRollTranNo cftciwrtn 
	INNER JOIN RollsMary.dbo.eRollTranDtlRatio AS ertdr 
	ON CAST(cftciwrtn.RollTranNo AS BIGINT) = ertdr.wReferRID 
	LEFT JOIN #CurrLabelList AS cll
	ON cll.AgentCodeIn = cftciwrtn.AgentCodeIn
	WHERE ertdr.wRollRatio > 0 AND ertdr.wRollTypeCode = 'C'
	AND cll.AgentCodeIn IS NULL




	--INSERT INTO #CurrLabelList
	--(
	--	AgentCodeIn,
	--	LabelCode,
	--	LabelCount
	--)
	--SELECT
	--sptl.AgentCodeIn,
	--'FIRSTCHECKININPIT',
	---1
	--FROM #sPitTranList sptl
	--GROUP BY sptl.AgentCodeIn
	--HAVING COUNT(*) = 1  -- added on 15/05/2019




	-- for 集團 - 首次在集團任何館開工 count
	INSERT INTO #CurrLabelList
	(
		AgentCodeIn,
		LabelCode,
		LabelCount
	)
	SELECT 
	sptl.AgentCodeIn,
	'FIRSTCHECKIN',
	-1
	FROM #sPitTranList sptl
	LEFT JOIN #CurrLabelList AS cll
	ON cll.AgentCodeIn = sptl.AgentCodeIn 
	WHERE cll.AgentCodeIn IS NULL
	GROUP BY sptl.AgentCodeIn
	HAVING COUNT(*) = 1  -- added on 15/05/2019


	caseOtherLabelChecking: 
	--XX天沒進場: NOCHECKINOVERMONTH	
	--生日:    BIRTHDAY	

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
		sptl.AgentCodeIn,
		sptl.RollTranNo,
		sptl.CheckInDT,
		sptl.CheckOutDT,
		sptl.RecStatus
		FROM #sPitTranList sptl
		WHERE sptl.RecStatus = 'T' -- 只拎離左場既RECORDS
		--WHERE pt.CompNo = @sCompNo AND pt.CageCodeIn = @sCageCodeIn -- removed on 27/08/2019 for new logic: 按集團入場數計算
	), 
	cteStillInPitAgent AS ( -- TEMP TABLE儲低仲在場既人
		SELECT DISTINCT
		sptl.AgentCodeIn,
		sptl.RollTranNo -- for cteSplitCust
		FROM #sPitTranList sptl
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
			FROM RollsMary.dbo.eRollTran ert
			INNER JOIN RollsMary.dbo.eRollTranDtl ertd
				ON ertd.wTranNo = ert.wTranNo
			LEFT JOIN cteSuspendList sl 
				ON ert.RowID = sl.RollTranNo
			LEFT JOIN dbo.pittran pt 
				ON ertd.wAgentCodeIn = pt.AgentCodeIn
				AND ertd.wTranNo = pt.RollTranNo
				AND ertd.wSection = pt.RollTranSection
			WHERE 
			(AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
			AND	(ISNULL(ert.wStatus_SMS, '') = ''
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
		LEFT JOIN #sPitTranList sptl
			ON sptl.AgentCodeIn = sarl.AgentCodeIn
			AND sptl.RollTranNo = sarl.RollTranNo
		WHERE 
			sptl.RowID IS NULL
	),
	cteSplitCust AS(
		SELECT 
		sptl.RollTranNo,
		SUM(CASE WHEN sptl.RecStatus = 'T' THEN 1 ELSE 0 END) AS LeaveCount -- 是但1條分客離左場 => + count
		FROM #sPitTranList sptl INNER JOIN cteStillInPitAgent csipa 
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
		LEFT JOIN #sPitTranList AS sptl 
		ON sptl.AgentCodeIn = cmcid.AgentCodeIn AND sptl.RecStatus = 'T'
		WHERE 
		cmcid.RowNum = 1
		AND
		(
		csipsc.AgentCodeIn IS NOT NULL -- 只拎而家仲在場的AGENT而又有MAX CheckOutDT, 又冇是但1條分客離左場 
		OR 
		sptl.AgentCodeIn IS NOT NULL --已離埸客人
		OR 
		crtc.AgentCodeIn IS NOT NULL
		) -- 開左轉碼卡但未入場客人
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

	
	INSERT INTO #CurrLabelList
	(
	    AgentCodeIn,
	    LabelCode,
		LabelCount
	)
	SELECT DISTINCT
	sadslvl.AgentCodeIn,
	'NOCHECKINOVERMONTH' AS LabelCode,
	sadslvl.DaysSinceLastVisit 
	FROM #sAgentDaysSinceLastVisitLst sadslvl
	where
	sadslvl.DaysSinceLastVisit >= 30

	----Birthday
	INSERT INTO #CurrLabelList
	(
		AgentCodeIn,
		LabelCode,
		LabelCount
	)
	SELECT DISTINCT
	sptl.AgentCodeIn,
	'BIRTHDAY',
	-1
	FROM #sPitTranList sptl
	INNER JOIN RollsMary.dbo.mAgent ma
	ON sptl.AgentCodeIn = ma.wAgentCodeIn
	WHERE 
	CASE WHEN ma.wBirthDate IS NULL THEN '' ELSE RIGHT('00' + CAST(MONTH(ma.wBirthDate) AS VARCHAR(2)), 2) + RIGHT('00' + CAST(DAY(ma.wBirthDate) AS VARCHAR(2)), 2) END = 
	RIGHT('00' + CAST(MONTH(@sNow) AS VARCHAR(2)), 2) + RIGHT('00' + CAST(DAY(@sNow) AS VARCHAR(2)), 2)

	

	-- 新增Label
	INSERT INTO #LabelList
	(
		AgentCodeIn,
		LabelCode,
		LabelCount,
		RecordState
	)
	SELECT 
		cll.AgentCodeIn,
        cll.LabelCode,
		cll.LabelCount,
		'I' 
	FROM #ShowLabel sl
	INNER JOIN #CurrLabelList cll
		ON (cll.LabelCode = sl.LabelCode OR (sl.LabelCode = 'FIRSTCHECKINIOU' AND  SUBSTRING (cll.LabelCode,0,CHARINDEX('_',cll.LabelCode)) = sl.LabelCode))
	LEFT JOIN dbo.AgentLabelSnapshot als
		ON als.LabelCode = cll.LabelCode
		AND als.AgentCodeIn = cll.AgentCodeIn
	WHERE 
		sl.RecType = 'PIT'
		AND als.AgentCodeIn IS NULL

	
	-- Del舊Label
	INSERT INTO #LabelList
	(
		AgentCodeIn,
		LabelCode,
		LabelCount,
		RecordState
	)
	SELECT 
		als.AgentCodeIn,
        als.LabelCode,
		als.LabelCount,
		'D' 
	FROM #ShowLabel sl
	INNER JOIN dbo.AgentLabelSnapshot als
		ON als.LabelCode = sl.LabelCode
	LEFT JOIN #CurrLabelList cll
		ON cll.LabelCode = als.LabelCode 
		AND cll.AgentCodeIn = als.AgentCodeIn
	WHERE 
		sl.RecType = 'PIT'
		AND (als.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
		AND cll.AgentCodeIn IS NULL
	END


	
	IF @pIsUpdate = 'N'
	BEGIN
		SELECT DISTINCT * FROM #LabelList 
		ORDER BY LabelCode, AgentCodeIn
	END
	ELSE IF (SELECT COUNT(ll.AgentCodeIn) FROM #LabelList ll) > 0
	BEGIN
		BEGIN TRY
			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END

			SELECT @sJson = (SELECT DISTINCT * FROM #LabelList FOR JSON AUTO)

			EXEC spa.SetAgentLabelSnapshot 
				@pJson = @sJson,      
                @pBaseJson = @sBaseJson,                 -- nvarchar(max)
                @pMainCompNo = 10,             -- int
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN            
                COMMIT;
			END

		END TRY
    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  10, 10, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
		END CATCH;
	END

	IF object_id('tempdb..#LabelList') IS NOT NULL
		DROP TABLE #LabelList

	IF object_id('tempdb..#CurrLabelList') IS NOT NULL
		DROP TABLE #CurrLabelList

	IF object_id('tempdb..#ShowLabel') IS NOT NULL
		DROP TABLE #ShowLabel

	IF OBJECT_ID('tempdb..#sPitTranList') IS NOT NULL 
		DROP TABLE #sPitTranList

	IF OBJECT_ID('tempdb..#sAgentLabel') IS NOT NULL 
		DROP TABLE #sAgentLabel

	IF OBJECT_ID('tempdb..#sAgentDaysSinceLastVisitLst') IS NOT NULL 
		DROP TABLE #sAgentDaysSinceLastVisitLst		


	



END

GO
