SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetFinAppLoginStatus]
(
	/*
		API Table
		Remark:OP#36912, UE APPS API, 登錄賬號的狀態
	*/

	@pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
    @pJson NVARCHAR(MAX) ,    
	@pMainCompNo INT,  	  
	--@pAppType VARCHAR(20),--2021 Add AppType -kim 
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sThisTableName  VARCHAR(50) = 'FinAppsLoginStatus',
            @sBeginTranCount	INT = 0 ,          
			@sNow				DATETIME2 = dbo.fnUTC8Now(),

			@sTestMode			INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken		VARCHAR(64) = '',			 
			@sLastUpdDT			DATETIME2(7) = dbo.fnUTC8Now();  -- For Checking Update is valid

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	CREATE TABLE #sBaseDataSet_SetFinanceAppsLoginStatus(
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7)
	)

	CREATE TABLE #sDataSet_SetFinanceAppsLoginStatus(
		RowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
		DialCode VARCHAR(5),
		Tel VARCHAR(20),
		CrtTimestamp DATETIME2(7),
        AppsLoginContinueFailCnt INT,
		AppsLastLoginSuccess DATETIME2(7),
		AppsLastLoginFail DATETIME2(7),
		AppsLastLock DATETIME2(7),
		AppsLastLockContinueFailCnt INT,
		AppsLastFreeLock DATETIME2(7),
		AppsIdLastLogin VARCHAR(80),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		AppType  VARCHAR(20),--2021 Add AppType
		RecordState VARCHAR(1)
	); 
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO #sBaseDataSet_SetFinanceAppsLoginStatus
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

	IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetFinanceAppsLoginStatus ds)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(ds.TestMode, 0),
			@sNonceToken = ISNULL(ds.NonceToken, ''),
			@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
		FROM #sBaseDataSet_SetFinanceAppsLoginStatus ds
	END

	INSERT INTO #sDataSet_SetFinanceAppsLoginStatus
	(
	    DialCode,
	    Tel,
		CrtTimestamp,
	    AppsLoginContinueFailCnt,
	    AppsLastLoginSuccess,
	    AppsLastLoginFail,
	    AppsLastLock,
	    AppsLastLockContinueFailCnt,
	    AppsLastFreeLock,
	    AppsIdLastLogin,
		UpdBy,
		UpdDT,
		AppType,--2021 Add AppType
	    RecordState
	)
	SELECT  DialCode,
			Tel,
			CrtTimestamp,
			AppsLoginContinueFailCnt,
			AppsLastLoginSuccess,
			AppsLastLoginFail,
			AppsLastLock,
			AppsLastLockContinueFailCnt,
			AppsLastFreeLock,
			AppsIdLastLogin,
			UpdBy,
			UpdDT,
			AppType,--2021 Add AppType
			RecordState
	FROM OPENJSON(@pJson) 		
	WITH (
		DialCode VARCHAR(5),
		Tel VARCHAR(20),
		CrtTimestamp DATETIME2(7),
        AppsLoginContinueFailCnt INT,
		AppsLastLoginSuccess DATETIME2(7),
		AppsLastLoginFail DATETIME2(7),
		AppsLastLock DATETIME2(7),
		AppsLastLockContinueFailCnt INT,
		AppsLastFreeLock DATETIME2(7),
		AppsIdLastLogin VARCHAR(80),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		AppType  VARCHAR(20),--2021 Add AppType
		RecordState VARCHAR(1)
	);
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END


	    IF EXISTS(SELECT 1
				  FROM #sDataSet_SetFinanceAppsLoginStatus
				  WHERE RecordState = 'I')
		BEGIN
			INSERT INTO dbo.FinAppLoginStatus
			(
			    DialCode,
			    Tel,
			    CrtTimestamp,
			    AppsLoginContinueFailCnt,
			    AppsLastLoginSuccess,
			    AppsLastLoginFail,
			    AppsLastLock,
			    AppsLastLockContinueFailCnt,
			    AppsLastFreeLock,
			    AppsIdLastLogin,
				UpdBy,
			    UpdDT,
				AppType--2021 Add AppType
			)
			SELECT DialCode,
				   Tel,
				   @sNow AS CrtTimestamp,
				   AppsLoginContinueFailCnt,
				   AppsLastLoginSuccess,
				   AppsLastLoginFail,
				   AppsLastLock,
				   AppsLastLockContinueFailCnt,
				   AppsLastFreeLock,
				   AppsIdLastLogin,
				   UpdBy,
				   @sNow AS UpdDT,
				   AppType --2021 Add AppType -kim 
			FROM  #sDataSet_SetFinanceAppsLoginStatus
			WHERE RecordState = 'I' 

		END



		IF EXISTS(SELECT 1
			      FROM #sDataSet_SetFinanceAppsLoginStatus
				  WHERE RecordState = 'U')
		BEGIN
			UPDATE als
			SET	 als.CrtTimestamp = ds.CrtTimestamp,
				 als.AppsLoginContinueFailCnt = ds.AppsLoginContinueFailCnt,
				 als.AppsLastLoginSuccess = ds.AppsLastLoginSuccess,
				 als.AppsLastLoginFail = ds.AppsLastLoginFail,
				 als.AppsLastLock = ds.AppsLastLock,
				 als.AppsLastLockContinueFailCnt = ds.AppsLastLockContinueFailCnt,
				 als.AppsLastFreeLock = ds.AppsLastFreeLock,
				 als.AppsIdLastLogin = ds.AppsIdLastLogin,
				 als.UpdBy = ds.UpdBy,
				 als.UpdDT = @sNow
				  
            FROM dbo.FinAppLoginStatus als
			INNER JOIN #sDataSet_SetFinanceAppsLoginStatus ds ON ds.DialCode = als.DialCode AND ds.Tel = als.Tel
			WHERE ds.RecordState = 'U' 
			AND als.AppType = ds.AppType --2021 Add AppType -kim 
		END

		IF EXISTS(SELECT 1
				  FROM #sDataSet_SetFinanceAppsLoginStatus
				  WHERE RecordState = 'D')
		BEGIN
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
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

	IF OBJECT_ID('tempdb..#sBaseDataSet_SetFinanceAppsLoginStatus') IS NOT NULL
            DROP TABLE #sBaseDataSet_SetFinanceAppsLoginStatus;

	IF OBJECT_ID('tempdb..#sDataSet_SetFinanceAppsLoginStatus') IS NOT NULL
            DROP TABLE #sDataSet_SetFinanceAppsLoginStatus;
END














GO
