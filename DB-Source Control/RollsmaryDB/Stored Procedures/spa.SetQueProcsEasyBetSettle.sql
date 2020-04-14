SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsEasyBetSettle]
	/*
		版面: 月結出糧總表
	*/
	@pMainCompNo		INT,
	@pMainCageCodeIn	VARCHAR(14),
	@pMainCounter		VARCHAR(2),
	@pNonceToken		VARCHAR(64),
	@pYearMth			VARCHAR(6),
	@pUpdBy				BIGINT,
	@pErrCode			INT = 0 OUTPUT,
	@pErrMsg			NVARCHAR(200) OUTPUT
AS
BEGIN
	DECLARE @sRowID	BIGINT = 0,
			@vUserId BIGINT,
			@vDocHandle INT,
			@vSpName VARCHAR(50),
			@vSpParam NVARCHAR(300),
			@sNow datetime2(7) = dbo.fnUTC8Now()

	BEGIN TRY
		SELECT TOP 1 @vUserId = RowID FROM mUsr WHERE wUsrId = 'SYSTEM'
		
		DECLARE @wSession BIGINT,
			@wYearMth VARCHAR(6)

		DECLARE cuTelebetTranInfo CURSOR FORWARD_ONLY
		FOR
		SELECT ettieb.wSessionID, ettieb.wYearMth
		FROM dbo.eTelebetTranInfo_EasyBet ettieb
		WHERE ettieb.wYearMth = @pYearMth
			AND ettieb.wType = 'MTH_END_SETTLE'
		GROUP BY ettieb.wSessionID, ettieb.wYearMth

		OPEN cuTelebetTranInfo

		FETCH NEXT
		FROM cuTelebetTranInfo
		INTO @wSession,
			@wYearMth

		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			SET @vSpName = 'spa.SetTelebetRolling_Settlement';
			SET @vSpParam = '@pMainCompNo=' + CONVERT(varchar(10), @pMainCompNo) +
							', @pMainCageCodeIn=''' + @pMainCageCodeIn + '''' + 
							', @pMainCounter=''' + @pMainCounter + '''' +
							', @pNonceToken=''' + @pNonceToken + '''' +
							', @pSessionID=' +  CONVERT(varchar(30), @wSession) + 
							', @pYearMth=''' +CONVERT(VARCHAR(20), @wYearMth)+''''+
							', @pUpdBy=' +CONVERT(VARCHAR(20), @pUpdBy)+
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


			EXEC spa.GetRowId @pMainCompNo, 'eQueProcs', @sRowID OUTPUT

			INSERT INTO eQueProcs(RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
			VALUES(@sRowID, @pMainCompNo, 'TELBMTHENDSETTLE', @vSpName, @vSpParam, 'O', @pUpdBy,@sNow,@pUpdBy,@sNow)

			fetch next from cuTelebetTranInfo into @wSession, @wYearMth
		END

		CLOSE cuTelebetTranInfo

		DEALLOCATE cuTelebetTranInfo

		INSERT INTO eServiceLog (wProcessName, wLocationGrp, wTryRun, wLineGrp, wYearMth, wStartDateTime, wEndDateTime, wUpdBy, wAgentCodeIn)
		SELECT 'spa.SetQueProcsEasyBetSettle', 'ALL', 0, '', @pYearMth, @sNow, NULL, @pUpdBy, ''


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

	--EXEC sp_xml_removedocument @vDocHandle

END
GO
