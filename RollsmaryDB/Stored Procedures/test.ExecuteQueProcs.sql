SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[ExecuteQueProcs]
	/*
		版面: Execute Queue Process
		Special Handle: 回贈
		exec [test].[ExecuteQueProcs] '10000000099147'
	*/
	@pRowId BIGINT,
	@pRtnBatchNo NVARCHAR(30) = '' OUTPUT
AS
BEGIN
	DECLARE @pErrCode INT = 0,
		    @pErrMsg NVARCHAR(200)='OK',
			@dProcsType VARCHAR(50),
			@dSpName VARCHAR(50),
			@dSpParam NVARCHAR(MAX),
			@dStatus  VARCHAR(1),
			@vSqlStr NVARCHAR(MAX),
			@vUserId BIGINT

	BEGIN TRY

		SET NOCOUNT ON;
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		BEGIN TRAN
		--SELECT TOP 1 @vUserId = RowID FROM mUsr WHERE wUsrId = 'SYSTEM'
		--UPDATE eQueProcs SET wStatus = 'P', wUpdBy = @vUserId, wUpdDt = GETDATE() WHERE RowID = @pRowId
		SELECT @dSpName = wSpName, @dSpParam = wSpParam, @dProcsType = wProcsType, @dStatus = wStatus FROM eQueProcs WHERE RowID = @pRowId
		SET @vSqlStr = N'EXEC ' + @dSpName + N' ' + @dSpParam-- + N', @pErrCode=@pErrCode OUTPUT, @pErrMsg=@pErrMsg OUTPUT'
		
		DECLARE @pRtnGuid VARCHAR(30) = '';

		IF @dStatus = 'C'
		BEGIN
			SET  @pErrMsg = 'OK';
			PRINT('Status is C, No Changed')
		END
		ELSE
		BEGIN
			print('Status Other');
			print(@pErrCode);
			IF @dProcsType = 'CHIPINTGRP' BEGIN
				EXEC sp_executesql 
				@vSqlStr,
				N'@pRtnBatchNo AS NVARCHAR(17) OUTPUT, @pErrCode AS INT OUTPUT, @pErrMsg AS NVARCHAR(200) OUTPUT',
				@pRtnBatchNo = @pRtnBatchNo OUTPUT,
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT
			END
			ELSE IF @dProcsType = 'MONTHLYINT' BEGIN

				EXEC sp_executesql 
				@vSqlStr,
				N'@pRtnGuid AS NVARCHAR(30) OUTPUT, @pErrCode AS INT OUTPUT, @pErrMsg AS NVARCHAR(200) OUTPUT',
				@pRtnGuid = @pRtnGuid OUTPUT,
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT

				SET @pRtnBatchNo = @pRtnGuid;
			END
			ELSE IF @dProcsType = 'MTHENDBPOINTPAY' BEGIN

				EXEC sp_executesql 
				@vSqlStr,
				N'@pRtnGuid AS NVARCHAR(30) OUTPUT, @pErrCode AS INT OUTPUT, @pErrMsg AS NVARCHAR(200) OUTPUT',
				@pRtnGuid = @pRtnGuid OUTPUT,
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT

				SET @pRtnBatchNo = @pRtnGuid;
			END
			ELSE IF @dProcsType = 'IOUWARNSMS' BEGIN
				SET @pErrCode = 0;
			END		
			ELSE IF @dProcsType  = 'SCMV3_TELEBET_EXCHANGE' BEGIN 
				--OP#19874, R#55392  ExchangeData加上Queue處理發SMS  2019-01-25 
				SELECT @vSqlStr as v1sqlsTR;
				EXEC sp_executesql 
				@vSqlStr
				--N'@pRtnGuid AS NVARCHAR(30) OUTPUT, @pErrCode AS INT OUTPUT, @pErrMsg AS NVARCHAR(200) OUTPUT',
				--@pRtnGuid = @pRtnGuid OUTPUT,
				--@pErrCode = @pErrCode OUTPUT,
				--@pErrMsg = @pErrMsg OUTPUT

				--SET @pRtnBatchNo = @pRtnGuid;
			END
			ELSE IF @dProcsType = 'SETWYNNPOINTEXCHANGE' BEGIN
			-- 永利積分特設 狀態有效或者失效時加上Queue處理 2019-2-25
				SELECT @vSqlStr as v1sqlsTR;
				EXEC sp_executesql 
				@vSqlStr,
				N'@pRtnGuid AS NVARCHAR(30) OUTPUT, @pErrCode AS INT OUTPUT, @pErrMsg AS NVARCHAR(200) OUTPUT',
				@pRtnGuid = @pRtnGuid OUTPUT,
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT

				SET @pRtnBatchNo = @pRtnGuid;
			END

			ELSE BEGIN
				EXEC sp_executesql 
				@vSqlStr,
				N'@pErrCode AS INT OUTPUT, @pErrMsg AS NVARCHAR(200) OUTPUT',
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT
			END

			IF @pErrCode <> 0
			BEGIN
				--UPDATE eQueProcs SET wStatus = 'F', wUpdBy = @vUserId, wResponse = CONCAT('ErrorCode=',@pErrCode, ',ErrorMsg=',@pErrMsg),  wUpdDt = dbo.fnUTC8Now() WHERE  RowID = @pRowId;
				RAISERROR(@pErrMsg, 16, 1);
			END
			ELSE
			BEGIN
				UPDATE eQueProcs SET wStatus = 'C', wUpdBy = @vUserId, wUpdDt = dbo.fnUTC8Now() WHERE  RowID = @pRowId;
			END
		END
		COMMIT
	END TRY
	BEGIN CATCH 
		IF @@TRANCOUNT <> 0 
			ROLLBACK


		DECLARE 
			@sErrorNum INT, 
			@sCatchErrorMessage NVARCHAR(4000), 
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000),
			@sQueProcsStatus VARCHAR(1) = 'F';

		SELECT 
			@sErrorNum = ERROR_NUMBER(), 
			@sCatchErrorMessage = ERROR_MESSAGE(), 
			@xstate = XACT_STATE(), 
			@sProcedureName = OBJECT_NAME(@@PROCID)

		--IF ISNULL(@pErrCode, 0) = 0 BEGIN
		--    SET @pErrCode = 999;
		--END
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
	
		--PRINT(@pErrMsg);
		--IF @pErrMsg LIKE '%deadlock%'
			--SET @sQueProcsStatus = 'C';

		UPDATE eQueProcs SET wStatus = @sQueProcsStatus, wUpdBy = @vUserId, wResponse = CONCAT('ErrorCode=',@pErrCode, ',ErrorMsg=',@pErrMsg),  wUpdDt = dbo.fnUTC8Now() WHERE  RowID = @pRowId;
		
	-- Write Log
		EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT

		RAISERROR(@pErrMsg, 16 , 1)
	END CATCH
END
GO
