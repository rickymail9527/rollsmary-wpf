SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetPreferenceDept]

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
			@sThisTableName		VARCHAR(50) = 'PreferenceDept', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)

	CREATE TABLE #sDataSet_SetPreferenceDept(
			RowNum INT,
			RowID BIGINT, 
			PreferenceSettingRID BIGINT, 
			DeptRID  bigint, 
			DeptCode VARCHAR(20),
			IsView char(1),
			RecStatus char(1),
			UpdBy bigint, 
			UpdDT datetime2(7),
			CrtBy bigint,
			CrtTimestamp DATETIME2(7),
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
		INSERT INTO #sDataSet_SetPreferenceDept (
				   RowNum,
		           RowID, 
			       PreferenceSettingRID, 
			       DeptRID, 
				   DeptCode,
			       IsView,
			       RecStatus,
			       UpdBy, 
			       UpdDT,
			       CrtBy,
			       CrtTimestamp,
			       RecordState
			)
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                RowID, 
			    PreferenceSettingRID, 
			    DeptRID, 
				DeptCode,
			    IsView,
			    RecStatus,
			    UpdBy, 
			    UpdDT,
			    CrtBy,
			    CrtTimestamp,
			    RecordState
        FROM OPENJSON(@pJson) WITH (
			RowID			        BIGINT '$.RowID',
			PreferenceSettingRID    BIGINT '$.PreferenceSettingRID',
			DeptRID		            BIGINT '$.DeptRID',
			DeptCode		        VARCHAR(20) '$.DeptCode',
			IsView	                CHAR(1) '$.IsView',
			RecStatus		        CHAR(1) '$.RecStatus', 
			UpdBy                   BIGINT '$.UpdBy',
			UpdDT                   DATETIME2(7) '$.UpdDT',
			CrtBy                   BIGINT '$.CrtBy',
			CrtTimestamp		    DATETIME2(7) '$.CrtTimestamp',
			RecordState		        VARCHAR(1) '$.RecordState'
		)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetPreferenceDept))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetPreferenceDept WHERE RowNum = @sLoopStart) = 'I' BEGIN

					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PreferenceDept
					(
					    RowID, 
			            PreferenceSettingRID, 
			            DeptRID, 
						DeptCode,
			            IsView,
			            RecStatus,
			            UpdBy, 
			            UpdDT,
			            CrtBy,
			            CrtTimestamp
					)
					SELECT
						@sRowID,
						PreferenceSettingRID, 
			            DeptRID, 
						DeptCode,
			            IsView,
			            RecStatus,
			            UpdBy,
					    @sUpdDt AS UpdDT,
					    UpdBy,
			            @sUpdDt AS CrtTimestamp
					FROM
						 #sDataSet_SeTPreferenceDept
					WHERE 
						RowNum = @sLoopStart

					UPDATE #sDataSet_SetPreferenceDept SET RowID = @sRowID WHERE RowNum = @sLoopStart
					
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPreferenceDept where RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						pd
					SET
					--	RowID, 
					--    PreferenceSettingRID = tmp.PreferenceSettingRID, 
			        --   DeptRID = tmp.DeptRID, 
			        --   IsView = tmp.IsView,
			            RecStatus = tmp.RecStatus,
			            UpdBy = tmp.UpdBy, 
			            UpdDT = tmp.UpdDT
			         --   CrtBy = tmp.CrtBy,
			          --  CrtTimestamp = tmp.CrtTimestamp
						
					FROM dbo.PreferenceDept pd
					INNER JOIN #sDataSet_SetPreferenceDept tmp 
						ON tmp.RowID = pd.RowID
					WHERE tmp.RowNum = @sLoopStart 
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPreferenceDept where RowNum = @sLoopStart) = 'D' BEGIN
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID 
			FROM #sDataSet_SetPreferenceDept		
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

	IF OBJECT_ID('tempdb..#sDataSet_SetPreferenceDept') IS NOT NULL
        DROP TABLE #sDataSet_SetPreferenceDept;
END
GO
