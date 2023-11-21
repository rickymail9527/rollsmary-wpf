SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetFinAppTermsDtl]
	@pBaseJson		NVARCHAR(MAX),
    @pJson			NVARCHAR(MAX),    	  
	@pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT ,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	/*
		DECLARE @pErrCode INT,
				@pErrMsg NVARCHAR(200);
		EXEC spa.SetFinAppTermsDtl @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
								@pJson = N'[{"RowID": 0,"FinAppTermsRid": 1,"LangCode": "zh-TW","TermsValue": "Test 123","UpdBy": 1000000124,"RecordState": "I"}]',
								@pMainCompNo = 10,
								@pIsReturnRID = 'Y',
								@pErrCode = @pErrCode OUTPUT,
								@pErrMsg = @pErrMsg OUTPUT

		DECLARE @sResult TABLE(
			RowID BIGINT
		)
	*/

	DECLARE 
		@sBeginTranCount		INT = 0,
		@sThisTableName			VARCHAR(50) = 'FinAppTermsDtl', -- For RowID
		@sRowID					BIGINT = 0,
		@sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	
	DECLARE @vDataSet_SetFinAppTermsDtl TABLE
	(
		wRowNum				BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		FinAppTermsRid		BIGINT,
		LangCode			VARCHAR(10), 
		TermsValue			NVARCHAR(MAX), 		
		UpdBy				BIGINT,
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
		NonceToken	VARCHAR(64)	'$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END

	INSERT INTO @vDataSet_SetFinAppTermsDtl
	(
	    RowID,
	    FinAppTermsRid,
	    LangCode,
	    TermsValue,
		UpdBy,
		RecordState
	)
	SELECT 
		RowID,
        FinAppTermsRid,
        LangCode,
        TermsValue,
        UpdBy,
        RecordState
	FROM OPENJSON(@pJson) 		
	WITH (
		RowID			BIGINT			'$.RowID', 
		FinAppTermsRid	BIGINT			'$.FinAppTermsRid',
		LangCode		VARCHAR(10)		'$.LangCode',
		TermsValue		NVARCHAR(MAX)	'$.TermsValue',
		UpdBy			BIGINT			'$.UpdBy',
		RecordState		VARCHAR(1)		'$.RecordState'
	);
	

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		SET @sLoopStart = 1
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetFinAppTermsDtl))
		BEGIN
			IF (SELECT RecordState FROM @vDataSet_SetFinAppTermsDtl WHERE wRowNum = @sLoopStart) = 'I' BEGIN								
					
				INSERT INTO dbo.FinAppTermsDtl
				(
					FinAppTermsRid,
					LangCode,
					TermsValue,
					UpdBy,
					UpdDT
				)
				SELECT
                    FinAppTermsRid,
					LangCode,
                    TermsValue,
                    UpdBy,                       
					@sUpdDt AS UpdDT
				FROM
					@vDataSet_SetFinAppTermsDtl
				WHERE 
					wRowNum = @sLoopStart

			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetFinAppTermsDtl where wRowNum = @sLoopStart) = 'U' BEGIN
				UPDATE 
					fatd
				SET
					LangCode = tmp.LangCode,
					TermsValue = tmp.TermsValue,
					UpdBy = tmp.UpdBy,
					UpdDt = @sUpdDt
				FROM dbo.FinAppTermsDtl fatd
				INNER JOIN @vDataSet_SetFinAppTermsDtl tmp 
					ON tmp.wRowNum = @sLoopStart 
					AND tmp.RowID = fatd.RowID
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetFinAppTermsDtl where wRowNum = @sLoopStart) = 'D' BEGIN
				SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
			END

			Set @sLoopStart = @sLoopStart + 1

		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetFinAppTermsDtl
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
