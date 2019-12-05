SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessSMSToQueProcsV2](
	@pIOUWarnXML    XML, --發送SMS后需要把eIOUWarn中的狀態改成 I(發送中)
	@pDate			Date,
	@pTel           VARCHAR(50),
	@pMType			VARCHAR(10),
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
    DECLARE  @sBeginTranCount		INT = 0,
	         @sXML XML,
	         @sTableName VARCHAR(10),
			 @sRowID	BIGINT = 0,
			 @vDocHandle INT,
			 @vSpName VARCHAR(50),
			 @vSpParam NVARCHAR(MAX),
			 @vUserId BIGINT,
			 @sIOUWarnSmsHandle	INT,
			 @pProcessXML XML;

	SET @sBeginTranCount = @@trancount;

	--SELECT @sBeginTranCount
	--RETURN

	EXEC sp_xml_preparedocument @sIOUWarnSmsHandle OUTPUT, @pIOUWarnXML;
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking	
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END

	    SELECT TOP 1 @vUserId = RowID FROM mUsr WHERE wUsrId = 'SYSTEM'

		SET @vSpName = 'spq.GetIOUWarnByDate'; 
		SET @vSpParam = '@pDate=' + '''' + Convert(VARCHAR(10),@pDate) + '''' +  
							', @pTel=' + '''' + @pTel + '''' + 
							', @pMType=' + '''' + @pMType + '''' +
							--', @pIOUWarnXML=' + 'N''' + Convert(NVARCHAR(MAX),@pIOUWarnXML) + '''' +  
							', @pActionType=''' + @pActionType + '''' + 
							', @pMainCompNo=''' + CONVERT(VARCHAR(4),@pMainCompNo) + '''' + 
							', @pNonceToken=''' + @pNonceToken + '''' + 
							', @pErrCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
							', @pErrMsg=@pErrMsg OUTPUT'	--@pErrMsg same with [spa].[ExecuteQueProcs]


		EXEC spa.GetRowId @pMainCompNo, 'eQueProcs', @sRowID OUTPUT

		INSERT INTO eQueProcs(RowID, wCompNo, wProcsType, wSpName, wSpParam, wStatus, wCrtBy, wCrtDt, wUpdBy, wUpdDt)
		VALUES(@sRowID, @pMainCompNo, 'IOUWARNSMS', @vSpName, @vSpParam, 'O', @vUserId,GETDATE(),NULL,GETDATE())

		DECLARE  @dIOUWarnSms TABLE(
			wRowNum INT ,
			RowID bigint,
			wDate date,
			wReportType varchar(20),
			wRecType varchar(5),
			wAgentCodeIn varchar(14),
			wShowOverDue char(1),
			wShowSubLevel char(1),
			wOverDueDays int,
			wMessage nvarchar(4000),
			wSendDateTime datetime2(7),
			wStatus char(1),
			wUpdBy bigint,
			wUpdDt datetime2(7),
			wNeedNotSend char(1),
			wMType varchar(10),
			wSend varchar(1),
			wIsSelect int
		);

		INSERT INTO @dIOUWarnSms(wRowNum,RowID,wDate,wReportType,wRecType,wAgentCodeIn,wShowOverDue,wShowSubLevel,wOverDueDays,wMessage,wSendDateTime,
                                 wStatus,wUpdBy,wUpdDt,wNeedNotSend,wMType,wSend,wIsSelect)
		    (SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), RowID,wDate,wReportType,wRecType,wAgentCodeIn,wShowOverDue,wShowSubLevel,wOverDueDays,wMessage,wSendDateTime,
                    wStatus,wUpdBy,wUpdDt,wNeedNotSend,wMType,wSend,wIsSelect
				FROM OPENXML (@sIOUWarnSmsHandle, 'DataSet/Record', 1)
				WITH (RowID bigint,wDate date,wReportType varchar(20),wRecType varchar(5),wAgentCodeIn varchar(14),
					wShowOverDue char(1),wShowSubLevel char(1),wOverDueDays int,wMessage nvarchar(4000),wSendDateTime datetime2(7),
					wStatus char(1),wUpdBy bigint,wUpdDt datetime2(7),wNeedNotSend char(1),wMType varchar(10),wSend varchar(1),wIsSelect int)
	    );

		SELECT @pProcessXML = 
					(SELECT 
					   ct.RowID
					  ,ct.wDate
					  ,ct.wReportType
					  ,ct.wRecType
					  ,ct.wAgentCodeIn
					  ,ct.wShowOverDue
					  ,ct.wShowSubLevel
					  ,ct.wOverDueDays
					  ,wMessage = tmp.wMessage
					  ,wSendDateTime = NULL
					  ,wStatus = CASE WHEN tmp.wStatus = 'O' THEN (CASE WHEN tmp.wSend = 'Y' THEN 'I' ELSE 'O' END) ELSE tmp.wStatus END --I是正在發送中
					  ,wUpdBy = tmp.wUpdBy
					  ,wUpdDt = tmp.wUpdDt
					  ,wNeedNotSend = tmp.wNeedNotSend
					  ,ct.wMType
					FROM
	            		[dbo].[eIOUWarn] ct 
					INNER JOIN
	            		@dIOUWarnSms tmp ON ct.RowID = tmp.RowID
					FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC [spa].[SetIOUWarn] @pProcessXML,'U',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END	
		
		SELECT	@sBeginTranCount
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

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

	    -- Write Log
	  	--EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

RETURN 0
GO
