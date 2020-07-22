SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetAgentLabel_CREDITCONTROL] 
	/*
		Gen Agent相關Label 

		LABEL List--
			Select * from LabelSet where SPName = 'SetAgentLabel_CreditControl'

			--方案不達標 : FAILSOLUTION
			--建議停M : SUGGESTSTOPM
			--失聯 : DISCONNECT
			--月息綑綁 : MTHINTRELATE
			--例會 : REGULARMEETING
			--約見不成功 : NOAPPOINTMENT
			--利息問題:INTERESTPROBLEM
			--建議退股:SUGGESTWITHDRAW
			--債務分期:DEBTSTAGING
			--專案(發信):PROJECTLETTER
			--特批佣金差問題:SPECCOMMPROBLEM
			--總裁關注戶口:ATTENTIONACC
			--群組戶口:GROUPACC
			--訴訟戶口:LITIGATEACC
			--資產處置戶口:ASSETDISPOSALACC
			--存咭配額:DEPOSITQUOTA
			--高度重視:HIGHVALUED
			--方案跟進中:FOLLOWUPSOLUTION



		條件--
			--約見不成功 : AppointmentStatus IN ('REJECT', 'FAIL')
			--方案不達標 : SolutionStatus IN ('FOLLOWUP', 'FAIL')
			
		-- 建議壊賬 OP#38754 每日計算
			計算戶口條件: 
			1. 有欠款(不包凍結) 
			2. 失聯1年 
			3. 沒有回款1年 ( 現碼回M+佣金回M+匯款回M)

		Trigger table--
			CreditControlContactLabel 
			CreditControlContact
		
		exec [util].[SetAgentLabel_CreditControl] '', 'N', null, 'N', 0 ,''

	*/

	@pAgentCodeIn	VARCHAR(14) = '',
	@pIsUpdate		CHAR(1) = 'N',
	@pUpdBy			BIGINT,
	@pIsSysGen		VARCHAR(1) = 'N',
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
		@sBaseJson			NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}',
		@sNow				DATETIME2(7) = dbo.fnUTC8Now(),
		@sXML_Log			XML,
		@sIsUpdate			CHAR(1) = @pIsUpdate,
		@sUpdBy				BIGINT = ISNULL(@pUpdBy, 1000000000),
		@sIsSysGen			VARCHAR(1) = ISNULL(@pIsSysGen, 'N')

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

	CREATE TABLE #sCurrCreditControlContact (
		RowID					BIGINT,
		AgentCodeIn				VARCHAR(14),
		SolutionStatus			VARCHAR(15),
		AppointmentStatus		VARCHAR(10),
		ResponseStatus			VARCHAR(30),
		CannotContactDate		DATE
	)

	CREATE TABLE #OutstandingList (
		AgentCodeIn				VARCHAR(14),
		Outstanding				NUMERIC(18,4)
	)

	-- Get相關Label
	INSERT INTO #ShowLabel
	(
	    LabelCode,
		RecType
	)
	SELECT ls.LabelCode, ls.RecType FROM dbo.LabelSet ls
	WHERE 
		ls.SPName = 'SetAgentLabel_CreditControl'
		AND (@sIsSysGen = ls.DayEndRecal)

	
	INSERT INTO #sCurrCreditControlContact
	(
	    RowID,
	    AgentCodeIn,
	    SolutionStatus,
	    AppointmentStatus,
		ResponseStatus,
		CannotContactDate
	)
	SELECT 
		ccc.RowID, 
		ccc.AgentCodeIn,
		ISNULL(ccs.SolutionStatus, N'') AS SolutionStatus,
		ccc.AppointmentStatus,
		ccc.ResponseStatus,
		ccc.CannotContactDate
	FROM dbo.CreditControlContact ccc
	LEFT JOIN SUNERP.dbo.CreditControlSolution ccs
			ON ccc.SolutionRID = ccs.RowID AND ccs.RecStatus = 'A'
	WHERE 
		(ccc.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '' ) 
		AND ccc.RecStatus = 'A'

	IF (@sIsSysGen = 'N')
	BEGIN
		-- CreditControlContactLabel
		INSERT INTO #CurrLabelList 
		( 
			AgentCodeIn ,
			LabelCode 
		)
		SELECT 
			DISTINCT 
			crl.AgentCodeIn, 
			ccl.LabelCode
		FROM dbo.CreditControlContactLabel ccl WITH (nolock) 
		INNER JOIN #sCurrCreditControlContact crl 
			ON crl.RowID = ccl.ContactRID
	
		-- 約見不成功, 方案跟進中
		INSERT INTO #CurrLabelList 
		( 
			AgentCodeIn ,
			LabelCode 
		)
		SELECT 
			scccc.AgentCodeIn,
			'NOAPPOINTMENT' 
		FROM #sCurrCreditControlContact scccc
		WHERE
			scccc.AppointmentStatus IN ('REJECT', 'FAIL')

		-- 方案不達標, 方案跟進中
		INSERT INTO #CurrLabelList 
		( 
			AgentCodeIn ,
			LabelCode 
		)
		SELECT 
			scccc.AgentCodeIn,
			scccc.SolutionStatus + 'SOLUTION' 
		FROM #sCurrCreditControlContact scccc
		WHERE
			scccc.SolutionStatus IN ('FOLLOWUP', 'FAIL')
	END
	ELSE
	BEGIN
		/*
			計算壞帳戶口條件: 
			1. 有欠款(不包凍結) 
			2. 失聯1年 
			3. 沒有回款1年 ( 現碼回M+佣金回M+匯款回M)
		*/

		-- 1. 有欠款(不包凍結)
		INSERT INTO #OutstandingList
		(
		    AgentCodeIn,
		    Outstanding
		)
		SELECT 
			DISTINCT
			mai.wAgentCodeIn AS AgentCodeIn,
			SUM(mai.wOutstandingHKD) AS Outstanding
		FROM RollsMary.dbo.mAgentIOU mai
		LEFT JOIN dbo.CreditBadDebtExcludeLst cbdel
			ON mai.wAgentCodeIn = cbdel.AgentCodeIn
			AND cbdel.RecStatus = 'A'
		WHERE 
			cbdel.AgentCodeIn IS NULL
			AND (mai.wAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '' )
		GROUP BY mai.wAgentCodeIn
		HAVING SUM(mai.wOutstandingHKD) > 0

		;WITH cteLastContactList AS ( -- 2. 失聯1年
			SELECT 
				DISTINCT
				scccc.AgentCodeIn,
				mai.Outstanding
			FROM #sCurrCreditControlContact scccc
			INNER JOIN #OutstandingList mai
				ON mai.AgentCodeIn = scccc.AgentCodeIn
			WHERE 
				scccc.ResponseStatus IN ('NORECEIVECALL', 'SHUTDOWN', 'CANNOTCONNECT', 'EMPTYNO', 'VOICEMESSAGE')
				AND DATEDIFF(YEAR, scccc.CannotContactDate, @sNow) >= 1
		)
		-- 2. 失聯1年
		INSERT INTO #CurrLabelList 
		( 
			AgentCodeIn ,
			LabelCode 
		)
		SELECT 
			crl.AgentCodeIn,
			'SUGGESTBADDEBT'
		FROM cteLastContactList crl
		

		;WITH cteReturnList AS ( -- 3. 沒有回款1年
			SELECT 
				clcl.AgentCodeIn,
				MAX(eit.wCheckOutDateTime) AS ReturnDate
			FROM RollsMary.dbo.eIOUTran eit
			INNER JOIN #OutstandingList clcl
				ON clcl.AgentCodeIn = eit.wAgentCodeIn
			LEFT JOIN #CurrLabelList cll
				ON cll.AgentCodeIn = eit.wAgentCodeIn
				AND cll.LabelCode = 'SUGGESTBADDEBT'
			WHERE 
				RIGHT(eit.wTranType, 1) = 'R'
				AND eit.wIOUType <> 'CH'
				AND eit.wReturnType IN ('C', 'S', 'T')
				AND cll.AgentCodeIn IS NULL
			GROUP BY clcl.AgentCodeIn

			UNION ALL
        
			SELECT 
				clcl.AgentCodeIn,
				MAX(esit.wCheckOutDateTime) AS ReturnDate
			FROM RollsMary.dbo.eSpecialIOUTran esit
			INNER JOIN #OutstandingList clcl
				ON clcl.AgentCodeIn = esit.wAgentCodeIn
			LEFT JOIN #CurrLabelList cll
				ON cll.AgentCodeIn = esit.wAgentCodeIn
				AND cll.LabelCode = 'SUGGESTBADDEBT'
			WHERE 
				RIGHT(esit.wTranType, 1) = 'R'
				AND esit.wIOUType <> 'CH'
				AND esit.wReturnType IN ('C', 'S', 'T')
				AND cll.AgentCodeIn IS NULL
			GROUP BY clcl.AgentCodeIn
		)
		-- 建議壊賬
		INSERT INTO #CurrLabelList 
		( 
			AgentCodeIn ,
			LabelCode 
		)
		SELECT 
			crl.AgentCodeIn,
			'SUGGESTBADDEBT'
		FROM cteReturnList crl
		GROUP BY crl.AgentCodeIn
		HAVING DATEDIFF(YEAR, MAX(crl.ReturnDate), @sNow) >= 1
	END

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
		sl.RecType = 'CREDITCONTROL'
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
		sl.RecType = 'CREDITCONTROL'
		AND (als.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
		AND cll.AgentCodeIn IS NULL	
	

	IF @sIsUpdate = 'N'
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

			--LabelCode係呆賬(CREDITBADDEBT)/壞賬(BLACKLIST)/建議壊賬(SUGGESTBADDEBT), 就call SetAgentLabelSnapshot_Log-------------------------------
			IF (SELECT COUNT(1) FROM #LabelList WHERE LabelCode IN ('CREDITBADDEBT', 'BLACKLIST', 'SUGGESTBADDEBT')) > 0 AND @sIsUpdate = 'Y'
			BEGIN
				SET @sXML_Log = '';
				SELECT
					@sXML_Log = (
						SELECT
							AgentCodeIn ,
							LabelCode ,
							@sNow AS CrtTimestamp,
							@sUpdBy AS UpdBy,
							@sNow AS UpdDT,
							RecordState AS RecStatus FROM #LabelList
							WHERE LabelCode IN ('CREDITBADDEBT', 'BLACKLIST', 'SUGGESTBADDEBT')
						FOR XML RAW('Record'), ROOT('DataSet')
					);


				EXEC spa.SetAgentLabelSnapshot_Log @pXML = @sXML_Log ,                 -- xml
												   @pActionType = 'I' ,            -- char(1)
												   @pMainCompNo = 10 ,             -- int
												   @pTestMode = 0 ,               -- int
												   @pNonceToken = '' ,            -- varchar(64)
												   @pErrCode = @pErrCode OUTPUT , -- int
												   @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;
			END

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

	IF object_id('tempdb..#sCurrCreditControlContact') IS NOT NULL
		DROP TABLE #sCurrCreditControlContact

	IF object_id('tempdb..#OutstandingList') IS NOT NULL
		DROP TABLE #OutstandingList

END

GO
