SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetAgentLabel_CreditControl] 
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
			


		Trigger table--
			CreditControlContactLabel 
			CreditControlContact
		
		exec [util].[SetAgentLabel_CreditControl] '', 'N', 0 ,''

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

	CREATE TABLE #sCurrCreditControlContact (
		RowID					BIGINT,
		AgentCodeIn				VARCHAR(14),
		SolutionStatus			VARCHAR(15),
		AppointmentStatus		VARCHAR(10)
	)

	-- Get相關Label
	INSERT INTO #ShowLabel
	(
	    LabelCode,
		RecType
	)
	SELECT ls.LabelCode, ls.RecType FROM dbo.LabelSet ls
	WHERE ls.SPName = 'SetAgentLabel_CreditControl'

	BEGIN
	INSERT INTO #sCurrCreditControlContact
	(
	    RowID,
	    AgentCodeIn,
	    SolutionStatus,
	    AppointmentStatus
	)
	SELECT 
		ccc.RowID, 
		ccc.AgentCodeIn,
		ISNULL(ccs.SolutionStatus, N'') AS SolutionStatus,
		ccc.AppointmentStatus
	FROM dbo.CreditControlContact ccc
	LEFT JOIN SUNERP.dbo.CreditControlSolution ccs
			ON ccc.SolutionRID = ccs.RowID AND ccs.RecStatus = 'A'
	WHERE 
		(ccc.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '' ) 
		AND ccc.RecStatus = 'A'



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

	IF object_id('tempdb..#sCurrCreditControlContact') IS NOT NULL
		DROP TABLE #sCurrCreditControlContact
END

GO
