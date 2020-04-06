SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetPreferenceSetting]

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
			@sThisTableName		VARCHAR(50) = 'PreferenceSetting', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)

	CREATE TABLE #sDataSet_SetPreferenceSetting(
			RowNum INT,
			RowID BIGINT, 
			PreferenceCd VARCHAR(50), 
			ParentCd  VARCHAR(50), 
			PreferenceLevel int,
			Dislike tinyint, 
			IsTextInput tinyint,
			AcceptMultiple tinyint,
			IsOthers tinyint,
			CName nvarchar(100),
			EName varchar(100),
			SeqNo int,
			RecStatus char(1),
			CrtTimestamp datetime2(7),
			UpdDT datetime2(7),
			UpdBy bigint,
			CrtBy  BIGINT,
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
		INSERT INTO #sDataSet_SetPreferenceSetting (
				   RowNum,
		           RowID, 
				   PreferenceCd, 
				   ParentCd, 
				   PreferenceLevel,
				   Dislike, 
				   IsTextInput,
				   AcceptMultiple,
				   IsOthers,
				   CName,
				   EName,
				   SeqNo,
				   RecStatus,
				   CrtTimestamp,
				   UpdDT,
			       UpdBy,
				   CrtBy,
				   RecordState
		)
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                RowID, 
				PreferenceCd, 
				ParentCd, 
				PreferenceLevel,
			    Dislike, 
				IsTextInput,
				AcceptMultiple,
				IsOthers,
				CName,
				EName,
				SeqNo,
				RecStatus,
				CrtTimestamp,
				UpdDT,
			    UpdBy,
				CrtBy,
				RecordState
        FROM OPENJSON(@pJson) WITH (
			RowID			BIGINT '$.RowID',
			PreferenceCd    VARCHAR(50) '$.PreferenceCd',
			ParentCd		VARCHAR(50) '$.ParentCd',
			PreferenceLevel	int '$.PreferenceLevel',
			Dislike		    TINYINT '$.Dislike', 
			IsTextInput     TINYINT '$.IsTextInput',
			AcceptMultiple  TINYINT '$.AcceptMultiple',
			IsOthers        TINYINT '$.IsOthers',
			CName		    NVARCHAR(100) '$.CName',
			EName		    VARCHAR(100) '$.EName',
			SeqNo		    INT '$.SeqNo',
			RecStatus		CHAR(1) '$.RecStatus', 
			CrtTimestamp    DATETIME2(7) '$.CrtTimestamp',
			UpdDT			DATETIME2(7) '$.UpdDT',
			UpdBy			BIGINT '$.UpdBy',
			CrtBy			BIGINT '$.CrtBy',
			RecordState		VARCHAR(1) '$.RecordState'
		)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetPreferenceSetting))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetPreferenceSetting WHERE RowNum = @sLoopStart) = 'I' BEGIN

					--EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PreferenceSetting
					(
					    --RowID, 
					    PreferenceCd, 
					    ParentCd, 
					    PreferenceLevel,
					    Dislike, 
					    IsTextInput,
					    AcceptMultiple,
					    IsOthers,
					    CName,
					    EName,
					    SeqNo,
					    RecStatus,
					    CrtTimestamp,
					    UpdDT,
					    UpdBy,
					    CrtBy
					)
					SELECT
						--@sRowID,
						PreferenceCd, 
					    ParentCd, 
					    PreferenceLevel,
					    Dislike, 
					    IsTextInput,
					    AcceptMultiple,
					    IsOthers,
					    CName,
					    EName,
					    SeqNo,
					    RecStatus,
					    @sUpdDt AS CrtTimestamp,
					    @sUpdDt AS UpdDT,
					    UpdBy,
					    UpdBy
						
					FROM
						 #sDataSet_SetPreferenceSetting
					WHERE 
						RowNum = @sLoopStart

					--UPDATE #sDataSet_SetPreferenceSetting SET RowID = @sRowID WHERE RowNum = @sLoopStart

					UPDATE dssps SET dssps.RowID = ps.RowID
					FROM #sDataSet_SetPreferenceSetting dssps
					INNER JOIN dbo.PreferenceSetting ps ON dssps.PreferenceCd = ps.PreferenceCd AND dssps.ParentCd = ps.ParentCd
					WHERE RowNum = @sLoopStart

					UPDATE ps SET ps.PreferenceCd = ps.ParentCd+'_'+CAST(ps.RowID as varchar(max))
					FROM #sDataSet_SetPreferenceSetting dssps
					INNER JOIN dbo.PreferenceSetting ps ON dssps.RowID = ps.RowID
					WHERE RowNum = @sLoopStart
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPreferenceSetting where RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						ps
					SET
					--	RowID, 
					--   PreferenceCd = tmp.PreferenceCd, 
					--   ParentCd = tmp.ParentCd, 
					--    PreferenceLevel = tmp.PreferenceLevel,
					    Dislike = tmp.Dislike, 
					    IsTextInput = tmp.IsTextInput,
					    AcceptMultiple = tmp.AcceptMultiple,
					    IsOthers = tmp.IsOthers,
					    CName = tmp.CName,
					    EName = tmp.EName,
					    SeqNo = tmp.SeqNo,
					    RecStatus = tmp.RecStatus,
				    --  CrtTimestamp = tmp.CrtTimestamp,
					    UpdDT = @sUpdDt,
					    UpdBy = tmp.UpdBy
					-- CrtBy = tmp.CrtBy
						
					FROM dbo.PreferenceSetting ps
					INNER JOIN #sDataSet_SetPreferenceSetting tmp 
						ON tmp.RowID = ps.RowID
					WHERE tmp.RowNum = @sLoopStart 
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPreferenceSetting where RowNum = @sLoopStart) = 'D' BEGIN
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID 
			FROM #sDataSet_SetPreferenceSetting		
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

	IF OBJECT_ID('tempdb..#sDataSet_SetPreferenceSetting') IS NOT NULL
        DROP TABLE #sDataSet_SetPreferenceSetting;
END
GO
