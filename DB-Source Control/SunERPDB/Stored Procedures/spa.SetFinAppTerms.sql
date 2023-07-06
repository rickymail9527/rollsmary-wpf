SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetFinAppTerms]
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
		EXEC spa.SetFinAppTerms @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
								@pJson = N'[{"RowID": 0,"TermsVer": 1,"RecStatus": "A", "TermType": "APP_LOGIN_MAC","IsConfirm": "N","UpdBy": 1000000124,"RecordState": "I"}]',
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
		@sThisTableName			VARCHAR(50) = 'FinAppTerms', -- For RowID
		@sRowID					BIGINT = 0,
		@sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	
	DECLARE @vDataSet_SetFinAppTerms TABLE
	(
		wRowNum         BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID			BIGINT, 
		TermsVer		INT,
		RecStatus		CHAR(1),
		TermType		VARCHAR(30),
		IsConfirm		CHAR(1),		
		UpdBy			BIGINT,
		RecordState		VARCHAR(1)		
	); 
	
    CREATE TABLE #sResultTable_SetFinAppTerms
    (
        RowID BIGINT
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

	INSERT INTO @vDataSet_SetFinAppTerms
	(
	    RowID,
	    TermsVer,
	    RecStatus,
		TermType,
	    IsConfirm,
		UpdBy,
		RecordState
	)
	SELECT 
		RowID,
        TermsVer,
        RecStatus,
		TermType,
        IsConfirm,
		UpdBy,
		RecordState
	FROM OPENJSON(@pJson) 		
	WITH (
		RowID			BIGINT			'$.RowID', 
		TermsVer		INT				'$.TermsVer',
		RecStatus		CHAR(1)			'$.RecStatus', 
		TermType		VARCHAR(30)		'$.TermType', 
		IsConfirm		CHAR(1)			'$.IsConfirm',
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetFinAppTerms))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetFinAppTerms WHERE wRowNum = @sLoopStart) = 'I' BEGIN								
					
					INSERT INTO dbo.FinAppTerms
					(
					    TermsVer,
					    CrtTimestamp,
					    RecStatus,
						TermType,
					    IsConfirm,
					    UpdBy,
					    UpdDT
					)
					OUTPUT Inserted.RowID
					INTO #sResultTable_SetFinAppTerms
					SELECT
                        TermsVer,
						@sUpdDt AS CrtTimestamp,
                        RecStatus,
						ISNULL(TermType, 'APP_LOGIN_MACAU'),
                        IsConfirm,
                        UpdBy,                       
						@sUpdDt AS UpdDT
					FROM
						@vDataSet_SetFinAppTerms
					WHERE 
						wRowNum = @sLoopStart
						AND RecordState = 'I'
				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetFinAppTerms where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						fat
					SET
					    RecStatus = tmp.RecStatus,
						IsConfirm = tmp.IsConfirm,
						UpdBy = tmp.UpdBy,
						UpdDt = @sUpdDt
					OUTPUT tmp.RowID
					INTO #sResultTable_SetFinAppTerms
					FROM dbo.FinAppTerms fat
					INNER JOIN @vDataSet_SetFinAppTerms tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = fat.RowID
					WHERE tmp.RecordState = 'U'
				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetFinAppTerms where wRowNum = @sLoopStart) = 'D' BEGIN
											
					UPDATE 
						fat
					SET
						RecStatus = 'T',
						UpdBy = tmp.UpdBy,
						UpdDt = @sUpdDt						
					OUTPUT tmp.RowID
					INTO #sResultTable_SetFinAppTerms
					FROM dbo.FinAppTerms fat
						INNER JOIN @vDataSet_SetFinAppTerms tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = fat.RowID
					WHERE tmp.RecordState = 'D'
				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM #sResultTable_SetFinAppTerms AS srtsfat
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

	DROP TABLE IF EXISTS #

END









GO
