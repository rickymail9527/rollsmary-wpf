SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCreditControlTagSnapshot]

	/*
		DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);
		EXEC spa.SetCreditControlTagSnapshot @pJson = N'[{"TagDate":"2019-09-17",
			"FunctionFilterRid": 10000000010001,
			"AgentCodeIn": "100048718",
			"RecordState":"I"},
			{"TagDate":"2019-09-14",
			"FunctionFilterRid": 10000000010001,
			"AgentCodeIn": "100048718",
			"RecordState":"I"} ]',      

			@pBaseJson = N'{"TestMode":0,"NonceToken":"ABCD"}',                 -- nvarchar(max)
			@pMainCompNo = 80,             -- int
			@pErrCode = @pErrCode OUTPUT, -- int
			@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			SELECT * FROM CreditControlTagSnapshot
						   
	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pMainCompNo	INT,
	--@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0,
			@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sUpdDt DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken VARCHAR(64)
	CREATE TABLE #sDataSet_SetCreditControlTagSnapshot(
			RowNum INT,
			TagDate DATE,
			FunctionFilterRid BIGINT,
			AgentCodeIn VARCHAR(14),
			RecordState VARCHAR(1)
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
	SELECT TestMode, NonceToken , @sUpdDt AS LastUpdDT 
		FROM OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT '$.TestMode', 
			NonceToken VARCHAR(64) '$.NonceToken'			
		);

	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b
		END
		INSERT INTO #sDataSet_SetCreditControlTagSnapshot(
			RowNum,
			TagDate,
			FunctionFilterRid,
			AgentCodeIn,
			RecordState
		)	
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY TagDate,FunctionFilterRid,AgentCodeIn ),
                TagDate,
				FunctionFilterRid,
				AgentCodeIn,
				RecordState
		FROM OPENJSON(@pJson) WITH (
			TagDate DATE '$.TagDate',
			FunctionFilterRid BIGINT '$.FunctionFilterRid',
			AgentCodeIn VARCHAR(14) '$.AgentCodeIn',
			RecordState VARCHAR(1) '$.RecordState'
		)
	
	
	

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
		IF ((SELECT COUNT(*) FROM #sDataSet_SetCreditControlTagSnapshot WHERE RecordState = 'D') > 0) BEGIN
			DELETE ccts FROM dbo.CreditControlTagSnapshot ccts
			INNER JOIN #sDataSet_SetCreditControlTagSnapshot sdsccts
				ON ccts.AgentCodeIn = sdsccts.AgentCodeIn
					AND ccts.TagDate = sdsccts.TagDate
					AND ccts.FunctionFilterRid = sdsccts.FunctionFilterRid
			WHERE sdsccts.RecordState = 'D'
		END
		IF ((SELECT COUNT(*) FROM #sDataSet_SetCreditControlTagSnapshot WHERE RecordState = 'I') > 0) BEGIN
			INSERT INTO dbo.CreditControlTagSnapshot
			(
			    TagDate,
			    FunctionFilterRid,
			    AgentCodeIn,
			    CrtTimestamp
			)
			SELECT
					TagDate,
					FunctionFilterRid,
					AgentCodeIn,
					@sUpdDt AS CrtTimestamp
					
			FROM
				#sDataSet_SetCreditControlTagSnapshot
			WHERE 
				RecordState = 'I'
		END
			
			
		/*IF (@pIsReturnRID = 'Y') BEGIN
			SELECT TagDate, FunctionFilterRid, AgentCodeIn
			FROM #sDataSet_SetCreditControlTagSnapshot
		END*/
		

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
	IF OBJECT_ID('tempdb..#sDataSet_SetCreditControlTagSnapshot') IS NOT NULL 
		DROP TABLE #sDataSet_SetCreditControlTagSnapshot
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL 
		DROP TABLE #baseInputDatatable
END
GO
