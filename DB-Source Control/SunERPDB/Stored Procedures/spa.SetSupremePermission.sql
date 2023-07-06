SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSupremePermission]
/*
	Description:
	************
	This SP is used to insert or update dbo.SupremePermission

	Remarks: 
	********
	

	*/
	@pBaseJson        nvarchar(max),
    @pJson            nvarchar(max),
    @pResultJson      nvarchar(max) OUTPUT,
    @pErrCode         int = 0 OUTPUT,
    @pErrMsg          nvarchar(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON
    SET XACT_ABORT ON
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED

	
	 DECLARE
        @sBeginTranCount int = 0,
		@sThisTableName      varchar(50) = 'SupremePermission',
        @sIsReturnResult char(1),
		@sMainCompNo		INT = 95,
		@sLoopStart				INT = 1,
        @sTestMode	     int = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
        @sNonceToken     varchar(64)

   

    DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64),
		IsReturnResult CHAR(1)
	);

	DECLARE @vDataSet_SetSupremePermission TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		FunctionCode		VARCHAR(100),
		FeatureName			NVARCHAR(50),
		SeqNo				INT,
		IsDefaultPermission	CHAR(1),
		IsDefaultAuthPermission CHAR(1),
		IsAgentUsed				CHAR(1),
		IsAgentShortCutConfig	CHAR(1),
		IsAgentAlwaysShow		CHAR(1),
		IsAdminConfig			CHAR(1),
		IsAgentConfig			CHAR(1),
		IsGamblerConfig			CHAR(1),
		IsReferrerConfig		CHAR(1),
		IsAdminUsed				CHAR(1),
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



	INSERT INTO @vDataSet_SetSupremePermission
	(
		FunctionCode,
		FeatureName,
		SeqNo,
		IsDefaultPermission,
		IsDefaultAuthPermission,
		IsAgentUsed,
		IsAgentShortCutConfig,
		IsAgentAlwaysShow,
		IsAdminConfig,
		IsAgentConfig,
		IsGamblerConfig,
		IsReferrerConfig,
		IsAdminUsed,
	    RecordState
	)
	SELECT
	FunctionCode,
	FeatureName,
	SeqNo,
	IsDefaultPermission,
	IsDefaultAuthPermission,
	IsAgentUsed,
	IsAgentShortCutConfig,
	IsAgentAlwaysShow,
	IsAdminConfig,
	IsAgentConfig,
	IsGamblerConfig,
	IsReferrerConfig,
	IsAdminUsed,
	RecordState
	FROM OPENJSON(@pJson) WITH (
		
		FunctionCode			VARCHAR(100) '$.FunctionCode',
		FeatureName				NVARCHAR(50) '$.FeatureName',
		SeqNo					INT		'$.SeqNo',
		IsDefaultPermission		CHAR(1) '$.IsDefaultPermission',
		IsDefaultAuthPermission CHAR(1) '$.IsDefaultAuthPermission',
		IsAgentUsed				CHAR(1) '$.IsAgentUsed',
		IsAgentShortCutConfig	CHAR(1) '$.IsAgentShortCutConfig',
		IsAgentAlwaysShow		CHAR(1) '$.IsAgentAlwaysShow',
		IsAdminConfig			CHAR(1) '$.IsAdminConfig',
		IsAgentConfig			CHAR(1) '$.IsAgentConfig',
		IsGamblerConfig			CHAR(1) '$.IsGamblerConfig',
		IsReferrerConfig		CHAR(1) '$.IsReferrerConfig',
		IsAdminUsed				CHAR(1) '$.IsAdminUsed',
		RecordState				VARCHAR(1)	'$.RecordState'
	)

	
	SET @sBeginTranCount = @@TRANCOUNT
    SELECT @pErrCode = 0 , @pErrMsg = ''


	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetSupremePermission))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetSupremePermission WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					
					INSERT INTO dbo.SupremePermission
					(
					    FunctionCode,
						FeatureName,
						SeqNo,
						IsDefaultPermission,
						IsDefaultAuthPermission,
						IsAgentUsed,
						IsAgentShortCutConfig,
						IsAgentAlwaysShow,
						IsAdminConfig,
						IsAgentConfig,
						IsGamblerConfig,
						IsReferrerConfig,
						IsAdminUsed
					)
					SELECT
						FunctionCode,
						FeatureName,
						SeqNo,
						IsDefaultPermission,
						IsDefaultAuthPermission,
						IsAgentUsed,
						IsAgentShortCutConfig,
						IsAgentAlwaysShow,
						IsAdminConfig,
						IsAgentConfig,
						IsGamblerConfig,
						IsReferrerConfig,
						IsAdminUsed

					FROM
						@vDataSet_SetSupremePermission
					WHERE 
						wRowNum = @sLoopStart


				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetSupremePermission where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						tc
					SET
						
						FeatureName = tmp.FeatureName,
						SeqNo= tmp.SeqNo,
						IsDefaultPermission = tmp.IsDefaultPermission,
						IsDefaultAuthPermission = tmp.IsDefaultAuthPermission,
						IsAgentUsed = tmp.IsAgentUsed,
						IsAgentShortCutConfig = tmp.IsAgentShortCutConfig,
						IsAgentAlwaysShow = tmp.IsAgentAlwaysShow,
						IsAdminConfig = tmp.IsAdminConfig,
						IsAgentConfig = tmp.IsAgentConfig,
						IsGamblerConfig = tmp.IsGamblerConfig,
						IsReferrerConfig = tmp.IsReferrerConfig,
						IsAdminUsed = tmp.IsAdminUsed
					FROM dbo.SupremePermission tc
					INNER JOIN @vDataSet_SetSupremePermission tmp 
						ON tmp.FunctionCode = tc.FunctionCode
					WHERE tmp.wRowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetSupremePermission where wRowNum = @sLoopStart) = 'D' BEGIN
											
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1

			END


		SET @pResultJson = (SELECT FunctionCode FROM @vDataSet_SetSupremePermission FOR JSON PATH)
		-- Return RowID affected
		IF (@sIsReturnResult = 'Y') BEGIN
			SELECT
        		FunctionCode
			FROM @vDataSet_SetSupremePermission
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
  		EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH





END
GO
