SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetAgentLabel_IDENTITY] 
	/*
		
		LABEL List--
			Select * from LabelSet where SPName = 'SetAgentLabel_IDENTITY'

			公司戶口：COMPANY_ACCT
			消費特批：EXP_BOSS_SPECIAL
			拒絕接觸：DENY_CONTACT
			星級		:STAR
			凍		:FREEZEGIFT
			高度重視 :HIGHLY_VALUED

		Trigger table--
			mAgentIdentity 

		exec [util].[SetAgentLabel_IDENTITY] '', 'N', 0 ,''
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

	-- Get相關Label
	INSERT INTO #ShowLabel
	(
	    LabelCode,
		RecType
	)
	SELECT ls.LabelCode, ls.RecType FROM dbo.LabelSet ls
	WHERE ls.SPName = 'SetAgentLabel_IDENTITY'
	BEGIN

	INSERT INTO #CurrLabelList 
	( AgentCodeIn ,
	  LabelCode 
	)
	SELECT ai.wAgentCodeIn, ai.wType
	FROM RollsMary.dbo.mAgentIdentity ai WITH (nolock) 
	WHERE 
		ai.wType IN ('COMPANY_ACCT', 'EXP_BOSS_SPECIAL', 'DENY_CONTACT', 'STAR', 'HIGHLY_VALUED') 
		AND wValue = 'Y'	
		AND (wAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')

	-- 加一個 "凍" 來顯示特批凍結禮遇這個是用查數易內的 "凍結禮遇", "特批凍結" 的 label.
	-- 特批凍結禮遇
	-- added on 13/01/2020
	INSERT INTO #CurrLabelList 
	( AgentCodeIn ,
	  LabelCode 
	)
	SELECT
	mai.wAgentCodeIn,
	'FREEZEGIFT'
	FROM RollsMary.dbo.mAgentIdentity mai 
	INNER JOIN RollsMary.dbo.mDepartment dm	
		ON mai.wDeptRid = dm.RowID 
		AND dm.wCode = 'MEMBER'
	WHERE 
	(mai.wAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
	AND mai.wType =  'FREEZE_GIFT'	
	AND mai.wValue = 'Y'

	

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
		sl.RecType = 'IDENTITY'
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
		sl.RecType = 'IDENTITY'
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

END

GO
