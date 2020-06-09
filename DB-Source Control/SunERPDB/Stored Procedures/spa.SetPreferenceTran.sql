SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetPreferenceTran]

	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN	
	SET NOCOUNT ON;

	   


	DECLARE @sBeginTranCount	INT = 0,
			@sLoopStart			INT = 1,
			@sRefNo				VARCHAR(15) = '', --  added on 30/01/2020
			@sThisTableName		VARCHAR(50) = 'PreferenceTran', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)
		



	CREATE TABLE #DataSet_SetPreferenceTran(
			RowNum INT,
			[RowID] [bigint] NOT NULL,
			[RefTable] [varchar] (50) NOT NULL,
			[RefRid] [bigint] NOT NULL,
			[PreferenceRID] [bigint] NOT NULL,
			[PreferenceType] [varchar] (50) NOT NULL,
			[IsLike] [char] (1)  NOT NULL,
			[IsOther] [char] (1)  NOT NULL,
			[RecValue] [nvarchar] (50)  NOT NULL,
			[RecValueNum] [numeric] (22, 6) NOT NULL,
			[Remark] [nvarchar] (200) NOT NULL,
			[RecStatus] [char] (1)NOT NULL,
			[SysPage] [varchar] (50)  NOT NULL,
			[UpdBy] [bigint] NOT NULL,
			[UpdDT] [datetime2] NOT NULL,
			UUID VARCHAR(30) NOT NULL,
			DeptCode VARCHAR(20) NOT NULL,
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
		INSERT INTO #DataSet_SetPreferenceTran
		(
		    RowNum,
		    RowID,
		    RefTable,
		    RefRid,
		    PreferenceRID,
		    PreferenceType,
		    IsLike,
		    IsOther,
		    RecValue,
		    RecValueNum,
		    Remark,
		    RecStatus,
		    SysPage,
		    UpdBy,
		    UpdDT,
			UUID,
			DeptCode,
		    RecordState
		)	
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),               
                RowID,
                RefTable,
                RefRid,
                PreferenceRID,
                PreferenceType,
                IsLike,
                IsOther,
                RecValue,
                RecValueNum,
                Remark,
                RecStatus,
                SysPage,
                UpdBy,
                UpdDT,
				UUID,
				DeptCode,
                RecordState
        FROM OPENJSON(@pJson) WITH (		
			[RowID] [bigint]'$.RowID',
			[RefTable] [varchar] (50)'$.RefTable',
			[RefRid] [bigint] '$.RefRid',
			[PreferenceRID] [bigint] '$.PreferenceRID',
			[PreferenceType] [varchar] (50)'$.PreferenceType',
			[IsLike] [char] (1)  '$.IsLike',
			[IsOther] [char] (1) '$.IsOther',
			[RecValue] [nvarchar] (50)'$.RecValue',
			[RecValueNum] [numeric] (22, 6)'$.RecValueNum',
			[Remark] [nvarchar] (200)'$.Remark',
			[RecStatus] [char] (1)'$.RecStatus',
			[SysPage] [varchar] (50)  '$.SysPage',
			[UpdBy] [bigint] '$.UpdBy',
			[UpdDT] [datetime2]'$.UpdDT',
			UUID VARCHAR(30) '$.UUID',
			DeptCode VARCHAR(20) '$.DeptCode',
			RecordState VARCHAR(1)'$.RecordState'
		)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #DataSet_SetPreferenceTran))
			BEGIN
				IF (SELECT RecordState FROM #DataSet_SetPreferenceTran WHERE RowNum = @sLoopStart) = 'I' BEGIN
			
				EXEC spa.GetRowID @pCompNo = @pMainCompNo,                    -- int
				                  @pTableName = 'PreferenceTran',                -- varchar(50)
				                  @pReturnRID = @sRowID OUTPUT -- bigint
				

					INSERT INTO dbo.PreferenceTran
					(
					    RowID,
					    RefTable,
					    RefRid,
					    PreferenceRID,
					    PreferenceType,
					    IsLike,
					    IsOther,
					    RecValue,
					    RecValueNum,
					    Remark,
					    RecStatus,
					    SysPage,
					    UpdBy,
					    UpdDT,
						UUID,
						DeptCode
					)
				SELECT 
                       @sRowID,
                       RefTable,
                       RefRid,
                       PreferenceRID,
                       PreferenceType,
                       IsLike,
                       IsOther,
                       RecValue,
                       RecValueNum,
                       Remark,
                       ISNULL(RecStatus,'A') RecStatus,
                       SysPage,
                       UpdBy,
                       UpdDT,
					   UUID,
					   ISNULL(DeptCode,'') DeptCode
                        FROM #DataSet_SetPreferenceTran
					   WHERE RowNum = @sLoopStart
			
					  --UPDATE spt SET spt.RowID=
				SET @sRowID=(SELECT TOP 1 pt.RowID FROM #DataSet_SetPreferenceTran spt 
					  INNER JOIN dbo.PreferenceTran pt  ON pt.RefRid=spt.RefRid AND pt.RefTable=spt.RefTable AND 
								  pt.PreferenceRID=spt.PreferenceRID AND pt.PreferenceType=spt.PreferenceType AND pt.RecStatus='A'
					   WHERE spt.RowNum = @sLoopStart
					   ORDER BY pt.RowID DESC);

                       UPDATE #DataSet_SetPreferenceTran   SET RowID=@sRowID   WHERE RowNum = @sLoopStart 



				END
				ELSE IF (SELECT RecordState FROM #DataSet_SetPreferenceTran where RowNum = @sLoopStart) = 'U' BEGIN
					SET @pErrCode = 1;
					RAISERROR ('Update operation is not allowed', 16, 1);
			

				END
				ELSE IF (SELECT RecordState FROM #DataSet_SetPreferenceTran where RowNum = @sLoopStart) = 'D' BEGIN
				--	SET @pErrCode = 1;

						UPDATE 
						ps
					SET 
                       RecStatus='T' 
					FROM dbo.PreferenceTran ps
					INNER JOIN #DataSet_SetPreferenceTran tmp 
						ON tmp.RowID = ps.RowID
					WHERE tmp.RowNum = @sLoopStart 


				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;


			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID 
			FROM #DataSet_SetPreferenceTran	
		END
		

   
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

	IF OBJECT_ID('tempdb..#DataSet_SetPreferenceTran') IS NOT NULL
        DROP TABLE #DataSet_SetPreferenceTran;
END
GO
   PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;
	
		
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL
        DROP TABLE #baseInputDatatable;

	IF OBJECT_ID('tempdb..#DataSet_SetPreferenceTran') IS NOT NULL
        DROP TABLE #DataSet_SetPreferenceTran;
END
GO
