SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetFinanceAppsApiAuthTran]
(
	/*
		API Key Table
		Remark:OP#36912, API, 密碼認證

		DECLARE @pErrCode INT = 0 ,
				@pErrMsg NVARCHAR(200);
		EXEC  [spa].[SetFinanceAppsApiAuthTran] 
		N'{
					"TestMode": "0",
					"NonceToken": "",
					"LastUpdDT": "2019-06-21 11:33:23.46"
				}',
		N'{
			"RowID": 0,
			"RecType": "UEAPPS",
			"ProcessType": "REQUEST",
			"AgentCodeIn":"1000031235",
			"DialCode": "853",
			"Tel": "62880000",
			"AgentCodeIn_Auth": "",
			"CrtTimestamp":"2020-03-22 15:34:29.933",
			"ReferGuid":"",
			"UUID":"",
			"OneTimePassword": "123456",
			"PasswordType": "",
			"RecStatus": "O",
			"FailCnt": 0,
			"SysFailCnt": 0,
			"ResetOTPCnt":0,
			"IVRFailCnt":0,
			"RecordState":"I"}'
			,0,'Y','MACAU',@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	*/

	@pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
    @pJson NVARCHAR(MAX) ,    
	@pMainCompNo INT,  	  
	@pReturnResultSet CHAR(1) = 'N',
	--@pAppType        VARCHAR(20), --2021 Add AppType -kim 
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

	DECLARE @sThisTableName		VARCHAR(50) = 'FinanceAppsApiAuthTran',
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

	CREATE TABLE #sBaseDataSet_SetFinanceAppsApiAuthTran(
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7)
	)

	CREATE TABLE #sDataSet_SetFinanceAppsApiAuthTran(
		RowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
	    RecType VARCHAR(20),
	    ProcessType VARCHAR(50),
	    AgentCodeIn VARCHAR(14),
		DialCode VARCHAR(5),
		Tel VARCHAR(20),
	    AgentCodeIn_Auth VARCHAR(14),
	    CrtTimestamp DATETIME2(7),
		ReferGuid VARCHAR(50),
		UUID VARCHAR(30),
	    OneTimePassword VARCHAR(10),
		PasswordType VARCHAR(10),
	    RecStatus VARCHAR(1),
	    FailCnt INT,
	    SysFailCnt INT,
	    ResetOTPCnt INT,
	    IVRFailCnt INT,
		AppType VARCHAR(20),
		RecordState VARCHAR(1)
	); 

	INSERT INTO #sBaseDataSet_SetFinanceAppsApiAuthTran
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

	IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetFinanceAppsApiAuthTran ds)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(ds.TestMode, 0),
			@sNonceToken = ISNULL(ds.NonceToken, ''),
			@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
		FROM #sBaseDataSet_SetFinanceAppsApiAuthTran ds
	END

	INSERT INTO #sDataSet_SetFinanceAppsApiAuthTran
	(
	    RowID,
	    RecType,
	    ProcessType,
	    AgentCodeIn,
	    DialCode,
	    Tel,
	    AgentCodeIn_Auth,
	    CrtTimestamp,
		ReferGuid,
		UUID,
	    OneTimePassword,
		PasswordType,
	    RecStatus,
	    FailCnt,
	    SysFailCnt,
	    ResetOTPCnt,
	    IVRFailCnt,
		AppType,
		RecordState
	)
	SELECT  RowID,
			RecType,
			ProcessType,
			AgentCodeIn,
			DialCode,
			Tel,
			AgentCodeIn_Auth,
			CrtTimestamp,
			ReferGuid,
			UUID,
			OneTimePassword,
			PasswordType,
			RecStatus,
			FailCnt,
			SysFailCnt,
			ResetOTPCnt,
			IVRFailCnt,
			AppType,
			RecordState
	FROM OPENJSON(@pJson) 		
	WITH (
		RowID BIGINT,
	    RecType VARCHAR(20),
	    ProcessType VARCHAR(50),
	    AgentCodeIn VARCHAR(14),
		DialCode VARCHAR(5),
		Tel VARCHAR(20),
	    AgentCodeIn_Auth VARCHAR(14),
	    CrtTimestamp DATETIME2(7),
		ReferGuid VARCHAR(50),
		UUID VARCHAR(30),
	    OneTimePassword VARCHAR(10),
		PasswordType VARCHAR(10),
	    RecStatus VARCHAR(1),
	    FailCnt INT,
	    SysFailCnt INT,
	    ResetOTPCnt INT,
	    IVRFailCnt INT,
		AppType VARCHAR(20),
		RecordState VARCHAR(1)
	);
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF EXISTS(SELECT 1
				  FROM #sDataSet_SetFinanceAppsApiAuthTran
				  WHERE RecordState = 'I')
		BEGIN
			-- Set RowID by Sequence
			UPDATE #sDataSet_SetFinanceAppsApiAuthTran
			SET RowID = 0 
			WHERE RecordState = 'I';

			SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetFinanceAppsApiAuthTran

			WHILE @sCurrIndex <= @sRecCount BEGIN
					IF EXISTS ( SELECT 1 FROM #sDataSet_SetFinanceAppsApiAuthTran
								WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
					BEGIN
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
						UPDATE #sDataSet_SetFinanceAppsApiAuthTran
						SET RowID = @sRowID WHERE RowNum = @sCurrIndex
					END
				SET @sCurrIndex = @sCurrIndex + 1;
			END	 

			INSERT INTO dbo.FinanceAppsApiAuthTran
			(
			    RowID,
			    RecType,
			    ProcessType,
			    AgentCodeIn,
			    DialCode,
			    Tel,
			    AgentCodeIn_Auth,
			    CrtTimestamp,
				ReferGuid,
				UUID,
			    OneTimePassword,
				PasswordType,
			    RecStatus,
			    FailCnt,
			    SysFailCnt,
			    ResetOTPCnt,
			    IVRFailCnt,
				AppType
			)
			SELECT	RowID,
					RecType,
					ProcessType,
					AgentCodeIn,
					DialCode,
					Tel,
					AgentCodeIn_Auth,
					CrtTimestamp,
					ReferGuid,
					UUID,
					OneTimePassword,
					PasswordType,
					RecStatus,
					FailCnt,
					SysFailCnt,
					ResetOTPCnt,
					IVRFailCnt,
					AppType  --2021 Add AppType -kim 
			FROM #sDataSet_SetFinanceAppsApiAuthTran
			WHERE RecordState = 'I'
		END

		IF EXISTS(SELECT 1
			      FROM #sDataSet_SetFinanceAppsApiAuthTran
				  WHERE RecordState = 'U')
		BEGIN
			UPDATE aat
			SET	aat.RecType = tmp.RecType,
				aat.ProcessType = tmp.ProcessType,
				aat.AgentCodeIn = tmp.AgentCodeIn,
				aat.DialCode = tmp.DialCode,
				aat.Tel = tmp.Tel,
				aat.AgentCodeIn_Auth = tmp.AgentCodeIn_Auth,
				aat.CrtTimestamp = tmp.CrtTimestamp,
				aat.ReferGuid = tmp.ReferGuid,
				aat.UUID = tmp.UUID,
				aat.OneTimePassword = tmp.OneTimePassword,
				aat.PasswordType = tmp.PasswordType,
				aat.RecStatus = tmp.RecStatus,
				aat.FailCnt = tmp.FailCnt,
				aat.SysFailCnt = tmp.SysFailCnt,
				aat.ResetOTPCnt = tmp.ResetOTPCnt,
				aat.IVRFailCnt = tmp.IVRFailCnt,
				aat.AppType = tmp.AppType --2021 Add AppType -kim 
            FROM dbo.FinanceAppsApiAuthTran aat
			INNER JOIN #sDataSet_SetFinanceAppsApiAuthTran tmp ON tmp.RowID = aat.RowID
			WHERE tmp.RecordState = 'U'
		END

		IF EXISTS(SELECT 1
				  FROM #sDataSet_SetFinanceAppsApiAuthTran
				  WHERE RecordState = 'D')
		BEGIN
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
		END
	
        -- Return RowID affected
		IF (@pReturnResultSet = 'Y')
		BEGIN
			SELECT RowID = RowID 
			FROM #sDataSet_SetFinanceAppsApiAuthTran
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

	IF OBJECT_ID('tempdb..#sBaseDataSet_SetFinanceAppsApiAuthTran') IS NOT NULL
            DROP TABLE #sBaseDataSet_SetFinanceAppsApiAuthTran;

	IF OBJECT_ID('tempdb..#sDataSet_SetFinanceAppsApiAuthTran') IS NOT NULL
            DROP TABLE #sDataSet_SetFinanceAppsApiAuthTran;
END










GO
