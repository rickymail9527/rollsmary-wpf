SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetPersonProfileExt]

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
			@sThisTableName		VARCHAR(50) = 'PersonProfileExt', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)

	CREATE TABLE #sDataSet_SetPersonProfileExt(
			RowNum              INT,
			RowID               BIGINT,
			PersonProfileRID    BIGINT,
			ExtType             VARCHAR(30),
			ItemCode            NVARCHAR(200),
    		ExtValue            NVARCHAR(200),
			RecStatus           CHAR(1),
			UpdBy               BIGINT,
			UpdDt               DATETIME2(7),
			CrtBy               BIGINT,
			CrtTimestamp        DATETIME2(7),
			RecordState         VARCHAR(1)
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
		INSERT INTO #sDataSet_SetPersonProfileExt (
				RowNum,
			    RowID,
			    PersonProfileRID,
			    ExtType,
				ItemCode,
			    ExtValue,
			    RecStatus,
			    UpdBy,
			    UpdDt,
			    CrtBy,
			    CrtTimestamp,
			    RecordState
		)
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
				RowID, 
			    PersonProfileRID,
			    ExtType,
				ItemCode,
			    ExtValue,
			    RecStatus,
			    UpdBy,
			    UpdDt,
			    CrtBy,
			    CrtTimestamp,
			    RecordState
        FROM OPENJSON(@pJson) WITH (
			RowID			    BIGINT  '$.RowID',
			PersonProfileRID    BIGINT '$.PersonProfileRID',
			ExtType             VARCHAR(30) '$.ExtType',
			ItemCode            NVARCHAR(200) '$.ItemCode',
			ExtValue		    NVARCHAR(200) '$.ExtValue', 
			RecStatus           CHAR(1) '$.RecStatus',
			UpdBy	            BIGINT '$.UpdBy',
			UpdDt			    DATETIME2(7) '$.UpdDt',
			CrtBy               BIGINT '$.CrtBy',
			CrtTimestamp        DATETIME2(7) '$.CrtTimestamp',
			RecordState         VARCHAR(1) '$.RecordState'
		)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetPersonProfileExt AS sdssppe))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetPersonProfileExt AS sdssppe WHERE RowNum = @sLoopStart) = 'I' BEGIN

					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PersonProfileExt
					(
					    RowID, 
						PersonProfileRID,
						ExtType,
						ItemCode,
						ExtValue,
						RecStatus,
						UpdBy,
						UpdDt,
						CrtBy,
						CrtTimestamp
					)
					SELECT
						@sRowID,
						PersonProfileRID,
						ExtType,
						ItemCode,
						ExtValue,
						RecStatus,
						UpdBy,
						@sUpdDt,
						CrtBy,
						@sUpdDt
					FROM
						#sDataSet_SetPersonProfileExt AS sdssppe
					WHERE 
						RowNum = @sLoopStart

				    UPDATE #sDataSet_SetPersonProfileExt SET RowID = @sRowID WHERE RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPersonProfileExt AS sdssppe WHERE RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						ppe
					SET
						ItemCode = tmp.ItemCode,
						ExtValue = tmp.ExtValue,
					    RecStatus = tmp.RecStatus,
					    UpdDT = @sUpdDt,
					    UpdBy = tmp.UpdBy
						
					FROM dbo.PersonProfileExt AS ppe
					INNER JOIN #sDataSet_SetPersonProfileExt AS tmp
						ON tmp.RowID = ppe.RowID
					WHERE tmp.RowNum = @sLoopStart 
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPersonProfileExt where RowNum = @sLoopStart) = 'D' BEGIN
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID 
			FROM #sDataSet_SetPersonProfileExt AS sdsspp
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

	IF OBJECT_ID('tempdb..#sDataSet_SetPersonProfile') IS NOT NULL
        DROP TABLE #sDataSet_SetPersonProfile;
END
GO
