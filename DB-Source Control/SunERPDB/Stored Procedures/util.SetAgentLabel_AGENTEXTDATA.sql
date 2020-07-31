SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetAgentLabel_AGENTEXTDATA] 
	/*

		Gen Agent相關Label 

		LABEL List--
			Select * from LabelSet where SPName = 'SetAgentLabel_AGENTEXTDATA'

			-- 黑名單：BLACKLIST
			-- 壞賬 : BADDEBT
			-- 停M：STOPM
			-- 小額： SMALL_CREDIT
			-- 復M： REOWEM
			-- 停佣：STOPSETTLETRAN
			-- 自動轉帳： AUTOPAY
			-- 偷食現金 : CASHSECRETPLAY
			-- 偷食批額: CREDITSECRETPLAY
			-- 兩者皆偷食: SECRETPLAY
			-- 免保證金 : FREEMARGIN_UP
			-- 復甦× : STATUS_RECOVER
			-- 開戶條件不達標停用 : SPECIALCREATE_UNQUALIFIED

		Trigger table--
			Rollsmary.dbo.mAgentExt

		exec  [util].[SetAgentLabel_AGENTEXTDATA] '', 'N', 0 ,''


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
		LabelCode		VARCHAR(30),
		LabelCount		INT 
	)

	CREATE TABLE #ShowLabel (
		LabelCode		VARCHAR(30),
		RecType			VARCHAR(20)
	)

	CREATE TABLE #sAgentExtData (
		AgentCodeIn				VARCHAR(14),
		
		---- AgentExt Data ----- ("w" prefix removed)
		CreditBlackList				CHAR(1),-- 黑名單 , 壞賬
		StopM						CHAR(1),  -- 停M
		SmallAmount					CHAR(1), -- 小額
		StopMRecoverCount			INT,-- 復M
		StopSettleTran				CHAR(1),-- 停佣
		ExpAutoPay					CHAR(1),-- 自動轉帳
		LabelCashSecretPlay			CHAR(1),-- 偷食現金, -- 兩者皆偷食
		LabelCreditSecretPlay		CHAR(1),-- 偷食批額, -- 兩者皆偷食
		LabelIsFreeMargin			CHAR(1),-- 免保證金
		StatusRecoverCount			INT,-- 復甦×
		IsSpecialCreateQualified	VARCHAR(1),-- 開戶條件不達標停用
		CreateDate					DATETIME2(7), -- checking 開戶條件不達標停用 (magent)
		IsAgentNameChanged			CHAR(1)
	)

	-- Get相關Label
	INSERT INTO #ShowLabel
	(
	    LabelCode,
		RecType
	)
	SELECT ls.LabelCode, ls.RecType FROM dbo.LabelSet ls
	WHERE ls.SPName = 'SetAgentLabel_AGENTEXTDATA'

	BEGIN 

	-- Get 相關Agent Data	

	INSERT INTO #sAgentExtData
	(
	    AgentCodeIn,
		-- mAgentExt
		CreditBlackList,
		StopM,
		SmallAmount,
		StopMRecoverCount,
		StopSettleTran,
		ExpAutoPay,
		LabelCashSecretPlay,
		LabelCreditSecretPlay,
		LabelIsFreeMargin,
		StatusRecoverCount,
		IsSpecialCreateQualified,
		CreateDate,
		IsAgentNameChanged
	)
	SELECT 
		ma.wAgentCodeIn AS AgentCodeIn,
		mae.wCreditBlackList AS CreditBlackList,
		mae.wStopM AS StopM,
		mae.wSmallAmount AS SmallAmount,
		mae.wStopMRecoverCount AS StopMRecoverCount,
		mae.wStopSettleTran AS StopSettleTran,
		mae.wExpAutoPay	AS ExpAutoPay,
		mae.wLabelCashSecretPlay AS LabelCashSecretPlay,
		mae.wLabelCreditSecretPlay AS LabelCreditSecretPlay,
		mae.wLabelIsFreeMargin AS LabelIsFreeMargin,
		ISNULL(mae.wStatusRecoverCount, 0) AS StatusRecoverCount,
		mae.wIsSpecialCreateQualified AS IsSpecialCreateQualified,
		ma.wCreateDate AS CreateDate,
		wIsAgentNameChanged
	FROM RollsMary.dbo.mAgent ma
	INNER JOIN RollsMary.dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	WHERE 
		ma.wType IN ('AGENT', 'STORE')
		AND ma.wStatus IN ('A', 'I')
		AND (ma.wAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
		

	-----------------------------------------------
		-- Get現有Label

			-- 黑名單
		--INSERT INTO #CurrLabelList
		--(
		--    AgentCodeIn,
		--    LabelCode,
		--	LabelCount
		--)
		--SELECT 
		--	saed.AgentCodeIn,
		--	'BLACKLIST',
		--	-1
		--FROM #sAgentExtData saed
		--WHERE 
		--	saed.CreditBlackList = 'Y'

		
		
		-- 停M
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount
		)
		SELECT 
			saed.AgentCodeIn,
			'STOPM',
			-1
		FROM #sAgentExtData saed
		WHERE 
			saed.StopM = 'Y'

		-- 壞賬
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount
		)
		SELECT 
			saed.AgentCodeIn,
			'BADDEBT',
			-1
		FROM #sAgentExtData saed
		WHERE 
			saed.CreditBlackList = 'Y' -- same condition as 'BLACKLIST'

		-- 小額
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount
		)
		SELECT 
			saed.AgentCodeIn,
			'SMALL_CREDIT',
			-1
		FROM #sAgentExtData saed
		WHERE 
			saed.SmallAmount = 'Y' 

		-- 復M
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount
		)
		SELECT 
			saed.AgentCodeIn,
			'REOWEM',
			-1
		FROM #sAgentExtData saed
		WHERE 
			saed.StopMRecoverCount > 0
			AND
			saed.CreditBlackList = 'N'
		
		-- 停佣
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount
		)
		SELECT 
			saed.AgentCodeIn,
			'STOPSETTLETRAN',
			-1
		FROM #sAgentExtData saed
		WHERE 
			saed.StopSettleTran = 'Y' 
		
		-- 自動轉帳 ExpAutoPay
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount
		)
		SELECT 
			saed.AgentCodeIn,
			'AUTOPAY',
			-1
		FROM #sAgentExtData saed
		WHERE 
			saed.ExpAutoPay = 'Y' 

		-- 偷食現金, 偷食批額, 兩者皆偷食 combined into one insert
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount
		)
		SELECT 
			saed.AgentCodeIn,
			CASE WHEN saed.LabelCashSecretPlay = 'Y' AND saed.LabelCreditSecretPlay = 'N' THEN 'CASHSECRETPLAY' -- 偷食現金
			WHEN saed.LabelCashSecretPlay = 'N' AND saed.LabelCreditSecretPlay = 'Y' THEN 'CREDITSECRETPLAY' -- 偷食批額
			ELSE 'SECRETPLAY' END AS LabelCode , -- 兩者皆偷食
			-1
		FROM #sAgentExtData saed
		WHERE 
			saed.LabelCashSecretPlay <> 'N' -- insert only when, at least, one of both flags is 'Y'
			AND
			saed.LabelCreditSecretPlay <> 'N'

		-- 免保證金 
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount
		)
		SELECT 
			saed.AgentCodeIn,
			'FREEMARGIN_UP',
			-1
		FROM #sAgentExtData saed
		WHERE 
			saed.LabelIsFreeMargin = 'Y' 

		-- 復甦× 
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount
		)
		SELECT 
			saed.AgentCodeIn,
			'STATUS_RECOVER',
			StatusRecoverCount
		FROM #sAgentExtData saed
		WHERE 
			saed.StatusRecoverCount > 0

		-- 開戶條件不達標停用 ref. SP : RollsMary.[spq].[GetAgentLabel] :1341
		IF EXISTS(SELECT 1 FROM RollsMary.dbo.mSysTable WITH(NOLOCK) WHERE wItemCode = 'IS_ENABLE_SPECIALCREATEACCT' AND wValue = 'Y')
		BEGIN
			DECLARE @sAgentCreateCheckStartDateTime DATETIME2(7) = '2018-09-01 00:00:00'

			SELECT @sAgentCreateCheckStartDateTime = CONVERT(DATETIME2,ISNULL(mst.wValue,'2018-09-01 00:00:00'))
			FROM RollsMary.dbo.mSysTable mst WITH(NOLOCK)
			WHERE mst.wItemCode = 'AGENTCREATECHECK_DATE'

			INSERT INTO #CurrLabelList
			(
				AgentCodeIn,
				LabelCode,
				LabelCount
			)
			SELECT 
				saed.AgentCodeIn,
				'SPECIALCREATE_UNQUALIFIED',
				-1
			FROM #sAgentExtData saed
			WHERE 
				saed.CreateDate > = @sAgentCreateCheckStartDateTime
				AND
				saed.IsSpecialCreateQualified = 'F'
		
		END

		-- 戶主名更改
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount
		)
		SELECT 
			saed.AgentCodeIn,
			'AGENTNAMECHANGE',
			-1
		FROM #sAgentExtData saed
		WHERE 
			saed.IsAgentNameChanged = 'Y' 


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
			sl.RecType = 'AGENTEXT'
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
			sl.RecType = 'AGENTEXT'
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

	IF object_id('tempdb..#sAgentExtData') IS NOT NULL
		DROP TABLE #sAgentExtData
END
GO
