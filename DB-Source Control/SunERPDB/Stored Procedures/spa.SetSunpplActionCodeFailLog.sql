SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetSunpplActionCodeFailLog]

	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	
	-- created on 13/02/2020
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount	INT = 0,
			@sLoopStart			INT = 1,
			@sRefNo				VARCHAR(15) = '', --  added on 30/01/2020
			@sThisTableName		VARCHAR(50) = 'SunpplActionCodeFailLog', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)

	--SELECT @sRowID
	--RETURN

	CREATE TABLE #sDataSet_SetSunpplActionCodeFailLog(
			RowNum INT,
			RowID BIGINT, 
			CrtTimestamp datetime2(7),
			UsrRID  BIGINT,
			LockType VARCHAR(30),
			UpdBy bigint,
			RecordState VARCHAR(1)
	)

	CREATE TABLE #baseInputDatatable(
			TestMode INT, 
			NonceToken VARCHAR(64)
	)

	INSERT INTO #baseInputDatatable(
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

	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b
		END
		INSERT INTO #sDataSet_SetSunpplActionCodeFailLog (
				RowNum,
				RowID,
				CrtTimestamp,
				UsrRID,
				LockType,
				UpdBy,
				RecordState
		)
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
				RowID,
				CrtTimestamp,
				UsrRID,
				LockType,
				UpdBy,
				RecordState
        FROM OPENJSON(@pJson) WITH (
			RowID			    BIGINT '$.RowID',
			CrtTimestamp        DATETIME2(7) '$.CrtTimestamp',
			UsrRID				BIGINT '$.UsrRID',
			LockType			VARCHAR(30) '$.LockType',
			UpdBy			    BIGINT '$.UpdBy',
			RecordState		    VARCHAR(1) '$.RecordState'
		)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetSunpplActionCodeFailLog))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetSunpplActionCodeFailLog WHERE RowNum = @sLoopStart) = 'I' BEGIN
	
					INSERT INTO dbo.SunpplActionCodeFailLog
					(
					    CrtTimestamp,
						UsrRID,
						LockType,
						UpdBy
					)
					SELECT
						GETDATE(),
						UsrRID,
						LockType,
						UpdBy
					FROM
						 #sDataSet_SetSunpplActionCodeFailLog AS sdssr
					WHERE 
						RowNum = @sLoopStart

				    UPDATE #sDataSet_SetSunpplActionCodeFailLog SET RowID = @sRowID WHERE RowNum = @sLoopStart

				END

				SET @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID			
			FROM #sDataSet_SetSunpplActionCodeFailLog		
		END
		

       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;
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
	
		
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL
        DROP TABLE #baseInputDatatable;

	IF OBJECT_ID('tempdb..#sDataSet_SetSunpplActionCodeFailLog') IS NOT NULL
        DROP TABLE #sDataSet_SetSunpplActionCodeFailLog;
END
GO
