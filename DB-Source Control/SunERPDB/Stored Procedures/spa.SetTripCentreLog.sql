SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTripCentreLog]
/*
	Description:
	************
	This SP is used to insert or update dbo.TripCentreLog

	Remarks: 
	********
	

	*/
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
	DECLARE 
	@sBeginTranCount		INT = 0,
	@sThisTableName			VARCHAR(50) = 'TripCentreLog', -- For RowID
	@sRowID					BIGINT = 0,
    @sLoopStart				INT = 1,
	@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetTripCentreLog TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		TripCentreRID		BIGINT,
		RefTable			VARCHAR(50),
		RefRID				BIGINT,
		RecType				VARCHAR(10),
		ItemNameDisplay		NVARCHAR(50),
		OldContent			nvarchar(2000),
		NewContent			nvarchar(2000),
		CrtTimestamp		DATETIME2(7),
		RecSource			VARCHAR(20),
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	);
	--SELECT
 --       RowID
	--FROM @vDataSet_SetTripCentreLog
	--RETURN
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
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END



	INSERT INTO @vDataSet_SetTripCentreLog
	(
	    RowID, 
		TripCentreRID,
		RefTable,
		RefRID,
		RecType,
		ItemNameDisplay,
		OldContent,
		NewContent,
		CrtTimestamp,
		RecSource,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID, 
		TripCentreRID,
		RefTable,
		RefRID,
		RecType,
		ItemNameDisplay,
		OldContent,
		NewContent,
		CrtTimestamp,
		RecSource,
	    UpdBy,
	    UpdDT,
	    RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID BIGINT '$.RowID',
		TripCentreRID	BIGINT	 '$.TripCentreRID',
		RefTable	VARCHAR(50)	'$.RefTable',
		RefRID	BIGINT	'$.RefRID',
		RecType		VARCHAR(10) 	'$.RecType',
		ItemNameDisplay	NVARCHAR(50)	'$.ItemNameDisplay',
		OldContent		NVARCHAR(2000)	'$.OldContent',
		NewContent		NVARCHAR(2000)  '$.NewContent',
		CrtTimestamp	DATETIME2(7)	'$.CrtTimestamp',
		RecSource	VARCHAR(20)	'$.RecSource',
		UpdBy	BIGINT	'$.UpdBy',
		UpdDT	DATETIME2(7)	'$.UpdDT',
		RecordState	VARCHAR(1)	'$.RecordState'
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetTripCentreLog))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetTripCentreLog WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					INSERT INTO dbo.TripCentreLog
					(
					    RowID, 
						TripCentreRID,
						RefTable,
						RefRID,
						RecType,
						ItemNameDisplay,
						OldContent,
						NewContent,
						CrtTimestamp,
						RecSource,
						UpdBy,
						UpdDT
					)
					SELECT
						@sRowID,
					    TripCentreRID,
						RefTable,
						RefRID,
						RecType,
						ItemNameDisplay,
						OldContent,
						NewContent,
						@sUpdDT AS CrtTimestamp,
						RecSource,
						UpdBy,
						@sUpdDT AS UpdDT

					FROM
						@vDataSet_SetTripCentreLog
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetTripCentreLog SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetTripCentreLog where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						tc
					SET	
						UpdBy = tmp.UpdBy,
						UpdDT = @sUpdDT

					FROM dbo.TripCentreLog tc
					INNER JOIN @vDataSet_SetTripCentreLog tmp 
						ON tmp.RowID = tc.RowID
					WHERE tmp.wRowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetTripCentreLog where wRowNum = @sLoopStart) = 'D' BEGIN						
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetTripCentreLog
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
