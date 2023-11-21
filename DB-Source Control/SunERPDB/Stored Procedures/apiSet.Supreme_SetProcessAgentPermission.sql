SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Supreme_SetProcessAgentPermission] (
	@pBaseJson		NVARCHAR(MAX),
	@pAgentCodeIn varchar (14),
	@pDialCode varchar (5),
	@pTel varchar (50),
	@pRecType varchar (20),
	@pPermissionJson	NVARCHAR(MAX),
	@pUpdBy bigint,
	@pResultJson	NVARCHAR(MAX) OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON
    SET XACT_ABORT ON
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED

	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '')
	SET @pDialCode= ISNULL(@pDialCode, '')
	SET @pTel = ISNULL(@pTel, '')
	SET @pRecType = ISNULL(@pRecType, '')
	SET @pUpdBy = ISNULL(@pUpdBy, 0)

    DECLARE
        @sBeginTranCount int = 0,
        @sNow            datetime2 = [dbo].[fnUTC8Now](),
		@sJson			 nvarchar(max),
		@sRecordState varchar(1),
		@sUpdBy BIGINT,

        @sIsReturnResult char(1),
        @sTestMode	     int = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
        @sNonceToken     varchar(64),
		@sAuthByLst      nvarchar(max),
		@sAuthByGUID     uniqueidentifier,
		@sCheckCode varchar (200)

    SET @sBeginTranCount = @@TRANCOUNT
    SELECT @pErrCode = 0 , @pErrMsg = ''


	CREATE TABLE #BaseJsonDataTable
	(
		TestMode       INT,
		NonceToken     VARCHAR(64),
		LastUpdDT      DATETIME2(7),
		IsReturnResult CHAR(1)
		--,AuthByLst      NVARCHAR(MAX)
		, AuthByGUID	   UNIQUEIDENTIFIER
	)


	CREATE TABLE #sAgPerm_RawData(
		FunctionCode varchar (100),
		RecStatus char (1),
	)

	CREATE TABLE #sAgPerm_SetData (
		AgentCodeIn varchar (14),
		DialCode varchar (5),
		Tel varchar (50),
		FunctionCode varchar (100),
		RecType varchar (20),
		RecStatus char (1),
		UpdBy bigint,
		RecordState varchar(1)
	)

	CREATE TABLE #sResultTable_AgPerm(
		AgentCodeIn varchar (14),
		DialCode varchar (5),
		Tel varchar (50),
		RecType varchar (20),
		FunctionCode varchar (100),
	)

	INSERT INTO #BaseJsonDataTable (TestMode, NonceToken, LastUpdDT, IsReturnResult, AuthByGUID)
	SELECT  TestMode, NonceToken, LastUpdDT, IsReturnResult, AuthByGUID
	FROM 
		OPENJSON(@pBaseJson) 
	WITH (			 	  
        TestMode INT '$.TestMode',
        NonceToken VARCHAR(64) '$.NonceToken',
        LastUpdDT DATETIME2(7) '$.LastUpdDT',
        IsReturnResult CHAR(1) '$.IsReturnResult', 
		AuthByGUID UNIQUEIDENTIFIER '$.AuthByGUID'
	);


	INSERT INTO #sAgPerm_RawData
	(
	    FunctionCode,
	    RecStatus
	)
	SELECT 
		FunctionCode,
        RecStatus
	FROM 
	OPENJSON(@pPermissionJson)
	WITH (
		FunctionCode varchar (100) '$.FunctionCode',
		RecStatus char (1) '$.RecStatus'
	)


    BEGIN TRY
        IF @sBeginTranCount = 0 BEGIN
            BEGIN TRAN
        END

        IF EXISTS(SELECT 1 FROM #BaseJsonDataTable b) BEGIN
            SELECT TOP 1 @sIsReturnResult = ISNULL(b.IsReturnResult, 'N'), @sTestMode = ISNULL(b.TestMode, 0), @sNonceToken = ISNULL(b.NonceToken, ''), @sAuthByGUID = AuthByGUID FROM #BaseJsonDataTable b
        END


		/*------------------------------------------------------------------------------------------------------------------------------------------------
			#Validation
		---------------------------------------------------------------------------------------------------------------------------------------------------*/
		IF @pAgentCodeIn = '' OR @pDialCode = '' OR @pTel = '' OR  @pRecType = '' BEGIN
			SET @pErrCode = 70001;
			SET @pErrMsg = N'Please provide AgentCodeIn, DialCode, Tel and RecType.';
			THROW @pErrCode, @pErrMsg, 1;
		END


		IF @pRecType NOT IN ('APPAUTH' , 'AGENT') BEGIN
			SET @pErrCode = 70002;
			SET @pErrMsg = N'RecType should be "APPAUTH" or "AGENT"';
			THROW @pErrCode, @pErrMsg, 1;
		END


	
		/*------------------------------------------------------------------------------------------------------------------------------------------------
			#Update
		---------------------------------------------------------------------------------------------------------------------------------------------------*/
		INSERT INTO #sAgPerm_SetData
		(
		    AgentCodeIn,
		    DialCode,
		    Tel,
		    FunctionCode,
		    RecType,
		    RecStatus,
		    UpdBy,
		    RecordState
		)
		SELECT 
			AgentCodeIn,
			DialCode,
			Tel,
			rawData.FunctionCode,
			RecType,
			RecStatus = rawData.RecStatus,
			UpdBy = @pUpdBy,
			RecordState = 'U'
		FROM	#sAgPerm_RawData AS rawData
		INNER JOIN dbo.SupremeAgentPermission AS sap ON sap.FunctionCode =  rawData.FunctionCode 
		WHERE sap.AgentCodeIn = @pAgentCodeIn AND sap.DialCode = @pDialCode AND sap.Tel = @pTel AND sap.RecType = @pRecType


		/*------------------------------------------------------------------------------------------------------------------------------------------------
			#insert
		---------------------------------------------------------------------------------------------------------------------------------------------------*/

		IF @pAgentCodeIn <> '' AND @pDialCode <> '' AND @pTel <> '' AND @pRecType <> ''
			AND EXISTS (		
				SELECT 1 FROM	#sAgPerm_RawData AS rawData
				INNER JOIN dbo.SupremePermission AS sp ON sp.FunctionCode = rawData.FunctionCode
				AND NOT EXISTS (
					SELECT 1 FROM dbo.SupremeAgentPermission AS sap 
					WHERE sap.AgentCodeIn = @pAgentCodeIn AND sap.DialCode = @pDialCode AND sap.Tel = @pTel AND sap.RecType = @pRecType
					AND sap.FunctionCode = rawData.FunctionCode
				)
		) BEGIN
			INSERT INTO #sAgPerm_SetData
			(
				AgentCodeIn,
				DialCode,
				Tel,
				FunctionCode,
				RecType,
				RecStatus,
				UpdBy,
				RecordState
			)
			SELECT 
				@pAgentCodeIn,
				@pDialCode,
				@pTel,
				FunctionCode = rawData.FunctionCode,
				@pRecType,
				RecStatus = rawData.RecStatus,
				UpdBy = @pUpdBy,
				RecordState = 'I'
			FROM	#sAgPerm_RawData AS rawData
			INNER JOIN dbo.SupremePermission AS sp ON sp.FunctionCode = rawData.FunctionCode
			AND NOT EXISTS (
				SELECT 1 FROM dbo.SupremeAgentPermission AS sap 
				WHERE sap.AgentCodeIn = @pAgentCodeIn AND sap.DialCode = @pDialCode AND sap.Tel = @pTel AND sap.RecType = @pRecType
				AND sap.FunctionCode = rawData.FunctionCode
			)
		
		END


		IF EXISTS (SELECT 1 FROM #sAgPerm_SetData AS sapsd) BEGIN
				SET @sJson = ''
				SET @sJson =
				(SELECT 
					AgentCodeIn,
                    DialCode,
                    Tel,
                    FunctionCode,
                    RecType,
                    RecStatus,
                    UpdBy,
                    RecordState 
				FROM #sAgPerm_SetData
						  FOR JSON PATH, INCLUDE_NULL_VALUES);

				EXEC spa.SetSupremeAgentPermission  @pBaseJson =@pBaseJson,                   -- nvarchar(max)
			                        @pJson = @sJson,                       -- nvarchar(max)
			                        @pResultJson = @pResultJson OUTPUT, -- nvarchar(max)
			                        @pErrCode = @pErrCode OUTPUT,       -- int
			                        @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(200)
		END


		------------------------------------------------------------------------------------------------------------------------------------------------
		INSERT INTO #sResultTable_AgPerm
			(AgentCodeIn, DialCode, Tel, RecType, FunctionCode)
		SELECT 
			AgentCodeIn, DialCode, Tel, RecType, FunctionCode
		FROM
			OPENJSON(@pResultJson)
		WITH (
			AgentCodeIn varchar (14) '$.AgentCodeIn',
			DialCode varchar (5) '$.DialCode',
			Tel varchar (50) '$.Tel',
			RecType varchar (20) '$.RecType',
			FunctionCode varchar (100) '$.FunctionCode'
		)

		SET @pResultJson = (SELECT 
			AgentCodeIn, DialCode, Tel, RecType, FunctionCode
		FROM #sResultTable_AgPerm FOR JSON PATH)

        IF @sIsReturnResult = 'Y' BEGIN
            SELECT 
				AgentCodeIn, DialCode, Tel, RecType, FunctionCode 
			FROM #sResultTable_AgPerm
        END

        IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0 BEGIN
            IF @sTestMode = 1 BEGIN
                ROLLBACK
            END
            ELSE BEGIN
                COMMIT
            END
        END

    END TRY
    BEGIN CATCH
        DECLARE
            @sErrorNum int,
            @sCatchErrorMessage nvarchar(4000),
            @xstate int,
            @sProcedureName varchar(100),
            @sRtnCodeLog int,
            @sErrMessageLog nvarchar(4000)

        SET @sErrorNum = ERROR_NUMBER()
        SET @sCatchErrorMessage = ERROR_MESSAGE()
        SET @xstate = XACT_STATE()
        SET @sProcedureName = OBJECT_NAME(@@PROCID)

        IF ISNULL(@pErrCode, 0) = 0 BEGIN
            SET @pErrCode = @sErrorNum
        END

        IF @pErrMsg = '' BEGIN
            SET @pErrMsg = @sCatchErrorMessage
        END

        IF @sBeginTranCount = 0 BEGIN
            IF @xstate <> 0 BEGIN
                ROLLBACK
            END

			--ErrorMsg Handling
			SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage)
			IF (@pErrCode > 50000 AND @sErrorNum <> 50000)SET @pErrCode = @sErrorNum
			EXEC [GM].util.SetErrMsg
					@pErrCode = @pErrCode,			-- int
					@pErrMsg = @pErrMsg OUTPUT		-- nvarchar(400)

            -- Write Log
            EXEC spa.WriteErrorLog  0, 0, 'DB', 'ERROR', @sProcedureName,  @pErrMsg,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END
        ELSE
            THROW

    END CATCH

    DROP TABLE IF EXISTS #sResultTable_AgPerm
    DROP TABLE IF EXISTS #BaseJsonDataTable
    DROP TABLE IF EXISTS #sAgPerm_RawData
	DROP TABLE IF EXISTS #sAgPerm_SetData
END
GO
