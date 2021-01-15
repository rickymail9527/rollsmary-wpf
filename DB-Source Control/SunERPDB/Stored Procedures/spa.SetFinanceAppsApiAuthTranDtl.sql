SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetFinanceAppsApiAuthTranDtl]
(
	/*
		API Key Table
		Remark: API, 密碼認證
	*/

	@pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
    @pJson NVARCHAR(MAX) ,    
	@pMainCompNo INT,  	  
	@pReturnResultSet CHAR(1) = 'N',
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	----------result set-----------
    --DECLARE @sResultSet TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sResultSet; RETURN
    ---------end result set--------

	DECLARE @sThisTableName  VARCHAR(50) = 'FinanceAppsApiAuthTranDtl',
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex			INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now(),

			@sTestMode			INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken		VARCHAR(64) = '',			 
			@sLastUpdDT			DATETIME2(7) = dbo.fnUTC8Now();  -- For Checking Update is valid

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	CREATE TABLE #sBaseDataSet_SetFinanceAppsApiAuthTranDtl(
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7)
	)

	CREATE TABLE #sDataSet_SetFinanceAppsApiAuthTranDtl(
		RowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
		RefRowID BIGINT,
		ProcessID VARCHAR(50),
		StartDateTime DATETIME2(7),
		QueryStr NVARCHAR(MAX),
		RecordState VARCHAR(1)
	); 
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO #sBaseDataSet_SetFinanceAppsApiAuthTranDtl
	(
	    TestMode,
	    NonceToken,
	    LastUpdDT
	)
	SELECT TestMode, 
		   NonceToken, 
		   LastUpdDT 
	FROM 
		OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7)
	);

	IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetFinanceAppsApiAuthTranDtl ds)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(ds.TestMode, 0),
			@sNonceToken = ISNULL(ds.NonceToken, ''),
			@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
		FROM #sBaseDataSet_SetFinanceAppsApiAuthTranDtl ds
	END

	INSERT INTO #sDataSet_SetFinanceAppsApiAuthTranDtl
	(
	    RowID,
	    RefRowID,
	    ProcessID,
	    StartDateTime,
	    QueryStr,
		RecordState
	)
	SELECT  RowID,
	    RefRowID,
	    ProcessID,
	    StartDateTime,
	    QueryStr,
		RecordState
	FROM OPENJSON(@pJson) 		
	WITH (
		RowID BIGINT,
		RefRowID BIGINT,
		ProcessID VARCHAR(50),
		StartDateTime DATETIME2(7),
		QueryStr NVARCHAR(MAX),
		RecordState VARCHAR(1)
	);
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

	    IF EXISTS(SELECT 1
				  FROM #sDataSet_SetFinanceAppsApiAuthTranDtl
				  WHERE RecordState = 'I')
		BEGIN
			-- Set RowID by Sequence
			UPDATE #sDataSet_SetFinanceAppsApiAuthTranDtl
			SET RowID = 0 
			WHERE RecordState = 'I';

			SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetFinanceAppsApiAuthTranDtl

			WHILE @sCurrIndex <= @sRecCount BEGIN
					IF EXISTS ( SELECT 1 FROM #sDataSet_SetFinanceAppsApiAuthTranDtl
								WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
					BEGIN
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
						UPDATE #sDataSet_SetFinanceAppsApiAuthTranDtl
						SET RowID = @sRowID WHERE RowNum = @sCurrIndex
					END
				SET @sCurrIndex = @sCurrIndex + 1;
			END	
			
			INSERT INTO dbo.FinanceAppsApiAuthTranDtl
			(
			    RowID,
			    RefRowID,
			    ProcessID,
			    StartDateTime,
			    QueryStr
			)
			SELECT	RowID,
					RefRowID,
					ProcessID,
					StartDateTime,
					QueryStr
			FROM #sDataSet_SetFinanceAppsApiAuthTranDtl
			WHERE RecordState = 'I'
		END

		IF EXISTS(SELECT 1
			      FROM #sDataSet_SetFinanceAppsApiAuthTranDtl
				  WHERE RecordState = 'U')
		BEGIN
			UPDATE aatd
			SET	aatd.RefRowID = tmp.RefRowID,
				aatd.ProcessID = tmp.ProcessID,
				aatd.StartDateTime = tmp.StartDateTime,
				aatd.QueryStr = tmp.QueryStr
            FROM dbo.FinanceAppsApiAuthTranDtl aatd
			INNER JOIN #sDataSet_SetFinanceAppsApiAuthTranDtl tmp ON tmp.RowID = aatd.RowID
			WHERE tmp.RecordState = 'U'
		END

		IF EXISTS(SELECT 1
				  FROM #sDataSet_SetFinanceAppsApiAuthTranDtl
				  WHERE RecordState = 'D')
		BEGIN
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
		END
	
        -- Return RowID affected
		IF (@pReturnResultSet = 'Y')
		BEGIN
			SELECT RowID = RowID 
			FROM #sDataSet_SetFinanceAppsApiAuthTranDtl
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
			
	END TRY
	BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
	END CATCH

	IF OBJECT_ID('tempdb..#sBaseDataSet_SetFinanceAppsApiAuthTranDtl') IS NOT NULL
            DROP TABLE #sBaseDataSet_SetFinanceAppsApiAuthTranDtl;

	IF OBJECT_ID('tempdb..#sDataSet_SetFinanceAppsApiAuthTranDtl') IS NOT NULL
            DROP TABLE #sDataSet_SetFinanceAppsApiAuthTranDtl;
END








GO
