SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsChipIntTmpBatchNo_App]
	@pChipIntTmpRowID			BIGINT,
	@pBatchNo		NVARCHAR(30),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	DECLARE @sProcsType VARCHAR(50),
			@sRowID	BIGINT = 0,
			@vUserId BIGINT,
			@vSpName VARCHAR(50),
			@vSpParam NVARCHAR(300),
			@pMainCompNo INT = 0;

	BEGIN TRY
		SELECT TOP 1 @vUserId = RowID FROM mUsr WHERE wUsrId = 'SYSTEM'

		SET @sProcsType = 'CHIPINTGRP'

		SET @vSpName = 'spq.GetChipIntTmpBatchNo_App';
		SET @vSpParam = '@pRowID=' + CAST(@pChipIntTmpRowID AS VARCHAR(20)) + 
							', @pBatchNo=''' + @pBatchNo + '''' + 
							', @pRtnBatchNo=@pRtnBatchNo OUTPUT'


		--SET @vSpParam = '@pCompMainNo=' + CONVERT(VARCHAR(4),@pCompMainNo) +  
		--					', @pTableName=''' + @pTableName + '''' + 
		--					', @pRowId=' + CONVERT(VARCHAR(20),@pRowId) + 
		--					', @pActionType=''' + @pActionType + '''' + 
		--					', @pAgentLineGrp=''' + @pAgentLineGrp + '''' + 
		--					', @pSyncType=''' + @pSyncType + '''' + 
		--					', @pIsPostNow=' + CONVERT(VARCHAR(4),@pIsPostNow) +  
		--					', @pErrCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
		--					', @pErrMsg=@pErrMsg OUTPUT'	--@pErrMsg same with [spa].[ExecuteQueProcs]


		EXEC spa.GetRowId '10', 'eQueProcs', @sRowID OUTPUT

    
		INSERT INTO eQueProcs(RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
		VALUES(@sRowID, 10, @sProcsType, @vSpName, @vSpParam, 'O', @vUserId,GETDATE(),NULL,GETDATE())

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
	  	EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

END
GO
