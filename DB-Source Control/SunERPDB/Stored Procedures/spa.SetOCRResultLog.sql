SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetOCRResultLog]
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
			@sNow            datetime2 = [dbo].[fnUTC8Now](),
			@sLoopStart			INT = 1,
			@sRefNo				VARCHAR(50) = '',
			@sThisTableName		VARCHAR(50) = 'OCRResultLog', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64),
			@sAmount NUMERIC(22,4),
			@sTotSetAmt NUMERIC(22,4),
			@sExcludeAmt NUMERIC(22,4),
			@sExistIOUTran VARCHAR(1),
			@sAgentCodeIn VARCHAR(14)
			 

--SELECT  CAST (1 AS BIGINT) RowID 
	--for dbml

	CREATE TABLE #DataSet_SetOCRResultLog(
			RowNum INT,
			[RowID] [bigint] NOT NULL,
			DocumentRID	 [bigint] NOT NULL,
			[AgentCodeIn] [varchar] (14)  NULL,
			[Name] [nvarchar] (50) NULL,
			[EName] [nvarchar] (40)NULL,
			[IDNo] [varchar] (50)  NULL,
			[BirthDate] VARCHAR(50) NULL,
			[Sex] [char] (1)  NULL,
			[Country] [nvarchar] (50) NULL,
			[State] [nvarchar] (500),
			[Address] [nvarchar] (500) ,
			[IDCardType] [varchar] (50) ,
			[Nationality] [varchar] (50) ,
			[Marital] [varchar] (10) ,
			[BloodType] [varchar] (10) ,
			[IDIssueDate] VARCHAR(50) NULL,
			[IDExpireDate] VARCHAR(50) NULL,
			[RecStatus] [VARCHAR](1) NOT NULL,
			[UpdBy] [BIGINT] NOT NULL,
			[UpdDT] [DATETIME2](7) NOT NULL,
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

		

		INSERT INTO #DataSet_SetOCRResultLog
		(
		    RowNum,
		    RowID,
		    DocumentRID,
		    AgentCodeIn,
		    Name,
		    EName,
		    IDNo,
		    BirthDate,
		    Sex,
		    Country,
		    State,
		    Address,
		    IDCardType,
		    Nationality,
		    Marital,
		    BloodType,
		    IDIssueDate,
		    IDExpireDate,
		    RecStatus,
		    UpdBy,
		    UpdDT,
		    RecordState
		)
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY AgentCodeIn ),  
			    RowID,
				DocumentRID,
				AgentCodeIn,
				Name,
				EName,
				IDNo,
				BirthDate,
				Sex,
				Country,
				[State],
				[Address] ,
				[IDCardType],
				[Nationality] ,
				[Marital],
				[BloodType],
				IDIssueDate,
				IDExpireDate,	
                RecStatus,
				0 UpdBy,
				@sNow UpdDT,
				RecordState
        FROM OPENJSON(@pJson) WITH (			
			RowID [bigint] '$.RowID',
			DocumentRID [bigint] '$.DocumentRID',
			[AgentCodeIn] [varchar] (14)  '$.AgentCodeIn',
			[Name] [nvarchar] (50) '$.Name',
			[EName] [nvarchar] (40)'$.EName',
			[IDNo] [varchar] (50) '$.IDNo',
			[BirthDate] VARCHAR(50) '$.BirthDate',
			[Sex] [char] (1)  '$.Sex',
			[Country] [nvarchar] (50)'$.Country',
			[State] [nvarchar] (500) '$.State',
			[Address] [nvarchar] (500)'$.Address',
			[IDCardType] [varchar] (50) '$.IDCardType',
			[Nationality] [varchar] (50) '$.Nationality',
			[Marital] [varchar] (10)'$.Marital',
			[BloodType] [varchar] (10) '$.BloodType',
			[IDIssueDate] VARCHAR(50)'$.IDIssueDate',
			[IDExpireDate] VARCHAR(50) '$.IDExpireDate',
			RecStatus VARCHAR(1) '$.RecStatus',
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #DataSet_SetOCRResultLog))
			BEGIN


			IF (SELECT RecordState FROM #DataSet_SetOCRResultLog WHERE RowNum = @sLoopStart) = 'I' BEGIN			
			  
				
				
					INSERT INTO dbo.OCRResultLog
					(
					    DocumentRID,
					    AgentCodeIn,
					    Name,
					    EName,
					    IDNo,
					    BirthDate,
					    Sex,
					    Country,
					    State,
					    Address,
					    IDCardType,
					    Nationality,
					    Marital,
					    BloodType,
					    IDIssueDate,
					    IDExpireDate,
					    RecStatus,
					    UpdBy,
					    UpdDT
					)												
					SELECT dssorl.DocumentRID,
						   dssorl.AgentCodeIn,
                           dssorl.Name,
                           dssorl.EName,
                           dssorl.IDNo,
                           dssorl.BirthDate,
                           dssorl.Sex,
                           dssorl.Country,
						   dssorl.State,
						   dssorl.Address,
						   dssorl.IDCardType,
						   dssorl.Nationality,
						   dssorl.Marital,
						   dssorl.BloodType,
                           dssorl.IDIssueDate,
                           dssorl.IDExpireDate,
						   dssorl.RecStatus,
						   dssorl.UpdBy,
						   dssorl.UpdDT
					FROM #DataSet_SetOCRResultLog dssorl					
					WHERE 
						RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #DataSet_SetOCRResultLog where RowNum = @sLoopStart) = 'U' BEGIN			

							
							UPDATE 
								 orl
							SET 								
								orl.Name=dssorl.Name,
								orl.EName=dssorl.EName,
								orl.IDNo=dssorl.IDNo,
								orl.BirthDate=dssorl.BirthDate,
								orl.Sex=dssorl.Sex,
								orl.AgentCodeIn=dssorl.AgentCodeIn,
								orl.IDIssueDate=dssorl.IDIssueDate,
								orl.IDExpireDate=dssorl.IDExpireDate,
								orl.RecStatus=dssorl.RecStatus,
								orl.UpdBy=dssorl.UpdBy,
								orl.UpdDT=dssorl.UpdDT,
								orl.State=dssorl.State,
								orl.Address= dssorl.Address,
								orl.IDCardType= dssorl.IDCardType,
								orl.Nationality= dssorl.Nationality,
								orl.Marital= dssorl.Marital,
								orl.BloodType= dssorl.BloodType
							FROM dbo.OCRResultLog orl
							INNER JOIN #DataSet_SetOCRResultLog dssorl 
								ON orl.RowID = dssorl.RowID
							WHERE dssorl.RowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM #DataSet_SetOCRResultLog where RowNum = @sLoopStart) = 'D' BEGIN
				

					UPDATE 
						orl
					SET 
                            RecStatus='T' ,
							UpdDT=dssorl.UpdDT,
							UpdBy=dssorl.UpdBy		
					FROM  dbo.OCRResultLog orl
					INNER JOIN #DataSet_SetOCRResultLog dssorl 
								ON orl.RowID = dssorl.RowID
					WHERE dssorl.RowNum = @sLoopStart 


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
			FROM #DataSet_SetOCRResultLog		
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

	IF OBJECT_ID('tempdb..#DataSet_SetOCRResultLog') IS NOT NULL
        DROP TABLE #DataSet_SetOCRResultLog;
END
GO
