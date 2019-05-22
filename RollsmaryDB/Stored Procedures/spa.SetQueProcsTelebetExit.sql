SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsTelebetExit]
	/*
		版面: 存款回贈 (加Queue Process gen回贈)
	*/
	@pMainCompNo		INT,
	@pMainCageCodeIn	VARCHAR(14),
	@pMainCounter		VARCHAR(2),
	@pNonceToken		VARCHAR(64),
	@pSessionID			BIGINT,
	@pUpdBy				BIGINT,
	@pErrCode			INT = 0 OUTPUT,
	@pErrMsg			NVARCHAR(200) OUTPUT
AS
BEGIN
	DECLARE @sRowID	BIGINT = 0,
			--@vUserId BIGINT,
			@vSpName VARCHAR(50),
			@vSpParam NVARCHAR(300),
			@pProcsType VARCHAR(50)



	BEGIN TRY
		--SELECT TOP 1 @vUserId = RowID FROM mUsr WHERE wUsrId = 'SYSTEM'

		SET @pProcsType = 'TELEBETEXIT'
		--BEGIN
			DECLARE @pConfirmUpdate NVARCHAR(1)
			DECLARE @pGenerateData NVARCHAR(1)
			DECLARE @pRowCompNo INT
			DECLARE @pUserLineGrp NVARCHAR(10)
			DECLARE @pUpdDt DATETIME
			DECLARE @pBatchNo NVARCHAR(17)

			--SELECT @sRowID RETURN

			SET @pUpdDt = dbo.fnUTC8Now();

			SET @pMainCompNo = @pMainCompNo;
			SET @vSpName = 'spa.SetTelebetRolling';
			SET @vSpParam = '@pMainCompNo=' + CONVERT(varchar(10),@pMainCompNo) + 
							', @pMainCageCodeIn=''' + @pMainCageCodeIn + '''' + 
							', @pMainCounter=''' + @pMainCounter + '''' +
							', @pNonceToken=''' + @pNonceToken + '''' +
							', @pSessionID=' + CONVERT(VARCHAR(20), @pSessionID) +
							', @pUpdBy=' + CONVERT(VARCHAR(20), @pUpdBy) +
							--', @pUserLineGrp=''' + @pUserLineGrp + '''' +
							--', @pUpdBy=' +CONVERT(VARCHAR(20), @pUpdBy)+
							--', @pUpdDt=''' + CONVERT(VARCHAR(19), ISNULL(@pUpdDt, GETDATE()), 120) + '''' +
							--', @pBatchNo=''' + @pBatchNo + ''''+
							--', @pRtnBatchNo=@pRtnBatchNo OUTPUT' + 
							', @pErrCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
							', @pErrMsg=@pErrMsg OUTPUT'	--@pErrMsg same with [spa].[ExecuteQueProcs]


			--SET @vSpParam = '@pCompMainNo=' + CONVERT(VARCHAR(4),@pCompMainNo) +  
			--					', @pTableName=''' + @pTableName + '''' + 
			--					', @pRowId=' + CONVERT(VARCHAR(20),@pRowId) + 
			--					', @pActionType=''' + @pActionType + '''' + 
			--					', @pAgentLineGrp=''' + @pAgentLineGrp + '''' + 
			--					', @pSyncType=''' + @pSyncType + '''' + 
			--					', @pIsPostNow=' + CONVERT(VARCHAR(4),@pIsPostNow) +  
			--					', @pErrCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
			--					', @pErrMsg=@pErrMsg OUTPUT'	--@pErrMsg same with [spa].[ExecuteQueProcs]


			EXEC spa.GetRowId @pRowCompNo, 'eQueProcs', @sRowID OUTPUT

			--SELECT @sRowID, @pRowCompNo, @pProcsType, @vSpName, @vSpParam, 'O', @pUpdBy,@pUpdDt,@pUpdBy,@pUpdDt

			INSERT INTO eQueProcs(RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wPriority, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
			VALUES(@sRowID, @pRowCompNo, @pProcsType, @vSpName, @vSpParam, 'O', 3, @pUpdBy,@pUpdDt,@pUpdBy,@pUpdDt)

			SELECT @sRowID
		--END

		SET @pErrCode = 0;
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)

		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, CONVERT(varchar,ERROR_LINE()));

	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END

	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

END
GO
