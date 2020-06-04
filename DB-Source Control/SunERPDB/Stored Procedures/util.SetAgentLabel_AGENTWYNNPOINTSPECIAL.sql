SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetAgentLabel_AGENTWYNNPOINTSPECIAL] 
	/*

		Gen Agent相關Label 

		LABEL List--
			Select * from LabelSet where SPName = 'SetAgentLabel_AGENTWYNNPOINTSPECIAL'

			--永利特批積分： WYNN_POINT_SPECIAL (case 1:  查數易加上 "永利特批積分" Label, case 2:  當狀態為失效時,當月最後一天早上8:00前 查數易加上 "永利特批積分" Label)


		Trigger table--
			SUNERP.dbo.AgentWynnPointSpecialSet

		exec  [util].[SetAgentLabel_AGENTWYNNPOINTSPECIAL] '', 'N', 0 ,''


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

	DECLARE
		@sAgentCodeIn		VARCHAR(14),
		@sBeginTranCount	INT = 0,
		@sJson				NVARCHAR(MAX),
		@sBaseJson			NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}';

	SET @sAgentCodeIn = @pAgentCodeIn

	CREATE TABLE #LabelList (
		AgentCodeIn		VARCHAR(14),
		LabelCode		VARCHAR(30),
		LabelCount		INT,
		RecordState		VARCHAR(1)
	)

	CREATE TABLE #CurrLabelList (
		AgentCodeIn		VARCHAR(14),
		LabelCode		VARCHAR(30)
	)

	CREATE TABLE #ShowLabel (
		LabelCode		VARCHAR(30),
		RecType			VARCHAR(20)
	)

	CREATE TABLE #sAgentData (
		AgentCodeIn				VARCHAR(14),

		-- SUNERP.dbo.AgentWynnPointSpecialSet --  (type AGENT as well in previous Set versions)
		PointSpecialSetRecStatus	VARCHAR(10),  
		EffectYearMth				VARCHAR(6),
		ExpiredYearMth				VARCHAR(6)
	)

	-- Get相關Label
	INSERT INTO #ShowLabel
	(
	    LabelCode,
		RecType
	)
	SELECT ls.LabelCode, ls.RecType FROM dbo.LabelSet ls
	WHERE ls.SPName = 'SetAgentLabel_AGENTWYNNPOINTSPECIAL'

	BEGIN 

	-- Get 相關Agent Data	

	;WITH cteAgentWynnPointSpecialSet AS (
		SELECT 
		ROW_NUMBER()  OVER (PARTITION BY AgentCodeIn ORDER BY CrtTimestamp DESC) AS RowNum,
		awpss.AgentCodeIn,
		awpss.CrtTimestamp,
		awpss.RecStatus,
		awpss.EffectYearMth,
		awpss.ExpiredYearMth
		FROM SUNERP.dbo.AgentWynnPointSpecialSet awpss
		WHERE (awpss.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
	)
	INSERT INTO #sAgentData
	(
	    AgentCodeIn,
		-- SUNERP.dbo.AgentWynnPointSpecialSet -- 
		PointSpecialSetRecStatus,  
		EffectYearMth,
		ExpiredYearMth
	)
	SELECT 
		ma.wAgentCodeIn AS AgentCodeIn,
		awpss.RecStatus AS PointSpecialSetRecStatus, -- NULL
		awpss.EffectYearMth	AS EffectYearMth, -- NULL
		awpss.ExpiredYearMth AS ExpiredYearMth -- NULL
	FROM RollsMary.dbo.mAgent ma
	LEFT JOIN cteAgentWynnPointSpecialSet awpss
		ON awpss.AgentCodeIn = ma.wAgentCodeIn AND awpss.RowNum = 1
	WHERE 
		ma.wType IN ('AGENT', 'STORE')
		AND ma.wStatus IN ('A', 'I')
		AND (ma.wAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
		

	-----------------------------------------------
		-- Get現有Label

		-- 永利特批積分
		DECLARE @sDate			DATE = DATEADD(DAY, -1, dbo.fnUTC8Now()),
				@sYearMth		VARCHAR(6) = '';
		SET @sYearMth = CAST(YEAR(@sDate) AS VARCHAR(4)) + RIGHT('00' + CAST(MONTH(@sDate) AS VARCHAR(2)), 2)
		-- case 1:  查數易加上 "永利特批積分" Label
		INSERT INTO #CurrLabelList
			(
				AgentCodeIn,
				LabelCode
			)
			SELECT 
				sad.AgentCodeIn,
				'WYNN_POINT_SPECIAL'
			FROM #sAgentData sad
			WHERE
				sad.PointSpecialSetRecStatus IS NOT NULL 
				AND sad.EffectYearMth IS NOT NULL
				AND sad.ExpiredYearMth IS NOT NULL
				AND sad.PointSpecialSetRecStatus = 'ACTIVE'
				AND
				(sad.EffectYearMth <= @sYearMth AND (sad.ExpiredYearMth >= @sYearMth OR sad.ExpiredYearMth = ''))
				

		-- case 2:  當狀態為失效時,當月最後一天早上8:00前 查數易加上 "永利特批積分" Label
		INSERT INTO #CurrLabelList
			(
				AgentCodeIn,
				LabelCode
			)
			SELECT 
				sad.AgentCodeIn,
				'WYNN_POINT_SPECIAL'
			FROM #sAgentData sad
			WHERE
				sad.PointSpecialSetRecStatus IS NOT NULL 
				AND sad.EffectYearMth IS NOT NULL
				AND sad.ExpiredYearMth IS NOT NULL
				AND sad.PointSpecialSetRecStatus = 'EXPIRED'
				AND
				(sad.EffectYearMth <= @sYearMth AND (sad.ExpiredYearMth >= @sYearMth OR sad.ExpiredYearMth = ''))
				AND sad.EffectYearMth <> ''
					AND  DATEDIFF(day, RollsMary.dbo.fnUTC8Now(),
					 DATEADD(DAY,-1,DATEADD(MONTH,1,CAST((LEFT(sad.EffectYearMth,4)+'-'+SUBSTRING(sad.EffectYearMth,5,LEN(sad.EffectYearMth))+'-'+'01 8:00') AS DATETIME)))
					)>0


	-----------------------------------------------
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
			-1,
			'I' 
		FROM #ShowLabel sl
		INNER JOIN #CurrLabelList cll
			ON cll.LabelCode = sl.LabelCode
		LEFT JOIN dbo.AgentLabelSnapshot als
			ON als.LabelCode = cll.LabelCode
			AND als.AgentCodeIn = cll.AgentCodeIn
		WHERE 
			sl.RecType = 'AGENT'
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
			sl.RecType = 'AGENT'
			AND (als.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
			AND cll.AgentCodeIn IS NULL
	END
	
	

	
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

			SELECT @sJson = (SELECT * FROM #LabelList FOR JSON AUTO)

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

	IF object_id('tempdb..#sAgentData') IS NOT NULL
		DROP TABLE #sAgentData
END

GO
