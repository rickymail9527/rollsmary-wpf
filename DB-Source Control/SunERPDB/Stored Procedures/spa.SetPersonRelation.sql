SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPersonRelation]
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
			@sThisTableName		VARCHAR(50) = 'PersonRelation', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)

			
	CREATE TABLE #sDataSet_SetPersonRelation(
			RowNum INT,
			[RowID] [bigint] NOT NULL,
			[PersonRID] [bigint] NOT NULL,
			[AgentCodeIn] [varchar] (14)  NOT NULL,
			[RelationIdentity] [varchar] (50)   NOT NULL,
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

		INSERT INTO #sDataSet_SetPersonRelation
		(
		    RowNum,
		    RowID,
		    PersonRID,
		    AgentCodeIn,
		    RelationIdentity,
		    RecordState
		)		
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
				RowID,
				PersonRID,
				AgentCodeIn,
				RelationIdentity,
				RecordState
        FROM OPENJSON(@pJson) WITH (
			RowID			    BIGINT '$.RowID',
			[PersonRID] [bigint] '$.PersonRID',
			[AgentCodeIn] [varchar] (14) '$.AgentCodeIn',
			[RelationIdentity] [varchar] (50)   '$.RelationIdentity',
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetPersonRelation))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetPersonRelation WHERE RowNum = @sLoopStart) = 'I' BEGIN
				
					INSERT INTO dbo.PersonRelation
					(
					    PersonRID,
					    AgentCodeIn,
					    RelationIdentity
					)								
					SELECT			     
						  sdspr.PersonRID,
						  sdspr.AgentCodeIn,
						  sdspr.RelationIdentity
					FROM
						 #sDataSet_SetPersonRelation AS sdspr
					WHERE 
						RowNum = @sLoopStart

				--    UPDATE #sDataSet_SetRelation SET RowID = @sRowID WHERE RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPersonRelation WHERE RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						 pr
					SET                   
						 pr.PersonRID=tmp.PersonRID,
						 pr.AgentCodeIn=tmp.AgentCodeIn,
						 pr.RelationIdentity=tmp.RelationIdentity									
					FROM dbo.PersonRelation AS pr
					INNER JOIN #sDataSet_SetPersonRelation AS tmp 
						ON tmp.RowID = r.RowID
					WHERE tmp.RowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPersonRelation where RowNum = @sLoopStart) = 'D' BEGIN
					 SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
			
				END


				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID
			FROM #sDataSet_SetPersonRelation		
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

	IF OBJECT_ID('tempdb..#sDataSet_SetPersonRelation') IS NOT NULL
        DROP TABLE #sDataSet_SetPersonRelation;
END
GO
