SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetPreferenceSceneDtl]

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
			@sThisTableName		VARCHAR(50) = 'PreferenceSceneDtl', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)

			

	CREATE TABLE #sDataSet_SetPreferenceSceneDtl(
			RowNum INT,
			RowID BIGINT, 
			PreferenceSceneRID [BIGINT], 
			PreferenceSettingRID [bigint], 
			ShowType [varchar] (20),
			PageNo [int], 
			PageType [varchar] (20),
			IsShow [char] (1),
			IsReadOnly [char] (1),
			IsMust [char] (1),
			IsSingle [char] (1),
			RecSeq [INT],
			RecStatus [char] (1),
			UpdBy [BIGINT],
			UpdDT [DATETIME2],
			CrtBy [BIGINT],
			CrtTimestamp [DATETIME2],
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
		INSERT INTO #sDataSet_SetPreferenceSceneDtl
		(
		    RowNum,
		    RowID,
		    PreferenceSceneRID,
		    PreferenceSettingRID,
		    ShowType,
		    PageNo,
		    PageType,
		    IsShow,
		    IsReadOnly,
		    IsMust,
		    IsSingle,
		    RecSeq,
		    RecStatus,
		    UpdBy,
		    UpdDT,
		    CrtBy,
		    CrtTimestamp,
			RecordState
		)	
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                RowID,
                PreferenceSceneRID,
                PreferenceSettingRID,
                ShowType,
                PageNo,
                PageType,
                IsShow,
                IsReadOnly,
                IsMust,
                IsSingle,
                RecSeq,
                RecStatus,
                UpdBy,
                UpdDT,
                CrtBy,
                CrtTimestamp,
                RecordState
        FROM OPENJSON(@pJson) WITH (
		 	RowID BIGINT '$.RowID',		
			PreferenceSceneRID [BIGINT] '$.PreferenceSceneRID', 
			PreferenceSettingRID [BIGINT] '$.PreferenceSettingRID', 
			ShowType [varchar] (20) '$.ShowType',
			PageNo [INT] '$.PageNo', 
			PageType [varchar] (20) '$.PageType',
			IsShow [char] (1) '$.IsShow',
			IsReadOnly [char] (1) '$.IsReadOnly',
			IsMust [char] (1) '$.IsMust',
			IsSingle [char] (1) '$.IsSingle',
			RecSeq [INT] '$.RecSeq',
			RecStatus [char] (1) '$.RecStatus',
			UpdBy [BIGINT] '$.UpdBy',
			UpdDT [DATETIME2] '$.UpdDT',
			CrtBy [BIGINT] '$.CrtBy',
			CrtTimestamp [DATETIME2] '$.CrtTimestamp',
			RecordState VARCHAR(1)  '$.RecordState'
		)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetPreferenceSceneDtl))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetPreferenceSceneDtl WHERE RowNum = @sLoopStart) = 'I' BEGIN

				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				UPDATE #sDataSet_SetPreferenceSceneDtl SET RowID=@sRowID WHERE RowNum = @sLoopStart 

					INSERT INTO dbo.PreferenceSceneDtl
					(
					    RowID,
					    PreferenceSceneRID,
					    PreferenceSettingRID,
					    ShowType,
					    PageNo,
					    PageType,
					    IsShow,
					    IsReadOnly,
					    IsMust,
					    IsSingle,
					    RecSeq,
					    RecStatus,
					    UpdBy,
					    UpdDT,
					    CrtBy,
					    CrtTimestamp
					)				
					
					SELECT RowID,
                           PreferenceSceneRID,
                           PreferenceSettingRID,
                           ShowType,
                           PageNo,
                           PageType,
                           IsShow,
                           IsReadOnly,
                           IsMust,
                           IsSingle,
                           RecSeq,
                           RecStatus,
                           UpdBy,
                           UpdDT,
                           CrtBy,
                           CrtTimestamp							
					FROM #sDataSet_SetPreferenceSceneDtl
					WHERE 
						RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPreferenceSceneDtl where RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						ps
					SET                    
                       ps.PreferenceSceneRID= tmp.PreferenceSceneRID,
                       ps.PreferenceSettingRID= tmp.PreferenceSettingRID,
                       ps.ShowType= tmp.ShowType,
                       ps.PageNo= tmp.PageNo,
                       ps.PageType= tmp.PageType,
                       ps.IsShow= tmp.IsShow,
                       ps.IsReadOnly= tmp.IsReadOnly,
                       ps.IsMust= tmp.IsMust,
                       ps.IsSingle= tmp.IsSingle,
                       ps.RecSeq= tmp.RecSeq,
                       ps.RecStatus= tmp.RecStatus,
                       ps.UpdBy= tmp.UpdBy,
                       ps.UpdDT= tmp.UpdDT
                     
					FROM dbo.PreferenceSceneDtl ps
					INNER JOIN #sDataSet_SetPreferenceSceneDtl tmp 
						ON tmp.RowID = ps.RowID
					WHERE tmp.RowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPreferenceSceneDtl where RowNum = @sLoopStart) = 'D' BEGIN
					SET @pErrCode = 1;

					UPDATE  ps
					SET 
							RecStatus='T' ,
							UpdDT=tmp.UpdDT,
							UpdBy=tmp.UpdBy
					FROM dbo.PreferenceSceneDtl ps
					INNER JOIN #sDataSet_SetPreferenceSceneDtl tmp 
						ON tmp.RowID = ps.RowID
					WHERE tmp.RowNum = @sLoopStart 


					
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID 
			FROM #sDataSet_SetPreferenceSceneDtl		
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

	IF OBJECT_ID('tempdb..#sDataSet_SetPreferenceSceneDtl') IS NOT NULL
        DROP TABLE #sDataSet_SetPreferenceSceneDtl;
END
GO
