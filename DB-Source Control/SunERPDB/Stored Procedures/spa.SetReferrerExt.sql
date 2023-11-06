SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetReferrerExt]
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
		DECLARE @pErrCode INT,
				@pErrMsg NVARCHAR(200);
		EXEC spa.SetReferrerExt @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
								@pJson = N'[{"RowID":0,"ReferrerProfileRID":"10000000010000","ExtType":"LINE","ExtValue":"12365444","UpdBy":1000000000,"UpdDT":"2020-11-12T08:17:45.3981281","RecordState":"I"}]',
								@pMainCompNo = 10,
								@pIsReturnRID = 'Y',
								@pErrCode = @pErrCode OUTPUT,
								@pErrMsg = @pErrMsg OUTPUT

		DECLARE @sResult TABLE(
			RowID BIGINT
		)
	*/

	DECLARE 
		@sBeginTranCount		INT				= 0,
		@sThisTableName			VARCHAR(50)		= 'ReferrerExt', -- For RowID
		@sRowID					BIGINT			= 0,
		@sLoopStart				INT				= 1,
		@sUpdDt					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sTestMode				INT				= 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetReferrerExt TABLE(
		RowNum				BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		ReferrerProfileRID	BIGINT,
		ExtType				VARCHAR(30), 
		ExtValue			NVARCHAR(200), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	);

	-- insert baseJson and Json into temp tables 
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
		TestMode	INT			'$.TestMode', 
		NonceToken	VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END

	INSERT INTO @vDataSet_SetReferrerExt
	(
	    RowID,
	    ReferrerProfileRID,
	    ExtType,
	    ExtValue,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT 
		RowID,
        ReferrerProfileRID,
        ExtType,
        ExtValue,
        UpdBy,
        UpdDT,
        RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID				BIGINT			'$.RowID', 
		ReferrerProfileRID	BIGINT			'$.ReferrerProfileRID',
		ExtType				VARCHAR(30)		'$.ExtType', 
		ExtValue			NVARCHAR(200)	'$.ExtValue', 
		UpdBy				BIGINT			'$.UpdBy', 
		UpdDT				DATETIME2(7)	'$.UpdDT',
		RecordState			VARCHAR(1)		'$.RecordState'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		SET @sLoopStart = 1
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetReferrerExt))
		BEGIN
			IF (SELECT RecordState FROM @vDataSet_SetReferrerExt WHERE RowNum = @sLoopStart) = 'I' 
			BEGIN								
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				INSERT INTO dbo.ReferrerExt
				(
				    RowID,
				    ReferrerProfileRID,
				    CrtTimestamp,
				    ExtType,
				    ExtValue,
				    UpdBy,
				    UpdDT
				)
				SELECT 
                    @sRowID,
                    vdssre.ReferrerProfileRID,
					@sUpdDt AS CrtTimestamp,                    
                    vdssre.ExtType,
                    vdssre.ExtValue,
                    vdssre.UpdBy,                    
                    @sUpdDt AS UpdDT
				FROM @vDataSet_SetReferrerExt vdssre
				WHERE RowNum = @sLoopStart

				UPDATE @vDataSet_SetReferrerExt SET RowID = @sRowID WHERE RowNum = @sLoopStart
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetReferrerExt where RowNum = @sLoopStart) = 'U' 
			BEGIN
				UPDATE 
					re
				SET
					re.ExtType = tmp.ExtType, 
					re.ExtValue = tmp.ExtValue, 
					re.UpdBy = tmp.UpdBy,
					re.UpdDT = @sUpdDt
				FROM dbo.ReferrerExt re
				INNER JOIN @vDataSet_SetReferrerExt tmp 
					ON tmp.RowNum = @sLoopStart 
					AND tmp.RowID = re.RowID
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetReferrerExt where RowNum = @sLoopStart) = 'D' 
			BEGIN											
				DELETE re
				FROM dbo.ReferrerExt re
				INNER JOIN @vDataSet_SetReferrerExt tmp 
				ON tmp.RowID = re.RowID
			END

			Set @sLoopStart = @sLoopStart + 1
		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetReferrerExt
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
  			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH
END
GO
