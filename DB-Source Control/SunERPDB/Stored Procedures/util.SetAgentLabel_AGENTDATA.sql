SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetAgentLabel_AGENTDATA] 
	/*

		Gen Agent相關Label 

		LABEL List--
			Select * from LabelSet where SPName = 'SetAgentLabel_AGENTDATA'

			--直接授信：DIRECTCREDITACC
			--二級授信：LVL2CREDIT
			--尊華會：ACCTYPE
			--不活躍：INACTIVE
			--未設密碼：HASIVRPWD
			--股東:CAPITAL
			--股息:MTHINTEREST
			--新開戶:NEWAGENT
			--大額:HIGHDEPOSIT
			--代理/玩家:AGENT/GAMBLERS
			--新開戶:NEWAGENT_PIT (埸面新開戶)

		Trigger table--
			Rollsmary.dbo.mAgent

		exec  [util].[SetAgentLabel_AGENTDATA] '', 'N', 0 ,''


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
		---- Agent Data -----
		IsDirectCreditAcc		CHAR(1),	-- 直接授信
		Lvl2CreditContractNo	NVARCHAR(100), -- 二級授信
		AccountType				VARCHAR(10), -- 尊華會: 尊盈 - XX
		AgentStatus				CHAR(1), -- 不活躍
		IVRPwd					VARCHAR(64), -- 未設密碼
		CreateDate				DATE, --新開戶
		wAgentType              VARCHAR(15) --代理/玩家
	)

	CREATE TABLE #sAgentBal (
		AgentCodeIn				VARCHAR(14),
		wStoreCashChip			numeric(18,6),
		wHoldChipAmt			numeric(18,6),
		wMthInterestAmt			numeric(18,6),
		wCapitalAmt				numeric(18,6)
	)


	-- Get相關Label
	INSERT INTO #ShowLabel
	(
	    LabelCode,
		RecType
	)
	SELECT ls.LabelCode, ls.RecType FROM dbo.LabelSet ls
	WHERE ls.SPName = 'SetAgentLabel_AGENTDATA'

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
	INSERT INTO #sAgentData ( AgentCodeIn ,
	                          IsDirectCreditAcc ,
	                          Lvl2CreditContractNo ,
	                          AccountType ,
	                          AgentStatus ,
	                          IVRPwd ,
	                          CreateDate ,
	                          wAgentType )
	SELECT 
		ma.wAgentCodeIn AS AgentCodeIn,
		ISNULL(ma.wIsDirectCreditAcc, 'N') AS IsDirectCreditAcc,
		ISNULL(ma.wLvl2CreditContractNo, '') AS Lvl2CreditContractNo,
		ma.wAccountType AS AccountType,
		ma.wStatus AS AgentStatus,
		ISNULL(ma.wIVRPwd , '') AS IVRPwd,
		ma.wCreateDate,
		ma.wAgentType
	FROM RollsMary.dbo.mAgent ma
	LEFT JOIN cteAgentWynnPointSpecialSet awpss
		ON awpss.AgentCodeIn = ma.wAgentCodeIn AND awpss.RowNum = 1
	WHERE 
		ma.wType IN ('AGENT', 'STORE')
		AND ma.wStatus IN ('A', 'I')
		AND (ma.wAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
		

		INSERT INTO #sAgentBal ( AgentCodeIn ,
		                         wStoreCashChip ,
		                         wHoldChipAmt ,
		                         wMthInterestAmt ,
		                         wCapitalAmt )
	   SELECT
		  ab.wAgentCodeIn,
		  wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)),
		  wHoldChipAmt = SUM(wHoldChipAmt * ISNULL(cp.wFxRate, 1)),
		  wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate, 1)),
		  wCapitalAmt = SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * ISNULL(cp.wFxRate, 1))
	   FROM RollsMary.dbo.mAgentBal ab WITH (NOLOCK)
	   LEFT JOIN RollsMary.dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp ON ab.wCurrCode = cp.wCurr
	   INNER JOIN RollsMary.dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
	   INNER JOIN RollsMary.dbo.mCage cg ON cg.wCageCodeIn = ab.wCageCodeIn
	   INNER JOIN (SELECT wAgentCodeIn, wUpLvlAgentCodeIn FROM RollsMary.dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn) AS aFil ON 
	   ab.wAgentCodeIn = aFil.wAgentCodeIn OR ab.wAgentCodeIn = aFil.wUpLvlAgentCodeIn
	   WHERE (ab.wAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
	   GROUP BY ab.wAgentCodeIn





	-----------------------------------------------
		-- Get現有Label

		-- 尊華會
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode
		)
		SELECT 
			sad.AgentCodeIn,
			'ACCTYPE' + sad.AccountType
		FROM #sAgentData sad
		WHERE sad.AccountType IS NOT NULL

		-- 直接授信
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode
		)
		SELECT 
			sad.AgentCodeIn,
			'DIRECTCREDITACC'
		FROM #sAgentData sad
		WHERE 
			sad.IsDirectCreditAcc = 'Y'

		-- 二級授信
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode
		)
		SELECT 
			sad.AgentCodeIn,
			'LVL2CREDIT'
		FROM #sAgentData sad
		WHERE 
			sad.Lvl2CreditContractNo <> ''

		-- 未設密碼
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode
		)
		SELECT 
			sad.AgentCodeIn,
			'HASIVRPWD' -- 未設密碼
		FROM #sAgentData sad
		WHERE 
			sad.IVRPwd = ''

		-- 不活躍
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode
		)
		SELECT 
			sad.AgentCodeIn,
			'INACTIVE' 
		FROM #sAgentData sad
		WHERE 
			sad.AgentStatus = 'I'

		-- 股東
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode
		)
		SELECT 
			sab.AgentCodeIn,
			'CAPITAL'
		FROM #sAgentBal sab
		WHERE sab.wCapitalAmt > 0

		-- 股息
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode
		)
		SELECT 
			sab.AgentCodeIn,
			'MTHINTEREST'
		FROM #sAgentBal sab
		WHERE sab.wMthInterestAmt  > 0
		
		-- 新開戶
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode
		)
		SELECT 
			sad.AgentCodeIn,
			'NEWAGENT'
		FROM #sAgentData sad
		WHERE DATEDIFF(DAY,sad.CreateDate, dbo.fnUTC8Now()) < 15

		-- 大額
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode
		)
		SELECT 
			sab.AgentCodeIn,
			'HIGHDEPOSIT'
		FROM #sAgentBal sab
		WHERE ISNULL(sab.wStoreCashChip, 0) + ISNULL(sab.wMthInterestAmt, 0) >= 10000000

		-- 代理/玩家
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode
		)
		SELECT 
			sad.AgentCodeIn,
			sad.wAgentType
		FROM #sAgentData sad
		WHERE sad.wAgentType IN ('AGENT', 'GAMBLERS')

		-- 新開戶(埸面新開戶) --OP#36569 新開戶標籤更改為 只保留1日, 只會影響 場面V3的標籤, 不要更改查數易內的 "新開戶"標籤
		INSERT INTO #CurrLabelList
		(
		    AgentCodeIn,
		    LabelCode
		)
		SELECT 
			sad.AgentCodeIn,
			'NEWAGENT_PIT'
		FROM #sAgentData sad
		WHERE DATEDIFF(DAY,sad.CreateDate, dbo.fnUTC8Now()) < 2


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

	IF object_id('tempdb..#sAgentBal') IS NOT NULL
		DROP TABLE #sAgentBal
END

GO
