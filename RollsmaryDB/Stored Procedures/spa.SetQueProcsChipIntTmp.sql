SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsChipIntTmp]
	/*
		版面: 存款回贈 (加Queue Process gen回贈)
	*/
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

		IF @pProcsType = 'CHIPINTGRP'
		BEGIN
			DECLARE @pYear VARCHAR(4)
			DECLARE @pMonth VARCHAR(2)
			DECLARE @pConfirmUpdate NVARCHAR(1)
			DECLARE @pGenerateData NVARCHAR(1)
			DECLARE @pRowCompNo INT
			DECLARE @pUserLineGrp NVARCHAR(10)
			DECLARE @pUpdBy BIGINT
			DECLARE @pUpdDt DATETIME
			DECLARE @pBatchNo NVARCHAR(17)

			EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML
			  DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
				 FOR
					SELECT
						  *
					FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
					WITH (
						--wCompMainNo	int				 '@pCompMainNo',
						--wTableName		varchar(100) '@pTableName',
						--wRowId			bigint		 '@pRowId',  
						--wActionType		varchar(10)	 '@pActionType', 
						--wAgentLineGrp	varchar(10)  '@pAgentLineGrp',
						--wSyncType		varchar(10)  '@pSyncType',
						--wIsPostNow		bit			 '@pIsPostNow'
				wYear VARCHAR(4) '@pYear', 
				wMonth VARCHAR(2) '@pMonth', 
				wConfirmUpdate VARCHAR(1) '@pConfirmUpdate', 
				wGenerateData VARCHAR(1) '@pGenerateData', 
				wRowCompNo INT '@pRowCompNo', 
				wUserLineGrp NVARCHAR(1) '@pUserLineGrp', 
				wUpdBy BIGINT '@pUpdBy', 
				wUpdDt DATETIME2 '@pUpdDt', 
				wBatchNo VARCHAR(17) '@pBatchNo'
					)

			OPEN vRecCursor
			FETCH NEXT FROM vRecCursor
			INTO @pYear, @pMonth, @pConfirmUpdate, @pGenerateData, @pRowCompNo, @pUserLineGrp, @pUpdBy, @pUpdDt, @pBatchNo
			CLOSE vRecCursor
			DEALLOCATE vRecCursor

			SET @pMainCompNo = @pRowCompNo;
			SET @vSpName = 'spa.CalcChipTranInterest';
			SET @vSpParam = '@pYear=''' + @pYear + '''' + 
							', @pMonth=''' + @pMonth + '''' + 
							', @pConfirmUpdate=''' + @pConfirmUpdate + '''' +
							', @pGenerateData=''' + @pGenerateData + '''' +
							', @pRowCompNo=' +CONVERT(VARCHAR(20), @pRowCompNo)+
							', @pRowCageCodeIn=''''' + 
							', @pUserLineGrp=''' + @pUserLineGrp + '''' +
							', @pUpdBy=' +CONVERT(VARCHAR(20), @pUpdBy)+
							', @pUpdDt=''' + CONVERT(VARCHAR(19), ISNULL(@pUpdDt, GETDATE()), 120) + '''' +
							', @pBatchNo=''' + @pBatchNo + ''''+
							', @pRtnBatchNo=@pRtnBatchNo OUTPUT' + 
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

			INSERT INTO eQueProcs(RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
			VALUES(@sRowID, @pRowCompNo, @pProcsType, @vSpName, @vSpParam, 'O', @vUserId,GETDATE(),NULL,GETDATE())

		END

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

	EXEC sp_xml_removedocument @vDocHandle

END
GO
