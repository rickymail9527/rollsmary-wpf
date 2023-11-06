SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentDividend]
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT=10,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN	
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount	INT = 0,
			@sLoopStart			INT = 1,
			@sRefNo				VARCHAR(50) = '',
			@sThisTableName		VARCHAR(50) = 'AgentDividend', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64),
			@sAmount NUMERIC(22,4),
			@sTotSetAmt NUMERIC(22,4),
			@sExcludeAmt NUMERIC(22,4),
			@sExistIOUTran VARCHAR(1),
			@sAgentCodeIn VARCHAR(14)
			 


	CREATE TABLE #DataSet_SetAgentDividend(
			RowNum INT,
			[RowID] [bigint] NOT NULL,
			[AgentCodeIn] [varchar] (14)  NOT NULL,
			[YearMth] [varchar] (6)  NOT NULL,
			[CurrCode] [varchar] (3)  NOT NULL,
			[Amount] [numeric] (18, 4) NOT NULL,
			[RecStatus] [varchar] (1)  NOT NULL,
			[UpdBy] [bigint] NOT NULL,
			[UpdDT] [datetime2] NOT NULL,
			[CrtBy] [bigint] NOT NULL,
			[CrtTimestamp] [datetime2] NOT NULL,
			RecordState VARCHAR(1) NOT NULL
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

		INSERT INTO #DataSet_SetAgentDividend
		(
		    RowNum,
			RowID,
		    AgentCodeIn,
		    YearMth,
		    CurrCode,
		    Amount,
		    RecStatus,
		    UpdBy,
		    UpdDT,
		    CrtBy,
		    CrtTimestamp,
		    RecordState
		)			
        SELECT RowNum = ROW_NUMBER() OVER ( ORDER BY AgentCodeIn ),  
			  RowID,
              AgentCodeIn,
              YearMth,
              CurrCode,
              Amount,
              RecStatus,
              UpdBy,
              UpdDT,
              CrtBy,
              CrtTimestamp,
              RecordState
        FROM OPENJSON(@pJson) WITH (			
			RowID [bigint] '$.AgentDividendRID',
			[AgentCodeIn] [varchar] (14)  '$.AgentCodeIn',
			[YearMth] [varchar] (6) '$.YearMth',
			[CurrCode] [varchar] (3)  '$.CurrCode',
			[Amount] [numeric] (18, 4) '$.Amount',
			[RecStatus] [varchar] (1) '$.RecStatus',
			[UpdBy] [bigint] '$.UpdBy',
			[UpdDT] [datetime2] '$.UpdDT',
			[CrtBy] [bigint] '$.CrtBy',
			[CrtTimestamp] [datetime2] '$.CrtTimestamp',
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #DataSet_SetAgentDividend))
			BEGIN


			IF (SELECT RecordState FROM #DataSet_SetAgentDividend WHERE RowNum = @sLoopStart) = 'I' BEGIN			
			  
				
			   EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				UPDATE #DataSet_SetAgentDividend SET RowID=@sRowID WHERE RowNum = @sLoopStart 
								
					INSERT INTO dbo.AgentDividend
					(
					    RowID,
					    AgentCodeIn,
					    YearMth,
					    CurrCode,
					    Amount,
					    RecStatus,
					    UpdBy,
					    UpdDT,
					    CrtBy,
					    CrtTimestamp
					)						
					SELECT dsIOUte.RowID,
                           dsIOUte.AgentCodeIn,
                           dsIOUte.YearMth,
                           dsIOUte.CurrCode,
                           dsIOUte.Amount,
                           dsIOUte.RecStatus,
                           dsIOUte.UpdBy,
                           dsIOUte.UpdDT,
                           dsIOUte.CrtBy,
                           dsIOUte.CrtTimestamp	
					FROM #DataSet_SetAgentDividend dsIOUte					
					WHERE 
						RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #DataSet_SetAgentDividend where RowNum = @sLoopStart) = 'U' BEGIN			

							
							UPDATE 
								ad
							SET 								
							ad.CurrCode=dssad.CurrCode,
							ad.Amount=dssad.Amount,
							ad.RecStatus=dssad.RecStatus,
							ad.UpdBy=dssad.UpdBy,
							ad.UpdDT=dssad.UpdDT
							FROM dbo.AgentDividend ad
							INNER JOIN #DataSet_SetAgentDividend dssad 
								ON ad.RowID = dssad.RowID
							WHERE dssad.RowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM #DataSet_SetAgentDividend where RowNum = @sLoopStart) = 'D' BEGIN
				

					UPDATE 
						ad
					SET 
                           RecStatus='T' ,
							UpdDT=tmp.UpdDT,
							UpdBy=tmp.UpdBy		
					FROM dbo.AgentDividend ad
					INNER JOIN #DataSet_SetAgentDividend tmp 
						ON tmp.RowID = ad.RowID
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
			FROM #DataSet_SetAgentDividend		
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

	IF OBJECT_ID('tempdb..#DataSet_SetAgentDividend') IS NOT NULL
        DROP TABLE #DataSet_SetAgentDividend;
END
GO
