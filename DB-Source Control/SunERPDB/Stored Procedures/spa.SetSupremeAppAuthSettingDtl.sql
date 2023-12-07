SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSupremeAppAuthSettingDtl]
/*
	Description:
	************
	This SP is used to insert or update dbo.SupremePermission

	Remarks: 
	********
	

	*/
	@pBaseJson        NVARCHAR(max),
    @pJson            NVARCHAR(max),
    @pErrCode         INT = 0 OUTPUT,
    @pErrMsg          NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON
    SET XACT_ABORT ON
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED

	
	 DECLARE
        @sBeginTranCount		INT = 0,
		@sThisTableName			VARCHAR(50) = 'SupremeAppAuthSettingDtl',
        @sIsReturnResult		CHAR(1),
		@sMainCompNo			INT = 95,
		@sLoopStart				INT = 1,
        @sTestMode				INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
        @sNonceToken			VARCHAR(64),
		@sNow					DATETIME2(7) = dbo.fnUTC8Now()

   

    DECLARE @BaseJsonDataTable TABLE(
		TestMode		INT, 
		NonceToken		VARCHAR(64),
		IsReturnResult	CHAR(1)
	);

	DECLARE @vDataSet_SetSupremeAppAuthSettingDtl TABLE(
		RowNum				BIGINT IDENTITY(1, 1) PRIMARY KEY,
		AppAuthAgentCodeIn	VARCHAR(14), 
		AppAuthDialCode		VARCHAR(5), 
		AppAuthTel			VARCHAR(50), 
		AgentCodeIn			VARCHAR(14), 
		DialCode			VARCHAR(5), 
		Tel					VARCHAR(50), 
		RecStatus			CHAR(1), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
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
		TestMode		INT				'$.TestMode', 
		NonceToken		VARCHAR(64)		'$.NonceToken',
		IsReturnResult  CHAR(1)			'$.IsReturnResult'
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, ''),
			@sIsReturnResult = ISNULL(b.IsReturnResult, 'N')
		FROM @BaseJsonDataTable b
	END



	INSERT INTO @vDataSet_SetSupremeAppAuthSettingDtl
	(
	    AppAuthAgentCodeIn,
	    AppAuthDialCode,
	    AppAuthTel,
	    AgentCodeIn,
	    DialCode,
	    Tel,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		AppAuthAgentCodeIn,
        AppAuthDialCode,
        AppAuthTel,
        AgentCodeIn,
        DialCode,
        Tel,
        RecStatus,
        UpdBy,
        UpdDT,
        RecordState
	FROM OPENJSON(@pJson) WITH (
		AppAuthAgentCodeIn	VARCHAR(14)		'$.AppAuthAgentCodeIn', 
		AppAuthDialCode		VARCHAR(5)		'$.AppAuthDialCode', 
		AppAuthTel			VARCHAR(50)		'$.AppAuthTel', 
		AgentCodeIn			VARCHAR(14)		'$.AgentCodeIn', 
		DialCode			VARCHAR(5)		'$.DialCode', 
		Tel					VARCHAR(50)		'$.Tel',
		RecStatus			CHAR(1)			'$.RecStatus', 
		UpdBy				BIGINT			'$.UpdBy', 
		UpdDT				DATETIME2(7)	'$.UpdDT',
		RecordState			VARCHAR(1)		'$.RecordState'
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetSupremeAppAuthSettingDtl))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetSupremeAppAuthSettingDtl WHERE RowNum = @sLoopStart) = 'I' BEGIN
								
					
					INSERT INTO dbo.SupremeAppAuthSettingDtl
					(
					    AppAuthAgentCodeIn,
					    AppAuthDialCode,
					    AppAuthTel,
					    AgentCodeIn,
					    DialCode,
					    Tel,
					    RecStatus,
					    UpdBy,
					    UpdDT
					)
					SELECT 
                        AppAuthAgentCodeIn,
                        AppAuthDialCode,
                        AppAuthTel,
                        AgentCodeIn,
                        DialCode,
                        Tel,
                        RecStatus,
                        ISNULL(UpdBy, 1000000000) AS UpdBy,
                        @sNow AS UpdDT
					FROM
						@vDataSet_SetSupremeAppAuthSettingDtl
					WHERE 
						RowNum = @sLoopStart


				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetSupremeAppAuthSettingDtl where RowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						saasd
					SET
						saasd.AgentCodeIn = tmp.AgentCodeIn, 
						saasd.DialCode = tmp.DialCode, 
						saasd.Tel = tmp.Tel, 
						saasd.RecStatus = tmp.RecStatus, 
						saasd.UpdBy = ISNULL(tmp.UpdBy, 1000000000), 
						saasd.UpdDT = @sNow
					FROM dbo.SupremeAppAuthSettingDtl saasd
					INNER JOIN @vDataSet_SetSupremeAppAuthSettingDtl tmp 
						ON tmp.AppAuthAgentCodeIn = saasd.AppAuthAgentCodeIn
						AND tmp.AppAuthDialCode = saasd.AppAuthDialCode
						AND tmp.AppAuthTel = saasd.AppAuthTel
					WHERE tmp.RowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetSupremeAppAuthSettingDtl where RowNum = @sLoopStart) = 'D' BEGIN
											
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1

			END


		-- Return RowID affected
		IF (@sIsReturnResult = 'Y') BEGIN
			SELECT
				DISTINCT
        		AppAuthAgentCodeIn,
				AppAuthDialCode,
				AppAuthTel,
				AgentCodeIn,
				DialCode,
				Tel
			FROM @vDataSet_SetSupremeAppAuthSettingDtl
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
