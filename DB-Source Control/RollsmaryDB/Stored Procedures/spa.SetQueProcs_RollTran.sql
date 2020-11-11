SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcs_RollTran]
	-- Same as [spa].[SetQueProcs]
	@pProcsType VARCHAR(50),
	@pSpParamXML XML, 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	DECLARE @sRowID	BIGINT = 0,
			@vUserId BIGINT,
			@vDocHandle INT,
			@vSpName VARCHAR(50),
			@vSpParam NVARCHAR(300),
			@pMainCompNo INT = 0;

	BEGIN TRY
		SELECT TOP 1 @vUserId = RowID FROM mUsr WHERE wUsrId = 'SYSTEM'

		DECLARE @pCompMainNo	int

		IF @pProcsType = 'SYOTHGRP'
		BEGIN
			DECLARE	@pTableName		varchar(100),
					@pRowId			bigint,  ---  data 
					@pActionType	varchar(10), -- I/U/D
					@pAgentLineGrp	varchar(10),
					@pSyncType		varchar(10) = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
					@pIsPostNow		bit = 0;

			EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML
			  DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
				 FOR
					SELECT
						  *
					FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
					WITH (
						wCompMainNo	int				 '@pCompMainNo',
						wTableName		varchar(100) '@pTableName',
						wRowId			bigint		 '@pRowId',  
						wActionType	varchar(10)		 '@pActionType', 
						wAgentLineGrp	varchar(10)  '@pAgentLineGrp',
						wSyncType		varchar(10)  '@pSyncType',
						wIsPostNow		bit			 '@pIsPostNow'
					)

			OPEN vRecCursor
			FETCH NEXT FROM vRecCursor
			INTO @pCompMainNo,@pTableName,@pRowId,@pActionType,@pAgentLineGrp,@pSyncType,@pIsPostNow
			CLOSE vRecCursor
			DEALLOCATE vRecCursor

			SET @pMainCompNo = @pCompMainNo;
			SET @vSpName = 'spa.SynRecToOthLineGrp';
			SET @vSpParam = '@pCompMainNo=' + CONVERT(VARCHAR(4),@pCompMainNo) +  
								', @pTableName=''' + @pTableName + '''' + 
								', @pRowId=' + CONVERT(VARCHAR(20),@pRowId) + 
								', @pActionType=''' + @pActionType + '''' + 
								', @pAgentLineGrp=''' + @pAgentLineGrp + '''' + 
								', @pSyncType=''' + @pSyncType + '''' + 
								', @pIsPostNow=' + CONVERT(VARCHAR(4),@pIsPostNow) +  
								', @pErrCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
								', @pErrMsg=@pErrMsg OUTPUT'	--@pErrMsg same with [spa].[ExecuteQueProcs]


			EXEC spa.GetRowId @pCompMainNo, 'eQueProcs', @sRowID OUTPUT

			INSERT INTO eQueProcs(RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
			VALUES(@sRowID, @pCompMainNo, @pProcsType, @vSpName, @vSpParam, 'O', @vUserId,GETDATE(),NULL,GETDATE())

		END

		SET @pErrCode = 0;
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage VARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog VARCHAR(4000)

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

	EXEC sp_xml_removedocument @vDocHandle

END
GO
