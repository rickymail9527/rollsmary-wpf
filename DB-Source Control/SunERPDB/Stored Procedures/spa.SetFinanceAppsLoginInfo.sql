SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetFinanceAppsLoginInfo]
(
	/*
		API Table
		Remark:密碼登入
	*/

	@pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
    @pJson NVARCHAR(MAX) ,    
	@pMainCompNo INT,  	  
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT


)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sThisTableName  VARCHAR(50) = 'FinanceAppsLoginInfo',
            @sBeginTranCount	INT = 0 ,          
			@sNow				DATETIME2 = dbo.fnUTC8Now(),

			@sTestMode			INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken		VARCHAR(64) = '',			 
			@sLastUpdDT			DATETIME2(7) = dbo.fnUTC8Now();  -- For Checking Update is valid

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	CREATE TABLE #sBaseDataSet_SetFinanceAppsLoginInfo(
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7)
	)

	CREATE TABLE #sDataSet_SetFinanceAppsLoginInfo(
		RowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
		DialCode VARCHAR(5),
		Tel VARCHAR(20),
		AgentCodeIn VARCHAR(14),
		IsActive VARCHAR(1),
		AppsPassword VARCHAR(100),
		AppsPrivatePassword VARCHAR(100),
        CrtTimestamp DATETIME2(7),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		RecordState VARCHAR(1),
		NeedSpecialOTP  NVARCHAR(1),
		SysStatus VARCHAR(1),
		InactiveLogout	VARCHAR(1),
		NeedAuth		VARCHAR(1)
	); 
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO #sBaseDataSet_SetFinanceAppsLoginInfo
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

	IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetFinanceAppsLoginInfo ds)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(ds.TestMode, 0),
			@sNonceToken = ISNULL(ds.NonceToken, ''),
			@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
		FROM #sBaseDataSet_SetFinanceAppsLoginInfo ds
	END

	INSERT INTO #sDataSet_SetFinanceAppsLoginInfo
	(
		DialCode,
		Tel,
		AgentCodeIn ,
		IsActive,
		AppsPassword,
		AppsPrivatePassword,
		CrtTimestamp,
		UpdBy,
		UpdDT,
		RecordState,
		NeedSpecialOTP,
		SysStatus,
		InactiveLogout,
		NeedAuth
	)
	SELECT  DialCode,
			Tel,
			AgentCodeIn ,
			IsActive,
			AppsPassword,
			AppsPrivatePassword,
			CrtTimestamp,
			UpdBy,
			UpdDT,
			RecordState,
			NeedSpecialOTP,
			SysStatus,
			InactiveLogout,
			NeedAuth
	FROM OPENJSON(@pJson) 		
	WITH (
		DialCode VARCHAR(5),
		Tel VARCHAR(20),
		AgentCodeIn VARCHAR(14),
		IsActive VARCHAR(1),
		AppsPassword VARCHAR(100),
		AppsPrivatePassword VARCHAR(100),
        CrtTimestamp DATETIME2(7),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		RecordState VARCHAR(1),
		NeedSpecialOTP NVARCHAR(1),
		SysStatus VARCHAR(1),
		InactiveLogout	VARCHAR(1),
		NeedAuth		VARCHAR(1)
	);
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

	    IF EXISTS(SELECT 1
				  FROM #sDataSet_SetFinanceAppsLoginInfo
				  WHERE RecordState = 'I')
		BEGIN
			INSERT INTO dbo.FinanceAppsLoginInfo
			(
			    DialCode,
			    Tel,
				AgentCodeIn,
			    IsActive,
			    AppsPassword,
				AppsPrivatePassword,
			    CrtTimestamp,
				UpdBy,
			    UpdDT
			)
			SELECT DialCode,
				   Tel,
				   AgentCodeIn,
				   IsActive,
				   AppsPassword,
				   AppsPrivatePassword,
				   CrtTimestamp,
				   UpdBy,
				   UpdDT
			FROM  #sDataSet_SetFinanceAppsLoginInfo
			WHERE RecordState = 'I' 
		END

		IF EXISTS(SELECT 1
			      FROM #sDataSet_SetFinanceAppsLoginInfo
				  WHERE RecordState = 'U')
		BEGIN
			UPDATE ali
			SET	 ali.IsActive = ISNULL(ds.IsActive, ali.IsActive),
				 ali.AppsPassword = ISNULL(ds.AppsPassword, ali.AppsPassword),
				 ali.AppsPrivatePassword = ISNULL(ds.AppsPrivatePassword, ali.AppsPrivatePassword),
				 ali.CrtTimestamp = ISNULL(ds.CrtTimestamp, ali.CrtTimestamp),
				 ali.UpdBy = ISNULL(ds.UpdBy, ali.UpdBy),
				 ali.UpdDT = @sNow,
				 ali.NeedSpecialOTP = ISNULL(ds.NeedSpecialOTP, ali.NeedSpecialOTP),
				 ali.SysStatus = ISNULL(ds.SysStatus, ali.SysStatus),
				 ali.InactiveLogout = ISNULL(ds.InactiveLogout, ali.InactiveLogout),
				 ali.NeedAuth = ISNULL(ds.NeedAuth, ali.NeedAuth)
            FROM dbo.FinanceAppsLoginInfo ali
			INNER JOIN #sDataSet_SetFinanceAppsLoginInfo ds ON ds.DialCode = ali.DialCode AND ds.Tel = ali.Tel AND (ds.AgentCodeIn = ali.AgentCodeIn OR ds.AgentCodeIn IS NULL)
			WHERE ds.RecordState = 'U'
			AND   ali.IsActive = 'Y'
		END

		IF EXISTS(SELECT 1
				  FROM #sDataSet_SetFinanceAppsLoginInfo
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

	IF OBJECT_ID('tempdb..#sBaseDataSet_SetAppsLoginInfo') IS NOT NULL
            DROP TABLE #sBaseDataSet_SetAppsLoginInfo;

	IF OBJECT_ID('tempdb..#sDataSet_SetAppsLoginInfo') IS NOT NULL
            DROP TABLE #sDataSet_SetAppsLoginInfo;
END

GO
