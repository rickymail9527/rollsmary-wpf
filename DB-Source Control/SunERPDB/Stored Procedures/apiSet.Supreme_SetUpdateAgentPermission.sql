SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Supreme_SetUpdateAgentPermission]
(
    
--	Description:
--	************
--	Sun Supreme process for Update Agent Permission 
--	[apiSet].[Supreme_SetUpdateAgentPermission]
--	Remarks: 
--	********


	/*
	--	Example Execution:
	--	******************
	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200),
			@pResultJson NVARCHAR(MAX);
	EXEC SUNERP.apiSet.[Supreme_SetUpdateAgentPermission] @pAgentPermission = N'["AppTerms","ContactUs"]',        -- nvarchar(max)
														 @pAgentCodeIn = '97000000010079',                 -- varchar(14)
														 @pDialCode = '852',                    -- varchar(5)
														 @pTel = '24681357',                         -- varchar(50)
														 @pBaseJson =N'{"TestMode":0,"NonceToken":"", "LastUpdDT":"2021-03-31 02:28:50.1990000", "IsReturnResult":"Y"}',                   -- nvarchar(max)
														 @pErrCode = @pErrCode OUTPUT,      -- int
														 @pErrMsg = @pErrMsg OUTPUT,        -- nvarchar(200)
														 @pResultJson = @pResultJson OUTPUT -- nvarchar(max)
	select @pResultJson, @pErrCode, @pErrMsg

	*/													 
--DECLARE	
	
	@pAgentPermission   Nvarchar(max) ,
	@pAgentCodeIn			VARCHAR(14),
	@pDialCode				VARCHAR(5) ,
	@pTel					VARCHAR(50),
	@pBaseJson				NVARCHAR(MAX) ,  
    @pErrCode		    	INT OUTPUT,
    @pErrMsg	    		NVARCHAR(200) OUTPUT,
	@pResultJson			NVARCHAR(MAX) OUTPUT   
	

)
AS
BEGIN
    SET NOCOUNT ON;

    /*
	
	*/


    DECLARE @sBeginTranCount INT = 0,
            @sNow DATETIME2(7) = SYSDATETIME(),
            @sIsReturnResult CHAR(1),
            @sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken     varchar(64),

			@sIsAdminConfig			CHAR(1),
			@sLoopStart				INT = 1,
			@sLoopCount				INT,
			@sFunctionCode			varchar(100) = '' ,
			@sRecStatus				CHAR(1) = '',
			@sMainCompNo			INT = 95

	

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64),
		IsReturnResult CHAR(1)
	);

	
    CREATE TABLE #sReturnInfo
    (
		AgentCodeIn			VARCHAR(14),
		DialCode			VARCHAR(5),
		Tel					VARCHAR(50),
		RecType				VARCHAR(20),
		FunctionCode		VARCHAR(100),

    );

	CREATE TABLE #sPermissionChange
	(
		RowId				INT IDENTITY(1, 1) PRIMARY KEY,
		FunctionCode		VARCHAR(100),
		RecStatus			CHAR(1) ,
			);

	CREATE TABLE #sPermissionUpdate
	(
		AgentCodeIn			VARCHAR(14) ,
		DialCode			VARCHAR(5), 
		Tel					VARCHAR(50) ,
		FunctionCode		VARCHAR(100) ,
		CrtTimestamp		DATETIME2(7) ,
		RecStatus			CHAR(1) ,
		UpdBy				BIGINT	,
		RecordState			VARCHAR(1)
	);

	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken,
		IsReturnResult
	)
	SELECT
	TestMode,
	NonceToken,
	IsReturnResult
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken',
		IsReturnResult  CHAR(1)  '$.IsReturnResult'
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, ''),
			@sIsReturnResult = ISNULL(b.IsReturnResult, 'N')
		FROM @BaseJsonDataTable b
	END

    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;



    --拆 pAgentPermission
		
	
		INSERT INTO #sPermissionChange (FunctionCode, RecStatus)
		SELECT                                    FunctionCode.value, 'A' AS RecStatus
		FROM OPENJSON (@pAgentPermission) AS FunctionCode

		-- loop here for check if IsAdminConfig = 'Y'
		SET @sLoopStart = 0 
		SET @sLoopCount = (SELECT COUNT(*) FROM #sPermissionChange)
		
		WHILE (@sLoopStart < @sLoopCount)
			BEGIN
				SELECT @sIsAdminConfig = IsAdminConfig FROM dbo.SupremePermission p INNER JOIN  #sPermissionChange change ON change.FunctionCode = p.FunctionCode AND change.RowId = @sLoopStart+1
					IF @sIsAdminConfig = 'Y' 
						BEGIN
								SET @pErrCode = 1135
								SET @pErrMsg = N'Agent Config Function cannot be set by this function';
								RAISERROR (@pErrMsg, 16, 1);
						END
				SET @sLoopStart = @sLoopStart + 1;
	
			END
	
        -- make Permission update Json

		INSERT #sPermissionUpdate
		(
		    AgentCodeIn,
		    DialCode,
		    Tel,
		    FunctionCode,
		    CrtTimestamp,
		    RecStatus,
		    UpdBy,
		    RecordState
		)
		
		SELECT 
			@pAgentCodeIn AS AgentCodeIn,
			@pDialCode AS DialCode,
			@pTel AS Tel,
			ap.FunctionCode,
			AP.CrtTimestamp AS CrtTimestamp,
			CASE WHEN c.functionCode Is NOT NULL THEN 'A' ELSE 'T' END AS RecStatus,
			1000000000 AS UpdBy,
			'U' AS RecordState
			FROM SUNERP.dbo.SupremeAgentPermission ap LEFT JOIN #sPermissionChange c 
			ON C.functionCode =ap.functionCode
			WHERE ap.agentCodein = @pAgentCodeIn AND ap.DialCode = @pDialCode AND  ap.tel = @pTel;

		INSERT #sPermissionUpdate
		(
		    AgentCodeIn,
		    DialCode,
		    Tel,
		    FunctionCode,
		    CrtTimestamp,
		    RecStatus,
		    UpdBy,
		    RecordState
		)
		SELECT 
		@pAgentCodeIn AS AgentCodeIn,
		@pDialCode AS DialCode,
		@pTel AS Tel,
		c.FunctionCode,
		@sNow AS CrtTimestamp,
		'A' AS RecStatus,
		1000000000 AS UpdBy,
	    'I' AS RecordState
		FROM #sPermissionChange c LEFT JOIN SUNERP.dbo.SupremeAgentPermission ap ON 
		c.FunctionCode = ap.FunctionCode AND (ap.agentCodein = @pAgentCodeIn AND ap.DialCode = @pDialCode AND ap.tel = @pTel) WHERE AP.FunctionCode IS NULL

		--make Json for exec SetSupremeAgentPermission sp

		SET @pAgentPermission = N'';
			SET @pAgentPermission =
			(
            SELECT 
				   up.AgentCodeIn,
                   up.DialCode,
                   up.Tel,
                   up.FunctionCode,
                   up.CrtTimestamp,
				   'AGENT' AS RecType,
                   up.RecStatus,
                   up.UpdBy,
				   up.RecordState
            FROM #sPermissionUpdate up
			FOR JSON PATH        
			);

		INSERT INTO #sReturnInfo
        (
            AgentCodeIn, 
			DialCode, 
			Tel, 
			RecType,
			FunctionCode
        )

        EXEC spa.SetSupremeAgentPermission	@pBaseJson = @pBaseJson,            -- nvarchar(max)
											@pJson = @pAgentPermission,         -- nvarchar(max)
											@pResultJson = @pResultJson OUTPUT, -- nvarchar(max)
											@pErrCode = @pErrCode OUTPUT,       -- int
											@pErrMsg = @pErrMsg OUTPUT;         -- nvarchar(200)

        IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;

		-- update term-ed agent permission of app auth
		BEGIN
			DECLARE @pJsonAppAuth VARCHAR(MAX)
				=   (   SELECT         ap.AgentCodeIn,
									   ap.DialCode,
									   ap.Tel,
									   ap.FunctionCode,
									   @sNow AS CrtTimestamp,
									   'APPAUTH' AS RecType,
									   'T' AS RecStatus,
									   1000000000 AS UpdBy,
									   'U'
						FROM           dbo.SupremeAppAuthSettingDtl aad
							INNER JOIN dbo.SupremeAgentPermission ap
									   ON ap.AgentCodeIn = aad.AppAuthAgentCodeIn
									  AND ap.DialCode = aad.AppAuthDialCode
									  AND ap.Tel = aad.AppAuthTel
									  AND ap.RecStatus = 'A'
							INNER JOIN #sPermissionUpdate pu
									   ON pu.FunctionCode = ap.FunctionCode AND pu.RecStatus = 'T'
						WHERE          aad.RecStatus = 'A'
								   AND aad.AgentCodeIn = @pAgentCodeIn
								   AND aad.DialCode = @pDialCode
								   AND aad.Tel = @pTel
						FOR JSON PATH);
			IF ISNULL( @pJsonAppAuth, '' ) <> ''
			BEGIN
				EXEC spa.SetSupremeAgentPermission @pBaseJson = @pBaseJson,            -- nvarchar(max)
												   @pJson = @pJsonAppAuth,             -- nvarchar(max)
												   @pResultJson = @pResultJson OUTPUT, -- nvarchar(max)
												   @pErrCode = @pErrCode OUTPUT,       -- int
												   @pErrMsg = @pErrMsg OUTPUT;         -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR( @pErrMsg, 16, 1 );
				END;
			END;
		END;

        --Return
        SET @pResultJson =
        (
            SELECT 
				AgentCodeIn, 
				DialCode, 
				Tel, 
				RecType,
				FunctionCode 			
			FROM #sReturnInfo FOR JSON PATH
        )

        IF (@sIsReturnResult = 'Y')
        BEGIN
            SELECT
        		AgentCodeIn, 
				DialCode, 
				Tel, 
				RecType,
				FunctionCode
            FROM #sReturnInfo;
        END;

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
			        
        --Write Log
  		EXEC spa.WriteErrorLog	@sMainCompNo, 
								@sMainCompNo, 
								'DB', 
								'ERROR',
								@sProcedureName, 
								@sErrorMessage, 
								@sRtnCodeLog OUTPUT, 
								@sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH;


    IF OBJECT_ID('tempdb..#sReturnInfo') IS NOT NULL
        DROP TABLE #sReturnInfo;

    IF OBJECT_ID('tempdb..#BaseJsonDataTable') IS NOT NULL
        DROP TABLE #BaseJsonDataTable;

	IF OBJECT_ID('tempdb..#sPermissionChange') IS NOT NULL
        DROP TABLE #sPermissionChange

	IF OBJECT_ID('tempdb..#sPermissionUpdate') IS NOT NULL
        DROP TABLE #sPermissionUpdate


END;
GO
