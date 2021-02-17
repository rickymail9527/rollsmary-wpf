SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetFinanceAppsApiReceiveTran]
(
	/*
		API Key Table
		Remark: API

		DECLARE @pErrCode INT = 0 ,
				@pErrMsg NVARCHAR(200);
		EXEC  [spa].[SetFinanceAppsApiReceiveTran] 
		N'{
					"TestMode": "0",
					"NonceToken": "",
					"LastUpdDT": "2019-06-21 11:33:23.46"
				}',
		N'{
			"RowID": 0,
			"CrtTimestamp":"2020-03-22 15:34:29.933",
			"ApiName": "FinanceApps/SetIVR",
			"CheckKey": "99000000010066",
			"UUID":"20190806183543700_1000_UEAPPS",
			"RecordState":"I"}'
			,0,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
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

	DECLARE @sThisTableName		VARCHAR(50) = 'FinanceAppsApiReceiveTran',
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

	CREATE TABLE #sBaseDataSet_SetFinanceAppsApiReceiveTran(
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7)
	)

	CREATE TABLE #sDataSet_SetFinanceAppsApiReceiveTran(
		RowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
	    CrtTimestamp DATETIME2(7),
		ApiName VARCHAR(50),
		CheckKey VARCHAR(200),
		UUID VARCHAR(30),
		RecordState VARCHAR(1)
	); 

	INSERT INTO #sBaseDataSet_SetFinanceAppsApiReceiveTran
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

	IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetFinanceAppsApiReceiveTran ds)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(ds.TestMode, 0),
			@sNonceToken = ISNULL(ds.NonceToken, ''),
			@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
		FROM #sBaseDataSet_SetFinanceAppsApiReceiveTran ds
	END

	INSERT INTO #sDataSet_SetFinanceAppsApiReceiveTran
	(
	    RowID,
		CrtTimestamp,
		ApiName,
		CheckKey,
		UUID,
		RecordState
	)
	SELECT  RowID,
			CrtTimestamp,
			ApiName,
			CheckKey,
			UUID,
			RecordState
	FROM OPENJSON(@pJson) 		
	WITH (
		RowID BIGINT,
	    CrtTimestamp DATETIME2(7),
		ApiName VARCHAR(50),
		CheckKey VARCHAR(200),
		UUID VARCHAR(30),
		RecordState VARCHAR(1)
	);
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		--Checking
		IF EXISTS(SELECT 1 
			      FROM #sDataSet_SetFinanceAppsApiReceiveTran ds
				  INNER JOIN dbo.FinanceAppsApiReceiveTran art ON art.ApiName = ds.ApiName AND art.CheckKey = ds.CheckKey)
		BEGIN
			SET @pErrCode = '8023';
			SET @pErrMsg = N'ERR_RECORDS_ALREADY_EXISTS';
			RAISERROR (@pErrMsg, 16, 1);     
		END

		IF EXISTS(SELECT 1
			      FROM #sDataSet_SetFinanceAppsApiReceiveTran ds
				  GROUP BY ds.ApiName,ds.CheckKey 
				  HAVING COUNT(1) > 1)
		BEGIN
			SET @pErrCode = '8024';
			SET @pErrMsg = N'ERR_EXIST_REPEATED_RECORDS';
			RAISERROR (@pErrMsg, 16, 1);    
		END

		IF EXISTS(SELECT 1
				  FROM #sDataSet_SetFinanceAppsApiReceiveTran
				  WHERE RecordState = 'I')
		BEGIN
			-- Set RowID by Sequence
			UPDATE #sDataSet_SetFinanceAppsApiReceiveTran
			SET RowID = 0 
			WHERE RecordState = 'I';

			SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetFinanceAppsApiReceiveTran

			WHILE @sCurrIndex <= @sRecCount BEGIN
					IF EXISTS ( SELECT 1 
								FROM #sDataSet_SetFinanceAppsApiReceiveTran
								WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
					BEGIN
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
						UPDATE #sDataSet_SetFinanceAppsApiReceiveTran
						SET RowID = @sRowID WHERE RowNum = @sCurrIndex
					END
				SET @sCurrIndex = @sCurrIndex + 1;
			END	 

			INSERT INTO dbo.FinanceAppsApiReceiveTran
			(
			    RowID,
			    CrtTimestamp,
			    ApiName,
			    CheckKey,
			    UUID
			)
			SELECT	RowID,
					CrtTimestamp,
					ApiName,
					CheckKey,
					UUID
			FROM #sDataSet_SetFinanceAppsApiReceiveTran
			WHERE RecordState = 'I'
		END

		IF EXISTS(SELECT 1
			      FROM #sDataSet_SetFinanceAppsApiReceiveTran
				  WHERE RecordState = 'U')
		BEGIN
			SET @pErrCode = 1;
			RAISERROR ('Updated operation is not allowed', 16, 1);
		END

		IF EXISTS(SELECT 1
				  FROM #sDataSet_SetFinanceAppsApiReceiveTran
				  WHERE RecordState = 'D')
		BEGIN
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
		END
	
        -- Return RowID affected
		IF (@pReturnResultSet = 'Y')
		BEGIN
			SELECT RowID = RowID 
			FROM #sDataSet_SetFinanceAppsApiReceiveTran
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

	IF OBJECT_ID('tempdb..#sBaseDataSet_SetFinanceAppsApiReceiveTran') IS NOT NULL
            DROP TABLE #sBaseDataSet_SetFinanceAppsApiReceiveTran;

	IF OBJECT_ID('tempdb..#sDataSet_SetFinanceAppsApiReceiveTran') IS NOT NULL
            DROP TABLE #sDataSet_SetFinanceAppsApiReceiveTran;
END









GO
