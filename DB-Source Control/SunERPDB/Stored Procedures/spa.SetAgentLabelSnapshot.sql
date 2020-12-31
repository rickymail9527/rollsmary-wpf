SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentLabelSnapshot]

	/*
	
	DECLARE 
		@pErrCode INT,
        @pErrMsg NVARCHAR(200);

	EXEC spa.SetAgentLabelSnapshot 
				@pJson = N'[
								{
									"AgentCodeIn": "1000029889",
									"LabelCode": "ACCTYPEN01",
									"RecordState": "I"
								},
								{
									"AgentCodeIn": "1000029889",
									"LabelCode": "ACCTYPEA01",
									"RecordState": "D"
								},
								{
									"AgentCodeIn": "1000029889",
									"LabelCode": "DIRECTCREDITACC",
									"RecordState": "D"
								}
							]',      
                @pBaseJson = N'{"TestMode":0,"NonceToken":""}',                 -- nvarchar(max)
                @pMainCompNo = 80,             -- int
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	/*	
		AgentCodeIn VARCHAR(14), 
		LabelCode VARCHAR(30),
		CrtTimestamp DATETIME2(7),
		LabelCount		INT
	*/	
	
	SET NOCOUNT ON;
	DECLARE 
		@sBeginTranCount	INT = 0,
		@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
		@sNonceToken		VARCHAR(64)
	
	CREATE TABLE #sDataSet_SetAgentLabelSnapshot(
			AgentCodeIn		VARCHAR(14), 
			LabelCode		VARCHAR(30),
			LabelCount		INT,
			RecordState		CHAR(1)	
	)
	CREATE TABLE #baseInputDatatable(
			TestMode INT, 
			NonceToken VARCHAR(64),	
			LastUpdDT DATETIME2(7)
	)
	INSERT INTO #baseInputDatatable(
			TestMode, 
			NonceToken,
			LastUpdDT
	)
	SELECT 
		TestMode, 
		NonceToken, 
		@sUpdDt AS LastUpdDT 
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

	INSERT INTO #sDataSet_SetAgentLabelSnapshot(
			AgentCodeIn, 
			LabelCode,
			LabelCount,
			RecordState	
	)
	SELECT  
        AgentCodeIn, 
		LabelCode,
		LabelCount,
		RecordState
	FROM OPENJSON(@pJson) WITH (
		AgentCodeIn		VARCHAR(14)		'$.AgentCodeIn', 
		LabelCode		VARCHAR(30)		'$.LabelCode',
		LabelCount		INT				'$.LabelCount',
		RecordState		CHAR(1)			'$.RecordState'
	)
	
	

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
	 		
			BEGIN
				IF ((SELECT COUNT(*) FROM #sDataSet_SetAgentLabelSnapshot where RecordState = 'D') > 0) BEGIN
					DELETE als
					FROM dbo.AgentLabelSnapshot als
					INNER JOIN #sDataSet_SetAgentLabelSnapshot sdssals
						ON als.AgentCodeIn = sdssals.AgentCodeIn
						AND als.LabelCode = sdssals.LabelCode
						AND als.LabelCount = sdssals.LabelCount
					WHERE sdssals.RecordState = 'D'
				END
				
				IF ((SELECT COUNT(*) FROM #sDataSet_SetAgentLabelSnapshot WHERE RecordState = 'I') > 0) BEGIN

					INSERT INTO dbo.AgentLabelSnapshot
					(
						AgentCodeIn, 
						LabelCode,						
						CrtTimestamp,
						LabelCount
					)
					SELECT 
						sdssals.AgentCodeIn, 
						sdssals.LabelCode,
						@sUpdDt AS CrtTimestamp,
						ISNULL(sdssals.LabelCount, -1)
					FROM
						#sDataSet_SetAgentLabelSnapshot sdssals
					WHERE 
						sdssals.RecordState = 'I'
				END				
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
		IF OBJECT_ID('tempdb..#sDataSet_SetAgentLabelSnapshot') IS NOT NULL 
			DROP TABLE #sDataSet_SetAgentLabelSnapshot

		IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL 
			DROP TABLE #baseInputDatatable
END
GO
