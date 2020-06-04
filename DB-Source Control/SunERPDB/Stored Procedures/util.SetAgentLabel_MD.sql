SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetAgentLabel_MD] 
	/*
		Gen Agent相關Label 

		LABEL List--
			Select * from LabelSet where SPName = 'SetAgentLabel_MD'

			--MD客戶：MD_CLIENT
			--新開戶未開工：NO_FOLLOW
			--MD復甦x：MD_RECOVER
			--不活躍90日流失x：90DAY_INACTIVE
			--不活躍180日流失x：180DAY_INACTIVE

		Trigger table-- 
			dbo.mAgentMD - 只要睇自己
			mAgentFollow - 只要睇自己
			eRollTran - 第一次轉碼
			mAgentLossRecover - 只要睇自己

		exec  [util].[SetAgentLabel_MD] '', 'N', 0 ,''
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

--	@pAgentCodeIn	VARCHAR(14) = '',
--	@pIsUpdate		CHAR(1) = 'N',
--	@pErrCode		INT = 0 ,
--    @pErrMsg		NVARCHAR(200) = '' 

	DECLARE
		@sAgentCodeIn		VARCHAR(14),
		@sBeginTranCount	INT = 0,
		@sJson				NVARCHAR(MAX),
		@sBaseJson			NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}';

	SET @sAgentCodeIn = @pAgentCodeIn

	CREATE TABLE #LabelList (
		AgentCodeIn		VARCHAR(14),
		LabelCode		VARCHAR(30),
		RecordState		VARCHAR(1),
		LabelCount		INT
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

	CREATE TABLE #sMDAgentList(
	    AgentCodeIn VARCHAR(14),
		UpdDt DATETIME2
	)

	CREATE TABLE #sMDNoFollowList(
	    AgentCodeIn VARCHAR(14)
	)


	CREATE TABLE #sMD_Data (
		AgentCodeIn				VARCHAR(14),
		---- mAgentLossRecover Data -----
		AgentLossRecovery		INT, --  MD復甦x
		NintyDaysLost			INT, --不活躍-90日流x
		HundredEightyDaysLost	INT, --不活躍-180日流失x
		DaysPassAfterLastRoll	INT, --不活躍-90日流x,  --不活躍-180日流失x
		w90DaysLost				INT,
		w180DaysLost			INT,
		wRecovery				INT
	)

	-- Get相關Label

	INSERT INTO #ShowLabel
	(
	    LabelCode,
		RecType
	)
	SELECT ls.LabelCode, ls.RecType FROM dbo.LabelSet ls
	WHERE ls.SPName = 'SetAgentLabel_MD'

	-- Get 相關Agent Data

	-- prepare #sMDAgentList temp table
	--MD客
	;WITH cteInLine AS (
		SELECT
			ma.wAgentCodeIn, 
			CASE WHEN md.wUpdDt > ISNULL(ma.wUpdDt,ma.wCreateDate) THEN md.wUpdDt ELSE ISNULL(ma.wUpdDt,ma.wCreateDate) END AS wUpdDt
		FROM RollsMary.dbo.mAgent ma WITH (NOLOCK)
		INNER JOIN RollsMary.dbo.mAgentMD md WITH (NOLOCK)
			ON ma.wUpLvlAgentCodeIn = md.wAgentCodeIn
			AND md.wStatus = 'A'
		WHERE ma.wType IN ('AGENT', 'STORE')
			AND ma.wStatus = 'A'
			AND md.wType = 'INCLUDE_LINE'
			AND (@sAgentCodeIn = '' OR ma.wAgentCodeIn = @sAgentCodeIn)
	), cteExLine AS (
		SELECT
			ma.wAgentCodeIn
		FROM RollsMary.dbo.mAgent ma WITH (NOLOCK)
		INNER JOIN RollsMary.dbo.mAgentMD md WITH (NOLOCK)
			ON ma.wUpLvlAgentCodeIn = md.wAgentCodeIn
			AND md.wStatus = 'A'
		WHERE ma.wType IN ('AGENT', 'STORE')
			AND ma.wStatus = 'A'
			AND md.wType = 'EXCLUDE_LINE'
			AND (@sAgentCodeIn = '' OR ma.wAgentCodeIn = @sAgentCodeIn)
	), cteLine AS (
		SELECT 
			il.wAgentCodeIn,
			il.wUpdDt 
		FROM cteInLine il
		LEFT JOIN cteExLine el
			ON il.wAgentCodeIn = el.wAgentCodeIn
		WHERE 
			el.wAgentCodeIn IS NULL
	), cteInAgent AS (
		SELECT 
			il.wAgentCodeIn,
			il.wUpdDt 
		FROM cteLine il

		UNION ALL

		SELECT 
			ma.wAgentCodeIn, 
			CASE WHEN md.wUpdDt > ISNULL(ma.wUpdDt,ma.wCreateDate) THEN md.wUpdDt ELSE ISNULL(ma.wUpdDt,ma.wCreateDate) END AS wUpdDt
		FROM RollsMary.dbo.mAgent ma WITH (NOLOCK)
		INNER JOIN RollsMary.dbo.mAgentMD md WITH (NOLOCK)
			ON ma.wAgentCodeIn = md.wAgentCodeIn
			AND md.wStatus = 'A'
		WHERE ma.wType IN ('AGENT', 'STORE')
			AND ma.wStatus = 'A'
			AND md.wType = 'INCLUDE_AGENT'			
	), cteInAgent_Group AS (
		SELECT
			il.wAgentCodeIn,
			MAX(il.wUpdDt) AS wUpdDt
		FROM cteInAgent il
		GROUP BY il.wAgentCodeIn
	), cteExAgent AS (
		SELECT
			ma.wAgentCodeIn
		FROM RollsMary.dbo.mAgent ma WITH (NOLOCK)
		INNER JOIN RollsMary.dbo.mAgentMD md WITH (NOLOCK)
			ON ma.wAgentCodeIn = md.wAgentCodeIn
			AND md.wStatus = 'A'
		WHERE ma.wType IN ('AGENT', 'STORE')
			AND ma.wStatus = 'A'
			AND md.wType = 'EXCLUDE_AGENT'
			AND (@sAgentCodeIn = '' OR ma.wAgentCodeIn = @sAgentCodeIn)
	), cteAgent AS (
		SELECT
			il.wAgentCodeIn,
			il.wUpdDt
		FROM cteInAgent_Group il
		LEFT JOIN cteExAgent el
		ON il.wAgentCodeIn = el.wAgentCodeIn
		WHERE el.wAgentCodeIn IS NULL
	)	
	INSERT INTO #sMDAgentList ( 
		AgentCodeIn,
		UpdDt
	)
	SELECT 
		ca.wAgentCodeIn AS AgentCodeIn,
		ca.wUpdDt AS UpdDt
	FROM cteAgent ca
	WHERE (@sAgentCodeIn = '' OR ca.wAgentCodeIn = @sAgentCodeIn)


	--MD 客NO FOLLOW (新開戶未開工)
	;WITH cteMDFollow AS (
		SELECT
			smal.AgentCodeIn,
			ISNULL(mf.wStatus,'T') AS wStatus
		FROM #sMDAgentList smal 
		LEFT JOIN RollsMary.dbo.mAgentFollow mf WITH (nolock) 
		ON smal.AgentCodeIn = mf.wAgentCodeIn
		AND mf.wYearMth = ''
		AND mf.wStatus = 'A'
	),
	cteRollList AS (
		SELECT DISTINCT
			smal.AgentCodeIn
		FROM #sMDAgentList smal
		INNER JOIN RollsMary.dbo.eRollTran ert WITH (nolock) 
			ON ert.wAgentCodeIn = smal.AgentCodeIn
	)
	INSERT INTO #sMDNoFollowList
	(
	    AgentCodeIn
	)
	SELECT distinct 
		mda.AgentCodeIn AS AgentCodeIn
	FROM #sMDAgentList mda
	LEFT JOIN cteMDFollow mf WITH (nolock) 
		ON mf.AgentCodeIn = mda.AgentCodeIn
	LEFT JOIN cteRollList cr WITH (nolock) 
		ON cr.AgentCodeIn = mda.AgentCodeIn
	WHERE
		mf.AgentCodeIn IS NULL
		AND cr.AgentCodeIn IS NULL


	INSERT INTO #sMD_Data
	(
	    AgentCodeIn,
		-- mAgentLossRecover data
		AgentLossRecovery,
		NintyDaysLost,
		HundredEightyDaysLost,
		DaysPassAfterLastRoll,
		w90DaysLost,
		w180DaysLost,
		wRecovery
	)
	SELECT 
		ma.wAgentCodeIn AS AgentCodeIn,
		malr.wRecovery AS AgentLossRecovery,
		malr.w90DaysLost AS NintyDaysLost,
		malr.w180DaysLost AS HundredEightyDaysLost,
		malr.wDaysPassAfterLastRoll AS DaysPassAfterLastRoll,
		malr.w90DaysLost,
		malr.w180DaysLost,
		malr.wRecovery
	FROM RollsMary.dbo.mAgent ma
	LEFT JOIN RollsMary.dbo.mAgentLossRecover malr ON malr.wAgentCodeIn = ma.wAgentCodeIn
	WHERE 
		ma.wType IN ('AGENT', 'STORE')
		AND ma.wStatus IN ('A', 'I')
		AND (ma.wAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')


	-----------------------------------------------
	-- Get現有Label

	-- MD temp table
	-- MD客戶
	INSERT INTO #CurrLabelList
	(
		AgentCodeIn,
		LabelCode,
		LabelCount
	)
	SELECT 
		mda.AgentCodeIn,
		'MD_CLIENT',
		-1
	FROM #sMDAgentList mda


	-- 新開戶未開工
	INSERT INTO #CurrLabelList
	(
		AgentCodeIn,
		LabelCode,
		LabelCount
	)
	SELECT 
		dnfl.AgentCodeIn,
		'NO_FOLLOW',
		-1
	FROM #sMDNoFollowList dnfl



	-- mAgentLossRecover
	--MD復甦x
	INSERT INTO #CurrLabelList
	(
		AgentCodeIn,
		LabelCode,
		LabelCount
	)
	SELECT 
		mdd.AgentCodeIn,
		'MD_RECOVER',
		mdd.wRecovery
	FROM #sMD_Data mdd
	WHERE mdd.AgentLossRecovery > 0 


	--不活躍-90日流x
	INSERT INTO #CurrLabelList
	(
		AgentCodeIn,
		LabelCode,
		LabelCount
	)
	SELECT 
		mdd.AgentCodeIn,
		'90DAY_INACTIVE',
		mdd.w90DaysLost + IIF(mdd.DaysPassAfterLastRoll >= 90 AND mdd.DaysPassAfterLastRoll < 180, 1, 0)
	FROM #sMD_Data mdd
	WHERE mdd.NintyDaysLost + IIF(mdd.DaysPassAfterLastRoll >= 90 AND mdd.DaysPassAfterLastRoll < 180, 1, 0) > 0;

	--不活躍-180日流失x
	INSERT INTO #CurrLabelList
	(
		AgentCodeIn,
		LabelCode,
		LabelCount
	)
	SELECT 
		mmd.AgentCodeIn,
		'180DAY_INACTIVE',
		mmd.w180DaysLost + IIF(mmd.DaysPassAfterLastRoll >= 180, 1, 0)
	FROM #sMD_Data mmd
	WHERE mmd.HundredEightyDaysLost + IIF(mmd.DaysPassAfterLastRoll >= 180, 1, 0) > 0;

	
	-----------------------------------------------
	-- 新增Label
	INSERT INTO #LabelList
	(
		AgentCodeIn,
		LabelCode,
		RecordState,
		LabelCount
	)
	SELECT 
		cll.AgentCodeIn,
        cll.LabelCode,
		'I' ,
		cll.LabelCount
	FROM #ShowLabel sl
	INNER JOIN #CurrLabelList cll
		ON cll.LabelCode = sl.LabelCode
	LEFT JOIN dbo.AgentLabelSnapshot als
		ON als.LabelCode = cll.LabelCode
		AND als.AgentCodeIn = cll.AgentCodeIn
		AND als.LabelCount = cll.LabelCount
	WHERE 
		sl.RecType = 'MD'
		AND als.AgentCodeIn IS NULL

	-- Del舊Label
	INSERT INTO #LabelList
	(
		AgentCodeIn,
		LabelCode,
		RecordState,
		LabelCount
	)
	SELECT 
		als.AgentCodeIn,
        als.LabelCode,
		'D' ,
		als.LabelCount
	FROM #ShowLabel sl
	INNER JOIN dbo.AgentLabelSnapshot als
		ON als.LabelCode = sl.LabelCode
	LEFT JOIN #CurrLabelList cll
		ON cll.LabelCode = als.LabelCode 
		AND cll.AgentCodeIn = als.AgentCodeIn
		AND cll.LabelCount = als.LabelCount
	WHERE 
		sl.RecType = 'MD'
		AND (als.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
		AND cll.AgentCodeIn IS NULL

	
	-- call spa.SetAgentLabelSnapshot

	IF @pIsUpdate = 'N'
	BEGIN
		SELECT * FROM #LabelList 
	END
	ELSE IF (SELECT COUNT(ll.AgentCodeIn) FROM #LabelList ll) > 0
	BEGIN
		BEGIN TRY
			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END

			SELECT @sJson = (SELECT AgentCodeIn,
                                    LabelCode,
                                    RecordState,
                                    LabelCount FROM #LabelList FOR JSON AUTO)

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

	IF object_id('tempdb..#sMDAgentList') IS NOT NULL
		DROP TABLE #sMDAgentList

	IF object_id('tempdb..#sMDNoFollowList') IS NOT NULL
		DROP TABLE #sMDNoFollowList

	IF object_id('tempdb..#sMD_Data') IS NOT NULL
		DROP TABLE #sMD_Data
END
GO
