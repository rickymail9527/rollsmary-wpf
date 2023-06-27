SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPersonRelationAccess]
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- FOR DBML
	--SELECT CAST(0 AS BIGINT) RowID
	-- created on 13/02/2020
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount	INT = 0,
			@sLoopStart			INT = 1,
			@sRefNo				VARCHAR(15) = '', --  added on 30/01/2020
			@sThisTableName		VARCHAR(50) = 'PersonRelationAccess', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sJson				 NVARCHAR(MAX),
			@sNonceToken		VARCHAR(64)


			 
	CREATE TABLE #tmpDataSet_SetPersonRelationAccess(
			RowNum INT,
			RowID BIGINT  NOT NULL,
			[PersonRelationRID] [bigint] NOT NULL,
			[AuTypeCode] [nvarchar] (25) NOT NULL,
			[RecValue] [char] (1) NOT NULL,
			Remark VARCHAR(500) NOT NULL,
			[UpdBy] [bigint] NOT NULL,
			[UpdDT] [datetime2] NOT NULL
	)

		CREATE TABLE #sDataSet_SetPersonRelationAccess(
			RowNum INT,
			RowID BIGINT  NOT NULL,
			[PersonRelationRID] [bigint] NOT NULL,
			[AuTypeCode] [nvarchar] (25) NOT NULL,
			[RecValue] [char] (1) NOT NULL,
			Remark VARCHAR(500) NOT NULL,
			[UpdBy] [bigint] NOT NULL,
			[UpdDT] [datetime2] NOT NULL,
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

		INSERT INTO #tmpDataSet_SetPersonRelationAccess
		(
		    RowNum,
			RowID,
		    PersonRelationRID,
		    AuTypeCode,
		    RecValue,
			Remark,
		    UpdBy,
		    UpdDT
		)	
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),		
				RowID,
				PersonRelationRID,
				AuTypeCode,
				RecValue,
				Remark,
				UpdBy,
				UpdDT
        FROM OPENJSON(@pJson) WITH (
			RowID			    BIGINT '$.PersonRelationAccessRID',	
			[PersonRelationRID] [bigint] '$.PersonRelationRID',		
			[AuTypeCode] [nvarchar] (25) '$.AuTypeCode',		
			[RecValue] [char] (1) '$.RecValue',	
			Remark VARCHAR(500) '$.Remark',	
			[UpdBy] [bigint] '$.UpdBy',		
			[UpdDT] [datetime2] '$.UpdDT'
		)

	

		;WITH cteResult AS (
			SELECT tdsspra.RowID,
                   tdsspra.PersonRelationRID,
                   tdsspra.AuTypeCode,
                   tdsspra.RecValue,
				   tdsspra.Remark,
                   tdsspra.UpdBy,
                   tdsspra.UpdDT,
                   'I' RecordState 
			FROM #tmpDataSet_SetPersonRelationAccess tdsspra 
			LEFT JOIN dbo.PersonRelationAccess pra ON pra.AuTypeCode=tdsspra.AuTypeCode AND pra.PersonRelationRID=tdsspra.PersonRelationRID
			WHERE tdsspra.RowID=0 AND pra.RowID IS NULL
			UNION ALL 
			SELECT pra.RowID,
                   tdsspra.PersonRelationRID,
                   tdsspra.AuTypeCode,
                   tdsspra.RecValue,
				   tdsspra.Remark,
                   tdsspra.UpdBy,
                   tdsspra.UpdDT,
                   'U' RecordState 
			FROM #tmpDataSet_SetPersonRelationAccess tdsspra 
			INNER JOIN dbo.PersonRelationAccess pra ON pra.AuTypeCode=tdsspra.AuTypeCode AND pra.PersonRelationRID=tdsspra.PersonRelationRID
			WHERE tdsspra.RowID <>0 
		)
		INSERT INTO #sDataSet_SetPersonRelationAccess
		(
		    RowNum,
		    RowID,
		    PersonRelationRID,
		    AuTypeCode,
		    RecValue,
			Remark,
		    UpdBy,
		    UpdDT,
		    RecordState
		)		
		SELECT RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),		
			   cteResult.RowID,
               cteResult.PersonRelationRID,
               cteResult.AuTypeCode,
               cteResult.RecValue,
			   cteResult.Remark,
               cteResult.UpdBy,
               cteResult.UpdDT,
               cteResult.RecordState FROM cteResult
		
		
	CREATE TABLE #sPersonRelationAccessRID (
		RowID BIGINT
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetPersonRelationAccess))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetPersonRelationAccess WHERE RowNum = @sLoopStart) = 'I' BEGIN
			
				 SET @sJson = ''
				 set @sJson =
				( SELECT  
                        RowNum,
                        RowID,
                        PersonRelationRID,
                        AuTypeCode,
                        RecValue,
						Remark,
                        UpdBy,
                        UpdDT,
                        RecordState
						FROM #sDataSet_SetPersonRelationAccess
						WHERE RowNum=@sLoopStart
						  FOR JSON PATH, INCLUDE_NULL_VALUES);
				 

				 INSERT INTO #sPersonRelationAccessRID ( RowID )		
				   EXEC spa.SetPersonRelationAccess  @pBaseJson =@pBaseJson,             -- nvarchar(max)
				                             @pJson =@sJson,                 -- nvarchar(max)
				                             @pMainCompNo = @pMainCompNo,             -- int
				                             @pIsReturnRID = 'Y',           -- char(1)
				                             @pErrCode = @pErrCode OUTPUT, -- int
				                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


				--    UPDATE #sDataSet_SetRelation SET RowID = @sRowID WHERE RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPersonRelationAccess WHERE RowNum = @sLoopStart) = 'U' BEGIN
								
								
				 SET @sJson = ''
				 set @sJson =
				( SELECT  
                        RowNum,
                        RowID,
                        PersonRelationRID,
                        AuTypeCode,
                        RecValue,
						Remark,
                        UpdBy,
                        UpdDT,
                        RecordState
						FROM #sDataSet_SetPersonRelationAccess
						WHERE RowNum=@sLoopStart
						  FOR JSON PATH, INCLUDE_NULL_VALUES);
				 
						

				  INSERT INTO #sPersonRelationAccessRID ( RowID )		
				   EXEC spa.SetPersonRelationAccess @pBaseJson =@pBaseJson,             -- nvarchar(max)
				                             @pJson =@sJson,                 -- nvarchar(max)
				                             @pMainCompNo = @pMainCompNo,             -- int
				                             @pIsReturnRID = 'Y',           -- char(1)
				                             @pErrCode = @pErrCode OUTPUT, -- int
				                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)



				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPersonRelationAccess where RowNum = @sLoopStart) = 'D' BEGIN
					 SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
			
				END


				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID
			FROM #sPersonRelationAccessRID		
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

	IF OBJECT_ID('tempdb..#sDataSet_SetPersonRelationAccess') IS NOT NULL
        DROP TABLE #sDataSet_SetPersonRelationAccess;
END
GO
