SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessAgentDividend]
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
			@sJson				 NVARCHAR(MAX),
			@sYearMth VARCHAR(6)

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


	CREATE TABLE #tmpDataSet_SetAgentDividend(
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

	
	CREATE TABLE #sAgentDividendRID (
		RowID BIGINT
	)


	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b
		END

		INSERT INTO #tmpDataSet_SetAgentDividend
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
              ''  RecordState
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
			[CrtTimestamp] [datetime2] '$.CrtTimestamp'
		)

		SET @sYearMth=(SELECT DISTINCT YearMth FROM #tmpDataSet_SetAgentDividend)
 
		;WITH cteResult AS (
		SELECT ad.RowID,
               sad.AgentCodeIn,
               sad.YearMth,
               sad.CurrCode,
               sad.Amount,
               sad.RecStatus,
               sad.UpdBy,
               sad.UpdDT,
               sad.CrtBy,
               sad.CrtTimestamp,
               'U' RecordState
			   FROM dbo.AgentDividend ad
		INNER JOIN #tmpDataSet_SetAgentDividend sad ON sad.YearMth=ad.YearMth AND ad.AgentCodeIn=sad.AgentCodeIn AND ad.RecStatus='A'
		UNION ALL
		SELECT sad.RowID,
               sad.AgentCodeIn,
               sad.YearMth,
               sad.CurrCode,
               sad.Amount,
               sad.RecStatus,
               sad.UpdBy,
               sad.UpdDT,
               sad.CrtBy,
               sad.CrtTimestamp,
               'I' RecordState
			   FROM #tmpDataSet_SetAgentDividend sad
		LEFT JOIN  dbo.AgentDividend ad ON sad.YearMth=ad.YearMth AND ad.AgentCodeIn=sad.AgentCodeIn AND ad.RecStatus='A'
		WHERE ad.RowID IS NULL
		UNION ALL
		SELECT ad.RowID,
               ad.AgentCodeIn,
               ad.YearMth,
               ad.CurrCode,
               ad.Amount,
               ad.RecStatus,
               ad.UpdBy,
               ad.UpdDT,
               ad.CrtBy,
               ad.CrtTimestamp,
               'D' RecordState
	   FROM dbo.AgentDividend ad 
		LEFT JOIN  #tmpDataSet_SetAgentDividend  sad   ON sad.YearMth=ad.YearMth AND ad.AgentCodeIn=sad.AgentCodeIn
		WHERE ad.YearMth=@sYearMth and
		 sad.RowID IS NULL AND ad.RecStatus='A'
		)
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
		 SELECT ROW_NUMBER() OVER ( ORDER BY AgentCodeIn )RowNum,  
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
	   FROM cteResult
	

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
			  
				
				
				 SET @sJson = ''
				 set @sJson =
				( SELECT  
                        RowID AS AgentDividendRID,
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
						FROM #DataSet_SetAgentDividend
						WHERE RowNum=@sLoopStart
						  FOR JSON PATH, INCLUDE_NULL_VALUES);
				 
						

				   INSERT INTO #sAgentDividendRID ( RowID )		
				   EXEC spa.SetAgentDividend @pBaseJson =@pBaseJson,             -- nvarchar(max)
				                             @pJson =@sJson,                 -- nvarchar(max)
				                             @pMainCompNo = @pMainCompNo,             -- int
				                             @pIsReturnRID = 'Y',           -- char(1)
				                             @pErrCode = @pErrCode OUTPUT, -- int
				                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


											 			  

				END
				ELSE IF (SELECT RecordState FROM #DataSet_SetAgentDividend where RowNum = @sLoopStart) = 'U' BEGIN			

							
				 SET @sJson = ''
				 set @sJson =
				( SELECT  
                        RowID AS AgentDividendRID,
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
						FROM #DataSet_SetAgentDividend
						WHERE RowNum=@sLoopStart
						  FOR JSON PATH, INCLUDE_NULL_VALUES);
				 
						

				   INSERT INTO #sAgentDividendRID ( RowID )		
				   EXEC spa.SetAgentDividend @pBaseJson =@pBaseJson,             -- nvarchar(max)
				                             @pJson =@sJson,                 -- nvarchar(max)
				                             @pMainCompNo = @pMainCompNo,             -- int
				                             @pIsReturnRID = 'Y',           -- char(1)
				                             @pErrCode = @pErrCode OUTPUT, -- int
				                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


											 

				END
				ELSE IF (SELECT RecordState FROM #DataSet_SetAgentDividend where RowNum = @sLoopStart) = 'D' BEGIN
				

				SET @sJson = ''
				 set @sJson =
				( SELECT  
                        RowID AS AgentDividendRID,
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
						FROM #DataSet_SetAgentDividend
						WHERE RowNum=@sLoopStart
						  FOR JSON PATH, INCLUDE_NULL_VALUES);
				 
						

				   INSERT INTO #sAgentDividendRID ( RowID )		
				   EXEC spa.SetAgentDividend @pBaseJson =@pBaseJson,             -- nvarchar(max)
				                             @pJson =@sJson,                 -- nvarchar(max)
				                             @pMainCompNo = @pMainCompNo,             -- int
				                             @pIsReturnRID = 'Y',           -- char(1)
				                             @pErrCode = @pErrCode OUTPUT, -- int
				                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)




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
			FROM #sAgentDividendRID		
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

	IF OBJECT_ID('tempdb..#tmpDataSet_SetAgentDividend') IS NOT NULL
			DROP TABLE #tmpDataSet_SetAgentDividend;

	IF OBJECT_ID('tempdb..#sAgentDividendRID') IS NOT NULL
        DROP TABLE #sAgentDividendRID;

		
END
GO
