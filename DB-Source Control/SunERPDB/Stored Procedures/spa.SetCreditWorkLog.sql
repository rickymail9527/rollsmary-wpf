SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCreditWorkLog]

	/*
	DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
	EXEC spa.SetCreditWorkLog @pJson = N'[{"RowID":0, "AgentCodeIn":"10000048718", "RecDate":"2021-07-14", "Remark":"test", "RecStatus":"A", "UpdBy":10000010124, "UpdDT":"2021-07-14 09:48:10", "RecordState":"I"}]',      
                           @pBaseJson = N'{"TestMode":0,"NonceToken":""}',                 -- nvarchar(max)
                           @pMainCompNo = 80,             -- int
						   @pIsReturnRID = 'Y',
                           @pErrCode = @pErrCode OUTPUT, -- int
                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	*/

	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	--	DECLARE @sResult TABLE(
	--	RowID		bigint
	--)
	--SELECT * FROM @sResult; RETURN;
	SET NOCOUNT ON;
	DECLARE 
		@sBeginTranCount		INT = 0,
		@sThisTableName			VARCHAR(50) = 'CreditWorkLog', --generating RowID
		@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sNonceToken			VARCHAR(64)

	CREATE TABLE #sDataSet_SetCreditWorkLog (
		RowID			BIGINT,
		AgentCodeIn		VARCHAR(14), 
		RecDate			DATE,
		Remark			NVARCHAR(2000),
		RecStatus		CHAR(1),
		UpdBy			BIGINT,
		UpdDT			DATETIME2(7),
		RecordState		VARCHAR(1) 
	)

	CREATE TABLE #baseInputDatatable (
		TestMode	INT, 
		NonceToken	VARCHAR(64)
	)

	CREATE TABLE #sResultTable_SetCreditWorkLog (
        RowID bigint
    )

	INSERT INTO #baseInputDatatable(
		TestMode, 
		NonceToken
	)
	SELECT 
		TestMode, 
		NonceToken
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode	INT			'$.TestMode', 
		NonceToken	VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM #baseInputDatatable b
	END



	INSERT INTO #sDataSet_SetCreditWorkLog
	(
	    RowID,
	    AgentCodeIn,
	    RecDate,
	    Remark,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT  
		RowID,
        AgentCodeIn,
        RecDate,
        Remark,
        RecStatus,
        UpdBy,
        UpdDT,
        RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID			BIGINT			'$.RowID', 
		AgentCodeIn		VARCHAR(14)		'$.AgentCodeIn', 
		RecDate			DATE			'$.RecDate', 
		Remark			NVARCHAR(2000)	'$.Remark',
		RecStatus		CHAR(1)			'$.RecStatus',
		UpdBy			BIGINT			'$.UpdBy',
		UpdDT			DATETIME2(7)	'$.UpdDT',
		RecordState		VARCHAR(1)		'$.RecordState'
	)
	
	
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
	  
		IF EXISTS (SELECT 1 FROM #sDataSet_SetCreditWorkLog WHERE RecordState = 'I') BEGIN
			INSERT INTO dbo.CreditWorkLog
			(
			    CrtTimestamp,
			    AgentCodeIn,
			    RecDate,
			    Remark,
			    RecStatus,
			    UpdBy,
			    UpdDT
			)
			OUTPUT INSERTED.RowID
            INTO #sResultTable_SetCreditWorkLog
			SELECT				
				@sUpdDt AS CrtTimestamp, 
				AgentCodeIn,
				RecDate,
				Remark,
				RecStatus,
				UpdBy,
				@sUpdDt AS UpdDT
			FROM
				#sDataSet_SetCreditWorkLog
			WHERE 
				RecordState = 'I'
		END

		IF EXISTS (SELECT 1 FROM #sDataSet_SetCreditWorkLog WHERE RecordState = 'U') BEGIN
											
			UPDATE 
				cwl
			SET
				cwl.RecDate = tmp.RecDate,
				cwl.Remark = tmp.Remark,				
				UpdBy = tmp.UpdBy,
				UpdDT = @sUpdDt
			OUTPUT tmp.RowID
            INTO #sResultTable_SetCreditWorkLog 
			FROM dbo.CreditWorkLog cwl
			INNER JOIN #sDataSet_SetCreditWorkLog tmp 
				ON tmp.RowID = cwl.RowID
			WHERE 
				RecordState = 'U'
		END
		
		IF EXISTS (SELECT 1 FROM #sDataSet_SetCreditWorkLog WHERE RecordState = 'D') BEGIN
			UPDATE 
				cwl
			SET
				cwl.RecStatus = 'T',
				UpdBy = tmp.UpdBy,
				UpdDT = @sUpdDt
			OUTPUT tmp.RowID
            INTO #sResultTable_SetCreditWorkLog 
			FROM dbo.CreditWorkLog cwl
			INNER JOIN #sDataSet_SetCreditWorkLog tmp 
				ON tmp.RowID = cwl.RowID
			WHERE 
				RecordState = 'D'
		END

	
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT RowID
			FROM #sResultTable_SetCreditWorkLog
		END
		

       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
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
            EXEC spa.WriteErrorLog  @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;
	IF OBJECT_ID('tempdb..#sDataSet_SetCreditWorkLog') IS NOT NULL 
		DROP TABLE #sDataSet_SetCreditWorkLog
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL 
		DROP TABLE #baseInputDatatable
	IF OBJECT_ID('tempdb..#sResultTable_SetCreditWorkLog') IS NOT NULL 
		DROP TABLE #sResultTable_SetCreditWorkLog
END
GO
