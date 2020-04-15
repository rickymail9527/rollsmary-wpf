SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetPreferenceScene]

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
			@sThisTableName		VARCHAR(50) = 'PreferenceScene', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)



	CREATE TABLE #sDataSet_SetPreferenceScene(
			RowNum INT,
			RowID BIGINT, 
			[DeptRID] [bigint], 
			[DeptCode] [varchar] (20), 
			[SysPage] [varchar] (30),
			[SceneName] [nvarchar] (50), 
			[RecStatus] [char] (1),
			UpdDT datetime2(7),
			UpdBy bigint,
			CrtBy  BIGINT,
			CrtTimestamp datetime2(7),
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
		INSERT INTO #sDataSet_SetPreferenceScene
		(
		    RowNum,
		    RowID,
		    DeptRID,
		    DeptCode,
		    SysPage,
		    SceneName,
		    RecStatus,
		    UpdDT,
		    UpdBy,
		    CrtBy,
		    CrtTimestamp,
		    RecordState
		)		
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                RowID,
                DeptRID,
                DeptCode,
                SysPage,
                SceneName,
                RecStatus,
                UpdDT,
                UpdBy,
                CrtBy,
                CrtTimestamp,
                RecordState
        FROM OPENJSON(@pJson) WITH (
		 	RowID BIGINT '$.RowID',
			[DeptRID] [BIGINT] '$.DeptRID', 
			[DeptCode] [varchar] (20) '$.DeptCode', 
			[SysPage] [varchar] (30) '$.SysPage',
			[SceneName] [nvarchar] (50) '$.SceneName', 
			[RecStatus] [char] (1) '$.RecStatus',
			UpdDT datetime2(7) '$.UpdDT',
			UpdBy BIGINT '$.UpdBy',
			CrtBy  BIGINT '$.CrtBy',
			CrtTimestamp datetime2(7) '$.CrtTimestamp',
			RecordState VARCHAR(1) '$.RecordState'
		)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetPreferenceScene))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetPreferenceScene WHERE RowNum = @sLoopStart) = 'I' BEGIN

				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				UPDATE #sDataSet_SetPreferenceScene SET RowID=@sRowID WHERE RowNum = @sLoopStart 

					INSERT INTO dbo.PreferenceScene
					(
					    RowID,
					    DeptRID,
					    DeptCode,
					    SysPage,
					    SceneName,
					    RecStatus,
					    UpdBy,
					    UpdDT,
					    CrtBy,
					    CrtTimestamp
					)
					
					SELECT RowID,
                           DeptRID,
                           DeptCode,
                           SysPage,
                           SceneName,
                           RecStatus,
                           UpdDT,
                           UpdBy,
                           CrtBy,
                           CrtTimestamp							
					FROM #sDataSet_SetPreferenceScene
					WHERE 
						RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPreferenceScene where RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						ps
					SET 
                        ps.DeptRID=tmp.DeptRID,
                        ps.DeptCode=tmp.DeptCode,
                        ps.SysPage=tmp.SysPage,
                        ps.SceneName=tmp.SceneName,
                        ps.RecStatus=tmp.RecStatus,
                        ps.UpdBy=tmp.UpdBy,
                        ps.UpdDT=tmp.UpdDT			
					FROM dbo.PreferenceScene ps
					INNER JOIN #sDataSet_SetPreferenceScene tmp 
						ON tmp.RowID = ps.RowID
					WHERE tmp.RowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPreferenceScene where RowNum = @sLoopStart) = 'D' BEGIN
					SET @pErrCode = 1;

						UPDATE 
						ps
					SET 
                       RecStatus='T' ,
							UpdDT=tmp.UpdDT,
							UpdBy=tmp.UpdBy		
					FROM dbo.PreferenceScene ps
					INNER JOIN #sDataSet_SetPreferenceScene tmp 
						ON tmp.RowID = ps.RowID
					WHERE tmp.RowNum = @sLoopStart 


				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID 
			FROM #sDataSet_SetPreferenceScene		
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

	IF OBJECT_ID('tempdb..#sDataSet_SetPreferenceScene') IS NOT NULL
        DROP TABLE #sDataSet_SetPreferenceScene;
END
GO
