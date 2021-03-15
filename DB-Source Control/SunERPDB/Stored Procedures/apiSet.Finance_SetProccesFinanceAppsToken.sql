SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Finance_SetProccesFinanceAppsToken]
/*
	Remarks: 
	********
	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	--/*
	DECLARE 
		@sBeginTranCount		INT = 0,
		@sTestMode				INT = 0	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	DECLARE 
		@sJson NVARCHAR(max), 
		@sBaseJson NVARCHAR(max)

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	DECLARE @vDataSet_SetFinanceAppsRefreshToken TABLE(
		AppsId				VARCHAR(80),
		AgentCodeIn			VARCHAR(14),
		DialCode			VARCHAR(5),
		Tel					VARCHAR(20),
		OldTokenUID			NVARCHAR(256),
		TokenUID			NVARCHAR(256),
		HashKey				VARCHAR(50),
		DeviceType          NVARCHAR(20),
		DeviceName          NVARCHAR(100)
	);

	-- insert baseJson and Json into temp tables 
	IF @pBaseJson <> '' BEGIN
	                       
		INSERT INTO @BaseJsonDataTable
		(
		    TestMode,
		    NonceToken
		)
		SELECT
			TestMode,
			NonceToken
		FROM OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT '$.TestMode', 
			NonceToken VARCHAR(64) '$.NonceToken'			
		);

		IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0)
			FROM @BaseJsonDataTable b
		END
	END

	INSERT INTO @vDataSet_SetFinanceAppsRefreshToken
	(
		AppsId, 
	    AgentCodeIn,
	    DialCode,
	    Tel,
		OldTokenUID,
	    TokenUID,
		HashKey,
		DeviceType,    
		DeviceName
	)
	SELECT
		AppsId,
	    ISNULL(AgentCodeIn, ''),
	    DialCode,
	    Tel,
		OldTokenUID,
	    TokenUID,
		HashKey,
		DeviceType,     
		DeviceName    
	FROM OPENJSON(@pJson) WITH (
		AppsId			VARCHAR(80) '$.AppsId',
		AgentCodeIn		VARCHAR(14) '$.AgentCodeIn',
		DialCode		VARCHAR(5) '$.DialCode',
		Tel				VARCHAR(20) '$.Tel',
		OldTokenUID		NVARCHAR(256) '$.OldToken',
		TokenUID		NVARCHAR(256) '$.TokenUID',
		HashKey			VARCHAR(50) '$.HashKey',
		DeviceType      NVARCHAR(20) '$.DeviceType',
		DeviceName      NVARCHAR(100) '$.DeviceName'
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY

	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		IF (SELECT COUNT(1) 
			FROM @vDataSet_SetFinanceAppsRefreshToken s
			INNER JOIN dbo.FinanceAppsRefreshToken spurt
				ON s.AgentCodeIn = spurt.AgentCodeIn
				AND s.DialCode = spurt.DialCode
				AND s.Tel = spurt.Tel
				AND spurt.RecStatus = 'A'
			) > 0
		BEGIN
			SET @sBaseJson = (
				SELECT *
				FROM @BaseJsonDataTable
				FOR JSON PATH
			)

			SET @sJson = (
				SELECT  
					   RowID = spurt.RowID,
					   CrtTimestamp = dbo.fnUTC8Now(),
					   AppsId =s.AppsId,
					   AgentCodeIn = s.AgentCodeIn,
					   DialCode = s.DialCode,
					   Tel = s.Tel,
					   TokenUID = spurt.TokenUID,
					   UpdDt = dbo.fnUTC8Now(),
					   RecStatus = 'T',
					   RecordState = 'U',
					   HashKey = s.HashKey,
					   DeviceType = spurt.DeviceType,
					   DeviceName = spurt.DeviceName
				FROM @vDataSet_SetFinanceAppsRefreshToken s
				INNER JOIN dbo.FinanceAppsRefreshToken spurt 
					ON s.AgentCodeIn = spurt.AgentCodeIn
					AND s.DialCode = spurt.DialCode
					AND s.Tel = spurt.Tel
					AND spurt.RecStatus = 'A'
				FOR JSON PATH
			)

			EXEC spa.SetFinanceAppsRefreshToken @pBaseJson = @sBaseJson,             -- nvarchar(max)
												 @pJson = @sJson,                 -- nvarchar(max)
												 @pIsReturnRID = 'N',           -- char(1)
												 @pErrCode = @pErrCode OUTPUT, -- int
												 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		END

		--New Token
		IF (SELECT COUNT(1) 
			FROM @vDataSet_SetFinanceAppsRefreshToken s
			INNER JOIN dbo.FinanceAppsRefreshToken spurt
				ON s.AgentCodeIn = spurt.AgentCodeIn
				AND s.DialCode = spurt.DialCode
				AND s.Tel = spurt.Tel
				AND spurt.RecStatus = 'A'
			) = 0
		BEGIN
			SET @sBaseJson = (
				SELECT *
				FROM @BaseJsonDataTable
				FOR JSON PATH
			)

			SET @sJson = (
				SELECT 
					   CrtTimestamp = dbo.fnUTC8Now(),
					   AppsId,
					   AgentCodeIn,
					   DialCode,
					   Tel,
					   TokenUID,
					   UpdDt = dbo.fnUTC8Now(),
					   RecStatus = 'A',
					   RecordState = 'I',
					   HashKey,
					   DeviceType,
					   DeviceName
				FROM @vDataSet_SetFinanceAppsRefreshToken
				FOR JSON PATH
			)

			EXEC spa.SetFinanceAppsRefreshToken @pBaseJson = @sBaseJson,             -- nvarchar(max)
												 @pJson = @sJson,                 -- nvarchar(max)
												 @pIsReturnRID = 'N',           -- char(1)
												 @pErrCode = @pErrCode OUTPUT, -- int
												 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END

	END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC SUNERP.spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH


	--*/
END

GO
