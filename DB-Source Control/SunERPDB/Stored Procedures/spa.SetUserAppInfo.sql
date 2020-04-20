SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetUserAppInfo]
	/*
		Login / Logout call

		DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
		EXEC spa.SetUserAppInfo @pCompNo = 80,                 -- int
								@pCageCodeIn = '8000000001',            -- varchar(14)
								@pUserRID = 36000000010000,                -- bigint
								@pMacAddress = '88061ED4-16E8-4478-B8EF-CA5401507154',            -- varchar(100)
								@pAppName = 'PITPAD',               -- varchar(50)
								@pAppAction = 'LOGIN',             -- varchar(20)
								@pTestMode = 0,               -- int
								@pErrCode = @pErrCode OUTPUT, -- int
								@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	*/
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
	@pUserRID		BIGINT,
	@pMacAddress	VARCHAR(100),
	@pAppName		VARCHAR(50),
	@pAppAction		VARCHAR(20),
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	CREATE TABLE #sTmpUserAppInfoLog
    (
        RowID			BIGINT, 
		CompNo			INT, 
		CageCodeIn		VARCHAR(14), 
		CrtTimestamp	DATETIME2(7), 
		UserRID			BIGINT, 
		MacAddress		VARCHAR(100), 
		AppName			VARCHAR(50), 
		AppAction		VARCHAR(20), 
		RecStatus		CHAR(1), 
		UpdDT			DATETIME2(7),
		RecordState		VARCHAR(1)
    );

	DECLARE	
		@sNow					DATETIME2(7) = dbo.fnUTC8Now(),
		@sXML					XML,	
		@sBeginTranCount		INT = 0,
		@sCount					INT

	IF (SELECT COUNT(*) FROM RollsMary.dbo.mUsr mu WHERE mu.RowID = @pUserRID AND mu.wUsrId = 'Admin10') > 0 BEGIN
		RETURN;
	END

	IF (@pAppAction <> 'LOGOUT') BEGIN
		IF (SELECT COUNT(*) FROM dbo.UserAppInfoLog uail
			WHERE 
				uail.UserRID = @pUserRID
				AND uail.MacAddress = @pMacAddress
				AND uail.AppName = @pAppName
				AND uail.AppAction = @pAppAction
				AND uail.RecStatus = 'A') = 0
		BEGIN
			INSERT INTO #sTmpUserAppInfoLog
			(
				RowID,
				CompNo,
				CageCodeIn,
				CrtTimestamp,
				UserRID,
				MacAddress,
				AppName,
				AppAction,
				RecStatus,
				UpdDT,
				RecordState
			)
			SELECT 
				0 AS RowID,
				@pCompNo AS CompNo,
				@pCageCodeIn AS CageCodeIn,
				@sNow AS CrtTimestamp,
				@pUserRID AS UserRID,
				@pMacAddress AS MacAddress,
				@pAppName AS AppName,
				@pAppAction AS AppAction,
				'A' AS RecStatus,
				@sNow AS UpdDT,
				'I'
		END
		ELSE
		BEGIN
			INSERT INTO #sTmpUserAppInfoLog
			(
				RowID,
				CompNo,
				CageCodeIn,
				CrtTimestamp,
				UserRID,
				MacAddress,
				AppName,
				AppAction,
				RecStatus,
				UpdDT,
				RecordState
			)
			SELECT 
				uail.RowID,
				@pCompNo AS CompNo,
				@pCageCodeIn AS CageCodeIn,
				uail.CrtTimestamp,
				uail.UserRID,
				uail.MacAddress,
				uail.AppName,
				uail.AppAction,
				uail.RecStatus,
				@sNow AS UpdDT,
				'U'
			FROM dbo.UserAppInfoLog uail
			WHERE
				uail.UserRID = @pUserRID
				AND uail.MacAddress = @pMacAddress
				AND uail.AppName = @pAppName
				AND uail.AppAction = @pAppAction
				AND uail.RecStatus = 'A'
		END

		INSERT INTO #sTmpUserAppInfoLog
		(
			RowID,
			CompNo,
			CageCodeIn,
			CrtTimestamp,
			UserRID,
			MacAddress,
			AppName,
			AppAction,
			RecStatus,
			UpdDT,
			RecordState
		)
		SELECT 
			uail.RowID,
			uail.CompNo,
			uail.CageCodeIn,
			uail.CrtTimestamp,
			uail.UserRID,
			uail.MacAddress,
			uail.AppName,
			uail.AppAction,
			'T' AS RecStatus,
			@sNow AS UpdDT,
			'U'
		FROM dbo.UserAppInfoLog uail
		WHERE
			uail.UserRID = @pUserRID
			AND uail.MacAddress <> @pMacAddress
			AND uail.AppName = @pAppName
			AND uail.AppAction = @pAppAction
			AND uail.RecStatus = 'A'
	END
	ELSE 
	BEGIN	
		INSERT INTO #sTmpUserAppInfoLog
		(
			RowID,
			CompNo,
			CageCodeIn,
			CrtTimestamp,
			UserRID,
			MacAddress,
			AppName,
			AppAction,
			RecStatus,
			UpdDT,
			RecordState
		)
		SELECT 
			uail.RowID,
			uail.CompNo,
			uail.CageCodeIn,
			uail.CrtTimestamp,
			uail.UserRID,
			uail.MacAddress,
			uail.AppName,
			uail.AppAction,
			'T' AS RecStatus,
			@sNow AS UpdDT,
			'U'
		FROM dbo.UserAppInfoLog uail
		WHERE
			uail.UserRID = @pUserRID
			AND @pMacAddress = @pMacAddress
			AND uail.AppName = @pAppName
			AND uail.AppAction = 'LOGIN'
			AND uail.RecStatus = 'A'
	END

	SET @sBeginTranCount = @@trancount;

	SELECT @sCount = COUNT(*) FROM #sTmpUserAppInfoLog stuail

	IF (@sCount > 0) 
	BEGIN
		BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
			IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN
			END

			SET @sXML = ''
			SELECT @sXML = (
				SELECT 
					stuail.RowID,
					stuail.CompNo,
					stuail.CageCodeIn,
					stuail.CrtTimestamp,
					stuail.UserRID,
					stuail.MacAddress,
					stuail.AppName,
					stuail.AppAction,
					stuail.RecStatus,
					stuail.UpdDT,
					stuail.RecordState 
				FROM #sTmpUserAppInfoLog stuail
				FOR XML RAW('Record'),
				ROOT('DataSet')
				);

			EXEC spa.SetUserAppInfoLog @pXML = @sXML,                 -- xml
									   @pMainCompNo = @pCompNo,             -- int
									   @pTestMode = @pTestMode,               -- int
									   @pIsReturnRID = 'N',           -- varchar(1)
									   @pNonceToken = NULL,            -- varchar(64)
									   @pErrCode = @pErrCode OUTPUT, -- int
									   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
			IF @pErrCode > 0 BEGIN
				SET @pErrCode = 1;
				RAISERROR (@pErrMsg, 16, 1);
			END

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
        		IF @pTestMode = 1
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
				@sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
				SET @sErrorNum = ERROR_NUMBER(); 
				SET @sCatchErrorMessage = ERROR_MESSAGE(); 
				SET @xstate = XACT_STATE(); 
				SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
			IF ISNULL(@pErrCode, 0) = 0 BEGIN
        		SET @pErrCode = 999;
			END
			SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
			IF @sBeginTranCount = 0 BEGIN
				IF @xstate <> 0
				ROLLBACK;
			        
			-- Write Log
  			EXEC spa.WriteErrorLog @pCompNo, @pCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
			END
			ELSE
				THROW
		END CATCH
	END

	IF OBJECT_ID('tempdb..#sTmpUserAppInfoLog') IS NOT NULL 
		DROP TABLE #sTmpUserAppInfoLog
END
GO
