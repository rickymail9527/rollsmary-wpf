SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzTerminateAgent]
	@pAgentCodeIn nvarchar(20),
	@pIsUpdate as nvarchar(2) = 'N',	-- Y - Update, FY - Force Update, N - Preview
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) output
AS
BEGIN
	SET NOCOUNT ON;

	Create table #sAgentRec
    (		
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),     
	    wAgentCodeIn varchar(14),
		wType nvarchar(15),
		wCurrCode varchar(3),
		wAmount numeric (18,6) default 0,
		wCanMove varchar(1)
    );


	DECLARE @sBase int
	Set @sBase = 10000;

	DECLARE @lowerAgentCount int
	SET @lowerAgentCount =	( 
							select count(*) FROM mAgentLevel al
							INNER JOIN mAgent a on a.wAgentCodeIn = al.wAgentCodeIn and a.wStatus in ('A','I')
							WHERE al.wLvlAgentCodeIn = @pAgentCodeIn
							AND a.wAgentCodeIn != @pAgentCodeIn
							AND al.wExpireYearMth = ''
							)
	
	IF(@lowerAgentCount > 1) BEGIN
		SET @pRtnCode = 1
		SET @pErrMessage = N'有下線代理, 請先處理'
		raiserror(@pErrMessage, 11, 1)
		return;
	END

	INSERT INTO #sAgentRec
	EXEC [util].[spzCheckAgentOutstanding] @pAgentCodeIn
	
	------------------------------------------------	
	DECLARE @sBeginTranCount INT
	IF (@pIsUpdate ='Y' OR @pIsUpdate ='FY') BEGIN
		SET @sBeginTranCount = @@trancount
		BEGIN TRY
			BEGIN TRAN	
			IF (SELECT COUNT(*) FROM #sAgentRec) > 0 AND @pIsUpdate ='Y' BEGIN
				DECLARE @typeList nvarchar(max)
				SET @typeList = (SELECT STUFF((SELECT ',' + wType FROM (SELECT DISTINCT wType  From #sAgentRec) ar FOR XML PATH('')),1,1,''))
				SET @pRtnCode = 1
				SET @pErrMessage = @typeList + N' 有餘款, 請先處理'
				PRINT @pErrMessage
				raiserror(@pErrMessage, 11, 1)
				RETURN 
			END
			ELSE BEGIN
				DECLARE @updBy varchar(20)
				SET @updBy = (SELECT wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SYSTEM_USER_RID')

				-- Terminate the agent
				UPDATE mAgent SET wStatus = 'T',wUpdDt = GETDATE(), wUpdBy = @updBy WHERE wAgentCodeIn = @pAgentCodeIn
				-- Terminate the agent's auth
				UPDATE mAgent SET wStatus = 'T',wUpdDt = GETDATE(), wUpdBy = @updBy WHERE wUpLvlAgentCodeIn = @pAgentCodeIn and wType = 'AUTH'

				DECLARE @vXML XML
				DECLARE @mainCompNo int
				DECLARE @rowId bigint
				DECLARE @agentLineGrp varchar(5)
				SELECT @mainCompNo = wCompNo ,@rowId = RowId , @agentLineGrp = wLineGrp FROM mAgent where wAgentCodeIn = @pAgentCodeIn
				
				
				-- Process Sync Api	
				DECLARE @vSync_ErrCode INT, @vSync_ErrMsg NVARCHAR(200)	
				EXEC [spa].[SynRecToOtherParties]
						@pCompMainNo = 95,
						@pActionName = N'AGENT',
						@pSyncRefRowID = @rowId,
						@pSyncData = NULL,
						@pActionType = N'U',
						@pErrCode = @vSync_ErrCode OUTPUT,
						@pErrMsg = @vSync_ErrMsg OUTPUT				

				--DECLARE @dSyncUrl	AS nvarchar(3000);

				--SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @agentLineGrp;
				--	    IF @dSyncUrl IS NOT NULL
				--		BEGIN
				--			SELECT @vXML=
				--				(SELECT @mainCompNo		AS pCompMainNo,
				--						'mAgent'		AS pTableName,
				--						@rowId		AS pRowId,
				--						'U'	AS pActionType,
				--						@agentLineGrp  AS pAgentLineGrp,
				--						'AGENTONLY'		AS pSyncType,
				--						0				AS pIsPostNow
				--				FOR XML RAW('Record'), ROOT('DataSet'))

				--			EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pRtnCode OUTPUT, @pErrMessage OUTPUT
				--		END
			END
			
			--Rollback
			COMMIT	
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

	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
			
			-- Write Log
	  		EXEC spa.WriteErrorLog 99, 99, @sProcedureName, @sCatchErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT

			GOTO spReturn;
		END CATCH
	END

	Select * from #sAgentRec Order by wAgentCode, wCanMove desc, wType;

	spReturn:
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sAgentRec') IS NOT NULL 
		DROP TABLE #sAgentRec
END
GO
